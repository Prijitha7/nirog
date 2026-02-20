import 'package:flutter/material.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final auth = FirebaseAuthService();
  final firestore = FirestoreService();
  static const Color royalBlue = Color(0xFF2463EB);

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final stateCtrl = TextEditingController();
  final districtCtrl = TextEditingController();

  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final role = ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Join as $role",
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Fill in your details to create your account.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),

            _label("Personal Information"),
            _input(nameCtrl, "Full Name", Icons.person_outline),
            _input(emailCtrl, "Email Address", Icons.email_outlined),
            _input(
              passCtrl,
              "Create Password",
              Icons.lock_outline,
              isPassword: true,
            ),

            _label("Location Details"),
            _input(stateCtrl, "State", Icons.map_outlined),
            _input(districtCtrl, "District", Icons.location_city_outlined),

            const SizedBox(height: 24),

            loading
                ? const Center(
                    child: CircularProgressIndicator(color: royalBlue),
                  )
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: royalBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      setState(() => loading = true);
                      final user = await auth.signup(
                        email: emailCtrl.text,
                        password: passCtrl.text,
                        role: role,
                      );
                      await firestore.saveUserProfile(
                        uid: user!.uid,
                        name: nameCtrl.text,
                        role: role,
                        state: stateCtrl.text,
                        district: districtCtrl.text,
                      );
                      setState(() => loading = false);
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "Complete Signup",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12, top: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.grey,
        fontSize: 13,
      ),
    ),
  );

  Widget _input(
    TextEditingController c,
    String hint,
    IconData icon, {
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        obscureText: isPassword,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          prefixIcon: Icon(icon, color: royalBlue.withOpacity(0.7)),
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}
