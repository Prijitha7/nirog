import 'package:flutter/material.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});
  static const Color royalBlue = Color(0xFF2463EB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.health_and_safety_rounded,
                size: 100,
                color: royalBlue,
              ),
              const SizedBox(height: 24),
              const Text(
                "NirogAi",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Select your access level to proceed",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              _roleButton(
                context,
                "ADMIN",
                Icons.admin_panel_settings_outlined,
              ),
              _roleButton(context, "ASHA", Icons.medical_services_outlined),
              _roleButton(context, "CITIZEN", Icons.people_outline),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleButton(BuildContext context, String role, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 64),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () =>
            Navigator.pushNamed(context, "/login", arguments: role),
        child: Row(
          children: [
            Icon(icon, color: royalBlue),
            const SizedBox(width: 16),
            Text(
              role,
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
