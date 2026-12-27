import AVFoundation
import CoreLocation
import CoreSpotlight
import Flutter
import MediaPlayer
import MetricKit
import Photos
import UIKit
import UniformTypeIdentifiers
import UserNotifications
import WatchConnectivity
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Pack-download notifications (background_downloader).
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    // «نعم، صليت» on a notification runs in the plugin's own background
    // engine, and the plugin stops the app when this callback is missing.
    // That engine needs this one plugin only.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      let key = "FlutterLocalNotificationsPlugin"
      if let registrar = registry.registrar(forPlugin: key) {
        FlutterLocalNotificationsPlugin.register(with: registrar)
      }
    }
    BackupExclusion.apply()
    // Spotlight: the icon says «تبيان»; this item lets English searches
    // ("Tibyan", "Quran") find the app too.
    AppSearchIndex.register()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    // «Save to Photos» for shared verse pictures, on whichever engine runs.
    PhotoSaverChannel.attach(engineBridge.applicationRegistrar.messenger())
    // The tasmee's «open device settings» when the microphone is off.
    AppSettingsChannel.attach(engineBridge.applicationRegistrar.messenger())
    // «المسبحة»: the bead's click and counting with the volume buttons.
    TasbihChannel.attach(engineBridge.applicationRegistrar.messenger())
    // «المزامنة» through the reader's iCloud.
    ICloudSyncChannel.attach(engineBridge.applicationRegistrar.messenger())
    // «الساعة»: today's portion and the dhikr to the Apple Watch app.
    WatchChannel.attach(engineBridge.applicationRegistrar.messenger())
    // «مشاركة كمقطع فيديو»: the reel's encoder.
    VideoEncoderChannel.attach(engineBridge.applicationRegistrar.messenger())
    // Siri / Spotlight App Shortcuts (AppShortcuts.swift).
    ShortcutsChannel.attach(engineBridge.applicationRegistrar.messenger())
    // The recitation's Live Activity (LiveActivityChannel.swift).
    LiveActivityChannel.attach(engineBridge.applicationRegistrar.messenger())
    // The recitation's gaps in the background (KeepAliveChannel below).
    KeepAliveChannel.attach(engineBridge.applicationRegistrar.messenger())
    // «مواقيت الصلاة»: one coarse position and the full adhan in the app.
    PrayerChannel.attach(engineBridge.applicationRegistrar.messenger())
    // MetricKit's crash reports, kept for the consented crash reporting.
    DiagnosticsChannel.attach(engineBridge.applicationRegistrar.messenger())
    // CarPlay may have started the app first: the phone's view controller
    // then adopted the launch engine CarPlay set up (CarPlaySceneDelegate
    // .swift), whose plugins and car channel are already registered.
    if engineBridge.pluginRegistry.hasPlugin(CarPlayBridge.pluginKey) { return }
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    CarPlayBridge.shared.attach(engineBridge.applicationRegistrar.messenger())
  }
}

