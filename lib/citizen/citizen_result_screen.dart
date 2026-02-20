import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class CitizenResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  const CitizenResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final String disease = (result["predicted_disease"] ?? "").toLowerCase();

    // Logic: Dangerous diseases trigger UNSAFE
    final bool isUnsafe =
        disease.contains("diarrhea") || disease.contains("typhoid");
    final Color statusColor = isUnsafe ? Colors.red : Colors.green;
    final String statusText = isUnsafe ? "UNSAFE" : "SAFE";

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUnsafe ? LucideIcons.alertOctagon : LucideIcons.checkCircle,
              size: 100,
              color: statusColor,
            ),
            const SizedBox(height: 24),
            Text(
              "WATER IS $statusText",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isUnsafe
                  ? "Please avoid this source or boil water before use."
                  : "Safe for domestic use.",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 48),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Back to Dashboard"),
            ),
          ],
        ),
      ),
    );
  }
}
