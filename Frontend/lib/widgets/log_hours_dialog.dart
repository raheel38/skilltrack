import 'package:flutter/material.dart';
import 'package:skilltrack/database/skillDB.dart';
import 'package:skilltrack/models/skill_model.dart';
import 'package:skilltrack/widgets/goal_timepicker.dart';

class LogHoursDialog extends StatefulWidget {
  final Skills skill;
  const LogHoursDialog({super.key, required this.skill});

  @override
  State<LogHoursDialog> createState() => _LogHoursDialogState();
}

class _LogHoursDialogState extends State<LogHoursDialog> {
  double _selectedHours = 0;
  final SkillDatabase _db = SkillDatabase();

  Future<void> _logHours() async {
    if (_selectedHours <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select time to log!')),
      );
      return;
    }

    try {
      await _db.updateSkillProgress(
        widget.skill,
        widget.skill.ProgressHour + _selectedHours,
      );
      await _db.createSkillLog(widget.skill.id!, _selectedHours);
      if (mounted) Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Logged ${_selectedHours.toStringAsFixed(2)} hours!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error logging hours: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Log Hours for ${widget.skill.skillName}'),
      content: GoalTimePickerField(
        onTimeSelected: (hours, minutes) {
          setState(() {
            _selectedHours = hours + (minutes / 60.0);
          });
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _logHours,
          child: const Text('Log'),
        ),
      ],
    );
  }
}