/// «المسبحة»'s channel (`app.tibyan/tasbih`): the bundled bead sounds, and the
/// volume buttons counting while the misbaha asks. iOS tells an app of a
/// volume press only through the output volume changing, so the volume is
/// set back each time through a hidden system volume view (which also keeps
/// the volume HUD away), and kept off both ends so a press always moves it.
final class TasbihChannel: NSObject {
  private static var shared: TasbihChannel?
  private let channel: FlutterMethodChannel
  /// A few players of each sound, by its asset, so quick counts overlap.
  private var players: [String: [AVAudioPlayer]] = [:]
  private var next = 0
  private static let clickAsset = "assets/tasbih/click.wav"
  private var observing = false
  private var resetting = false
  private var level: Float = 0.5
  private lazy var volumeView: MPVolumeView = {
    let v = MPVolumeView(frame: CGRect(x: -100, y: -100, width: 10, height: 10))
    v.alpha = 0.01
    v.isUserInteractionEnabled = false
    return v
  }()

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let c = FlutterMethodChannel(name: "app.tibyan/tasbih", binaryMessenger: messenger)
    let me = TasbihChannel(channel: c)
    c.setMethodCallHandler { call, result in me.handle(call, result) }
    shared = me
  }

  private init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  private func handle(_ call: FlutterMethodCall, _ result: FlutterResult) {
    switch call.method {
    case "click":
      play(TasbihChannel.clickAsset)
      result(nil)
    case "play":
      if let asset = call.arguments as? String { play(asset) }
      result(nil)
    case "preload":
      for asset in (call.arguments as? [String]) ?? [] { _ = load(asset) }
      result(nil)
    case "setVolumeKeys":
      setVolumeKeys((call.arguments as? Bool) ?? false)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// The players of a bundled sound, made (and readied) on first use.
  private func load(_ asset: String) -> [AVAudioPlayer] {
    if let ready = players[asset] { return ready }
    // Only the misbaha's own bundled sounds.
    guard asset.hasPrefix("assets/tasbih/"), !asset.contains("..") else { return [] }
    let key = FlutterDartProject.lookupKey(forAsset: asset)
    guard let path = Bundle.main.path(forResource: key, ofType: nil) else { return [] }
    let url = URL(fileURLWithPath: path)
    let made = (0..<(asset == TasbihChannel.clickAsset ? 3 : 2)).compactMap { _ in
      try? AVAudioPlayer(contentsOf: url)
    }
    made.forEach { $0.prepareToPlay() }
    players[asset] = made
    return made
  }

  private func play(_ asset: String) {
    let ready = load(asset)
    guard !ready.isEmpty else { return }
    let p = ready[next % ready.count]
    next += 1
    p.currentTime = 0
    p.play()
  }

  private var slider: UISlider? {
    volumeView.subviews.compactMap { $0 as? UISlider }.first
  }

  private func setVolume(_ v: Float) {
    resetting = true
    slider?.value = v
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { self.resetting = false }
  }

  private func setVolumeKeys(_ on: Bool) {
    let session = AVAudioSession.sharedInstance()
    if on && !observing {
      try? session.setActive(true)
      let window = UIApplication.shared.connectedScenes
        .compactMap { ($0 as? UIWindowScene)?.windows.first { $0.isKeyWindow } }.first
      window?.addSubview(volumeView)
      level = min(max(session.outputVolume, 0.1), 0.9)
      if level != session.outputVolume { setVolume(level) }
      session.addObserver(self, forKeyPath: "outputVolume", options: [.new], context: nil)
      observing = true
    } else if !on && observing {
      session.removeObserver(self, forKeyPath: "outputVolume")
      volumeView.removeFromSuperview()
      observing = false
    }
  }

  override func observeValue(
    forKeyPath keyPath: String?, of object: Any?,
    change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?
  ) {
    guard keyPath == "outputVolume", !resetting else { return }
    DispatchQueue.main.async {
      self.channel.invokeMethod("volumeKey", arguments: nil)
      self.setVolume(self.level)
    }
  }
}

/// Opens this app's page in the Settings app (the tasmee asks for the
/// microphone there once it was refused).
enum AppSettingsChannel {
  private static var channel: FlutterMethodChannel?

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let c = FlutterMethodChannel(name: "app.tibyan/settings", binaryMessenger: messenger)
    c.setMethodCallHandler { call, result in
      // iOS has no public link to its Accessibility page: both open the
      // app's own page in Settings.
      guard call.method == "openAppSettings" || call.method == "openAccessibilitySettings",
        let url = URL(string: UIApplication.openSettingsURLString)
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      UIApplication.shared.open(url) { ok in result(ok) }
    }
    channel = c
  }
}

