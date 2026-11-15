import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/rules.dart';
import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'glass.dart';

final _underline = RegExp(r'\[\[([a-z0-9_]+)\|([^\]]*)\]\]');

/// Text with underlined spans `[[code|text]]` (§10.1): shown with a dotted underline,
/// tapping opens the explanation card. Codes not in the catalog show plain text.
class TermText extends ConsumerStatefulWidget {
  const TermText(this.text, {super.key, this.style = AppText.body});

  final String text;
  final TextStyle style;

  @override
  ConsumerState<TermText> createState() => _TermTextState();
}

class _TermTextState extends ConsumerState<TermText> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    final glossary = ref.watch(catalogProvider).value?.glossary ?? const {};
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _underline.allMatches(widget.text)) {
      spans.add(TextSpan(text: widget.text.substring(last, m.start)));
      final code = m.group(1)!, shown = m.group(2)!;
      if (glossary.containsKey(code)) {
        final r = TapGestureRecognizer()..onTap = () => showTermSheet(context, code);
        _recognizers.add(r);
        spans.add(
          TextSpan(
            text: shown,
            recognizer: r,
            style: const TextStyle(
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationColor: AppColors.lime,
              decorationThickness: 2,
            ),
          ),
        );
      } else {
        spans.add(TextSpan(text: shown));
      }
      last = m.end;
    }
    spans.add(TextSpan(text: widget.text.substring(last)));
    return Text.rich(TextSpan(style: widget.style, children: spans));
  }
}

/// Short underlined label, e.g. "Độ xanh" above a chart.
class TermLabel extends StatelessWidget {
  const TermLabel(this.code, this.label, {super.key, this.style = AppText.title});

  final String code;
  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => TermText('[[$code|$label]]', style: style);
}

/// Explanation card (§10.2): common name first, technical name second, 1–2 sentences,
/// an example sentence with the farmer's own field numbers. Missing numbers drop the example; never made up.
Future<void> showTermSheet(BuildContext context, String code) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Colors.transparent,
  barrierColor: const Color(0x99000000),
  isScrollControlled: true,
  builder: (_) => _TermSheet(code),
);

class _TermSheet extends ConsumerWidget {
  const _TermSheet(this.code);

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final entry = ref.watch(catalogProvider).value?.glossary[code];
    final data = ref.watch(todayResultProvider).value?.indices;
    if (entry == null) return const SizedBox.shrink();
    final example = entry.example == null || data == null ? null : fillTemplate(entry.example!, data);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.gutter),
        child: FrostedGlass(
          color: AppColors.glassDeep,
          // Scrolls when a long card (large text, narrow phone, English) is taller than the sheet.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: AppColors.textMuted, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                Text(entry.title, style: AppText.title),
                const SizedBox(height: 10),
                Text(entry.text, style: AppText.body),
                if (example != null && !example.contains('?')) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(AppRadius.tile)),
                    child: Text(example, style: AppText.body.copyWith(color: AppColors.mintText)),
                  ),
                ],
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerRight,
                  child: LimeButton(label: l.close, onTap: () => Navigator.of(context).pop()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
