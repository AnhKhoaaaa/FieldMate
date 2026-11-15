import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi')
  ];

  /// No description provided for @appTitle.
  ///
  /// In vi, this message translates to:
  /// **'FieldMate'**
  String get appTitle;

  /// No description provided for @fieldName.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng nhà mình'**
  String get fieldName;

  /// No description provided for @statusOk.
  ///
  /// In vi, this message translates to:
  /// **'Ổn'**
  String get statusOk;

  /// No description provided for @statusWatch.
  ///
  /// In vi, this message translates to:
  /// **'Cần để ý'**
  String get statusWatch;

  /// No description provided for @statusAct.
  ///
  /// In vi, this message translates to:
  /// **'Làm ngay'**
  String get statusAct;

  /// No description provided for @statusNoData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số liệu'**
  String get statusNoData;

  /// No description provided for @dayInSeason.
  ///
  /// In vi, this message translates to:
  /// **'ngày {day}/{length}'**
  String dayInSeason(int day, int length);

  /// No description provided for @todayTasks.
  ///
  /// In vi, this message translates to:
  /// **'Việc hôm nay'**
  String get todayTasks;

  /// No description provided for @noTasks.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có việc gấp.'**
  String get noTasks;

  /// No description provided for @chooseBeforeStart.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách làm trước khi bắt đầu. Vệ tinh sẽ tự kiểm.'**
  String get chooseBeforeStart;

  /// No description provided for @chosen.
  ///
  /// In vi, this message translates to:
  /// **'đã chọn'**
  String get chosen;

  /// No description provided for @diseaseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh cây'**
  String get diseaseTitle;

  /// No description provided for @noDiseaseRisk.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay không có nguy cơ bệnh đáng lo.'**
  String get noDiseaseRisk;

  /// No description provided for @diseaseDays.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày liền thời tiết thuận cho bệnh'**
  String diseaseDays(int days);

  /// No description provided for @riskPrepare.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn bị'**
  String get riskPrepare;

  /// No description provided for @riskUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn'**
  String get riskUrgent;

  /// No description provided for @normalValue.
  ///
  /// In vi, this message translates to:
  /// **'mọi năm {value}'**
  String normalValue(String value);

  /// No description provided for @confidenceUnknown.
  ///
  /// In vi, this message translates to:
  /// **'chưa rõ'**
  String get confidenceUnknown;

  /// No description provided for @confidenceLine.
  ///
  /// In vi, this message translates to:
  /// **'Độ tin cậy {level}: {reason}'**
  String confidenceLine(String level, String reason);

  /// No description provided for @dataAsOf.
  ///
  /// In vi, this message translates to:
  /// **'Số liệu tính đến ngày {date}'**
  String dataAsOf(String date);

  /// No description provided for @whatToDo.
  ///
  /// In vi, this message translates to:
  /// **'Cần làm'**
  String get whatToDo;

  /// No description provided for @fieldCheckLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ra đồng xem'**
  String get fieldCheckLabel;

  /// No description provided for @noDataYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được số liệu. Mở lại app khi có sóng.'**
  String get noDataYet;

  /// No description provided for @firstDataPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang đọc ảnh vệ tinh ruộng của bạn. Lần đầu mất khoảng 1–2 giờ vì phải xem lại ảnh 5 năm. Có số liệu, app sẽ báo.'**
  String get firstDataPending;

  /// No description provided for @loadError.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được số liệu: {error}'**
  String loadError(String error);

  /// No description provided for @sampleDataNote.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng số liệu mẫu, chưa phải số đo thật.'**
  String get sampleDataNote;

  /// No description provided for @notifBriefTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản tin sáng {date}'**
  String notifBriefTitle(String date);

  /// No description provided for @notifStatusLine.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng: {crop} {stage}, ngày {day}/{length}.'**
  String notifStatusLine(String crop, String stage, int day, int length);

  /// No description provided for @widgetSowOn.
  ///
  /// In vi, this message translates to:
  /// **'Gieo {date}'**
  String widgetSowOn(String date);

  /// No description provided for @widgetHarvestAbout.
  ///
  /// In vi, this message translates to:
  /// **'Gặt ~{date}'**
  String widgetHarvestAbout(String date);

  /// No description provided for @widgetWeatherCell.
  ///
  /// In vi, this message translates to:
  /// **'{date} {tmin}–{tmax}°'**
  String widgetWeatherCell(String date, String tmin, String tmax);

  /// No description provided for @notifWithLevel.
  ///
  /// In vi, this message translates to:
  /// **'{title} · {level}'**
  String notifWithLevel(String title, String level);

  /// No description provided for @notifSubText.
  ///
  /// In vi, this message translates to:
  /// **'{season} · ngày {day}/{length}'**
  String notifSubText(String season, int day, int length);

  /// No description provided for @notifWeatherLine.
  ///
  /// In vi, this message translates to:
  /// **'Trời: {days} ngày tới mưa khoảng {rain} mm, {tmin}–{tmax} °C.'**
  String notifWeatherLine(int days, String rain, String tmin, String tmax);

  /// No description provided for @notifMore.
  ///
  /// In vi, this message translates to:
  /// **'{line} · thêm {count} mục'**
  String notifMore(String line, int count);

  /// No description provided for @notifFallowLine.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng đang nghỉ giữa hai vụ.'**
  String get notifFallowLine;

  /// No description provided for @notifTaskLine.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay: {task}.'**
  String notifTaskLine(String task);

  /// No description provided for @notifNoTask.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có việc gấp.'**
  String get notifNoTask;

  /// No description provided for @notifDiseaseLine.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh: dễ bị {names} tuần này.'**
  String notifDiseaseLine(String names);

  /// No description provided for @notifChosenLine.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn: {option}. Vệ tinh sẽ tự kiểm.'**
  String notifChosenLine(String option);

  /// No description provided for @notifUrgentTaskTitle.
  ///
  /// In vi, this message translates to:
  /// **'Làm ngay · {task}'**
  String notifUrgentTaskTitle(String task);

  /// No description provided for @notifUrgentDiseaseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Làm ngay · Dễ bị {name}'**
  String notifUrgentDiseaseTitle(String name);

  /// No description provided for @notifDecisionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đến lúc chọn cách làm vụ tới'**
  String get notifDecisionTitle;

  /// No description provided for @notifDecisionBody.
  ///
  /// In vi, this message translates to:
  /// **'Còn khoảng {days} ngày là gặt.'**
  String notifDecisionBody(int days);

  /// No description provided for @notifDecisionAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem 3 cách'**
  String get notifDecisionAction;

  /// No description provided for @notifPinnedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mặn dự báo tại cống gần ruộng: {value} phần ngàn'**
  String notifPinnedTitle(String value);

  /// No description provided for @notifPinnedBody.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mỗi ngày trong mùa mặn.'**
  String get notifPinnedBody;

  /// No description provided for @channelBrief.
  ///
  /// In vi, this message translates to:
  /// **'Bản tin sáng'**
  String get channelBrief;

  /// No description provided for @channelUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo khẩn'**
  String get channelUrgent;

  /// No description provided for @channelDecision.
  ///
  /// In vi, this message translates to:
  /// **'Mốc quyết định'**
  String get channelDecision;

  /// No description provided for @channelPinned.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi mùa nguy hiểm'**
  String get channelPinned;

  /// No description provided for @widgetFallow.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng nghỉ giữa vụ'**
  String get widgetFallow;

  /// No description provided for @widgetDecision.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách làm vụ tới'**
  String get widgetDecision;

  /// No description provided for @widgetUpdatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật lúc {time}'**
  String widgetUpdatedAt(String time);

  /// No description provided for @widgetStale.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật được, mở app khi có sóng'**
  String get widgetStale;

  /// No description provided for @notifRemindTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc lại: {task}'**
  String notifRemindTitle(String task);

  /// No description provided for @notifRemindBody.
  ///
  /// In vi, this message translates to:
  /// **'Việc này đã báo {days} ngày, vệ tinh chưa thấy dấu hiệu đã làm.'**
  String notifRemindBody(int days);

  /// No description provided for @channelRemind.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc lại việc'**
  String get channelRemind;

  /// No description provided for @tabToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get tabToday;

  /// No description provided for @tabFlow.
  ///
  /// In vi, this message translates to:
  /// **'Sơ đồ vụ'**
  String get tabFlow;

  /// No description provided for @tabStatus.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng cây'**
  String get tabStatus;

  /// No description provided for @tabStatusShort.
  ///
  /// In vi, this message translates to:
  /// **'Cây'**
  String get tabStatusShort;

  /// No description provided for @tabSoil.
  ///
  /// In vi, this message translates to:
  /// **'Sổ đất'**
  String get tabSoil;

  /// No description provided for @back.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get back;

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @next.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp'**
  String get next;

  /// No description provided for @later.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get later;

  /// No description provided for @today.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get today;

  /// No description provided for @fieldWithArea.
  ///
  /// In vi, this message translates to:
  /// **'{name} · {ha} ha'**
  String fieldWithArea(String name, String ha);

  /// No description provided for @dayLabel.
  ///
  /// In vi, this message translates to:
  /// **'ngày {date}'**
  String dayLabel(String date);

  /// No description provided for @dayUnit.
  ///
  /// In vi, this message translates to:
  /// **'ngày'**
  String get dayUnit;

  /// No description provided for @mm.
  ///
  /// In vi, this message translates to:
  /// **'{value} mm'**
  String mm(String value);

  /// No description provided for @daysN.
  ///
  /// In vi, this message translates to:
  /// **'{value} ngày'**
  String daysN(String value);

  /// No description provided for @percent.
  ///
  /// In vi, this message translates to:
  /// **'{value}%'**
  String percent(String value);

  /// No description provided for @perMille.
  ///
  /// In vi, this message translates to:
  /// **'{value} phần ngàn'**
  String perMille(String value);

  /// No description provided for @seasonsN.
  ///
  /// In vi, this message translates to:
  /// **'{value} vụ'**
  String seasonsN(String value);

  /// No description provided for @noNumber.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số'**
  String get noNumber;

  /// No description provided for @noNumberYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số. Nhóm dữ liệu đang làm phần này.'**
  String get noNumberYet;

  /// No description provided for @riskWatch.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi'**
  String get riskWatch;

  /// No description provided for @riskLow.
  ///
  /// In vi, this message translates to:
  /// **'Thấp'**
  String get riskLow;

  /// No description provided for @confLevelHigh.
  ///
  /// In vi, this message translates to:
  /// **'cao'**
  String get confLevelHigh;

  /// No description provided for @confLevelMedium.
  ///
  /// In vi, this message translates to:
  /// **'vừa'**
  String get confLevelMedium;

  /// No description provided for @confLevelLow.
  ///
  /// In vi, this message translates to:
  /// **'thấp'**
  String get confLevelLow;

  /// No description provided for @confShort.
  ///
  /// In vi, this message translates to:
  /// **'tin cậy: {level}'**
  String confShort(String level);

  /// No description provided for @language.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get language;

  /// No description provided for @planWhy.
  ///
  /// In vi, this message translates to:
  /// **'Vì sao?'**
  String get planWhy;

  /// No description provided for @tileWater.
  ///
  /// In vi, this message translates to:
  /// **'NƯỚC CẢ VỤ'**
  String get tileWater;

  /// No description provided for @tileSalt.
  ///
  /// In vi, this message translates to:
  /// **'CHỊU MẶN TỚI'**
  String get tileSalt;

  /// No description provided for @tileNitrogen.
  ///
  /// In vi, this message translates to:
  /// **'ĐẠM ĐỂ LẠI'**
  String get tileNitrogen;

  /// No description provided for @tileProfit.
  ///
  /// In vi, this message translates to:
  /// **'TIỀN LỜI'**
  String get tileProfit;

  /// No description provided for @unitNitrogenLeft.
  ///
  /// In vi, this message translates to:
  /// **'kg N/ha cho đất'**
  String get unitNitrogenLeft;

  /// No description provided for @unitProfit.
  ///
  /// In vi, this message translates to:
  /// **'triệu đồng/ha'**
  String get unitProfit;

  /// No description provided for @tileNoIrrigation.
  ///
  /// In vi, this message translates to:
  /// **'không tưới'**
  String get tileNoIrrigation;

  /// No description provided for @approxValue.
  ///
  /// In vi, this message translates to:
  /// **'~{value}'**
  String approxValue(String value);

  /// No description provided for @timelineHarvest.
  ///
  /// In vi, this message translates to:
  /// **'gặt'**
  String get timelineHarvest;

  /// No description provided for @timelineRest.
  ///
  /// In vi, this message translates to:
  /// **'nghỉ {days} ngày'**
  String timelineRest(String days);

  /// No description provided for @optionSavedRest.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu cách {key}. Ruộng nghỉ tới {date}.'**
  String optionSavedRest(String key, String date);

  /// No description provided for @confTapHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm chấm màu để xem vì sao'**
  String get confTapHint;

  /// No description provided for @seasonNamed.
  ///
  /// In vi, this message translates to:
  /// **'Vụ {name}'**
  String seasonNamed(String name);

  /// No description provided for @seeTask.
  ///
  /// In vi, this message translates to:
  /// **'Xem việc'**
  String get seeTask;

  /// No description provided for @sampleFieldName.
  ///
  /// In vi, this message translates to:
  /// **'Thửa mẫu'**
  String get sampleFieldName;

  /// No description provided for @howSure.
  ///
  /// In vi, this message translates to:
  /// **'Độ tin cậy'**
  String get howSure;

  /// No description provided for @reason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do'**
  String get reason;

  /// No description provided for @why.
  ///
  /// In vi, this message translates to:
  /// **'Vì sao?'**
  String get why;

  /// No description provided for @fallowNow.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng đang nghỉ giữa hai vụ'**
  String get fallowNow;

  /// No description provided for @sowOn.
  ///
  /// In vi, this message translates to:
  /// **'gieo {date}'**
  String sowOn(String date);

  /// No description provided for @harvestAround.
  ///
  /// In vi, this message translates to:
  /// **'gặt khoảng {date}'**
  String harvestAround(String date);

  /// No description provided for @weatherNextDays.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết mấy ngày tới'**
  String get weatherNextDays;

  /// No description provided for @forecastIssued.
  ///
  /// In vi, this message translates to:
  /// **'dự báo ra {date}'**
  String forecastIssued(String date);

  /// No description provided for @rainMm.
  ///
  /// In vi, this message translates to:
  /// **'{value} mm'**
  String rainMm(String value);

  /// No description provided for @humidityMax.
  ///
  /// In vi, this message translates to:
  /// **'ẩm {value}%'**
  String humidityMax(String value);

  /// No description provided for @nightLow.
  ///
  /// In vi, this message translates to:
  /// **'đêm {value}°'**
  String nightLow(String value);

  /// No description provided for @tempRange.
  ///
  /// In vi, this message translates to:
  /// **'{low}–{high}°'**
  String tempRange(String low, String high);

  /// No description provided for @rain10d.
  ///
  /// In vi, this message translates to:
  /// **'Mưa 10 ngày'**
  String get rain10d;

  /// No description provided for @waterDeficit7d.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu nước 7 ngày'**
  String get waterDeficit7d;

  /// No description provided for @hotDays35.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nóng trên 35 °C'**
  String get hotDays35;

  /// No description provided for @noTasksLong.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có việc gấp. App sẽ báo trong bản tin sáng khi có việc.'**
  String get noTasksLong;

  /// No description provided for @diseaseLikely.
  ///
  /// In vi, this message translates to:
  /// **'Dễ bị {name}'**
  String diseaseLikely(String name);

  /// No description provided for @diseaseWatching.
  ///
  /// In vi, this message translates to:
  /// **'Đang theo dõi: {names}'**
  String diseaseWatching(String names);

  /// No description provided for @satelliteChecked.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh vừa kiểm'**
  String get satelliteChecked;

  /// No description provided for @checkOfTask.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm việc: {task}'**
  String checkOfTask(String task);

  /// No description provided for @dataAsOfParts.
  ///
  /// In vi, this message translates to:
  /// **'Số liệu tính đến: thời tiết {weather}, ảnh vệ tinh {satellite}'**
  String dataAsOfParts(String weather, String satellite);

  /// No description provided for @checkDoneSure.
  ///
  /// In vi, this message translates to:
  /// **'Đã làm (chắc): vệ tinh thấy dấu hiệu đúng cách đã chọn'**
  String get checkDoneSure;

  /// No description provided for @checkDoneBySatellite.
  ///
  /// In vi, this message translates to:
  /// **'Đã làm (theo vệ tinh): vệ tinh thấy dấu hiệu đã làm'**
  String get checkDoneBySatellite;

  /// No description provided for @checkOtherOption.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy dấu hiệu của một cách khác'**
  String get checkOtherOption;

  /// No description provided for @checkNotMatched.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đã phủ đủ ngày mà chưa thấy dấu hiệu'**
  String get checkNotMatched;

  /// No description provided for @checkSkipSure.
  ///
  /// In vi, this message translates to:
  /// **'Không làm, vệ tinh cũng không thấy dấu hiệu'**
  String get checkSkipSure;

  /// No description provided for @checkUnclear.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ'**
  String get checkUnclear;

  /// No description provided for @checkPending.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kiểm được: ảnh vệ tinh chưa tới'**
  String get checkPending;

  /// No description provided for @checkUncheckable.
  ///
  /// In vi, this message translates to:
  /// **'Việc này vệ tinh không kiểm trực tiếp được'**
  String get checkUncheckable;

  /// No description provided for @eventFlooded.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy ruộng ngập nước'**
  String get eventFlooded;

  /// No description provided for @eventGreenUp.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy ruộng xanh lên'**
  String get eventGreenUp;

  /// No description provided for @eventWaterUp.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy mặt nước tăng'**
  String get eventWaterUp;

  /// No description provided for @eventWaterDown.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy mặt nước giảm'**
  String get eventWaterDown;

  /// No description provided for @eventHarvested.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy ruộng đã gặt'**
  String get eventHarvested;

  /// No description provided for @signWaterUp.
  ///
  /// In vi, this message translates to:
  /// **'mặt nước tăng'**
  String get signWaterUp;

  /// No description provided for @signWaterDown.
  ///
  /// In vi, this message translates to:
  /// **'mặt nước giảm'**
  String get signWaterDown;

  /// No description provided for @signOther.
  ///
  /// In vi, this message translates to:
  /// **'dấu hiệu trên ảnh'**
  String get signOther;

  /// No description provided for @satelliteChecks.
  ///
  /// In vi, this message translates to:
  /// **'vệ tinh kiểm: {sign}'**
  String satelliteChecks(String sign);

  /// No description provided for @taskCard.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ việc'**
  String get taskCard;

  /// No description provided for @alertCard.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ cảnh báo'**
  String get alertCard;

  /// No description provided for @diseaseCard.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ bệnh'**
  String get diseaseCard;

  /// No description provided for @taskNotToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay app không đề xuất việc này.'**
  String get taskNotToday;

  /// No description provided for @chooseHow.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách làm'**
  String get chooseHow;

  /// No description provided for @chooseHowHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn trước khi bắt đầu làm. Không phải quay lại bấm \"Đã làm\": vệ tinh tự kiểm.'**
  String get chooseHowHint;

  /// No description provided for @callExtensionNoNumber.
  ///
  /// In vi, this message translates to:
  /// **'Gọi khuyến nông · chưa có số của xã'**
  String get callExtensionNoNumber;

  /// No description provided for @whyAppWarns.
  ///
  /// In vi, this message translates to:
  /// **'Vì sao app báo'**
  String get whyAppWarns;

  /// No description provided for @diseaseForecastDays.
  ///
  /// In vi, this message translates to:
  /// **'Dự báo {days} ngày tới trời còn thuận cho bệnh'**
  String diseaseForecastDays(int days);

  /// No description provided for @diseaseBulletin.
  ///
  /// In vi, this message translates to:
  /// **'Cục Bảo vệ thực vật báo bệnh này đang có ở tỉnh mình (bản tin ngày {date})'**
  String diseaseBulletin(String date);

  /// No description provided for @diseaseSeasonOnly.
  ///
  /// In vi, this message translates to:
  /// **'Vụ này lúa hay gặp bệnh này; trời chưa thuận cho bệnh'**
  String get diseaseSeasonOnly;

  /// No description provided for @diseaseRiskTag.
  ///
  /// In vi, this message translates to:
  /// **'nguy cơ bệnh'**
  String get diseaseRiskTag;

  /// No description provided for @diseaseWhat.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh này là gì'**
  String get diseaseWhat;

  /// No description provided for @diseaseLook.
  ///
  /// In vi, this message translates to:
  /// **'Nhìn thế nào'**
  String get diseaseLook;

  /// No description provided for @diseaseNow.
  ///
  /// In vi, this message translates to:
  /// **'Nên làm ngay'**
  String get diseaseNow;

  /// No description provided for @diseaseIfSeen.
  ///
  /// In vi, this message translates to:
  /// **'Nếu đã thấy bệnh'**
  String get diseaseIfSeen;

  /// No description provided for @waitingPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chờ ảnh bệnh có giấy phép'**
  String get waitingPhoto;

  /// No description provided for @flowNoSeason.
  ///
  /// In vi, this message translates to:
  /// **'Chưa biết ngày gieo của vụ này, nên chưa vẽ được sơ đồ vụ.'**
  String get flowNoSeason;

  /// No description provided for @legendDone.
  ///
  /// In vi, this message translates to:
  /// **'đã làm'**
  String get legendDone;

  /// No description provided for @legendNow.
  ///
  /// In vi, this message translates to:
  /// **'đang ở đây'**
  String get legendNow;

  /// No description provided for @legendNext.
  ///
  /// In vi, this message translates to:
  /// **'sắp tới'**
  String get legendNext;

  /// No description provided for @legendDecision.
  ///
  /// In vi, this message translates to:
  /// **'chọn vụ tới'**
  String get legendDecision;

  /// No description provided for @stageWithSow.
  ///
  /// In vi, this message translates to:
  /// **'Gieo · {stage}'**
  String stageWithSow(String stage);

  /// No description provided for @doneOn.
  ///
  /// In vi, this message translates to:
  /// **'xong · {date}'**
  String doneOn(String date);

  /// No description provided for @expectedOn.
  ///
  /// In vi, this message translates to:
  /// **'dự kiến {date}'**
  String expectedOn(String date);

  /// No description provided for @hereNow.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG Ở ĐÂY · ngày {day}/{length}'**
  String hereNow(int day, int length);

  /// No description provided for @susceptible.
  ///
  /// In vi, this message translates to:
  /// **'dễ nhiễm: {names}'**
  String susceptible(String names);

  /// No description provided for @noOptionChosen.
  ///
  /// In vi, this message translates to:
  /// **'{date} · không chọn phương án'**
  String noOptionChosen(String date);

  /// No description provided for @chosenLine.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn: {option}'**
  String chosenLine(String option);

  /// No description provided for @decisionNode.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách làm vụ tới'**
  String get decisionNode;

  /// No description provided for @decisionChosen.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn cách {key}: {crop}'**
  String decisionChosen(String key, String crop);

  /// No description provided for @decisionOpenNow.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở · 3–4 tuần trước gặt'**
  String get decisionOpenNow;

  /// No description provided for @harvest.
  ///
  /// In vi, this message translates to:
  /// **'Gặt'**
  String get harvest;

  /// No description provided for @seeThreeWays.
  ///
  /// In vi, this message translates to:
  /// **'Xem 3 cách'**
  String get seeThreeWays;

  /// No description provided for @branchCaution.
  ///
  /// In vi, this message translates to:
  /// **'cần chuẩn bị'**
  String get branchCaution;

  /// No description provided for @branchLocked.
  ///
  /// In vi, this message translates to:
  /// **'khóa'**
  String get branchLocked;

  /// No description provided for @branchSuggested.
  ///
  /// In vi, this message translates to:
  /// **'nên đổi'**
  String get branchSuggested;

  /// No description provided for @branchRestCrop.
  ///
  /// In vi, this message translates to:
  /// **'nên nghỉ {crop}'**
  String branchRestCrop(String crop);

  /// No description provided for @minFallow.
  ///
  /// In vi, this message translates to:
  /// **'ruộng nghỉ ít nhất {days} ngày'**
  String minFallow(int days);

  /// No description provided for @branchesLegend.
  ///
  /// In vi, this message translates to:
  /// **'Nét đứt: ruộng nghỉ · liền: vụ của cây · mờ: nhánh bị khóa hoặc không chọn'**
  String get branchesLegend;

  /// No description provided for @flowFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Việc sắp tới chỉ hiện khi đã có trong dự báo. Ngày dự kiến tính từ ngày gieo vệ tinh thấy.'**
  String get flowFootnote;

  /// No description provided for @progress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ'**
  String get progress;

  /// No description provided for @slowerThanPlan.
  ///
  /// In vi, this message translates to:
  /// **'chậm hơn dự kiến'**
  String get slowerThanPlan;

  /// No description provided for @fasterThanPlan.
  ///
  /// In vi, this message translates to:
  /// **'nhanh hơn dự kiến'**
  String get fasterThanPlan;

  /// No description provided for @onPlan.
  ///
  /// In vi, this message translates to:
  /// **'đúng dự kiến'**
  String get onPlan;

  /// No description provided for @onTime.
  ///
  /// In vi, this message translates to:
  /// **'Đúng'**
  String get onTime;

  /// No description provided for @lagDays.
  ///
  /// In vi, this message translates to:
  /// **'{value} ngày'**
  String lagDays(String value);

  /// No description provided for @greenness.
  ///
  /// In vi, this message translates to:
  /// **'Độ xanh theo tuần'**
  String get greenness;

  /// No description provided for @outOf10.
  ///
  /// In vi, this message translates to:
  /// **'trên 10'**
  String get outOf10;

  /// No description provided for @rainByWeek.
  ///
  /// In vi, this message translates to:
  /// **'Mưa theo tuần'**
  String get rainByWeek;

  /// No description provided for @weekN.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {week}'**
  String weekN(int week);

  /// No description provided for @thisSeasonValue.
  ///
  /// In vi, this message translates to:
  /// **'vụ này {value}'**
  String thisSeasonValue(String value);

  /// No description provided for @salinityForecast.
  ///
  /// In vi, this message translates to:
  /// **'Mặn dự báo'**
  String get salinityForecast;

  /// No description provided for @diseaseRiskToday.
  ///
  /// In vi, this message translates to:
  /// **'Nguy cơ bệnh hôm nay'**
  String get diseaseRiskToday;

  /// No description provided for @diseaseBarHint.
  ///
  /// In vi, this message translates to:
  /// **'Thanh dài theo số ngày liền thời tiết thuận cho bệnh. Màu theo mức: xanh nước theo dõi, vàng chuẩn bị, đỏ khẩn.'**
  String get diseaseBarHint;

  /// No description provided for @tasksInSeason.
  ///
  /// In vi, this message translates to:
  /// **'Việc trong vụ'**
  String get tasksInSeason;

  /// No description provided for @tasksReported.
  ///
  /// In vi, this message translates to:
  /// **'Việc đã báo'**
  String get tasksReported;

  /// No description provided for @tasksChosen.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn cách làm'**
  String get tasksChosen;

  /// No description provided for @tasksChecked.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh đã kiểm'**
  String get tasksChecked;

  /// No description provided for @chartTapHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào biểu đồ để xem số từng tuần.'**
  String get chartTapHint;

  /// No description provided for @backToField.
  ///
  /// In vi, this message translates to:
  /// **'Về đúng thửa'**
  String get backToField;

  /// No description provided for @soilBookTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ đất của thửa'**
  String get soilBookTitle;

  /// No description provided for @soilBookIntro.
  ///
  /// In vi, this message translates to:
  /// **'App tự lập từ ảnh vệ tinh từ 2015 tới nay. Không chấm điểm sức khỏe đất, vì vệ tinh không đo được chất trong đất.'**
  String get soilBookIntro;

  /// No description provided for @riceInARow.
  ///
  /// In vi, this message translates to:
  /// **'Lúa liền nhau'**
  String get riceInARow;

  /// No description provided for @floodYears.
  ///
  /// In vi, this message translates to:
  /// **'Ngập mùa lũ'**
  String get floodYears;

  /// No description provided for @ofYears.
  ///
  /// In vi, this message translates to:
  /// **'số năm'**
  String get ofYears;

  /// No description provided for @soilLines.
  ///
  /// In vi, this message translates to:
  /// **'Từng dòng'**
  String get soilLines;

  /// No description provided for @fallowPerYear.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nghỉ mỗi năm'**
  String get fallowPerYear;

  /// No description provided for @cashCrops5y.
  ///
  /// In vi, this message translates to:
  /// **'Cây màu 5 năm'**
  String get cashCrops5y;

  /// No description provided for @strawBurning.
  ///
  /// In vi, this message translates to:
  /// **'Đốt rơm'**
  String get strawBurning;

  /// No description provided for @soilBase.
  ///
  /// In vi, this message translates to:
  /// **'Nền đất'**
  String get soilBase;

  /// No description provided for @last15Seasons.
  ///
  /// In vi, this message translates to:
  /// **'15 vụ gần nhất'**
  String get last15Seasons;

  /// No description provided for @srcIntensity.
  ///
  /// In vi, this message translates to:
  /// **'cường độ canh tác'**
  String get srcIntensity;

  /// No description provided for @srcNdviRadar.
  ///
  /// In vi, this message translates to:
  /// **'độ xanh và radar'**
  String get srcNdviRadar;

  /// No description provided for @srcSatellite.
  ///
  /// In vi, this message translates to:
  /// **'ảnh vệ tinh'**
  String get srcSatellite;

  /// No description provided for @soilRulesNote.
  ///
  /// In vi, this message translates to:
  /// **'Ngưỡng xếp 3 mức trạng thái đất chưa có nguồn [chưa xác minh].'**
  String get soilRulesNote;

  /// No description provided for @planTitle.
  ///
  /// In vi, this message translates to:
  /// **'3 cách làm'**
  String get planTitle;

  /// No description provided for @planFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa soạn được 3 cách làm. Mở lại sau.'**
  String get planFailed;

  /// No description provided for @planNotOpen.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tới mốc chọn cách làm vụ tới.'**
  String get planNotOpen;

  /// No description provided for @planRankedBy.
  ///
  /// In vi, this message translates to:
  /// **'Xếp theo ưu tiên của bạn: {priority}.'**
  String planRankedBy(String priority);

  /// No description provided for @planFromTemplate.
  ///
  /// In vi, this message translates to:
  /// **'AI chưa dùng được, đây là mẫu câu soạn sẵn'**
  String get planFromTemplate;

  /// No description provided for @optionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cách {key}: {title}'**
  String optionTitle(String key, String title);

  /// No description provided for @whyThis.
  ///
  /// In vi, this message translates to:
  /// **'Vì sao nên làm'**
  String get whyThis;

  /// No description provided for @gains.
  ///
  /// In vi, this message translates to:
  /// **'Được gì'**
  String get gains;

  /// No description provided for @soilGain.
  ///
  /// In vi, this message translates to:
  /// **'Lợi để lại cho đất'**
  String get soilGain;

  /// No description provided for @risks.
  ///
  /// In vi, this message translates to:
  /// **'Có thể gặp'**
  String get risks;

  /// No description provided for @prep.
  ///
  /// In vi, this message translates to:
  /// **'Cần chuẩn bị'**
  String get prep;

  /// No description provided for @infoGaps.
  ///
  /// In vi, this message translates to:
  /// **'App chưa biết chắc'**
  String get infoGaps;

  /// No description provided for @fallowTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng bỏ trống'**
  String get fallowTitle;

  /// No description provided for @fallowDays.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày, từ gặt {from} tới gieo {to}'**
  String fallowDays(int days, String from, String to);

  /// No description provided for @fallowDaysOnly.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày'**
  String fallowDaysOnly(int days);

  /// No description provided for @optionChosen.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn cách này'**
  String get optionChosen;

  /// No description provided for @chooseOption.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách {key}'**
  String chooseOption(String key);

  /// No description provided for @optionSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu cách {key}. Vệ tinh sẽ kiểm ngày gieo.'**
  String optionSaved(String key);

  /// No description provided for @currentPractice.
  ///
  /// In vi, this message translates to:
  /// **'cách đang làm'**
  String get currentPractice;

  /// No description provided for @harvestShort.
  ///
  /// In vi, this message translates to:
  /// **'gặt {date}'**
  String harvestShort(String date);

  /// No description provided for @sowShort.
  ///
  /// In vi, this message translates to:
  /// **'gieo {date}'**
  String sowShort(String date);

  /// No description provided for @rulesChecked.
  ///
  /// In vi, this message translates to:
  /// **'App đã tự kiểm 6/6 điều'**
  String get rulesChecked;

  /// No description provided for @rulesPassed.
  ///
  /// In vi, this message translates to:
  /// **'Đạt'**
  String get rulesPassed;

  /// No description provided for @rulesTapToSee.
  ///
  /// In vi, this message translates to:
  /// **'Lời khuyên do app tạo từ số liệu của ruộng. Bấm để xem 6 điều app tự kiểm.'**
  String get rulesTapToSee;

  /// No description provided for @rulesExplain.
  ///
  /// In vi, this message translates to:
  /// **'Lời và số do app tạo từ kho tri thức và số liệu đã tính, rồi tự kiểm 6 điều trước khi hiện ra. Không dùng AI.'**
  String get rulesExplain;

  /// No description provided for @rule1.
  ///
  /// In vi, this message translates to:
  /// **'Cây đề xuất có trong kho cây'**
  String get rule1;

  /// No description provided for @rule2.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển cây hợp lệ theo bảng chuyển đổi'**
  String get rule2;

  /// No description provided for @rule3.
  ///
  /// In vi, this message translates to:
  /// **'Ngày gieo, ngày gặt nằm trong thời vụ của cây'**
  String get rule3;

  /// No description provided for @rule4.
  ///
  /// In vi, this message translates to:
  /// **'Mọi con số khớp số liệu app đã tính'**
  String get rule4;

  /// No description provided for @rule5.
  ///
  /// In vi, this message translates to:
  /// **'Cách A là cách đang làm'**
  String get rule5;

  /// No description provided for @rule6.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi lý do gắn với một chỉ số; chữ khó có thẻ giải thích'**
  String get rule6;

  /// No description provided for @rollingPlanNote.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ vụ kế tiếp được chọn thật. Các vụ sau là tạm tính, tính lại ở mốc sau.'**
  String get rollingPlanNote;

  /// No description provided for @composing.
  ///
  /// In vi, this message translates to:
  /// **'Đang soạn 3 cách làm'**
  String get composing;

  /// No description provided for @composingHint.
  ///
  /// In vi, this message translates to:
  /// **'AI soạn từ số liệu của ruộng, code kiểm lại từng con số.'**
  String get composingHint;

  /// No description provided for @decisionNotYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tới lúc chọn cách làm vụ tới. Mốc mở khoảng {date}.'**
  String decisionNotYet(String date);

  /// No description provided for @decisionUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa biết ngày gặt của vụ này, nên chưa có mốc chọn vụ tới.'**
  String get decisionUnknown;

  /// No description provided for @prioritySafe.
  ///
  /// In vi, this message translates to:
  /// **'An toàn là chính'**
  String get prioritySafe;

  /// No description provided for @prioritySafeSub.
  ///
  /// In vi, this message translates to:
  /// **'ít rủi ro'**
  String get prioritySafeSub;

  /// No description provided for @priorityProfit.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhiều là chính'**
  String get priorityProfit;

  /// No description provided for @priorityProfitSub.
  ///
  /// In vi, this message translates to:
  /// **'chịu rủi ro hơn'**
  String get priorityProfitSub;

  /// No description provided for @setupStep.
  ///
  /// In vi, this message translates to:
  /// **'Bước {step}/{total} · {name}'**
  String setupStep(int step, int total, String name);

  /// No description provided for @setupPickName.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ruộng'**
  String get setupPickName;

  /// No description provided for @setupPickTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng tôi ở đây'**
  String get setupPickTitle;

  /// No description provided for @setupLocating.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm vị trí của điện thoại…'**
  String get setupLocating;

  /// No description provided for @setupNoLocation.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lấy được vị trí. Lia bản đồ tới ruộng nhà mình rồi chạm vào ruộng.'**
  String get setupNoLocation;

  /// No description provided for @setupTapField.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào ruộng nhà mình để hiện khung.'**
  String get setupTapField;

  /// No description provided for @setupDemoHint.
  ///
  /// In vi, this message translates to:
  /// **'Demo: bản đồ mở ở thửa mẫu Trà Cú. Chạm vào ruộng để hiện khung. Số liệu demo luôn là của thửa mẫu.'**
  String get setupDemoHint;

  /// No description provided for @demoSkipSetup.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua cài đặt (demo)'**
  String get demoSkipSetup;

  /// No description provided for @setupDragHint.
  ///
  /// In vi, this message translates to:
  /// **'Kéo các nút tròn cho khung khớp bờ ruộng. Nút ↻ để xoay. Ruộng không vuông thì bấm \"Sửa từng góc\".'**
  String get setupDragHint;

  /// No description provided for @setupNoRect.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn ruộng'**
  String get setupNoRect;

  /// No description provided for @areaLine.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng {cong} công ({ha} ha)'**
  String areaLine(String cong, String ha);

  /// No description provided for @areaTooSmall.
  ///
  /// In vi, this message translates to:
  /// **'Khung nhỏ hơn một ô ảnh vệ tinh. Xem lại đã đúng ruộng chưa.'**
  String get areaTooSmall;

  /// No description provided for @areaTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Khung lớn hơn 5 ha. Xem lại đã đúng ruộng chưa.'**
  String get areaTooLarge;

  /// No description provided for @redraw.
  ///
  /// In vi, this message translates to:
  /// **'Vẽ lại'**
  String get redraw;

  /// No description provided for @setupPickDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong, đây là ruộng nhà tôi'**
  String get setupPickDone;

  /// No description provided for @myLocation.
  ///
  /// In vi, this message translates to:
  /// **'Về vị trí của tôi'**
  String get myLocation;

  /// No description provided for @setupCropName.
  ///
  /// In vi, this message translates to:
  /// **'Cây đang trồng'**
  String get setupCropName;

  /// No description provided for @setupCropTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng đang trồng {crop}, phải không?'**
  String setupCropTitle(String crop);

  /// No description provided for @setupCropHint.
  ///
  /// In vi, this message translates to:
  /// **'Một chạm để xác nhận. Không đúng thì app ghi lại là \"nông hộ báo\".'**
  String get setupCropHint;

  /// No description provided for @setupCropGuess.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng {date}. Có vẻ đang trồng {crop}.'**
  String setupCropGuess(String date, String crop);

  /// No description provided for @setupCropGuessNoDate.
  ///
  /// In vi, this message translates to:
  /// **'Theo ảnh vệ tinh, có vẻ ruộng đang trồng {crop}.'**
  String setupCropGuessNoDate(String crop);

  /// No description provided for @setupCropYes.
  ///
  /// In vi, this message translates to:
  /// **'Đúng, ruộng {crop}'**
  String setupCropYes(String crop);

  /// No description provided for @setupCropNo.
  ///
  /// In vi, this message translates to:
  /// **'Không phải'**
  String get setupCropNo;

  /// No description provided for @setupCropUnknownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ảnh vệ tinh của ruộng'**
  String get setupCropUnknownTitle;

  /// No description provided for @setupCropUnknown.
  ///
  /// In vi, this message translates to:
  /// **'App sẽ đoán cây đang trồng khi có ảnh, rồi hỏi lại bằng một chạm.'**
  String get setupCropUnknown;

  /// No description provided for @setupPriorityName.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên'**
  String get setupPriorityName;

  /// No description provided for @setupPriorityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhà mình muốn làm theo kiểu nào?'**
  String get setupPriorityTitle;

  /// No description provided for @setupPriorityHint.
  ///
  /// In vi, this message translates to:
  /// **'App dùng để xếp 3 cách làm ở mỗi mốc chọn vụ tới.'**
  String get setupPriorityHint;

  /// No description provided for @setupHomeName.
  ///
  /// In vi, this message translates to:
  /// **'Đưa trợ lý ra màn hình chính'**
  String get setupHomeName;

  /// No description provided for @setupHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Để báo mặn về, báo việc cần làm'**
  String get setupHomeTitle;

  /// No description provided for @setupHomeHint.
  ///
  /// In vi, this message translates to:
  /// **'Không cần mở app vẫn biết việc chính: thông báo và ô trợ lý trên màn hình chính.'**
  String get setupHomeHint;

  /// No description provided for @allowNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép gửi thông báo'**
  String get allowNotifications;

  /// No description provided for @allowNotificationsSub.
  ///
  /// In vi, this message translates to:
  /// **'để báo việc mỗi sáng và báo khẩn'**
  String get allowNotificationsSub;

  /// No description provided for @pinWidget.
  ///
  /// In vi, this message translates to:
  /// **'Đưa ra màn hình chính'**
  String get pinWidget;

  /// No description provided for @pinWidgetSub.
  ///
  /// In vi, this message translates to:
  /// **'gắn ô trợ lý sau một lần bấm'**
  String get pinWidgetSub;

  /// No description provided for @setupFinish.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get setupFinish;

  /// No description provided for @setupHomeWebNote.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo và ô trợ lý trên màn hình chính có ở bản Android. Trên web, việc, cảnh báo và bệnh hiện ngay trong các tab.'**
  String get setupHomeWebNote;

  /// No description provided for @dataAsOfWeather.
  ///
  /// In vi, this message translates to:
  /// **'Số liệu thời tiết tính đến {date}'**
  String dataAsOfWeather(String date);

  /// No description provided for @settingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// No description provided for @bigText.
  ///
  /// In vi, this message translates to:
  /// **'Chữ to'**
  String get bigText;

  /// No description provided for @bigTextSub.
  ///
  /// In vi, this message translates to:
  /// **'phóng to chữ cả app'**
  String get bigTextSub;

  /// No description provided for @on.
  ///
  /// In vi, this message translates to:
  /// **'bật'**
  String get on;

  /// No description provided for @off.
  ///
  /// In vi, this message translates to:
  /// **'tắt'**
  String get off;

  /// No description provided for @pickFieldAgain.
  ///
  /// In vi, this message translates to:
  /// **'Chọn lại ruộng'**
  String get pickFieldAgain;

  /// No description provided for @waitingSoilData.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ số: {items}.'**
  String waitingSoilData(String items);

  /// No description provided for @gddByWeek.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệt tích lũy theo tuần'**
  String get gddByWeek;

  /// No description provided for @unitGdd.
  ///
  /// In vi, this message translates to:
  /// **'°C·ngày'**
  String get unitGdd;

  /// No description provided for @unitMmWeek.
  ///
  /// In vi, this message translates to:
  /// **'mm/tuần'**
  String get unitMmWeek;

  /// No description provided for @labelThisSeason.
  ///
  /// In vi, this message translates to:
  /// **'vụ này'**
  String get labelThisSeason;

  /// No description provided for @labelNormal.
  ///
  /// In vi, this message translates to:
  /// **'mọi năm'**
  String get labelNormal;

  /// No description provided for @searchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm xã, ấp, địa chỉ…'**
  String get searchHint;

  /// No description provided for @searchButton.
  ///
  /// In vi, this message translates to:
  /// **'Tìm'**
  String get searchButton;

  /// No description provided for @searchNoResult.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy. Thử gõ tên xã kèm huyện, tỉnh.'**
  String get searchNoResult;

  /// No description provided for @searchError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm được. Kiểm tra mạng rồi thử lại.'**
  String get searchError;

  /// No description provided for @editCorners.
  ///
  /// In vi, this message translates to:
  /// **'Sửa từng góc'**
  String get editCorners;

  /// No description provided for @setupPolygonHint.
  ///
  /// In vi, this message translates to:
  /// **'Kéo từng góc cho khớp bờ. Kéo dấu + ở giữa cạnh để thêm góc, giữ lâu một góc để bỏ.'**
  String get setupPolygonHint;

  /// No description provided for @noForecast.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản dự báo mới.'**
  String get noForecast;

  /// No description provided for @noSatelliteNews.
  ///
  /// In vi, this message translates to:
  /// **'Hai tuần qua vệ tinh chưa thấy gì mới trên ruộng.'**
  String get noSatelliteNews;

  /// No description provided for @pastHarvestDays.
  ///
  /// In vi, this message translates to:
  /// **'quá ngày gặt dự kiến\n{days} ngày'**
  String pastHarvestDays(int days);

  /// No description provided for @harvestInDays.
  ///
  /// In vi, this message translates to:
  /// **'còn khoảng {days} ngày\nnữa là gặt'**
  String harvestInDays(int days);

  /// No description provided for @cropRice.
  ///
  /// In vi, this message translates to:
  /// **'Lúa'**
  String get cropRice;

  /// No description provided for @cropBean.
  ///
  /// In vi, this message translates to:
  /// **'Đậu xanh'**
  String get cropBean;

  /// No description provided for @cropCorn.
  ///
  /// In vi, this message translates to:
  /// **'Bắp'**
  String get cropCorn;

  /// No description provided for @cropFallowSeason.
  ///
  /// In vi, this message translates to:
  /// **'Để trống'**
  String get cropFallowSeason;

  /// No description provided for @cropUplandSeason.
  ///
  /// In vi, this message translates to:
  /// **'Cây màu'**
  String get cropUplandSeason;

  /// No description provided for @cropUnknownSeason.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ'**
  String get cropUnknownSeason;

  /// No description provided for @seasonStripTip.
  ///
  /// In vi, this message translates to:
  /// **'{label}: {crop}'**
  String seasonStripTip(String label, String crop);

  /// No description provided for @strawBurnedLegend.
  ///
  /// In vi, this message translates to:
  /// **'Có đốt rơm'**
  String get strawBurnedLegend;

  /// No description provided for @confLegendTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chấm độ tin cậy:'**
  String get confLegendTitle;

  /// No description provided for @confLegendHigh.
  ///
  /// In vi, this message translates to:
  /// **'cao'**
  String get confLegendHigh;

  /// No description provided for @confLegendMedium.
  ///
  /// In vi, this message translates to:
  /// **'vừa'**
  String get confLegendMedium;

  /// No description provided for @confLegendLow.
  ///
  /// In vi, this message translates to:
  /// **'thấp'**
  String get confLegendLow;

  /// No description provided for @cropOther.
  ///
  /// In vi, this message translates to:
  /// **'Cây khác'**
  String get cropOther;

  /// No description provided for @setupPickCropTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng đang trồng cây gì?'**
  String get setupPickCropTitle;

  /// No description provided for @planCheckTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm cách làm đã chọn: {crop}'**
  String planCheckTitle(String crop);

  /// No description provided for @planMatchesRice.
  ///
  /// In vi, this message translates to:
  /// **'Đúng như đã chọn: ảnh vệ tinh thấy ruộng ngập nước lúc gieo.'**
  String get planMatchesRice;

  /// No description provided for @planMatchesUpland.
  ///
  /// In vi, this message translates to:
  /// **'Đúng như đã chọn: ruộng không ngập, cây đã lên.'**
  String get planMatchesUpland;

  /// No description provided for @planDiffersRice.
  ///
  /// In vi, this message translates to:
  /// **'Khác với đã chọn: ruộng không ngập mà cây đã lên, giống cây màu hơn lúa.'**
  String get planDiffersRice;

  /// No description provided for @planDiffersUpland.
  ///
  /// In vi, this message translates to:
  /// **'Khác với đã chọn: ảnh vệ tinh thấy ruộng ngập nước, giống làm lúa.'**
  String get planDiffersUpland;

  /// No description provided for @planNotSeen.
  ///
  /// In vi, this message translates to:
  /// **'Đã qua ngày gieo dự kiến {date} mà ảnh vệ tinh chưa thấy ruộng được gieo.'**
  String planNotSeen(String date);

  /// No description provided for @peerTitle.
  ///
  /// In vi, this message translates to:
  /// **'So với ruộng bên cạnh'**
  String get peerTitle;

  /// No description provided for @peerWeaker.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng mình kém xanh hơn'**
  String get peerWeaker;

  /// No description provided for @peerStronger.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng mình xanh hơn'**
  String get peerStronger;

  /// No description provided for @peerSame.
  ///
  /// In vi, this message translates to:
  /// **'Xanh ngang ruộng bên cạnh'**
  String get peerSame;

  /// No description provided for @peerGap.
  ///
  /// In vi, this message translates to:
  /// **'chênh {value} trên thang 10'**
  String peerGap(String value);

  /// No description provided for @peerShare.
  ///
  /// In vi, this message translates to:
  /// **'{pct}% ruộng quanh đây cũng trồng {crop}'**
  String peerShare(String pct, String crop);

  /// No description provided for @setupCropUplandHint.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy ruộng không ngập nước mà cây đã lên, có vẻ là cây màu. Chọn cây đang trồng. App ghi lại là \"nông hộ báo\".'**
  String get setupCropUplandHint;

  /// No description provided for @setupNotFieldTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỗ này có phải ruộng nhà mình không?'**
  String get setupNotFieldTitle;

  /// No description provided for @setupNotFieldHint.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh vệ tinh thấy chỗ đã chọn không giống ruộng trồng lúa hay cây màu. Kiểm lại khung ruộng trên bản đồ.'**
  String get setupNotFieldHint;

  /// No description provided for @setupCropFloodSince.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng {date}'**
  String setupCropFloodSince(String date);

  /// No description provided for @setupCropGreenSince.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh thấy cây xanh lên từ khoảng {date}'**
  String setupCropGreenSince(String date);

  /// No description provided for @setupSatelliteSaw.
  ///
  /// In vi, this message translates to:
  /// **'Vệ tinh: {reason}.'**
  String setupSatelliteSaw(String reason);

  /// No description provided for @setupPickCropHint.
  ///
  /// In vi, this message translates to:
  /// **'App ghi lại là \"nông hộ báo\". Bản thử này mới tính cho ruộng lúa; cây khác sẽ có sau.'**
  String get setupPickCropHint;

  /// No description provided for @setupSowTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gieo khoảng tuần nào?'**
  String get setupSowTitle;

  /// No description provided for @setupSowHint.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh vệ tinh chưa thấy rõ ngày gieo. Chọn khoảng gần đúng, app ghi là \"nông hộ báo\".'**
  String get setupSowHint;

  /// No description provided for @sowWithin2Weeks.
  ///
  /// In vi, this message translates to:
  /// **'Trong 2 tuần qua'**
  String get sowWithin2Weeks;

  /// No description provided for @sow2to4Weeks.
  ///
  /// In vi, this message translates to:
  /// **'2 tới 4 tuần trước'**
  String get sow2to4Weeks;

  /// No description provided for @sow1to2Months.
  ///
  /// In vi, this message translates to:
  /// **'1 tới 2 tháng trước'**
  String get sow1to2Months;

  /// No description provided for @sowOver2Months.
  ///
  /// In vi, this message translates to:
  /// **'Hơn 2 tháng trước'**
  String get sowOver2Months;

  /// No description provided for @sowRange.
  ///
  /// In vi, this message translates to:
  /// **'từ {from} tới {to}'**
  String sowRange(String from, String to);

  /// No description provided for @sowBefore.
  ///
  /// In vi, this message translates to:
  /// **'trước {date}'**
  String sowBefore(String date);

  /// No description provided for @sowDontRemember.
  ///
  /// In vi, this message translates to:
  /// **'Không nhớ, để vệ tinh tự tìm'**
  String get sowDontRemember;

  /// No description provided for @reportedCropLine.
  ///
  /// In vi, this message translates to:
  /// **'Cây: {crop} (nông hộ báo)'**
  String reportedCropLine(String crop);

  /// No description provided for @reportedSowLine.
  ///
  /// In vi, this message translates to:
  /// **'Gieo khoảng {date} (nông hộ báo)'**
  String reportedSowLine(String date);

  /// No description provided for @briefTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ nhận bản tin sáng'**
  String get briefTimeLabel;

  /// No description provided for @briefTimeSub.
  ///
  /// In vi, this message translates to:
  /// **'chạm để đổi giờ'**
  String get briefTimeSub;

  /// No description provided for @demoPlay.
  ///
  /// In vi, this message translates to:
  /// **'Chạy demo'**
  String get demoPlay;

  /// No description provided for @demoPause.
  ///
  /// In vi, this message translates to:
  /// **'Dừng demo'**
  String get demoPause;

  /// No description provided for @demoDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day}/{month}/{year}'**
  String demoDate(int day, int month, int year);

  /// No description provided for @demoEventDecision.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách làm vụ tới'**
  String get demoEventDecision;

  /// No description provided for @demoEventTask.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm: {names}'**
  String demoEventTask(String names);

  /// No description provided for @demoEventDisease.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh khẩn: {names}'**
  String demoEventDisease(String names);

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get ok;

  /// No description provided for @planNotReady.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ số liệu để so 3 cách làm: chưa biết ruộng đang trồng cây gì.'**
  String get planNotReady;

  /// No description provided for @planPreviewChip.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước theo số liệu tới hôm nay · mốc chọn thật từ {date}'**
  String planPreviewChip(String date);

  /// No description provided for @planPreviewChipNoDate.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước theo số liệu tới hôm nay'**
  String get planPreviewChipNoDate;

  /// No description provided for @planOfficialChip.
  ///
  /// In vi, this message translates to:
  /// **'Mốc chọn cách làm vụ tới'**
  String get planOfficialChip;

  /// No description provided for @choosePreviewLocked.
  ///
  /// In vi, this message translates to:
  /// **'Chọn được từ {date}, khi tới mốc'**
  String choosePreviewLocked(String date);

  /// No description provided for @priorityQuick.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên của bạn'**
  String get priorityQuick;

  /// No description provided for @scoreTitle.
  ///
  /// In vi, this message translates to:
  /// **'So 3 cách làm'**
  String get scoreTitle;

  /// No description provided for @scoreTotal.
  ///
  /// In vi, this message translates to:
  /// **'Hợp với ưu tiên'**
  String get scoreTotal;

  /// No description provided for @scoreWater.
  ///
  /// In vi, this message translates to:
  /// **'Nước cần cả vụ'**
  String get scoreWater;

  /// No description provided for @scoreSalt.
  ///
  /// In vi, this message translates to:
  /// **'Chịu mặn tới'**
  String get scoreSalt;

  /// No description provided for @scoreNitrogen.
  ///
  /// In vi, this message translates to:
  /// **'Đạm để lại cho đất'**
  String get scoreNitrogen;

  /// No description provided for @scoreProfit.
  ///
  /// In vi, this message translates to:
  /// **'Tiền lời'**
  String get scoreProfit;

  /// No description provided for @scoreSoil.
  ///
  /// In vi, this message translates to:
  /// **'Lợi cho đất'**
  String get scoreSoil;

  /// No description provided for @scoreBest.
  ///
  /// In vi, this message translates to:
  /// **'Hợp nhất'**
  String get scoreBest;

  /// No description provided for @balanceProfit.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhiều'**
  String get balanceProfit;

  /// No description provided for @balanceProfitSub.
  ///
  /// In vi, this message translates to:
  /// **'ưu tiên tiền lời của vụ tới'**
  String get balanceProfitSub;

  /// No description provided for @balanceSoil.
  ///
  /// In vi, this message translates to:
  /// **'Tốt cho đất'**
  String get balanceSoil;

  /// No description provided for @balanceSoilSub.
  ///
  /// In vi, this message translates to:
  /// **'ưu tiên đất khỏe cho các vụ sau'**
  String get balanceSoilSub;

  /// No description provided for @balanceAuto.
  ///
  /// In vi, this message translates to:
  /// **'Tự chỉnh theo ruộng'**
  String get balanceAuto;

  /// No description provided for @balanceAutoSub.
  ///
  /// In vi, this message translates to:
  /// **'app đọc số liệu ruộng mỗi ngày để chỉnh'**
  String get balanceAutoSub;

  /// No description provided for @weightsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn coi trọng điều gì?'**
  String get weightsTitle;

  /// No description provided for @weightsHint.
  ///
  /// In vi, this message translates to:
  /// **'Kéo thanh nào lên cao thì điều đó được tính nặng hơn khi xếp hạng các cách làm.'**
  String get weightsHint;

  /// No description provided for @weightsAutoButton.
  ///
  /// In vi, this message translates to:
  /// **'Tự chỉnh theo ruộng'**
  String get weightsAutoButton;

  /// No description provided for @weightsAutoOn.
  ///
  /// In vi, this message translates to:
  /// **'Đang tự chỉnh theo ruộng'**
  String get weightsAutoOn;

  /// No description provided for @weightsManual.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang tự chỉnh tay'**
  String get weightsManual;

  /// No description provided for @weightsAutoNothing.
  ///
  /// In vi, this message translates to:
  /// **'Ruộng chưa có dấu hiệu gì đặc biệt, giữ mức mặc định của Nông học.'**
  String get weightsAutoNothing;

  /// No description provided for @weightsRank.
  ///
  /// In vi, this message translates to:
  /// **'Hạng {rank}'**
  String weightsRank(String rank);

  /// No description provided for @weightsLevel.
  ///
  /// In vi, this message translates to:
  /// **'{level}/{max}'**
  String weightsLevel(String level, String max);

  /// No description provided for @rankingOpen.
  ///
  /// In vi, this message translates to:
  /// **'Xem xếp hạng mọi cách làm'**
  String get rankingOpen;

  /// No description provided for @rankingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xếp hạng mọi cách làm'**
  String get rankingTitle;

  /// No description provided for @rankingHint.
  ///
  /// In vi, this message translates to:
  /// **'Điểm theo 4 thanh ở trên, cao xếp trước. Cách B và C là 2 cách điểm cao nhất có đủ số. Cách lỡ lịch gieo hoặc bị khóa nằm cuối.'**
  String get rankingHint;

  /// No description provided for @rankingLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bị khóa: {reason}'**
  String rankingLocked(String reason);

  /// No description provided for @rankingWait.
  ///
  /// In vi, this message translates to:
  /// **'Lỡ lịch gieo vụ này, phải chờ tới {date}'**
  String rankingWait(String date);

  /// No description provided for @rankingMissing.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu số: {axes}'**
  String rankingMissing(String axes);

  /// No description provided for @rankingSameAsCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Cùng số với cách đang làm, chỉ khác lịch gieo'**
  String get rankingSameAsCurrent;

  /// No description provided for @rankingPlan.
  ///
  /// In vi, this message translates to:
  /// **'Cách {key}'**
  String rankingPlan(String key);

  /// No description provided for @restFromShort.
  ///
  /// In vi, this message translates to:
  /// **'nghỉ {date}'**
  String restFromShort(String date);

  /// No description provided for @restToShort.
  ///
  /// In vi, this message translates to:
  /// **'làm lại {date}'**
  String restToShort(String date);

  /// No description provided for @scoreWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ số: {axes}'**
  String scoreWaiting(String axes);

  /// No description provided for @scoreOutOf.
  ///
  /// In vi, this message translates to:
  /// **'{score}/100'**
  String scoreOutOf(String score);

  /// No description provided for @scoreNote.
  ///
  /// In vi, this message translates to:
  /// **'Điểm 0–100 do công thức của app tính theo 4 thanh ưu tiên, không phải số đo. Số của từng cây lấy từ bảng luân canh của Nông học (FAO-56, FAO-29, Sở NN Trà Vinh); tiền lời và điểm cắt vòng sâu bệnh còn chờ xác minh.'**
  String get scoreNote;

  /// No description provided for @scoreSources.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn: {sources}'**
  String scoreSources(String sources);

  /// No description provided for @srcPower.
  ///
  /// In vi, this message translates to:
  /// **'NASA POWER · ô ~50 km'**
  String get srcPower;

  /// No description provided for @srcImerg.
  ///
  /// In vi, this message translates to:
  /// **'NASA GPM IMERG · ô ~10 km'**
  String get srcImerg;

  /// No description provided for @forecastSource.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn dự báo: {source}'**
  String forecastSource(String source);

  /// No description provided for @forecastSimulated.
  ///
  /// In vi, this message translates to:
  /// **'Bản demo: dự báo mô phỏng, lấy số đo NASA POWER cộng thêm sai số; không phải bản dự báo thật đã phát hành ngày đó.'**
  String get forecastSimulated;

  /// No description provided for @srcHls.
  ///
  /// In vi, this message translates to:
  /// **'NASA HLS · 30 m, theo cụm ruộng'**
  String get srcHls;

  /// No description provided for @srcOpera.
  ///
  /// In vi, this message translates to:
  /// **'NASA OPERA radar · 30 m'**
  String get srcOpera;

  /// No description provided for @srcSmap.
  ///
  /// In vi, this message translates to:
  /// **'NASA SMAP · ô 9 km, cả vùng'**
  String get srcSmap;

  /// No description provided for @srcEcostress.
  ///
  /// In vi, this message translates to:
  /// **'NASA ECOSTRESS · 70 m'**
  String get srcEcostress;

  /// No description provided for @srcDem.
  ///
  /// In vi, this message translates to:
  /// **'NASA NASADEM · 30 m'**
  String get srcDem;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