/// Saves PNG files to the Photos library («Save to Photos» of the shared
/// verse pictures), in a «Tibyan» album when the reader allows full
/// access (NSPhotoLibraryUsageDescription); with add-only access
/// (NSPhotoLibraryAddUsageDescription) they go to the library itself.
enum PhotoSaverChannel {
  private static var channel: FlutterMethodChannel?
  private static let album = "Tibyan"

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let c = FlutterMethodChannel(name: "app.tibyan/photos", binaryMessenger: messenger)
    c.setMethodCallHandler { call, result in
      guard call.method == "saveImages",
        let args = call.arguments as? [String: Any],
        let paths = args["paths"] as? [String]
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      save(paths, result)
    }
    channel = c
  }

  private static func save(_ paths: [String], _ result: @escaping FlutterResult) {
    PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
      if status == .authorized {
        saveInAlbum(paths, result)
        return
      }
      PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
        guard status == .authorized || status == .limited else {
          DispatchQueue.main.async { result(false) }
          return
        }
        PHPhotoLibrary.shared().performChanges({
          for path in paths {
            PHAssetCreationRequest.forAsset().addResource(
              with: .photo, fileURL: URL(fileURLWithPath: path), options: nil)
          }
        }) { ok, _ in
          DispatchQueue.main.async { result(ok) }
        }
      }
    }
  }

  /// The pictures, added to the «Tibyan» album (made the first time).
  private static func saveInAlbum(_ paths: [String], _ result: @escaping FlutterResult) {
    let options = PHFetchOptions()
    options.predicate = NSPredicate(format: "title = %@", album)
    let existing = PHAssetCollection.fetchAssetCollections(
      with: .album, subtype: .any, options: options
    ).firstObject
    PHPhotoLibrary.shared().performChanges({
      let albumRequest =
        existing.flatMap { PHAssetCollectionChangeRequest(for: $0) }
        ?? PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: album)
      var added: [PHObjectPlaceholder] = []
      for path in paths {
        let request = PHAssetCreationRequest.forAsset()
        request.addResource(with: .photo, fileURL: URL(fileURLWithPath: path), options: nil)
        if let placeholder = request.placeholderForCreatedAsset { added.append(placeholder) }
      }
      albumRequest.addAssets(added as NSArray)
    }) { ok, _ in
      DispatchQueue.main.async { result(ok) }
    }
  }
}

/// Keeps what the app can download or copy again out of the device's
/// backups (iCloud / Finder on iOS, Time Machine on macOS): the content.db
/// copy, the mushaf packs, the audio, the timing updates and the tasmee
/// models all live under Application Support (path_provider's
/// getApplicationSupportDirectory). Excluding the folder excludes all it
/// will hold. The reader's own data stays backed up: user.sqlite is in
/// Documents, the settings in UserDefaults.
enum BackupExclusion {
  static func apply() {
    let fm = FileManager.default
    guard var url = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
    else { return }
    try? fm.createDirectory(at: url, withIntermediateDirectories: true)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try? url.setResourceValues(values)
  }
}

