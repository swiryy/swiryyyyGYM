import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/gym_models.dart';
import '../state/gym_store.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

class ProgramScreen extends StatefulWidget {
  final GymStore store;

  const ProgramScreen({super.key, required this.store});

  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends State<ProgramScreen> {
  String? _selectedDayId;

  GymStore get store => widget.store;

  int get _currentDayIndex {
    if (_selectedDayId != null) {
      final idx = store.programDays.indexWhere((d) => d.id == _selectedDayId);
      if (idx != -1) return idx;
    }
    return 0;
  }

  WorkoutDayTemplate get _currentDay => store.programDays[_currentDayIndex];

  @override
  Widget build(BuildContext context) {
    final day = _currentDay;
    final topPad = MediaQuery.of(context).padding.top;

    return Column(
      children: [
        // Clean header with Liquid Glass icon controls (NO overlapping FAB!)
        Padding(
          padding: EdgeInsets.fromLTRB(18, topPad + 14, 18, 12),
          child: Row(
            children: [
              const Text(
                'Програма',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.7,
                ),
              ),
              const Spacer(),
              LiquidIconButton(
                icon: Icons.add_rounded,
                iconColor: AppColors.accent,
                tooltip: 'Додати вправу',
                onTap: () => _showExerciseEditor(context, day.id),
              ),
              const SizedBox(width: 8),
              LiquidIconButton(
                icon: Icons.ios_share_rounded,
                tooltip: 'Поділитись з другом',
                onTap: () => _showShareProgramSheet(context),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                color: const Color(0xF0151922),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: AppColors.rimMid),
                ),
                onSelected: (val) {
                  if (val == 'add_day') {
                    _showAddDayDialog(context);
                  } else if (val == 'delete_day') {
                    store.deleteWorkoutDay(day.id);
                    setState(() => _selectedDayId = null);
                  } else if (val == 'reset') {
                    _confirmReset(context);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'add_day',
                    child: Text('Додати день (напр. C)'),
                  ),
                  if (store.programDays.length > 1)
                    const PopupMenuItem(
                      value: 'delete_day',
                      child: Text(
                        'Видалити поточний день',
                        style: TextStyle(color: AppColors.danger),
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'reset',
                    child: Text('Скинути до базової A/B'),
                  ),
                ],
                child: const LiquidIconButton(
                  icon: Icons.more_horiz_rounded,
                  onTap: null,
                ),
              ),
            ],
          ),
        ),

        // iOS 26 Liquid Glass Segmented Control
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: LiquidSegmentedControl(
            labels: store.programDays.map((d) => d.title).toList(),
            selectedIndex: _currentDayIndex,
            onChanged: (idx) =>
                setState(() => _selectedDayId = store.programDays[idx].id),
          ),
        ),

        // Exercise list
        Expanded(
          child: day.exercises.isEmpty
              ? const Center(
                  child: Text(
                    'Немає вправ. Натисни «+» угорі, щоб додати.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 120),
                  itemCount: day.exercises.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final ex = day.exercises[idx];
                    return GestureDetector(
                      onTap: () =>
                          _showExerciseEditor(context, day.id, existing: ex),
                      child: LiquidGlassSurface(
                        borderRadius: 22,
                        blur: false,
                        padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: SizedBox(
                                width: 22,
                                child: Text(
                                  '${idx + 1}',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.name,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${ex.muscleGroup}  ·  ${ex.targetSets}×${ex.repRangeLabel}  ·  ${formatDuration(ex.restSeconds)}${ex.isBodyweight ? '  ·  Своя вага' : ''}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (ex.tip.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      ex.tip,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _OrderBtn(
                                  icon: Icons.keyboard_arrow_up_rounded,
                                  enabled: idx > 0,
                                  onTap: () =>
                                      store.moveExercise(day.id, idx, idx - 1),
                                ),
                                _OrderBtn(
                                  icon: Icons.keyboard_arrow_down_rounded,
                                  enabled: idx < day.exercises.length - 1,
                                  onTap: () =>
                                      store.moveExercise(day.id, idx, idx + 1),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showExerciseEditor(
    BuildContext context,
    String dayId, {
    ExerciseTemplate? existing,
  }) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final tipCtrl = TextEditingController(text: existing?.tip ?? '');
    final setsCtrl =
        TextEditingController(text: '${existing?.targetSets ?? 3}');
    final minCtrl = TextEditingController(text: '${existing?.minReps ?? 8}');
    final maxCtrl = TextEditingController(text: '${existing?.maxReps ?? 12}');
    final restCtrl =
        TextEditingController(text: '${existing?.restSeconds ?? 120}');
    String muscleGroup =
        existing?.muscleGroup ?? DefaultProgram.muscleGroups.first;
    bool isBodyweight = existing?.isBodyweight ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 26,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      existing == null ? 'Нова вправа' : 'Редагувати вправу',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    if (existing != null)
                      LiquidIconButton(
                        icon: Icons.delete_outline_rounded,
                        size: 38,
                        iconColor: AppColors.danger,
                        onTap: () {
                          store.deleteExercise(dayId, existing.id);
                          Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Назва вправи',
                    hintText: 'Напр.: Жим ногами в тренажері',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: DefaultProgram.muscleGroups.contains(muscleGroup)
                      ? muscleGroup
                      : DefaultProgram.muscleGroups.first,
                  dropdownColor: const Color(0xFF161A23),
                  decoration: const InputDecoration(labelText: 'Група м’язів'),
                  items: DefaultProgram.muscleGroups
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setSheetState(() => muscleGroup = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: setsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Підходи'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: minCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Мін. повт.'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: maxCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Макс. повт.'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: restCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Відпочинок (сек)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: AppColors.accent,
                        title: const Text(
                          'Своя вага',
                          style: TextStyle(fontSize: 13),
                        ),
                        value: isBodyweight,
                        onChanged: (v) =>
                            setSheetState(() => isBodyweight = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tipCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Нотатка по техніці / від тренера',
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: LiquidGlassButton(
                    prominent: true,
                    onTap: () {
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) return;
                      final minR = int.tryParse(minCtrl.text) ?? 8;
                      final maxR = int.tryParse(maxCtrl.text) ?? 12;
                      final item = ExerciseTemplate(
                        id: existing?.id ??
                            'ex_${DateTime.now().millisecondsSinceEpoch}',
                        name: name,
                        muscleGroup: muscleGroup,
                        targetSets:
                            (int.tryParse(setsCtrl.text) ?? 3).clamp(1, 10),
                        minReps: minR.clamp(1, 50),
                        maxReps: maxR < minR ? minR : maxR.clamp(1, 60),
                        restSeconds:
                            (int.tryParse(restCtrl.text) ?? 120).clamp(15, 600),
                        isBodyweight: isBodyweight,
                        tip: tipCtrl.text.trim(),
                      );
                      if (existing == null) {
                        store.addExercise(dayId, item);
                      } else {
                        store.updateExercise(dayId, item);
                      }
                      Navigator.pop(ctx);
                    },
                    child: Center(
                      child: Text(existing == null ? 'Додати вправу' : 'Зберегти'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddDayDialog(BuildContext context) {
    final codeCtrl = TextEditingController(text: 'C');
    final titleCtrl = TextEditingController(text: 'Full Body C');
    final subCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Новий день тренувань'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeCtrl,
              maxLength: 2,
              decoration: const InputDecoration(labelText: 'Літера (напр. C)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Назва дня'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: subCtrl,
              decoration: const InputDecoration(labelText: 'Короткий опис'),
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
              if (titleCtrl.text.trim().isEmpty) return;
              store.addWorkoutDay(codeCtrl.text, titleCtrl.text, subCtrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('Створити'),
          ),
        ],
      ),
    );
  }

  void _showShareProgramSheet(BuildContext context) {
    final importCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          20,
          22,
          MediaQuery.of(ctx).viewInsets.bottom + 26,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Обмін програмою',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Скопіюй JSON і кинь другу — у вас обох буде ідентичний план.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: LiquidGlassButton(
                prominent: true,
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: store.exportProgramJson()),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Програму скопійовано')),
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.copy_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Скопіювати JSON'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: importCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Вставити JSON від друга',
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: LiquidGlassButton(
                onTap: () {
                  final err = store.importJson(importCtrl.text.trim());
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(err ?? 'Програму імпортовано')),
                  );
                },
                child: const Center(child: Text('Імпортувати')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Скинути програму?'),
        content: const Text(
          'Поверне стандартну Full Body A / B. Історія тренувань збережеться.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Назад'),
          ),
          FilledButton(
            onPressed: () {
              store.resetProgramToDefault();
              setState(() => _selectedDayId = null);
              Navigator.pop(ctx);
            },
            child: const Text('Скинути'),
          ),
        ],
      ),
    );
  }
}

class _OrderBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _OrderBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              onTap();
            }
          : null,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icon,
          size: 19,
          color: enabled ? AppColors.textSecondary : AppColors.rimDark,
        ),
      ),
    );
  }
}
