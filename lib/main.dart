import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/nutrition_screen.dart';
import 'screens/program_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/workout_screen.dart';
import 'state/gym_store.dart';
import 'theme/app_theme.dart';
import 'widgets/liquid_glass.dart';
import 'widgets/rest_timer_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.bg,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SwiryyyyGymApp());
}

class SwiryyyyGymApp extends StatefulWidget {
  const SwiryyyyGymApp({super.key});

  @override
  State<SwiryyyyGymApp> createState() => _SwiryyyyGymAppState();
}

class _SwiryyyyGymAppState extends State<SwiryyyyGymApp> {
  final GymStore _store = GymStore();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _store.init();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'swiryyyyGYM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme(),
      home: AmbientGlassCanvas(
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, _) {
            if (!_store.isLoaded) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.accent,
                    strokeWidth: 2.5,
                  ),
                ),
              );
            }

            final screens = [
              WorkoutScreen(store: _store),
              ProgramScreen(store: _store),
              ProgressScreen(store: _store),
              NutritionScreen(store: _store),
            ];

            return Scaffold(
              extendBody: true,
              body: Stack(
                children: [
                  Positioned.fill(
                    child: IndexedStack(index: _tabIndex, children: screens),
                  ),
                  // Floating Liquid Glass Rest Timer + Floating Liquid Glass Tab Dock
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RestTimerBar(store: _store),
                        LiquidGlassTabBar(
                          currentIndex: _tabIndex,
                          onChanged: (idx) => setState(() => _tabIndex = idx),
                          items: [
                            LiquidGlassTabItem(
                              icon: Icons.fitness_center_outlined,
                              activeIcon: Icons.fitness_center_rounded,
                              label: 'Зал',
                              hasDot: _store.activeDraft != null,
                            ),
                            const LiquidGlassTabItem(
                              icon: Icons.view_agenda_outlined,
                              activeIcon: Icons.view_agenda_rounded,
                              label: 'Програма',
                            ),
                            const LiquidGlassTabItem(
                              icon: Icons.show_chart_rounded,
                              activeIcon: Icons.trending_up_rounded,
                              label: 'Прогрес',
                            ),
                            const LiquidGlassTabItem(
                              icon: Icons.donut_large_outlined,
                              activeIcon: Icons.donut_large_rounded,
                              label: 'Режим',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
