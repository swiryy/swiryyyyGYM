import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gym_models.dart';

class ExerciseProgressPoint {
  final DateTime date;
  final double bestWeight;
  final int bestReps;
  final double volume;

  const ExerciseProgressPoint({
    required this.date,
    required this.bestWeight,
    required this.bestReps,
    required this.volume,
  });
}

class WorkoutFinishSummary {
  final WorkoutSession session;
  final List<String> newPrExercises;

  const WorkoutFinishSummary({
    required this.session,
    required this.newPrExercises,
  });
}

class GymStore extends ChangeNotifier {
  static const _kProgramKey = 'swiryyyy_gym_program_v1';
  static const _kSessionsKey = 'swiryyyy_gym_sessions_v1';
  static const _kDraftKey = 'swiryyyy_gym_draft_v1';
  static const _kWeightsKey = 'swiryyyy_gym_weights_v1';
  static const _kNutritionKey = 'swiryyyy_gym_nutrition_v1';
  static const _kSettingsKey = 'swiryyyy_gym_settings_v1';

  SharedPreferences? _prefs;
  bool _loaded = false;
  bool get isLoaded => _loaded;

  List<WorkoutDayTemplate> _programDays = DefaultProgram.buildDefaultDays();
  List<WorkoutSession> _sessions = [];
  ActiveWorkoutDraft? _activeDraft;
  List<BodyWeightEntry> _weightEntries = [];
  Map<String, DailyNutritionLog> _nutritionLogs = {};
  UserSettings _settings = const UserSettings();

  // Isolated high-frequency timer notifiers (prevents full widget tree rebuilds at 1Hz)
  final ValueNotifier<({int remaining, int total})> restTimerNotifier =
      ValueNotifier((remaining: 0, total: 0));
  final ValueNotifier<int> elapsedSecondsNotifier = ValueNotifier(0);

  int _restRemainingSeconds = 0;
  int _restTotalSeconds = 0;
  Timer? _restTimer;
  Timer? _workoutTicker;

  List<WorkoutDayTemplate> get programDays => _programDays;
  List<WorkoutSession> get sessions => _sessions;
  ActiveWorkoutDraft? get activeDraft => _activeDraft;
  List<BodyWeightEntry> get weightEntries => _weightEntries;
  UserSettings get settings => _settings;

  int get restRemainingSeconds => _restRemainingSeconds;
  int get restTotalSeconds => _restTotalSeconds;
  bool get isRestTimerActive => _restRemainingSeconds > 0;

  int get activeWorkoutElapsedSeconds {
    if (_activeDraft == null) return 0;
    return DateTime.now().difference(_activeDraft!.startedAt).inSeconds;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadAll();
    _loaded = true;
    if (_activeDraft != null) {
      _startWorkoutTicker();
    }
    notifyListeners();
  }

  void _loadAll() {
    final prefs = _prefs;
    if (prefs == null) return;

    final progRaw = prefs.getString(_kProgramKey);
    if (progRaw != null && progRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(progRaw) as List;
        final parsed = decoded
            .map((e) => WorkoutDayTemplate.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (parsed.isNotEmpty) _programDays = parsed;
      } catch (_) {}
    }

    final sessRaw = prefs.getString(_kSessionsKey);
    if (sessRaw != null && sessRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(sessRaw) as List;
        _sessions = decoded
            .map((e) => WorkoutSession.fromJson(Map<String, dynamic>.from(e)))
            .toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
      } catch (_) {}
    }

    final draftRaw = prefs.getString(_kDraftKey);
    if (draftRaw != null && draftRaw.isNotEmpty) {
      try {
        _activeDraft = ActiveWorkoutDraft.fromJson(
          Map<String, dynamic>.from(jsonDecode(draftRaw) as Map),
        );
      } catch (_) {}
    }

    final weightsRaw = prefs.getString(_kWeightsKey);
    if (weightsRaw != null && weightsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(weightsRaw) as List;
        _weightEntries = decoded
            .map((e) => BodyWeightEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList()
          ..sort((a, b) => a.dateIso.compareTo(b.dateIso));
      } catch (_) {}
    } else {
      // Seed starting weight from user profile (65.0 kg)
      _weightEntries = [
        BodyWeightEntry(dateIso: todayIsoDate(), weightKg: 65.0),
      ];
      _saveWeights();
    }

