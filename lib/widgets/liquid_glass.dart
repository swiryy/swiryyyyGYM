import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// Atmospheric dark obsidian backdrop with subtle architectural light pools
/// so floating Liquid Glass panels have real luminance to refract along their rims.
class AmbientGlassCanvas extends StatelessWidget {
  final Widget child;

  const AmbientGlassCanvas({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _AmbientBackdropPainter(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientBackdropPainter extends CustomPainter {
  const _AmbientBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Deep pitch-obsidian base
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.bg,
    );

    // Subtle cold titanium overhead architectural light pool
    final topRect = Rect.fromCircle(
      center: Offset(size.width * 0.78, size.height * 0.06),
      radius: size.width * 0.85,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF1B2430).withValues(alpha: 0.72),
            const Color(0xFF0E131B).withValues(alpha: 0.25),
            Colors.transparent,
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(topRect),
    );

    // Subtle warm volt-slate ground bounce near bottom dock for glass refraction
    final bottomRect = Rect.fromCircle(
      center: Offset(size.width * 0.22, size.height * 0.92),
      radius: size.width * 0.75,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF1E2614).withValues(alpha: 0.42),
            const Color(0xFF0D1117).withValues(alpha: 0.16),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(bottomRect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// True iOS 26 Dark Liquid Glass surface:
/// - Optional GPU BackdropFilter blur (use true on floating chrome & hero surfaces)
/// - Directional specular bevel rim catching light top-left -> bottom-right
/// - Subtle top inner lip refraction glint
class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool blur;
  final double blurSigma;
  final Color? tintColor;
  final bool accentRim;
  final bool elevatedShadow;

  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding,
    this.blur = true,
    this.blurSigma = 24,
    this.tintColor,
    this.accentRim = false,
    this.elevatedShadow = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final fill = tintColor ??
        (blur ? AppColors.glassRegular : AppColors.glassQuiet);

    Widget content = CustomPaint(
      foregroundPainter: _LiquidRimPainter(
        borderRadius: borderRadius,
        accentRim: accentRim,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: blur ? 0.085 : 0.055),
              fill,
              Colors.black.withValues(alpha: 0.35),
            ],
            stops: const [0.0, 0.38, 1.0],
          ),
        ),
        child: child,
      ),
    );

    if (blur) {
      content = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: content,
        ),
      );
    } else {
      content = ClipRRect(borderRadius: radius, child: content);
    }

    if (!elevatedShadow) return content;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.52),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: content,
    );
  }
}

class _LiquidRimPainter extends CustomPainter {
  final double borderRadius;
  final bool accentRim;

  const _LiquidRimPainter({
    required this.borderRadius,
    required this.accentRim,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(borderRadius),
    );

    // Directional grazing rim highlight (bright top-left, soft dark bottom-left, subtle catch bottom-right)
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: accentRim
            ? [
                AppColors.accent.withValues(alpha: 0.55),
                Colors.white.withValues(alpha: 0.14),
                Colors.white.withValues(alpha: 0.04),
                AppColors.accent.withValues(alpha: 0.24),
              ]
            : const [
                Color(0x45FFFFFF),
                Color(0x16FFFFFF),
                Color(0x07FFFFFF),
                Color(0x22FFFFFF),
              ],
        stops: const [0.0, 0.32, 0.7, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);

    // Subtle upper refractive specular sheen along the inner rounded lip
    final glintRect = Rect.fromLTWH(
      borderRadius * 0.7,
      1.0,
      (size.width - borderRadius * 1.4).clamp(0.0, size.width),
      1.2,
    );
    if (glintRect.width > 12) {
      final glintPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: accentRim ? 0.35 : 0.24),
            Colors.transparent,
          ],
        ).createShader(glintRect);
      canvas.drawRect(glintRect, glintPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LiquidRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.accentRim != accentRim;
  }
}

