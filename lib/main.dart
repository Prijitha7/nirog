import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app_router.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    // Native compilation for Firebase can take time on the first run
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const SentinelApp());
  } catch (e) {
    debugPrint("Build Error: $e");
    runApp(const SentinelApp());
  }
}

class SentinelApp extends StatelessWidget {
  const SentinelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SentinelSV2',
      debugShowCheckedModeBanner: false,
      initialRoute: '/role',
      onGenerateRoute: AppRouter.generateRoute,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF2463EB), // Royal Blue
      ),
    );
  }
}
