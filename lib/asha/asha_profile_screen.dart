import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class AshaProfileScreen extends StatelessWidget {
  const AshaProfileScreen({super.key});

  static const Color royalBlue = Color(0xFF2463EB);

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: royalBlue,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: fs.getUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text("User data not found in Firestore."),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final name = data['Name'] ?? data['name'] ?? "Unknown";
          final role = data['role'] ?? "Unknown";
          final state = data['state'] ?? "-";
          final district = data['District'] ?? data['district'] ?? "-";

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: royalBlue,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 20),

                _infoTile("Name", name),
                _infoTile("Role", role),
                _infoTile("State", state),
                _infoTile("District", district),

                const SizedBox(height: 30),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('water_quality_reports')
                      .snapshots(),
                  builder: (context, snap) {
                    final total = snap.data?.docs.length ?? 0;
                    return _infoTile("Total Water Tests", total.toString());
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoTile(String title, String value) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value),
    );
  }
}
