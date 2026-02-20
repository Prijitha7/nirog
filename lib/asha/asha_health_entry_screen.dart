import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class AshaHealthEntryScreen extends StatefulWidget {
  const AshaHealthEntryScreen({super.key});

  @override
  State<AshaHealthEntryScreen> createState() => _AshaHealthEntryScreenState();
}

class _AshaHealthEntryScreenState extends State<AshaHealthEntryScreen> {
  // Controllers
  final nameCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  final contactCtrl = TextEditingController();
  final locationCtrl = TextEditingController();

  // Form state
  String? gender;
  String? duration;
  String? waterSource;
  String severity = "Mild";
  bool _isSubmitting = false;

  List<String> selectedSymptoms = [];

  final List<String> symptomsList = [
    "Diarrhea",
    "Vomiting",
    "Fever",
    "Dehydration",
    "Abdominal Pain",
    "Nausea",
    "Fatigue",
  ];

  static const Color royalBlue = Color(0xFF2463EB);

  // ===================== SUBMIT LOGIC =====================
  Future<void> _submitData() async {
    // Validation
    if (nameCtrl.text.isEmpty ||
        ageCtrl.text.isEmpty ||
        locationCtrl.text.isEmpty ||
        selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await FirestoreService().saveFullHealthReport(
        patientName: nameCtrl.text.trim(),
        age: int.tryParse(ageCtrl.text) ?? 0,
        gender: gender ?? "Unknown",
        contact: contactCtrl.text.trim(),
        location: locationCtrl.text.trim(),
        symptoms: selectedSymptoms,
        duration: duration ?? "Not specified",
        waterSource: waterSource ?? "Not specified",
        severity: severity,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Report submitted successfully!"),
        ),
      );

      // Clean navigation back to dashboard
      Navigator.pushNamedAndRemoveUntil(context, '/asha', (route) => false);
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error submitting: $e")));
    }
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Health Data Collection",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: royalBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Report disease cases in your community",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),

            _buildFieldLabel("Patient Name"),
            _buildTextField(
              nameCtrl,
              "Enter patient name",
              Icons.person_outline,
            ),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel("Age"),
                      _buildTextField(ageCtrl, "Age", null, isNum: true),
                    ],
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel("Gender"),
                      _buildDropdown([
                        "Male",
                        "Female",
                        "Other",
                      ], (val) => gender = val),
                    ],
                  ),
                ),
              ],
            ),

            _buildFieldLabel("Contact Number"),
            _buildTextField(
              contactCtrl,
              "Phone number",
              Icons.phone_outlined,
              isNum: true,
            ),

            _buildFieldLabel("Location"),
            _buildTextField(
              locationCtrl,
              "Village / Ward / District",
              Icons.location_on_outlined,
            ),

            _buildFieldLabel("Symptoms (Select all that apply)"),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: symptomsList
                  .map(
                    (s) => FilterChip(
                      label: Text(s),
                      selected: selectedSymptoms.contains(s),
                      onSelected: (selected) {
                        setState(() {
                          selected
                              ? selectedSymptoms.add(s)
                              : selectedSymptoms.remove(s);
                        });
                      },
                      selectedColor: royalBlue.withOpacity(0.2),
                      checkmarkColor: royalBlue,
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 20),
            _buildFieldLabel("Severity Level"),
            Row(
              children: ["Mild", "Moderate", "Severe"]
                  .map(
                    (level) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: severity == level
                                ? royalBlue
                                : Colors.white,
                            side: BorderSide(color: royalBlue),
                          ),
                          onPressed: () => setState(() => severity = level),
                          child: Text(
                            level,
                            style: TextStyle(
                              color: severity == level
                                  ? Colors.white
                                  : royalBlue,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),

      // ===================== SUBMIT BUTTON =====================
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: royalBlue,
            minimumSize: const Size.fromHeight(55),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _isSubmitting ? null : _submitData,
          child: _isSubmitting
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text(
                  "Submit Report",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
        ),
      ),
    );
  }

  // ===================== HELPERS =====================
  Widget _buildFieldLabel(String label) => Padding(
    padding: const EdgeInsets.only(top: 15, bottom: 8),
    child: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
    ),
  );

  Widget _buildTextField(
    TextEditingController ctrl,
    String hint,
    IconData? icon, {
    bool isNum = false,
  }) => TextField(
    controller: ctrl,
    keyboardType: isNum ? TextInputType.number : TextInputType.text,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: icon != null ? Icon(icon) : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );

  Widget _buildDropdown(List<String> items, Function(String?) onChange) =>
      DropdownButtonFormField<String>(
        items: items
            .map((i) => DropdownMenuItem(value: i, child: Text(i)))
            .toList(),
        onChanged: onChange,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
}
