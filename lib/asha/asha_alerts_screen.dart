import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class AshaAlertsScreen extends StatelessWidget {
  const AshaAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Alerts & Advisories"),
        backgroundColor: Colors.orange,
      ),
      body: StreamBuilder(
        stream: firestore.getAlerts("sent"),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final alerts = snapshot.data!.docs;

          if (alerts.isEmpty) {
            return const Center(child: Text("No alerts"));
          }

          return ListView.builder(
            itemCount: alerts.length,
            itemBuilder: (context, i) {
              final a = alerts[i];
              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.red),
                  title: Text(a['village']),
                  subtitle: Text(a['message']),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
