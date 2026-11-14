import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../demo/demo_field.dart';
import '../../domain/crop_guess.dart';
import '../../app/providers.dart';
import '../../data/field_profile.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/home_widget_bridge.dart';
import '../../platform/local_notifications.dart';
import '../format.dart';
import '../map/geocoder.dart';
import '../map/map_config.dart';
import '../theme/tokens.dart';
import '../widgets/glass.dart';
import '../widgets/responsive.dart';
import 'field_rect.dart';
import 'field_polygon.dart';
import 'field_polygon_editor.dart';
import 'field_rect_editor.dart';

/// First-run setup (§2.2, §7.3; design doc §8.10): pick the field with a rectangle,
/// confirm the crop, pick a priority, request notification permission and pin the widget. Then open the Today tab.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  int _step = 0;

  Future<void> _next() async {
    if (_step < 3) {
      setState(() => _step++);
      return;
    }
    final profile = await ref.read(fieldProfileProvider.future);
    await ref.read(fieldProfileProvider.notifier).save(profile.copyWith(setupDone: true));
  }

  @override
  Widget build(BuildContext context) {
    final body = switch (_step) {
      0 => _PickFieldStep(onDone: _next),
      1 => _CropStep(onDone: _next, onBack: () => setState(() => _step = 0)),
      2 => _PriorityStep(onDone: _next),
      _ => _HomeScreenStep(onDone: _next),
    };
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) setState(() => _step--);
      },
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(asset: 'assets/images/nen-tren-cao.webp', child: body),
      ),
    );
  }
}

/// Header of each step: "Bước 1/4 · Chọn ruộng", title, one explanatory sentence.
class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.step, required this.name, required this.title, required this.hint});

  final int step;
  final String name;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.setupStep(step, 4, name).toUpperCase(),
          style: AppText.caption.copyWith(color: AppColors.lime, letterSpacing: 0.8),
        ),
        const SizedBox(height: 6),
        Text(title, style: AppText.title.copyWith(fontSize: 26)),
        const SizedBox(height: 6),
        Text(hint, style: AppText.label.copyWith(color: AppColors.text)),
      ],
    );
  }
}

/// Step 1: the map flies to the GPS position (or address search), tap the field to show the rectangle,
/// drag corners and edges, rotate to fit the banks. Non-rectangular fields: tap "Sửa từng góc" to drag each corner.
class _PickFieldStep extends ConsumerStatefulWidget {
  const _PickFieldStep({required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<_PickFieldStep> createState() => _PickFieldStepState();
}

class _PickFieldStepState extends ConsumerState<_PickFieldStep> {
  final _map = MapController();
  final _search = TextEditingController();
  FieldRect? _rect;

  /// Non-null while editing individual corners (non-rectangular field).
  FieldPolygon? _polygon;
  LatLng? _me;
  bool _locating = true;
  bool _ready = false;
  bool _searching = false;
  List<Place>? _results;
  String? _searchNote;

  /// Outside this range, ask the farmer to double-check the box [unverified: threshold].
  static const _smallM2 = 900.0;
  static const _largeM2 = 50000.0;

  List<LatLng>? get _shape => _polygon?.points ?? _rect?.corners;
  double? get _area => _polygon?.areaM2 ?? _rect?.areaM2;

  Future<void> _locate() async {
    setState(() => _locating = true);
    final at = await ref.read(locateProvider)();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _me = at;
    });
    if (at != null && _ready) _map.move(at, 18);
  }

