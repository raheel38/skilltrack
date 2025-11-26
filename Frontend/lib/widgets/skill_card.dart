import 'package:flutter/material.dart';
import 'package:skilltrack/models/skill_model.dart';

class SkillCard extends StatelessWidget {
  final Skills skill;
  final VoidCallback onTap;
  final VoidCallback onLogHours;
  final VoidCallback onDelete;

  const SkillCard({
    super.key,
    required this.skill,
    required this.onTap,
    required this.onLogHours,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (skill.ProgressHour / skill.goalHour).clamp(0.0, 1.0);
    final remaining =
        (skill.goalHour - skill.ProgressHour).clamp(0, skill.goalHour);
    final percent = (progress * 100).toStringAsFixed(1);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              // 🧠 Skill information section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(skill.skillName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: progress),
                      duration: const Duration(milliseconds: 400),
                      builder: (context, value, child) {
                        return SizedBox(
                          height: 8,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: value,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                value >= 1
                                    ? Colors.green
                                    : const Color(0xFFA77517),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "${skill.ProgressHour.toStringAsFixed(1)}h / ${skill.goalHour.toStringAsFixed(1)}h • ${remaining.toStringAsFixed(1)}h left",
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      "$percent% complete",
                      style: TextStyle(
                        fontSize: 11,
                        color: progress >= 1 ? Colors.green : Colors.grey[600],
                        fontWeight:
                            progress >= 1 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),

              // ➕ and 🗑️ buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.add, color: Color(0xFFA77517)),
                    onPressed: onLogHours,
                    tooltip: "Log hours",
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete,
                        color: Color.fromARGB(255, 37, 166, 63)),
                    onPressed: onDelete,
                    tooltip: "Delete skill",
                  ),
                  // ➡️ Navigation arrow
                  const Icon(Icons.arrow_forward_ios_rounded,
                      color: Colors.grey, size: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
