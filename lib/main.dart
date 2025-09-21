// lib/main.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vibana/constants.dart'; // Your Supabase keys
import 'package:vibana/core/theme/vibana_theme.dart';
import 'package:vibana/core/navigation/auth_gate.dart'; // Import AuthGate

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnnonKey,
  );
  print("Supabase initialized in main.dart");

  runApp(
    const ProviderScope(
      child: VibanaApp(),
    ),
  );
}

class VibanaApp extends ConsumerWidget {
  const VibanaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Vibana',
      debugShowCheckedModeBanner: false,
      theme: VibanaTheme.lightTheme,
      darkTheme: VibanaTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const AuthGate(), // <<< Use AuthGate as the home
      // Define named routes if you plan to use Navigator.pushNamed for other parts of the app later
      // For now, auth screens will use MaterialPageRoute for simplicity.
      // routes: {
      //   '/profile': (context) => const ProfileScreen(), // Example
      // },
    );
  }
}