  /// Search when the user submits (no search-as-you-type, per Nominatim's terms).
  Future<void> _find() async {
    final l = AppLocalizations.of(context);
    final q = _search.text.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _results = null;
      _searchNote = null;
    });
    try {
      final places = await ref.read(geocoderProvider).search(q);
      if (!mounted) return;
      setState(() {
        _searching = false;
        _results = places.length > 1 ? places : null;
        _searchNote = places.isEmpty ? l.searchNoResult : null;
      });
      if (places.length == 1) _goTo(places.single);
    } catch (_) {
      if (mounted) {
        setState(() {
          _searching = false;
          _searchNote = l.searchError;
        });
      }
    }
  }

  void _goTo(Place p) {
    setState(() => _results = null);
    if (!_ready) return;
    if (p.hasBounds) {
      _map.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds(LatLng(p.south!, p.west!), LatLng(p.north!, p.east!)),
          padding: const EdgeInsets.all(48),
          maxZoom: 18,
        ),
      );
    } else {
      _map.move(p.point, 17);
    }
  }

  /// Demo (opening scene): the map opens at the Trà Cú sample field without asking for device location; the presenter taps
  /// and draws the box like the real app. Demo numbers always belong to the sample field, wherever the box is drawn.
  bool get _demo => ref.read(demoModeProvider);

  static final _demoCenter = LatLng(
    demoFieldCorners.map((c) => c.$1).reduce((a, b) => a + b) / demoFieldCorners.length,
    demoFieldCorners.map((c) => c.$2).reduce((a, b) => a + b) / demoFieldCorners.length,
  );

  @override
  void initState() {
    super.initState();
    if (_demo) {
      _locating = false;
    } else {
      _locate();
    }
  }

  /// Demo: skip setup, use the sample field and defaults (for quick rehearsals).
  Future<void> _skipDemo() async {
    final profile = await ref.read(fieldProfileProvider.future);
    await ref.read(fieldProfileProvider.notifier).save(profile.copyWith(
      name: 'Thửa mẫu',
      corners: demoFieldCorners,
      areaM2: 2700,
      cropConfirmed: true,
      setupDone: true,
    ));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final shape = _shape, area = _area;
    if (shape == null || area == null) return;
    final profile = await ref.read(fieldProfileProvider.future);
    await ref.read(fieldProfileProvider.notifier).save(profile.copyWith(
          name: _demo && profile.name.isEmpty ? 'Thửa mẫu' : profile.name,
          corners: [for (final c in shape) (c.latitude, c.longitude)],
          areaM2: area,
        ));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pad = MediaQuery.paddingOf(context);
    // Wide screens: the map stays full width, the panels over it keep the readable column width.
    final side = sideInset(context);
    final rect = _rect, polygon = _polygon;
    final area = _area;
    final odd = area != null && (area < _smallM2 || area > _largeM2);
    final hint = _demo && rect == null && polygon == null
        ? l.setupDemoHint
        : _locating
        ? l.setupLocating
        : polygon != null
        ? l.setupPolygonHint
        : rect == null
        ? (_me == null ? l.setupNoLocation : l.setupTapField)
        : l.setupDragHint;
    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _demo ? _demoCenter : _me ?? defaultFieldCenter,
              initialZoom: _demo ? 18 : 16,
              maxZoom: 19,
              backgroundColor: AppColors.bgMid,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
              onMapReady: () {
                _ready = true;
                if (_me != null) _map.move(_me!, 18);
              },
              onPositionChanged: (pos, hasGesture) => setState(() {}),
              onTap: (_, at) {
                if (_rect != null || _polygon != null) return;
                // When the map is zoomed far out (after searching a whole commune), a 1-công box is too small to see the banks:
                // zoom in on the tap point first, then place the box.
                if (_map.camera.zoom < 17) _map.move(at, 18);
                setState(() => _rect = FieldRect.initial(at));
              },
            ),
            children: [
              if (ref.watch(mapTilesEnabledProvider)) satelliteLayer(),
              if (_me != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _me!,
                      width: 22,
                      height: 22,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        if (_ready && polygon != null)
          Positioned.fill(
            child: FieldPolygonEditor(camera: _map.camera, polygon: polygon, onChanged: (p) => setState(() => _polygon = p)),
          )
        else if (_ready && rect != null)
          Positioned.fill(
            child: FieldRectEditor(camera: _map.camera, rect: rect, onChanged: (r) => setState(() => _rect = r)),
          ),
        // Text and address search box on top, over glass.
        Positioned(
          left: side,
          right: side,
          top: pad.top + 8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FrostedGlass(
                color: AppColors.glassDeep,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.pad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StepHeader(step: 1, name: l.setupPickName, title: l.setupPickTitle, hint: hint),
                      const SizedBox(height: 12),
                      _SearchField(controller: _search, busy: _searching, onSubmit: _find),
                      if (_demo)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _skipDemo,
                            child: Text(l.demoSkipSetup, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
                          ),
                        ),
                      if (_searchNote != null) ...[
                        const SizedBox(height: 6),
                        Text(_searchNote!, style: AppText.caption.copyWith(color: AppColors.watch)),
                      ],
                    ],
                  ),
                ),
              ),
              if (_results != null) ...[
                const SizedBox(height: 8),
                FrostedGlass(
                  color: AppColors.glassDeep,
                  radius: AppRadius.tile,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      children: [
                        for (final p in _results!)
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.place_rounded, color: AppColors.lime),
                            title: Text(
                              p.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.label.copyWith(color: AppColors.text),
                            ),
                            onTap: () => _goTo(p),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: side,
          bottom: pad.bottom + 200,
          child: CircleIconButton(icon: Icons.my_location_rounded, tooltip: l.myLocation, onTap: _locate),
        ),
        Positioned(
          left: side,
          right: side,
          bottom: pad.bottom + 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MapAttributionText(extra: ref.watch(geocoderProvider).attribution),
              const SizedBox(height: 8),
              FrostedGlass(
                color: AppColors.glassDeep,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              area == null ? l.setupNoRect : l.areaLine(congText(area), haText(area)),
                              style: AppText.body.copyWith(
                                color: odd ? AppColors.watch : AppColors.text,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          // Non-rectangular field: switch from the rectangle to per-corner editing.
                          if (rect != null && polygon == null)
                            TextButton.icon(
                              onPressed: () => setState(() => _polygon = FieldPolygon.fromRect(rect)),
                              style: TextButton.styleFrom(foregroundColor: AppColors.lime),
                              icon: const Icon(Icons.polyline_rounded, size: 18),
                              label: Text(
                                l.editCorners,
                                style: AppText.label.copyWith(color: AppColors.lime, fontWeight: FontWeight.w600),
                              ),
                            ),
                        ],
                      ),
                      if (odd)
                        Text(
                          area < _smallM2 ? l.areaTooSmall : l.areaTooLarge,
                          style: AppText.caption.copyWith(color: AppColors.watch),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          TextButton(
                            onPressed: rect == null && polygon == null
                                ? null
                                : () => setState(() {
                                    _rect = null;
                                    _polygon = null;
                                  }),
                            style: TextButton.styleFrom(foregroundColor: AppColors.text),
                            child: Text(l.redraw, style: AppText.body),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: LimeButton(label: l.setupPickDone, onTap: _shape == null ? null : _save),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Glass pill address search box (like the reference's "Type name field"). Searches on the keyboard's search key.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.busy, required this.onSubmit});

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSubmit(),
      style: AppText.body,
      cursorColor: AppColors.lime,
      decoration: InputDecoration(
        hintText: l.searchHint,
        hintStyle: AppText.body.copyWith(color: AppColors.textMuted),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
        suffixIcon: busy
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.lime)),
              )
            : IconButton(
                tooltip: l.searchButton,
                icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.lime),
                onPressed: onSubmit,
              ),
        filled: true,
        fillColor: const Color(0x1FFFFFFF),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(99),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(99),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(99),
          borderSide: const BorderSide(color: AppColors.lime),
        ),
      ),
    );
  }
}

