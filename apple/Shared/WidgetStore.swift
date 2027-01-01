// What the widgets share with the app: the App Group's defaults, where the
// app writes the khatma's days (home_widget on iOS, the app's own channel on
// macOS) and where a widget button that must not open the app queues its
// action for the app to apply the next time it runs.

import AppIntents
import CoreText
import Foundation
import ImageIO
import SwiftUI
import WidgetKit

enum WidgetStore {
  /// The App Group of the app and its extensions. Read from the bundle's
  /// Info.plist (`AppGroupId`), so macOS's team-prefixed group is not
  /// written into the source.
  static var groupId: String {
    (Bundle.main.object(forInfoDictionaryKey: "AppGroupId") as? String)
      ?? "group.app.tibyan.tibyan"
  }

  static var defaults: UserDefaults? { UserDefaults(suiteName: groupId) }

  /// `yyyy-MM-dd`, the day keys the app writes (`portion_2026-10-04`).
  static func dayKey(_ date: Date) -> String {
    let f = DateFormatter()
    f.calendar = Calendar(identifier: .gregorian)
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    return f.string(from: date)
  }

  /// Must match `pendingKey` in home_widget_sync.dart.
  static let pendingKey = "pending_actions"

  static func queue(_ action: String) {
    guard let d = defaults else { return }
    let now = d.string(forKey: pendingKey) ?? ""
    d.set(now.isEmpty ? action : now + "," + action, forKey: pendingKey)
  }

  /// The app's language as the app last wrote it (`lang`), else the
  /// device's: the widgets speak the app's language, not the system's.
  static var isArabic: Bool {
    let lang = defaults?.string(forKey: "lang") ?? Locale.preferredLanguages.first ?? "ar"
    return lang.hasPrefix("ar")
  }

  /// Arabic reads right to left whatever the device's language is.
  static var direction: LayoutDirection { isArabic ? .rightToLeft : .leftToRight }

  /// The widgets' few words, in the device's language.
  static func text(_ ar: String, _ en: String) -> String { isArabic ? ar : en }
}

// MARK: - The app's interface look («شكل الواجهة»)
//
// The app draws each widget's frame as a picture in the App Group
// (lib/features/home_widgets/widget_art.dart) with a spec of slots beside
// it (`wl_<face>_<shape>_<style>_<mode>`): where the day's text goes, in
// which face, size and colour. The widget lays the day's text over the
// picture, so the day rolls over without the app. Without a picture (the
// app not opened since the update) a widget keeps its plain look.


enum LookStyleChoice: String, AppEnum {
  case app, handasi, layli, makhtuta

  static var typeDisplayRepresentation: TypeDisplayRepresentation = "Look"
  static var caseDisplayRepresentations: [LookStyleChoice: DisplayRepresentation] = [
    .app: DisplayRepresentation(title: "كما في التطبيق / As in the app"),
    .handasi: DisplayRepresentation(title: "هندسي / Geometric"),
    .layli: DisplayRepresentation(title: "ليلي ذهبي / Golden night"),
    .makhtuta: DisplayRepresentation(title: "مخطوطة / Manuscript"),
  ]
}

enum LookModeChoice: String, AppEnum {
  case app, light, night

  static var typeDisplayRepresentation: TypeDisplayRepresentation = "Mode"
  static var caseDisplayRepresentations: [LookModeChoice: DisplayRepresentation] = [
    .app: DisplayRepresentation(title: "كما في التطبيق / As in the app"),
    .light: DisplayRepresentation(title: "فاتح / Light"),
    .night: DisplayRepresentation(title: "ليلي / Night"),
  ]
}

/// A widget's look and mode, chosen in «تعديل الأداة» (Edit Widget).
struct WidgetLookIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "شكل الودجة / Widget look"

  @Parameter(title: "الشكل / Look", default: .app)
  var style: LookStyleChoice

  @Parameter(title: "الوضع / Mode", default: .app)
  var mode: LookModeChoice

  init() {}

  /// `layli_night`: the look to show, the app's where «كما في التطبيق».
  var variant: String {
    let app = (WidgetStore.defaults?.string(forKey: "wl_app") ?? "handasi_light")
      .split(separator: "_").map(String.init)
    let s = style == .app ? app[0] : style.rawValue
    let m = mode == .app ? (app.count > 1 ? app[1] : "light") : mode.rawValue
    return "\(s)_\(m)"
  }
}

