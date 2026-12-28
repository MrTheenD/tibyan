import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/sync/cloud/sync_providers.dart';

void main() {
  test('Apple keeps iCloud first and offers Google Drive second', () {
    expect(SyncProviders.forPlatform('ios'), [
      SyncProvider.icloud,
      SyncProvider.gdrive,
    ]);
    expect(SyncProviders.forPlatform('macos'), [
      SyncProvider.icloud,
      SyncProvider.gdrive,
    ]);
  });

  test('phones and desktops offer Google Drive alone', () {
    for (final os in ['android', 'huawei', 'windows', 'linux']) {
      expect(SyncProviders.forPlatform(os), [SyncProvider.gdrive], reason: os);
    }
    expect(SyncProviders.forPlatform('web'), isEmpty);
    expect(SyncProviders.forPlatform('other'), isEmpty);
  });

  test('the saved choice wins where the platform offers it', () {
    expect(
      SyncProviders.resolve(os: 'ios', saved: 'gdrive'),
      SyncProvider.gdrive,
    );
    expect(
      SyncProviders.resolve(os: 'macos', saved: 'icloud'),
      SyncProvider.icloud,
    );
    // A choice another platform made is not carried over silently.
    expect(
      SyncProviders.resolve(os: 'windows', saved: 'icloud'),
      SyncProvider.gdrive,
    );
    expect(
      SyncProviders.resolve(os: 'android', saved: 'nonsense'),
      SyncProvider.gdrive,
    );
    expect(SyncProviders.resolve(os: 'ios', saved: null), SyncProvider.icloud);
    expect(SyncProviders.resolve(os: 'web', saved: 'gdrive'), isNull);
  });

  test('osOf names the platform', () {
    expect(SyncProviders.osOf(isWeb: true, isIOS: true), 'web');
    expect(SyncProviders.osOf(isIOS: true), 'ios');
    expect(SyncProviders.osOf(isMacOS: true), 'macos');
    expect(SyncProviders.osOf(isAndroid: true), 'android');
    expect(SyncProviders.osOf(isWindows: true), 'windows');
    expect(SyncProviders.osOf(isLinux: true), 'linux');
    expect(SyncProviders.osOf(), 'other');
  });

  test('only Apple has a second choice today', () {
    expect(SyncProviders.hasChoice('ios'), isTrue);
    expect(SyncProviders.hasChoice('macos'), isTrue);
    expect(SyncProviders.hasChoice('android'), isFalse);
    expect(SyncProviders.hasChoice('huawei'), isFalse);
    expect(SyncProviders.hasChoice('windows'), isFalse);
    expect(SyncProviders.hasChoice('linux'), isFalse);
  });
}
