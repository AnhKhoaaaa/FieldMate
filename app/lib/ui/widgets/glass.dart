import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../domain/update_engine.dart';
import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';

// Shared components per §6 of docs/03-thiet-ke/phong-cach-giao-dien.md.

/// Full-screen background: field photo (if present in assets/images/) or a placeholder gradient, plus a dark
/// overlay for readable text (§5). The image is blurred once here; cards above do not blur again.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, this.asset, this.blur = 0, required this.child});

  final String? asset;
  final double blur;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const gradient = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bgMid, AppColors.bgBottom],
          stops: [0, 0.45, 1],
        ),
      ),
    );
    Widget image = gradient;
    if (asset != null) {
      image = Image.asset(asset!, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => gradient);
      if (blur > 0) {
        image = ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: image,
        );
      }
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background stays still while scrolling: painted once and kept, not repainted every frame.
        RepaintBoundary(child: image),
        // Top-corner glow like the sunlight in the reference image.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.8, -1),
              radius: 1.1,
              colors: [Color(0x33D2F76C), Color(0x00D2F76C)],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // Darker lower half: field photos are often bright where the rice is, making faint card text hard to read.
              colors: [Color(0x33000000), Color(0x59000000), Color(0x8C000000)],
              stops: [0, 0.45, 1],
            ),
          ),
        ),
        // All glass cards on this background share one blur pass (GlassCard uses BackdropFilter.grouped).
        BackdropGroup(child: child),
      ],
    );
  }
}

/// Glass card: opaque tint, thin border, radius 28. No blur (§10: only the background blurs).
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.pad),
    this.color = AppColors.glass,
    this.radius = AppRadius.card,
    this.onTap,
    this.borderColor = AppColors.glassBorder,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;
  final VoidCallback? onTap;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor),
    );
    final card = Material(
      color: color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
    // Blurs the image behind like the reference's frosted glass, so text stands out. Cards on the same screen
    // share one BackdropGroup (placed in the screen frame) so the device blurs only once.
    final filter = ImageFilter.blur(sigmaX: glassBlur, sigmaY: glassBlur);
    final group = BackdropGroup.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: group == null
          ? BackdropFilter(filter: filter, child: card)
          : BackdropFilter.grouped(filter: filter, child: card),
    );
  }
}

/// Blur amount behind glass cards.
const glassBlur = 22.0;

/// Glass with real blur, only for layers floating over imagery (navigation bar, sheet under the map).
class FrostedGlass extends StatelessWidget {
  const FrostedGlass({super.key, required this.child, this.radius = AppRadius.card, this.color = AppColors.glassBar});

  final Widget child;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: glassBlur, sigmaY: glassBlur),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: child,
      ),
    ),
  );
}

/// Card header: small icon + text, with a chip or button on the right (like "Weather · Today ▾").
class CardHeader extends StatelessWidget {
  const CardHeader({super.key, this.icon, this.leading, required this.title, this.trailing});

  final IconData? icon;

  /// Custom-drawn icon instead of [icon] (e.g. LineIcon).
  final Widget? leading;
  final Widget title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (leading != null) ...[
        leading!,
        const SizedBox(width: 8),
      ] else if (icon != null) ...[
        Icon(icon, size: 22, color: AppColors.text),
        const SizedBox(width: 8),
      ],
      Expanded(
        child: DefaultTextStyle(style: AppText.title, child: title),
      ),
      // Flexible: on a narrow phone with large text the chip on the right shares the row instead of overflowing it.
      if (trailing != null) Flexible(child: trailing!),
    ],
  );
}

/// Standalone stat tile (§6, StatTile): label on top, big number, subline.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.sub, this.valueColor, this.confidence, this.source});

  final Widget label;
  final String value;
  final String? sub;
  final Color? valueColor;

  /// When set, shows a confidence dot in the top-right corner (ConfidenceDot).
  final Confidence? confidence;

  /// Data behind the number, shown when the confidence dot is tapped.
  final String? source;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
    decoration: BoxDecoration(color: AppColors.glassTile, borderRadius: BorderRadius.circular(AppRadius.tile)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DefaultTextStyle(
                style: AppText.label.copyWith(color: AppColors.text),
                child: label,
              ),
            ),
            if (confidence != null) ConfidenceDot(confidence!, source: source),
          ],
        ),
        if (sub != null) Text(sub!, style: AppText.caption),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: AppText.number.copyWith(color: valueColor)),
        ),
      ],
    ),
  );
}

/// One column of the 3-number row (StatRow), like the reference's Humidity / Clouds / UV Index.
class StatColumn {
  const StatColumn({required this.icon, required this.label, required this.value, this.sub, this.confidence, this.source});

  final IconData icon;
  final String label;
  final String value;
  final String? sub;

  /// When set, shows a confidence dot next to the number (ConfidenceDot).
  final Confidence? confidence;

