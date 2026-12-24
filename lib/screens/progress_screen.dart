import 'package:flutter/material.dart';
import '../models/gym_models.dart';
import '../state/gym_store.dart';
import '../theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/liquid_glass.dart';

class ProgressScreen extends StatefulWidget {
  final GymStore store;

  const ProgressScreen({super.key, required this.store});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String? _selectedExerciseId;

  GymStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    final allExercises = store.allKnownExercises;
    if (_selectedExerciseId == null && allExercises.isNotEmpty) {
      _selectedExerciseId = allExercises.first.id;
    }
    final selectedEx = allExercises.isEmpty
        ? null
        : allExercises.firstWhere(
            (e) => e.id == _selectedExerciseId,
            orElse: () => allExercises.first,
          );

    final latestW = store.latestBodyWeight;
    final avg7 = store.sevenDayAverageWeight;
    final startW = store.weightEntries.isNotEmpty
        ? store.weightEntries.first.weightKg
        : null;
    final deltaW =
        (latestW != null && startW != null) ? (latestW - startW) : 0.0;

    final weightPoints = store.weightEntries
        .map((e) => ChartPoint(label: _shortDate(e.dateIso), value: e.weightKg))
        .toList();

    final exHistory = selectedEx == null
        ? <ExerciseProgressPoint>[]
        : store.historyForExercise(selectedEx.id);

    final exChartPoints = exHistory
        .map(
          (p) => ChartPoint(
            label: '${p.date.day}.${p.date.month.toString().padLeft(2, '0')}',
            value: (selectedEx?.isBodyweight == true && p.bestWeight <= 0)
                ? p.bestReps.toDouble()
                : p.bestWeight,
          ),
        )
        .toList();

    final topPad = MediaQuery.of(context).padding.top;

