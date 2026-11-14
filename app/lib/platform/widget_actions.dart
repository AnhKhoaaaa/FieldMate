import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../core/clock.dart';
import '../data/choice_store.dart';
import '../l10n/app_localizations.dart';
import 'home_widget_bridge.dart';
import 'notification_plan.dart';
import 'widget_snapshot.dart';

/// URI sent by a widget option button when tapped: `trolymuavu://chon?id=<button id>`.
/// The button id is the same as in notifications (`chooseActionId`), including the shared clock's date.
Uri widgetChoiceUri(String actionId) => Uri(scheme: 'trolymuavu', host: 'chon', queryParameters: {'id': actionId});

({String taskId, String optionId, DateTime? day})? parseWidgetChoice(Uri? uri) =>
    uri == null || uri.host != 'chon' ? null : parseChooseAction(uri.queryParameters['id']);

/// Widget data after the farmer picks right on the widget: drop the buttons, show "Đã chọn: …".
/// The next background run or app open recomputes everything.
Map<String, Object> widgetAfterChoice(String? chosenLabel, AppLocalizations l) => {
  WidgetKeys.actionId: '',
  WidgetKeys.actionLabel: '',
  if (chosenLabel != null && chosenLabel.isNotEmpty) WidgetKeys.taskHint: l.notifChosenLine(chosenLabel),
};

/// Widget option button (§7.3): runs in the background without opening the app. Saves the pick like a
/// notification button would, then redraws the widget immediately.
@pragma('vm:entry-point')
Future<void> widgetInteraction(Uri? uri) async {
  final choice = parseWidgetChoice(uri);
  if (choice == null) return;
  final day = choice.day ?? const SystemClock().today();
  await SqfliteChoiceStore().save(Choice(choice.taskId, choice.optionId, day));
  final label = await HomeWidget.getWidgetData<String>(WidgetKeys.actionLabel);
  final l = lookupAppLocalizations(const Locale('vi'));
  for (final e in widgetAfterChoice(label, l).entries) {
    await HomeWidget.saveWidgetData(e.key, e.value);
  }
  await HomeWidget.updateWidget(qualifiedAndroidName: androidWidgetProvider);
  debugPrint('[widget] đã lưu phương án ${choice.optionId} cho việc ${choice.taskId}, ngày $day');
}
