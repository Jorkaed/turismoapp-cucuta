import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'illustrations.dart';

import '../data/models.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';

/// Ícono Material Symbols Rounded (como en el prototipo).
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = 24, this.fill = false, this.weight = 400, this.color});
  final IconData icon;
  final double size;
  final bool fill;
  final double weight;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: size, fill: fill ? 1 : 0, weight: weight, opticalSize: 24, grade: 0, color: color);
}

enum ButtonVariant { filled, outlined, tonal, gold, text, outlinedOnDark }

/// Botón tipo "pill" del prototipo.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.filled,
    this.icon,
    this.trailingIcon,
    this.large = true,
    this.fontSize,
    this.padding,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool large;
  final double? fontSize;
  final double? padding;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    late Color bg, fg;
    BorderSide? border;
    switch (variant) {
      case ButtonVariant.filled:
        bg = AppColors.brick;
        fg = Colors.white;
      case ButtonVariant.outlined:
        bg = Colors.white;
        fg = AppColors.brick;
        border = const BorderSide(color: AppColors.outline);
      case ButtonVariant.tonal:
        bg = AppColors.rose;
        fg = AppColors.wine;
      case ButtonVariant.gold:
        bg = AppColors.gold;
        fg = AppColors.onGold;
      case ButtonVariant.text:
        bg = Colors.transparent;
        fg = AppColors.brick;
      case ButtonVariant.outlinedOnDark:
        bg = Colors.transparent;
        fg = Colors.white;
        border = BorderSide(color: Colors.white.withValues(alpha: 0.4));
    }
    if (disabled) {
      bg = AppColors.disabledBackground;
      fg = AppColors.disabledForeground;
      border = null;
    }
    final overlay = switch (variant) {
      ButtonVariant.filled => AppColors.wine,
      ButtonVariant.outlinedOnDark => Colors.white,
      _ => AppColors.brick,
    };
    return SizedBox(
      height: large ? 52 : 44,
      child: Material(
        color: bg,
        elevation: 0,
        shadowColor: AppColors.wine.withValues(alpha: 0.25),
        shape: StadiumBorder(side: border ?? BorderSide.none),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          overlayColor: WidgetStatePropertyAll(overlay.withValues(alpha: 0.12)),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding ?? (large ? 20 : 16)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[AppIcon(icon!, size: 20, color: fg), const SizedBox(width: 8)],
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: txt(fontSize ?? (large ? 16 : 15), weight: FontWeight.w600, color: fg)),
                ),
                if (trailingIcon != null) ...[const SizedBox(width: 8), AppIcon(trailingIcon!, size: 20, color: fg)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum IconButtonVariant { standard, surface, tonal }

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = IconButtonVariant.standard,
    this.fill = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final IconButtonVariant variant;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (variant) {
      IconButtonVariant.standard => (Colors.transparent, AppColors.inkMuted),
      IconButtonVariant.surface => (Colors.white.withValues(alpha: 0.95), AppColors.ink),
      IconButtonVariant.tonal => (AppColors.blush, AppColors.wine),
    };
    return Tooltip(
      message: label,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: variant == IconButtonVariant.surface
              ? [BoxShadow(color: AppColors.ink.withValues(alpha: 0.18), blurRadius: 8, offset: const Offset(0, 2))]
              : null,
        ),
        child: Material(
          color: bg,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(child: AppIcon(icon, color: fg, fill: fill)),
          ),
        ),
      ),
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip(this.tag, {super.key, this.small = false, this.showIcon = true});
  final TagId tag;
  final bool small;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final s = tagStyle(tag);
    return Container(
      height: small ? 28 : 32,
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10),
      decoration: BoxDecoration(color: s.bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[AppIcon(s.icon, size: small ? 16 : 18, color: s.fg), const SizedBox(width: 4)],
          Text(context.t.tags[tag]!, style: txt(14, weight: FontWeight.w500, color: s.fg)),
        ],
      ),
    );
  }
}

class TagChips extends StatelessWidget {
  const TagChips(this.tags, {super.key, this.small = false, this.max, this.showIcon = true, this.counter = true});
  final List<TagId> tags;
  final bool small;
  final int? max;
  final bool showIcon;
  final bool counter;

  @override
  Widget build(BuildContext context) {
    final visible = max != null ? tags.take(max!).toList() : tags;
    final hidden = tags.length - visible.length;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final t in visible) TagChip(t, small: small, showIcon: showIcon),
        if (counter && hidden > 0)
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(color: AppColors.blushStrong, borderRadius: BorderRadius.circular(8)),
            child: Center(
              widthFactor: 1,
              child: Text('+$hidden', style: txt(14, weight: FontWeight.w500, color: AppColors.inkMuted)),
            ),
          ),
      ],
    );
  }
}