/// «المزامنة» on Apple devices (`app.tibyan/icloud`, lib/core/sync/cloud/
/// icloud_store.dart): each device's sync file in the `Sync` folder of the
/// app's iCloud container, which the reader does not see in iCloud Drive.
/// A build without the iCloud capability has no container and says
/// `notInBuild`. Files not yet downloaded are asked for and read at a
/// later sync. Work runs off the main thread.
enum ICloudSyncChannel {
  static let containerId = "iCloud.app.tibyan.tibyan"
  private static let queue = DispatchQueue(label: "app.tibyan.icloud", qos: .utility)
  private static var channel: FlutterMethodChannel?

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let c = FlutterMethodChannel(name: "app.tibyan/icloud", binaryMessenger: messenger)
    c.setMethodCallHandler { call, result in
      queue.async {
        let reply: Any?
        do {
          reply = try handle(call)
        } catch {
          reply = FlutterError(code: "icloud", message: error.localizedDescription, details: nil)
        }
        DispatchQueue.main.async { result(reply) }
      }
    }
    channel = c
  }

  private static func folder() -> URL? {
    guard FileManager.default.ubiquityIdentityToken != nil,
      let root = FileManager.default.url(forUbiquityContainerIdentifier: containerId)
    else { return nil }
    let dir = root.appendingPathComponent("Sync", isDirectory: true)
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir
  }

  private static func handle(_ call: FlutterMethodCall) throws -> Any? {
    switch call.method {
    case "status":
      if FileManager.default.ubiquityIdentityToken == nil { return "noAccount" }
      return folder() == nil ? "notInBuild" : "available"
    case "readAll":
      guard let dir = folder() else { throw SyncError.unavailable }
      var out: [String: String] = [:]
      let items = try FileManager.default.contentsOfDirectory(
        at: dir, includingPropertiesForKeys: [.ubiquitousItemDownloadingStatusKey])
      for url in items {
        let name = url.lastPathComponent
        if name.hasPrefix("."), name.hasSuffix(".icloud") {
          // Not downloaded yet: asked for now, read at a later sync.
          let real = String(name.dropFirst().dropLast(".icloud".count))
          try? FileManager.default.startDownloadingUbiquitousItem(
            at: dir.appendingPathComponent(real))
          continue
        }
        guard name.hasPrefix("tibyan-sync-"), name.hasSuffix(".json") else { continue }
        let status = try? url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey])
          .ubiquitousItemDownloadingStatus
        if status != nil, status != .current {
          try? FileManager.default.startDownloadingUbiquitousItem(at: url)
        }
        if let text = coordinatedRead(url) { out[name] = text }
      }
      return out
    case "write":
      guard let dir = folder() else { throw SyncError.unavailable }
      guard let args = call.arguments as? [String: Any],
        let name = args["name"] as? String, let content = args["content"] as? String,
        name.hasPrefix("tibyan-sync-"), !name.contains("/")
      else { throw SyncError.badArguments }
      let url = dir.appendingPathComponent(name)
      var coordError: NSError?
      var writeError: Error?
      NSFileCoordinator(filePresenter: nil).coordinate(
        writingItemAt: url, options: .forReplacing, error: &coordError
      ) { target in
        do { try Data(content.utf8).write(to: target, options: .atomic) } catch {
          writeError = error
        }
      }
      if let e = coordError ?? writeError { throw e }
      return nil
    case "deleteAll":
      guard let dir = folder() else { throw SyncError.unavailable }
      let items = try FileManager.default.contentsOfDirectory(
        at: dir, includingPropertiesForKeys: nil)
      for url in items {
        var coordError: NSError?
        var removeError: Error?
        NSFileCoordinator(filePresenter: nil).coordinate(
          writingItemAt: url, options: .forDeleting, error: &coordError
        ) { target in
          do { try FileManager.default.removeItem(at: target) } catch { removeError = error }
        }
        if let e = coordError ?? removeError { throw e }
      }
      return nil
    case "listFiles":
      let dir = try photoFolder(call)
      let items = (try? FileManager.default.contentsOfDirectory(
        at: dir, includingPropertiesForKeys: nil)) ?? []
      return items.compactMap { url -> String? in
        var name = url.lastPathComponent
        if name.hasPrefix("."), name.hasSuffix(".icloud") {
          name = String(name.dropFirst().dropLast(".icloud".count))
        }
        return isPhotoName(name) ? name : nil
      }
    case "writeFile":
      let dir = try photoFolder(call)
      guard let args = call.arguments as? [String: Any],
        let name = args["name"] as? String, isPhotoName(name),
        let bytes = args["bytes"] as? FlutterStandardTypedData
      else { throw SyncError.badArguments }
      let url = dir.appendingPathComponent(name)
      var coordError: NSError?
      var writeError: Error?
      NSFileCoordinator(filePresenter: nil).coordinate(
        writingItemAt: url, options: .forReplacing, error: &coordError
      ) { target in
        do { try bytes.data.write(to: target, options: .atomic) } catch { writeError = error }
      }
      if let e = coordError ?? writeError { throw e }
      return nil
    case "readFile":
      let dir = try photoFolder(call)
      guard let args = call.arguments as? [String: Any],
        let name = args["name"] as? String, isPhotoName(name)
      else { throw SyncError.badArguments }
      let url = dir.appendingPathComponent(name)
      let status = try? url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey])
        .ubiquitousItemDownloadingStatus
      if !FileManager.default.fileExists(atPath: url.path) || (status != nil && status != .current)
      {
        // Not on this device yet: asked for now, read at a later try.
        try? FileManager.default.startDownloadingUbiquitousItem(at: url)
        return nil
      }
      var data: Data?
      var coordError: NSError?
      NSFileCoordinator(filePresenter: nil).coordinate(
        readingItemAt: url, options: [], error: &coordError
      ) { target in
        data = try? Data(contentsOf: target)
      }
      return data.map { FlutterStandardTypedData(bytes: $0) }
    case "deleteFile":
      let dir = try photoFolder(call)
      guard let args = call.arguments as? [String: Any],
        let name = args["name"] as? String, isPhotoName(name)
      else { throw SyncError.badArguments }
      // The file, or its placeholder while it is not downloaded.
      let placeholder = dir.appendingPathComponent(".\(name).icloud")
      let url = FileManager.default.fileExists(atPath: placeholder.path)
        ? placeholder : dir.appendingPathComponent(name)
      guard FileManager.default.fileExists(atPath: url.path) else { return nil }
      var coordError: NSError?
      var removeError: Error?
      NSFileCoordinator(filePresenter: nil).coordinate(
        writingItemAt: url, options: .forDeleting, error: &coordError
      ) { target in
        do { try FileManager.default.removeItem(at: target) } catch { removeError = error }
      }
      if let e = coordError ?? removeError { throw e }
      return nil
    default:
      return FlutterMethodNotImplemented
    }
  }

  private static func coordinatedRead(_ url: URL) -> String? {
    var text: String?
    var coordError: NSError?
    NSFileCoordinator(filePresenter: nil).coordinate(
      readingItemAt: url, options: [], error: &coordError
    ) { target in
      text = try? String(contentsOf: target, encoding: .utf8)
    }
    return text
  }

  /// `Sync/qibla`: the rooms' photos of «أماكني», apart from the sync files.
  private static func photoFolder(_ call: FlutterMethodCall) throws -> URL {
    guard let dir = folder() else { throw SyncError.unavailable }
    guard let args = call.arguments as? [String: Any], args["folder"] as? String == "qibla"
    else { throw SyncError.badArguments }
    let sub = dir.appendingPathComponent("qibla", isDirectory: true)
    try? FileManager.default.createDirectory(at: sub, withIntermediateDirectories: true)
    return sub
  }

  /// A photo's name: `<uuid>.jpg`, nothing else.
  private static func isPhotoName(_ name: String) -> Bool {
    name.range(
      of: "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\\.jpg$",
      options: .regularExpression) != nil
  }

  enum SyncError: LocalizedError {
    case unavailable, badArguments
    var errorDescription: String? {
      switch self {
      case .unavailable: return "iCloud is not available"
      case .badArguments: return "bad arguments"
      }
    }
  }
}

