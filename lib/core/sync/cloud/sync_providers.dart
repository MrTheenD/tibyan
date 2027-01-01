/// Which cloud a device syncs through: the reader's own iCloud container,
/// or the reader's own Google Drive app folder. Tibyan has no account and
/// no server of its own; the data stays in the account the reader chose.
enum SyncProvider {
  icloud('icloud'),
  gdrive('gdrive');

  const SyncProvider(this.id);

  /// The value kept in the preferences and the store's `kind`.
  final String id;

  static SyncProvider? byId(String? id) {
    for (final p in SyncProvider.values) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// Which providers each platform offers, and in what order.
///
/// - iOS and macOS: iCloud first, and Google Drive as a second choice for
///   readers who also have Android or Windows devices.
/// - Android, Huawei, Windows and Linux: Google Drive only.
/// - Anything else (web): none.
class SyncProviders {
  const SyncProviders._();

  /// The platform of a running app, in the names [forPlatform] knows.
  static String osOf({
    bool isWeb = false,
    bool isIOS = false,
    bool isMacOS = false,
    bool isAndroid = false,
    bool isWindows = false,
    bool isLinux = false,
    bool isHuawei = false,
  }) {
    if (isWeb) return 'web';
    if (isIOS) return 'ios';
    if (isMacOS) return 'macos';
    // A Huawei build runs on Android; its own name is for the tests that
    // check the phone without Google Play services.
    if (isHuawei) return 'huawei';
    if (isAndroid) return 'android';
    if (isWindows) return 'windows';
    if (isLinux) return 'linux';
    return 'other';
  }

  /// The providers this platform offers, primary first.
  static List<SyncProvider> forPlatform(String os) => switch (os) {
    'ios' || 'macos' => const [SyncProvider.icloud, SyncProvider.gdrive],
    'android' ||
    'huawei' ||
    'windows' ||
    'linux' => const [SyncProvider.gdrive],
    _ => const [],
  };

  /// The provider to use: the reader's saved choice when this platform
  /// offers it, else the platform's primary. Null when there is none.
  static SyncProvider? resolve({required String os, String? saved}) {
    final offered = forPlatform(os);
    if (offered.isEmpty) return null;
    final picked = SyncProvider.byId(saved);
    if (picked != null && offered.contains(picked)) return picked;
    return offered.first;
  }

  /// Whether the platform offers more than one provider (Apple today), in
  /// which case the screen shows the other one as a secondary choice.
  static bool hasChoice(String os) => forPlatform(os).length > 1;
}
