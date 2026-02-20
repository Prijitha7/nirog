import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ResourceManagementScreen extends StatelessWidget {
  const ResourceManagementScreen({super.key});

  static const Color primary = Color(0xFF4F46E5);
  static const Color bg = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Resource Management",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Medical supplies allocation and team deployment",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            _headerCard(),

            const SizedBox(height: 20),

            _resourceCard(
              title: "Water Purification Tablets",
              location: "Guwahati Central",
              total: 5000,
              allocated: 3200,
              available: 1800,
              percent: 0.64,
              status: "in-transit",
              eta: "ETA: 2 hours",
              priority: "HIGH PRIORITY",
            ),

            _resourceCard(
              title: "ORS Packets",
              location: "Dibrugarh District",
              total: 10000,
              allocated: 7500,
              available: 2500,
              percent: 0.75,
              status: "deployed",
              eta: "ETA: Delivered",
              priority: "HIGH PRIORITY",
            ),

            _resourceCard(
              title: "Medical Kits",
              location: "Jorhat Area",
              total: 250,
              allocated: 180,
              available: 70,
              percent: 0.72,
              status: "available",
              eta: "ETA: Ready",
              priority: "MEDIUM PRIORITY",
            ),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================

  Widget _headerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(LucideIcons.package, color: Colors.white),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Medical Supplies",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  "Resource distribution status",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () {},
            child: const Text("Request Supplies"),
          ),
        ],
      ),
    );
  }

  // ================= RESOURCE CARD =================

  Widget _resourceCard({
    required String title,
    required String location,
    required int total,
    required int allocated,
    required int available,
    required double percent,
    required String status,
    required String eta,
    required String priority,
  }) {
    Color barColor = Colors.blue;
    Color statusColor = status == "deployed"
        ? Colors.green
        : status == "in-transit"
        ? Colors.blue
        : Colors.grey;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE ROW
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(color: statusColor, fontSize: 12),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(LucideIcons.mapPin, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                location,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // NUMBERS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _qty("Total Qty", total.toString(), Colors.black),
              _qty("Allocated", allocated.toString(), Colors.blue),
              _qty("Available", available.toString(), Colors.green),
            ],
          ),

          const SizedBox(height: 12),

          // PROGRESS
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation(barColor),
            ),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(eta, style: const TextStyle(fontSize: 12)),
              Text(
                "${(percent * 100).round()}%",
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerRight,
            child: Text(
              priority,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: priority.contains("HIGH") ? Colors.red : Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qty(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: color,
          ),
        ),
      ],
    );
  }
}
