import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import '../widgets/glass.dart';

/// Frame for screens pushed over the tabs (task card, disease card, 3 plans): background image,
/// round back button and title on top, full-width glass button at the bottom (if any).
class ScreenFrame extends StatelessWidget {
  const ScreenFrame({
    super.key,
    required this.title,
    required this.children,
    this.bottom,
    this.backgroundAsset = 'assets/images/nen-ngang.webp',
    this.blur = 0,
  });

  final String title;
  final List<Widget> children;
  final Widget? bottom;
  final String backgroundAsset;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: AppColors.bgBottom,
      body: AppBackground(
        asset: backgroundAsset,
        blur: blur,
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpace.gutter,
                pad.top + 8,
                AppSpace.gutter,
                pad.bottom + (bottom == null ? 24 : 100),
              ),
              children: [
                Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: l.back,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Text(title, style: AppText.title)),
                  ],
                ),
                const SizedBox(height: 18),
                for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(height: AppSpace.gap), c],
              ],
            ),
            if (bottom != null)
              Positioned(left: AppSpace.gutter, right: AppSpace.gutter, bottom: pad.bottom + 16, child: bottom!),
          ],
        ),
      ),
    );
  }
}

/// Small section label inside a card ("Lý do", "Nhìn thế nào").
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 4),
    child: Text(text.toUpperCase(), style: AppText.caption.copyWith(letterSpacing: 0.8, color: AppColors.lime)),
  );
}

/// Bulleted list.
class Bullets extends StatelessWidget {
  const Bullets(this.items, {super.key});

  final List<String> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final s in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 9, right: 10),
                child: CircleAvatar(radius: 3, backgroundColor: AppColors.lime),
              ),
              Expanded(child: Text(s, style: AppText.body)),
            ],
          ),
        ),
    ],
  );
}
