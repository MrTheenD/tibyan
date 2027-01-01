import 'dart:async';

import 'package:flutter/widgets.dart' show Offset;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../crash/crash_reporting.dart';
import '../theme/app_theme.dart';
import '../theme/interface_style.dart';
import '../theme/theme_registry.dart';
import '../../features/home/whats_new_seen.dart'
    show markWhatsNewSeen, whatsNewSeenKey;
import '../../features/khatma/domain/khatmah.dart' show CountingMode;
import 'app_settings.dart';

/// Overridden in `main()` once assets and preferences are loaded.
final themeRegistryProvider = Provider<ThemeRegistry>(
  (ref) => throw UnimplementedError('themeRegistryProvider not overridden'),
);

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// The local calendar day of [t], as stored for the once-a-day splash.
String splashDayOf(DateTime t) {
  final l = t.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${l.year}-${two(l.month)}-${two(l.day)}';
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  static const _kStyle = 'settings.style';
  static const _kMode = 'settings.mode';
  static const _kUiFont = 'settings.uiFont';
  static const _kLanguage = 'settings.language';
  static const _kCrash = CrashReporting.optInKey;
  static const _kOnboarding = 'settings.onboardingDone';
  static const _kEdition = 'settings.edition';
  static const _kKeepOn = 'settings.keepScreenOn';
  static const _kMarkerStyle = 'settings.markerStyle';
  static const _kMarkerTint = 'settings.markerTint';
  static const _kDivine = 'settings.highlightDivineNames';
  static const _kTafsirFont = 'settings.tafsirFont';
  static const _kTafsirScale = 'settings.tafsirFontScale';
  static const _kHiddenCommentaries = 'settings.hiddenCommentaries';
  static const _kShownCommentaries = 'settings.shownCommentaries';
  static const _kHiddenBookTafsirs = 'settings.hiddenBookTafsirs';
  static const _kEnglishTafsirVisibility = 'settings.englishTafsirVisibility';
  static const _kKashida = 'settings.tafsirKashida';
  static const _kTafsirChoice = 'settings.tafsirChoice';
  static const _kTafsirCompare = 'settings.tafsirCompare';
  static const _kReciter = 'settings.reciterId';
  static const _kFollow = 'settings.followRecitation';
  static const _kTouchReading = 'settings.touchReading';
  static const _kVersePause = 'settings.versePause';
  static const _kTapJumpWord = 'settings.tapJumpFromWord';
  static const _kRepeat = 'settings.repeat';
  static const _kRepeatSilence = 'settings.repeatSilence';
  static const _kVerseRepeat = 'settings.verseRepeat';
  static const _kRepeatCumulative = 'settings.repeatCumulative';
  static const _kPlaybackSpeed = 'settings.playbackSpeed';
  static const _kUnderVerse = 'settings.underVerse';
  static const _kSplitTranslation = 'settings.splitTranslation';
  static const _kTwoPageSpread = 'settings.twoPageSpread';
  static const _kZoomControls = 'settings.zoomControls';
  static const _kLandscapeFit = 'settings.landscapeFit';
  static const _kOneVerseAuto = 'settings.oneVerseAutoSeconds';
  static const _kElderly = 'settings.elderlyMode';
  static const _kReduceMotion = 'settings.forceReduceMotion';
  static const _kSplashDay = 'settings.splashShownDay';
  static const _kAnnounceVerse = 'settings.announceVerseNumber';
  static const _kWeeklyReminder = 'settings.weeklyReminder';
  static const _kKahfReminder = 'settings.kahfReminder';
  static const _kWeeklyDay = 'settings.weeklyReminderWeekday';
  static const _kWeeklyMinutes = 'settings.weeklyReminderMinutes';
  static const _kTajweed = 'settings.tajweedColors';
  static const _kTajweedHues = 'settings.tajweedHues';
  static const _kFocus = 'settings.focusMode';
  static const _kFocusTools = 'settings.focusTools';
  static const _kFocusToolsShown = 'settings.focusToolsShown';
  static const _kFocusSystemBars = 'settings.focusSystemBars';
  static const _kAutoScrollSpeed = 'settings.autoScrollSpeed';
  static const _kPageFill = 'settings.pageFill';
  static const _kPageTurn = 'settings.pageTurn';
  static const _kDefaultsRev = 'settings.defaultsRev';

  /// Bumped whenever a default changes. Readers who installed before it
  /// keep what they have been reading with: the old default is written down
  /// for them once, so only new installs get the new one. A choice already
  /// stored is never touched.
  static const _defaultsRev = 1;

  /// The defaults before [_defaultsRev] 1: the page turned with a fold,
  /// inside the «تبيان» (zakhrafa) ornamented frame.
  static const _oldDefaults = {_kPageTurn: 'fold', _kStyle: 'zakhrafa'};
  static const _kPlayerStyle = 'settings.playerStyle';
  static const _kPlayerIdleOpacity = 'settings.playerIdleOpacity';
  static const _kPlayerX = 'settings.playerX';
  static const _kPlayerY = 'settings.playerY';
  static const _kSajdahTimer = 'settings.sajdahTimer';
  static const _kSajdahSeconds = 'settings.sajdahSeconds';
  static const _kDayStartHour = 'settings.khatma.dayStartHour';
  static const _kReadingSpeed = 'settings.khatma.readingSpeed';
  static const _kCountListening = 'settings.khatma.countListening';
  static const _kWirdIndicator = 'settings.khatma.showWirdIndicator';
  static const _kCountingMode = 'settings.khatma.countingMode';
  static const _kInterfaceStyle = 'settings.interfaceStyle';
  static const _kFasilStyle = 'settings.fasilStyle';
  static const _kFasilPlace = 'settings.fasilPlace';
  static const _kFasilMaterial = 'settings.fasilMaterial';
  static const _kFasilTassel = 'settings.fasilTassel';
  static const _kCellularDownloads = 'settings.cellularDownloads';
  static const _kHomeSuggestions = 'settings.home.suggestions';
  static const _kHomePlans = 'settings.home.plans';
  static const _kHomeWird = 'settings.home.wird';
  static const _kHomeHifz = 'settings.home.hifz';
  static const _kHomeNextPrayer = 'settings.home.nextPrayer';
  static const _kHomePrayed = 'settings.home.prayed';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    _keepOldDefaults();
    final registry = ref.read(themeRegistryProvider);
    final storedStyle = _prefs.getString(_kStyle);
    final styleIds = registry.styles.map((s) => s.id).toSet();
    final styleId = storedStyle != null && styleIds.contains(storedStyle)
        ? storedStyle
        : registry.defaultStyleId;
    return AppSettings(
      styleId: styleId,
      mode:
          _enumByName(ModeSetting.values, _prefs.getString(_kMode)) ??
          ModeSetting.light,
      uiFont:
          _enumByName(UiFont.values, _prefs.getString(_kUiFont)) ??
          UiFont.changa,
      language:
          _enumByName(LanguageSetting.values, _prefs.getString(_kLanguage)) ??
          // Arabic unless the reader chooses otherwise, whatever the device.
          LanguageSetting.ar,
      crashReportsOptIn: _prefs.getBool(_kCrash) ?? false,
      // A reader from before the flag was kept has seen a «what's new»:
      // never walk them through the first run again.
      onboardingDone:
          _prefs.getBool(_kOnboarding) ?? _prefs.containsKey(whatsNewSeenKey),
      edition:
          _enumByName(MushafEdition.values, _prefs.getString(_kEdition)) ??
          MushafEdition.madina1441,
      keepScreenOn: _prefs.getBool(_kKeepOn) ?? true,
      markerStyle:
          _enumByName(MarkerStyle.values, _prefs.getString(_kMarkerStyle)) ??
          _defaultMarker(styleId),
      markerTint: _prefs.getInt(_kMarkerTint),
      highlightDivineNames: _prefs.getBool(_kDivine) ?? false,
      tafsirFont:
          _enumByName(TafsirFont.values, _prefs.getString(_kTafsirFont)) ??
          TafsirFont.naskh,
      tafsirFontScale: _prefs.getDouble(_kTafsirScale) ?? 1.0,
      hiddenCommentaries: {
        for (final id in _prefs.getStringList(_kHiddenCommentaries) ?? [])
          ?int.tryParse(id),
      },
      shownCommentaries: {
        for (final id in _prefs.getStringList(_kShownCommentaries) ?? [])
          ?int.tryParse(id),
      },
      hiddenBookTafsirs: {...?_prefs.getStringList(_kHiddenBookTafsirs)},
      englishTafsirVisibilityOverride: _prefs.getBool(
        _kEnglishTafsirVisibility,
      ),
      tafsirKashida: _prefs.getBool(_kKashida) ?? false,
      tafsirChoice: _prefs.getString(_kTafsirChoice),
      tafsirCompare: _prefs.getBool(_kTafsirCompare) ?? false,
      reciterId: _prefs.getInt(_kReciter) ?? 1,
      riwayaReciters: {
        for (final r in Riwaya.values)
          if (r != Riwaya.hafs && _prefs.getInt('$_kReciter.${r.name}') != null)
            r: _prefs.getInt('$_kReciter.${r.name}')!,
      },
      followRecitation: _prefs.getBool(_kFollow) ?? true,
      touchReading: _prefs.getBool(_kTouchReading) ?? true,
      versePause: _prefs.getInt(_kVersePause) ?? 500,
      tapJumpFromWord: _prefs.getBool(_kTapJumpWord) ?? false,
      repeat: _prefs.getInt(_kRepeat) ?? 1,
      repeatSilence: _prefs.getInt(_kRepeatSilence) ?? 0,
      verseRepeat: _prefs.getInt(_kVerseRepeat) ?? 1,
      repeatCumulative: _prefs.getBool(_kRepeatCumulative) ?? false,
      playbackSpeed: _prefs.getDouble(_kPlaybackSpeed) ?? 1.0,
      underVerse: [
        for (final id in _prefs.getStringList(_kUnderVerse) ?? const <String>[])
          ?int.tryParse(id),
      ],
      splitTranslation: _prefs.getBool(_kSplitTranslation) ?? false,
      twoPageSpread: _prefs.getBool(_kTwoPageSpread) ?? true,
      zoomControls: _prefs.getBool(_kZoomControls) ?? true,
      landscapeFit:
          _enumByName(LandscapeFit.values, _prefs.getString(_kLandscapeFit)) ??
          LandscapeFit.width,
      oneVerseAutoSeconds: _prefs.getInt(_kOneVerseAuto) ?? 0,
      elderlyMode: _prefs.getBool(_kElderly) ?? false,
      forceReduceMotion: _prefs.getBool(_kReduceMotion) ?? false,
      announceVerseNumber: _prefs.getBool(_kAnnounceVerse) ?? true,
      weeklyReminder: _prefs.getBool(_kWeeklyReminder) ?? false,
      kahfReminder: _prefs.getBool(_kKahfReminder) ?? true,
      weeklyReminderWeekday: (_prefs.getInt(_kWeeklyDay) ?? DateTime.friday)
          .clamp(DateTime.monday, DateTime.sunday),
      weeklyReminderMinutes: (_prefs.getInt(_kWeeklyMinutes) ?? 20 * 60).clamp(
        0,
        24 * 60 - 1,
      ),
      tajweedColors: _prefs.getBool(_kTajweed) ?? false,
      tajweedHues: {
        for (final e in _prefs.getStringList(_kTajweedHues) ?? const <String>[])
          if (e.indexOf('=') case final i when i > 0)
            e.substring(0, i): e.substring(i + 1),
      },
      focusMode: _prefs.getBool(_kFocus) ?? false,
      focusTools:
          _enumByName(FocusTools.values, _prefs.getString(_kFocusTools)) ??
          FocusTools.button,
      focusToolsShown: _prefs.getBool(_kFocusToolsShown) ?? false,
      focusSystemBars: _prefs.getBool(_kFocusSystemBars) ?? false,
      autoScrollSpeed: (_prefs.getInt(_kAutoScrollSpeed) ?? 3).clamp(1, 10),
      pageFill:
          _enumByName(PageFill.values, _prefs.getString(_kPageFill)) ??
          PageFill.lines,
      pageTurn:
          _enumByName(PageTurn.values, _prefs.getString(_kPageTurn)) ??
          PageTurn.normal,
      playerStyle:
          _enumByName(PlayerStyle.values, _prefs.getString(_kPlayerStyle)) ??
          PlayerStyle.auto,
      playerIdleOpacity:
          (_prefs.getDouble(_kPlayerIdleOpacity) ?? defaultPlayerIdleOpacity)
              .clamp(minPlayerIdleOpacity, 1.0),
      playerPosition: switch ((
        _prefs.getDouble(_kPlayerX),
        _prefs.getDouble(_kPlayerY),
      )) {
        (final double x, final double y) => Offset(x, y),
        _ => null,
      },
      sajdahTimer: _prefs.getBool(_kSajdahTimer) ?? false,
      sajdahSeconds: _sajdahLength(_prefs.getInt(_kSajdahSeconds)),
      dayStartHour: (_prefs.getInt(_kDayStartHour) ?? 3).clamp(0, 23),
      readingSpeed:
          _enumByName(ReadingSpeed.values, _prefs.getString(_kReadingSpeed)) ??
          ReadingSpeed.medium,
      countListening: _prefs.getBool(_kCountListening) ?? true,
      showWirdIndicator: _prefs.getBool(_kWirdIndicator) ?? true,
      khatmaCountingMode:
          _enumByName(CountingMode.values, _prefs.getString(_kCountingMode)) ??
          CountingMode.wirdConfirm,
      interfaceStyle:
          _enumByName(
            InterfaceStyle.values,
            _prefs.getString(_kInterfaceStyle),
          ) ??
          defaultInterfaceStyle,
      fasilStyle: _enumByName(
        FasilStyle.values,
        _prefs.getString(_kFasilStyle),
      ),
      fasilPlace:
          _enumByName(FasilPlace.values, _prefs.getString(_kFasilPlace)) ??
          FasilPlace.top,
      fasilMaterial:
          _enumByName(
            FasilMaterial.values,
            _prefs.getString(_kFasilMaterial),
          ) ??
          FasilMaterial.silk,
      fasilTassel: _prefs.getBool(_kFasilTassel) ?? true,
      cellularDownloads: _prefs.getBool(_kCellularDownloads) ?? false,
      homeSuggestions:
          _prefs.getBool(_kHomeSuggestions) ??
          _migratedToggle(_oldSuggestionsCardKey, fallback: true),
      homePlans:
          _prefs.getBool(_kHomePlans) ??
          _migratedToggle(_oldPlansCardKey, fallback: true),
      homeWird: _prefs.getBool(_kHomeWird) ?? true,
      homeHifz: _prefs.getBool(_kHomeHifz) ?? true,
      homeNextPrayer: _prefs.getBool(_kHomeNextPrayer) ?? true,
      homePrayed: _prefs.getBool(_kHomePrayed) ?? true,
    );
  }

  /// The two card switches kept before «كروت الرئيسية», as they were
  /// (plain preferences, not synced). Spelled here so this file stays free
  /// of the suggestions feature.
  static const _oldSuggestionsCardKey = 'suggestions.card';
  static const _oldPlansCardKey = 'home.plansCard';

  /// A card switch kept under [oldKey] moves to the setting, so nothing the
  /// reader turned off turns back on.
  bool _migratedToggle(String oldKey, {required bool fallback}) =>
      _prefs.getBool(oldKey) ?? fallback;

  /// A kept length, or the default (20) when it is not one offered.
  static int _sajdahLength(int? seconds) =>
      sajdahTimerLengths.contains(seconds) ? seconds! : 20;

  /// Until the reader picks a marker shape, a heritage theme draws its own
  /// marker and Zakhrafa its 16-point rosette.
  void _keepOldDefaults() {
    if ((_prefs.getInt(_kDefaultsRev) ?? 0) >= _defaultsRev) return;
    // Someone who already went through the first run (or saw a «what's new»)
    // was reading with the old defaults; a fresh install was not.
    final existing =
        _prefs.getBool(_kOnboarding) ?? _prefs.containsKey(whatsNewSeenKey);
    if (existing) {
      for (final MapEntry(:key, :value) in _oldDefaults.entries) {
        if (!_prefs.containsKey(key)) unawaited(_prefs.setString(key, value));
      }
    }
    unawaited(_prefs.setInt(_kDefaultsRev, _defaultsRev));
  }

  MarkerStyle _defaultMarker(String styleId) =>
      ref.read(themeRegistryProvider).byId(styleId).art != null
      ? MarkerStyle.theme
      : MarkerStyle.rosette16;

  /// A new theme brings its own marker shape, over any shape chosen
  /// before; the reader can pick another one afterwards.
  Future<void> setStyle(String styleId) async {
    final changed = styleId != state.styleId;
    state = state.copyWith(
      styleId: styleId,
      markerStyle: changed ? _defaultMarker(styleId) : null,
    );
    await _prefs.setString(_kStyle, styleId);
    if (changed) await _prefs.remove(_kMarkerStyle);
  }

  Future<void> setMode(ModeSetting mode) async {
    state = state.copyWith(mode: mode);
    await _prefs.setString(_kMode, mode.name);
  }

  Future<void> setUiFont(UiFont font) async {
    state = state.copyWith(uiFont: font);
    await _prefs.setString(_kUiFont, font.name);
  }

  Future<void> setLanguage(LanguageSetting language) async {
    state = state.copyWith(language: language);
    await _prefs.setString(_kLanguage, language.name);
  }

  Future<void> setCrashReportsOptIn(bool value) async {
    state = state.copyWith(crashReportsOptIn: value);
    await _prefs.setBool(_kCrash, value);
  }

  /// The animated splash plays in full once a local calendar day: has it
  /// already played on [now]'s day?
  bool splashShownOn(DateTime now) =>
      _prefs.getString(_kSplashDay) == splashDayOf(now);

  Future<void> markSplashShown(DateTime now) =>
      _prefs.setString(_kSplashDay, splashDayOf(now));

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingDone: true);
    // A new reader meets everything at once: no «what's new» for them.
    // Kept first, so a stop between the two never makes them an old one.
    await markWhatsNewSeen(_prefs);
    await _prefs.setBool(_kOnboarding, true);
  }

  Future<void> setEdition(MushafEdition edition) async {
    state = state.copyWith(edition: edition);
    await _prefs.setString(_kEdition, edition.name);
  }

  Future<void> setKeepScreenOn(bool value) async {
    state = state.copyWith(keepScreenOn: value);
    await _prefs.setBool(_kKeepOn, value);
  }

  Future<void> setMarkerStyle(MarkerStyle style) async {
    state = state.copyWith(markerStyle: style);
    await _prefs.setString(_kMarkerStyle, style.name);
  }

  Future<void> setHighlightDivineNames(bool value) async {
    state = state.copyWith(highlightDivineNames: value);
    await _prefs.setBool(_kDivine, value);
  }

  Future<void> setMarkerTint(int? argb) async {
    state = state.copyWith(markerTint: () => argb);
    if (argb == null) {
      await _prefs.remove(_kMarkerTint);
    } else {
      await _prefs.setInt(_kMarkerTint, argb);
    }
  }

  Future<void> setTafsirFont(TafsirFont font) async {
    state = state.copyWith(tafsirFont: font);
    await _prefs.setString(_kTafsirFont, font.name);
  }

  Future<void> setTafsirFontScale(double value) async {
    final clamped = value.clamp(0.8, 1.8).toDouble();
    state = state.copyWith(tafsirFontScale: clamped);
    await _prefs.setDouble(_kTafsirScale, clamped);
  }

  Future<void> setCommentaryShown(int sourceId, bool shown) async {
    final hidden = {...state.hiddenCommentaries};
    final explicitlyShown = {...state.shownCommentaries};
    if (shown) {
      hidden.remove(sourceId);
      explicitlyShown.add(sourceId);
    } else {
      hidden.add(sourceId);
      explicitlyShown.remove(sourceId);
    }
    state = state.copyWith(
      hiddenCommentaries: hidden,
      shownCommentaries: explicitlyShown,
    );
    await _prefs.setStringList(_kHiddenCommentaries, [
      for (final id in hidden) '$id',
    ]);
    await _prefs.setStringList(_kShownCommentaries, [
      for (final id in explicitlyShown) '$id',
    ]);
  }

  Future<void> setEnglishTafsirShown(bool shown) async {
    state = state.copyWith(englishTafsirVisibilityOverride: shown);
    await _prefs.setBool(_kEnglishTafsirVisibility, shown);
  }

  /// Shows or hides a book tafsir (by its source key).
  Future<void> setBookTafsirShown(String key, bool shown) async {
    final hidden = {...state.hiddenBookTafsirs};
    shown ? hidden.remove(key) : hidden.add(key);
    state = state.copyWith(hiddenBookTafsirs: hidden);
    await _prefs.setStringList(_kHiddenBookTafsirs, [...hidden]);
  }

  Future<void> setTafsirKashida(bool value) async {
    state = state.copyWith(tafsirKashida: value);
    await _prefs.setBool(_kKashida, value);
  }

  /// The text chosen in the tafsir's chip bar.
  Future<void> setTafsirChoice(String key) async {
    state = state.copyWith(tafsirChoice: key);
    await _prefs.setString(_kTafsirChoice, key);
  }

  /// Drops [keys] (texts no longer offered) from the chip bar's choice and
  /// the hidden set.
  Future<void> forgetTafsirKeys(Set<String> keys) async {
    if (keys.contains(state.tafsirChoice)) {
      state = state.copyWith(clearTafsirChoice: true);
      await _prefs.remove(_kTafsirChoice);
    }
    if (state.hiddenBookTafsirs.any(keys.contains)) {
      final hidden = {...state.hiddenBookTafsirs}..removeAll(keys);
      state = state.copyWith(hiddenBookTafsirs: hidden);
      await _prefs.setStringList(_kHiddenBookTafsirs, [...hidden]);
    }
  }

  /// «قارن» in the tafsir: all shown texts at once.
  Future<void> setTafsirCompare(bool value) async {
    state = state.copyWith(tafsirCompare: value);
    await _prefs.setBool(_kTafsirCompare, value);
  }

  /// Chooses the recitation for [riwaya] (Hafs unless given).
  Future<void> setReciter(int id, {Riwaya riwaya = Riwaya.hafs}) async {
    if (riwaya == Riwaya.hafs) {
      state = state.copyWith(reciterId: id);
      await _prefs.setInt(_kReciter, id);
      return;
    }
    state = state.copyWith(
      riwayaReciters: {...state.riwayaReciters, riwaya: id},
    );
    await _prefs.setInt('$_kReciter.${riwaya.name}', id);
  }

  Future<void> setFollowRecitation(bool value) async {
    state = state.copyWith(followRecitation: value);
    await _prefs.setBool(_kFollow, value);
  }

  Future<void> setTouchReading(bool value) async {
    state = state.copyWith(touchReading: value);
    await _prefs.setBool(_kTouchReading, value);
  }

  Future<void> setVersePause(int ms) async {
    state = state.copyWith(versePause: ms);
    await _prefs.setInt(_kVersePause, ms);
  }

  /// Where a tap on a verse while listening starts: the word tapped, or
  /// the verse's start.
  Future<void> setTapJumpFromWord(bool value) async {
    state = state.copyWith(tapJumpFromWord: value);
    await _prefs.setBool(_kTapJumpWord, value);
  }

  Future<void> setVerseRepeat(int times) async {
    state = state.copyWith(verseRepeat: times);
    await _prefs.setInt(_kVerseRepeat, times);
  }

  Future<void> setRepeatCumulative(bool on) async {
    state = state.copyWith(repeatCumulative: on);
    await _prefs.setBool(_kRepeatCumulative, on);
  }

  Future<void> setRepeat(int times) async {
    state = state.copyWith(repeat: times);
    await _prefs.setInt(_kRepeat, times);
  }

  /// What shows under each verse: up to two source ids (see
  /// [AppSettings.underVerse]).
  Future<void> setUnderVerse(List<int> sourceIds) async {
    final ids = sourceIds.take(2).toList();
    state = state.copyWith(underVerse: ids);
    await _prefs.setStringList(_kUnderVerse, [for (final i in ids) '$i']);
  }

  Future<void> setOneVerseAutoSeconds(int seconds) async {
    state = state.copyWith(oneVerseAutoSeconds: seconds);
    await _prefs.setInt(_kOneVerseAuto, seconds);
  }

  Future<void> setTwoPageSpread(bool on) async {
    state = state.copyWith(twoPageSpread: on);
    await _prefs.setBool(_kTwoPageSpread, on);
  }

  Future<void> setZoomControls(bool on) async {
    state = state.copyWith(zoomControls: on);
    await _prefs.setBool(_kZoomControls, on);
  }

  Future<void> setLandscapeFit(LandscapeFit value) async {
    state = state.copyWith(landscapeFit: value);
    await _prefs.setString(_kLandscapeFit, value.name);
  }

  Future<void> setSplitTranslation(bool on) async {
    state = state.copyWith(splitTranslation: on);
    await _prefs.setBool(_kSplitTranslation, on);
  }

  Future<void> setPlaybackSpeed(double speed) async {
    state = state.copyWith(playbackSpeed: speed);
    await _prefs.setDouble(_kPlaybackSpeed, speed);
  }

  Future<void> setRepeatSilence(int seconds) async {
    state = state.copyWith(repeatSilence: seconds);
    await _prefs.setInt(_kRepeatSilence, seconds);
  }

  Future<void> setElderlyMode(bool value) async {
    state = state.copyWith(elderlyMode: value);
    await _prefs.setBool(_kElderly, value);
  }

  Future<void> setForceReduceMotion(bool value) async {
    state = state.copyWith(forceReduceMotion: value);
    await _prefs.setBool(_kReduceMotion, value);
  }

  Future<void> setAnnounceVerseNumber(bool value) async {
    state = state.copyWith(announceVerseNumber: value);
    await _prefs.setBool(_kAnnounceVerse, value);
  }

  Future<void> setWeeklyReminder(bool value) async {
    state = state.copyWith(weeklyReminder: value);
    await _prefs.setBool(_kWeeklyReminder, value);
  }

  Future<void> setKahfReminder(bool value) async {
    state = state.copyWith(kahfReminder: value);
    await _prefs.setBool(_kKahfReminder, value);
  }

  Future<void> setWeeklyReminderTime({
    required int weekday,
    required int minutes,
  }) async {
    state = state.copyWith(
      weeklyReminderWeekday: weekday,
      weeklyReminderMinutes: minutes,
    );
    await _prefs.setInt(_kWeeklyDay, weekday);
    await _prefs.setInt(_kWeeklyMinutes, minutes);
  }

  Future<void> setTajweedColors(bool value) async {
    state = state.copyWith(tajweedColors: value);
    await _prefs.setBool(_kTajweed, value);
  }

  /// [hue] is a TajweedHue name, '' for no colour, or null to go back to
  /// the rule's default.
  Future<void> setTajweedHue(String ruleKey, String? hue) async {
    final hues = {...state.tajweedHues};
    hue == null ? hues.remove(ruleKey) : hues[ruleKey] = hue;
    await _saveTajweedHues(hues);
  }

  /// Every rule back to its default colour.
  Future<void> resetTajweedHues() => _saveTajweedHues(const {});

  Future<void> _saveTajweedHues(Map<String, String> hues) async {
    state = state.copyWith(tajweedHues: hues);
    await _prefs.setStringList(_kTajweedHues, [
      for (final e in hues.entries) '${e.key}=${e.value}',
    ]);
  }

  Future<void> setFocusMode(bool value) async {
    // Turning focus on also turns touch reading off, so one tap opens the
    // menu; turning focus off leaves touch reading as it is.
    state = value
        ? state.copyWith(focusMode: true, touchReading: false)
        : state.copyWith(focusMode: false);
    await _prefs.setBool(_kFocus, value);
    if (value) await _prefs.setBool(_kTouchReading, false);
  }

  Future<void> setFocusTools(FocusTools value) async {
    state = state.copyWith(focusTools: value);
    await _prefs.setString(_kFocusTools, value.name);
  }

  Future<void> setFocusToolsShown(bool value) async {
    state = state.copyWith(focusToolsShown: value);
    await _prefs.setBool(_kFocusToolsShown, value);
  }

  Future<void> setFocusSystemBars(bool value) async {
    state = state.copyWith(focusSystemBars: value);
    await _prefs.setBool(_kFocusSystemBars, value);
  }

  Future<void> setAutoScrollSpeed(int value) async {
    final speed = value.clamp(1, 10);
    state = state.copyWith(autoScrollSpeed: speed);
    await _prefs.setInt(_kAutoScrollSpeed, speed);
  }

  Future<void> setPageTurn(PageTurn value) async {
    state = state.copyWith(pageTurn: value);
    await _prefs.setString(_kPageTurn, value.name);
  }

  Future<void> setPageFill(PageFill value) async {
    state = state.copyWith(pageFill: value);
    await _prefs.setString(_kPageFill, value.name);
  }

  Future<void> setPlayerIdleOpacity(double value) async {
    final v = value.clamp(minPlayerIdleOpacity, 1.0);
    state = state.copyWith(playerIdleOpacity: v);
    await _prefs.setDouble(_kPlayerIdleOpacity, v);
  }

  Future<void> setPlayerStyle(PlayerStyle value) async {
    state = state.copyWith(playerStyle: value);
    await _prefs.setString(_kPlayerStyle, value.name);
  }

  /// Keeps where the floating player was left (fractions of the screen,
  /// each clamped to 0..1).
  Future<void> setPlayerPosition(Offset at) async {
    final kept = Offset(at.dx.clamp(0.0, 1.0), at.dy.clamp(0.0, 1.0));
    state = state.copyWith(playerPosition: () => kept);
    await _prefs.setDouble(_kPlayerX, kept.dx);
    await _prefs.setDouble(_kPlayerY, kept.dy);
  }

  Future<void> setSajdahTimer(bool on) async {
    state = state.copyWith(sajdahTimer: on);
    await _prefs.setBool(_kSajdahTimer, on);
  }

  /// Sets the sajdah card's countdown; a length not offered is ignored.
  Future<void> setSajdahSeconds(int seconds) async {
    if (!sajdahTimerLengths.contains(seconds)) return;
    state = state.copyWith(sajdahSeconds: seconds);
    await _prefs.setInt(_kSajdahSeconds, seconds);
  }

  /// Khatmas: the hour the logical day starts (clamped to 0–23).
  Future<void> setDayStartHour(int hour) async {
    final h = hour.clamp(0, 23);
    state = state.copyWith(dayStartHour: h);
    await _prefs.setInt(_kDayStartHour, h);
  }

  Future<void> setReadingSpeed(ReadingSpeed speed) async {
    state = state.copyWith(readingSpeed: speed);
    await _prefs.setString(_kReadingSpeed, speed.name);
  }

  Future<void> setCountListening(bool on) async {
    state = state.copyWith(countListening: on);
    await _prefs.setBool(_kCountListening, on);
  }

  Future<void> setShowWirdIndicator(bool on) async {
    state = state.copyWith(showWirdIndicator: on);
    await _prefs.setBool(_kWirdIndicator, on);
  }

  Future<void> setKhatmaCountingMode(CountingMode mode) async {
    state = state.copyWith(khatmaCountingMode: mode);
    await _prefs.setString(_kCountingMode, mode.name);
  }

  /// «شكل الواجهة»: applied at once, kept across launches.
  Future<void> setInterfaceStyle(InterfaceStyle value) async {
    state = state.copyWith(interfaceStyle: value);
    await _prefs.setString(_kInterfaceStyle, value.name);
  }

  /// «شكل الفاصلة».
  Future<void> setFasilStyle(FasilStyle value) async {
    state = state.copyWith(fasilStyle: value);
    await _prefs.setString(_kFasilStyle, value.name);
  }

  Future<void> setFasilPlace(FasilPlace value) async {
    state = state.copyWith(fasilPlace: value);
    await _prefs.setString(_kFasilPlace, value.name);
  }

  Future<void> setFasilMaterial(FasilMaterial value) async {
    state = state.copyWith(fasilMaterial: value);
    await _prefs.setString(_kFasilMaterial, value.name);
  }

  Future<void> setFasilTassel(bool value) async {
    state = state.copyWith(fasilTassel: value);
    await _prefs.setBool(_kFasilTassel, value);
  }

  Future<void> setCellularDownloads(bool value) async {
    state = state.copyWith(cellularDownloads: value);
    await _prefs.setBool(_kCellularDownloads, value);
  }

  /// Settings › المظهر › «كروت الرئيسية»: one card on home on or off. The
  /// old card switches (a plain preference) are written too, so a device on
  /// an older build still follows the same choice.
  Future<void> setHomeCard(HomeCard card, bool value) async {
    state = switch (card) {
      HomeCard.suggestions => state.copyWith(homeSuggestions: value),
      HomeCard.plans => state.copyWith(homePlans: value),
      HomeCard.wird => state.copyWith(homeWird: value),
      HomeCard.hifz => state.copyWith(homeHifz: value),
      HomeCard.nextPrayer => state.copyWith(homeNextPrayer: value),
      HomeCard.prayed => state.copyWith(homePrayed: value),
    };
    await _prefs.setBool(card.storageKey, value);
    if (card.oldKey case final old? when old != card.storageKey) {
      await _prefs.setBool(old, value);
    }
  }

  static T? _enumByName<T extends Enum>(List<T> values, String? name) {
    if (name == null) return null;
    for (final v in values) {
      if (v.name == name) return v;
    }
    return null;
  }
}
