import 'package:cloud_firestore/cloud_firestore.dart';
// lib/models/resource_model.dart

class ResourceModel {
  final String title;
  final String type; // 'video', 'pdf', or 'link'
  final String? link; // Added for YouTube or external URLs
  final String language;
  final DateTime createdAt;

  ResourceModel({
    required this.title,
    required this.type,
    this.link,
    required this.language,
    required this.createdAt,
  });

  factory ResourceModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ResourceModel(
      title: data['title'] ?? '',
      type: data['type'] ?? 'pdf',
      link: data['link'], // Fetch the link from Firestore
      language: data['language'] ?? 'English',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
