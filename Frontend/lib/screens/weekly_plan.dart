import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:skilltrack/services/ai_services.dart';
import 'package:skilltrack/database/skillDB.dart';
import 'package:skilltrack/models/skill_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;

class WeeklyPlanPage extends StatefulWidget {
  const WeeklyPlanPage({super.key});

  @override
  _WeeklyPlanPageState createState() => _WeeklyPlanPageState();
}

class _WeeklyPlanPageState extends State<WeeklyPlanPage> {
  final ApiService api = ApiService();
  final supabase = Supabase.instance.client;
  final SkillDatabase skillDB = SkillDatabase();

  String? _plan;
  bool _loading = false;
  List<Map<String, dynamic>> _savedPlans = [];
  List<Skills> _skills = [];
  String? _selectedSkill; // <-- NEW: selected skill

  @override
  void initState() {
    super.initState();
    _loadSavedPlans();
    _loadSkills(); // <-- NEW: load skills for dropdown
  }

  // --- Load skills for dropdown ---
  Future<void> _loadSkills() async {
    _skills = await skillDB.getAllSkills();
    if (_skills.isNotEmpty) _selectedSkill = _skills.first.skillName;
    setState(() {});
  }

  // --- Fetch AI-generated plan ---
  Future<void> _fetchPlan() async {
    if (_selectedSkill == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a skill first!")),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final session = supabase.auth.currentSession;
      if (session == null) throw Exception("User not logged in");

      final token = session.accessToken;

      final response = await http.post(
        Uri.parse("http://127.0.0.1:5000/weekly_plan"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"skill_name": _selectedSkill}),
      );

      if (response.statusCode == 200) {
        _plan = jsonDecode(response.body)["plan"];
      } else {
        _plan = "Error: ${response.body}";
      }
    } catch (e) {
      _plan = "Error: $e";
    } finally {
      setState(() => _loading = false);
    }
  }

  // --- Save plan ---
  Future<void> _savePlan() async {
    if (_plan == null || _plan!.isEmpty) return;
    try {
      await supabase.from('weekly_plans').insert({
        'plan_text': _plan,
        'created_at': DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Plan saved successfully!")),
      );

      await _loadSavedPlans();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving plan: $e")),
      );
    }
  }

  // --- Load saved plans ---
  Future<void> _loadSavedPlans() async {
    try {
      final response = await supabase
          .from('weekly_plans')
          .select()
          .order('created_at', ascending: false);
      setState(() {
        _savedPlans = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      debugPrint("Error loading saved plans: $e");
    }
  }

  // --- Delete plan ---
  Future<void> _deletePlan(int id) async {
    try {
      await supabase.from('weekly_plans').delete().eq('id', id);
      await _loadSavedPlans();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Plan deleted.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting plan: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weekly Plan"),
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // --- Saved Plans Section ---
                  const Text(
                    "Saved Weekly Plans",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 59, 131, 89),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _savedPlans.isEmpty
                      ? const Text(
                          "No saved plans yet. Generate one below!",
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        )
                      : Column(
                          children: _savedPlans.map((plan) {
                            return Card(
                              elevation: 4,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      plan['plan_text'],
                                      style: const TextStyle(
                                          fontSize: 15, height: 1.4),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          plan['created_at']
                                              .toString()
                                              .replaceAll('T', ' ')
                                              .split('.')[0],
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red),
                                          onPressed: () =>
                                              _deletePlan(plan['id']),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                  const SizedBox(height: 30),

                  // --- Generate Plan Section ---
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                          color: Colors.black.withOpacity(0.1),
                        )
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Generate a New Weekly Plan",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color.fromARGB(255, 59, 131, 89),
                          ),
                        ),

                        // --- Skill Dropdown ---
                        const Text(
                          "Select a Skill:",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        DropdownButton<String>(
                          value: _selectedSkill,
                          isExpanded: true,
                          items: _skills
                              .map((skill) => DropdownMenuItem(
                                    value: skill.skillName,
                                    child: Text(skill.skillName),
                                  ))
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedSkill = val),
                        ),

                        const SizedBox(height: 14),
                        _plan == null
                            ? const Text(
                                "Tap below to generate your AI weekly plan!",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              )
                            : Text(
                                _plan!,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.4,
                                  color: Colors.black87,
                                ),
                              ),
                        const SizedBox(height: 20),
                        Center(
                          child: Wrap(
                            spacing: 12,
                            children: [
                              ElevatedButton.icon(
                                onPressed: _fetchPlan,
                                icon: const Icon(Icons.refresh,
                                    color: Colors.white),
                                label: const Text(
                                  "Generate",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color.fromARGB(255, 59, 131, 89),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _plan != null ? _savePlan : null,
                                icon: const Icon(Icons.bookmark,
                                    color: Colors.white),
                                label: const Text(
                                  "Save Plan",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color.fromARGB(255, 59, 131, 89),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
