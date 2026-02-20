import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/firestore_service.dart';
import '../services/firebase_auth_service.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static const Color primaryColor = Color(0xFF4F46E5);
  static const Color bgColor = Color(0xFFF8FAFC);
  static const Color darkText = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    final auth = FirebaseAuthService();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Health Community",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.bell),
            onPressed: () => Navigator.pushNamed(context, '/admin/alerts'),
          ),
        ],
      ),

      // ✅ UPDATED DRAWER
      drawer: _buildDrawer(context, firestore, auth),

      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildQuickStats(),
            _sectionHeader("Regional Water Map"),
            _buildMapSection(),
            _sectionHeader("Village Status Overview"),
            _buildWaterSourceList(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // ======================= DRAWER ======================
  // =====================================================

  Widget _buildDrawer(
    BuildContext context,
    FirestoreService fs,
    FirebaseAuthService auth,
  ) {
    return Drawer(
      child: Column(
        children: [
          FutureBuilder<DocumentSnapshot>(
            future: fs.getUserData(),
            builder: (context, snapshot) {
              final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};

              return UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: primaryColor),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(LucideIcons.user, color: primaryColor, size: 40),
                ),
                accountName: Text(
                  data['name'] ?? "Admin Officer",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                accountEmail: Text(data['email'] ?? "health.dept@nirogai.gov"),
              );
            },
          ),

          _drawerItem(
            LucideIcons.user,
            "Profile",
            () => Navigator.pushNamed(context, '/admin/profile'),
          ),

          _drawerItem(
            LucideIcons.layoutDashboard,
            "Dashboard",
            () => Navigator.pop(context),
          ),

          _drawerItem(
            LucideIcons.alertTriangle,
            "Alerts & Actions",
            () => Navigator.pushNamed(context, '/admin/alerts'),
          ),

          _drawerItem(
            LucideIcons.box,
            "Resource Management",
            () => Navigator.pushNamed(context, '/admin/resources'),
          ),

          const Spacer(),
          const Divider(),

          _drawerItem(LucideIcons.logOut, "Logout", () async {
            await auth.logout();
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/role',
              (route) => false,
            );
          }),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: darkText, size: 20),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }

  // =====================================================
  // ==================== QUICK STATS ====================
  // =====================================================

  Widget _buildQuickStats() {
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
          _statCard("High Risk", "2", Colors.red),
          _statCard("Total Cases", "42", primaryColor),
          _statCard("Active Alerts", "3", Colors.orange),
          _statCard("Trend", "+12%", Colors.green),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // ======================= MAP =========================
  // =====================================================

  Widget _buildMapSection() {
    return Container(
      height: 260,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: FlutterMap(
          options: const MapOptions(
            initialCenter: LatLng(26.1433, 91.7898),
            initialZoom: 10.5,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.nirogai.app',
            ),
            MarkerLayer(
              markers: [
                _marker(const LatLng(26.1060, 91.6550), Colors.blue),
                _marker(const LatLng(26.1900, 91.7450), Colors.blue),
                _marker(const LatLng(26.1871, 91.7510), Colors.blue),
                _marker(const LatLng(26.1615, 91.8120), Colors.blue),
                _marker(const LatLng(26.1433, 91.7898), primaryColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Marker _marker(LatLng p, Color c) => Marker(
    point: p,
    width: 40,
    height: 40,
    child: Icon(Icons.location_on, color: c, size: 28),
  );

  // =====================================================
  // ================= WATER SOURCE LIST =================
  // =====================================================

  Widget _buildWaterSourceList() {
    final List<Map<String, dynamic>> sources = [
      {"name": "Deepor Beel", "cases": 12, "risk": 75},
      {"name": "Brahmaputra River", "cases": 5, "risk": 45},
      {"name": "Dighalipukhuri", "cases": 2, "risk": 20},
      {"name": "Silsako Beel", "cases": 8, "risk": 60},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: sources
            .map((s) => _riskTile(s['name'], s['cases'], s['risk']))
            .toList(),
      ),
    );
  }

  Widget _riskTile(String name, int cases, int risk) {
    Color color = risk > 70
        ? Colors.red
        : (risk > 40 ? Colors.orange : Colors.green);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text("$cases cases", style: const TextStyle(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: risk / 100,
              minHeight: 6,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "AI: $risk%",
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: darkText,
          ),
        ),
      ),
    );
  }
}
