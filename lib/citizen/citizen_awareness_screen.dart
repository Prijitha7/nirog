import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../models/resource_model.dart';
import 'package:lucide_icons/lucide_icons.dart';

class CitizenAwarenessScreen extends StatelessWidget {
  const CitizenAwarenessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Health Resources",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2463EB),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: fs.getEducationalResources(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No safety tips available yet."));
          }

          final resources = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: resources.length,
            itemBuilder: (context, index) {
              final res = ResourceModel.fromFirestore(resources[index]);
              // Displaying as a List for Citizen view for better readability
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Icon(
                    res.type == 'video'
                        ? LucideIcons.playCircle
                        : LucideIcons.fileText,
                    color: res.type == 'video' ? Colors.blue : Colors.red,
                  ),
                  title: Text(
                    res.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(res.language),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              );
            },
          );
        },
      ),
    );
  }
}
