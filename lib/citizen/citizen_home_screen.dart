import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../services/firestore_service.dart';
import '../services/firebase_auth_service.dart';

class CitizenHomeScreen extends StatelessWidget {
  const CitizenHomeScreen({super.key});

  static const Color royalBlue = Color(0xFF2463EB);
  static const Color darkSlate = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    final auth = FirebaseAuthService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: royalBlue,
        title: _buildLocationTitle(fs),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.logOut, color: Colors.white),
            onPressed: () async {
              await auth.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/role', (_) => false);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildWelcomeSection(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _actionCard(
                    context,
                    title: "Check Water Quality",
                    subtitle: "Get AI analysis for your local source",
                    icon: LucideIcons.droplets,
                    color: royalBlue,
                    route: "/citizen/checker",
                  ),
                  _actionCard(
                    context,
                    title: "Report Issues",
                    subtitle: "Report sickness or water concerns",
                    icon: LucideIcons.alertTriangle,
                    color: Colors.orange,
                    route: "/citizen/report",
                  ),
                  _actionCard(
                    context,
                    title: "Health Resources",
                    subtitle: "View safety guides and video tips",
                    icon: LucideIcons.bookOpen,
                    color: Colors.green,
                    route: "/citizen/awareness",
                  ),

                  const SizedBox(height: 24),

                  _buildGraphSection(fs),

                  const SizedBox(height: 24),

                  _infoSection(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // LOCATION TITLE
  // =========================================================

  Widget _buildLocationTitle(FirestoreService fs) {
    return FutureBuilder<DocumentSnapshot>(
      future: fs.getUserData(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>?;

        final district = data?['district'] ?? "Loading...";
        final state = data?['state'] ?? "";

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "NirogAI Citizen",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            Row(
              children: [
                const Icon(Icons.location_on, size: 12, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  "$district, $state",
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // =========================================================
  // GRAPH SECTION
  // =========================================================

  Widget _buildGraphSection(FirestoreService fs) {
    return StreamBuilder<QuerySnapshot>(
      stream: fs.getDiseaseTrends(), // health_reports collection
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _emptyCard("No community health data available yet.");
        }

        return Column(
          children: [
            _buildMonthlyTrendChart(snapshot.data!.docs),
            const SizedBox(height: 20),
            _buildDistrictBarChart(snapshot.data!.docs),
          ],
        );
      },
    );
  }

  // =========================================================
  // MONTHLY LINE CHART
  // =========================================================

  Widget _buildMonthlyTrendChart(List<QueryDocumentSnapshot> docs) {
    final Map<int, int> monthlyCount = {};

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final Timestamp? createdAt = data['createdAt'];

      if (createdAt == null) continue;

      final month = createdAt.toDate().month;
      monthlyCount[month] = (monthlyCount[month] ?? 0) + 1;
    }

    final spots = List.generate(
      12,
      (i) => FlSpot((i + 1).toDouble(), (monthlyCount[i + 1] ?? 0).toDouble()),
    );

    return _chartCard(
      title: "Disease Trend Analysis",
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: royalBlue,
              barWidth: 4,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: royalBlue.withOpacity(0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // DISTRICT BAR CHART
  // =========================================================

  Widget _buildDistrictBarChart(List<QueryDocumentSnapshot> docs) {
    final Map<String, int> districtCount = {};

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final String district = data['district'] ?? "Unknown";

      districtCount[district] = (districtCount[district] ?? 0) + 1;
    }

    final barGroups = districtCount.entries.toList().asMap().entries.map((
      entry,
    ) {
      final index = entry.key;
      final value = entry.value;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(toY: value.value.toDouble(), color: Colors.purple),
        ],
      );
    }).toList();

    return _chartCard(
      title: "District Comparison",
      child: BarChart(BarChartData(barGroups: barGroups)),
    );
  }

  // =========================================================
  // REUSABLE CHART CARD
  // =========================================================

  Widget _chartCard({required String title, required Widget child}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.black.withOpacity(0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: darkSlate,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(height: 220, child: child),
          ],
        ),
      ),
    );
  }

  Widget _emptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(message, style: const TextStyle(color: Colors.grey)),
      ),
    );
  }

  // =========================================================
  // UI SECTIONS
  // =========================================================

  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Community Status",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: darkSlate,
            ),
          ),
          SizedBox(height: 4),
          Text(
            "How can we help you stay safe today?",
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _actionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
        onTap: () => Navigator.pushNamed(context, route),
      ),
    );
  }

  Widget _infoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(LucideIcons.info, size: 18, color: royalBlue),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Your reports are shared instantly with ASHA workers for immediate investigation.",
              style: TextStyle(
                fontSize: 12,
                color: royalBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
