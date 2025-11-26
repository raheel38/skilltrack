import 'dart:async';
import 'package:flutter/material.dart';
import 'package:skilltrack/models/skill_model.dart';
import 'package:skilltrack/database/skillDB.dart';

class SkillTimerScreen extends StatefulWidget {
  final Skills skill;
  const SkillTimerScreen({super.key, required this.skill});

  @override
  State<SkillTimerScreen> createState() => _SkillTimerScreenState();
}

class _SkillTimerScreenState extends State<SkillTimerScreen> {
  final SkillDatabase _skillDatabase = SkillDatabase();
  Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  // practice history (from DB)
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    try {
      final logs = await _skillDatabase.getSkillLogs(widget.skill.id!);
      setState(() {
        history = logs
            .map((log) => {
                  "date": log.date,
                  "hours": log.hours,
                })
            .toList();

        // newest first
        history.sort(
            (a, b) => (b["date"] as DateTime).compareTo(a["date"] as DateTime));
      });
    } catch (e) {
      print("Error loading logs: $e");
    }
  }

  void _startTimer() {
    setState(() {
      _stopwatch.start();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {
          _elapsed = _stopwatch.elapsed;
        });
      });
    });
  }

  void _pauseTimer() {
    setState(() {
      _stopwatch.stop();
      _timer?.cancel();
    });
  }

  Future<void> _stopTimer() async {
    _stopwatch.stop();
    _timer?.cancel();

    final practicedHours = _elapsed.inSeconds / 3600.0;

    if (practicedHours >= 0.01) {
      try {
        await _skillDatabase.updateSkillProgress(
          widget.skill,
          widget.skill.ProgressHour + practicedHours,
        );

        await _skillDatabase.createSkillLog(
          widget.skill.id!,
          practicedHours,
        );

        await _loadLogs(); // refresh logs

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text("Logged ${practicedHours.toStringAsFixed(2)} hours!"),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error logging practice: $e")),
          );
        }
      }
    }

    setState(() {
      _elapsed = Duration.zero;
      _stopwatch.reset();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final h = twoDigits(_elapsed.inHours);
    final m = twoDigits(_elapsed.inMinutes.remainder(60));
    final s = twoDigits(_elapsed.inSeconds.remainder(60));

    final remaining = (widget.skill.goalHour - widget.skill.ProgressHour)
        .clamp(0, widget.skill.goalHour);
    final progress = widget.skill.ProgressHour / widget.skill.goalHour;
    final progressPercentage = (progress * 100).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.skill.skillName),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Timer + Progress card
          Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "$h:$m:$s",
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 167, 117, 23),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 8,
                      child: LinearProgressIndicator(
                        value: progress.clamp(0, 1),
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color.fromARGB(255, 167, 117, 23),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${widget.skill.ProgressHour.toStringAsFixed(1)}h / ${widget.skill.goalHour}h • ${remaining.toStringAsFixed(1)}h left",
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    "$progressPercentage% complete",
                    style: TextStyle(
                      fontSize: 11,
                      color: progress >= 1.0 ? Colors.green : Colors.grey[600],
                      fontWeight:
                          progress >= 1.0 ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _stopwatch.isRunning
                          ? ElevatedButton.icon(
                              onPressed: _pauseTimer,
                              icon: const Icon(Icons.pause),
                              label: const Text("Pause"),
                            )
                          : ElevatedButton.icon(
                              onPressed: _startTimer,
                              icon: const Icon(Icons.play_arrow),
                              label: const Text("Start"),
                            ),
                      ElevatedButton.icon(
                        onPressed: _stopTimer,
                        icon: const Icon(Icons.stop),
                        label: const Text("Stop & Log"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 167, 117, 23),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Practice history
          if (history.isNotEmpty) ...[
            const Text(
              "History",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...history.map((log) {
              final date =
                  (log["date"] as DateTime).toLocal().toString().split(".")[0];
              final hrs = log["hours"] as double;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: const Icon(Icons.check_circle,
                      color: Color.fromARGB(255, 167, 117, 23)),
                  title: Text(date),
                  subtitle: Text("+${hrs.toStringAsFixed(2)} hours"),
                ),
              );
            }),
          ] else
            const Text("No practice logs yet."),
        ],
      ),
    );
  }
}
