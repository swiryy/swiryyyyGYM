import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/gym_models.dart';
import '../state/gym_store.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

class WorkoutScreen extends StatefulWidget {
  final GymStore store;

  const WorkoutScreen({super.key, required this.store});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final Set<String> _expandedTips = {};

  GymStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    final draft = store.activeDraft;
    if (draft != null) {
      return _buildActiveWorkout(context, draft);
    }
    return _buildIdleDashboard(context);
  }

  // ==================== IDLE DASHBOARD ====================

  Widget _buildIdleDashboard(BuildContext context) {
    final nextDay = store.recommendedNextDay;
    final otherDays =
        store.programDays.where((d) => d.id != nextDay.id).toList();
    final weekDone = store.workoutsThisWeek;
    final weekGoal = store.settings.weeklyWorkoutsGoal;
    final latestWeight = store.latestBodyWeight ?? 65.0;
    final topPad = MediaQuery.of(context).padding.top;

    return ListView(
      padding: EdgeInsets.fromLTRB(18, topPad + 14, 18, 120),
      children: [
        // Editorial header (zero cheesy logo tile)
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 25,
                  letterSpacing: -0.9,
                  height: 1.0,
                ),
                children: [
                  TextSpan(
                    text: 'swiryyyy',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: 'GYM',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            LiquidIconButton(
              icon: Icons.timer_outlined,
              tooltip: 'Таймер відпочинку',
              onTap: () => _showQuickTimerSheet(context),
            ),
          ],
        ),
        const SizedBox(height: 22),

        // Open typographic metrics strip (proximity before containers)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Цього тижня',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$weekDone',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.0,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          ' / $weekGoal',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 44,
                color: AppColors.hairline,
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ранкова вага',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          latestWeight.toStringAsFixed(1),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.0,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const Text(
                          ' кг',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Single Unmistakable Focal Point: Hero Liquid Glass Card
        LiquidGlassSurface(
          borderRadius: 28,
          blur: true,
          blurSigma: 26,
          accentRim: true,
          elevatedShadow: true,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Наступне тренування',
                    style: TextStyle(
                      color: AppColors.accent.withValues(alpha: 0.92),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${nextDay.exercises.length} вправ',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                nextDay.title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.9,
                  height: 1.05,
                ),
              ),
              if (nextDay.subtitle.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  nextDay.subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.5,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 14),
              for (int i = 0; i < nextDay.exercises.length && i < 5; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          nextDay.exercises[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${nextDay.exercises[i].targetSets}×${nextDay.exercises[i].repRangeLabel}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              if (nextDay.exercises.length > 5)
                Padding(
                  padding: const EdgeInsets.only(left: 20, bottom: 4),
                  child: Text(
                    '+ ще ${nextDay.exercises.length - 5} вправи',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: LiquidGlassButton(
                  prominent: true,
                  onTap: () => store.startWorkout(nextDay),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.play_arrow_rounded, size: 22),
                      const SizedBox(width: 6),
                      Text('Почати ${nextDay.title}'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Other days (never duplicate the hero day)
        if (otherDays.isNotEmpty) ...[
          const SizedBox(height: 26),
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              'Інший день',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final day in otherDays)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  store.startWorkout(day);
                },
                child: LiquidGlassSurface(
                  borderRadius: 22,
                  blur: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: AppColors.rimMid),
                        ),
                        child: Center(
                          child: Text(
                            day.code,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              day.title,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${day.exercises.length} вправ · ${day.subtitle}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],

        // Quiet progression note (no container noise)
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            'Подвійна прогресія: коли у всіх підходах робиш верхню межу повторів, додаток підкаже додати +2.5 кг на наступне тренування.',
            style: TextStyle(
              color: AppColors.textMuted.withValues(alpha: 0.9),
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  // ==================== ACTIVE WORKOUT ====================

  Widget _buildActiveWorkout(BuildContext context, ActiveWorkoutDraft draft) {
    final progress =
        draft.totalSets > 0 ? draft.completedSets / draft.totalSets : 0.0;
    final topPad = MediaQuery.of(context).padding.top;

    return Column(
      children: [
        // Frosted Active Session Bar
        LiquidGlassSurface(
          borderRadius: 0,
          blur: true,
          blurSigma: 26,
          tintColor: const Color(0xBA0B0D12),
          padding: EdgeInsets.fromLTRB(14, topPad + 10, 14, 12),
          child: Column(
            children: [
              Row(
                children: [
                  LiquidIconButton(
                    icon: Icons.close_rounded,
                    size: 38,
                    iconColor: AppColors.textSecondary,
                    tooltip: 'Скасувати тренування',
                    onTap: () => _confirmCancel(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          draft.dayTitle,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            ValueListenableBuilder<int>(
                              valueListenable: store.elapsedSecondsNotifier,
                              builder: (_, secs, _) => Text(
                                formatDuration(secs),
                                style: const TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            const Text(
                              '  ·  ',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                            Text(
                              '${draft.completedSets} з ${draft.totalSets} підходів',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  LiquidIconButton(
                    icon: Icons.timer_outlined,
                    size: 38,
                    tooltip: 'Таймер відпочинку',
                    onTap: () => _showQuickTimerSheet(context),
                  ),
                  const SizedBox(width: 8),
                  LiquidGlassButton(
                    prominent: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    onTap: () => _confirmFinish(context, draft),
                    child: const Text(
                      'Готово',
                      style: TextStyle(fontSize: 13.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
            ],
          ),
        ),

        // Scrollable Exercise Blocks
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 170),
            children: [
              _buildWarmupCard(draft),
              const SizedBox(height: 14),
              for (int exIdx = 0; exIdx < draft.exercises.length; exIdx++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _buildExerciseCard(
                    context,
                    exIdx,
                    draft.exercises[exIdx],
                  ),
                ),
              // Quiet posture cooldown note
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Row(
                  children: const [
                    Icon(
                      Icons.accessibility_new_rounded,
                      size: 17,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Заминка: 2×30 с розтяжка грудних біля стійки (для рівної постави).',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWarmupCard(ActiveWorkoutDraft draft) {
    final allDone = draft.warmupChecks.every((v) => v);
    return LiquidGlassSurface(
      borderRadius: 22,
      blur: false,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: !allDone,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          leading: Icon(
            allDone
                ? Icons.check_circle_rounded
                : Icons.directions_run_rounded,
            size: 20,
            color: allDone ? AppColors.accent : AppColors.textSecondary,
          ),
          title: const Text(
            'Розминка (7–10 хв)',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
          ),
          subtitle: Text(
            allDone ? 'Виконано' : 'Перед першим робочим підходом',
            style: TextStyle(
              color: allDone ? AppColors.accent : AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          children: [
            for (int i = 0; i < DefaultProgram.warmupItems.length; i++)
              CheckboxListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.accent,
                checkColor: const Color(0xFF07080A),
                value: i < draft.warmupChecks.length
                    ? draft.warmupChecks[i]
                    : false,
                onChanged: (_) => store.toggleWarmupCheck(i),
                title: Text(
                  DefaultProgram.warmupItems[i],
                  style: TextStyle(
                    fontSize: 13,
                    color: (i < draft.warmupChecks.length &&
                            draft.warmupChecks[i])
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    decoration: (i < draft.warmupChecks.length &&
                            draft.warmupChecks[i])
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseCard(
    BuildContext context,
    int exIdx,
    ExerciseSessionLog ex,
  ) {
    final prev = store.lastLogForExercise(ex.exerciseId);
    final shouldBump = store.shouldIncreaseWeight(ex.exerciseId, ex.maxReps);
    final tipExpanded = _expandedTips.contains(ex.exerciseId);

    return LiquidGlassSurface(
      borderRadius: 24,
      blur: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${ex.muscleGroup}  ·  ${ex.sets.length} × ${ex.minReps}–${ex.maxReps}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (shouldBump) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentGlow,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.accentRim,
                                width: 0.8,
                              ),
                            ),
                            child: const Text(
                              '+2.5 кг',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${exIdx + 1}. ${ex.exerciseName}',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (ex.tip.isNotEmpty)
                IconButton(
                  tooltip: 'Техніка',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    setState(() {
                      if (tipExpanded) {
                        _expandedTips.remove(ex.exerciseId);
                      } else {
                        _expandedTips.add(ex.exerciseId);
                      }
                    });
                  },
                  icon: Icon(
                    tipExpanded
                        ? Icons.info_rounded
                        : Icons.info_outline_rounded,
                    color: tipExpanded
                        ? AppColors.accent
                        : AppColors.textMuted,
                    size: 20,
                  ),
                ),
            ],
          ),
          if (tipExpanded && ex.tip.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Text(
                ex.tip,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ),
          ],
          if (prev != null) ...[
            const SizedBox(height: 6),
            Text(
              'Минулого разу: ${prev.sets.where((s) => s.completed).map((s) => '${formatWeight(s.weight, bodyweight: ex.isBodyweight)} × ${s.reps}').join('  ·  ')}',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 14),
          // Minimal column headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                const SizedBox(
                  width: 24,
                  child: Text(
                    '#',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Text(
                    ex.isBodyweight ? 'Додат. вага (кг)' : 'Вага (кг)',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  flex: 4,
                  child: Text(
                    'Повтори',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          const SizedBox(height: 6),
          for (int setIdx = 0; setIdx < ex.sets.length; setIdx++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _SetRowWidget(
                index: setIdx,
                setLog: ex.sets[setIdx],
                isBodyweight: ex.isBodyweight,
                canDelete: ex.sets.length > 1,
                onWeightChanged: (w) =>
                    store.updateDraftSet(exIdx, setIdx, weight: w),
                onRepsChanged: (r) =>
                    store.updateDraftSet(exIdx, setIdx, reps: r),
                onToggleComplete: () => store.updateDraftSet(
                  exIdx,
                  setIdx,
                  completed: !ex.sets[setIdx].completed,
                ),
                onDelete: () => store.removeDraftSet(exIdx, setIdx),
              ),
            ),
          const SizedBox(height: 2),
          Row(
            children: [
              GestureDetector(
                onTap: () => store.addDraftSet(exIdx),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Підхід',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => store.startRestTimer(ex.restSeconds),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        size: 15,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        formatDuration(ex.restSeconds),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== SHEETS & DIALOGS ====================

  void _showQuickTimerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Таймер відпочинку',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'База: 2–3 хв · Ізоляція: 60–90 с',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final sec in [60, 75, 90, 120, 150, 180])
                  LiquidGlassButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    onTap: () {
                      store.startRestTimer(sec);
                      Navigator.pop(ctx);
                    },
                    child: Text(
                      sec >= 60 && sec % 60 == 0
                          ? '${sec ~/ 60} хв'
                          : '$sec с',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Скасувати тренування?'),
        content: const Text(
          'Записані підходи цього тренування не збережуться.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Назад'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              store.cancelActiveWorkout();
              Navigator.pop(ctx);
            },
            child: const Text('Скасувати'),
          ),
        ],
      ),
    );
  }

  void _confirmFinish(BuildContext context, ActiveWorkoutDraft draft) {
    final noteCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Завершити тренування'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Виконано ${draft.completedSets} з ${draft.totalSets} підходів.',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Нотатка (необов’язково)',
                hintText: 'Напр.: тренер підправив техніку присіду',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Продовжити'),
          ),
          FilledButton(
            onPressed: () {
              final summary = store.finishActiveWorkout(note: noteCtrl.text);
              Navigator.pop(ctx);
              if (summary != null && context.mounted) {
                _showSummaryDialog(context, summary);
              }
            },
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
  }

  void _showSummaryDialog(BuildContext context, WorkoutFinishSummary summary) {
    final s = summary.session;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Тренування збережено'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.dayTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 14),
            _SummaryRow('Тривалість', formatDuration(s.durationSeconds)),
            _SummaryRow('Підходів', '${s.completedSets}'),
            _SummaryRow('Тоннаж', '${s.totalVolume.toStringAsFixed(0)} кг'),
            if (summary.newPrExercises.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Нові рекорди (PR)',
                style: TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
              ...summary.newPrExercises.map(
                (pr) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    '· $pr',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _SetRowWidget extends StatelessWidget {
  final int index;
  final SetLog setLog;
  final bool isBodyweight;
  final bool canDelete;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<int> onRepsChanged;
  final VoidCallback onToggleComplete;
  final VoidCallback onDelete;

  const _SetRowWidget({
    required this.index,
    required this.setLog,
    required this.isBodyweight,
    required this.canDelete,
    required this.onWeightChanged,
    required this.onRepsChanged,
    required this.onToggleComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final done = setLog.completed;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: done
            ? AppColors.accentGlow
            : Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: done ? AppColors.accentRim : AppColors.hairline,
          width: 0.9,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onLongPress: canDelete ? onDelete : null,
            child: SizedBox(
              width: 22,
              child: Text(
                '${index + 1}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: done ? AppColors.accent : AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Row(
              children: [
                _MiniStep(
                  icon: Icons.remove_rounded,
                  onTap: () => onWeightChanged(
                    (setLog.weight - 2.5).clamp(0, 500),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _editNumberDialog(
                      context,
                      title: isBodyweight
                          ? 'Додаткова вага (кг, 0 = своя)'
                          : 'Вага (кг)',
                      initial: setLog.weight == setLog.weight.roundToDouble()
                          ? setLog.weight.toInt().toString()
                          : setLog.weight.toStringAsFixed(1),
                      decimal: true,
                      onSave: (v) {
                        final parsed = double.tryParse(v.replaceAll(',', '.'));
                        if (parsed != null && parsed >= 0) {
                          onWeightChanged(parsed);
                        }
                      },
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        isBodyweight && setLog.weight <= 0
                            ? 'Своя'
                            : (setLog.weight == setLog.weight.roundToDouble()
                                ? '${setLog.weight.toInt()}'
                                : setLog.weight.toStringAsFixed(1)),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
                _MiniStep(
                  icon: Icons.add_rounded,
                  onTap: () => onWeightChanged(
                    (setLog.weight + 2.5).clamp(0, 500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: Row(
              children: [
                _MiniStep(
                  icon: Icons.remove_rounded,
                  onTap: () => onRepsChanged((setLog.reps - 1).clamp(0, 100)),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _editNumberDialog(
                      context,
                      title: 'Кількість повторень',
                      initial: '${setLog.reps}',
                      decimal: false,
                      onSave: (v) {
                        final parsed = int.tryParse(v);
                        if (parsed != null && parsed >= 0) {
                          onRepsChanged(parsed);
                        }
                      },
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        '${setLog.reps}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
                _MiniStep(
                  icon: Icons.add_rounded,
                  onTap: () => onRepsChanged((setLog.reps + 1).clamp(0, 100)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onToggleComplete,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 38,
              height: 36,
              decoration: BoxDecoration(
                color: done
                    ? AppColors.accent
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: done ? AppColors.accent : AppColors.rimMid,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 20,
                color: done ? const Color(0xFF07080A) : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _editNumberDialog(
    BuildContext context, {
    required String title,
    required String initial,
    required bool decimal,
    required ValueChanged<String> onSave,
  }) {
    final ctrl = TextEditingController(text: initial);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 16)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          onSubmitted: (v) {
            onSave(v);
            Navigator.pop(ctx);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () {
              onSave(ctrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('ОК'),
          ),
        ],
      ),
    );
  }
}

class _MiniStep extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniStep({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 27,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Icon(icon, size: 15, color: AppColors.textSecondary),
      ),
    );
  }
}