  /// Data behind the number, shown when the confidence dot is tapped.
  final String? source;
}

class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.columns, this.onTap});

  final List<StatColumn> columns;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GlassCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
    child: IntrinsicHeight(
      child: Row(
        children: [
          for (final (i, c) in columns.indexed) ...[
            if (i > 0) const VerticalDivider(width: 1, thickness: 1, color: AppColors.divider),
            Expanded(
              child: Column(
                children: [
                  Icon(c.icon, size: 20, color: AppColors.text),
                  const SizedBox(height: 4),
                  Text(c.label, style: AppText.caption, textAlign: TextAlign.center),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          c.value,
                          style: AppText.title.copyWith(fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      if (c.confidence != null) ConfidenceDot(c.confidence!, source: c.source),
                    ],
                  ),
                  if (c.sub != null) Text(c.sub!, style: AppText.caption, textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Chip with a colored dot + text. Color never stands alone (§7.1).
class DotChip extends StatelessWidget {
  const DotChip({super.key, required this.color, required this.label, this.background = AppColors.chip});

  final Color color;
  final String label;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(99)),
    // Wrap instead of Row: long chips (e.g. the sample data note) wrap instead of overflowing,
    // and it still works where width is unbounded.
    child: Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(label, style: AppText.caption.copyWith(color: AppColors.text)),
      ],
    ),
  );
}

Color statusColor(FieldStatus s) => switch (s) {
  FieldStatus.ok => AppColors.ok,
  FieldStatus.watch => AppColors.watch,
  FieldStatus.act => AppColors.act,
  FieldStatus.noData => AppColors.textMuted,
};

String statusLabel(AppLocalizations l, FieldStatus s) => switch (s) {
  FieldStatus.ok => l.statusOk,
  FieldStatus.watch => l.statusWatch,
  FieldStatus.act => l.statusAct,
  FieldStatus.noData => l.statusNoData,
};

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final FieldStatus status;

  @override
  Widget build(BuildContext context) =>
      DotChip(color: statusColor(status), label: statusLabel(AppLocalizations.of(context), status));
}

/// Level chip for a task or disease: Theo dõi / Chuẩn bị / Khẩn (watch / prepare / urgent).
class LevelChip extends StatelessWidget {
  const LevelChip(this.level, {super.key});

  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (color, label) = switch (level) {
      RiskLevel.khan => (AppColors.act, l.riskUrgent),
      RiskLevel.chuanBi => (AppColors.watch, l.riskPrepare),
      RiskLevel.theoDoi => (AppColors.info, l.riskWatch),
      RiskLevel.thap => (AppColors.ok, l.riskLow),
    };
    return DotChip(color: color, label: label);
  }
}

String confidenceWord(AppLocalizations l, ConfidenceLevel c) => switch (c) {
  ConfidenceLevel.cao => l.confLevelHigh,
  ConfidenceLevel.vua => l.confLevelMedium,
  ConfidenceLevel.thap => l.confLevelLow,
  ConfidenceLevel.unknown => l.confidenceUnknown,
};

/// Confidence colors: green is high, yellow medium, red low, gray unknown.
Color confidenceColor(ConfidenceLevel c) => switch (c) {
  ConfidenceLevel.cao => AppColors.ok,
  ConfidenceLevel.vua => AppColors.watch,
  ConfidenceLevel.thap => AppColors.act,
  ConfidenceLevel.unknown => AppColors.textMuted,
};

void _showConfidence(BuildContext context, Confidence c, [String? source]) {
  final l = AppLocalizations.of(context);
  final conf = c.reason.isEmpty ? l.confShort(confidenceWord(l, c.level)) : l.confidenceLine(confidenceWord(l, c.level), c.reason);
  final text = source == null ? conf : '$conf\n${l.scoreSources(source)}';
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Small dot next to a number, colored by that number's confidence (hard rule 4).
/// Color never stands alone: tapping shows "Chắc cỡ nào: … (reason)", and the screen has
/// a color legend (ConfidenceLegend). The hit area is larger than the dot for big fingers.
class ConfidenceDot extends StatelessWidget {
  const ConfidenceDot(this.confidence, {super.key, this.size = 10, this.source});

  final Confidence confidence;
  final double size;

  /// Data behind the number (e.g. "NASA POWER · ô ~50 km"), shown with the confidence when the dot is tapped.
  final String? source;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l.confShort(confidenceWord(l, confidence.level)),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _showConfidence(context, confidence, source),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: confidenceColor(confidence.level),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x66000000), width: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Độ tin cậy ● ● ●": three colored dots (green high, yellow medium, red low) with the level of [confidence] lit
/// and the others dimmed, plus the level in words so color never stands alone. Tapping shows how sure and why
/// (the reason, and the data behind it when [source] is given).
class ConfidenceMeter extends StatelessWidget {
  const ConfidenceMeter(this.confidence, {super.key, this.source, this.showLabel = true});

  final Confidence confidence;
  final String? source;

  /// Shows "Độ tin cậy" before the dots; false where the section title already says it.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final level = confidence.level;
    Widget dot(ConfidenceLevel c) {
      final on = c == level;
      return Container(
        width: on ? 14 : 10,
        height: on ? 14 : 10,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: on ? confidenceColor(c) : confidenceColor(c).withValues(alpha: 0.22),
          shape: BoxShape.circle,
          border: on ? Border.all(color: AppColors.text, width: 1.5) : null,
        ),
      );
    }

    return Semantics(
      button: true,
      label: l.confShort(confidenceWord(l, level)),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () => _showConfidence(context, confidence, source),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          // Wrap: on a narrow phone with large text the label moves above the dots instead of overflowing.
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 4,
            children: [
              if (showLabel) ...[
                Text(l.howSure, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
                const SizedBox(width: 6),
              ],
              for (final c in const [ConfidenceLevel.cao, ConfidenceLevel.vua, ConfidenceLevel.thap]) dot(c),
              const SizedBox(width: 6),
              Text(
                confidenceWord(l, level),
                style: AppText.caption.copyWith(color: confidenceColor(level), fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Confidence dot legend: "Chấm cạnh số: ● chắc ● vừa ● chưa chắc".
class ConfidenceLegend extends StatelessWidget {
  const ConfidenceLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget item(ConfidenceLevel c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: confidenceColor(c), shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppText.caption),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(l.confLegendTitle, style: AppText.caption),
          item(ConfidenceLevel.cao, l.confLegendHigh),
          item(ConfidenceLevel.vua, l.confLegendMedium),
          item(ConfidenceLevel.thap, l.confLegendLow),
        ],
      ),
    );
  }
}

/// "chắc: vừa" in the card corner; tap to show the reason.
class ConfidenceChip extends StatelessWidget {
  const ConfidenceChip(this.confidence, {super.key});

  final Confidence confidence;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = confidenceColor(confidence.level);
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: confidence.reason.isEmpty ? null : () => _showConfidence(context, confidence),
      child: DotChip(color: color, label: l.confShort(confidenceWord(l, confidence.level))),
    );
  }
}

/// Small tag naming the index or source used ("thiếu hụt nước", "FIRMS").
class IndexTag extends StatelessWidget {
  const IndexTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: const Color(0x1AFFFFFF), borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: AppText.caption),
  );
}

