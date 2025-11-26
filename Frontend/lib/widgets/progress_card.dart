import 'dart:math';
import 'package:flutter/material.dart';

class ProgressCard extends StatelessWidget {
  final double totalHours;
  final double goalHours;

  ProgressCard({super.key, required this.totalHours, this.goalHours = 100});

  final List<String> quotes = [
    "Small steps each day lead to big results.",
    "Discipline beats motivation every time.",
    "Keep showing up — consistency is the real superpower.",
    "Progress, not perfection.",
    "Each day is a chance to improve."
  ];

  @override
  Widget build(BuildContext context) {
    final progress = (totalHours / goalHours).clamp(0.0, 1.0);
    final randomQuote = quotes[Random().nextInt(quotes.length)];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromARGB(255, 230, 240, 227),
              Color.fromARGB(255, 204, 224, 196)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Total Skill Progress',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF3B8359),
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation(Color(0xFF65AA4A)),
            ),
            const SizedBox(height: 8),
            Text(
              '${totalHours.toStringAsFixed(1)}h practiced of ${goalHours.toStringAsFixed(0)}h goal',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Color(0xFF3B8359),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '“$randomQuote”',
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
