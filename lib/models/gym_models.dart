class ExerciseTemplate {
  final String id;
  final String name;
  final String muscleGroup;
  final int targetSets;
  final int minReps;
  final int maxReps;
  final int restSeconds;
  final bool isBodyweight;
  final String tip;

  const ExerciseTemplate({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.targetSets,
    required this.minReps,
    required this.maxReps,
    required this.restSeconds,
    this.isBodyweight = false,
    this.tip = '',
  });

  String get repRangeLabel =>
      minReps == maxReps ? '$minReps' : '$minReps–$maxReps';

  ExerciseTemplate copyWith({
    String? id,
    String? name,
    String? muscleGroup,
    int? targetSets,
    int? minReps,
    int? maxReps,
    int? restSeconds,
    bool? isBodyweight,
    String? tip,
  }) {
    return ExerciseTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      targetSets: targetSets ?? this.targetSets,
      minReps: minReps ?? this.minReps,
      maxReps: maxReps ?? this.maxReps,
      restSeconds: restSeconds ?? this.restSeconds,
      isBodyweight: isBodyweight ?? this.isBodyweight,
      tip: tip ?? this.tip,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'muscleGroup': muscleGroup,
        'targetSets': targetSets,
        'minReps': minReps,
        'maxReps': maxReps,
        'restSeconds': restSeconds,
        'isBodyweight': isBodyweight,
        'tip': tip,
      };

  factory ExerciseTemplate.fromJson(Map<String, dynamic> json) {
    return ExerciseTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      muscleGroup: (json['muscleGroup'] as String?) ?? 'Загальне',
      targetSets: (json['targetSets'] as num?)?.toInt() ?? 3,
      minReps: (json['minReps'] as num?)?.toInt() ?? 8,
      maxReps: (json['maxReps'] as num?)?.toInt() ?? 12,
      restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 120,
      isBodyweight: (json['isBodyweight'] as bool?) ?? false,
      tip: (json['tip'] as String?) ?? '',
    );
  }
}

class WorkoutDayTemplate {
  final String id;
  final String code;
  final String title;
  final String subtitle;
  final List<ExerciseTemplate> exercises;

  const WorkoutDayTemplate({
    required this.id,
    required this.code,
    required this.title,
    required this.subtitle,
    required this.exercises,
  });