enum LookShape: String {
  case small, medium, large
}

struct LookSlot {
  let id: String
  let rect: CGRect  // in shares of the picture
  let quran: Bool
  let size: CGFloat, min: CGFloat
  let weight: Int
  let color: Color
  let track: Color?
  let center: Bool
  /// Set to the far side from the reading start.
  let end: Bool
  let lines: Int
  /// A soft shadow under words over a sky («الصلاة القادمة»).
  let shadow: Bool
}

struct LookSpec {
  let image: CGImage
  let rtl: Bool
  let slots: [LookSlot]
  let taps: [String: CGRect]

  /// The picture for [face] in [variant]; else the same style's light or
  /// night; nil when the app has drawn none.
  static func load(face: String, shape: LookShape, variant: String) -> LookSpec? {
    let style = variant.split(separator: "_").first.map(String.init) ?? "handasi"
    let night = variant.hasSuffix("night") || variant.hasSuffix("black")
    for v in [variant, "\(style)_\(night ? "night" : "light")", "handasi_light"] {
      let key = "wl_\(face)_\(shape.rawValue)_\(v)"
      guard let raw = WidgetStore.defaults?.string(forKey: key),
        let json = try? JSONSerialization.jsonObject(with: Data(raw.utf8)) as? [String: Any],
        let file = json["file"] as? String,
        let url = WidgetStore.file(file),
        let source = CGImageSourceCreateWithURL(url as CFURL, nil),
        let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
      else { continue }
      let slots = (json["slots"] as? [[String: Any]] ?? []).map { s in
        LookSlot(
          id: s["id"] as? String ?? "",
          rect: CGRect(
            x: s["x"] as? Double ?? 0, y: s["y"] as? Double ?? 0,
            width: s["w"] as? Double ?? 0, height: s["h"] as? Double ?? 0),
          quran: (s["font"] as? String) == "quran",
          size: CGFloat(s["size"] as? Double ?? 0.07),
          min: CGFloat(s["min"] as? Double ?? 0.04),
          weight: s["weight"] as? Int ?? 400,
          color: Color(hex: s["color"] as? String),
          track: (s["track"] as? String).map { Color(hex: $0) },
          center: (s["align"] as? String) == "center",
          end: (s["align"] as? String) == "end",
          lines: s["lines"] as? Int ?? 1,
          shadow: s["shadow"] as? Bool ?? false)
      }
      var taps: [String: CGRect] = [:]
      for (k, v) in json["taps"] as? [String: [Double]] ?? [:] where v.count == 4 {
        taps[k] = CGRect(x: v[0], y: v[1], width: v[2], height: v[3])
      }
      return LookSpec(image: image, rtl: json["rtl"] as? Bool ?? true, slots: slots, taps: taps)
    }
    return nil
  }
}

extension WidgetStore {
  /// A file the app wrote to the App Group (`home_widget/<name>`).
  static func file(_ name: String) -> URL? {
    guard
      let url = FileManager.default
        .containerURL(forSecurityApplicationGroupIdentifier: groupId)?
        .appendingPathComponent("home_widget/\(name)"),
      FileManager.default.fileExists(atPath: url.path)
    else { return nil }
    return url
  }

  private static var fontNames: [String: String] = [:]

  /// The PostScript name of the font the app copied as [key]
  /// (`wl_font_ui`: Changa, `wl_font_quran`: the mushaf's face),
  /// registered for this process on first use.
  static func font(_ key: String) -> String? {
    if let name = fontNames[key] { return name }
    guard let url = file("\(key).ttf"),
      let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL)
        as? [CTFontDescriptor],
      let first = descriptors.first,
      let name = CTFontDescriptorCopyAttribute(first, kCTFontNameAttribute) as? String
    else { return nil }
    CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    fontNames[key] = name
    return name
  }
}

extension WidgetStore {
  /// The khatma's [share] (0 … 1) as its star shows it: «٤٨٪» or «48%».
  static func percent(_ share: Double) -> String {
    let n = Int((Swift.min(1, Swift.max(0, share)) * 100).rounded(.down))
    guard isArabic else { return "\(n)%" }
    let digits = String(n).map { c -> Character in
      Character(UnicodeScalar(0x0660 + Int(String(c))!)!)
    }
    return String(digits) + "٪"
  }
}

