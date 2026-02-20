import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class AdminVillageScreen extends StatelessWidget {
  const AdminVillageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final villageId = ModalRoute.of(context)!.settings.arguments as String;
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text("Village Details")),
      body: FutureBuilder(
        future: firestore.getVillage(villageId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final v = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v['name'], style: const TextStyle(fontSize: 22)),
                const SizedBox(height: 10),
                Text("Risk: ${v['risk']}%"),
                Text("Cases: ${v['cases']}"),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/admin/alerts');
                  },
                  child: const Text("Trigger Alert"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