class FilterTagChip extends StatelessWidget {
  const FilterTagChip({super.key, required this.tag, required this.selected, required this.onToggle});
  final TagId tag;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final s = tagStyle(tag);
    return Material(
      color: selected ? s.bg : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: selected ? Colors.transparent : AppColors.outlineSoft),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Container(
          height: 40,
          padding: const EdgeInsets.only(left: 10, right: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(selected ? Symbols.check_rounded : s.icon, size: 18, weight: selected ? 600 : 400, color: s.fg),
              const SizedBox(width: 6),
              Text(context.t.tags[tag]!, style: txt(14, weight: FontWeight.w600, color: s.fg)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Marca visible para contenido que aún debe verificarse con una fuente oficial.
class PendingPill extends StatelessWidget {
  const PendingPill(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return DashedBorder(
      color: AppColors.gold,
      radius: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: AppColors.placeholderBackground, borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIcon(Symbols.pending_rounded, size: 18, color: AppColors.goldInk),
            const SizedBox(width: 6),
            Flexible(child: Text(text, style: txt(15, weight: FontWeight.w500, color: AppColors.goldInk))),
          ],
        ),
      ),
    );
  }
}

class DashedBorder extends StatelessWidget {
  const DashedBorder({super.key, required this.child, required this.color, this.radius = 8});
  final Widget child;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(foregroundPainter: _DashedPainter(color, radius), child: child);
}

class _DashedPainter extends CustomPainter {
  _DashedPainter(this.color, this.radius);
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(0.5));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPainter old) => old.color != color;
}

class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.options, required this.value, required this.onChanged});
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: i > 0 ? const Border(left: BorderSide(color: AppColors.outline)) : null,
                ),
                child: Material(
                  color: options[i].$1 == value ? AppColors.rose : Colors.white,
                  child: InkWell(
                    onTap: () => onChanged(options[i].$1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (options[i].$1 == value) ...[
                          const AppIcon(Symbols.check_rounded, size: 18, weight: 600, color: AppColors.wine),
                          const SizedBox(width: 6),
                        ],
                        Text(options[i].$2,
                            style: txt(15,
                                weight: FontWeight.w600,
                                color: options[i].$1 == value ? AppColors.wine : AppColors.ink)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        height: 32,
        decoration: BoxDecoration(
          color: value ? AppColors.brick : AppColors.blushStrong,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: value ? AppColors.brick : AppColors.outline, width: 2),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: value ? 2 : 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: value ? 24 : 16,
              height: value ? 24 : 16,
              decoration: BoxDecoration(color: value ? Colors.white : AppColors.outline, shape: BoxShape.circle),
              child: value
                  ? const Center(child: AppIcon(Symbols.check_rounded, size: 16, weight: 600, color: AppColors.brick))
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Expanded(child: Text(title, style: txt(18, weight: FontWeight.w600, spacing: -0.2))),
            ?action,
          ],
        ),
      );
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: const BoxDecoration(
          color: AppColors.offlineBackground,
          border: Border(bottom: BorderSide(color: AppColors.outlineSoft)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppIcon(Symbols.cloud_off_rounded, size: 18, color: AppColors.offlineForeground),
            const SizedBox(width: 8),
            Flexible(
              child: Text(context.t.offlineBanner,
                  style: txt(14, weight: FontWeight.w500, color: AppColors.offlineForeground)),
            ),
          ],
        ),
      );
}

/// Foto de referencia. Mientras carga, o si no hay conexión, muestra una
/// ilustración de fachada en la paleta de la app.
class Photo extends StatelessWidget {
  const Photo(this.url, {super.key, this.semanticLabel, this.fit = BoxFit.cover});
  final String url;
  final String? semanticLabel;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final fallback = FacadeIllustration(seed: url.hashCode % 97);
    return Stack(fit: StackFit.expand, children: [
      fallback,
      Image.network(
        url,
        // Wikimedia exige un User-Agent identificable.
        headers: const {'User-Agent': 'TurismoApp/1.0 (prototipo academico; Universidad de Pamplona)'},
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
        frameBuilder: (_, child, frame, sync) => AnimatedOpacity(
          opacity: sync || frame != null ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: child,
        ),
      ),
    ]);
  }
}

/// Superficie táctil redondeada (tarjetas).
class Tappable extends StatelessWidget {
  const Tappable({
    super.key,
    required this.child,
    required this.onTap,
    this.color = AppColors.blush,
    this.radius = 24,
    this.border,
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final double radius;
  final BorderSide? border;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: border ?? BorderSide.none),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      );
}
