import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/firestore_service.dart';
import '../models/resource_model.dart';

class AshaResourcesScreen extends StatelessWidget {
  const AshaResourcesScreen({super.key});

  static const Color royalBlue = Color(0xFF2463EB);

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Educational Resources",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: royalBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plusCircle),
            onPressed: () => _showUploadDialog(context, fs),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: fs.getEducationalResources(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: royalBlue),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState(context, fs);
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final resource = ResourceModel.fromFirestore(
                snapshot.data!.docs[index],
              );
              return _ResourceCard(resource: resource);
            },
          );
        },
      ),
    );
  }

  // ================= EMPTY STATE =================
  Widget _buildEmptyState(BuildContext context, FirestoreService fs) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.fileX, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            "No resources uploaded yet.",
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _showUploadDialog(context, fs),
            child: const Text("Upload First Content"),
          ),
        ],
      ),
    );
  }

  // ================= UPLOAD DIALOG =================
  void _showUploadDialog(BuildContext context, FirestoreService fs) {
    final titleCtrl = TextEditingController();
    final linkCtrl = TextEditingController();

    String selectedType = 'pdf';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Upload Content"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: "Title"),
              ),
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: selectedType,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'pdf', child: Text("PDF Guide")),
                  DropdownMenuItem(value: 'video', child: Text("Video File")),
                  DropdownMenuItem(
                    value: 'link',
                    child: Text("YouTube / Web Link"),
                  ),
                ],
                onChanged: (val) => setState(() => selectedType = val!),
              ),
              if (selectedType == 'link') ...[
                const SizedBox(height: 10),
                TextField(
                  controller: linkCtrl,
                  decoration: const InputDecoration(
                    labelText: "Paste Link (YouTube)",
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.isEmpty) return;

                await fs.uploadResource(
                  title: titleCtrl.text.trim(),
                  type: selectedType,
                  link: selectedType == 'link' ? linkCtrl.text.trim() : null,
                );

                Navigator.pop(context);
              },
              child: const Text("Upload"),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= RESOURCE CARD =================
class _ResourceCard extends StatelessWidget {
  final ResourceModel resource;
  const _ResourceCard({required this.resource});

  // 🔥 ACTUAL LINK OPENER
  Future<void> _openLink(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid link")));
      return;
    }

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Could not open link")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color categoryColor = resource.type == 'link'
        ? Colors.orange
        : resource.type == 'video'
        ? const Color(0xFF2463EB)
        : const Color(0xFFEF4444);

    final IconData icon = resource.type == 'link'
        ? LucideIcons.link
        : resource.type == 'video'
        ? LucideIcons.playCircle
        : LucideIcons.fileText;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: categoryColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 40),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  resource.language,
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(32),
                    side: BorderSide(color: categoryColor),
                  ),
                  onPressed: () {
                    if (resource.type == 'link' &&
                        resource.link != null &&
                        resource.link!.isNotEmpty) {
                      _openLink(context, resource.link!);
                    }
                  },
                  child: Text(
                    "View",
                    style: TextStyle(color: categoryColor, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
