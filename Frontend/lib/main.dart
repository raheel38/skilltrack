import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:skilltrack/auth/auth_gate.dart';

void main() async {
  await Supabase.initialize(
    url: 'https://zvlakxoirtrfluidfffz.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp2bGFreG9pcnRyZmx1aWRmZmZ6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTM2Mjg1MzksImV4cCI6MjA2OTIwNDUzOX0.ORPUJKk9pk-KOmV99SKakqjOr8ONSYaoEyHw_0BrRQo',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(255, 106, 163, 84)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}
