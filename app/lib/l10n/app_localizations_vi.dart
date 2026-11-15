// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'FieldMate';

  @override
  String get fieldName => 'Ruộng nhà mình';

  @override
  String get statusOk => 'Ổn';

  @override
  String get statusWatch => 'Cần để ý';

  @override
  String get statusAct => 'Làm ngay';

  @override
  String get statusNoData => 'Chưa có số liệu';

  @override
  String dayInSeason(int day, int length) {
    return 'ngày $day/$length';
  }

  @override
  String get todayTasks => 'Việc hôm nay';

  @override
  String get noTasks => 'Hôm nay chưa có việc gấp.';

  @override
  String get chooseBeforeStart =>
      'Chọn cách làm trước khi bắt đầu. Vệ tinh sẽ tự kiểm.';

  @override
  String get chosen => 'đã chọn';

  @override
  String get diseaseTitle => 'Bệnh cây';

  @override
  String get noDiseaseRisk => 'Hôm nay không có nguy cơ bệnh đáng lo.';

  @override
  String diseaseDays(int days) {
    return '$days ngày liền thời tiết thuận cho bệnh';
  }

  @override
  String get riskPrepare => 'Chuẩn bị';

  @override
  String get riskUrgent => 'Khẩn';

  @override
  String normalValue(String value) {
    return 'mọi năm $value';
  }

  @override
  String get confidenceUnknown => 'chưa rõ';

  @override
  String confidenceLine(String level, String reason) {
    return 'Độ tin cậy $level: $reason';
  }

  @override
  String dataAsOf(String date) {
    return 'Số liệu tính đến ngày $date';
  }

  @override
  String get whatToDo => 'Cần làm';

  @override
  String get fieldCheckLabel => 'Ra đồng xem';

  @override
  String get noDataYet => 'Chưa tải được số liệu. Mở lại app khi có sóng.';

  @override
  String get firstDataPending =>
      'Đang đọc ảnh vệ tinh ruộng của bạn. Lần đầu mất khoảng 1–2 giờ vì phải xem lại ảnh 5 năm. Có số liệu, app sẽ báo.';

  @override
  String loadError(String error) {
    return 'Không đọc được số liệu: $error';
  }

  @override
  String get sampleDataNote => 'Đang dùng số liệu mẫu, chưa phải số đo thật.';

  @override
  String notifBriefTitle(String date) {
    return 'Bản tin sáng $date';
  }

  @override
  String notifStatusLine(String crop, String stage, int day, int length) {
    return 'Ruộng: $crop $stage, ngày $day/$length.';
  }

  @override
  String widgetSowOn(String date) {
    return 'Gieo $date';
  }

  @override
  String widgetHarvestAbout(String date) {
    return 'Gặt ~$date';
  }

  @override
  String widgetWeatherCell(String date, String tmin, String tmax) {
    return '$date $tmin–$tmax°';
  }

  @override
  String notifWithLevel(String title, String level) {
    return '$title · $level';
  }

  @override
  String notifSubText(String season, int day, int length) {
    return '$season · ngày $day/$length';
  }

  @override
  String notifWeatherLine(int days, String rain, String tmin, String tmax) {
    return 'Trời: $days ngày tới mưa khoảng $rain mm, $tmin–$tmax °C.';
  }

  @override
  String notifMore(String line, int count) {
    return '$line · thêm $count mục';
  }

  @override
  String get notifFallowLine => 'Ruộng đang nghỉ giữa hai vụ.';

  @override
  String notifTaskLine(String task) {
    return 'Hôm nay: $task.';
  }

  @override
  String get notifNoTask => 'Hôm nay chưa có việc gấp.';

  @override
  String notifDiseaseLine(String names) {
    return 'Bệnh: dễ bị $names tuần này.';
  }

  @override
  String notifChosenLine(String option) {
    return 'Đã chọn: $option. Vệ tinh sẽ tự kiểm.';
  }

  @override
  String notifUrgentTaskTitle(String task) {
    return 'Làm ngay · $task';
  }

  @override
  String notifUrgentDiseaseTitle(String name) {
    return 'Làm ngay · Dễ bị $name';
  }

  @override
  String get notifDecisionTitle => 'Đã đến lúc chọn cách làm vụ tới';

  @override
  String notifDecisionBody(int days) {
    return 'Còn khoảng $days ngày là gặt.';
  }

  @override
  String get notifDecisionAction => 'Xem 3 cách';

  @override
  String notifPinnedTitle(String value) {
    return 'Mặn dự báo tại cống gần ruộng: $value phần ngàn';
  }

  @override
  String get notifPinnedBody => 'Cập nhật mỗi ngày trong mùa mặn.';

  @override
  String get channelBrief => 'Bản tin sáng';

  @override
  String get channelUrgent => 'Cảnh báo khẩn';

  @override
  String get channelDecision => 'Mốc quyết định';

  @override
  String get channelPinned => 'Theo dõi mùa nguy hiểm';

  @override
  String get widgetFallow => 'Ruộng nghỉ giữa vụ';

  @override
  String get widgetDecision => 'Chọn cách làm vụ tới';

  @override
  String widgetUpdatedAt(String time) {
    return 'Cập nhật lúc $time';
  }

  @override
  String get widgetStale => 'Chưa cập nhật được, mở app khi có sóng';

  @override
  String notifRemindTitle(String task) {
    return 'Nhắc lại: $task';
  }

  @override
  String notifRemindBody(int days) {
    return 'Việc này đã báo $days ngày, vệ tinh chưa thấy dấu hiệu đã làm.';
  }

  @override
  String get channelRemind => 'Nhắc lại việc';

  @override
  String get tabToday => 'Hôm nay';

  @override
  String get tabFlow => 'Sơ đồ vụ';

  @override
  String get tabStatus => 'Tình trạng cây';

  @override
  String get tabStatusShort => 'Cây';

  @override
  String get tabSoil => 'Sổ đất';

  @override
  String get back => 'Quay lại';

  @override
  String get close => 'Đóng';

  @override
  String get next => 'Tiếp';

  @override
  String get later => 'Để sau';

  @override
  String get today => 'Hôm nay';

  @override
  String fieldWithArea(String name, String ha) {
    return '$name · $ha ha';
  }

  @override
  String dayLabel(String date) {
    return 'ngày $date';
  }

  @override
  String get dayUnit => 'ngày';

  @override
  String mm(String value) {
    return '$value mm';
  }

  @override
  String daysN(String value) {
    return '$value ngày';
  }

  @override
  String percent(String value) {
    return '$value%';
  }

  @override
  String perMille(String value) {
    return '$value phần ngàn';
  }

  @override
  String seasonsN(String value) {
    return '$value vụ';
  }

  @override
  String get noNumber => 'Chưa có số';

  @override
  String get noNumberYet => 'Chưa có số. Nhóm dữ liệu đang làm phần này.';

  @override
  String get riskWatch => 'Theo dõi';

  @override
  String get riskLow => 'Thấp';

  @override
  String get confLevelHigh => 'cao';

  @override
  String get confLevelMedium => 'vừa';

  @override
  String get confLevelLow => 'thấp';

  @override
  String confShort(String level) {
    return 'tin cậy: $level';
  }

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get planWhy => 'Vì sao?';

  @override
  String get tileWater => 'NƯỚC CẢ VỤ';

  @override
  String get tileSalt => 'CHỊU MẶN TỚI';

  @override
  String get tileNitrogen => 'ĐẠM ĐỂ LẠI';

  @override
  String get tileProfit => 'TIỀN LỜI';

  @override
  String get unitNitrogenLeft => 'kg N/ha cho đất';

  @override
  String get unitProfit => 'triệu đồng/ha';

  @override
  String get tileNoIrrigation => 'không tưới';

  @override
  String approxValue(String value) {
    return '~$value';
  }

  @override
  String get timelineHarvest => 'gặt';

  @override
  String timelineRest(String days) {
    return 'nghỉ $days ngày';
  }

  @override
  String optionSavedRest(String key, String date) {
    return 'Đã lưu cách $key. Ruộng nghỉ tới $date.';
  }

  @override
  String get confTapHint => 'Chạm chấm màu để xem vì sao';

  @override
  String seasonNamed(String name) {
    return 'Vụ $name';
  }

  @override
  String get seeTask => 'Xem việc';

  @override
  String get sampleFieldName => 'Thửa mẫu';

  @override
  String get howSure => 'Độ tin cậy';

  @override
  String get reason => 'Lý do';

  @override
  String get why => 'Vì sao?';

  @override
  String get fallowNow => 'Ruộng đang nghỉ giữa hai vụ';

  @override
  String sowOn(String date) {
    return 'gieo $date';
  }

  @override
  String harvestAround(String date) {
    return 'gặt khoảng $date';
  }

  @override
  String get weatherNextDays => 'Thời tiết mấy ngày tới';

  @override
  String forecastIssued(String date) {
    return 'dự báo ra $date';
  }

  @override
  String rainMm(String value) {
    return '$value mm';
  }

  @override
  String humidityMax(String value) {
    return 'ẩm $value%';
  }

  @override
  String nightLow(String value) {
    return 'đêm $value°';
  }

  @override
  String tempRange(String low, String high) {
    return '$low–$high°';
  }

  @override
  String get rain10d => 'Mưa 10 ngày';

  @override
  String get waterDeficit7d => 'Thiếu nước 7 ngày';

  @override
  String get hotDays35 => 'Ngày nóng trên 35 °C';

  @override
  String get noTasksLong =>
      'Hôm nay chưa có việc gấp. App sẽ báo trong bản tin sáng khi có việc.';

  @override
  String diseaseLikely(String name) {
    return 'Dễ bị $name';
  }

  @override
  String diseaseWatching(String names) {
    return 'Đang theo dõi: $names';
  }

  @override
  String get satelliteChecked => 'Vệ tinh vừa kiểm';

  @override
  String checkOfTask(String task) {
    return 'Kiểm việc: $task';
  }

  @override
  String dataAsOfParts(String weather, String satellite) {
    return 'Số liệu tính đến: thời tiết $weather, ảnh vệ tinh $satellite';
  }

  @override
  String get checkDoneSure =>
      'Đã làm (chắc): vệ tinh thấy dấu hiệu đúng cách đã chọn';

  @override
  String get checkDoneBySatellite =>
      'Đã làm (theo vệ tinh): vệ tinh thấy dấu hiệu đã làm';

  @override
  String get checkOtherOption => 'Vệ tinh thấy dấu hiệu của một cách khác';

  @override
  String get checkNotMatched => 'Ảnh đã phủ đủ ngày mà chưa thấy dấu hiệu';

  @override
  String get checkSkipSure => 'Không làm, vệ tinh cũng không thấy dấu hiệu';

  @override
  String get checkUnclear => 'Chưa rõ';

  @override
  String get checkPending => 'Chưa kiểm được: ảnh vệ tinh chưa tới';

  @override
  String get checkUncheckable => 'Việc này vệ tinh không kiểm trực tiếp được';

  @override
  String get eventFlooded => 'Vệ tinh thấy ruộng ngập nước';

  @override
  String get eventGreenUp => 'Vệ tinh thấy ruộng xanh lên';

  @override
  String get eventWaterUp => 'Vệ tinh thấy mặt nước tăng';

  @override
  String get eventWaterDown => 'Vệ tinh thấy mặt nước giảm';

  @override
  String get eventHarvested => 'Vệ tinh thấy ruộng đã gặt';

  @override
  String get signWaterUp => 'mặt nước tăng';

  @override
  String get signWaterDown => 'mặt nước giảm';

  @override
  String get signOther => 'dấu hiệu trên ảnh';

  @override
  String satelliteChecks(String sign) {
    return 'vệ tinh kiểm: $sign';
  }

  @override
  String get taskCard => 'Thẻ việc';

  @override
  String get alertCard => 'Thẻ cảnh báo';

  @override
  String get diseaseCard => 'Thẻ bệnh';

  @override
  String get taskNotToday => 'Hôm nay app không đề xuất việc này.';

  @override
  String get chooseHow => 'Chọn cách làm';

  @override
  String get chooseHowHint =>
      'Chọn trước khi bắt đầu làm. Không phải quay lại bấm \"Đã làm\": vệ tinh tự kiểm.';

  @override
  String get callExtensionNoNumber => 'Gọi khuyến nông · chưa có số của xã';

  @override
  String get whyAppWarns => 'Vì sao app báo';

  @override
  String diseaseForecastDays(int days) {
    return 'Dự báo $days ngày tới trời còn thuận cho bệnh';
  }

  @override
  String diseaseBulletin(String date) {
    return 'Cục Bảo vệ thực vật báo bệnh này đang có ở tỉnh mình (bản tin ngày $date)';
  }

  @override
  String get diseaseSeasonOnly =>
      'Vụ này lúa hay gặp bệnh này; trời chưa thuận cho bệnh';

  @override
  String get diseaseRiskTag => 'nguy cơ bệnh';

  @override
  String get diseaseWhat => 'Bệnh này là gì';

  @override
  String get diseaseLook => 'Nhìn thế nào';

  @override
  String get diseaseNow => 'Nên làm ngay';

  @override
  String get diseaseIfSeen => 'Nếu đã thấy bệnh';

  @override
  String get waitingPhoto => 'Chờ ảnh bệnh có giấy phép';

  @override
  String get flowNoSeason =>
      'Chưa biết ngày gieo của vụ này, nên chưa vẽ được sơ đồ vụ.';

  @override
  String get legendDone => 'đã làm';

  @override
  String get legendNow => 'đang ở đây';

  @override
  String get legendNext => 'sắp tới';

  @override
  String get legendDecision => 'chọn vụ tới';

  @override
  String stageWithSow(String stage) {
    return 'Gieo · $stage';
  }

  @override
  String doneOn(String date) {
    return 'xong · $date';
  }

  @override
  String expectedOn(String date) {
    return 'dự kiến $date';
  }

  @override
  String hereNow(int day, int length) {
    return 'ĐANG Ở ĐÂY · ngày $day/$length';
  }

  @override
  String susceptible(String names) {
    return 'dễ nhiễm: $names';
  }

  @override
  String noOptionChosen(String date) {
    return '$date · không chọn phương án';
  }

  @override
  String chosenLine(String option) {
    return 'Đã chọn: $option';
  }

  @override
  String get decisionNode => 'Chọn cách làm vụ tới';

  @override
  String decisionChosen(String key, String crop) {
    return 'Đã chọn cách $key: $crop';
  }

  @override
  String get decisionOpenNow => 'Đang mở · 3–4 tuần trước gặt';

  @override
  String get harvest => 'Gặt';

  @override
  String get seeThreeWays => 'Xem 3 cách';

  @override
  String get branchCaution => 'cần chuẩn bị';

  @override
  String get branchLocked => 'khóa';

  @override
  String get branchSuggested => 'nên đổi';

  @override
  String branchRestCrop(String crop) {
    return 'nên nghỉ $crop';
  }

  @override
  String minFallow(int days) {
    return 'ruộng nghỉ ít nhất $days ngày';
  }

  @override
  String get branchesLegend =>
      'Nét đứt: ruộng nghỉ · liền: vụ của cây · mờ: nhánh bị khóa hoặc không chọn';

  @override
  String get flowFootnote =>
      'Việc sắp tới chỉ hiện khi đã có trong dự báo. Ngày dự kiến tính từ ngày gieo vệ tinh thấy.';

  @override
  String get progress => 'Tiến độ';

  @override
  String get slowerThanPlan => 'chậm hơn dự kiến';

  @override
  String get fasterThanPlan => 'nhanh hơn dự kiến';

  @override
  String get onPlan => 'đúng dự kiến';

  @override
  String get onTime => 'Đúng';

  @override
  String lagDays(String value) {
    return '$value ngày';
  }

  @override
  String get greenness => 'Độ xanh theo tuần';

  @override
  String get outOf10 => 'trên 10';

  @override
  String get rainByWeek => 'Mưa theo tuần';

  @override
  String weekN(int week) {
    return 'Tuần $week';
  }

  @override
  String thisSeasonValue(String value) {
    return 'vụ này $value';
  }

  @override
  String get salinityForecast => 'Mặn dự báo';

  @override
  String get diseaseRiskToday => 'Nguy cơ bệnh hôm nay';

  @override
  String get diseaseBarHint =>
      'Thanh dài theo số ngày liền thời tiết thuận cho bệnh. Màu theo mức: xanh nước theo dõi, vàng chuẩn bị, đỏ khẩn.';

  @override
  String get tasksInSeason => 'Việc trong vụ';

  @override
  String get tasksReported => 'Việc đã báo';

  @override
  String get tasksChosen => 'Đã chọn cách làm';

  @override
  String get tasksChecked => 'Vệ tinh đã kiểm';

  @override
  String get chartTapHint => 'Chạm vào biểu đồ để xem số từng tuần.';

  @override
  String get backToField => 'Về đúng thửa';

  @override
  String get soilBookTitle => 'Sổ đất của thửa';

  @override
  String get soilBookIntro =>
      'App tự lập từ ảnh vệ tinh từ 2015 tới nay. Không chấm điểm sức khỏe đất, vì vệ tinh không đo được chất trong đất.';

  @override
  String get riceInARow => 'Lúa liền nhau';

  @override
  String get floodYears => 'Ngập mùa lũ';

  @override
  String get ofYears => 'số năm';

  @override
  String get soilLines => 'Từng dòng';

  @override
  String get fallowPerYear => 'Ngày nghỉ mỗi năm';

  @override
  String get cashCrops5y => 'Cây màu 5 năm';

  @override
  String get strawBurning => 'Đốt rơm';

  @override
  String get soilBase => 'Nền đất';

  @override
  String get last15Seasons => '15 vụ gần nhất';

  @override
  String get srcIntensity => 'cường độ canh tác';

  @override
  String get srcNdviRadar => 'độ xanh và radar';

  @override
  String get srcSatellite => 'ảnh vệ tinh';

  @override
  String get soilRulesNote =>
      'Ngưỡng xếp 3 mức trạng thái đất chưa có nguồn [chưa xác minh].';

  @override
  String get planTitle => '3 cách làm';

  @override
  String get planFailed => 'Chưa soạn được 3 cách làm. Mở lại sau.';

  @override
  String get planNotOpen => 'Chưa tới mốc chọn cách làm vụ tới.';

  @override
  String planRankedBy(String priority) {
    return 'Xếp theo ưu tiên của bạn: $priority.';
  }

  @override
  String get planFromTemplate => 'AI chưa dùng được, đây là mẫu câu soạn sẵn';

  @override
  String optionTitle(String key, String title) {
    return 'Cách $key: $title';
  }

  @override
  String get whyThis => 'Vì sao nên làm';

  @override
  String get gains => 'Được gì';

  @override
  String get soilGain => 'Lợi để lại cho đất';

  @override
  String get risks => 'Có thể gặp';

  @override
  String get prep => 'Cần chuẩn bị';

  @override
  String get infoGaps => 'App chưa biết chắc';

  @override
  String get fallowTitle => 'Ruộng bỏ trống';

  @override
  String fallowDays(int days, String from, String to) {
    return '$days ngày, từ gặt $from tới gieo $to';
  }

  @override
  String fallowDaysOnly(int days) {
    return '$days ngày';
  }

  @override
  String get optionChosen => 'Đã chọn cách này';

  @override
  String chooseOption(String key) {
    return 'Chọn cách $key';
  }

  @override
  String optionSaved(String key) {
    return 'Đã lưu cách $key. Vệ tinh sẽ kiểm ngày gieo.';
  }

  @override
  String get currentPractice => 'cách đang làm';

  @override
  String harvestShort(String date) {
    return 'gặt $date';
  }

  @override
  String sowShort(String date) {
    return 'gieo $date';
  }

  @override
  String get rulesChecked => 'App đã tự kiểm 6/6 điều';

  @override
  String get rulesPassed => 'Đạt';

  @override
  String get rulesTapToSee =>
      'Lời khuyên do app tạo từ số liệu của ruộng. Bấm để xem 6 điều app tự kiểm.';

  @override
  String get rulesExplain =>
      'Lời và số do app tạo từ kho tri thức và số liệu đã tính, rồi tự kiểm 6 điều trước khi hiện ra. Không dùng AI.';

  @override
  String get rule1 => 'Cây đề xuất có trong kho cây';

  @override
  String get rule2 => 'Chuyển cây hợp lệ theo bảng chuyển đổi';

  @override
  String get rule3 => 'Ngày gieo, ngày gặt nằm trong thời vụ của cây';

  @override
  String get rule4 => 'Mọi con số khớp số liệu app đã tính';

  @override
  String get rule5 => 'Cách A là cách đang làm';

  @override
  String get rule6 => 'Mỗi lý do gắn với một chỉ số; chữ khó có thẻ giải thích';

  @override
  String get rollingPlanNote =>
      'Chỉ vụ kế tiếp được chọn thật. Các vụ sau là tạm tính, tính lại ở mốc sau.';

  @override
  String get composing => 'Đang soạn 3 cách làm';

  @override
  String get composingHint =>
      'AI soạn từ số liệu của ruộng, code kiểm lại từng con số.';

  @override
  String decisionNotYet(String date) {
    return 'Chưa tới lúc chọn cách làm vụ tới. Mốc mở khoảng $date.';
  }

  @override
  String get decisionUnknown =>
      'Chưa biết ngày gặt của vụ này, nên chưa có mốc chọn vụ tới.';

  @override
  String get prioritySafe => 'An toàn là chính';

  @override
  String get prioritySafeSub => 'ít rủi ro';

  @override
  String get priorityProfit => 'Lời nhiều là chính';

  @override
  String get priorityProfitSub => 'chịu rủi ro hơn';

  @override
  String setupStep(int step, int total, String name) {
    return 'Bước $step/$total · $name';
  }

  @override
  String get setupPickName => 'Chọn ruộng';

  @override
  String get setupPickTitle => 'Ruộng tôi ở đây';

  @override
  String get setupLocating => 'Đang tìm vị trí của điện thoại…';

  @override
  String get setupNoLocation =>
      'Chưa lấy được vị trí. Lia bản đồ tới ruộng nhà mình rồi chạm vào ruộng.';

  @override
  String get setupTapField => 'Chạm vào ruộng nhà mình để hiện khung.';

  @override
  String get setupDemoHint =>
      'Demo: bản đồ mở ở thửa mẫu Trà Cú. Chạm vào ruộng để hiện khung. Số liệu demo luôn là của thửa mẫu.';

  @override
  String get demoSkipSetup => 'Bỏ qua cài đặt (demo)';

  @override
  String get setupDragHint =>
      'Kéo các nút tròn cho khung khớp bờ ruộng. Nút ↻ để xoay. Ruộng không vuông thì bấm \"Sửa từng góc\".';

  @override
  String get setupNoRect => 'Chưa chọn ruộng';

  @override
  String areaLine(String cong, String ha) {
    return 'Khoảng $cong công ($ha ha)';
  }

  @override
  String get areaTooSmall =>
      'Khung nhỏ hơn một ô ảnh vệ tinh. Xem lại đã đúng ruộng chưa.';

  @override
  String get areaTooLarge => 'Khung lớn hơn 5 ha. Xem lại đã đúng ruộng chưa.';

  @override
  String get redraw => 'Vẽ lại';

  @override
  String get setupPickDone => 'Xong, đây là ruộng nhà tôi';

  @override
  String get myLocation => 'Về vị trí của tôi';

  @override
  String get setupCropName => 'Cây đang trồng';

  @override
  String setupCropTitle(String crop) {
    return 'Ruộng đang trồng $crop, phải không?';
  }

  @override
  String get setupCropHint =>
      'Một chạm để xác nhận. Không đúng thì app ghi lại là \"nông hộ báo\".';

  @override
  String setupCropGuess(String date, String crop) {
    return 'Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng $date. Có vẻ đang trồng $crop.';
  }

  @override
  String setupCropGuessNoDate(String crop) {
    return 'Theo ảnh vệ tinh, có vẻ ruộng đang trồng $crop.';
  }

  @override
  String setupCropYes(String crop) {
    return 'Đúng, ruộng $crop';
  }

  @override
  String get setupCropNo => 'Không phải';

  @override
  String get setupCropUnknownTitle => 'Chưa có ảnh vệ tinh của ruộng';

  @override
  String get setupCropUnknown =>
      'App sẽ đoán cây đang trồng khi có ảnh, rồi hỏi lại bằng một chạm.';

  @override
  String get setupPriorityName => 'Ưu tiên';

  @override
  String get setupPriorityTitle => 'Nhà mình muốn làm theo kiểu nào?';

  @override
  String get setupPriorityHint =>
      'App dùng để xếp 3 cách làm ở mỗi mốc chọn vụ tới.';

  @override
  String get setupHomeName => 'Đưa trợ lý ra màn hình chính';

  @override
  String get setupHomeTitle => 'Để báo mặn về, báo việc cần làm';

  @override
  String get setupHomeHint =>
      'Không cần mở app vẫn biết việc chính: thông báo và ô trợ lý trên màn hình chính.';

  @override
  String get allowNotifications => 'Cho phép gửi thông báo';

  @override
  String get allowNotificationsSub => 'để báo việc mỗi sáng và báo khẩn';

  @override
  String get pinWidget => 'Đưa ra màn hình chính';

  @override
  String get pinWidgetSub => 'gắn ô trợ lý sau một lần bấm';

  @override
  String get setupFinish => 'Xong';

  @override
  String get setupHomeWebNote =>
      'Thông báo và ô trợ lý trên màn hình chính có ở bản Android. Trên web, việc, cảnh báo và bệnh hiện ngay trong các tab.';

  @override
  String dataAsOfWeather(String date) {
    return 'Số liệu thời tiết tính đến $date';
  }

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get bigText => 'Chữ to';

  @override
  String get bigTextSub => 'phóng to chữ cả app';

  @override
  String get on => 'bật';

  @override
  String get off => 'tắt';

  @override
  String get pickFieldAgain => 'Chọn lại ruộng';

  @override
  String waitingSoilData(String items) {
    return 'Đang chờ số: $items.';
  }

  @override
  String get gddByWeek => 'Nhiệt tích lũy theo tuần';

  @override
  String get unitGdd => '°C·ngày';

  @override
  String get unitMmWeek => 'mm/tuần';

  @override
  String get labelThisSeason => 'vụ này';

  @override
  String get labelNormal => 'mọi năm';

  @override
  String get searchHint => 'Tìm xã, ấp, địa chỉ…';

  @override
  String get searchButton => 'Tìm';

  @override
  String get searchNoResult => 'Không tìm thấy. Thử gõ tên xã kèm huyện, tỉnh.';

  @override
  String get searchError => 'Chưa tìm được. Kiểm tra mạng rồi thử lại.';

  @override
  String get editCorners => 'Sửa từng góc';

  @override
  String get setupPolygonHint =>
      'Kéo từng góc cho khớp bờ. Kéo dấu + ở giữa cạnh để thêm góc, giữ lâu một góc để bỏ.';

  @override
  String get noForecast => 'Chưa có bản dự báo mới.';

  @override
  String get noSatelliteNews =>
      'Hai tuần qua vệ tinh chưa thấy gì mới trên ruộng.';

  @override
  String pastHarvestDays(int days) {
    return 'quá ngày gặt dự kiến\n$days ngày';
  }

  @override
  String harvestInDays(int days) {
    return 'còn khoảng $days ngày\nnữa là gặt';
  }

  @override
  String get cropRice => 'Lúa';

  @override
  String get cropBean => 'Đậu xanh';

  @override
  String get cropCorn => 'Bắp';

  @override
  String get cropFallowSeason => 'Để trống';

  @override
  String get cropUplandSeason => 'Cây màu';

  @override
  String get cropUnknownSeason => 'Chưa rõ';

  @override
  String seasonStripTip(String label, String crop) {
    return '$label: $crop';
  }

  @override
  String get strawBurnedLegend => 'Có đốt rơm';

  @override
  String get confLegendTitle => 'Chấm độ tin cậy:';

  @override
  String get confLegendHigh => 'cao';

  @override
  String get confLegendMedium => 'vừa';

  @override
  String get confLegendLow => 'thấp';

  @override
  String get cropOther => 'Cây khác';

  @override
  String get setupPickCropTitle => 'Ruộng đang trồng cây gì?';

  @override
  String planCheckTitle(String crop) {
    return 'Kiểm cách làm đã chọn: $crop';
  }

  @override
  String get planMatchesRice =>
      'Đúng như đã chọn: ảnh vệ tinh thấy ruộng ngập nước lúc gieo.';

  @override
  String get planMatchesUpland =>
      'Đúng như đã chọn: ruộng không ngập, cây đã lên.';

  @override
  String get planDiffersRice =>
      'Khác với đã chọn: ruộng không ngập mà cây đã lên, giống cây màu hơn lúa.';

  @override
  String get planDiffersUpland =>
      'Khác với đã chọn: ảnh vệ tinh thấy ruộng ngập nước, giống làm lúa.';

  @override
  String planNotSeen(String date) {
    return 'Đã qua ngày gieo dự kiến $date mà ảnh vệ tinh chưa thấy ruộng được gieo.';
  }

  @override
  String get peerTitle => 'So với ruộng bên cạnh';

  @override
  String get peerWeaker => 'Ruộng mình kém xanh hơn';

  @override
  String get peerStronger => 'Ruộng mình xanh hơn';

  @override
  String get peerSame => 'Xanh ngang ruộng bên cạnh';

  @override
  String peerGap(String value) {
    return 'chênh $value trên thang 10';
  }

  @override
  String peerShare(String pct, String crop) {
    return '$pct% ruộng quanh đây cũng trồng $crop';
  }

  @override
  String get setupCropUplandHint =>
      'Vệ tinh thấy ruộng không ngập nước mà cây đã lên, có vẻ là cây màu. Chọn cây đang trồng. App ghi lại là \"nông hộ báo\".';

  @override
  String get setupNotFieldTitle => 'Chỗ này có phải ruộng nhà mình không?';

  @override
  String get setupNotFieldHint =>
      'Ảnh vệ tinh thấy chỗ đã chọn không giống ruộng trồng lúa hay cây màu. Kiểm lại khung ruộng trên bản đồ.';

  @override
  String setupCropFloodSince(String date) {
    return 'Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng $date';
  }

  @override
  String setupCropGreenSince(String date) {
    return 'Vệ tinh thấy cây xanh lên từ khoảng $date';
  }

  @override
  String setupSatelliteSaw(String reason) {
    return 'Vệ tinh: $reason.';
  }

  @override
  String get setupPickCropHint =>
      'App ghi lại là \"nông hộ báo\". Bản thử này mới tính cho ruộng lúa; cây khác sẽ có sau.';

  @override
  String get setupSowTitle => 'Gieo khoảng tuần nào?';

  @override
  String get setupSowHint =>
      'Ảnh vệ tinh chưa thấy rõ ngày gieo. Chọn khoảng gần đúng, app ghi là \"nông hộ báo\".';

  @override
  String get sowWithin2Weeks => 'Trong 2 tuần qua';

  @override
  String get sow2to4Weeks => '2 tới 4 tuần trước';

  @override
  String get sow1to2Months => '1 tới 2 tháng trước';

  @override
  String get sowOver2Months => 'Hơn 2 tháng trước';

  @override
  String sowRange(String from, String to) {
    return 'từ $from tới $to';
  }

  @override
  String sowBefore(String date) {
    return 'trước $date';
  }

  @override
  String get sowDontRemember => 'Không nhớ, để vệ tinh tự tìm';

  @override
  String reportedCropLine(String crop) {
    return 'Cây: $crop (nông hộ báo)';
  }

  @override
  String reportedSowLine(String date) {
    return 'Gieo khoảng $date (nông hộ báo)';
  }

  @override
  String get briefTimeLabel => 'Giờ nhận bản tin sáng';

  @override
  String get briefTimeSub => 'chạm để đổi giờ';

  @override
  String get demoPlay => 'Chạy demo';

  @override
  String get demoPause => 'Dừng demo';

  @override
  String demoDate(int day, int month, int year) {
    return 'Ngày $day/$month/$year';
  }

  @override
  String get demoEventDecision => 'Chọn cách làm vụ tới';

  @override
  String demoEventTask(String names) {
    return 'Việc cần làm: $names';
  }

  @override
  String demoEventDisease(String names) {
    return 'Bệnh khẩn: $names';
  }

  @override
  String get cancel => 'Bỏ qua';

  @override
  String get ok => 'Xong';

  @override
  String get planNotReady =>
      'Chưa đủ số liệu để so 3 cách làm: chưa biết ruộng đang trồng cây gì.';

  @override
  String planPreviewChip(String date) {
    return 'Xem trước theo số liệu tới hôm nay · mốc chọn thật từ $date';
  }

  @override
  String get planPreviewChipNoDate => 'Xem trước theo số liệu tới hôm nay';

  @override
  String get planOfficialChip => 'Mốc chọn cách làm vụ tới';

  @override
  String choosePreviewLocked(String date) {
    return 'Chọn được từ $date, khi tới mốc';
  }

  @override
  String get priorityQuick => 'Ưu tiên của bạn';

  @override
  String get scoreTitle => 'So 3 cách làm';

  @override
  String get scoreTotal => 'Hợp với ưu tiên';

  @override
  String get scoreWater => 'Nước cần cả vụ';

  @override
  String get scoreSalt => 'Chịu mặn tới';

  @override
  String get scoreNitrogen => 'Đạm để lại cho đất';

  @override
  String get scoreProfit => 'Tiền lời';

  @override
  String get scoreSoil => 'Lợi cho đất';

  @override
  String get scoreBest => 'Hợp nhất';

  @override
  String get balanceProfit => 'Lời nhiều';

  @override
  String get balanceProfitSub => 'ưu tiên tiền lời của vụ tới';

  @override
  String get balanceSoil => 'Tốt cho đất';

  @override
  String get balanceSoilSub => 'ưu tiên đất khỏe cho các vụ sau';

  @override
  String get balanceAuto => 'Tự chỉnh theo ruộng';

  @override
  String get balanceAutoSub => 'app đọc số liệu ruộng mỗi ngày để chỉnh';

  @override
  String get weightsTitle => 'Bạn coi trọng điều gì?';

  @override
  String get weightsHint =>
      'Kéo thanh nào lên cao thì điều đó được tính nặng hơn khi xếp hạng các cách làm.';

  @override
  String get weightsAutoButton => 'Tự chỉnh theo ruộng';

  @override
  String get weightsAutoOn => 'Đang tự chỉnh theo ruộng';

  @override
  String get weightsManual => 'Bạn đang tự chỉnh tay';

  @override
  String get weightsAutoNothing =>
      'Ruộng chưa có dấu hiệu gì đặc biệt, giữ mức mặc định của Nông học.';

  @override
  String weightsRank(String rank) {
    return 'Hạng $rank';
  }

  @override
  String weightsLevel(String level, String max) {
    return '$level/$max';
  }

  @override
  String get rankingOpen => 'Xem xếp hạng mọi cách làm';

  @override
  String get rankingTitle => 'Xếp hạng mọi cách làm';

  @override
  String get rankingHint =>
      'Điểm theo 4 thanh ở trên, cao xếp trước. Cách B và C là 2 cách điểm cao nhất có đủ số. Cách lỡ lịch gieo hoặc bị khóa nằm cuối.';

  @override
  String rankingLocked(String reason) {
    return 'Bị khóa: $reason';
  }

  @override
  String rankingWait(String date) {
    return 'Lỡ lịch gieo vụ này, phải chờ tới $date';
  }

  @override
  String rankingMissing(String axes) {
    return 'Thiếu số: $axes';
  }

  @override
  String get rankingSameAsCurrent =>
      'Cùng số với cách đang làm, chỉ khác lịch gieo';

  @override
  String rankingPlan(String key) {
    return 'Cách $key';
  }

  @override
  String restFromShort(String date) {
    return 'nghỉ $date';
  }

  @override
  String restToShort(String date) {
    return 'làm lại $date';
  }

  @override
  String scoreWaiting(String axes) {
    return 'Đang chờ số: $axes';
  }

  @override
  String scoreOutOf(String score) {
    return '$score/100';
  }

  @override
  String get scoreNote =>
      'Điểm 0–100 do công thức của app tính theo 4 thanh ưu tiên, không phải số đo. Số của từng cây lấy từ bảng luân canh của Nông học (FAO-56, FAO-29, Sở NN Trà Vinh); tiền lời và điểm cắt vòng sâu bệnh còn chờ xác minh.';

  @override
  String scoreSources(String sources) {
    return 'Nguồn: $sources';
  }

  @override
  String get srcPower => 'NASA POWER · ô ~50 km';

  @override
  String get srcImerg => 'NASA GPM IMERG · ô ~10 km';

  @override
  String forecastSource(String source) {
    return 'Nguồn dự báo: $source';
  }

  @override
  String get forecastSimulated =>
      'Bản demo: dự báo mô phỏng, lấy số đo NASA POWER cộng thêm sai số; không phải bản dự báo thật đã phát hành ngày đó.';

  @override
  String get srcHls => 'NASA HLS · 30 m, theo cụm ruộng';

  @override
  String get srcOpera => 'NASA OPERA radar · 30 m';

  @override
  String get srcSmap => 'NASA SMAP · ô 9 km, cả vùng';

  @override
  String get srcEcostress => 'NASA ECOSTRESS · 70 m';

  @override
  String get srcDem => 'NASA NASADEM · 30 m';
}
