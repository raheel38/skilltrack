class SkillLog {
  final DateTime date;
  final double hours;

  SkillLog({required this.date, required this.hours});
}

class Skills {
  int? id;
  String skillName;
  int goalHour;
  double ProgressHour;
  final List<SkillLog> logs;
  DateTime? createdAt;

  Skills({
    this.id,
    required this.skillName,
    required this.goalHour,
    required this.ProgressHour,
    this.logs = const [],
    this.createdAt,
  });

  factory Skills.fromMap(Map<String, dynamic> map) {
    try {
      print('Parsing skill from map: $map');
      return Skills(
        id: map['id'] as int?,
        skillName: map['skill_name'] as String,
        goalHour: map['goal_hours'] as int,
        ProgressHour: (map['progress_hours'] as num).toDouble(),
        createdAt: map['created_at'] != null
            ? DateTime.parse(map['created_at'] as String)
            : null,
      );
    } catch (e) {
      print('Error parsing Skills from map: $e');
      print('Problematic map: $map');
      rethrow;
    }
  }

  // Map for creating new skills (without id, let database handle created_at)
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'skill_name': skillName,
      'goal_hours': goalHour,
      'progress_hours': ProgressHour,
    };

    // Only include created_at if it's not null and you want to override default
    if (createdAt != null) {
      map['created_at'] = createdAt!.toIso8601String();
    }

    print('Skills toMap(): $map'); // Debug print
    return map;
  }

  // Map for updating existing skills (includes id)
  Map<String, dynamic> toUpdateMap() {
    return {
      'id': id,
      'skill_name': skillName,
      'goal_hours': goalHour,
      'progress_hours': ProgressHour,
    };
  }

  // Copy method for updating instances
  Skills copyWith({
    int? id,
    String? skillName,
    int? goalHour,
    double? progressHour,
    DateTime? createdAt,
  }) {
    return Skills(
      id: id ?? this.id,
      skillName: skillName ?? this.skillName,
      goalHour: goalHour ?? this.goalHour,
      ProgressHour: progressHour ?? this.ProgressHour,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Skills(id: $id, skillName: $skillName, goalHour: $goalHour, ProgressHour: $ProgressHour, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Skills &&
        other.id == id &&
        other.skillName == skillName &&
        other.goalHour == goalHour &&
        other.ProgressHour == ProgressHour;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        skillName.hashCode ^
        goalHour.hashCode ^
        ProgressHour.hashCode;
  }
}
