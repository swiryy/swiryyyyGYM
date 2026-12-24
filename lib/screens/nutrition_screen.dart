import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/gym_models.dart';
import '../state/gym_store.dart';
import '../theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/liquid_glass.dart';

class NutritionScreen extends StatefulWidget {
  final GymStore store;

  const NutritionScreen({super.key, required this.store});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  DateTime _selectedDate = DateTime.now();

  GymStore get store => widget.store;

  String get _dateKey => todayIsoDate(_selectedDate);

  bool get _isToday => _dateKey == todayIsoDate();

  @override
  Widget build(BuildContext context) {
    final log = store.nutritionForDate(_dateKey);
    final cfg = store.settings;
    final topPad = MediaQuery.of(context).padding.top;

    return ListView(
      padding: EdgeInsets.fromLTRB(18, topPad + 14, 18, 120),
      children: [
        // Header
        Row(
          children: [
            const Text(
              'Режим',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.7,
              ),
            ),
            const Spacer(),
            LiquidIconButton(
              icon: Icons.refresh_rounded,
              tooltip: 'Скинути день',
              iconColor: AppColors.textSecondary,
              onTap: () => store.updateNutrition(
                _dateKey,
                DailyNutritionLog(dateIso: _dateKey),
              ),
            ),
            const SizedBox(width: 8),
            LiquidIconButton(
              icon: Icons.tune_rounded,
              tooltip: 'Цілі та бекап',
              onTap: () => _showSettingsSheet(context),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Compact date selector bar
        LiquidGlassSurface(
          borderRadius: 20,
          blur: false,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setState(
                  () => _selectedDate =
                      _selectedDate.subtract(const Duration(days: 1)),
                ),
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                _isToday
                    ? 'Сьогодні · ${_selectedDate.day.toString().padLeft(2, '0')}.${_selectedDate.month.toString().padLeft(2, '0')}'
                    : '${_selectedDate.day.toString().padLeft(2, '0')}.${_selectedDate.month.toString().padLeft(2, '0')}.${_selectedDate.year}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              IconButton(
                onPressed: _isToday
                    ? null
                    : () => setState(
                          () => _selectedDate =
                              _selectedDate.add(const Duration(days: 1)),
                        ),
                icon: Icon(
                  Icons.chevron_right_rounded,
                  color: _isToday
                      ? AppColors.rimDark
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Precision Ring Gauges inside Liquid Glass Panel
        LiquidGlassSurface(
          borderRadius: 26,
          blur: true,
          blurSigma: 24,
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  PrecisionRingGauge(
                    progress: cfg.targetCalories > 0
                        ? log.calories / cfg.targetCalories
                        : 0,
                    valueText: '${log.calories}',
                    label: 'Калорії',
                    sublabel: 'з ${cfg.targetCalories}',
                    ringColor: AppColors.accent,
                  ),
                  PrecisionRingGauge(
                    progress: cfg.targetProtein > 0
                        ? log.proteinGrams / cfg.targetProtein
                        : 0,
                    valueText: '${log.proteinGrams} г',
                    label: 'Білок',
                    sublabel: 'з ${cfg.targetProtein} г',
                    ringColor: AppColors.textPrimary,
                  ),
                  PrecisionRingGauge(
                    progress: cfg.targetWaterMl > 0
                        ? log.waterMl / cfg.targetWaterMl
                        : 0,
                    valueText: '${(log.waterMl / 1000).toStringAsFixed(1)} л',
                    label: 'Вода',
                    sublabel: 'з ${(cfg.targetWaterMl / 1000).toStringAsFixed(1)} л',
                    ringColor: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: LiquidGlassButton(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      onTap: () =>
                          store.addQuickNutrition(_dateKey, addWaterMl: 250),
                      child: const Center(child: Text('+250 мл')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LiquidGlassButton(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      onTap: () =>
                          store.addQuickNutrition(_dateKey, addWaterMl: 500),
                      child: const Center(child: Text('+500 мл')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LiquidGlassButton(
                      prominent: true,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      onTap: () => _showCustomAddDialog(context),
                      child: const Center(child: Text('+ Їжа')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Quick meals 2x2 grid
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            'Швидкий запис їжі',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            _MealTile(
              title: 'Сніданок',
              detail: 'Яйця + канапки',
              macros: '+620 ккал · 28 г',
              onTap: () => store.addQuickNutrition(
                _dateKey,
                addCalories: 620,
                addProtein: 28,
              ),
            ),
            _MealTile(
              title: 'Обід / Вечеря',
              detail: 'М’ясо + гарнір',
              macros: '+800 ккал · 45 г',
              onTap: () => store.addQuickNutrition(
                _dateKey,
                addCalories: 800,
                addProtein: 45,
              ),
            ),
            _MealTile(
              title: 'Творог 200 г',
              detail: 'Вечірній білок',
              macros: '+350 ккал · 30 г',
              onTap: () => store.addQuickNutrition(
                _dateKey,
                addCalories: 350,
                addProtein: 30,
              ),
            ),
            _MealTile(
              title: 'Коктейль',
              detail: 'Банан + молоко',
              macros: '+480 ккал · 24 г',
              onTap: () => store.addQuickNutrition(
                _dateKey,
                addCalories: 480,
                addProtein: 24,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Daily habits panel
        LiquidGlassSurface(
          borderRadius: 24,
          blur: false,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              _HabitSwitchRow(
                title: 'Креатин моногідрат · 5 г',
                subtitle: 'Щодня для сили й об’єму м’язів',
                value: log.creatineTaken,
                onChanged: (v) => store.updateNutrition(
                  _dateKey,
                  log.copyWith(creatineTaken: v),
                ),
              ),
              const Divider(),
              _HabitSwitchRow(
                title: 'Вітамін D3 · 2000–4000 МО',
                subtitle: 'Вранці з їжею взимку',
                value: log.vitDTaken,
                onChanged: (v) => store.updateNutrition(
                  _dateKey,
                  log.copyWith(vitDTaken: v),
                ),
              ),
              const Divider(),
              _HabitValueRow(
                title: 'Кроки',
                subtitle: log.steps >= 15000
                    ? 'Висока активність — додай перекус'
                    : 'Твій темп ~${cfg.targetSteps}/день',
                value: '${log.steps}',
                onTap: () => _editStepsDialog(context, log),
              ),
              const Divider(),
              _HabitValueRow(
                title: 'Сон',
                subtitle: 'Оптимум 8–10 год',
                value: '${log.sleepHours.toStringAsFixed(1)} год',
                onTap: () => _editSleepDialog(context, log),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showCustomAddDialog(BuildContext context) {
    final calCtrl = TextEditingController(text: '350');
    final protCtrl = TextEditingController(text: '25');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Додати калорії та білок'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: calCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Калорії (ккал)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: protCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Білок (г)'),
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
              store.addQuickNutrition(
                _dateKey,
                addCalories: int.tryParse(calCtrl.text) ?? 0,
                addProtein: int.tryParse(protCtrl.text) ?? 0,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Додати'),
          ),
        ],
      ),
    );
  }

  void _editStepsDialog(BuildContext context, DailyNutritionLog log) {
    final ctrl = TextEditingController(
      text: log.steps > 0 ? '${log.steps}' : '13000',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Кроки за день'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Кількість кроків'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () {
              final steps = int.tryParse(ctrl.text) ?? log.steps;
              store.updateNutrition(_dateKey, log.copyWith(steps: steps));
              Navigator.pop(ctx);
            },
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
  }

  void _editSleepDialog(BuildContext context, DailyNutritionLog log) {
    double hours = log.sleepHours;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Сон'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${hours.toStringAsFixed(1)} год',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accent,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              Slider(
                min: 4,
                max: 12,
                divisions: 16,
                activeColor: AppColors.accent,
                value: hours.clamp(4, 12),
                onChanged: (v) => setDlg(() => hours = v),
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
                store.updateNutrition(_dateKey, log.copyWith(sleepHours: hours));
                Navigator.pop(ctx);
              },
              child: const Text('Зберегти'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    final s = store.settings;
    final calCtrl = TextEditingController(text: '${s.targetCalories}');
    final protCtrl = TextEditingController(text: '${s.targetProtein}');
    final waterCtrl = TextEditingController(text: '${s.targetWaterMl}');
    final importCtrl = TextEditingController();
    bool autoTimer = s.autoStartRestTimer;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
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
                const Text(
                  'Налаштування swiryyyyGYM',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: calCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Ккал/день'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: protCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Білок (г)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: waterCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Вода (мл)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.accent,
                  title: const Text('Автозапуск таймера після підходу'),
                  value: autoTimer,
                  onChanged: (v) => setSheet(() => autoTimer = v),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: LiquidGlassButton(
                    prominent: true,
                    onTap: () {
                      store.updateSettings(
                        s.copyWith(
                          targetCalories:
                              int.tryParse(calCtrl.text) ?? s.targetCalories,
                          targetProtein:
                              int.tryParse(protCtrl.text) ?? s.targetProtein,
                          targetWaterMl:
                              int.tryParse(waterCtrl.text) ?? s.targetWaterMl,
                          autoStartRestTimer: autoTimer,
                        ),
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Center(child: Text('Зберегти цілі')),
                  ),
                ),
                const Divider(height: 28),
                const Text(
                  'Бекап даних (JSON)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: LiquidGlassButton(
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: store.exportFullBackupJson()),
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Бекап скопійовано')),
                      );
                    },
                    child: const Center(child: Text('Скопіювати повний бекап')),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: importCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Відновити з JSON-бекапу',
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: LiquidGlassButton(
                    onTap: () {
                      final err = store.importJson(importCtrl.text.trim());
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(err ?? 'Дані відновлено')),
                      );
                    },
                    child: const Center(child: Text('Імпортувати бекап')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MealTile extends StatelessWidget {
  final String title;
  final String detail;
  final String macros;
  final VoidCallback onTap;

  const _MealTile({
    required this.title,
    required this.detail,
    required this.macros,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: LiquidGlassSurface(
        borderRadius: 20,
        blur: false,
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Icon(
                  Icons.add_rounded,
                  size: 17,
                  color: AppColors.accent,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  macros,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitSwitchRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _HabitSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            activeThumbColor: const Color(0xFF07080A),
            activeTrackColor: AppColors.accent,
            value: value,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              onChanged(v);
            },
          ),
        ],
      ),
    );
  }
}

class _HabitValueRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final VoidCallback onTap;

  const _HabitValueRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