/// Tactile Liquid Glass button responding immediately on pointer-down
/// (Apple WWDC Fluid Interfaces + shade-glass-button-press).
class LiquidGlassButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool prominent;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const LiquidGlassButton({
    super.key,
    required this.child,
    required this.onTap,
    this.prominent = false,
    this.borderRadius = 999,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
  });

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled
          ? (_) {
              setState(() => _pressed = true);
              HapticFeedback.selectionClick();
            }
          : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.965 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: enabled ? 1.0 : 0.45,
          duration: const Duration(milliseconds: 140),
          child: widget.prominent
              ? Container(
                  padding: widget.padding,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: _pressed
                          ? [
                              const Color(0xFFCEF03B),
                              const Color(0xFFBCDF30),
                            ]
                          : [
                              const Color(0xFFECFF6E),
                              AppColors.accent,
                            ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      color: Color(0xFF07080A),
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: -0.2,
                    ),
                    child: IconTheme(
                      data: const IconThemeData(
                        color: Color(0xFF07080A),
                        size: 20,
                      ),
                      child: widget.child,
                    ),
                  ),
                )
              : LiquidGlassSurface(
                  borderRadius: widget.borderRadius,
                  padding: widget.padding,
                  blur: false,
                  tintColor: _pressed
                      ? const Color(0xCC242A36)
                      : AppColors.glassRegular,
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    child: IconTheme(
                      data: const IconThemeData(
                        color: AppColors.textPrimary,
                        size: 19,
                      ),
                      child: widget.child,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Circular iOS 26 Liquid Glass icon button for headers and quick controls.
class LiquidIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? iconColor;
  final double size;

  const LiquidIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.iconColor,
    this.size = 42,
  });

  @override
  State<LiquidIconButton> createState() => _LiquidIconButtonState();
}

class _LiquidIconButtonState extends State<LiquidIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final btn = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap != null
          ? (_) {
              setState(() => _pressed = true);
              HapticFeedback.selectionClick();
            }
          : null,
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: LiquidGlassSurface(
            borderRadius: widget.size / 2,
            blur: true,
            blurSigma: 18,
            tintColor:
                _pressed ? const Color(0xCC252B37) : AppColors.glassRegular,
            child: Center(
              child: Icon(
                widget.icon,
                size: 20,
                color: widget.iconColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: btn);
    }
    return btn;
  }
}

/// iOS 26 Floating Liquid Glass Pill Tab Bar with smooth sliding glass lens.
class LiquidGlassTabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool hasDot;

  const LiquidGlassTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.hasDot = false,
  });
}

class LiquidGlassTabBar extends StatelessWidget {
  final int currentIndex;
  final List<LiquidGlassTabItem> items;
  final ValueChanged<int> onChanged;

  const LiquidGlassTabBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 12),
        child: LiquidGlassSurface(
          borderRadius: 34,
          blur: true,
          blurSigma: 28,
          elevatedShadow: true,
          tintColor: const Color(0xA610131A),
          padding: const EdgeInsets.all(5),
          child: SizedBox(
            height: 56,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth / items.length;
                return Stack(
                  children: [
                    // Sliding Liquid Glass Lens Pill
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      left: itemWidth * currentIndex,
                      top: 0,
                      bottom: 0,
                      width: itemWidth,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.16),
                              Colors.white.withValues(alpha: 0.06),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                            width: 0.9,
                          ),
                        ),
                      ),
                    ),
                    // Tab Buttons
                    Row(
                      children: [
                        for (int i = 0; i < items.length; i++)
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (i != currentIndex) {
                                  HapticFeedback.selectionClick();
                                  onChanged(i);
                                }
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Icon(
                                        i == currentIndex
                                            ? items[i].activeIcon
                                            : items[i].icon,
                                        size: 21,
                                        color: i == currentIndex
                                            ? AppColors.accent
                                            : AppColors.textSecondary,
                                      ),
                                      if (items[i].hasDot)
                                        Positioned(
                                          right: -4,
                                          top: -2,
                                          child: Container(
                                            width: 7,
                                            height: 7,
                                            decoration: const BoxDecoration(
                                              color: AppColors.accent,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    items[i].label,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: i == currentIndex
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: i == currentIndex
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// iOS 26 Liquid Glass Segmented Control with sliding illuminated thumb.
class LiquidSegmentedControl extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const LiquidSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) return const SizedBox.shrink();
    final safeIdx = selectedIndex.clamp(0, labels.length - 1);

    return LiquidGlassSurface(
      borderRadius: 18,
      blur: false,
      tintColor: AppColors.glassQuiet,
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        height: 42,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tabW = constraints.maxWidth / labels.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  left: tabW * safeIdx,
                  top: 0,
                  bottom: 0,
                  width: tabW,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.17),
                          Colors.white.withValues(alpha: 0.08),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 0.9,
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (int i = 0; i < labels.length; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onChanged(i);
                          },
                          child: Center(
                            child: Text(
                              labels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: i == safeIdx
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: i == safeIdx
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