    return ListView(
      padding: EdgeInsets.fromLTRB(18, topPad + 14, 18, 120),
      children: [
        const Text(
          'Прогрес',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 18),

        // Open monochrome KPI strip (zero rainbow tiles)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              _InlineKpi(
                label: 'Тренувань',
                value: '${store.sessions.length}',
              ),
              _VertSep(),
              _InlineKpi(
                label: 'Тоннаж',
                value: store.totalLifetimeVolume >= 1000
                    ? '${(store.totalLifetimeVolume / 1000).toStringAsFixed(1)} т'
                    : '${store.totalLifetimeVolume.toStringAsFixed(0)} кг',
              ),
              _VertSep(),
              _InlineKpi(
                label: 'Зміна ваги',
                value:
                    '${deltaW >= 0 ? '+' : ''}${deltaW.toStringAsFixed(1)} кг',
                highlight: deltaW > 0,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Body Weight Liquid Glass Panel
        LiquidGlassSurface(
          borderRadius: 26,
          blur: true,
          blurSigma: 22,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Вага тіла',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'Темп: +0.25–0.4 кг/тиж',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  LiquidGlassButton(
                    prominent: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    onTap: () => _showWeightDialog(context),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 17),
                        SizedBox(width: 4),
                        Text('Вага', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    latestW != null ? latestW.toStringAsFixed(1) : '—',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.0,
                      color: AppColors.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Text(
                    ' кг',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (avg7 != null)
                    Text(
                      '7 дн. сер.: ${avg7.toStringAsFixed(1)} кг',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              MetricLineChart(
                points: weightPoints,
                lineColor: AppColors.accent,
                unit: 'кг',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Exercise Progress Panel
        LiquidGlassSurface(
          borderRadius: 24,
          blur: false,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Прогрес по вправах',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 12),
              if (selectedEx != null) ...[
                GestureDetector(
                  onTap: () =>
                      _showExercisePickerSheet(context, allExercises),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.rimMid),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedEx.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.unfold_more_rounded,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                if (exHistory.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'PR вага: ${formatWeight(store.bestWeightForExercise(selectedEx.id), bodyweight: selectedEx.isBodyweight)}',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        '   ·   ',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                      Text(
                        'Макс. повт.: ${store.bestRepsForExercise(selectedEx.id)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                MetricLineChart(
                  points: exChartPoints,
                  lineColor: AppColors.textPrimary,
                  unit: selectedEx.isBodyweight ? 'повт' : 'кг',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),

        // History section
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            'Історія тренувань',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        if (store.sessions.isEmpty)
          LiquidGlassSurface(
            borderRadius: 22,
            blur: false,
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 18),
            child: const Center(
              child: Text(
                'Після першого тренування тут з’явиться твоя історія',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          )
        else
          for (final s in store.sessions)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () => _showSessionDetail(context, s),
                child: LiquidGlassSurface(
                  borderRadius: 20,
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
                          color: AppColors.accentGlow,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: AppColors.accentRim,
                            width: 0.8,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            s.dayCode,
                            style: const TextStyle(
                              color: AppColors.accent,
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
                              s.dayTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_formatDateTime(s.startedAt)} · ${formatDuration(s.durationSeconds)} · ${s.completedSets} підх. · ${s.totalVolume.toStringAsFixed(0)} кг',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }

  void _showExercisePickerSheet(
    BuildContext context,
    List<ExerciseTemplate> exercises,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        builder: (_, scrollCtrl) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Вибери вправу',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: scrollCtrl,
                  itemCount: exercises.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, idx) {
                    final ex = exercises[idx];
                    final selected = ex.id == _selectedExerciseId;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        ex.name,
                        style: TextStyle(
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w500,
                          color: selected
                              ? AppColors.accent
                              : AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        ex.muscleGroup,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      trailing: selected
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppColors.accent,
                            )
                          : null,
                      onTap: () {
                        setState(() => _selectedExerciseId = ex.id);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWeightDialog(BuildContext context) {
    double val = store.latestBodyWeight ?? 65.0;
    final ctrl = TextEditingController(text: val.toStringAsFixed(1));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Ранкова вага'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Зважуйся вранці натщесерце 2–3 рази на тиждень.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  LiquidIconButton(
                    icon: Icons.remove_rounded,
                    size: 40,
                    onTap: () {
                      val = (val - 0.1).clamp(35, 200);
                      ctrl.text = val.toStringAsFixed(1);
                      setDlgState(() {});
                    },
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      textAlign: TextAlign.center,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                      decoration: const InputDecoration(suffixText: 'кг'),
                      onChanged: (s) {
                        final p = double.tryParse(s.replaceAll(',', '.'));
                        if (p != null) val = p;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  LiquidIconButton(
                    icon: Icons.add_rounded,
                    size: 40,
                    onTap: () {
                      val = (val + 0.1).clamp(35, 200);
                      ctrl.text = val.toStringAsFixed(1);
                      setDlgState(() {});
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Скасувати'),
            ),
            FilledButton(
              onPressed: () {
                final parsed =
                    double.tryParse(ctrl.text.replaceAll(',', '.')) ?? val;
                if (parsed >= 35 && parsed <= 250) {
                  store.logBodyWeight(parsed);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Зберегти'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSessionDetail(BuildContext context, WorkoutSession s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (_, scrollCtrl) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.dayTitle,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${_formatDateTime(s.startedAt)} · ${formatDuration(s.durationSeconds)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  LiquidIconButton(
                    icon: Icons.delete_outline_rounded,
                    size: 38,
                    iconColor: AppColors.danger,
                    onTap: () {
                      store.deleteSession(s.id);
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
              if (s.note.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Нотатка: ${s.note}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  controller: scrollCtrl,
                  itemCount: s.exercises.length,
                  separatorBuilder: (_, _) => const Divider(height: 20),
                  itemBuilder: (_, idx) {
                    final ex = s.exercises[idx];
                    final doneSets = ex.sets.where((set) => set.completed);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ex.exerciseName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (doneSets.isEmpty)
                          const Text(
                            'Пропущено',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12.5,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: doneSets
                                .map(
                                  (set) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.hairline,
                                      ),
                                    ),
                                    child: Text(
                                      '${formatWeight(set.weight, bodyweight: ex.isBodyweight)} × ${set.reps}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _shortDate(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    return '${parts[2]}.${parts[1]}';
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d.$m.${dt.year} $hh:$mm';
  }
}

class _InlineKpi extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _InlineKpi({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: highlight ? AppColors.accent : AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _VertSep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: AppColors.hairline,
    );
  }
}