/// Shared text frame for steps 2–4.
class _StepPage extends StatelessWidget {
  const _StepPage({required this.header, required this.content, required this.actions});

  final Widget header;
  final List<Widget> content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final side = sideInset(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(side, pad.top + 24, side, pad.bottom + 24),
      children: [
        header,
        const SizedBox(height: 20),
        for (final c in content) ...[c, const SizedBox(height: AppSpace.gap)],
        const SizedBox(height: 12),
        for (final a in actions) ...[a, const SizedBox(height: 10)],
      ],
    );
  }
}

/// Step 2: the satellite guesses the crop, the farmer confirms with one tap (§2.2).
/// - "Không phải" (not this): pick another crop. Recorded as "farmer reported" only; the submission only computes rice fields.
/// - Satellite unsure of the sowing date: ask "Gieo khoảng tuần nào?" with 4 buttons (§2.2), skippable.
class _CropStep extends ConsumerStatefulWidget {
  const _CropStep({required this.onDone, required this.onBack});

  final VoidCallback onDone;

  /// Back to field picking (the satellite sees the picked spot is not a crop field).
  final VoidCallback onBack;

  @override
  ConsumerState<_CropStep> createState() => _CropStepState();
}

enum _CropPhase { confirm, pickCrop, sowWeek }