    final nutrRaw = prefs.getString(_kNutritionKey);
    if (nutrRaw != null && nutrRaw.isNotEmpty) {
      try {
        final decoded = Map<String, dynamic>.from(jsonDecode(nutrRaw) as Map);
        _nutritionLogs = decoded.map(
          (k, v) => MapEntry(
            k,
            DailyNutritionLog.fromJson(Map<String, dynamic>.from(v as Map)),
          ),
        );
      } catch (_) {}
    }

    final settingsRaw = prefs.getString(_kSettingsKey);
    if (settingsRaw != null && settingsRaw.isNotEmpty) {
      try {
        _settings = UserSettings.fromJson(
          Map<String, dynamic>.from(jsonDecode(settingsRaw) as Map),
        );
      } catch (_) {}
    }
  }

  Future<void> _saveProgram() async {
    await _prefs?.setString(
      _kProgramKey,
      jsonEncode(_programDays.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveSessions() async {
    await _prefs?.setString(
      _kSessionsKey,
      jsonEncode(_sessions.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveDraft() async {
    if (_activeDraft == null) {
      await _prefs?.remove(_kDraftKey);
    } else {
      await _prefs?.setString(_kDraftKey, jsonEncode(_activeDraft!.toJson()));
    }
  }

  Future<void> _saveWeights() async {
    await _prefs?.setString(
      _kWeightsKey,
      jsonEncode(_weightEntries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveNutrition() async {
    await _prefs?.setString(
      _kNutritionKey,
      jsonEncode(_nutritionLogs.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  Future<void> _saveSettings() async {
    await _prefs?.setString(_kSettingsKey, jsonEncode(_settings.toJson()));
  }

  // --- Recommendations & Analytics ---

  WorkoutDayTemplate get recommendedNextDay {
    if (_programDays.isEmpty) {
      return DefaultProgram.buildDefaultDays().first;
    }
    if (_sessions.isEmpty) return _programDays.first;
    final lastDayId = _sessions.first.dayId;
    final idx = _programDays.indexWhere((d) => d.id == lastDayId);
    if (idx == -1) return _programDays.first;
    return _programDays[(idx + 1) % _programDays.length];
  }

  int get workoutsThisWeek {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    return _sessions.where((s) => !s.startedAt.isBefore(monday)).length;
  }

  double get totalLifetimeVolume =>
      _sessions.fold(0, (p, s) => p + s.totalVolume);

  ExerciseSessionLog? lastLogForExercise(String exerciseId) {
    for (final s in _sessions) {
      for (final ex in s.exercises) {
        if (ex.exerciseId == exerciseId &&
            ex.sets.any((set) => set.completed)) {
          return ex;
        }
      }
    }
    return null;
  }

  /// Double progression check: if all completed sets last time hit >= maxReps
  bool shouldIncreaseWeight(String exerciseId, int maxReps) {
    final last = lastLogForExercise(exerciseId);
    if (last == null) return false;
    final done = last.sets.where((s) => s.completed).toList();
    if (done.isEmpty) return false;
    return done.every((s) => s.reps >= maxReps);
  }

  double bestWeightForExercise(String exerciseId) {
    double best = 0;
    for (final s in _sessions) {
      for (final ex in s.exercises) {
        if (ex.exerciseId == exerciseId && ex.bestWeight > best) {
          best = ex.bestWeight;
        }
      }
    }
    return best;
  }

  int bestRepsForExercise(String exerciseId) {
    int best = 0;
    for (final s in _sessions) {
      for (final ex in s.exercises) {
        if (ex.exerciseId == exerciseId && ex.bestReps > best) {
          best = ex.bestReps;
        }
      }
    }
    return best;
  }

  List<ExerciseProgressPoint> historyForExercise(String exerciseId) {
    final points = <ExerciseProgressPoint>[];
    for (final s in _sessions.reversed) {
      for (final ex in s.exercises) {
        if (ex.exerciseId == exerciseId &&
            ex.sets.any((set) => set.completed)) {
          points.add(
            ExerciseProgressPoint(
              date: s.startedAt,
              bestWeight: ex.bestWeight,
              bestReps: ex.bestReps,
              volume: ex.totalVolume,
            ),
          );
        }
      }
    }
    return points;
  }

  List<ExerciseTemplate> get allKnownExercises {
    final map = <String, ExerciseTemplate>{};
    for (final day in _programDays) {
      for (final ex in day.exercises) {
        map[ex.id] = ex;
      }
    }
    for (final s in _sessions) {
      for (final ex in s.exercises) {
        map.putIfAbsent(
          ex.exerciseId,
          () => ExerciseTemplate(
            id: ex.exerciseId,
            name: ex.exerciseName,
            muscleGroup: ex.muscleGroup,
            targetSets: ex.sets.length,
            minReps: ex.minReps,
            maxReps: ex.maxReps,
            restSeconds: ex.restSeconds,
            isBodyweight: ex.isBodyweight,
          ),
        );
      }
    }
    return map.values.toList();
  }

  // --- Active Workout Lifecycle ---

  void startWorkout(WorkoutDayTemplate day) {
    final exerciseLogs = day.exercises.map((tpl) {
      final prev = lastLogForExercise(tpl.id);
      final shouldBump = shouldIncreaseWeight(tpl.id, tpl.maxReps);
      final prevDone =
          prev?.sets.where((s) => s.completed).toList() ?? <SetLog>[];

      final sets = List<SetLog>.generate(tpl.targetSets, (index) {
        if (prevDone.isNotEmpty) {
          final ref = index < prevDone.length ? prevDone[index] : prevDone.last;
          final suggestedWeight = shouldBump
              ? (ref.weight + 2.5)
              : ref.weight;
          return SetLog(
            weight: suggestedWeight,
            reps: shouldBump ? tpl.minReps : ref.reps,
            completed: false,
          );
        }
        return SetLog(
          weight: tpl.isBodyweight ? 0 : 20,
          reps: tpl.minReps,
          completed: false,
        );
      });

      return ExerciseSessionLog(
        exerciseId: tpl.id,
        exerciseName: tpl.name,
        muscleGroup: tpl.muscleGroup,
        isBodyweight: tpl.isBodyweight,
        minReps: tpl.minReps,
        maxReps: tpl.maxReps,
        restSeconds: tpl.restSeconds,
        tip: tpl.tip,
        sets: sets,
      );
    }).toList();

    _activeDraft = ActiveWorkoutDraft(
      dayId: day.id,
      dayCode: day.code,
      dayTitle: day.title,
      startedAt: DateTime.now(),
      exercises: exerciseLogs,
      warmupChecks: List<bool>.filled(DefaultProgram.warmupItems.length, false),
    );
    _startWorkoutTicker();
    _saveDraft();
    notifyListeners();
  }

  void toggleWarmupCheck(int index) {
    final draft = _activeDraft;
    if (draft == null || index < 0 || index >= draft.warmupChecks.length) return;
    final next = List<bool>.from(draft.warmupChecks);
    next[index] = !next[index];
    _activeDraft = draft.copyWith(warmupChecks: next);
    _saveDraft();
    notifyListeners();
  }

  void updateDraftSet(
    int exerciseIndex,
    int setIndex, {
    double? weight,
    int? reps,
    bool? completed,
  }) {
    final draft = _activeDraft;
    if (draft == null) return;
    final exercises = List<ExerciseSessionLog>.from(draft.exercises);
    final ex = exercises[exerciseIndex];
    final sets = List<SetLog>.from(ex.sets);
    final oldSet = sets[setIndex];
    final updated = oldSet.copyWith(
      weight: weight,
      reps: reps,
      completed: completed,
    );
    sets[setIndex] = updated;
    exercises[exerciseIndex] = ex.copyWith(sets: sets);
    _activeDraft = draft.copyWith(exercises: exercises);

    if (completed == true && !oldSet.completed) {
      HapticFeedback.mediumImpact();
      if (_settings.autoStartRestTimer) {
        startRestTimer(ex.restSeconds);
      }
    }
    _saveDraft();
    notifyListeners();
  }

  void addDraftSet(int exerciseIndex) {
    final draft = _activeDraft;
    if (draft == null) return;
    final exercises = List<ExerciseSessionLog>.from(draft.exercises);
    final ex = exercises[exerciseIndex];
    final sets = List<SetLog>.from(ex.sets);
    final last = sets.isNotEmpty
        ? sets.last
        : SetLog(weight: ex.isBodyweight ? 0 : 20, reps: ex.minReps);
    sets.add(SetLog(weight: last.weight, reps: last.reps, completed: false));
    exercises[exerciseIndex] = ex.copyWith(sets: sets);
    _activeDraft = draft.copyWith(exercises: exercises);
    _saveDraft();
    notifyListeners();
  }

  void removeDraftSet(int exerciseIndex, int setIndex) {
    final draft = _activeDraft;
    if (draft == null) return;
    final exercises = List<ExerciseSessionLog>.from(draft.exercises);
    final ex = exercises[exerciseIndex];
    if (ex.sets.length <= 1) return;
    final sets = List<SetLog>.from(ex.sets)..removeAt(setIndex);
    exercises[exerciseIndex] = ex.copyWith(sets: sets);
    _activeDraft = draft.copyWith(exercises: exercises);
    _saveDraft();
    notifyListeners();
  }

  void cancelActiveWorkout() {
    _activeDraft = null;
    _stopWorkoutTicker();
    stopRestTimer();
    _saveDraft();
    notifyListeners();
  }

  WorkoutFinishSummary? finishActiveWorkout({String note = ''}) {
    final draft = _activeDraft;
    if (draft == null) return null;

    final now = DateTime.now();
    final duration = now.difference(draft.startedAt).inSeconds;
    final newPrs = <String>[];

    for (final ex in draft.exercises) {
      final hasCompleted = ex.sets.any((s) => s.completed);
      if (!hasCompleted) continue;

      final hadHistory = lastLogForExercise(ex.exerciseId) != null;
      if (!hadHistory) continue;

      if (ex.isBodyweight && ex.bestWeight <= 0) {
        final prevBestReps = bestRepsForExercise(ex.exerciseId);
        if (ex.bestReps > prevBestReps) {
          newPrs.add('${ex.exerciseName} (${ex.bestReps} повт.)');
        }
      } else {
        final prevBestWeight = bestWeightForExercise(ex.exerciseId);
        if (ex.bestWeight > prevBestWeight) {
          newPrs.add(
            '${ex.exerciseName} (${formatWeight(ex.bestWeight, bodyweight: ex.isBodyweight)})',
          );
        }
      }
    }

    final session = WorkoutSession(
      id: 'sess_${now.millisecondsSinceEpoch}',
      dayId: draft.dayId,
      dayCode: draft.dayCode,
      dayTitle: draft.dayTitle,
      startedAt: draft.startedAt,
      finishedAt: now,
      durationSeconds: duration,
      exercises: draft.exercises,
      note: note.trim(),
    );

    _sessions.insert(0, session);
    _activeDraft = null;
    _stopWorkoutTicker();
    stopRestTimer();
    _saveSessions();
    _saveDraft();
    HapticFeedback.heavyImpact();
    notifyListeners();

    return WorkoutFinishSummary(session: session, newPrExercises: newPrs);
  }

  void deleteSession(String sessionId) {
    _sessions.removeWhere((s) => s.id == sessionId);
    _saveSessions();
    notifyListeners();
  }

  // --- Rest Timer (isolated via ValueNotifier for 120fps glass rendering) ---

  void _syncRestNotifier() {
    restTimerNotifier.value = (
      remaining: _restRemainingSeconds,
      total: _restTotalSeconds,
    );
  }

  void startRestTimer(int seconds) {
    _restTimer?.cancel();
    _restTotalSeconds = seconds;
    _restRemainingSeconds = seconds;
    _syncRestNotifier();

    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_restRemainingSeconds <= 1) {
        _restRemainingSeconds = 0;
        timer.cancel();
        HapticFeedback.heavyImpact();
        _syncRestNotifier();
      } else {
        _restRemainingSeconds--;
        _syncRestNotifier();
      }
    });
  }

  void adjustRestTimer(int deltaSeconds) {
    if (!isRestTimerActive) {
      if (deltaSeconds > 0) startRestTimer(deltaSeconds);
      return;
    }
    final next = _restRemainingSeconds + deltaSeconds;
    if (next <= 0) {
      stopRestTimer();
      return;
    }
    _restRemainingSeconds = next;
    if (next > _restTotalSeconds) _restTotalSeconds = next;
    _syncRestNotifier();
  }

  void stopRestTimer() {
    _restTimer?.cancel();
    _restRemainingSeconds = 0;
    _restTotalSeconds = 0;
    _syncRestNotifier();
  }

  void _startWorkoutTicker() {
    _workoutTicker?.cancel();
    elapsedSecondsNotifier.value = activeWorkoutElapsedSeconds;
    _workoutTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_activeDraft != null) {
        elapsedSecondsNotifier.value = activeWorkoutElapsedSeconds;
      }
    });
  }

  void _stopWorkoutTicker() {
    _workoutTicker?.cancel();
    _workoutTicker = null;
    elapsedSecondsNotifier.value = 0;
  }

  // --- Program Editor CRUD ---

  void addWorkoutDay(String code, String title, String subtitle) {
    final day = WorkoutDayTemplate(
      id: 'day_${DateTime.now().millisecondsSinceEpoch}',
      code: code.trim().isEmpty ? 'C' : code.trim().toUpperCase(),
      title: title.trim(),
      subtitle: subtitle.trim(),
      exercises: const [],
    );
    _programDays = [..._programDays, day];
    _saveProgram();
    notifyListeners();
  }

  void deleteWorkoutDay(String dayId) {
    if (_programDays.length <= 1) return;
    _programDays = _programDays.where((d) => d.id != dayId).toList();
    _saveProgram();
    notifyListeners();
  }

  void addExercise(String dayId, ExerciseTemplate exercise) {
    _programDays = _programDays.map((d) {
      if (d.id != dayId) return d;
      return d.copyWith(exercises: [...d.exercises, exercise]);
    }).toList();
    _saveProgram();
    notifyListeners();
  }

  void updateExercise(String dayId, ExerciseTemplate updated) {
    _programDays = _programDays.map((d) {
      if (d.id != dayId) return d;
      return d.copyWith(
        exercises: d.exercises
            .map((e) => e.id == updated.id ? updated : e)
            .toList(),
      );
    }).toList();
    _saveProgram();
    notifyListeners();
  }

  void deleteExercise(String dayId, String exerciseId) {
    _programDays = _programDays.map((d) {
      if (d.id != dayId) return d;
      return d.copyWith(
        exercises: d.exercises.where((e) => e.id != exerciseId).toList(),
      );
    }).toList();
    _saveProgram();
    notifyListeners();
  }

  void moveExercise(String dayId, int oldIndex, int newIndex) {
    _programDays = _programDays.map((d) {
      if (d.id != dayId) return d;
      final list = List<ExerciseTemplate>.from(d.exercises);
      if (newIndex < 0 || newIndex >= list.length) return d;
      final item = list.removeAt(oldIndex);
      list.insert(newIndex, item);
      return d.copyWith(exercises: list);
    }).toList();
    _saveProgram();
    notifyListeners();
  }

  void resetProgramToDefault() {
    _programDays = DefaultProgram.buildDefaultDays();
    _saveProgram();
    notifyListeners();
  }

  // --- Body Weight ---

  double? get latestBodyWeight =>
      _weightEntries.isEmpty ? null : _weightEntries.last.weightKg;

  double? get sevenDayAverageWeight {
    if (_weightEntries.isEmpty) return null;
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final recent = _weightEntries.where((e) {
      final dt = DateTime.tryParse(e.dateIso);
      return dt != null && !dt.isBefore(cutoff);
    }).toList();
    final list = recent.isNotEmpty ? recent : _weightEntries;
    final sum = list.fold<double>(0, (p, e) => p + e.weightKg);
    return sum / list.length;
  }

  void logBodyWeight(double weightKg, {String? dateIso}) {
    final key = dateIso ?? todayIsoDate();
    _weightEntries.removeWhere((e) => e.dateIso == key);
    _weightEntries.add(BodyWeightEntry(dateIso: key, weightKg: weightKg));
    _weightEntries.sort((a, b) => a.dateIso.compareTo(b.dateIso));
    _saveWeights();
    notifyListeners();
  }

  void deleteBodyWeight(String dateIso) {
    _weightEntries.removeWhere((e) => e.dateIso == dateIso);
    _saveWeights();
    notifyListeners();
  }

  // --- Nutrition & Daily Habits ---

  DailyNutritionLog nutritionForDate(String dateIso) {
    return _nutritionLogs[dateIso] ?? DailyNutritionLog(dateIso: dateIso);
  }

  void updateNutrition(String dateIso, DailyNutritionLog updated) {
    _nutritionLogs[dateIso] = updated;
    _saveNutrition();
    notifyListeners();
  }

  void addQuickNutrition(
    String dateIso, {
    int addCalories = 0,
    int addProtein = 0,
    int addFat = 0,
    int addCarbs = 0,
    int addWaterMl = 0,
  }) {
    final cur = nutritionForDate(dateIso);
    updateNutrition(
      dateIso,
      cur.copyWith(
        calories: (cur.calories + addCalories).clamp(0, 15000),
        proteinGrams: (cur.proteinGrams + addProtein).clamp(0, 500),
        fatGrams: (cur.fatGrams + addFat).clamp(0, 400),
        carbsGrams: (cur.carbsGrams + addCarbs).clamp(0, 1500),
        waterMl: (cur.waterMl + addWaterMl).clamp(0, 10000),
      ),
    );
  }

  void addMealEntry(String dateIso, MealEntry meal) {
    final cur = nutritionForDate(dateIso);
    updateNutrition(
      dateIso,
      cur.copyWith(
        calories: (cur.calories + meal.calories).clamp(0, 15000),
        proteinGrams: (cur.proteinGrams + meal.protein).clamp(0, 500),
        fatGrams: (cur.fatGrams + meal.fat).clamp(0, 400),
        carbsGrams: (cur.carbsGrams + meal.carbs).clamp(0, 1500),
        meals: [meal, ...cur.meals],
      ),
    );
  }

  void deleteMealEntry(String dateIso, String mealId) {
    final cur = nutritionForDate(dateIso);
    final idx = cur.meals.indexWhere((m) => m.id == mealId);
    if (idx == -1) return;
    final meal = cur.meals[idx];
    final nextMeals = List<MealEntry>.from(cur.meals)..removeAt(idx);
    updateNutrition(
      dateIso,
      cur.copyWith(
        calories: (cur.calories - meal.calories).clamp(0, 15000),
        proteinGrams: (cur.proteinGrams - meal.protein).clamp(0, 500),
        fatGrams: (cur.fatGrams - meal.fat).clamp(0, 400),
        carbsGrams: (cur.carbsGrams - meal.carbs).clamp(0, 1500),
        meals: nextMeals,
      ),
    );
  }

  // --- Settings & JSON Export/Import ---

  void updateSettings(UserSettings next) {
    _settings = next;
    _saveSettings();
    notifyListeners();
  }

  String exportProgramJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'swiryyyyGYM',
      'type': 'program',
      'programDays': _programDays.map((e) => e.toJson()).toList(),
    });
  }

  String exportFullBackupJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'swiryyyyGYM',
      'type': 'backup',
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': _settings.toJson(includeSecrets: false),
      'programDays': _programDays.map((e) => e.toJson()).toList(),
      'sessions': _sessions.map((e) => e.toJson()).toList(),
      'weightEntries': _weightEntries.map((e) => e.toJson()).toList(),
      'nutritionLogs': _nutritionLogs.map((k, v) => MapEntry(k, v.toJson())),
    });
  }

  String? importJson(String raw) {
    try {
      final decoded = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      if (decoded['programDays'] is List) {
        final days = (decoded['programDays'] as List)
            .map((e) => WorkoutDayTemplate.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (days.isNotEmpty) {
          _programDays = days;
          _saveProgram();
        }
      }
      if (decoded['sessions'] is List) {
        _sessions = (decoded['sessions'] as List)
            .map((e) => WorkoutSession.fromJson(Map<String, dynamic>.from(e)))
            .toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
        _saveSessions();
      }
      if (decoded['weightEntries'] is List) {
        _weightEntries = (decoded['weightEntries'] as List)
            .map((e) => BodyWeightEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList()
          ..sort((a, b) => a.dateIso.compareTo(b.dateIso));
        _saveWeights();
      }
      if (decoded['nutritionLogs'] is Map) {
        final map = Map<String, dynamic>.from(decoded['nutritionLogs'] as Map);
        _nutritionLogs = map.map(
          (k, v) => MapEntry(
            k,
            DailyNutritionLog.fromJson(Map<String, dynamic>.from(v as Map)),
          ),
        );
        _saveNutrition();
      }
      if (decoded['settings'] is Map) {
        final existingKey = _settings.geminiApiKey;
        final imported = UserSettings.fromJson(
          Map<String, dynamic>.from(decoded['settings'] as Map),
        );
        _settings = imported.geminiApiKey.isEmpty
            ? imported.copyWith(geminiApiKey: existingKey)
            : imported;
        _saveSettings();
      }
      notifyListeners();
      return null;
    } catch (e) {
      return 'Невірний формат JSON: $e';
    }
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    _workoutTicker?.cancel();
    restTimerNotifier.dispose();
    elapsedSecondsNotifier.dispose();
    super.dispose();
  }
}
