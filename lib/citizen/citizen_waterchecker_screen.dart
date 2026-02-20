import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons/lucide_icons.dart';
import 'citizen_result_screen.dart';

class CitizenWaterCheckerScreen extends StatefulWidget {
  const CitizenWaterCheckerScreen({super.key});

  @override
  State<CitizenWaterCheckerScreen> createState() =>
      _CitizenWaterCheckerScreenState();
}

class _CitizenWaterCheckerScreenState extends State<CitizenWaterCheckerScreen> {
  static const Color royalBlue = Color(0xFF2463EB);

  // Location controllers
  final dateCtrl = TextEditingController();
  final timeCtrl = TextEditingController();
  final stateCtrl = TextEditingController();
  final districtCtrl = TextEditingController();
  final sourceCtrl = TextEditingController();

  // Result controllers
  final phCtrl = TextEditingController();
  final turbCtrl = TextEditingController();
  final tempCtrl = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    dateCtrl.dispose();
    timeCtrl.dispose();
    stateCtrl.dispose();
    districtCtrl.dispose();
    sourceCtrl.dispose();
    phCtrl.dispose();
    turbCtrl.dispose();
    tempCtrl.dispose();
    super.dispose();
  }

  // ================= FETCH WATER PARAMETERS =================
  Future<void> _fetchWaterParams() async {
    if (dateCtrl.text.isEmpty ||
        timeCtrl.text.isEmpty ||
        stateCtrl.text.isEmpty ||
        districtCtrl.text.isEmpty ||
        sourceCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all location details")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("https://kingsavatar-water-quality-check.hf.space/predict"),
        headers: const {"Content-Type": "application/json"},
        body: jsonEncode({
          "date": dateCtrl.text.trim(),
          "time": timeCtrl.text.trim(),
          "state": stateCtrl.text.trim(),
          "district": districtCtrl.text.trim(),
        }),
      );

      debugPrint("WATER API RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        phCtrl.text = (data["ph"] ?? data["pH"] ?? "").toString();
        turbCtrl.text = (data["turbidity"] ?? data["Turbidity"] ?? "")
            .toString();
        tempCtrl.text = (data["temperature"] ?? data["Temperature"] ?? "")
            .toString();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server Error ${response.statusCode}")),
        );
      }
    } catch (e) {
      debugPrint("Water API Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Network error while fetching data")),
      );
    }

    setState(() => isLoading = false);
  }

  // ================= ANALYZE SAFETY =================
  Future<void> _analyzeSafety() async {
    if (phCtrl.text.isEmpty || turbCtrl.text.isEmpty || tempCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Fetch water data first")));
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("https://ericjeevan-water-disease-api.hf.space/predict"),
        headers: const {"Content-Type": "application/json"},
        body: jsonEncode({
          "ph": double.parse(phCtrl.text),
          "turbidity": double.parse(turbCtrl.text),
          "temperature": double.parse(tempCtrl.text),
        }),
      );

      if (response.statusCode == 200 && mounted) {
        final result = jsonDecode(response.body);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CitizenResultScreen(result: result),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server Error ${response.statusCode}")),
        );
      }
    } catch (e) {
      debugPrint("Disease API Error: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Network error")));
    }

    setState(() => isLoading = false);
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Water Quality Checker"),
        backgroundColor: royalBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildCard("Location Details", [
              _buildField("Date (YYYY-MM-DD)", dateCtrl, LucideIcons.calendar),
              _buildField("Time (HH:MM)", timeCtrl, LucideIcons.clock),
              _buildField("State", stateCtrl, LucideIcons.map),
              _buildField("District", districtCtrl, LucideIcons.navigation),
              _buildField("Source Name", sourceCtrl, LucideIcons.database),
            ]),
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: isLoading ? null : _fetchWaterParams,
              style: ElevatedButton.styleFrom(
                backgroundColor: royalBlue,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Fetch Water Data",
                      style: TextStyle(color: Colors.white),
                    ),
            ),

            const SizedBox(height: 24),

            _buildCard("Analysis Results", [
              _buildField(
                "pH Level",
                phCtrl,
                LucideIcons.thermometer,
                readOnly: true,
              ),
              _buildField(
                "Turbidity (NTU)",
                turbCtrl,
                LucideIcons.droplet,
                readOnly: true,
              ),
              _buildField(
                "Temperature (°C)",
                tempCtrl,
                LucideIcons.thermometerSnowflake,
                readOnly: true,
              ),
            ], isResult: true),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: isLoading ? null : _analyzeSafety,
              style: ElevatedButton.styleFrom(
                backgroundColor: royalBlue,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Analyze Safety",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    String title,
    List<Widget> fields, {
    bool isResult = false,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isResult ? royalBlue : Colors.black12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isResult ? royalBlue : Colors.black,
              ),
            ),
            const Divider(),
            ...fields,
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController ctrl,
    IconData icon, {
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        readOnly: readOnly,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 18, color: royalBlue),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
