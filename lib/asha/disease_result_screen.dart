import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../services/firestore_service.dart';

class DiseaseResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  final String sourceName;
  final String ph;
  final String turb;

  const DiseaseResultScreen({
    super.key,
    required this.result,
    required this.sourceName,
    required this.ph,
    required this.turb,
  });

  static const Color royalBlue = Color(0xFF2463EB);

  @override
  Widget build(BuildContext context) {
    final String disease =
        result["predicted_disease"] ?? "Healthy / No Outbreak";

    final List<dynamic> probabilities = result["class_probabilities"] ?? [0.0];

    final double percentage =
        (probabilities.isNotEmpty ? probabilities[0] : 0.0) * 100;

    final bool isUnsafe =
        disease.toLowerCase().contains("diarrhea") ||
        disease.toLowerCase().contains("typhoid");

    final Color statusColor = isUnsafe ? Colors.red : Colors.green;
    final String statusText = isUnsafe ? "UNSAFE" : "SAFE";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Analysis Result"),
        backgroundColor: royalBlue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 30),

            Icon(
              isUnsafe ? LucideIcons.alertOctagon : LucideIcons.checkCircle,
              size: 90,
              color: statusColor,
            ),

            const SizedBox(height: 20),

            Text(
              disease.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "WATER QUALITY: $statusText",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 110,
              width: 110,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: percentage / 100,
                    strokeWidth: 10,
                    color: statusColor,
                    backgroundColor: Colors.grey[300],
                  ),
                  Text(
                    "${percentage.toStringAsFixed(1)}%",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: royalBlue,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () async {
                await FirestoreService().saveWaterQualityReport(
                  name: sourceName,
                  ph: ph,
                  turbidity: turb,
                  isSafe: !isUnsafe,
                );

                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/asha',
                  (route) => false,
                );
              },
              child: const Text(
                "Save & Return to Dashboard",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