/// Option button, full card width. Filled lime when picked.
class OptionButton extends StatelessWidget {
  const OptionButton({super.key, required this.label, this.sub, this.selected = false, this.onTap, this.trailing});

  final String label;
  final String? sub;
  final bool selected;
  final VoidCallback? onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.onLime : AppColors.text;
    return Material(
      color: selected ? AppColors.lime : AppColors.glassTile,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppText.body.copyWith(color: fg, fontWeight: FontWeight.w500),
                    ),
                    if (sub != null) Text(sub!, style: AppText.caption.copyWith(color: fg.withValues(alpha: 0.75))),
                  ],
                ),
              ),
              if (trailing != null) Text(trailing!, style: AppText.caption.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Primary lime button, fully rounded (like the reference's "60% Analyse").
class LimeButton extends StatelessWidget {
  const LimeButton({
    super.key,
    required this.label,
    this.icon,
    this.leading,
    this.onTap,
    this.expand = false,
    this.soft = false,
  });

  final String label;
  final IconData? icon;

  /// Custom-drawn icon instead of [icon] (e.g. LineIcon).
  final Widget? leading;
  final VoidCallback? onTap;
  final bool expand;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: 20, color: AppColors.onLime),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            style: AppText.body.copyWith(color: AppColors.onLime, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: Material(
        color: soft ? AppColors.limeSoft : AppColors.lime,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14), child: content),
        ),
      ),
    );
  }
}

