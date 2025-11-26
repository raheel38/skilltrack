import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  final String baseUrl = "http://127.0.0.1:5000";

  /// Fetch weekly plan from AI backend for a given skill
  Future<String> getWeeklyPlan({required String skill}) async {
    final supabase = Supabase.instance.client;
    final session = supabase.auth.currentSession;

    if (session == null) {
      throw Exception("User not logged in");
    }

    final token = session.accessToken;

    final response = await http.post(
      Uri.parse("$baseUrl/weekly_plan"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "skill": skill, // send selected skill to backend
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["plan"];
    } else {
      throw Exception("Failed to fetch plan: ${response.body}");
    }
  }
}
