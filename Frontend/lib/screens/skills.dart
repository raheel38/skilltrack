import 'package:flutter/material.dart';
import 'package:skilltrack/models/skill_model.dart';
import 'package:skilltrack/database/skillDB.dart';
import 'package:skilltrack/screens/skill_realtime.dart';
import 'package:skilltrack/widgets/add_skill_dialog.dart';
import 'package:skilltrack/widgets/log_hours_dialog.dart';
import 'package:skilltrack/widgets/skill_card.dart';
import 'package:skilltrack/widgets/empty_state_widget.dart';
import 'package:skilltrack/widgets/error_state_widget.dart';

class SkillScreen extends StatefulWidget {
  const SkillScreen({super.key});

  @override
  State<SkillScreen> createState() => _SkillScreenState();
}

class _SkillScreenState extends State<SkillScreen> {
  final SkillDatabase _skillDatabase = SkillDatabase();
  Key _streamKey = UniqueKey();

  void _refreshStream() {
    setState(() => _streamKey = UniqueKey());
  }

  Future<void> _showAddSkillDialog() async {
    final added = await showDialog<bool>(
      context: context,
      builder: (_) => const AddSkillDialog(),
    );
    if (added == true) _refreshStream();
  }

  Future<void> _showLogHoursDialog(Skills skill) async {
    final logged = await showDialog<bool>(
      context: context,
      builder: (_) => LogHoursDialog(skill: skill),
    );
    if (logged == true) _refreshStream();
  }

  Future<void> _deleteSkill(Skills skill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Skill'),
        content: Text('Are you sure you want to delete "${skill.skillName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _skillDatabase.deleteSkill(skill);
              if (mounted) Navigator.pop(context, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      _refreshStream();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Skill deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skill Tracker')),
      body: StreamBuilder<List<Skills>>(
        key: _streamKey,
        stream: _skillDatabase.stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErrorStateWidget(onRetry: _refreshStream);
          }

          final skills = snapshot.data ?? [];
          if (skills.isEmpty) return const EmptyStateWidget();

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: skills.length,
            itemBuilder: (context, index) {
              final skill = skills[index];
              return SkillCard(
                skill: skill,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => SkillTimerScreen(skill: skill)),
                ),
                onLogHours: () => _showLogHoursDialog(skill),
                onDelete: () => _deleteSkill(skill),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSkillDialog,
        label: const Text("Add Skill"),
        icon: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
