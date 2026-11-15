// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FieldMate';

  @override
  String get fieldName => 'My Field';

  @override
  String get statusOk => 'OK';

  @override
  String get statusWatch => 'Watch';

  @override
  String get statusAct => 'Act now';

  @override
  String get statusNoData => 'No data yet';

  @override
  String dayInSeason(int day, int length) {
    return 'day $day/$length';
  }

  @override
  String get todayTasks => 'Today\'s tasks';

  @override
  String get noTasks => 'No urgent tasks today.';

  @override
  String get chooseBeforeStart =>
      'Choose an option before starting. Satellites will verify.';

  @override
  String get chosen => 'chosen';

  @override
  String get diseaseTitle => 'Plant disease';

  @override
  String get noDiseaseRisk => 'No alarming disease risk today.';

  @override
  String diseaseDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days in a row favor the disease',
      one: '1 day in a row favors the disease',
    );
    return '$_temp0';
  }

  @override
  String get riskPrepare => 'Prepare';

  @override
  String get riskUrgent => 'Urgent';

  @override
  String normalValue(String value) {
    return 'normal $value';
  }

  @override
  String get confidenceUnknown => 'unknown';

  @override
  String confidenceLine(String level, String reason) {
    return 'Confidence $level: $reason';
  }

  @override
  String dataAsOf(String date) {
    return 'Data as of $date';
  }

  @override
  String get whatToDo => 'What to do';

  @override
  String get fieldCheckLabel => 'Check the field';

  @override
  String get noDataYet => 'Could not load data. Reopen app when online.';

  @override
  String get firstDataPending =>
      'Reading satellite imagery for your field. First run takes 1–2 hours to analyze 5-year history. You will be notified when ready.';

  @override
  String loadError(String error) {
    return 'Could not load data: $error';
  }

  @override
  String get sampleDataNote => 'Using sample data, not real measurements.';

  @override
  String notifBriefTitle(String date) {
    return 'Morning brief · $date';
  }

  @override
  String notifStatusLine(String crop, String stage, int day, int length) {
    return 'Field: $crop $stage, day $day/$length.';
  }

  @override
  String widgetSowOn(String date) {
    return 'Sown $date';
  }

  @override
  String widgetHarvestAbout(String date) {
    return 'Harvest ≈ $date';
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
    return '$season · day $day/$length';
  }

  @override
  String notifWeatherLine(int days, String rain, String tmin, String tmax) {
    return 'Weather: Next $days days ~$rain mm rain, $tmin–$tmax °C.';
  }

  @override
  String notifMore(String line, int count) {
    return '$line · +$count more';
  }

  @override
  String get notifFallowLine => 'Your field is resting between seasons.';

  @override
  String notifTaskLine(String task) {
    return 'Today: $task.';
  }

  @override
  String get notifNoTask => 'No urgent tasks today.';

  @override
  String notifDiseaseLine(String names) {
    return 'Disease: $names risk this week.';
  }

  @override
  String notifChosenLine(String option) {
    return 'Chosen: $option. Satellites keep watching.';
  }

  @override
  String notifUrgentTaskTitle(String task) {
    return 'Act now · $task';
  }

  @override
  String notifUrgentDiseaseTitle(String name) {
    return 'Act now · $name risk';
  }

  @override
  String get notifDecisionTitle => 'Time to plan next season';

  @override
  String notifDecisionBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'About $days days to harvest.',
      one: 'About 1 day to harvest.',
    );
    return '$_temp0';
  }

  @override
  String get notifDecisionAction => 'See 3 plans';

  @override
  String notifPinnedTitle(String value) {
    return 'Canal salinity forecast near field: $value ‰';
  }

  @override
  String get notifPinnedBody => 'Updated daily during saline season.';

  @override
  String get channelBrief => 'Morning brief';

  @override
  String get channelUrgent => 'Urgent alerts';

  @override
  String get channelDecision => 'Decision milestones';

  @override
  String get channelPinned => 'Saline tracking';

  @override
  String get widgetFallow => 'Field resting between seasons';

  @override
  String get widgetDecision => 'Plan next season';

  @override
  String widgetUpdatedAt(String time) {
    return 'Updated at $time';
  }

  @override
  String get widgetStale => 'Not updated yet, open app when online';

  @override
  String notifRemindTitle(String task) {
    return 'Reminder: $task';
  }

  @override
  String notifRemindBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'This task was suggested $days days ago, no satellite verification yet.',
      one: 'This task was suggested 1 day ago, no satellite verification yet.',
    );
    return '$_temp0';
  }

  @override
  String get channelRemind => 'Task reminders';

  @override
  String get tabToday => 'Today';

  @override
  String get tabFlow => 'Season map';

  @override
  String get tabStatus => 'Crop status';

  @override
  String get tabStatusShort => 'Crop';

  @override
  String get tabSoil => 'Soil ledger';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get next => 'Next';

  @override
  String get later => 'Later';

  @override
  String get today => 'Today';

  @override
  String fieldWithArea(String name, String ha) {
    return '$name · $ha ha';
  }

  @override
  String dayLabel(String date) {
    return 'day $date';
  }

  @override
  String get dayUnit => 'days';

  @override
  String mm(String value) {
    return '$value mm';
  }

  @override
  String daysN(String value) {
    String _temp0 = intl.Intl.selectLogic(
      value,
      {
        '1': '1 day',
        'other': '$value days',
      },
    );
    return '$_temp0';
  }

  @override
  String percent(String value) {
    return '$value%';
  }

  @override
  String perMille(String value) {
    return '$value ‰';
  }

  @override
  String seasonsN(String value) {
    return '$value seasons';
  }

  @override
  String get noNumber => 'No number';

  @override
  String get noNumberYet => 'No number yet. Data team is working on this.';

  @override
  String get riskWatch => 'Watch';

  @override
  String get riskLow => 'Low';

  @override
  String get confLevelHigh => 'high';

  @override
  String get confLevelMedium => 'medium';

  @override
  String get confLevelLow => 'low';

  @override
  String confShort(String level) {
    return 'confidence: $level';
  }

  @override
  String get language => 'Language';

  @override
  String get planWhy => 'Why?';

  @override
  String get tileWater => 'WATER';

  @override
  String get tileSalt => 'SALT LIMIT';

  @override
  String get tileNitrogen => 'NITROGEN';

  @override
  String get tileProfit => 'PROFIT';

  @override
  String get unitNitrogenLeft => 'kg/ha left';

  @override
  String get unitProfit => 'M VND/ha';

  @override
  String get tileNoIrrigation => 'no irrigation';

  @override
  String approxValue(String value) {
    return '~$value';
  }

  @override
  String get timelineHarvest => 'harvest';

  @override
  String timelineRest(String days) {
    String _temp0 = intl.Intl.selectLogic(
      days,
      {
        '1': 'rest 1 day',
        'other': 'rest $days days',
      },
    );
    return '$_temp0';
  }

  @override
  String optionSavedRest(String key, String date) {
    return 'Plan $key saved. Your field rests until $date.';
  }

  @override
  String get confTapHint => 'Tap the colored dot to see why';

  @override
  String seasonNamed(String name) {
    return '$name season';
  }

  @override
  String get seeTask => 'See task';

  @override
  String get sampleFieldName => 'Sample plot';

  @override
  String get howSure => 'Confidence';

  @override
  String get reason => 'Reason';

  @override
  String get why => 'WHY?';

  @override
  String get fallowNow => 'Field is resting between seasons';

  @override
  String sowOn(String date) {
    return 'sow $date';
  }

  @override
  String harvestAround(String date) {
    return 'harvest ≈ $date';
  }

  @override
  String get weatherNextDays => 'Weather in the next few days';

  @override
  String forecastIssued(String date) {
    return 'forecast issued $date';
  }

  @override
  String rainMm(String value) {
    return '$value mm';
  }

  @override
  String humidityMax(String value) {
    return 'humidity $value%';
  }

  @override
  String nightLow(String value) {
    return 'night $value°';
  }

  @override
  String tempRange(String low, String high) {
    return '$low–$high°';
  }

  @override
  String get rain10d => '10-day rain';

  @override
  String get waterDeficit7d => '7-day water deficit';

  @override
  String get hotDays35 => 'Days > 35 °C';

  @override
  String get noTasksLong =>
      'No urgent tasks today. The app will notify you in the morning brief when tasks arise.';

  @override
  String diseaseLikely(String name) {
    return '$name risk';
  }

  @override
  String diseaseWatching(String names) {
    return 'Watching: $names';
  }

  @override
  String get satelliteChecked => 'Satellite just checked';

  @override
  String checkOfTask(String task) {
    return 'Check: $task';
  }

  @override
  String dataAsOfParts(String weather, String satellite) {
    return 'Data as of: weather $weather, satellite $satellite';
  }

  @override
  String get checkDoneSure =>
      'Done (verified): satellite confirmed chosen option';

  @override
  String get checkDoneBySatellite =>
      'Done (by satellite): satellite confirmed completion';

  @override
  String get checkOtherOption =>
      'Satellite detected signs of a different option';

  @override
  String get checkNotMatched =>
      'Images acquired for required days without detection';

  @override
  String get checkSkipSure => 'Skipped, satellite saw no action taken';

  @override
  String get checkUnclear => 'Unclear';

  @override
  String get checkPending => 'Pending: satellite pass not yet arrived';

  @override
  String get checkUncheckable =>
      'This task cannot be directly checked by satellite';

  @override
  String get eventFlooded => 'Satellite: field flooded';

  @override
  String get eventGreenUp => 'Satellite: field greening up';

  @override
  String get eventWaterUp => 'Satellite: water level up';

  @override
  String get eventWaterDown => 'Satellite: water level down';

  @override
  String get eventHarvested => 'Satellite: field harvested';

  @override
  String get signWaterUp => 'water level up';

  @override
  String get signWaterDown => 'water level down';

  @override
  String get signOther => 'image pattern';

  @override
  String satelliteChecks(String sign) {
    return 'satellite check: $sign';
  }

  @override
  String get taskCard => 'Task card';

  @override
  String get alertCard => 'Alert card';

  @override
  String get diseaseCard => 'Disease card';

  @override
  String get taskNotToday => 'Not suggested for today.';

  @override
  String get chooseHow => 'Choose an option';

  @override
  String get chooseHowHint =>
      'Choose before starting. No need to tap \'Done\': satellites verify automatically.';

  @override
  String get callExtensionNoNumber =>
      'Call extension · commune number unavailable';

  @override
  String get whyAppWarns => 'Why the alert';

  @override
  String diseaseForecastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Weather favors disease for the next $days days',
      one: 'Weather favors disease for the next day',
    );
    return '$_temp0';
  }

  @override
  String diseaseBulletin(String date) {
    return 'Plant Protection Department reports this disease in your province (bulletin $date)';
  }

  @override
  String get diseaseSeasonOnly =>
      'Common disease this season; weather not favorable yet';

  @override
  String get diseaseRiskTag => 'disease risk';

  @override
  String get diseaseWhat => 'What is this disease';

  @override
  String get diseaseLook => 'What it looks like';

  @override
  String get diseaseNow => 'Do now';

  @override
  String get diseaseIfSeen => 'If you see it';

  @override
  String get waitingPhoto => 'Awaiting licensed disease photo';

  @override
  String get flowNoSeason => 'Sowing date unknown, season map cannot be drawn.';

  @override
  String get legendDone => 'done';

  @override
  String get legendNow => 'you are here';

  @override
  String get legendNext => 'upcoming';

  @override
  String get legendDecision => 'plan next season';

  @override
  String stageWithSow(String stage) {
    return 'Sown · $stage';
  }

  @override
  String doneOn(String date) {
    return 'done · $date';
  }

  @override
  String expectedOn(String date) {
    return 'expected $date';
  }

  @override
  String hereNow(int day, int length) {
    return 'YOU ARE HERE · day $day/$length';
  }

  @override
  String susceptible(String names) {
    return 'susceptible: $names';
  }

  @override
  String noOptionChosen(String date) {
    return '$date · no option chosen';
  }

  @override
  String chosenLine(String option) {
    return 'Chosen: $option';
  }

  @override
  String get decisionNode => 'Plan next season';

  @override
  String decisionChosen(String key, String crop) {
    return 'Chosen plan $key: $crop';
  }

  @override
  String get decisionOpenNow => 'Open now · 3–4 weeks before harvest';

  @override
  String get harvest => 'Harvest';

  @override
  String get seeThreeWays => 'See 3 plans';

  @override
  String get branchCaution => 'preparation needed';

  @override
  String get branchLocked => 'locked';

  @override
  String get branchSuggested => 'recommended change';

  @override
  String branchRestCrop(String crop) {
    return 'rest from $crop';
  }

  @override
  String minFallow(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'rest field for at least $days days',
      one: 'rest field for at least 1 day',
    );
    return '$_temp0';
  }

  @override
  String get branchesLegend =>
      'Dashed: fallow · Solid: crop season · Dim: locked or unselected';

  @override
  String get flowFootnote =>
      'Upcoming tasks appear when in forecast. Expected date from satellite-detected sowing.';

  @override
  String get progress => 'Progress';

  @override
  String get slowerThanPlan => 'behind schedule';

  @override
  String get fasterThanPlan => 'ahead of schedule';

  @override
  String get onPlan => 'on schedule';

  @override
  String get onTime => 'On time';

  @override
  String lagDays(String value) {
    String _temp0 = intl.Intl.selectLogic(
      value,
      {
        '1': '1 day',
        'other': '$value days',
      },
    );
    return '$_temp0';
  }

  @override
  String get greenness => 'Weekly greenness';

  @override
  String get outOf10 => 'out of 10';

  @override
  String get rainByWeek => 'Weekly rain';

  @override
  String weekN(int week) {
    return 'Week $week';
  }

  @override
  String thisSeasonValue(String value) {
    return 'this season $value';
  }

  @override
  String get salinityForecast => 'Salinity forecast';

  @override
  String get diseaseRiskToday => 'Disease risk today';

  @override
  String get diseaseBarHint =>
      'Bar length shows consecutive weather-favorable days. Blue: watch, Yellow: prepare, Red: urgent.';

  @override
  String get tasksInSeason => 'Season tasks';

  @override
  String get tasksReported => 'Suggested tasks';

  @override
  String get tasksChosen => 'Options chosen';

  @override
  String get tasksChecked => 'Satellite verified';

  @override
  String get chartTapHint => 'Tap chart to see weekly values.';

  @override
  String get backToField => 'Back to field';

  @override
  String get soilBookTitle => 'Field soil ledger';

  @override
  String get soilBookIntro =>
      'Built automatically from satellite data since 2015. No soil health score, as satellites cannot measure soil chemistry directly.';

  @override
  String get riceInARow => 'Consecutive rice seasons';

  @override
  String get floodYears => 'Flooded seasons';

  @override
  String get ofYears => 'years';

  @override
  String get soilLines => 'Breakdown';

  @override
  String get fallowPerYear => 'Fallow days per year';

  @override
  String get cashCrops5y => 'Upland crops (5 yr)';

  @override
  String get strawBurning => 'Straw burning';

  @override
  String get soilBase => 'Soil baseline';

  @override
  String get last15Seasons => 'Last 15 seasons';

  @override
  String get srcIntensity => 'cropping intensity';

  @override
  String get srcNdviRadar => 'greenness & radar';

  @override
  String get srcSatellite => 'satellite imagery';

  @override
  String get soilRulesNote =>
      'Thresholds for 3 soil status levels are pending source verification.';

  @override
  String get planTitle => '3 plans';

  @override
  String get planFailed => 'Could not compose 3 plans. Reopen later.';

  @override
  String get planNotOpen => 'Not time to plan next season yet.';

  @override
  String planRankedBy(String priority) {
    return 'Ranked by your priority: $priority.';
  }

  @override
  String get planFromTemplate => 'AI unavailable, using rule-based templates';

  @override
  String optionTitle(String key, String title) {
    return 'Plan $key: $title';
  }

  @override
  String get whyThis => 'Why this plan';

  @override
  String get gains => 'Benefits';

  @override
  String get soilGain => 'Soil benefits';

  @override
  String get risks => 'Potential risks';

  @override
  String get prep => 'Preparation';

  @override
  String get infoGaps => 'Uncertain data';

  @override
  String get fallowTitle => 'Field fallow';

  @override
  String fallowDays(int days, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days, from harvest $from to sow $to',
      one: '1 day, from harvest $from to sow $to',
    );
    return '$_temp0';
  }

  @override
  String fallowDaysOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get optionChosen => 'Plan selected';

  @override
  String chooseOption(String key) {
    return 'Choose plan $key';
  }

  @override
  String optionSaved(String key) {
    return 'Plan $key saved. Satellites will check sowing date.';
  }

  @override
  String get currentPractice => 'current practice';

  @override
  String harvestShort(String date) {
    return 'harvest $date';
  }

  @override
  String sowShort(String date) {
    return 'sow $date';
  }

  @override
  String get rulesChecked => 'App self-checked · 6/6 passed';

  @override
  String get rulesPassed => 'Passed';

  @override
  String get rulesTapToSee =>
      'Advice is built from your field data. Tap to see the 6 checks.';

  @override
  String get rulesExplain =>
      'Text and numbers are built by the app from the knowledge base and computed indices, then checked against 6 rules before display. No AI.';

  @override
  String get rule1 => 'Crop is in agronomic crop catalog';

  @override
  String get rule2 => 'Transition is valid per rotation table';

  @override
  String get rule3 => 'Sowing and harvest dates fall within crop window';

  @override
  String get rule4 => 'All numbers match computed indices';

  @override
  String get rule5 => 'Plan A is the current practice';

  @override
  String get rule6 =>
      'Every reason is tied to an index; technical terms have glossaries';

  @override
  String get rollingPlanNote =>
      'Only the next season is committed. Subsequent seasons are indicative and recalculated at the next milestone.';

  @override
  String get composing => 'Building 3 plans';

  @override
  String get composingHint =>
      'Formulated from field data, code-checked across all figures.';

  @override
  String decisionNotYet(String date) {
    return 'Not time to plan next season yet. Opens around $date.';
  }

  @override
  String get decisionUnknown =>
      'Harvest date unknown, planning milestone not yet scheduled.';

  @override
  String get prioritySafe => 'Safety first';

  @override
  String get prioritySafeSub => 'low risk';

  @override
  String get priorityProfit => 'Max profit';

  @override
  String get priorityProfitSub => 'higher risk tolerance';

  @override
  String setupStep(int step, int total, String name) {
    return 'Step $step/$total · $name';
  }

  @override
  String get setupPickName => 'Select field';

  @override
  String get setupPickTitle => 'My field is here';

  @override
  String get setupLocating => 'Locating phone…';

  @override
  String get setupNoLocation =>
      'Could not get location. Pan map to your field and tap.';

  @override
  String get setupTapField => 'Tap your field to outline boundary.';

  @override
  String get setupDemoHint =>
      'Demo: map opens at Tra Cu sample plot. Tap field to place frame. Demo data is from this plot.';

  @override
  String get demoSkipSetup => 'Skip setup (demo)';

  @override
  String get setupDragHint =>
      'Drag handles to fit field bounds. ↻ to rotate. Tap \'Edit corners\' for non-rectangular fields.';

  @override
  String get setupNoRect => 'No field selected';

  @override
  String areaLine(String cong, String ha) {
    return 'About $ha ha';
  }

  @override
  String get areaTooSmall =>
      'Frame smaller than one satellite pixel. Verify field bounds.';

  @override
  String get areaTooLarge => 'Frame larger than 5 ha. Verify field bounds.';

  @override
  String get redraw => 'Redraw';

  @override
  String get setupPickDone => 'Done, this is my field';

  @override
  String get myLocation => 'My location';

  @override
  String get setupCropName => 'Current crop';

  @override
  String setupCropTitle(String crop) {
    return 'Is this field growing $crop?';
  }

  @override
  String get setupCropHint =>
      'One tap to confirm. If incorrect, app marks as \'farmer-reported\'.';

  @override
  String setupCropGuess(String date, String crop) {
    return 'Satellite observed flooding then greening up around $date. Likely growing $crop.';
  }

  @override
  String setupCropGuessNoDate(String crop) {
    return 'According to satellite imagery, field is likely growing $crop.';
  }

  @override
  String setupCropYes(String crop) {
    return 'Yes, growing $crop';
  }

  @override
  String get setupCropNo => 'No, different crop';

  @override
  String get setupCropUnknownTitle => 'No satellite imagery yet';

  @override
  String get setupCropUnknown =>
      'App will detect current crop once imagery is processed, then confirm with one tap.';

  @override
  String get setupPriorityName => 'Priorities';

  @override
  String get setupPriorityTitle => 'What matters most to you?';

  @override
  String get setupPriorityHint =>
      'Used to rank the 3 plans at each seasonal planning milestone.';

  @override
  String get setupHomeName => 'Home screen widgets';

  @override
  String get setupHomeTitle => 'Stay informed on salinity and tasks';

  @override
  String get setupHomeHint =>
      'Check key updates without opening the app: notifications and home screen widget.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get allowNotificationsSub => 'for morning brief and urgent alerts';

  @override
  String get pinWidget => 'Add to home screen';

  @override
  String get pinWidgetSub => 'pin assistant widget with one tap';

  @override
  String get setupFinish => 'Done';

  @override
  String get setupHomeWebNote =>
      'Notifications and widgets are supported on Android. On web, tasks, alerts, and diseases appear directly in tabs.';

  @override
  String dataAsOfWeather(String date) {
    return 'Weather data as of $date';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get bigText => 'Large text';

  @override
  String get bigTextSub => 'enlarge text across entire app';

  @override
  String get on => 'on';

  @override
  String get off => 'off';

  @override
  String get pickFieldAgain => 'Select field again';

  @override
  String waitingSoilData(String items) {
    return 'Awaiting data: $items.';
  }

  @override
  String get gddByWeek => 'Weekly Growing Degree Days';

  @override
  String get unitGdd => '°C·day';

  @override
  String get unitMmWeek => 'mm/week';

  @override
  String get labelThisSeason => 'this season';

  @override
  String get labelNormal => 'normal';

  @override
  String get searchHint => 'Search commune, hamlet, address…';

  @override
  String get searchButton => 'Search';

  @override
  String get searchNoResult =>
      'Not found. Try adding district or province name.';

  @override
  String get searchError => 'Search failed. Check connection and retry.';

  @override
  String get editCorners => 'Edit corners';

  @override
  String get setupPolygonHint =>
      'Drag corners to match borders. Drag + to add a corner, hold to remove.';

  @override
  String get noForecast => 'No new forecast available.';

  @override
  String get noSatelliteNews =>
      'No new changes detected by satellite over the last 2 weeks.';

  @override
  String pastHarvestDays(int days) {
    return '$days days past expected harvest';
  }

  @override
  String harvestInDays(int days) {
    return 'about $days days to harvest';
  }

  @override
  String get cropRice => 'Rice';

  @override
  String get cropBean => 'Mung bean';

  @override
  String get cropCorn => 'Corn';

  @override
  String get cropFallowSeason => 'Fallow';

  @override
  String get cropUplandSeason => 'Upland crop';

  @override
  String get cropUnknownSeason => 'Unknown';

  @override
  String seasonStripTip(String label, String crop) {
    return '$label: $crop';
  }

  @override
  String get strawBurnedLegend => 'Straw burned';

  @override
  String get confLegendTitle => 'Confidence dot:';

  @override
  String get confLegendHigh => 'high';

  @override
  String get confLegendMedium => 'medium';

  @override
  String get confLegendLow => 'low';

  @override
  String get cropOther => 'Other crop';

  @override
  String get setupPickCropTitle => 'What crop is growing in this field?';

  @override
  String planCheckTitle(String crop) {
    return 'Verify chosen plan: $crop';
  }

  @override
  String get planMatchesRice =>
      'Matches choice: satellite saw field flooded at sowing.';

  @override
  String get planMatchesUpland =>
      'Matches choice: field unflooded, crop emerged.';

  @override
  String get planDiffersRice =>
      'Differs from choice: unflooded with crop emergence, resembles upland crop.';

  @override
  String get planDiffersUpland =>
      'Differs from choice: satellite saw field flooded, resembles rice.';

  @override
  String planNotSeen(String date) {
    return 'Past expected sowing date $date, but satellite has not detected sowing.';
  }

  @override
  String get peerTitle => 'Neighboring fields';

  @override
  String get peerWeaker => 'Less green than neighbors';

  @override
  String get peerStronger => 'Greener than neighbors';

  @override
  String get peerSame => 'Similar greenness to neighbors';

  @override
  String peerGap(String value) {
    return '$value / 10 difference';
  }

  @override
  String peerShare(String pct, String crop) {
    return '$pct% of nearby fields also grow $crop';
  }

  @override
  String get setupCropUplandHint =>
      'Satellite saw unflooded field with crop emergence, looks like upland crop. Select crop. App marks as \'farmer-reported\'.';

  @override
  String get setupNotFieldTitle => 'Is this your field?';

  @override
  String get setupNotFieldHint =>
      'Satellite imagery indicates this area does not resemble rice or upland crop fields. Verify boundary on map.';

  @override
  String setupCropFloodSince(String date) {
    return 'Satellite saw flooding and greening up since ~$date';
  }

  @override
  String setupCropGreenSince(String date) {
    return 'Satellite saw crop greening up since ~$date';
  }

  @override
  String setupSatelliteSaw(String reason) {
    return 'Satellite: $reason.';
  }

  @override
  String get setupPickCropHint =>
      'App marks as \'farmer-reported\'. Demo currently optimized for rice; other crops coming soon.';

  @override
  String get setupSowTitle => 'About when was it sown?';

  @override
  String get setupSowHint =>
      'Satellite has not confirmed sowing date yet. Select approximate range; marked as \'farmer-reported\'.';

  @override
  String get sowWithin2Weeks => 'Within last 2 weeks';

  @override
  String get sow2to4Weeks => '2 to 4 weeks ago';

  @override
  String get sow1to2Months => '1 to 2 months ago';

  @override
  String get sowOver2Months => 'More than 2 months ago';

  @override
  String sowRange(String from, String to) {
    return 'from $from to $to';
  }

  @override
  String sowBefore(String date) {
    return 'before $date';
  }

  @override
  String get sowDontRemember => 'Not sure, let satellite detect';

  @override
  String reportedCropLine(String crop) {
    return 'Crop: $crop (farmer-reported)';
  }

  @override
  String reportedSowLine(String date) {
    return 'Sown ~$date (farmer-reported)';
  }

  @override
  String get briefTimeLabel => 'Morning brief delivery time';

  @override
  String get briefTimeSub => 'tap to change time';

  @override
  String get demoPlay => 'Play demo';

  @override
  String get demoPause => 'Pause demo';

  @override
  String demoDate(int day, int month, int year) {
    return 'Date $day/$month/$year';
  }

  @override
  String get demoEventDecision => 'Plan next season';

  @override
  String demoEventTask(String names) {
    return 'Suggested task: $names';
  }

  @override
  String demoEventDisease(String names) {
    return 'Urgent disease: $names';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get planNotReady =>
      'Insufficient data to compare 3 plans: current crop unknown.';

  @override
  String planPreviewChip(String date) {
    return 'Preview based on data to date · official milestone from $date';
  }

  @override
  String get planPreviewChipNoDate => 'Preview based on data to date';

  @override
  String get planOfficialChip => 'Next season planning milestone';

  @override
  String choosePreviewLocked(String date) {
    return 'Available from $date, when milestone opens';
  }

  @override
  String get priorityQuick => 'Your priorities';

  @override
  String get scoreTitle => 'Compare 3 plans';

  @override
  String get scoreTotal => 'Fit to your priorities';

  @override
  String get scoreWater => 'Water need';

  @override
  String get scoreSalt => 'Salt tolerance';

  @override
  String get scoreNitrogen => 'NITROGEN';

  @override
  String get scoreProfit => 'Profit';

  @override
  String get scoreSoil => 'Soil benefit';

  @override
  String get scoreBest => 'Best fit';

  @override
  String get balanceProfit => 'Max profit';

  @override
  String get balanceProfitSub => 'prioritize net income next season';

  @override
  String get balanceSoil => 'Good for soil';

  @override
  String get balanceSoilSub => 'prioritize soil health for future seasons';

  @override
  String get balanceAuto => 'Auto-tune to my field';

  @override
  String get balanceAutoSub => 'app analyzes field data daily to tune weights';

  @override
  String get weightsTitle => 'What matters to you?';

  @override
  String get weightsHint =>
      'Higher slider weight gives more influence when ranking rotation options.';

  @override
  String get weightsAutoButton => 'Auto-tune to my field';

  @override
  String get weightsAutoOn => 'Tuned to your field';

  @override
  String get weightsManual => 'Manually adjusted';

  @override
  String get weightsAutoNothing =>
      'No special field anomalies detected, using agronomic baseline.';

  @override
  String weightsRank(String rank) {
    return 'Rank $rank';
  }

  @override
  String weightsLevel(String level, String max) {
    return '$level/$max';
  }

  @override
  String get rankingOpen => 'See all plans ranked';

  @override
  String get rankingTitle => 'Rank all rotation plans';

  @override
  String get rankingHint =>
      'Scored by the 4 priority sliders above, highest first. Plans B and C are the top two with sufficient data. Window-missed or locked plans appear at the bottom.';

  @override
  String rankingLocked(String reason) {
    return 'Locked: $reason';
  }

  @override
  String rankingWait(String date) {
    return 'Missed sowing window, must wait until $date';
  }

  @override
  String rankingMissing(String axes) {
    return 'Missing data: $axes';
  }

  @override
  String get rankingSameAsCurrent =>
      'Same metrics as current practice, different sowing calendar';

  @override
  String rankingPlan(String key) {
    return 'Plan $key';
  }

  @override
  String restFromShort(String date) {
    return 'rest $date';
  }

  @override
  String restToShort(String date) {
    return 'replant $date';
  }

  @override
  String scoreWaiting(String axes) {
    return 'Awaiting data: $axes';
  }

  @override
  String scoreOutOf(String score) {
    return '$score/100';
  }

  @override
  String get scoreNote =>
      '0–100 score calculated by app algorithm from the 4 priority sliders, not a direct field measurement. Values sourced from FAO-56, FAO-29, and Tra Vinh DARD rotation tables; profit and pest cycle disruption awaiting local verification.';

  @override
  String scoreSources(String sources) {
    return 'Sources: $sources';
  }

  @override
  String get srcPower => 'NASA POWER · ~50 km grid';

  @override
  String get srcImerg => 'NASA GPM IMERG · ~10 km grid';

  @override
  String forecastSource(String source) {
    return 'Forecast source: $source';
  }

  @override
  String get forecastSimulated =>
      'Demo pack: simulated forecast, based on NASA POWER observations with error perturbation; not real historical forecast bulletins.';

  @override
  String get srcHls => 'NASA HLS · crop greenness · 30 m';

  @override
  String get srcOpera => 'NASA OPERA radar · water on the field · 30 m';

  @override
  String get srcSmap => 'NASA SMAP · soil moisture · 9 km';

  @override
  String get srcEcostress => 'NASA ECOSTRESS · 70 m';

  @override
  String get srcDem => 'NASA NASADEM · 30 m';
}
