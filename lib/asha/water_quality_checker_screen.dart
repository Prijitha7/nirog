import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons/lucide_icons.dart';

import 'disease_result_screen.dart';

class WaterQualityCheckerScreen extends StatefulWidget {
  const WaterQualityCheckerScreen({super.key});

  @override
  State<WaterQualityCheckerScreen> createState() =>
      _WaterQualityCheckerScreenState();
}

class _WaterQualityCheckerScreenState extends State<WaterQualityCheckerScreen> {
  static const Color royalBlue = Color(0xFF2463EB);
  static const Color darkSlate = Color(0xFF1E293B);

  // Controllers
  final dateController = TextEditingController();
  final timeController = TextEditingController();
  final stateController = TextEditingController();
  final districtController = TextEditingController();
  final categoryController = TextEditingController();
  final sourceController = TextEditingController();

  final phController = TextEditingController();
  final turbidityController = TextEditingController();
  final temperatureController = TextEditingController();

  bool isLoading = false;
  bool hasFetched = false;

  @override
  void initState() {
    super.initState();
    // Automated listener to fetch water data once all fields are filled
    void listener() {
      if (hasFetched) setState(() => hasFetched = false);
      checkAndFetch();
    }

    [
      dateController,
      timeController,
      stateController,
      districtController,
      categoryController,
      sourceController,
    ].forEach((c) => c.addListener(listener));
  }

  void checkAndFetch() {
    if (!hasFetched &&
        [
          dateController,
          timeController,
          stateController,
          districtController,
          categoryController,
          sourceController,
        ].every((c) => c.text.isNotEmpty)) {
      hasFetched = true;
      fetchWaterData();
    }
  }

  Future<void> fetchWaterData() async {
    setState(() => isLoading = true);
    final url = Uri.parse(
      "https://kingsavatar-water-quality-check.hf.space/predict",
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "date": dateController.text.trim(),
          "time": timeController.text.trim(),
          "state": stateController.text.trim(),
          "district": districtController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (!data.containsKey("error")) {
          phController.text = data["pH"].toString();
          turbidityController.text = data["Turbidity"].toString();
          temperatureController.text = data["Temperature"].toString();
        }
      }
    } catch (e) {
      debugPrint("Water API Error: $e");
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Water Quality Checker",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: royalBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildInputCard(),
            const SizedBox(height: 20),
            _buildResultCard(),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: royalBlue,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _submitDiseasePrediction(context),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Analyze for Diseases",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildField(
              "Date (YYYY-MM-DD)",
              dateController,
              LucideIcons.calendar,
            ),
            _buildField("Time (HH:MM)", timeController, LucideIcons.clock),
            _buildField("State", stateController, LucideIcons.map),
            _buildField("District", districtController, LucideIcons.navigation),
            _buildField("Category", categoryController, LucideIcons.tag),
            _buildField("Source Name", sourceController, LucideIcons.database),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: royalBlue, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Analysis Results",
              style: TextStyle(fontWeight: FontWeight.bold, color: royalBlue),
            ),
            const Divider(height: 20),
            _buildField(
              "pH Level",
              phController,
              LucideIcons.thermometer,
              readOnly: true,
            ),
            _buildField(
              "Turbidity (NTU)",
              turbidityController,
              LucideIcons.droplet,
              readOnly: true,
            ),
            _buildField(
              "Temperature (°C)",
              temperatureController,
              LucideIcons.thermometerSnowflake,
              readOnly: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 18, color: royalBlue),
          filled: true,
          fillColor: readOnly ? Colors.grey[50] : Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Future<void> _submitDiseasePrediction(BuildContext context) async {
    if (phController.text.isEmpty ||
        turbidityController.text.isEmpty ||
        temperatureController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please wait for water quality data to load..."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    final url = Uri.parse(
      "https://ericjeevan-water-disease-api.hf.space/predict",
    );

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "ph": double.parse(phController.text),
          "turbidity": double.parse(turbidityController.text),
          "temperature": double.parse(temperatureController.text),
        }),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DiseaseResultScreen(
                result: result,
                sourceName: sourceController.text.trim(),
                ph: phController.text.trim(),
                turb: turbidityController.text.trim(),
              ),
            ),
          );
        }
      } else {
        throw Exception("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Disease API Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Analysis failed. Please check your connection."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }
}
