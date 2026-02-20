import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class AshaNotificationsScreen extends StatelessWidget {
  const AshaNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text("Alerts")),
      body: StreamBuilder<QuerySnapshot>(
        stream: fs.getAlerts("sent"),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return ListTile(
                leading: const Icon(Icons.warning, color: Colors.red),
                title: Text(data['village']),
                subtitle: Text(data['message']),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