/// Full-width glass button at the bottom of the screen (like the reference's "Cancel").
class GlassBarButton extends StatelessWidget {
  const GlassBarButton({super.key, required this.label, this.onTap, this.icon});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FrostedGlass(
    radius: 99,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, color: AppColors.text, size: 20), const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  label,
                  style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Round white 44 button (back...), like the reference's bell button.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({super.key, required this.icon, required this.onTap, required this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 44, height: 44, child: Icon(icon, color: AppColors.textOnLight, size: 22)),
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 14, 4, 2),
    child: Row(
      children: [
        Expanded(child: Text(text, style: AppText.title)),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

/// Alert pill (like "Irrigation Needed"): round ⚠ dot, title, one reason line.
class AlertPill extends StatelessWidget {
  const AlertPill({super.key, required this.title, required this.body, this.urgent = false, this.onTap});

  final String title;
  final String body;
  final bool urgent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _Frosted(
    radius: 99,
    child: Material(
      shape: const StadiumBorder(side: BorderSide(color: AppColors.glassBorder)),
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(gradient: LinearGradient(colors: urgent ? AppColors.alertAct : AppColors.alertWarn)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 20, 10),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: urgent ? AppColors.act : AppColors.alertDot, shape: BoxShape.circle),
                  child: const Icon(Icons.warning_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.body.copyWith(fontWeight: FontWeight.w600, height: 1.25)),
                      Text(
                        body,
                        style: AppText.label.copyWith(color: AppColors.text.withValues(alpha: 0.85)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Blurs the image behind inside a rounded frame, sharing the blur group if any (like GlassCard).
class _Frosted extends StatelessWidget {
  const _Frosted({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final filter = ImageFilter.blur(sigmaX: glassBlur, sigmaY: glassBlur);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropGroup.of(context) == null
          ? BackdropFilter(filter: filter, child: child)
          : BackdropFilter.grouped(filter: filter, child: child),
    );
  }
}

/// Rounded progress bar (like the reference's temperature bar): the elapsed part uses the gradient,
/// the remaining part thin stripes, with a dashed vertical marker at "today".
class ProgressGradient extends StatelessWidget {
  const ProgressGradient({
    super.key,
    required this.progress,
    this.height = 40,
    this.colors = AppColors.seasonBar,
  });

  final double progress;
  final double height;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: CustomPaint(painter: _ProgressPainter(progress.clamp(0, 1).toDouble(), colors), size: Size.infinite),
  );
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter(this.p, this.colors);

  final double p;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    final full = RRect.fromRectAndRadius(Offset.zero & size, r);
    // One gradient across the whole bar, like the reference's temperature bar: elapsed part strong, remaining part faint.
    final shader = LinearGradient(colors: colors).createShader(Offset.zero & size);
    canvas.save();
    canvas.clipRRect(full);
    // Remaining part: same gradient but faint, thin vertical stripes.
    final future = Rect.fromLTRB(size.width * p, 0, size.width, size.height);
    canvas.saveLayer(future, Paint()..color = const Color(0x59000000));
    canvas.drawRect(future, Paint()..shader = shader);
    canvas.restore();
    final stripe = Paint()
      ..color = const Color(0x40FFFFFF)
      ..strokeWidth = 1.2;
    for (var x = size.width * p + 2; x < size.width; x += 4) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), stripe);
    }
    // Elapsed part.
    final done = Rect.fromLTWH(0, 0, size.width * p, size.height);
    canvas.drawRRect(RRect.fromRectAndRadius(done, r), Paint()..shader = shader);
    final grain = Paint()
      ..color = const Color(0x1A000000)
      ..strokeWidth = 1;
    for (var x = 3.0; x < size.width * p; x += 4) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grain);
    }
    canvas.restore();
    // Dashed "today" marker, sticking out above the bar.
    final x = size.width * p;
    final dash = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;
    for (var y = -10.0; y < size.height + 4; y += 5) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 2.5), dash);
    }
    canvas.drawCircle(Offset(x, size.height / 2), 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_ProgressPainter old) => old.p != p || old.colors != colors;
}

/// Row of vertical ticks (like the reference's analysis bar). The first [filled] ticks are lime.
class SegmentTicks extends StatelessWidget {
  const SegmentTicks({super.key, required this.count, required this.filled});

  final int count;
  final int filled;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          width: 7,
          height: 26,
          decoration: BoxDecoration(
            color: i < filled ? AppColors.lime : const Color(0x40FFFFFF),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
    ],
  );
}

/// Small note line at the bottom of the screen.
class FootNote extends StatelessWidget {
  const FootNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
    child: Text(text, style: AppText.caption),
  );
}

/// Empty glass card with one line of text (no tasks, no diseases today...).
class EmptyCard extends StatelessWidget {
  const EmptyCard(this.text, {super.key, this.icon = Icons.check_circle_outline_rounded});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Row(
      children: [
        Icon(icon, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: AppText.body.copyWith(color: AppColors.textSecondary)),
        ),
      ],
    ),
  );
}

/// Empty glass card with a sweeping shimmer, used during first load (design doc §9):
/// shows the app is working without a spinner in the middle of the screen.
class ShimmerCard extends StatefulWidget {
  const ShimmerCard({super.key, this.height = 160});

  final double height;

  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<ShimmerCard> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: EdgeInsets.zero,
    child: SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            // Shimmer travels from beyond the left edge to beyond the right edge.
            final x = -1.5 + _c.value * 3;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(x - 0.6, -0.3),
                  end: Alignment(x + 0.6, 0.3),
                  colors: const [Color(0x00FFFFFF), Color(0x1FFFFFFF), Color(0x00FFFFFF)],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