/// «الساعة» (`app.tibyan/watch`): what the Apple Watch app shows (today's
/// portion from the khatma widget keys, the current dhikr) goes to it as the
/// WatchConnectivity application context; counts made on the watch come back
/// as user info (queued, delivered even if the app was closed) and join the
/// misbaha's pending counts, like the home screen widget's (docs/WATCH.md).
final class WatchChannel: NSObject, WCSessionDelegate {
  private static var shared: WatchChannel?
  private static let group = "group.app.tibyan.tibyan"
  private static let pendingKey = "tasbih_pending"
  private let tasbih: FlutterMethodChannel
  /// Kept across launches so a dhikr update never drops the portion.
  private var context =
    UserDefaults.standard.dictionary(forKey: "watch_context") as? [String: String] ?? [:]

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let me = WatchChannel(
      tasbih: FlutterMethodChannel(name: "app.tibyan/tasbih", binaryMessenger: messenger))
    shared = me
    FlutterMethodChannel(name: "app.tibyan/watch", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "push", let entries = call.arguments as? [String: String] else {
          result(FlutterMethodNotImplemented)
          return
        }
        me.push(entries)
        result(nil)
      }
    guard WCSession.isSupported() else { return }
    WCSession.default.delegate = me
    WCSession.default.activate()
  }

  private init(tasbih: FlutterMethodChannel) {
    self.tasbih = tasbih
  }

  private func push(_ entries: [String: String]) {
    // A new set of days replaces the old ones; the tap links stay on the phone.
    if entries["days"] != nil {
      context = context.filter { k, _ in
        !k.hasPrefix("portion_") && !k.hasPrefix("ref_")
      }
    }
    for (k, v) in entries where !k.hasPrefix("uri_") { context[k] = v }
    UserDefaults.standard.set(context, forKey: "watch_context")
    send()
  }

  private func send() {
    guard WCSession.isSupported() else { return }
    let s = WCSession.default
    guard s.activationState == .activated, s.isPaired, s.isWatchAppInstalled else { return }
    try? s.updateApplicationContext(context)
  }

  func session(
    _ session: WCSession, activationDidCompleteWith state: WCSessionActivationState,
    error: Error?
  ) {
    if state == .activated { DispatchQueue.main.async { self.send() } }
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    // The reader switched watches: talk to the new one.
    session.activate()
  }

  func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
    guard let n = userInfo["tasbih_add"] as? Int, n > 0 else { return }
    DispatchQueue.main.async {
      let d = UserDefaults(suiteName: WatchChannel.group)
      d?.set((d?.integer(forKey: WatchChannel.pendingKey) ?? 0) + n, forKey: WatchChannel.pendingKey)
      self.tasbih.invokeMethod("pendingAdded", arguments: nil)
    }
  }
}

/// One Spotlight item for the app itself. The home-screen name follows the
/// system language («تبيان» in Arabic, «Tibyan» otherwise); this item makes
/// both names and the usual search words match in every language. Indexed once per app build.
enum AppSearchIndex {
  private static let itemId = "app.tibyan.tibyan.spotlight.app"
  private static let doneKey = "tibyanSpotlightIndexedBuild"

