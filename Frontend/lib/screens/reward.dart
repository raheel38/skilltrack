import 'package:flutter/material.dart';
import 'package:skilltrack/database/skillDB.dart';

class AwardsScreen extends StatefulWidget {
  const AwardsScreen({super.key});

  @override
  State<AwardsScreen> createState() => _AwardsScreenState();
}

class _AwardsScreenState extends State<AwardsScreen> {
  final SkillDatabase _skillDatabase = SkillDatabase();
  double _totalHours = 0;
  bool _isLoading = true;

  final List<Map<String, dynamic>> _awards = [
    {
      'name': 'First Step',
      'hours': 1,
      'icon': Icons.directions_walk,
      'desc': 'Every journey begins with one hour.',
    },
    {
      'name': 'Beginner',
      'hours': 10,
      'icon': Icons.star_border,
      'desc': 'You’ve started your learning journey!',
    },
    {
      'name': 'Learner',
      'hours': 50,
      'icon': Icons.school,
      'desc': 'You’re building consistent habits!',
    },
    {
      'name': 'Dedicated',
      'hours': 100,
      'icon': Icons.bolt,
      'desc': 'Your dedication is paying off!',
    },
    {
      'name': 'Skilled',
      'hours': 250,
      'icon': Icons.star_half,
      'desc': 'You’re becoming skilled at your craft.',
    },
    {
      'name': 'Advanced',
      'hours': 500,
      'icon': Icons.rocket_launch,
      'desc': 'Halfway to mastery. Keep going!',
    },
    {
      'name': 'Expert',
      'hours': 1000,
      'icon': Icons.emoji_events,
      'desc': 'You’ve reached expert level!',
    },
    {
      'name': 'Master',
      'hours': 5000,
      'icon': Icons.workspace_premium,
      'desc': 'True mastery takes patience.',
    },
    {
      'name': 'Legend',
      'hours': 10000,
      'icon': Icons.military_tech,
      'desc': 'You’re a legend among learners!',
    },
    {
      'name': 'Immortal',
      'hours': 20000,
      'icon': Icons.auto_awesome,
      'desc': 'Your dedication knows no bounds.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadTotalHours();
  }

  /// ✅ Calculates total hours internally (but not shown)
  Future<void> _loadTotalHours() async {
    try {
      final skills = await _skillDatabase.getAllSkills();
      double total = 0;

      for (final skill in skills) {
        final logs = await _skillDatabase.getSkillLogs(skill.id!);
        for (final log in logs) {
          total += log.hours;
        }
      }

      setState(() {
        _totalHours = total;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading total hours: $e');
      setState(() => _isLoading = false);
    }
  }

  Color _awardColor(bool unlocked, BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    return unlocked ? theme.primary : theme.outline.withOpacity(0.4);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Awards'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemCount: _awards.length,
                itemBuilder: (context, index) {
                  final award = _awards[index];
                  final unlocked = _totalHours >= award['hours'];
                  final progressToNext = unlocked
                      ? 1.0
                      : (_totalHours / award['hours']).clamp(0.0, 1.0);

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _awardColor(unlocked, context),
                        width: unlocked ? 2.5 : 1.0,
                      ),
                      boxShadow: unlocked
                          ? [
                              BoxShadow(
                                color:
                                    theme.colorScheme.primary.withOpacity(0.2),
                                blurRadius: 10,
                                spreadRadius: 2,
                              )
                            ]
                          : [],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            award['icon'],
                            size: 48,
                            color: unlocked
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline.withOpacity(0.5),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            award['name'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: unlocked
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outline,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (unlocked)
                            Text(
                              "Unlocked!",
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.secondary,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          else
                            Text(
                              "${award['hours']}h required",
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    theme.colorScheme.outline.withOpacity(0.7),
                              ),
                            ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: progressToNext,
                            minHeight: 5,
                            borderRadius: BorderRadius.circular(3),
                            color: unlocked
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline.withOpacity(0.3),
                            backgroundColor: theme.colorScheme.surfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            award['desc'],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
