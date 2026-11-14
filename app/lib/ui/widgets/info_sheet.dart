import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'glass.dart';

/// Glass sheet sliding up from the bottom, for short options (quick settings).
Future<void> showGlassSheet(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Colors.transparent,
  barrierColor: const Color(0x99000000),
  isScrollControlled: true,
  builder: (context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.gutter),
      child: FrostedGlass(
        color: AppColors.glassDeep,
        child: Padding(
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
              // Content taller than the screen (small device, large text) scrolls instead of overflowing.
              Flexible(child: SingleChildScrollView(child: builder(context))),
            ],
          ),
        ),
      ),
    ),
  ),
);