/// Sowing week ranges asked of the farmer: (code, days back to range start, days back to range end).
/// The app stores the middle of the range. Ranges are for easy recall, not agronomic thresholds.
const sowWeekRanges = [('2w', 14, 0), ('4w', 28, 14), ('2m', 60, 28), ('more', 90, 60)];

DateTime sowDateForRange(DateTime today, (String, int, int) r) =>
    DateTime(today.year, today.month, today.day - (r.$2 + r.$3) ~/ 2);

class _CropStepState extends ConsumerState<_CropStep> {
  _CropPhase _phase = _CropPhase.confirm;

  Future<void> _save(FieldProfile Function(FieldProfile p) change) async {
    final profile = await ref.read(fieldProfileProvider.future);
    await ref.read(fieldProfileProvider.notifier).save(change(profile));
  }

  /// After the crop step: ask the sowing week if the satellite is unsure, otherwise go to step 3.
  void _afterCrop() {
    final sow = ref.read(todayResultProvider).value?.indices?.season?.sowDate;
    if (sow == null) {
      setState(() => _phase = _CropPhase.sowWeek);
    } else {
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(todayResultProvider).value?.indices;
    final season = data?.season;
    // Satellite crop guess: prefer the crop group index (§3.4), otherwise the crop in the season block.
    final guess = cropGuessOf(data);
    final cropName = guess.crop == null ? null : ref.watch(catalogProvider).value?.crops[guess.crop]?.name ?? guess.crop;
    // Green-up event of the current season: the latest one up to today (the list includes previous seasons' events).
    final greenUp = data?.seasonEvents.where((e) => e.type == 'green_up' && !e.date.isAfter(data.date)).lastOrNull?.date ??
        season?.sowDate;
    switch (_phase) {
      case _CropPhase.pickCrop:
        return _StepPage(
          header: _StepHeader(
            step: 2,
            name: l.setupCropName,
            title: l.setupPickCropTitle,
            // The satellite sees an unflooded field with the crop up: only beans vs corn is unknown.
            hint: guess.upland ? l.setupCropUplandHint : l.setupPickCropHint,
          ),
          content: [
            for (final (id, label) in [('dau_xanh', l.cropBean), ('bap', l.cropCorn), ('khac', l.cropOther)])
              OptionButton(
                label: label,
                onTap: () async {
                  await _save((p) => p.copyWith(cropConfirmed: false, reportedCrop: id));
                  _afterCrop();
                },
              ),
          ],
          actions: [
            TextButton(
              onPressed: () => setState(() => _phase = _CropPhase.confirm),
              child: Text(l.back, style: AppText.body.copyWith(color: AppColors.textSecondary)),
            ),
          ],
        );
      case _CropPhase.sowWeek:
        final today = ref.read(clockProvider).today();
        return _StepPage(
          header: _StepHeader(step: 2, name: l.setupCropName, title: l.setupSowTitle, hint: l.setupSowHint),
          content: [
            for (final r in sowWeekRanges)
              OptionButton(
                label: switch (r.$1) {
                  '2w' => l.sowWithin2Weeks,
                  '4w' => l.sow2to4Weeks,
                  '2m' => l.sow1to2Months,
                  _ => l.sowOver2Months,
                },
                sub: r.$1 == 'more'
                    ? l.sowBefore(dm(DateTime(today.year, today.month, today.day - r.$3)))
                    : l.sowRange(
                        dm(DateTime(today.year, today.month, today.day - r.$2)),
                        dm(DateTime(today.year, today.month, today.day - r.$3)),
                      ),
                onTap: () async {
                  await _save((p) => p.copyWith(reportedSowDate: sowDateForRange(today, r)));
                  widget.onDone();
                },
              ),
          ],
          actions: [
            TextButton(
              onPressed: widget.onDone,
              child: Text(l.sowDontRemember, style: AppText.body.copyWith(color: AppColors.textSecondary)),
            ),
          ],
        );
      case _CropPhase.confirm:
        if (guess.upland) {
          // Do not ask "is it rice": go straight to picking the upland crop.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _phase == _CropPhase.confirm) setState(() => _phase = _CropPhase.pickCrop);
          });
          return const SizedBox.shrink();
        }
        if (guess.notField) {
          return _StepPage(
            header: _StepHeader(step: 2, name: l.setupCropName, title: l.setupNotFieldTitle, hint: l.setupNotFieldHint),
            content: [
              if (guess.reason case final why?)
                GlassCard(child: Text(l.setupSatelliteSaw(why), style: AppText.body)),
            ],
            actions: [
              LimeButton(expand: true, label: l.pickFieldAgain, onTap: widget.onBack),
              OptionButton(label: l.next, onTap: () => setState(() => _phase = _CropPhase.pickCrop)),
            ],
          );
        }
        if (cropName == null) {
          return _StepPage(
            header: _StepHeader(step: 2, name: l.setupCropName, title: l.setupCropUnknownTitle, hint: l.setupCropUnknown),
            content: const [],
            actions: [LimeButton(expand: true, label: l.next, onTap: _afterCrop)],
          );
        }
        return _StepPage(
          header: _StepHeader(
            step: 2,
            name: l.setupCropName,
            title: l.setupCropTitle(cropName.toLowerCase()),
            hint: l.setupCropHint,
          ),
          content: [
            GlassCard(
              child: Row(
                children: [
                  const Icon(Icons.satellite_alt_rounded, color: AppColors.lime),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      guess.reason != null
                          ? greenUp == null
                              ? l.setupSatelliteSaw(guess.reason!)
                              : satelliteSawSince(l, dm(greenUp), guess.reason!)
                          : greenUp == null
                              ? l.setupCropGuessNoDate(cropName.toLowerCase())
                              : l.setupCropGuess(dm(greenUp), cropName.toLowerCase()),
                      style: AppText.body,
                    ),
                  ),
                ],
              ),
            ),
          ],
          actions: [
            LimeButton(
              expand: true,
              label: l.setupCropYes(cropName.toLowerCase()),
              onTap: () async {
                await _save((p) => p.copyWith(cropConfirmed: true));
                _afterCrop();
              },
            ),
            OptionButton(label: l.setupCropNo, onTap: () => setState(() => _phase = _CropPhase.pickCrop)),
          ],
        );
    }
  }
}

