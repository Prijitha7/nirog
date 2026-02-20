import 'package:flutter/material.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final auth = FirebaseAuthService();
  final firestore = FirestoreService();
  static const Color royalBlue = Color(0xFF2463EB);

  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final role =
        (ModalRoute.of(context)?.settings.arguments as String?) ?? "CITIZEN";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_person_rounded, size: 80, color: royalBlue),
              const SizedBox(height: 16),
              Text(
                "$role Login",
                style: const TextStyle(
                  fontSize: 28,
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Welcome back! Please enter your details.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 40),

              _buildTextField(emailCtrl, "Email Address", Icons.email_outlined),
              _buildTextField(
                passCtrl,
                "Password",
                Icons.lock_outline,
                isPassword: true,
              ),

              const SizedBox(height: 24),

              loading
                  ? const CircularProgressIndicator(color: royalBlue)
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
                        try {
                          setState(() => loading = true);
                          final user = await auth.login(
                            email: emailCtrl.text.trim(),
                            password: passCtrl.text.trim(),
                          );
                          final userRole = await firestore.getUserRole(
                            user!.uid,
                          );
                          setState(() => loading = false);
                          _navigateByRole(context, userRole);
                        } catch (e) {
                          setState(() => loading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      child: const Text(
                        "Sign In",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? "),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      "/signup",
                      arguments: role,
                    ),
                    child: const Text(
                      "Create Account",
                      style: TextStyle(
                        color: royalBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateByRole(BuildContext context, String role) {
    if (role == "ADMIN") {
      Navigator.pushReplacementNamed(context, "/admin");
    } else if (role == "ASHA") {
      Navigator.pushReplacementNamed(context, "/asha");
    } else {
      Navigator.pushReplacementNamed(context, "/citizen");
    }
  }

  Widget _buildTextField(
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
          prefixIcon: Icon(icon, color: Colors.grey),
          hintText: hint,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: royalBlue, width: 2),
          ),
        ),
      ),
    );
  }
}