extension Color {
  /// `#AARRGGBB`, as the app writes colours.
  init(hex: String?) {
    let v = UInt64((hex ?? "").dropFirst(), radix: 16) ?? 0xFFFF_FFFF
    self.init(
      .sRGB,
      red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255,
      blue: Double(v & 0xFF) / 255, opacity: Double((v >> 24) & 0xFF) / 255)
  }
}

/// A tap target over a part of the picture. [link] is for medium and
/// large widgets; a small widget takes no Link (only its one widget URL),
/// so its own buttons [open] their link through an intent.
enum LookTap {
  case link(URL)
  case open(URL)
  case intent(any AppIntent)
}

/// A tap that does nothing, so it does not fall through to the widget's
/// link (a shortcut with nothing to do now).
struct NothingIntent: AppIntent {
  static var title: LocalizedStringResource = "Nothing"
  static var isDiscoverable = false
  func perform() async throws -> some IntentResult { .result() }
}

/// The picture with the day's [texts] laid into its slots (`bar`, `ring`:
/// the progress, 0 … 1, as text) and [taps] over its buttons.
struct LookCanvas: View {
  let spec: LookSpec
  let texts: [String: String]
  var taps: [String: LookTap] = [:]

  var body: some View {
    GeometryReader { geo in
      let w = geo.size.width, h = geo.size.height
      ZStack(alignment: .topLeading) {
        ForEach(Array(spec.slots.enumerated()), id: \.offset) { _, s in
          if let t = texts[s.id], !t.isEmpty {
            slot(s, t, w: w, h: h)
          }
        }
        ForEach(Array(taps.keys.sorted()), id: \.self) { k in
          if let r = spec.taps[k], let tap = taps[k] {
            target(tap)
              .frame(width: r.width * w, height: r.height * h)
              .position(x: (r.midX) * w, y: (r.midY) * h)
          }
        }
      }
      // The spec's places are left to right as drawn.
      .environment(\.layoutDirection, .leftToRight)
    }
  }

  @ViewBuilder private func target(_ tap: LookTap) -> some View {
    let area = Color.clear.contentShape(Rectangle())
    switch tap {
    case .link(let url): Link(destination: url) { area }
    case .open(let url):
      // iOS 18 and macOS 15 open a link from a button in any widget;
      // before them a small widget's buttons fall back to its own link.
      if #available(iOS 18, macOS 15, *) {
        Button(intent: OpenURLIntent(url)) { area }.buttonStyle(.plain)
      } else {
        Link(destination: url) { area }
      }
    case .intent(let intent): Button(intent: intent) { area }.buttonStyle(.plain)
    }
  }

  @ViewBuilder private func slot(_ s: LookSlot, _ t: String, w: CGFloat, h: CGFloat) -> some View {
    let frame = CGRect(
      x: s.rect.minX * w, y: s.rect.minY * h, width: s.rect.width * w, height: s.rect.height * h)
    if s.id == "countdown" {
      // «الصلاة القادمة»: the time to the adhan (its epoch ms), run by the
      // system.
      if let ms = Double(t) {
        let size = s.size * h
        let name = WidgetStore.font("wl_font_ui")
        Text(Date(timeIntervalSince1970: ms / 1000), style: .timer)
          .font(name.map { Font.custom($0, fixedSize: size) } ?? .system(size: size))
          .fontWeight(.bold)
          .monospacedDigit()
          .foregroundColor(s.color)
          .multilineTextAlignment(textAlign(s))
          .lineLimit(1)
          .minimumScaleFactor(max(0.3, s.min / max(s.size, 0.001)))
          // The app's digits: «١:١٢:٠٥» in Arabic, whatever the system's
          // numbers are.
          .environment(
            \.locale, Locale(identifier: WidgetStore.isArabic ? "ar@numbers=arab" : "en"))
          .modifier(SkyShadow(on: s.shadow))
          .frame(width: frame.width, height: frame.height, alignment: frameAlign(s))
          .position(x: frame.midX, y: frame.midY)
      }
    } else if s.id == "ring" {
      // The wird's share around its star, from the top.
      let v = CGFloat(Double(t) ?? 0).clamped
      let line = frame.width * 0.055
      ZStack {
        Circle().stroke(s.track ?? .clear, lineWidth: line)
        Circle().trim(from: 0, to: v)
          .stroke(s.color, style: StrokeStyle(lineWidth: line, lineCap: .round))
          .rotationEffect(.degrees(-90))
      }
      .padding(line / 2)
      .frame(width: frame.width, height: frame.height)
      .position(x: frame.midX, y: frame.midY)
    } else if s.id == "bar" {
      let v = CGFloat(Double(t) ?? 0).clamped
      ZStack(alignment: spec.rtl ? .trailing : .leading) {
        Capsule().fill(s.track ?? .clear)
        Capsule().fill(s.color).frame(width: frame.width * v)
      }
      .frame(width: frame.width, height: frame.height)
      .position(x: frame.midX, y: frame.midY)
    } else {
      let size = s.size * h
      let name = WidgetStore.font(s.quran ? "wl_font_quran" : "wl_font_ui")
      styled(t)
        .font(name.map { Font.custom($0, fixedSize: size) } ?? .system(size: size))
        .fontWeight(s.weight >= 700 ? .bold : s.weight >= 600 ? .semibold : .regular)
        .foregroundColor(s.color)
        .multilineTextAlignment(textAlign(s))
        .lineLimit(s.lines)
        .minimumScaleFactor(max(0.3, s.min / max(s.size, 0.001)))
        .modifier(SkyShadow(on: s.shadow))
        .environment(\.layoutDirection, spec.rtl ? .rightToLeft : .leftToRight)
        .frame(width: frame.width, height: frame.height, alignment: frameAlign(s))
        .position(x: frame.midX, y: frame.midY)
    }
  }
}