  static func register() {
    let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0"
    let defaults = UserDefaults.standard
    guard defaults.string(forKey: doneKey) != build, CSSearchableIndex.isIndexingAvailable()
    else { return }
    let attributes = CSSearchableItemAttributeSet(contentType: .application)
    attributes.title = "تبيان — Tibyan"
    attributes.alternateNames = ["تبيان", "تبيان - القرآن الكريم", "Tibyan"]
    attributes.contentDescription = "تبيان - القرآن الكريم – Tibyan Quran"
    attributes.keywords = [
      "Tibyan", "Quran", "Koran", "Mushaf", "قرآن", "مصحف", "تبيان", "القرآن الكريم",
    ]
    let item = CSSearchableItem(
      uniqueIdentifier: itemId, domainIdentifier: "app.tibyan.tibyan.app",
      attributeSet: attributes)
    item.expirationDate = .distantFuture
    CSSearchableIndex.default().indexSearchableItems([item]) { error in
      if let error {
        NSLog("TibyanSpotlight: indexing failed: \(error.localizedDescription)")
      } else {
        defaults.set(build, forKey: doneKey)
        NSLog("TibyanSpotlight: indexed app item (build \(build))")
      }
    }
  }
}

/// `app.tibyan/keep_alive` (lib/features/audio/keep_alive.dart): while the
/// recitation is between two sounds in the background (the silence between
/// repetitions, the next surah's file loading), nothing plays, and iOS
/// suspends an app whose audio stopped: the Dart timer or load that would
/// start the sound again never runs. A background task keeps the app
/// running for that gap (iOS allows about 30 s; the longest silence is 20 s).
/// `begin` returns a task id, `end(id)` ends it; iOS ending it first is fine.
enum KeepAliveChannel {
  private static var channel: FlutterMethodChannel?
  private static var tasks: [Int: UIBackgroundTaskIdentifier] = [:]
  private static var nextId = 0

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let c = FlutterMethodChannel(name: "app.tibyan/keep_alive", binaryMessenger: messenger)
    c.setMethodCallHandler { call, result in
      switch call.method {
      case "begin":
        nextId += 1
        let id = nextId
        let task = UIApplication.shared.beginBackgroundTask(withName: "recitation-gap") {
          end(id)
        }
        if task == .invalid { return result(nil) }
        tasks[id] = task
        result(id)
      case "end":
        if let id = call.arguments as? Int { end(id) }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    channel = c
  }

  private static func end(_ id: Int) {
    guard let task = tasks.removeValue(forKey: id) else { return }
    UIApplication.shared.endBackgroundTask(task)
  }
}

/// `app.tibyan/diagnostics` (lib/core/crash/native_diagnostics.dart):
/// MetricKit delivers the system's crash and hang reports on a later launch,
/// including crashes that happened before or outside the crash reporter.
/// The JSON payloads are kept in Caches (at most 10), and handed to Dart,
/// which sends them only if the reader agreed to crash reports and deletes
/// them either way. Nothing leaves the device from here.
final class DiagnosticsChannel: NSObject, MXMetricManagerSubscriber {
  private static var shared: DiagnosticsChannel?
  private static let limit = 10

  private static var folder: URL? {
    guard let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
    else { return nil }
    let dir = caches.appendingPathComponent("metrickit", isDirectory: true)
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir
  }

  static func attach(_ messenger: FlutterBinaryMessenger) {
    if shared == nil {
      let me = DiagnosticsChannel()
      shared = me
      MXMetricManager.shared.add(me)
    }
    FlutterMethodChannel(name: "app.tibyan/diagnostics", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "take" else { return result(FlutterMethodNotImplemented) }
        result(take())
      }
  }

  /// The kept payloads (JSON text), removed from the device.
  private static func take() -> [String] {
    guard let dir = folder,
      let files = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)
    else { return [] }
    var out: [String] = []
    for f in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
      if let text = try? String(contentsOf: f, encoding: .utf8) { out.append(text) }
      try? FileManager.default.removeItem(at: f)
    }
    return out
  }

  func didReceive(_ payloads: [MXDiagnosticPayload]) {
    guard let dir = Self.folder else { return }
    for p in payloads {
      let name = "\(Int(Date().timeIntervalSince1970 * 1000))-\(UUID().uuidString).json"
      try? p.jsonRepresentation().write(to: dir.appendingPathComponent(name))
    }
    // Only the newest are kept.
    if let files = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil),
      files.count > Self.limit
    {
      for f in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent })
        .prefix(files.count - Self.limit)
      {
        try? FileManager.default.removeItem(at: f)
      }
    }
  }
}

