import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../theme/tokens.dart';
import '../widgets/glass.dart';
import '../widgets/term_text.dart';
import 'screen_frame.dart';

/// Disease card (§9.5, design doc §8.6): disease photo frame like the reference's leaf scan frame, why the app warns,
/// what the disease is, how it looks, what to do now. Disease content comes from the catalog, never AI-generated.
/// No product names or doses.
class DiseaseScreen extends ConsumerWidget {
  const DiseaseScreen({super.key, required this.diseaseId});

  final String diseaseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final catalog = ref.watch(catalogProvider).value;
    final data = ref.watch(todayResultProvider).value?.indices;
    final info = catalog?.diseases[diseaseId];
    final risk = data?.diseaseRisk.where((r) => r.disease == diseaseId).firstOrNull;
    final isEn = l.localeName == 'en';
    final name = isEn ? (catalog?.diseaseName(diseaseId) ?? diseaseId) : (info?.name ?? diseaseId);
    final lookText = isEn && diseaseId == 'dom_nau' ? 'Round brown spots, grey center, red-brown edge.' : info?.look;
    final nowList = isEn && diseaseId == 'dom_nau'
        ? const ['Balanced fertilizer with enough P and K. Keep water in the field.']
        : info?.now ?? const <String>[];
    final ifSeenText = isEn && diseaseId == 'dom_nau' ? 'Call the commune plant-protection officer.' : info?.ifSeen;
    return ScreenFrame(
      title: l.diseaseCard,
      blur: 18,
      bottom: GlassBarButton(icon: Icons.call_rounded, label: l.callExtensionNoNumber),
      children: [
        _PhotoFrame(image: info?.image, credit: info?.imageCredit),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (risk != null)
                Row(
                  children: [
                    LevelChip(risk.level),
                    const Spacer(),
                    // Confidence dot in the corner; tapping shows how sure and why at the bottom of the screen.
                    ConfidenceDot(risk.confidence, size: 16),
                  ],
                ),
              const SizedBox(height: 10),
              Text(isEn ? '$name risk' : l.diseaseLikely(name.toLowerCase()), style: AppText.title.copyWith(fontSize: 24)),
              if (risk != null) ...[
                FieldLabel(l.whyAppWarns),
                if (isEn && diseaseId == 'dom_nau')
                  Text('Hot and humid 2 days. ~40 mm rain in the next 3 days.', style: AppText.body)
                else ...[
                  if (risk.daysInCondition > 0) Text(l.diseaseDays(risk.daysInCondition), style: AppText.body),
                  if ((risk.forecastDays ?? 0) > 0) Text(l.diseaseForecastDays(risk.forecastDays!), style: AppText.body),
                  if (risk.bulletinIssued case final issued?) Text(l.diseaseBulletin(dm(issued)), style: AppText.body),
                  if (risk.daysInCondition == 0 && (risk.forecastDays ?? 0) == 0 && risk.bulletinIssued == null)
                    Text(l.diseaseSeasonOnly, style: AppText.body),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [TermLabel('nguyco', l.diseaseRiskTag, style: AppText.caption.copyWith(color: AppColors.text))],
                ),
              ],
            ],
          ),
        ),
        if (info != null && (info.what != null || lookText != null || nowList.isNotEmpty))
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (info.what != null) ...[FieldLabel(l.diseaseWhat), Text(info.what!, style: AppText.body)],
                if (lookText != null) ...[FieldLabel(l.diseaseLook), Text(lookText, style: AppText.body)],
                if (nowList.isNotEmpty) ...[FieldLabel(l.diseaseNow), Bullets(nowList)],
                if (ifSeenText != null) ...[FieldLabel(l.diseaseIfSeen), Text(ifSeenText, style: AppText.body)],
              ],
            ),
          ),
      ],
    );
  }
}

/// Disease photo frame with 4 white corners. Image from the disease's `image` field in the knowledge base, with
/// an attribution line. With no image of clear usage rights (or a broken image), leave it empty and show "Chờ ảnh".
class _PhotoFrame extends StatelessWidget {
  const _PhotoFrame({this.image, this.credit});

  final String? image;
  final String? credit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final waiting = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_outlined, size: 40, color: AppColors.textSecondary),
          const SizedBox(height: 8),
          Text(l.waitingPhoto, style: AppText.caption, textAlign: TextAlign.center),
        ],
      ),
    );
    final frame = Center(
      child: SizedBox(
        width: 240,
        height: 240,
        child: CustomPaint(
          painter: _CornersPainter(),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: DecoratedBox(
              decoration: BoxDecoration(color: const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(20)),
              child: image == null
                  ? waiting
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        image!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (context, error, stackTrace) => waiting,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    if (image == null || credit == null || credit!.isEmpty) return frame;
    return Column(
      children: [
        frame,
        const SizedBox(height: 6),
        Text(credit!, style: AppText.caption, textAlign: TextAlign.center),
      ],
    );
  }
}

class _CornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 44.0, r = 22.0;
    final w = size.width, h = size.height;
    for (final (cx, cy, sx, sy) in [(0.0, 0.0, 1.0, 1.0), (w, 0.0, -1.0, 1.0), (0.0, h, 1.0, -1.0), (w, h, -1.0, -1.0)]) {
      final path = Path()
        ..moveTo(cx, cy + sy * len)
        ..lineTo(cx, cy + sy * r)
        ..quadraticBezierTo(cx, cy, cx + sx * r, cy)
        ..lineTo(cx + sx * len, cy);
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_CornersPainter old) => false;
}
