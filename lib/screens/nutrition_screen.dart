import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/gym_models.dart';
import '../services/food_ai_service.dart';
import '../state/gym_store.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';

class NutritionScreen extends StatefulWidget {
  final GymStore store;

  const NutritionScreen({super.key, required this.store});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final ImagePicker _picker = ImagePicker();
  DateTime _selectedDate = DateTime.now();
  bool _analyzingPhoto = false;

  GymStore get store => widget.store;

  String get _dateKey => todayIsoDate(_selectedDate);

  bool get _isToday => _dateKey == todayIsoDate();

  @override
  Widget build(BuildContext context) {
    final log = store.nutritionForDate(_dateKey);
    final cfg = store.settings;
    final topPad = MediaQuery.of(context).padding.top;
    final calProgress = cfg.targetCalories > 0
        ? (log.calories / cfg.targetCalories).clamp(0.0, 1.0)
        : 0.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(18, topPad + 14, 18, 120),
      children: [
        // Minimal header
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
              tooltip: 'Цілі, AI ключ та бекап',
              onTap: () => _showSettingsSheet(context),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Date selector
        LiquidGlassSurface(
          borderRadius: 18,
          blur: false,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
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
                  fontSize: 14,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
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

        // Minimalist KBJU Hero Glass Card
        LiquidGlassSurface(
          borderRadius: 26,
          blur: true,
          blurSigma: 24,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${log.calories}',
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.3,
                      color: AppColors.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    ' / ${cfg.targetCalories} ккал',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: calProgress,
                  minHeight: 4,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
              const SizedBox(height: 18),
              // Б / Ж / В minimal columns
              Row(
                children: [
                  Expanded(
                    child: _MacroMiniCol(
                      label: 'Білки',
                      current: log.proteinGrams,
                      target: cfg.targetProtein,
                      barColor: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MacroMiniCol(
                      label: 'Жири',
                      current: log.fatGrams,
                      target: cfg.targetFat,
                      barColor: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MacroMiniCol(
                      label: 'Вуглеводи',
                      current: log.carbsGrams,
                      target: cfg.targetCarbs,
                      barColor: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Primary AI Food Photo Scan + Manual Add
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: LiquidGlassButton(
                      prominent: true,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      onTap: _analyzingPhoto
                          ? null
                          : () => _openPhotoScanPicker(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_analyzingPhoto)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          else
                            const Icon(Icons.photo_camera_outlined, size: 18),
                          const SizedBox(width: 7),
                          Text(
                            _analyzingPhoto ? 'Аналізую...' : 'Фото їжі (КБЖВ)',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: LiquidGlassButton(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      onTap: () => _showCustomAddDialog(context),
                      child: const Center(
                        child: Text('+ Вручну', style: TextStyle(fontSize: 13)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Minimal Water Bar
        LiquidGlassSurface(
          borderRadius: 20,
          blur: false,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Вода',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${(log.waterMl / 1000).toStringAsFixed(2)} / ${(cfg.targetWaterMl / 1000).toStringAsFixed(1)} л',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              LiquidGlassButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                onTap: () =>
                    store.addQuickNutrition(_dateKey, addWaterMl: 250),
                child: const Text('+250', style: TextStyle(fontSize: 12.5)),
              ),
              const SizedBox(width: 6),
              LiquidGlassButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                onTap: () =>
                    store.addQuickNutrition(_dateKey, addWaterMl: 500),
                child: const Text('+500', style: TextStyle(fontSize: 12.5)),
              ),
            ],
          ),
        ),

        // Today's scanned & logged meals
        if (log.meals.isNotEmpty) ...[
          const SizedBox(height: 22),
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              'З’їдене',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final meal in log.meals)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LiquidGlassSurface(
                borderRadius: 18,
                blur: false,
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meal.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${meal.timeLabel} · ${meal.calories} ккал · Б ${meal.protein} · Ж ${meal.fat} · В ${meal.carbs}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => store.deleteMealEntry(_dateKey, meal.id),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],

        // Minimal quick meal presets
        const SizedBox(height: 20),
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            'Швидко',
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
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 2.25,
          children: [
            _QuickMealPill(
              title: 'Сніданок',
              meta: '620 ккал · Б28 Ж24 В72',
              onTap: () => _logQuickMeal('Сніданок', 620, 28, 24, 72),
            ),
            _QuickMealPill(
              title: 'Обід / Вечеря',
              meta: '800 ккал · Б45 Ж22 В98',
              onTap: () => _logQuickMeal('Обід / Вечеря', 800, 45, 22, 98),
            ),
            _QuickMealPill(
              title: 'Творог 200 г',
              meta: '350 ккал · Б30 Ж10 В34',
              onTap: () => _logQuickMeal('Творог 200 г', 350, 30, 10, 34),
            ),
            _QuickMealPill(
              title: 'Коктейль',
              meta: '480 ккал · Б24 Ж14 В64',
              onTap: () => _logQuickMeal('Коктейль', 480, 24, 14, 64),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Ultra-clean 1-line daily habits
        LiquidGlassSurface(
          borderRadius: 22,
          blur: false,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              _SimpleSwitchRow(
                title: 'Креатин 5 г',
                value: log.creatineTaken,
                onChanged: (v) => store.updateNutrition(
                  _dateKey,
                  log.copyWith(creatineTaken: v),
                ),
              ),
              const Divider(),
              _SimpleSwitchRow(
                title: 'Вітамін D3',
                value: log.vitDTaken,
                onChanged: (v) => store.updateNutrition(
                  _dateKey,
                  log.copyWith(vitDTaken: v),
                ),
              ),
              const Divider(),
              _SimpleValueRow(
                title: 'Кроки',
                value: '${log.steps}',
                onTap: () => _editStepsDialog(context, log),
              ),
              const Divider(),
              _SimpleValueRow(
                title: 'Сон',
                value: '${log.sleepHours.toStringAsFixed(1)} год',
                onTap: () => _editSleepDialog(context, log),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _logQuickMeal(String name, int cal, int p, int f, int c) {
    HapticFeedback.selectionClick();
    store.addMealEntry(
      _dateKey,
      MealEntry(
        id: 'meal_${DateTime.now().millisecondsSinceEpoch}',
        title: name,
        calories: cal,
        protein: p,
        fat: f,
        carbs: c,
        timeLabel: formatTimeNow(),
      ),
    );
  }

  // ==================== AI FOOD PHOTO SCANNER ====================

  void _openPhotoScanPicker(BuildContext context) {
    if (store.settings.geminiApiKey.trim().isEmpty) {
      _showApiKeySetupSheet(context);
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Сканувати їжу по фото',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Gemini Vision автоматично порахує калорії, білки, жири та вуглеводи.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: LiquidGlassButton(
                    prominent: true,
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickAndAnalyze(ImageSource.camera);
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_camera_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Камера'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: LiquidGlassButton(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickAndAnalyze(ImageSource.gallery);
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_library_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Галерея'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      setState(() => _analyzingPhoto = true);

      final mime = file.path.toLowerCase().endsWith('.png')
          ? 'image/png'
          : 'image/jpeg';

      final result = await FoodAiService.analyzeFoodPhoto(
        imageBytes: bytes,
        apiKey: store.settings.geminiApiKey,
        mimeType: mime,
      );

      if (!mounted) return;
      setState(() => _analyzingPhoto = false);
      _showAnalysisResultSheet(context, bytes, result);
    } on FoodAiException catch (e) {
      if (!mounted) return;
      setState(() => _analyzingPhoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _analyzingPhoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося відкрити фото або камеру.')),
      );
    }
  }

  void _showAnalysisResultSheet(
    BuildContext context,
    Uint8List imageBytes,
    FoodAnalysisResult result,
  ) {
    final nameCtrl = TextEditingController(text: result.dishName);
    final calCtrl = TextEditingController(text: '${result.calories}');
    final pCtrl = TextEditingController(text: '${result.protein}');
    final fCtrl = TextEditingController(text: '${result.fat}');
    final cCtrl = TextEditingController(text: '${result.carbs}');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      imageBytes,
                      width: 62,
                      height: 62,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Розпізнано по фото',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          result.dishName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (result.items.isNotEmpty) ...[
                const SizedBox(height: 14),
                for (final item in result.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.grams > 0
                                ? '${item.name} (~${item.grams} г)'
                                : item.name,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          '${item.calories} ккал',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Назва страви'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: calCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Ккал'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: pCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Білки'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: fCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Жири'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: cCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Вугл.'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: LiquidGlassButton(
                  prominent: true,
                  onTap: () {
                    store.addMealEntry(
                      _dateKey,
                      MealEntry(
                        id: 'meal_${DateTime.now().millisecondsSinceEpoch}',
                        title: nameCtrl.text.trim().isEmpty
                            ? result.dishName
                            : nameCtrl.text.trim(),
                        calories: int.tryParse(calCtrl.text) ?? result.calories,
                        protein: int.tryParse(pCtrl.text) ?? result.protein,
                        fat: int.tryParse(fCtrl.text) ?? result.fat,
                        carbs: int.tryParse(cCtrl.text) ?? result.carbs,
                        timeLabel: formatTimeNow(),
                        details: result.itemsSummary,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Center(child: Text('Додати до дня')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showApiKeySetupSheet(BuildContext context) {
    final keyCtrl = TextEditingController(text: store.settings.geminiApiKey);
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
              'Підключити AI-сканер їжі',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Візьми безкоштовний Gemini API ключ на aistudio.google.com/apikey та встав сюди. Ключ зберігається тільки локально на телефоні.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: keyCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Gemini API Key',
                hintText: 'AIza...',
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: LiquidGlassButton(
                    onTap: () {
                      Clipboard.setData(
                        const ClipboardData(
                          text: 'https://aistudio.google.com/apikey',
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Лінк скопійовано: aistudio.google.com/apikey'),
                        ),
                      );
                    },
                    child: const Center(
                      child: Text('Скопіювати лінк', style: TextStyle(fontSize: 13)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LiquidGlassButton(
                    prominent: true,
                    onTap: () {
                      final trimmed = keyCtrl.text.trim();
                      if (trimmed.isEmpty) return;
                      store.updateSettings(
                        store.settings.copyWith(geminiApiKey: trimmed),
                      );
                      Navigator.pop(ctx);
                      _openPhotoScanPicker(context);
                    },
                    child: const Center(child: Text('Зберегти')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==================== DIALOGS & SETTINGS ====================

  void _showCustomAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: 'Прийом їжі');
    final calCtrl = TextEditingController(text: '400');
    final pCtrl = TextEditingController(text: '25');
    final fCtrl = TextEditingController(text: '12');
    final cCtrl = TextEditingController(text: '45');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Додати вручну'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Назва'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: calCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Ккал'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: pCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Білки'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: fCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Жири'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: cCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Вугл.'),
                  ),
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
              store.addMealEntry(
                _dateKey,
                MealEntry(
                  id: 'meal_${DateTime.now().millisecondsSinceEpoch}',
                  title: nameCtrl.text.trim().isEmpty
                      ? 'Прийом їжі'
                      : nameCtrl.text.trim(),
                  calories: int.tryParse(calCtrl.text) ?? 0,
                  protein: int.tryParse(pCtrl.text) ?? 0,
                  fat: int.tryParse(fCtrl.text) ?? 0,
                  carbs: int.tryParse(cCtrl.text) ?? 0,
                  timeLabel: formatTimeNow(),
                ),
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
    final pCtrl = TextEditingController(text: '${s.targetProtein}');
    final fCtrl = TextEditingController(text: '${s.targetFat}');
    final cCtrl = TextEditingController(text: '${s.targetCarbs}');
    final waterCtrl = TextEditingController(text: '${s.targetWaterMl}');
    final keyCtrl = TextEditingController(text: s.geminiApiKey);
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
                  'Налаштування',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: calCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Ккал'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: pCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Білки'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: fCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Жири'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: cCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Вугл.'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: waterCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Вода (мл)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: keyCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Gemini API Key (для фото їжі)',
                    hintText: 'aistudio.google.com/apikey',
                  ),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.accent,
                  title: const Text('Автотаймер після підходу'),
                  value: autoTimer,
                  onChanged: (v) => setSheet(() => autoTimer = v),
                ),
                const SizedBox(height: 8),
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
                              int.tryParse(pCtrl.text) ?? s.targetProtein,
                          targetFat: int.tryParse(fCtrl.text) ?? s.targetFat,
                          targetCarbs:
                              int.tryParse(cCtrl.text) ?? s.targetCarbs,
                          targetWaterMl:
                              int.tryParse(waterCtrl.text) ?? s.targetWaterMl,
                          geminiApiKey: keyCtrl.text.trim(),
                          autoStartRestTimer: autoTimer,
                        ),
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Center(child: Text('Зберегти')),
                  ),
                ),
                const Divider(height: 28),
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
                    child: const Center(child: Text('Скопіювати бекап (JSON)')),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: importCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Відновити з JSON',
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
                    child: const Center(child: Text('Імпортувати')),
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

class _MacroMiniCol extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Color barColor;

  const _MacroMiniCol({
    required this.label,
    required this.current,
    required this.target,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    return Column(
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
          '$current / $target г',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 3,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}

class _QuickMealPill extends StatelessWidget {
  final String title;
  final String meta;
  final VoidCallback onTap;

  const _QuickMealPill({
    required this.title,
    required this.meta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: LiquidGlassSurface(
        borderRadius: 18,
        blur: false,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: AppColors.accent,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              meta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SimpleSwitchRow extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SimpleSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
          ),
          Switch.adaptive(
            activeThumbColor: Colors.black,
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

class _SimpleValueRow extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;

  const _SimpleValueRow({
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 4),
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
