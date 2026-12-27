import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/interface_style.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/hifz/hifz_providers.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/audio/reciter_avatar.dart';
import 'package:tibyan/features/home/home_screen.dart';
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/khatma/khatma_providers.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/suggestions/presentation/home_plans_card.dart';
import 'package:tibyan/features/suggestions/suggestion_providers.dart';
import 'package:tibyan/l10n/app_localizations.dart';

/// The two reciters' photos, read from outside the repo.
class _Photos extends CachingAssetBundle {
  _Photos(this.files);
  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async => switch (files[key]) {
    final path? => ByteData.sublistView(File(path).readAsBytesSync()),
    _ => rootBundle.load(key),
  };
}

/// Not a test: draws the «what's new» sheet over the home screen, in each
/// look, light and night, on a phone, a tablet and a computer, into
/// `$WHATS_NEW_OUT/<name>-<n>.png` (n: 1 as it opens, then scrolled a
/// screen at a time; `reciters-…`: the new reciters' card). Their photos
/// come from `$WHATS_NEW_PHOTOS`. Runs only with RENDER_WHATS_NEW=1.
void main() {
  final run = Platform.environment['RENDER_WHATS_NEW'] == '1';
  final outPath = Platform.environment['WHATS_NEW_OUT'] ?? 'build/whats_new';

  final photos = Platform.environment['WHATS_NEW_PHOTOS'] ?? '';

  // Stand-ins until the reciters are in content.db.
  ReciterRow reciter(int id, String ar, String en) => ReciterRow(
    id: id,
    nameAr: ar,
    nameEn: en,
    style: 'murattal',
    folderUrl: '',
    sourceId: 1,
    riwaya: 'hafs',
  );
  final reciters = [
    reciter(-1, 'أحمد نعينع', 'Ahmad Naina'),
    reciter(-2, 'محمود عبد الحكم', 'Mahmoud Abdulhakam'),
  ];

  testWidgets('render what\'s new', (tester) async {
    await tester.runAsync(() async {
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final f in manifest.cast<Map<String, dynamic>>()) {
        final loader = FontLoader(f['family'] as String);
        for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
          loader.addFont(rootBundle.load(Uri.decodeFull(a['asset'] as String)));
        }
        await loader.load();
      }
      // The app's fonts have no ⌘: a Mac takes it from its own symbols.
      final symbols = File('/System/Library/Fonts/Apple Symbols.ttf');
      if (symbols.existsSync()) {
        final bytes = symbols.readAsBytesSync();
        await (FontLoader(
          'Symbols',
        )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      }
    });
    final registry = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    final content = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    final root = Directory.systemTemp.createTempSync('whats_new');
    final out = Directory(outPath)..createSync(recursive: true);
    debugDisableShadows = false;

    Future<void> shoot(
      String name, {
      InterfaceStyle style = InterfaceStyle.makhtuta,
      bool night = false,
      bool elderly = false,
      String lang = 'ar',
      Size size = const Size(390, 844),
      double scale = 1,
      TargetPlatform platform = TargetPlatform.iOS,
      List<WhatsNewRiwaya> riwayat = WhatsNewRiwaya.values,
      int screens = 1,
      bool toReciters = false,
      bool withPhotos = true,
    }) async {
      debugDefaultTargetPlatformOverride = platform;
      SharedPreferences.setMockInitialValues({
        'settings.onboardingDone': true,
        whatsNewSeenKey: whatsNewId,
        'settings.interfaceStyle': style.name,
        'settings.elderlyMode': elderly,
      });
      final prefs = await SharedPreferences.getInstance();
      final user = UserDatabase(NativeDatabase.memory());
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      final theme = buildTheme(
        style: registry.byId(registry.defaultStyleId),
        mode: night ? ThemeModeId.night : ThemeModeId.light,
        uiFont: UiFont.changa,
        interfaceStyle: style,
        elderly: elderly,
      );
      final boundary = GlobalKey();
      final router = GoRouter(
        routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            overrides: [
              contentDatabaseProvider.overrideWithValue(content),
              userDatabaseProvider.overrideWithValue(user),
              themeRegistryProvider.overrideWithValue(registry),
              sharedPreferencesProvider.overrideWithValue(prefs),
              packRootProvider.overrideWithValue(root),
              readingPositionProvider.overrideWith((ref) => Stream.value(null)),
              khatmaStatusProvider.overrideWith((ref) async => null),
              srsItemsProvider.overrideWith((ref) => Stream.value(const [])),
              journeyProvider.overrideWithValue((memorized: 0, mastered: 0)),
              juzLadderProvider.overrideWithValue((
                memorized: List.filled(30, 0.0),
                mastered: List.filled(30, 0.0),
              )),
              bookmarkSetsProvider.overrideWith(
                (ref) => Stream.value(const []),
              ),
              allRecitersProvider.overrideWith((ref) async => reciters),
              suggestionsProvider.overrideWith((ref) async => const []),
              homePlansProvider.overrideWith(
                (ref, s) async => const HomePlans(),
              ),
            ],
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: router,
              locale: Locale(lang),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: theme.copyWith(
                textTheme: theme.textTheme.apply(
                  fontFamilyFallback: [...uiFallback(UiFont.changa), 'Symbols'],
                ),
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: DefaultAssetBundle(
                  bundle: _Photos({
                    if (withPhotos) ...{
                      reciterPhotoAsset(-1): '$photos/ahmad-naina.jpg',
                      reciterPhotoAsset(-2): '$photos/mahmoud-abdulhakam.jpg',
                    },
                  }),
                  child: child!,
                ),
              ),
            ),
          ),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      unawaited(
        showWhatsNew(
          tester.element(find.byType(HomeScreen)),
          riwayat: riwayat,
          reciters: const [-1, -2],
        ),
      );
      await settle();
      if (toReciters) {
        final scroll = find.descendant(
          of: find.byKey(const Key('whatsNewList')),
          matching: find.byType(Scrollable),
        );
        final title = find.text(
          AppLocalizations.of(tester.element(scroll))
              .wn210RecitersTitle(reciters.length),
        );
        await tester.scrollUntilVisible(title, 100, scrollable: scroll);
        await settle();
        final at = tester.state<ScrollableState>(scroll).position;
        // The card's head just under the handle.
        at.jumpTo(
          at.pixels +
              tester.getTopLeft(title).dy -
              tester.getTopLeft(scroll).dy -
              30,
        );
        await settle();
      }
      final list = find.byKey(const Key('whatsNewList'));
      for (var n = 1; n <= screens; n++) {
        if (n > 1) {
          final at = tester
              .state<ScrollableState>(
                find.descendant(of: list, matching: find.byType(Scrollable)),
              )
              .position;
          at.jumpTo(
            (at.pixels + at.viewportDimension - 60).clamp(
              0,
              at.maxScrollExtent,
            ),
          );
          await settle();
        }
        final object =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final bytes = await tester.runAsync(() async {
          final image = await object.toImage(pixelRatio: 2);
          final d = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          return d!.buffer.asUint8List();
        });
        File('${out.path}/$name-$n.png').writeAsBytesSync(bytes!);
      }
      await tester.pumpWidget(const SizedBox());
      router.dispose();
      await tester.runAsync(user.close);
    }

    for (final style in InterfaceStyle.values) {
      for (final night in [false, true]) {
        await shoot(
          'phone-ar-${style.name}-${night ? 'night' : 'light'}',
          style: style,
          night: night,
          screens: 3,
        );
      }
    }
    await shoot('phone-en-makhtuta-light', lang: 'en', screens: 3);
    await shoot('phone-ar-no-riwayat', riwayat: whatsNewRiwayat);
    await shoot('phone-ar-elderly', elderly: true, scale: 1.25);
    await shoot('phone-ar-text-200', scale: 2, size: const Size(360, 640));
    await shoot(
      'tablet-ar-makhtuta-light',
      size: const Size(834, 1194),
      screens: 2,
    );
    await shoot(
      'desktop-ar-makhtuta-light',
      size: const Size(1280, 800),
      platform: TargetPlatform.macOS,
      screens: 3,
    );

    // The reciters' card.
    for (final style in InterfaceStyle.values) {
      for (final night in [false, true]) {
        await shoot(
          'reciters-phone-ar-${style.name}-${night ? 'night' : 'light'}',
          style: style,
          night: night,
          toReciters: true,
        );
      }
    }
    await shoot('reciters-phone-en', lang: 'en', toReciters: true);
    await shoot(
      'reciters-phone-ar-initials',
      withPhotos: false,
      toReciters: true,
    );
    await shoot(
      'reciters-small-ar',
      size: const Size(320, 568),
      toReciters: true,
      screens: 2,
    );
    await shoot(
      'reciters-text-200-ar',
      size: const Size(360, 640),
      scale: 2,
      toReciters: true,
      screens: 3,
    );
    await shoot(
      'reciters-elderly-ar',
      elderly: true,
      scale: 1.25,
      toReciters: true,
    );
    await shoot(
      'reciters-desktop-ar',
      size: const Size(1280, 800),
      platform: TargetPlatform.macOS,
      toReciters: true,
    );

    tester.view.reset();
    debugDisableShadows = true;
    debugDefaultTargetPlatformOverride = null;
    await tester.runAsync(content.close);
  }, skip: !run);
}
