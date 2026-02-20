import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nirog/asha/water_quality_checker_screen.dart';

import '../services/firestore_service.dart';
import '../services/firebase_auth_service.dart';
import 'asha_citizen_reports_screen.dart';
import 'asha_profile_screen.dart';
import 'asha_resources_screen.dart';

class AshaDashboardScreen extends StatelessWidget {
  const AshaDashboardScreen({super.key});

  // UI Colors
  static const Color royalBlue = Color(0xFF2463EB);
  static const Color darkSlate = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    final auth = FirebaseAuthService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      // ✅ LEFT MENU BAR
      drawer: _buildDrawer(context, auth),

      appBar: _buildAppBar(context, firestore),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildStatGrid(firestore),
            _buildSectionHeader(context, "Regional Water Map", LucideIcons.map),
            _buildMapSection(),
            _buildSectionHeader(
              context,
              "Water Quality Monitoring",
              LucideIcons.droplets,
            ),
            _buildWaterMonitoringList(firestore),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  // ===================== DRAWER =====================
  Widget _buildDrawer(BuildContext context, FirebaseAuthService auth) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: royalBlue),
            child: Row(
              children: const [
                Icon(Icons.health_and_safety, color: Colors.white, size: 36),
                SizedBox(width: 12),
                Text(
                  "ASHA Menu",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // ✅ CITIZEN REPORT (NEW)
          ListTile(
            leading: const Icon(LucideIcons.alertCircle),
            title: const Text("Citizen Reports"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AshaCitizenReportsScreen(),
                ),
              );
            },
          ),

          // ✅ PROFILE
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Profile"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AshaProfileScreen()),
              );
            },
          ),

          const Spacer(),

          // ✅ LOGOUT
          ListTile(
            leading: const Icon(LucideIcons.logOut, color: Colors.red),
            title: const Text("Logout"),
            onTap: () async {
              await auth.logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/role',
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  // ===================== APP BAR =====================
  PreferredSizeWidget _buildAppBar(BuildContext context, FirestoreService fs) {
    return AppBar(
      elevation: 0,
      backgroundColor: royalBlue,
      title: FutureBuilder<DocumentSnapshot>(
        future: fs.getUserData(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data() as Map<String, dynamic>?;

          final String district = data?['district'] ?? "Dispur";
          final String state = data?['state'] ?? "Assam";

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "SmartHealth",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 12,
                    color: Colors.white70,
                  ),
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
      ),
    );
  }

  Widget _buildStatGrid(FirestoreService fs) {
    return StreamBuilder(
      stream: fs.getWaterDashboardStats(),
      builder: (context, AsyncSnapshot<Map<String, int>> waterSnapshot) {
        return StreamBuilder<Map<String, int>>(
          stream: fs.getLiveDashboardStats(),
          builder: (context, snapshot) {
            final int cases = snapshot.data?['activeCases'] ?? 0;
            final int areas = snapshot.data?['affectedAreas'] ?? 0;

            final int sources = waterSnapshot.data?['sourcesTested'] ?? 0;
            final int critical = waterSnapshot.data?['criticalAlerts'] ?? 0;

            return Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _StatCard(
                    title: "Active Cases",
                    value: cases.toString(),
                    color: Colors.red,
                    icon: LucideIcons.activity,
                  ),
                  _StatCard(
                    title: "Affected Areas",
                    value: areas.toString(),
                    color: Colors.orange,
                    icon: LucideIcons.mapPin,
                  ),
                  _StatCard(
                    title: "Sources Tested",
                    value: sources.toString(),
                    color: royalBlue,
                    icon: LucideIcons.droplet,
                  ),
                  _StatCard(
                    title: "Critical Alerts",
                    value: critical.toString(),
                    color: Colors.purple,
                    icon: LucideIcons.alertTriangle,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ===================== SECTION HEADER =====================
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: royalBlue),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: darkSlate,
            ),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const WaterQualityCheckerScreen(),
              ),
            ),
            icon: const Icon(Icons.analytics_outlined, size: 16),
            label: const Text("Check"),
          ),
        ],
      ),
    );
  }

  // ===================== MAP =====================
  Widget _buildMapSection() {
    return Container(
      height: 250,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(26.1433, 91.7898),
          initialZoom: 11.5,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          ),
        ],
      ),
    );
  }

  // ===================== WATER MONITORING =====================
  Widget _buildWaterMonitoringList(FirestoreService fs) {
    return StreamBuilder<QuerySnapshot>(
      stream: fs.getLatestWaterReports(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text("No monitoring data available."),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return _WaterStatusCard(
                name: data['name'] ?? "Unknown",
                status: data['status'] ?? "UNKNOWN",
                ph: data['ph'] ?? "0.0",
                turb: "${data['turbidity']} NTU",
                isSafe: data['isSafe'] ?? false,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // ===================== BOTTOM NAV =====================
  Widget _buildBottomNav(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 0,
      selectedItemColor: royalBlue,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(LucideIcons.layoutDashboard),
          label: "Dashboard",
        ),
        BottomNavigationBarItem(
          icon: Icon(LucideIcons.fileText),
          label: "Data Entry",
        ),
        BottomNavigationBarItem(
          icon: Icon(LucideIcons.bookOpen),
          label: "Resources",
        ),
      ],
      onTap: (index) {
        if (index == 1) Navigator.pushNamed(context, "/asha/health");
        if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AshaResourcesScreen()),
          );
        }
      },
    );
  }
}

// ===================== STAT CARD =====================
class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

// ===================== WATER STATUS CARD =====================
class _WaterStatusCard extends StatelessWidget {
  final String name, status, ph, turb;
  final bool isSafe;

  const _WaterStatusCard({
    required this.name,
    required this.status,
    required this.ph,
    required this.turb,
    required this.isSafe,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(name),
        subtitle: Text("pH: $ph | Turbidity: $turb"),
        trailing: Chip(
          label: Text(status),
          backgroundColor: isSafe ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
