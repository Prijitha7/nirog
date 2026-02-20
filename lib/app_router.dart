import 'package:flutter/material.dart';

import 'auth/role_selection_screen.dart';
import 'auth/login_screen.dart';
import 'auth/signup_screen.dart';

import 'admin/admin_dashboard_screen.dart';
import 'admin/admin_alerts_screen.dart';
import 'admin/admin_compose_alert_screen.dart';
import 'admin/admin_village_screen.dart';
import 'admin/resource_management_screen.dart';
import 'admin/admin_profile_screen.dart';

import 'asha/asha_dashboard_screen.dart';
import 'asha/asha_health_entry_screen.dart';
import 'asha/asha_alerts_screen.dart';

import 'citizen/citizen_awareness_screen.dart';
import 'citizen/citizen_home_screen.dart';
import 'citizen/citizen_community_dashboard.dart';
import 'citizen/citizen_report_screen.dart';
import 'citizen/citizen_waterchecker_screen.dart';

class AppRouter {
  static Route generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // -------- AUTH --------
      case '/role':
        return MaterialPageRoute(builder: (_) => const RoleSelectionScreen());

      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );

      case '/signup':
        return MaterialPageRoute(
          builder: (_) => const SignupScreen(),
          settings: settings,
        );

      // -------- ADMIN --------
      case '/admin':
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());

      case '/admin/profile':
        return MaterialPageRoute(builder: (_) => const AdminProfileScreen());

      case '/admin/resources':
        return MaterialPageRoute(
          builder: (_) => const ResourceManagementScreen(),
        );

      case '/admin/alerts':
        return MaterialPageRoute(builder: (_) => const AdminAlertsScreen());

      case '/admin/compose':
        return MaterialPageRoute(
          builder: (_) => const AdminComposeAlertScreen(),
        );

      case '/admin/village':
        return MaterialPageRoute(
          builder: (_) => const AdminVillageScreen(),
          settings: settings,
        );

      // -------- ASHA --------
      case '/asha':
        return MaterialPageRoute(builder: (_) => const AshaDashboardScreen());

      case '/asha/health':
        return MaterialPageRoute(builder: (_) => const AshaHealthEntryScreen());

      case '/asha/alerts':
        return MaterialPageRoute(builder: (_) => const AshaAlertsScreen());

      // -------- CITIZEN --------
      case '/citizen':
        return MaterialPageRoute(builder: (_) => const CitizenHomeScreen());

      case '/citizen/community':
        return MaterialPageRoute(
          builder: (_) => const CitizenCommunityDashboard(),
        );

      case '/citizen/checker':
        return MaterialPageRoute(
          builder: (_) => const CitizenWaterCheckerScreen(),
        );

      case '/citizen/report':
        return MaterialPageRoute(builder: (_) => const CitizenReportScreen());

      case '/citizen/awareness':
        return MaterialPageRoute(
          builder: (_) => const CitizenAwarenessScreen(),
        );

      // -------- FALLBACK --------
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Page Not Found', style: TextStyle(fontSize: 18)),
            ),
          ),
        );
    }
  }
}