/// Satellite reason (crop group detection) combined with the green-up event: both a concrete date and evidence (hard rule 9).
/// If the reason starts with "ngập nước đầu vụ rồi cây xanh lên", drop that part to avoid repetition, e.g.
/// "Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng 15/6: cả ảnh thường và ảnh xuyên mây cùng thấy; …".
String satelliteSawSince(AppLocalizations l, String date, String reason) {
  const flood = 'ảnh vệ tinh thấy ruộng ngập nước đầu vụ rồi cây xanh lên';
  if (reason.startsWith(flood)) {
    final rest = reason.substring(flood.length).replaceFirst(RegExp(r'^[,;]\s*'), '').trim();
    return rest.isEmpty ? '${l.setupCropFloodSince(date)}.' : '${l.setupCropFloodSince(date)}: $rest.';
  }
  final why = reason.isEmpty ? reason : reason[0].toUpperCase() + reason.substring(1);
  return '${l.setupCropGreenSince(date)}. $why.';
}

/// Step 3: how the farmer wants the 3 plans ranked: the app sets the 4 sliders from the field, or a named setting.
/// The sliders themselves sit on the plan screen.
class _PriorityStep extends ConsumerWidget {
  const _PriorityStep({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(fieldProfileProvider).value;
    final catalog = ref.watch(catalogProvider).value;
    Future<void> pick(Map<String, int>? levels) async {
      final current = await ref.read(fieldProfileProvider.future);
      await ref.read(fieldProfileProvider.notifier).save(current.copyWith(weights: levels, autoWeights: levels == null));
    }

    return _StepPage(
      header: _StepHeader(step: 3, name: l.setupPriorityName, title: l.setupPriorityTitle, hint: l.setupPriorityHint),
      content: [
        for (final (label, sub, levels) in priorityChoices(l, catalog))
          OptionButton(label: label, sub: sub, selected: samePriority(profile?.weights, levels), onTap: () => pick(levels)),
      ],
      actions: [LimeButton(expand: true, label: l.next, onTap: onDone)],
    );
  }
}

/// Step 4: request notification permission, pin the widget to the home screen with one tap (§7.3).
class _HomeScreenStep extends ConsumerStatefulWidget {
  const _HomeScreenStep({required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<_HomeScreenStep> createState() => _HomeScreenStepState();
}

class _HomeScreenStepState extends ConsumerState<_HomeScreenStep> {
  bool _notif = false;
  bool _widget = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Notifications and the home screen widget exist only where the platform services do (Android). Elsewhere (web)
    // the step says so instead of showing buttons that would do nothing.
    final native = ref.watch(platformServicesProvider);
    return _StepPage(
      header: _StepHeader(step: 4, name: l.setupHomeName, title: l.setupHomeTitle, hint: l.setupHomeHint),
      content: [
        const _WidgetPreview(),
        if (!native) Text(l.setupHomeWebNote, style: AppText.body.copyWith(color: AppColors.textSecondary)),
        if (native) OptionButton(
          label: l.allowNotifications,
          sub: l.allowNotificationsSub,
          selected: _notif,
          trailing: _notif ? '✓' : null,
          onTap: () async {
            final s = ref.read(notificationServiceProvider);
            if (s is LocalNotificationService) await s.requestPermission();
            if (mounted) setState(() => _notif = true);
          },
        ),
        if (native) OptionButton(
          label: l.pinWidget,
          sub: l.pinWidgetSub,
          selected: _widget,
          trailing: _widget ? '✓' : null,
          onTap: () async {
            final w = ref.read(widgetBridgeProvider);
            if (w is HomeWidgetBridge) await w.requestPin();
            if (mounted) setState(() => _widget = true);
          },
        ),
      ],
      actions: [LimeButton(expand: true, icon: Icons.check_rounded, label: l.setupFinish, onTap: widget.onDone)],
    );
  }
}

/// Home screen widget preview (§7.3), same colors as the real widget.
class _WidgetPreview extends ConsumerWidget {
  const _WidgetPreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final r = ref.watch(todayResultProvider).value;
    final s = r?.indices?.season;
    final task = r?.tasks.firstOrNull;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glassDeep,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.appTitle, style: AppText.caption.copyWith(color: AppColors.lime)),
              ),
              if (r != null) StatusChip(r.status),
            ],
          ),
          const SizedBox(height: 8),
          if (s?.dayInSeason != null && s?.expectedLengthDays != null) ...[
            ProgressGradient(progress: s!.dayInSeason! / s.expectedLengthDays!, height: 12),
            const SizedBox(height: 6),
            Text(l.dayInSeason(s.dayInSeason!, s.expectedLengthDays!), style: AppText.caption),
          ],
          const SizedBox(height: 6),
          Text(task?.template.title ?? l.noTasks, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
