import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =========================================================
  // ================= AUTH & USER PROFILE ===================
  // =========================================================

  Future<DocumentSnapshot> getUserData() async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("No user logged in");
    return _db.collection('users').doc(user.uid).get();
  }

  Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String role,
    required String state,
    required String district,
  }) async {
    await _db.collection("users").doc(uid).set({
      "name": name,
      "role": role,
      "state": state,
      "district": district,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  Future<String> getUserRole(String uid) async {
    final doc = await _db.collection("users").doc(uid).get();
    return doc.data()?["role"] ?? "CITIZEN";
  }

  // =========================================================
  // ================= DASHBOARD STATISTICS ==================
  // =========================================================

  Stream<Map<String, int>> getLiveDashboardStats() {
    return _db.collection('health_reports').snapshots().map((snapshot) {
      int activeCases = snapshot.docs.length;
      final Set<String> affectedAreas = {};

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        affectedAreas.add(data['location'] ?? 'Unknown');
      }

      return {
        'activeCases': activeCases,
        'affectedAreas': affectedAreas.length,
      };
    });
  }

  // =========================================================
  // ================= HEALTH REPORTING ======================
  // =========================================================

  Future<void> saveFullHealthReport({
    required String patientName,
    required int age,
    required String gender,
    required String contact,
    required String location,
    required List<String> symptoms,
    required String duration,
    required String waterSource,
    required String severity,
  }) async {
    await _db.collection('health_reports').add({
      'patientName': patientName,
      'age': age,
      'gender': gender,
      'contact': contact,
      'location': location,
      'symptoms': symptoms,
      'duration': duration,
      'waterSource': waterSource,
      'severity': severity,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================================================
  // ================= DISEASE TREND DATA ====================
  // =========================================================

  Stream<QuerySnapshot> getDiseaseTrends() {
    return _db
        .collection('health_reports')
        .where('createdAt', isNotEqualTo: null)
        .orderBy('createdAt')
        .snapshots();
  }

  Stream<QuerySnapshot> getDiseaseTrendsByDistrict(String district) {
    return _db
        .collection('health_reports')
        .where('location', isEqualTo: district)
        .where('createdAt', isNotEqualTo: null)
        .orderBy('createdAt')
        .snapshots();
  }

  // =========================================================
  // ================= EDUCATIONAL RESOURCES =================
  // =========================================================

  Stream<QuerySnapshot> getEducationalResources() {
    return _db
        .collection('resources')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> addResource({
    required String title,
    required String type,
    required String url,
    required String language,
  }) async {
    await _db.collection('resources').add({
      'title': title,
      'type': type,
      'url': url,
      'language': language,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> uploadResource({
    required String title,
    required String type,
    String? link,
  }) async {
    await _db.collection('resources').add({
      'title': title,
      'type': type,
      'link': link,
      'language': 'Multilingual',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================================================
  // ================= ALERTS SYSTEM =========================
  // =========================================================

  Stream<QuerySnapshot> getAlerts(String status) {
    return _db
        .collection('alerts')
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> sendAlert({
    required String village,
    required String message,
    required int aiScore,
  }) async {
    await _db.collection('alerts').add({
      'village': village,
      'message': message,
      'aiScore': aiScore,
      'status': 'sent',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// ✅ COMBINED FROM SECOND SERVICE (NO CHANGES)
  Future<void> updateStatus(String docId, String newStatus) async {
    await _db.collection('alerts').doc(docId).update({'status': newStatus});
  }

  // =========================================================
  // ================= VILLAGE MONITORING ====================
  // =========================================================

  Stream<QuerySnapshot> getVillages() {
    return _db.collection('villages').snapshots();
  }

  Future<DocumentSnapshot> getVillage(String id) {
    return _db.collection('villages').doc(id).get();
  }

  // =========================================================
  // ================= WATER QUALITY =========================
  // =========================================================

  Future<void> saveWaterQualityReport({
    required String name,
    required String ph,
    required String turbidity,
    required bool isSafe,
  }) async {
    await _db.collection('water_quality_reports').add({
      'name': name,
      'ph': ph,
      'turbidity': turbidity,
      'isSafe': isSafe,
      'status': isSafe ? "SAFE" : "UNSAFE",
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<Map<String, int>> getWaterDashboardStats() {
    return _db.collection('water_quality_reports').snapshots().map((snapshot) {
      int totalSources = snapshot.docs.length;

      int unsafeCount = snapshot.docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['isSafe'] == false;
      }).length;

      return {'sourcesTested': totalSources, 'criticalAlerts': unsafeCount};
    });
  }

  Stream<QuerySnapshot> getLatestWaterReports() {
    return _db
        .collection('water_quality_reports')
        .orderBy('createdAt', descending: true)
        .limit(2)
        .snapshots();
  }

  // =========================================================
  // ================= COMMUNITY REPORTS =====================
  // =========================================================

  Stream<QuerySnapshot> getCommunityReports() {
    return _db
        .collection('community_reports')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> sendCommunityReport({
    required String type,
    required String description,
    required String location,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("User not logged in");

    await _db.collection('community_reports').add({
      'reporterUid': user.uid,
      'type': type,
      'description': description,
      'location': location,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
