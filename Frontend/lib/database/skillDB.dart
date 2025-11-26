import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:skilltrack/models/skill_model.dart';

class SkillDatabase {
  final database = Supabase.instance.client.from('skill');
  final logsDatabase = Supabase.instance.client.from('skill_logs');

  // Create new skill
  Future createSkill(Skills newSkill) async {
    try {
      print('Inserting skill: ${newSkill.toMap()}');
      final result = await database.insert(newSkill.toMap()).select();
      print('Insert result: $result');
      return result;
    } catch (e) {
      print('Database insert error: $e');
      rethrow;
    }
  }

  // Stream to get real-time updates
  Stream<List<Skills>> get stream {
    try {
      return Supabase.instance.client
          .from('skill')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false)
          .map((data) {
            print('Stream data received: $data');
            return data.map((skillMap) {
              print('Mapping skill: $skillMap');
              return Skills.fromMap(skillMap);
            }).toList();
          });
    } catch (e) {
      print('Stream error: $e');
      rethrow;
    }
  }

  // Update skill progress hours
  Future updateSkillProgress(Skills skill, double newProgressHours) async {
    await database.update({
      'progress_hours': newProgressHours,
    }).eq('id', skill.id!);
  }

  // Update skill details (name and goal)
  Future updateSkill(Skills skill, String newName, int newGoalHours) async {
    await database.update({
      'skill_name': newName,
      'goal_hours': newGoalHours,
    }).eq('id', skill.id!);
  }

  // Delete skill
  Future deleteSkill(Skills skill) async {
    await database.delete().eq('id', skill.id!);
  }

  // Get all skills (alternative to stream)
  Future<List<Skills>> getAllSkills() async {
    final response =
        await database.select().order('created_at', ascending: false);
    return response.map((skillMap) => Skills.fromMap(skillMap)).toList();
  }

  // Get a specific skill by ID
  Future<Skills?> getSkillById(int id) async {
    final response = await database.select().eq('id', id).single();
    return Skills.fromMap(response);
  }

  // Get all logs for a specific skill
  Future<List<SkillLog>> getSkillLogs(int skillId) async {
    try {
      final response = await logsDatabase
          .select('hours, date')
          .eq('skill_id', skillId)
          .order('date', ascending: true);

      print('Fetched logs for skill $skillId: $response');

      return response.map((logMap) {
        return SkillLog(
          hours: (logMap['hours'] as num).toDouble(),
          date: DateTime.parse(logMap['date'] as String),
        );
      }).toList();
    } catch (e) {
      print('Error fetching skill logs: $e');
      rethrow;
    }
  }

  // Add a method to insert a new log entry
  Future createSkillLog(int skillId, double hours) async {
    try {
      await logsDatabase.insert({
        'skill_id': skillId,
        'hours': hours,
      });
    } catch (e) {
      print('Error creating skill log: $e');
      rethrow;
    }
  }
}
