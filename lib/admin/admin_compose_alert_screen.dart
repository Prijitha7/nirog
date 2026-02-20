import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class AdminComposeAlertScreen extends StatefulWidget {
  const AdminComposeAlertScreen({super.key});

  @override
  State<AdminComposeAlertScreen> createState() =>
      _AdminComposeAlertScreenState();
}

class _AdminComposeAlertScreenState extends State<AdminComposeAlertScreen> {
  final messageCtrl = TextEditingController();
  final firestore = FirestoreService();

  String? selectedVillage;

  // 🔹 Predefined villages / water bodies
  final List<String> villages = [
    "Deepor Beel (Lake/Wetland)",
    "Brahmaputra River",
    "Dighalipukhuri (Pond)",
    "Silsako Beel (Wetland)",
    "Dispur Community Well",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Compose Global Alert"),
        backgroundColor: const Color(0xFFEF4444),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // 🔽 Village Selector
            DropdownButtonFormField<String>(
              value: selectedVillage,
              decoration: const InputDecoration(
                labelText: "Target Location",
                border: OutlineInputBorder(),
              ),
              items: villages
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (val) {
                setState(() => selectedVillage = val);
              },
            ),

            const SizedBox(height: 20),

            TextField(
              controller: messageCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: "Alert Message",
                border: OutlineInputBorder(),
              ),
            ),

            const Spacer(),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                minimumSize: const Size(double.infinity, 56),
              ),
              onPressed: () async {
                if (selectedVillage == null || messageCtrl.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("All fields required")),
                  );
                  return;
                }

                await firestore.sendAlert(
                  village: selectedVillage!, // ✅ comes from list
                  message: messageCtrl.text.trim(),
                  aiScore: 85,
                );

                Navigator.pop(context);
              },
              child: const Text(
                "Broadcast Alert",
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
}