  WorkoutDayTemplate copyWith({
    String? id,
    String? code,
    String? title,
    String? subtitle,
    List<ExerciseTemplate>? exercises,
  }) {
    return WorkoutDayTemplate(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      exercises: exercises ?? this.exercises,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'title': title,
        'subtitle': subtitle,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory WorkoutDayTemplate.fromJson(Map<String, dynamic> json) {
    return WorkoutDayTemplate(
      id: json['id'] as String,
      code: (json['code'] as String?) ?? 'A',
      title: json['title'] as String,
      subtitle: (json['subtitle'] as String?) ?? '',
      exercises: ((json['exercises'] as List?) ?? [])
          .map((e) => ExerciseTemplate.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class SetLog {
  final double weight;
  final int reps;
  final bool completed;

  const SetLog({
    required this.weight,
    required this.reps,
    this.completed = false,
  });

  SetLog copyWith({
    double? weight,
    int? reps,
    bool? completed,
  }) {
    return SetLog(
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() => {
        'weight': weight,
        'reps': reps,
        'completed': completed,
      };

  factory SetLog.fromJson(Map<String, dynamic> json) {
    return SetLog(
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
      reps: (json['reps'] as num?)?.toInt() ?? 0,
      completed: (json['completed'] as bool?) ?? false,
    );
  }
}

class ExerciseSessionLog {
  final String exerciseId;
  final String exerciseName;
  final String muscleGroup;
  final bool isBodyweight;
  final int minReps;
  final int maxReps;
  final int restSeconds;
  final String tip;
  final List<SetLog> sets;

  const ExerciseSessionLog({
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    this.isBodyweight = false,
    this.minReps = 8,
    this.maxReps = 12,
    this.restSeconds = 120,
    this.tip = '',
    required this.sets,
  });

  ExerciseSessionLog copyWith({
    List<SetLog>? sets,
  }) {
    return ExerciseSessionLog(
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      muscleGroup: muscleGroup,
      isBodyweight: isBodyweight,
      minReps: minReps,
      maxReps: maxReps,
      restSeconds: restSeconds,
      tip: tip,
      sets: sets ?? this.sets,
    );
  }

  double get totalVolume {
    double sum = 0;
    for (final s in sets) {
      if (s.completed && s.reps > 0) {
        sum += (s.weight > 0 ? s.weight : 0) * s.reps;
      }
    }
    return sum;
  }

  double get bestWeight {
    double best = 0;
    for (final s in sets) {
      if (s.completed && s.weight > best) {
        best = s.weight;
      }
    }
    return best;
  }

  int get bestReps {
    int best = 0;
    for (final s in sets) {
      if (s.completed && s.reps > best) {
        best = s.reps;
      }
    }
    return best;
  }

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'exerciseName': exerciseName,
        'muscleGroup': muscleGroup,
        'isBodyweight': isBodyweight,
        'minReps': minReps,
        'maxReps': maxReps,
        'restSeconds': restSeconds,
        'tip': tip,
        'sets': sets.map((s) => s.toJson()).toList(),
      };

  factory ExerciseSessionLog.fromJson(Map<String, dynamic> json) {
    return ExerciseSessionLog(
      exerciseId: json['exerciseId'] as String,
      exerciseName: json['exerciseName'] as String,
      muscleGroup: (json['muscleGroup'] as String?) ?? 'Загальне',
      isBodyweight: (json['isBodyweight'] as bool?) ?? false,
      minReps: (json['minReps'] as num?)?.toInt() ?? 8,
      maxReps: (json['maxReps'] as num?)?.toInt() ?? 12,
      restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 120,
      tip: (json['tip'] as String?) ?? '',
      sets: ((json['sets'] as List?) ?? [])
          .map((s) => SetLog.fromJson(Map<String, dynamic>.from(s)))
          .toList(),
    );
  }
}

class WorkoutSession {
  final String id;
  final String dayId;
  final String dayCode;
  final String dayTitle;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int durationSeconds;
  final List<ExerciseSessionLog> exercises;
  final String note;

  const WorkoutSession({
    required this.id,
    required this.dayId,
    required this.dayCode,
    required this.dayTitle,
    required this.startedAt,
    required this.finishedAt,
    required this.durationSeconds,
    required this.exercises,
    this.note = '',
  });

  double get totalVolume =>
      exercises.fold(0, (prev, e) => prev + e.totalVolume);

  int get completedSets => exercises.fold(
        0,
        (prev, e) => prev + e.sets.where((s) => s.completed).length,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'dayId': dayId,
        'dayCode': dayCode,
        'dayTitle': dayTitle,
        'startedAt': startedAt.toIso8601String(),
        'finishedAt': finishedAt.toIso8601String(),
        'durationSeconds': durationSeconds,
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'note': note,
      };

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: json['id'] as String,
      dayId: json['dayId'] as String,
      dayCode: (json['dayCode'] as String?) ?? 'A',
      dayTitle: json['dayTitle'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      finishedAt: DateTime.parse(json['finishedAt'] as String),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      exercises: ((json['exercises'] as List?) ?? [])
          .map(
            (e) => ExerciseSessionLog.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      note: (json['note'] as String?) ?? '',
    );
  }
}

class ActiveWorkoutDraft {
  final String dayId;
  final String dayCode;
  final String dayTitle;
  final DateTime startedAt;
  final List<ExerciseSessionLog> exercises;
  final List<bool> warmupChecks;

  const ActiveWorkoutDraft({
    required this.dayId,
    required this.dayCode,
    required this.dayTitle,
    required this.startedAt,
    required this.exercises,
    required this.warmupChecks,
  });

  ActiveWorkoutDraft copyWith({
    List<ExerciseSessionLog>? exercises,
    List<bool>? warmupChecks,
  }) {
    return ActiveWorkoutDraft(
      dayId: dayId,
      dayCode: dayCode,
      dayTitle: dayTitle,
      startedAt: startedAt,
      exercises: exercises ?? this.exercises,
      warmupChecks: warmupChecks ?? this.warmupChecks,
    );
  }

  int get totalSets => exercises.fold(0, (p, e) => p + e.sets.length);

  int get completedSets => exercises.fold(
        0,
        (p, e) => p + e.sets.where((s) => s.completed).length,
      );

  Map<String, dynamic> toJson() => {
        'dayId': dayId,
        'dayCode': dayCode,
        'dayTitle': dayTitle,
        'startedAt': startedAt.toIso8601String(),
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'warmupChecks': warmupChecks,
      };

  factory ActiveWorkoutDraft.fromJson(Map<String, dynamic> json) {
    return ActiveWorkoutDraft(
      dayId: json['dayId'] as String,
      dayCode: (json['dayCode'] as String?) ?? 'A',
      dayTitle: json['dayTitle'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      exercises: ((json['exercises'] as List?) ?? [])
          .map(
            (e) => ExerciseSessionLog.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      warmupChecks: ((json['warmupChecks'] as List?) ?? [false, false, false])
          .map((b) => b == true)
          .toList(),
    );
  }
}

class BodyWeightEntry {
  final String dateIso; // yyyy-MM-dd
  final double weightKg;

  const BodyWeightEntry({
    required this.dateIso,
    required this.weightKg,
  });

  Map<String, dynamic> toJson() => {
        'dateIso': dateIso,
        'weightKg': weightKg,
      };

  factory BodyWeightEntry.fromJson(Map<String, dynamic> json) {
    return BodyWeightEntry(
      dateIso: json['dateIso'] as String,
      weightKg: (json['weightKg'] as num).toDouble(),
    );
  }
}

class DailyNutritionLog {
  final String dateIso;
  final int calories;
  final int proteinGrams;
  final int waterMl;
  final bool creatineTaken;
  final bool vitDTaken;
  final int steps;
  final double sleepHours;

  const DailyNutritionLog({
    required this.dateIso,
    this.calories = 0,
    this.proteinGrams = 0,
    this.waterMl = 0,
    this.creatineTaken = false,
    this.vitDTaken = false,
    this.steps = 0,
    this.sleepHours = 8.5,
  });

  DailyNutritionLog copyWith({
    int? calories,
    int? proteinGrams,
    int? waterMl,
    bool? creatineTaken,
    bool? vitDTaken,
    int? steps,
    double? sleepHours,
  }) {
    return DailyNutritionLog(
      dateIso: dateIso,
      calories: calories ?? this.calories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      waterMl: waterMl ?? this.waterMl,
      creatineTaken: creatineTaken ?? this.creatineTaken,
      vitDTaken: vitDTaken ?? this.vitDTaken,
      steps: steps ?? this.steps,
      sleepHours: sleepHours ?? this.sleepHours,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateIso': dateIso,
        'calories': calories,
        'proteinGrams': proteinGrams,
        'waterMl': waterMl,
        'creatineTaken': creatineTaken,
        'vitDTaken': vitDTaken,
        'steps': steps,
        'sleepHours': sleepHours,
      };

  factory DailyNutritionLog.fromJson(Map<String, dynamic> json) {
    return DailyNutritionLog(
      dateIso: json['dateIso'] as String,
      calories: (json['calories'] as num?)?.toInt() ?? 0,
      proteinGrams: (json['proteinGrams'] as num?)?.toInt() ?? 0,
      waterMl: (json['waterMl'] as num?)?.toInt() ?? 0,
      creatineTaken: (json['creatineTaken'] as bool?) ?? false,
      vitDTaken: (json['vitDTaken'] as bool?) ?? false,
      steps: (json['steps'] as num?)?.toInt() ?? 0,
      sleepHours: (json['sleepHours'] as num?)?.toDouble() ?? 8.5,
    );
  }
}

class UserSettings {
  final String athleteName;
  final int heightCm;
  final int targetCalories;
  final int targetProtein;
  final int targetWaterMl;
  final int targetSteps;
  final int weeklyWorkoutsGoal;
  final bool autoStartRestTimer;

  const UserSettings({
    this.athleteName = 'swiryyyy',
    this.heightCm = 178,
    this.targetCalories = 2950,
    this.targetProtein = 130,
    this.targetWaterMl = 2500,
    this.targetSteps = 12000,
    this.weeklyWorkoutsGoal = 3,
    this.autoStartRestTimer = true,
  });

  UserSettings copyWith({
    String? athleteName,
    int? heightCm,
    int? targetCalories,
    int? targetProtein,
    int? targetWaterMl,
    int? targetSteps,
    int? weeklyWorkoutsGoal,
    bool? autoStartRestTimer,
  }) {
    return UserSettings(
      athleteName: athleteName ?? this.athleteName,
      heightCm: heightCm ?? this.heightCm,
      targetCalories: targetCalories ?? this.targetCalories,
      targetProtein: targetProtein ?? this.targetProtein,
      targetWaterMl: targetWaterMl ?? this.targetWaterMl,
      targetSteps: targetSteps ?? this.targetSteps,
      weeklyWorkoutsGoal: weeklyWorkoutsGoal ?? this.weeklyWorkoutsGoal,
      autoStartRestTimer: autoStartRestTimer ?? this.autoStartRestTimer,
    );
  }

  Map<String, dynamic> toJson() => {
        'athleteName': athleteName,
        'heightCm': heightCm,
        'targetCalories': targetCalories,
        'targetProtein': targetProtein,
        'targetWaterMl': targetWaterMl,
        'targetSteps': targetSteps,
        'weeklyWorkoutsGoal': weeklyWorkoutsGoal,
        'autoStartRestTimer': autoStartRestTimer,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      athleteName: (json['athleteName'] as String?) ?? 'swiryyyy',
      heightCm: (json['heightCm'] as num?)?.toInt() ?? 178,
      targetCalories: (json['targetCalories'] as num?)?.toInt() ?? 2950,
      targetProtein: (json['targetProtein'] as num?)?.toInt() ?? 130,
      targetWaterMl: (json['targetWaterMl'] as num?)?.toInt() ?? 2500,
      targetSteps: (json['targetSteps'] as num?)?.toInt() ?? 12000,
      weeklyWorkoutsGoal: (json['weeklyWorkoutsGoal'] as num?)?.toInt() ?? 3,
      autoStartRestTimer: (json['autoStartRestTimer'] as bool?) ?? true,
    );
  }
}

class DefaultProgram {
  static const warmupItems = [
    '5 хв легкого кардіо (доріжка / орбітрек)',
    'Суглобова розминка: плечі, лопатки, таз, коліна',
    'Band Pull-Aparts (резинка) 2×15 — проти сутулості',
  ];

  static const muscleGroups = [
    'Ноги',
    'Груди',
    'Спина',
    'Плечі',
    'Руки',
    'Прес',
    'Ікри',
    'Загальне',
  ];

  static List<WorkoutDayTemplate> buildDefaultDays() {
    return const [
      WorkoutDayTemplate(
        id: 'day_a',
        code: 'A',
        title: 'Full Body A',
        subtitle: 'Присід • Верх грудей • Підтягування • Плечі',
        exercises: [
          ExerciseTemplate(
            id: 'ex_squat',
            name: 'Присідання зі штангою (або Гакк / Жим ногами)',
            muscleGroup: 'Ноги',
            targetSets: 3,
            minReps: 8,
            maxReps: 10,
            restSeconds: 150,
            tip: 'Коліна за напрямком носків, спина рівна. Перші 2 тижні тримай 2–3 повтори в запасі.',
          ),
          ExerciseTemplate(
            id: 'ex_incline_db',
            name: 'Жим гантелей на похилій лаві (30°)',
            muscleGroup: 'Груди',
            targetSets: 3,
            minReps: 8,
            maxReps: 12,
            restSeconds: 120,
            tip: 'Лопатки зведені, лікті під кутом ~45° до корпуса. Контрольований спуск до грудей.',
          ),
          ExerciseTemplate(
            id: 'ex_pullups',
            name: 'Підтягування (середній / широкий хват)',
            muscleGroup: 'Спина',
            targetSets: 3,
            minReps: 8,
            maxReps: 10,
            restSeconds: 150,
            isBodyweight: true,
            tip: 'Тягни груди до перекладини, не гойдайся. У вазі пиши 0 (своя вага) або +кг на поясі.',
          ),
          ExerciseTemplate(
            id: 'ex_cable_row',
            name: 'Тяга нижнього блоку до пояса',
            muscleGroup: 'Спина',
            targetSets: 3,
            minReps: 10,
            maxReps: 12,
            restSeconds: 120,
            tip: 'Пауза 1 сек при зведенні лопаток — топ вправа для товщини спини і рівної постави.',
          ),
          ExerciseTemplate(
            id: 'ex_lat_raise',
            name: 'Махи гантелями в сторони',
            muscleGroup: 'Плечі',
            targetSets: 3,
            minReps: 12,
            maxReps: 15,
            restSeconds: 75,
            tip: 'Трохи нахили корпус вперед, піднімай через лікті без ривків корпусом.',
          ),
          ExerciseTemplate(
            id: 'ex_biceps',
            name: 'Підйом гантелей / EZ-грифа на біцепс',
            muscleGroup: 'Руки',
            targetSets: 3,
            minReps: 10,
            maxReps: 12,
            restSeconds: 75,
            tip: 'Лікті зафіксовані біля тулуба, повільна негативна фаза.',
          ),
          ExerciseTemplate(
            id: 'ex_abs',
            name: 'Прес (підйом ніг у висі / скручування на блоці)',
            muscleGroup: 'Прес',
            targetSets: 3,
            minReps: 12,
            maxReps: 15,
            restSeconds: 60,
            isBodyweight: true,
            tip: 'Підкручуй таз на видиху, працюй пресом, а не махом ніг.',
          ),
        ],
      ),
      WorkoutDayTemplate(
        id: 'day_b',
        code: 'B',
        title: 'Full Body B',
        subtitle: 'Румунська тяга • Жим • Бруси • Face Pull',
        exercises: [
          ExerciseTemplate(
            id: 'ex_rdl',
            name: 'Румунська тяга (гантелі / штанга)',
            muscleGroup: 'Ноги',
            targetSets: 3,
            minReps: 8,
            maxReps: 10,
            restSeconds: 150,
            tip: 'Відводь таз назад, коліна злегка зігнуті, вага ковзає вздовж ніг. Відчувай розтяг задньої поверхні стегна.',
          ),
          ExerciseTemplate(
            id: 'ex_bench',
            name: 'Жим штанги лежачи (або в тренажері)',
            muscleGroup: 'Груди',
            targetSets: 3,
            minReps: 8,
            maxReps: 10,
            restSeconds: 150,
            tip: 'Стопи в підлогу, лопатки зведені, спуск до нижньої частини грудей. З другом страхуйте один одного.',
          ),
          ExerciseTemplate(
            id: 'ex_dips',
            name: 'Віджимання на брусах',
            muscleGroup: 'Груди',
            targetSets: 3,
            minReps: 8,
            maxReps: 12,
            restSeconds: 120,
            isBodyweight: true,
            tip: 'Легкий нахил вперед для акценту на груди. У вазі пиши 0 (своя вага) або +кг на поясі.',
          ),
          ExerciseTemplate(
            id: 'ex_lat_pulldown',
            name: 'Тяга верхнього блоку (або тяга гантелі в нахилі)',
            muscleGroup: 'Спина',
            targetSets: 3,
            minReps: 10,
            maxReps: 12,
            restSeconds: 120,
            tip: 'Тягни лікті вниз до ребер, не завалюй спину занадто назад.',
          ),
          ExerciseTemplate(
            id: 'ex_face_pull',
            name: 'Face Pull (тяга каната до обличчя)',
            muscleGroup: 'Плечі',
            targetSets: 3,
            minReps: 12,
            maxReps: 15,
            restSeconds: 75,
            tip: 'Обов’язково проти сутулості! Тягни канат до чола, розводячи кисті в сторони, пауза 1 сек.',
          ),
          ExerciseTemplate(
            id: 'ex_triceps',
            name: 'Розгинання на трицепс у блоці (канат)',
            muscleGroup: 'Руки',
            targetSets: 3,
            minReps: 10,
            maxReps: 15,
            restSeconds: 75,
            tip: 'Лікті притиснуті до корпуса, внизу розводь кінці каната в сторони.',
          ),
          ExerciseTemplate(
            id: 'ex_calves',
            name: 'Підйоми на носки (ікри)',
            muscleGroup: 'Ікри',
            targetSets: 3,
            minReps: 12,
            maxReps: 15,
            restSeconds: 60,
            tip: 'Повна амплітуда: пауза внизу на розтязі й нагорі на піку.',
          ),
        ],
      ),
    ];
  }
}

String todayIsoDate([DateTime? dt]) {
  final d = dt ?? DateTime.now();
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

String formatWeight(double value, {bool bodyweight = false}) {
  final clean = value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
  if (bodyweight) {
    if (value <= 0) return 'Своя';
    return '+$clean кг';
  }
  return '$clean кг';
}

String formatDuration(int totalSeconds) {
  final hrs = totalSeconds ~/ 3600;
  final mins = (totalSeconds % 3600) ~/ 60;
  final secs = totalSeconds % 60;
  if (hrs > 0) {
    return '$hrs:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}