/// «مواقيت الصلاة»'s channel (`app.tibyan/prayer`): one coarse position
/// for «حدّد موقعي» (when in use, reduced accuracy, a single fix; never
/// tracked), and the full adhan played in the app when the reader taps the
/// alert or the app is in front. The alert itself is a plain scheduled
/// notification whose sound is the short cut in Library/Sounds.
final class PrayerChannel: NSObject, CLLocationManagerDelegate {
  private static var shared: PrayerChannel?
  private let channel: FlutterMethodChannel
  private var manager: CLLocationManager?
  private var pending: FlutterResult?
  private var player: AVQueuePlayer?
  private var endObserver: NSObjectProtocol?

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let c = FlutterMethodChannel(name: "app.tibyan/prayer", binaryMessenger: messenger)
    let me = PrayerChannel(channel: c)
    c.setMethodCallHandler { call, result in me.handle(call, result) }
    shared = me
  }

  private init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "locate":
      locate(
        ask: args?["ask"] as? Bool ?? true, precise: args?["precise"] as? Bool ?? false, result)
    case "play":
      play((args?["files"] as? [String]) ?? [], volume: Float(args?["volume"] as? Double ?? 0.7))
      result(nil)
    case "stop":
      stop()
      result(nil)
    case "loginItem":
      result(PrayerChannel.loginItem(args?["on"] as? Bool ?? false))
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: Location

  /// One position. `ask`: the permission may be asked for (false: none
  /// given yet → nil, no prompt). `precise` («أماكني»): about 100 m instead
  /// of the reduced accuracy prayer times need (still reduced when the
  /// reader turned «Precise Location» off). The reply has its accuracy.
  private func locate(ask: Bool, precise: Bool, _ result: @escaping FlutterResult) {
    pending?(nil)
    pending = result
    let m = manager ?? CLLocationManager()
    manager = m
    m.delegate = self
    m.desiredAccuracy = precise ? kCLLocationAccuracyHundredMeters : kCLLocationAccuracyReduced
    switch m.authorizationStatus {
    case .notDetermined:
      if ask { m.requestWhenInUseAuthorization() } else { finish(nil) }
    case .denied, .restricted:
      finish(nil)
    default:
      m.requestLocation()
    }
  }

  func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
    guard pending != nil else { return }
    switch m.authorizationStatus {
    case .notDetermined: return
    case .denied, .restricted: finish(nil)
    default: m.requestLocation()
    }
  }

  func locationManager(_ m: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    finish(locations.last)
  }

  func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {
    finish(nil)
  }

  private func finish(_ l: CLLocation?) {
    let r = pending
    pending = nil
    guard let r = r else { return }
    if let l = l {
      var reply: [String: Double] = ["lat": l.coordinate.latitude, "lon": l.coordinate.longitude]
      if l.horizontalAccuracy >= 0 { reply["accuracy"] = l.horizontalAccuracy }
      r(reply)
    } else {
      r(nil)
    }
  }

  // MARK: The adhan in the app

  /// In-app only: the player's own volume (alerts follow the system's).
  private func play(_ files: [String], volume: Float) {
    stop(report: false)
    let items = files.compactMap { f -> AVPlayerItem? in
      let url = f.hasPrefix("http") ? URL(string: f) : URL(fileURLWithPath: f)
      return url.map { AVPlayerItem(url: $0) }
    }
    guard let last = items.last else { return }
    let p = AVQueuePlayer(items: items)
    p.volume = max(0, min(1, volume))
    player = p
    endObserver = NotificationCenter.default.addObserver(
      forName: .AVPlayerItemDidPlayToEndTime, object: last, queue: .main
    ) { [weak self] _ in self?.stop() }
    p.play()
    channel.invokeMethod("playing", arguments: true)
  }

  private func stop(report: Bool = true) {
    if let o = endObserver { NotificationCenter.default.removeObserver(o) }
    endObserver = nil
    if player != nil {
      player?.pause()
      player = nil
      if report { channel.invokeMethod("playing", arguments: false) }
    }
  }

  /// iOS has no login items.
  static func loginItem(_ on: Bool) -> Bool { false }
}
