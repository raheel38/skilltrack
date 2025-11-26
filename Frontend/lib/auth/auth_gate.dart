/*
AUTH GATE : continuoursly listens for auth state changes 

----------------------------------------------------------
unauthorized -> login
authorized -> home
*/
import 'package:flutter/material.dart';
import 'package:skilltrack/screens/login.dart';
import 'package:skilltrack/shell/tabs.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      // Listen for auth state changes
      stream: Supabase.instance.client.auth.onAuthStateChange,
      //build appropriate page based on auth state
      builder: (context, snapshot) {
        //loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          // While waiting for auth state, show a loading indicator
          return const Center(child: CircularProgressIndicator());
        }
        //check if there is a valid session currently
        final session = snapshot.hasData ? snapshot.data!.session : null;
        if (session != null) {
          return TabsScreen();
        } else {
          return LoginScreen();
        }
      },
    );
  }
}
