import 'package:flutter/material.dart';
import 'package:skilltrack/database/skillDB.dart';
import 'package:skilltrack/widgets/progress_card.dart';
import 'package:skilltrack/widgets/section_header.dart';
import 'package:skilltrack/widgets/skill_heatmap.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SkillDatabase db = SkillDatabase();
  double totalHours = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSkillData();
  }

  Future<void> loadSkillData() async {
    final allSkills = await db.getAllSkills();
    double sum = 0;
    for (final skill in allSkills) {
      sum += (skill.ProgressHour ?? 0);
    }

    setState(() {
      totalHours = sum;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadSkillData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SectionHeader(
                    title: 'Your Skills',
                    icon: Icons.bar_chart,
                  ),
                  const SizedBox(height: 8),
                  ProgressCard(totalHours: totalHours),
                  const SizedBox(height: 24),
                  const SectionHeader(
                    title: 'Skill Consistency',
                    icon: Icons.track_changes,
                  ),
                  const SizedBox(height: 12),
                  SkillHeatmap(skillDb: db),
                ],
              ),
            ),
    );
  }
}
