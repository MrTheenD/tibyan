import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/sync/cloud/cloud_store.dart';
import 'package:tibyan/core/sync/cloud/sync_providers.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/sync/sync_controller.dart';
import 'package:tibyan/features/sync/sync_screen.dart';
import 'package:tibyan/l10n/app_localizations.dart';

/// The sync screen itself: the secondary button, the preview dialog and
/// the screen after the switch.
void main() {
  testWidgets('Apple: switching from Google Drive to iCloud shows iCloud', (
    tester,
  ) async {
    final registry = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    SharedPreferences.setMockInitialValues({
      'sync.cloud.enabled': true,
      'sync.cloud.provider': 'gdrive',
    });
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    final db = UserDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    final root = Directory.systemTemp.createTempSync('sync_screen');
    final icloud = MemoryCloudStore(kind: 'icloud');
    final drive = MemoryCloudStore(kind: 'gdrive')
      ..files['tibyan-sync-x.json'] = '{}';
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        userDatabaseProvider.overrideWithValue(db),
        packRootProvider.overrideWithValue(root),
        syncPlatformProvider.overrideWithValue('ios'),
        icloudStoreProvider.overrideWithValue(icloud),
        googleDriveStoreProvider.overrideWithValue(drive),
      ],
    );
    addTearDown(container.dispose);
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(
            style: registry.byId(registry.defaultStyleId),
            mode: ThemeModeId.light,
            uiFont: UiFont.changa,
          ),
          home: const SyncScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final button = find.text('استخدام iCloud بدلًا من Google Drive');
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('تبديل المزوّد إلى iCloud؟'), findsOneWidget);
    await tester.tap(find.text('بدّل المزوّد'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(syncProviderProvider), SyncProvider.icloud);
    expect(find.text('عبر حسابك في iCloud'), findsWidgets);
    expect(icloud.files, hasLength(1));
    // Let the debounce timer (if any) finish before the test ends.
    await tester.pump(const Duration(seconds: 25));
  });
}
