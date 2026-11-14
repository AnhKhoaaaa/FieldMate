import 'dart:ui';

import 'package:home_widget/home_widget.dart';

import '../domain/update_engine.dart';
import '../knowledge/catalog.dart';
import '../l10n/app_localizations.dart';
import 'services.dart';
import 'widget_snapshot.dart';

/// Fully qualified name of the Kotlin widget class (app/android/app/src/main/kotlin/.../TroLyWidgetProvider.kt).
const androidWidgetProvider = 'vn.trolymuavu.app.TroLyWidgetProvider';

/// Writes widget data then tells the widget to redraw (§7.3).
class HomeWidgetBridge implements WidgetBridge {
  HomeWidgetBridge(this._catalog);

  final Future<KnowledgeCatalog> _catalog;

  @override
  Future<void> update(DayResult result) async {
    final snapshot = widgetSnapshot(result, await _catalog, lookupAppLocalizations(const Locale('vi')), now: DateTime.now());
    for (final e in snapshot.entries) {
      await HomeWidget.saveWidgetData(e.key, e.value);
    }
    await HomeWidget.updateWidget(qualifiedAndroidName: androidWidgetProvider);
  }

  /// Requests pinning the widget to the home screen with one tap (§7.3, Android 8+).
  /// Called by the first-run setup screen (FE). Returns false if the launcher does not support it.
  Future<bool> requestPin() async {
    if (await HomeWidget.isRequestPinWidgetSupported() != true) return false;
    await HomeWidget.requestPinWidget(qualifiedAndroidName: androidWidgetProvider);
    return true;
  }
}
