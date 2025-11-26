import 'package:flutter/material.dart';
import 'package:skilltrack/database/skillDB.dart';
import 'package:skilltrack/models/skill_model.dart';
import 'package:skilltrack/screens/skillprogress.dart';

class SkillHeatmap extends StatelessWidget {
  final SkillDatabase skillDb;

  const SkillHeatmap({super.key, required this.skillDb});

  // Builds a map of day -> hours logged (clamped 1-5)
  Future<Map<int, int>> buildMonthData(int skillId) async {
    final logs = await skillDb.getSkillLogs(skillId);
    final now = DateTime.now();
    final Map<int, int> data = {};

    for (final log in logs) {
      final date = log.date.toLocal();
      if (date.year == now.year && date.month == now.month) {
        final day = date.day;
        final hours = log.hours.toInt().clamp(1, 5);
        data[day] = (data[day] ?? 0) + hours;
      }
    }
    return data;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Skills>>(
      stream: skillDb.stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No skills added yet.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        final skillList = snapshot.data!;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.95,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: skillList.length,
          itemBuilder: (context, index) {
            final skill = skillList[index];

            return FutureBuilder<Map<int, int>>(
              future: buildMonthData(skill.id!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final dayData = snapshot.data!;
                final now = DateTime.now();
                final firstDayOfMonth = DateTime(now.year, now.month, 1);
                final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

                // Correct first day offset: Monday = 0, Sunday = 6
                final startWeekday = firstDayOfMonth.weekday - 1;

                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SkillProgress(skill: skill),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Skill name
                          Text(
                            skill.skillName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Weekday headers
                          const Row(
                            children: const [
                              Expanded(
                                  child: Center(
                                      child: Text('Mon',
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey)))),
                              Expanded(
                                  child: Center(
                                      child: Text('Tue',
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey)))),
                              Expanded(
                                  child: Center(
                                      child: Text('Wed',
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey)))),
                              Expanded(
                                  child: Center(
                                      child: Text('Thu',
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey)))),
                              Expanded(
                                  child: Center(
                                      child: Text('Fri',
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey)))),
                              Expanded(
                                  child: Center(
                                      child: Text('Sat',
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey)))),
                              Expanded(
                                  child: Center(
                                      child: Text('Sun',
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey)))),
                            ],
                          ),
                          const SizedBox(height: 2),

                          // Heatmap grid
                          Expanded(
                            child: GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                crossAxisSpacing: 4,
                                mainAxisSpacing: 4,
                              ),
                              itemCount: daysInMonth + startWeekday,
                              itemBuilder: (context, i) {
                                if (i < startWeekday) {
                                  return const SizedBox(); // empty placeholder
                                }

                                final day = i - startWeekday + 1;
                                final intensity = dayData[day] ?? 0;

                                final color = intensity == 0
                                    ? Colors.grey[200]
                                    : Color.lerp(
                                        const Color(0xFF2EB206),
                                        const Color.fromARGB(
                                            255, 201, 239, 199),
                                        1 - (intensity / 5),
                                      );

                                return Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '$day',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: intensity == 0
                                          ? Colors.black54
                                          : Colors.white,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
