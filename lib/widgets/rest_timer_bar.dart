import 'package:flutter/material.dart';
import '../models/gym_models.dart';
import '../state/gym_store.dart';
import '../theme/app_theme.dart';
import 'liquid_glass.dart';

class RestTimerBar extends StatelessWidget {
  final GymStore store;

  const RestTimerBar({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<({int remaining, int total})>(
      valueListenable: store.restTimerNotifier,
      builder: (context, timerState, _) {
        final remaining = timerState.remaining;
        if (remaining <= 0) return const SizedBox.shrink();

        final total = timerState.total > 0 ? timerState.total : 1;
        final progress = (remaining / total).clamp(0.0, 1.0);

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: LiquidGlassSurface(
            borderRadius: 26,
            blur: true,
            blurSigma: 28,
            accentRim: true,
            elevatedShadow: true,
            tintColor: const Color(0xCC11151D),
            padding: const EdgeInsets.fromLTRB(16, 11, 12, 11),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 2.5,
                            backgroundColor: AppColors.rimMid,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.accent,
                            ),
                          ),
                          const Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: AppColors.accent,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Відпочинок',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          formatDuration(remaining),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _GlassNudgePill(
                      label: '-15с',
                      onTap: () => store.adjustRestTimer(-15),
                    ),
                    const SizedBox(width: 6),
                    _GlassNudgePill(
                      label: '+15с',
                      onTap: () => store.adjustRestTimer(15),
                    ),
                    const SizedBox(width: 6),
                    LiquidIconButton(
                      icon: Icons.close_rounded,
                      size: 36,
                      iconColor: AppColors.textSecondary,
                      onTap: store.stopRestTimer,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GlassNudgePill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GlassNudgePill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return LiquidGlassButton(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}