extension LookCanvas {
  /// The slot's side as drawn (the frame's own direction follows the
  /// reading side).
  fileprivate func frameAlign(_ s: LookSlot) -> Alignment {
    if s.center { return .center }
    // The start is the right in Arabic; `end` is the other side.
    return (spec.rtl != s.end) ? .trailing : .leading
  }

  fileprivate func textAlign(_ s: LookSlot) -> TextAlignment {
    s.center ? .center : (s.end ? .trailing : .leading)
  }

  /// [t] with its `**…**` parts bold (the names among the prayers after
  /// the next).
  fileprivate func styled(_ t: String) -> Text {
    let parts = t.components(separatedBy: "**")
    guard parts.count > 1 else { return Text(t) }
    var out = Text("")
    for (i, p) in parts.enumerated() where !p.isEmpty {
      out = out + (i % 2 == 1 ? Text(p).bold() : Text(p))
    }
    return out
  }
}

/// The home card's soft shadow under words over a sky.
private struct SkyShadow: ViewModifier {
  let on: Bool
  func body(content: Content) -> some View {
    if on {
      content.shadow(color: Color.black.opacity(0.35), radius: 7, x: 0, y: 2)
    } else {
      content
    }
  }
}

extension CGFloat {
  fileprivate var clamped: CGFloat { Swift.min(1, Swift.max(0, self)) }
}

/// The picture as the widget's ground, filling it.
struct LookGround: View {
  let spec: LookSpec
  var body: some View {
    Image(decorative: spec.image, scale: 1).resizable()
  }
}

// MARK: - The widget gallery's pictures
//
// WidgetKit draws the gallery's previews from the provider's snapshot
// (`context.isPreview`) and has no still-picture setting like Android's
// `previewImage`. Each extension therefore bundles a rendered picture of
// every home-screen family (`widget_preview_<face>_<shape>`, drawn by
// test/tools/render_widgets_test.dart) and shows it for that snapshot, so
// the gallery is complete before the app has been opened once.

struct WidgetPreviewPicture: View {
  let name: String

  var body: some View {
    Image(name)
      .resizable()
      .aspectRatio(contentMode: .fill)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .clipped()
      .containerBackground(.clear, for: .widget)
  }
}

extension WidgetFamily {
  /// `small` / `medium` / `large` for the bundled previews; nil for the
  /// lock screen's families, which are drawn live with sample words.
  var previewShape: String? {
    switch self {
    case .systemSmall: return "small"
    case .systemMedium: return "medium"
    case .systemLarge: return "large"
    default: return nil
    }
  }
}
