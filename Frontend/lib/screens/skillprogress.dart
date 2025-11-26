import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
import 'package:skilltrack/models/skill_model.dart';
import 'package:skilltrack/database/skillDB.dart';

class SkillProgress extends StatefulWidget {
  final Skills skill;

  const SkillProgress({required this.skill, super.key});

  @override
  State<SkillProgress> createState() => _SkillProgressState();
}

class _SkillProgressState extends State<SkillProgress> {
  final SkillDatabase _skillDatabase = SkillDatabase();
  late Future<List<SkillLog>> _logFuture;

  @override
  void initState() {
    super.initState();
    _logFuture = _skillDatabase.getSkillLogs(widget.skill.id!);
  }

  Color getBarColor(double hours) {
    if (hours >= 10) {
      return Colors.green.shade900;
    } else if (hours >= 7) {
      return Colors.green.shade700;
    } else if (hours >= 5) {
      return Colors.green.shade500;
    } else if (hours >= 3) {
      return Colors.green.shade300;
    } else {
      return Colors.green.shade100;
    }
  }

  Map<DateTime, int> _getHeatmapData(Map<DateTime, double> dailyLogs) {
    return dailyLogs.map(
      (key, value) => MapEntry(key, value.toInt().clamp(0, 10)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.skill.skillName),
      ),
      body: FutureBuilder<List<SkillLog>>(
        future: _logFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            print('Error in FutureBuilder: ${snapshot.error}');
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final logs = snapshot.data ?? [];
          if (logs.isEmpty) {
            return const Center(child: Text('No logs to display yet.'));
          }

          //total hours check
          final totalHours =
              logs.fold<double>(0.0, (sum, log) => sum + log.hours.toDouble());

          if (totalHours < 1.0) {
            return const Center(
              child: Text(
                'Graphs will appear after your first full hour of practice.',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
            );
          }

          logs.sort((a, b) => a.date.compareTo(b.date));

          final Map<DateTime, double> dailyLogs = {};
          for (var log in logs) {
            final localDate = log.date.toLocal();
            final dayKey =
                DateTime(localDate.year, localDate.month, localDate.day);

            dailyLogs.update(
              dayKey,
              (value) => value + log.hours.toDouble(),
              ifAbsent: () => log.hours.toDouble(),
            );
          }

          final sortedDailyLogs = dailyLogs.entries.toList()
            ..sort((a, b) => a.key.compareTo(b.key));

          final firstDate = sortedDailyLogs.first.key;
          final List<BarChartGroupData> barGroups =
              sortedDailyLogs.map((entry) {
            final daysSinceStart = entry.key.difference(firstDate).inDays;
            return BarChartGroupData(
              x: daysSinceStart,
              barRods: [
                BarChartRodData(
                  toY: entry.value,
                  color: getBarColor(entry.value),
                  width: 15,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }).toList();

          final heatmapData = _getHeatmapData(dailyLogs);
          final earliestDate =
              heatmapData.keys.reduce((a, b) => a.isBefore(b) ? a : b);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Skill Heatmap',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 20),
                HeatMap(
                  datasets: heatmapData,
                  startDate: earliestDate,
                  endDate: earliestDate.add(const Duration(days: 90)),
                  size: 20,
                  colorMode: ColorMode.opacity,
                  showText: false,
                  defaultColor: Colors.grey.shade200,
                  scrollable: true,
                  colorsets: const {
                    1: Color.fromRGBO(2, 179, 8, 0.1),
                    2: Color.fromRGBO(2, 179, 8, 0.2),
                    3: Color.fromRGBO(2, 179, 8, 0.3),
                    4: Color.fromRGBO(2, 179, 8, 0.4),
                    5: Color.fromRGBO(2, 179, 8, 0.5),
                    6: Color.fromRGBO(2, 179, 8, 0.6),
                    7: Color.fromRGBO(2, 179, 8, 0.7),
                    8: Color.fromRGBO(2, 179, 8, 0.8),
                    9: Color.fromRGBO(2, 179, 8, 0.9),
                    10: Color.fromRGBO(2, 179, 8, 1.0),
                  },
                  onClick: (value) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Log on ${value.toString().split(' ')[0]}'),
                    ));
                  },
                ),

                const SizedBox(height: 40),

                // 📊 Bar chart section
                Text(
                  'Daily Hours Logged',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 300,
                  child: BarChart(
                    BarChartData(
                      barGroups: barGroups,
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final date =
                                  firstDate.add(Duration(days: value.toInt()));
                              return Text(
                                '${date.day}/${date.month}',
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(show: false),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(
                          color: const Color(0xff37434d),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // 📈 Line chart section
                Text(
                  'Daily Progress Trend',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 300,
                  child: LineChart(
                    LineChartData(
                      lineBarsData: [
                        LineChartBarData(
                          spots: sortedDailyLogs.map((entry) {
                            final daysSinceStart =
                                entry.key.difference(firstDate).inDays;
                            return FlSpot(
                                daysSinceStart.toDouble(), entry.value);
                          }).toList(),
                          isCurved: false,
                          color: Colors.green.shade600,
                          barWidth: 3,
                          dotData: FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.green.withOpacity(0.2),
                          ),
                        ),
                      ],
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final date =
                                  firstDate.add(Duration(days: value.toInt()));
                              return Text(
                                '${date.day}/${date.month}',
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(show: true),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(
                          color: const Color(0xff37434d),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
