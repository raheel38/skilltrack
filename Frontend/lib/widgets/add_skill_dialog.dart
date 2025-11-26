import 'package:flutter/material.dart';
import 'package:skilltrack/models/skill_model.dart';
import 'package:skilltrack/database/skillDB.dart';

class AddSkillDialog extends StatefulWidget {
  const AddSkillDialog({super.key});

  @override
  State<AddSkillDialog> createState() => _AddSkillDialogState();
}

class _AddSkillDialogState extends State<AddSkillDialog> {
  final TextEditingController _skillController = TextEditingController();
  final TextEditingController _goalController = TextEditingController();
  final SkillDatabase _db = SkillDatabase();

  @override
  void dispose() {
    _skillController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _addSkill() async {
    final name = _skillController.text.trim();
    if (name.isEmpty) return;

    final goal = int.tryParse(_goalController.text.trim()) ?? 10000;

    final skill = Skills(
      skillName: name,
      goalHour: goal,
      ProgressHour: 0,
      createdAt: DateTime.now(),
    );

    try {
      await _db.createSkill(skill);
      if (mounted) Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Skill added successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding skill: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Skill'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _skillController,
            decoration: const InputDecoration(
              labelText: 'Skill Name',
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF3B8359), width: 2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _goalController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Goal Hours (default 10000)',
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF3B8359), width: 2),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _addSkill, child: const Text('Add')),
      ],
    );
  }
}
