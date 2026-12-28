// The actions widget: four buttons for what is done most, in an extension
// of its own (iOS 17 / macOS 14, where a widget's button can run an intent).
//
//   continue reading, listen, search: open the app on that screen
//   today's portion read: does NOT open the app. The intent queues
//   `portion_done` in the App Group and the widget shows it done; the app
//   marks the portion read the next time it runs (home_widget_sync.dart,
//   `takePending`).

import AppIntents
import SwiftUI
import WidgetKit

struct MarkPortionDoneIntent: AppIntent {
  static var title: LocalizedStringResource = "Mark today's portion read"

  func perform() async throws -> some IntentResult {
    WidgetStore.queue("portion_done")
    WidgetStore.defaults?.set(WidgetStore.dayKey(Date()), forKey: "done_day")
    WidgetCenter.shared.reloadTimelines(ofKind: "TibyanActionsWidget")
    return .result()
  }
}

struct ActionsEntry: TimelineEntry {
  let date: Date
  let title: String
  let portion: String
  let hasPortion: Bool
  let done: Bool
  var variant = "handasi_light"
  /// The widget gallery's snapshot: show the bundled preview picture.
  var isPreview = false
}

private func actionsEntry(for date: Date, variant: String = "handasi_light") -> ActionsEntry {
  let data = WidgetStore.defaults
  let key = WidgetStore.dayKey(date)
  let portion = data?.string(forKey: "portion_\(key)")
  return ActionsEntry(
    date: date,
    title: data?.string(forKey: "title") ?? WidgetStore.text("تبيان", "Tibyan"),
    portion: portion ?? data?.string(forKey: "idle") ?? "",
    hasPortion: portion != nil,
    done: data?.string(forKey: "done_day") == key,
    variant: variant
  )
}

struct ActionsProvider: AppIntentTimelineProvider {
  func placeholder(in context: Context) -> ActionsEntry {
    ActionsEntry(date: Date(), title: "تبيان", portion: "", hasPortion: true, done: false)
  }

  func snapshot(for configuration: WidgetLookIntent, in context: Context) async -> ActionsEntry {
    if context.isPreview {
      return ActionsEntry(
        date: Date(), title: "تبيان", portion: "الكهف ص ٢٩٣–٣٠٢", hasPortion: true, done: false,
        variant: configuration.variant, isPreview: true)
    }
    return actionsEntry(for: Date(), variant: configuration.variant)
  }

  // Now, then again at midnight (a new day's portion, the done mark cleared).
  func timeline(for configuration: WidgetLookIntent, in context: Context) async -> Timeline<ActionsEntry> {
    let midnight = Calendar.current.startOfDay(
      for: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date())
    return Timeline(
      entries: [actionsEntry(for: Date(), variant: configuration.variant)], policy: .after(midnight))
  }
}

private let paper = Color(red: 0.96, green: 0.93, blue: 0.87)
private let gold = Color(red: 0.72, green: 0.57, blue: 0.24)

private struct ActionLabel: View {
  let symbol: String
  let text: String
  var tint: Color = paper

  var body: some View {
    VStack(spacing: 4) {
      Image(systemName: symbol).font(.title3)
      Text(text).font(.caption2).lineLimit(1).minimumScaleFactor(0.7)
    }
    .foregroundColor(tint)
    .frame(maxWidth: .infinity, minHeight: 52)
    .background(Color.white.opacity(0.12))
    .clipShape(RoundedRectangle(cornerRadius: 12))
  }
}

private func open(_ action: String, symbol: String, text: String) -> some View {
  Link(destination: URL(string: "tibyan://action/\(action)?homeWidget")!) {
    ActionLabel(symbol: symbol, text: text)
  }
}

struct ActionsView: View {
  var entry: ActionsEntry
  @Environment(\.widgetFamily) private var family

  private var doneButton: some View {
    Button(intent: MarkPortionDoneIntent()) {
      ActionLabel(
        symbol: entry.done ? "checkmark.circle.fill" : "checkmark.circle",
        text: entry.done
          ? WidgetStore.text("تم", "Done") : WidgetStore.text("قرأت الورد", "Read"),
        tint: entry.done ? gold : paper)
    }
    .buttonStyle(.plain)
    // Nothing to mark when no portion is due today, or it is already marked.
    .disabled(!entry.hasPortion || entry.done)
  }

  private var buttons: [AnyView] {
    [
      AnyView(open("continue", symbol: "book", text: WidgetStore.text("تابع", "Continue"))),
      AnyView(open("listen", symbol: "play.circle", text: WidgetStore.text("استماع", "Listen"))),
      AnyView(open("search", symbol: "magnifyingglass", text: WidgetStore.text("بحث", "Search"))),
      AnyView(doneButton),
    ]
  }

  var body: some View {
    #if os(iOS)
    if family == .accessoryCircular {
      // Lock screen: one tap to listen from where the reader stopped.
      Link(destination: URL(string: "tibyan://action/listen?homeWidget")!) {
        ZStack {
          AccessoryWidgetBackground()
          Image(systemName: "play.fill").font(.title3)
        }
      }
      .containerBackground(.clear, for: .widget)
    } else {
      homeBody
    }
    #else
    homeBody
    #endif
  }

  private func link(_ action: String) -> LookTap {
    let url = URL(string: "tibyan://action/\(action)?homeWidget")!
    // A small widget takes no Link: its tiles open through an intent.
    return family == .systemSmall ? .open(url) : .link(url)
  }

  private var lookTaps: [String: LookTap] {
    [
      "t0": link("continue"), "t1": link("listen"), "t2": link("search"),
      // Nothing to mark when no portion is due today, or it is already
      // marked: the tile then does nothing, as on Android.
      "t3": entry.hasPortion && !entry.done
        ? .intent(MarkPortionDoneIntent()) : .intent(NothingIntent()),
    ]
  }

  @ViewBuilder private var homeBody: some View {
    if entry.isPreview, let shape = family.previewShape {
      WidgetPreviewPicture(name: "widget_preview_actions_\(shape)")
    } else if let spec = LookSpec.load(
      face: entry.done ? "actionsDone" : "actions",
      shape: family == .systemSmall ? .small : .medium, variant: entry.variant)
    {
      LookCanvas(spec: spec, texts: [:], taps: lookTaps)
        .containerBackground(for: .widget) { LookGround(spec: spec) }
    } else {
      plainBody
    }
  }

  private var plainBody: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(entry.title)
        .font(.caption.bold())
        .foregroundColor(gold)
        .lineLimit(1)
      if family != .systemSmall && !entry.portion.isEmpty {
        Text(entry.portion).font(.footnote).foregroundColor(paper).lineLimit(1)
      }
      if family == .systemSmall {
        VStack(spacing: 6) {
          HStack(spacing: 6) { buttons[0]; buttons[1] }
          HStack(spacing: 6) { buttons[2]; buttons[3] }
        }
      } else {
        HStack(spacing: 8) { ForEach(0..<4, id: \.self) { buttons[$0] } }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .padding(14)
    .containerBackground(Color(red: 0.07, green: 0.25, blue: 0.19), for: .widget)
  }
}

// The lock screen's circular widget exists on iOS only.
#if os(iOS)
private let families: [WidgetFamily] = [.systemSmall, .systemMedium, .accessoryCircular]
#else
private let families: [WidgetFamily] = [.systemSmall, .systemMedium]
#endif

struct TibyanActionsWidget: Widget {
  // Must match PluginHomeWidgetSync.iosActionsKind.
  let kind = "TibyanActionsWidget"

  var body: some WidgetConfiguration {
    AppIntentConfiguration(kind: kind, intent: WidgetLookIntent.self, provider: ActionsProvider()) {
      entry in
      ActionsView(entry: entry)
        .environment(\.layoutDirection, WidgetStore.direction)
    }
    .contentMarginsDisabled()
    .configurationDisplayName("تبيان: اختصارات")
    .description("متابعة القراءة، الاستماع، البحث، وتسجيل ورد اليوم")
    .supportedFamilies(families)
  }
}

// «المسبحة» (iOS 17+, macOS 14+): the dhikr being counted, today's count of
// it, and a button whose intent counts without opening the app. The count
// waits in `tasbih_pending` in the App Group until the app adds it to its
// log (tasbih_platform.dart, `takePending`); the dhikr opens the misbaha.
struct CountTasbihIntent: AppIntent {
  static var title: LocalizedStringResource = "Count"

  func perform() async throws -> some IntentResult {
    let d = WidgetStore.defaults
    d?.set((d?.integer(forKey: "tasbih_pending") ?? 0) + 1, forKey: "tasbih_pending")
    WidgetCenter.shared.reloadTimelines(ofKind: "TibyanTasbihWidget")
    return .result()
  }
}

struct TasbihEntry: TimelineEntry {
  let date: Date
  let dhikr: String
  let count: Int
  /// «٢/٤ – ١٢/٣٣» for a dhikr said in stages.
  var stage: String? = nil
  var variant = "handasi_light"
  /// The widget gallery's snapshot: show the bundled preview picture.
  var isPreview = false
}

/// For a dhikr said in stages (`tasbih_stages`: `33,33,33,1`), the stage
/// and the count in it as the widget counts.
private func stageLabel() -> String? {
  let d = WidgetStore.defaults
  let stages = (d?.string(forKey: "tasbih_stages") ?? "")
    .split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
  guard !stages.isEmpty else { return nil }
  let total = stages.reduce(0, +)
  var at = ((d?.integer(forKey: "tasbih_round") ?? 0)
    + (d?.integer(forKey: "tasbih_pending") ?? 0)) % total
  var i = 0
  while at >= stages[i] {
    at -= stages[i]
    i += 1
  }
  return "\(digits(i + 1))/\(digits(stages.count)) – \(digits(at))/\(digits(stages[i]))"
}

private func tasbihEntry(variant: String = "handasi_light") -> TasbihEntry {
  let d = WidgetStore.defaults
  let shown = Int(d?.string(forKey: "tasbih_count") ?? "") ?? 0
  return TasbihEntry(
    date: Date(),
    dhikr: d?.string(forKey: "tasbih_dhikr") ?? WidgetStore.text("المسبحة", "Tasbih"),
    count: shown + (d?.integer(forKey: "tasbih_pending") ?? 0),
    stage: stageLabel(),
    variant: variant)
}

struct TasbihProvider: AppIntentTimelineProvider {
  func placeholder(in context: Context) -> TasbihEntry {
    TasbihEntry(date: Date(), dhikr: "", count: 0)
  }

  func snapshot(for configuration: WidgetLookIntent, in context: Context) async -> TasbihEntry {
    if context.isPreview {
      return TasbihEntry(
        date: Date(), dhikr: "سُبْحَانَ اللَّهِ", count: 20,
        variant: configuration.variant, isPreview: true)
    }
    return tasbihEntry(variant: configuration.variant)
  }

  func timeline(for configuration: WidgetLookIntent, in context: Context) async -> Timeline<TasbihEntry> {
    Timeline(entries: [tasbihEntry(variant: configuration.variant)], policy: .never)
  }
}

private func digits(_ n: Int) -> String {
  let f = NumberFormatter()
  f.locale = Locale(identifier: WidgetStore.isArabic ? "ar" : "en")
  return f.string(from: NSNumber(value: n)) ?? "\(n)"
}

struct TasbihView: View {
  var entry: TasbihEntry
  @Environment(\.widgetFamily) private var family

  private var button: some View {
    Button(intent: CountTasbihIntent()) {
      Text(WidgetStore.text("عد", "Count"))
        .font(.headline)
        .foregroundColor(Color(red: 0.11, green: 0.16, blue: 0.16))
        .frame(width: 64, height: 64)
        .background(gold)
        .clipShape(Circle())
    }
    .buttonStyle(.plain)
  }

  var body: some View {
    #if os(iOS)
    if family == .accessoryCircular {
      // Lock screen: the count only.
      ZStack {
        AccessoryWidgetBackground()
        Text(entry.stage ?? digits(entry.count)).font(.title3.bold()).minimumScaleFactor(0.4)
      }
      .containerBackground(.clear, for: .widget)
    } else {
      home
    }
    #else
    home
    #endif
  }

  /// The home screen's (or the desktop's) widget.
  @ViewBuilder private var home: some View {
    if entry.isPreview, let shape = family.previewShape {
      WidgetPreviewPicture(name: "widget_preview_tasbih_\(shape)")
    } else if let spec = LookSpec.load(
      face: "tasbih", shape: family == .systemSmall ? .small : .medium, variant: entry.variant)
    {
      // The spec's `count` is the whole picture: a touch anywhere counts.
      LookCanvas(
        spec: spec,
        texts: ["dhikr": entry.dhikr, "count": entry.stage ?? digits(entry.count)],
        taps: ["count": .intent(CountTasbihIntent())]
      )
      .containerBackground(for: .widget) { LookGround(spec: spec) }
    } else {
      HStack(spacing: 10) {
        Link(destination: URL(string: "tibyan://action/tasbih?homeWidget")!) {
          VStack(alignment: .leading, spacing: 4) {
            Text(entry.dhikr).font(.footnote.bold()).foregroundColor(gold).lineLimit(2)
            Text(entry.stage ?? digits(entry.count))
              .font(.title.weight(.semibold)).foregroundColor(paper)
              .minimumScaleFactor(0.5).lineLimit(1)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        button
      }
      .padding(14)
      .containerBackground(Color(red: 0.07, green: 0.25, blue: 0.19), for: .widget)
    }
  }
}

struct TibyanTasbihWidget: Widget {
  // Must match ChannelTasbihPlatform.iosKind.
  let kind = "TibyanTasbihWidget"

  var body: some WidgetConfiguration {
    AppIntentConfiguration(kind: kind, intent: WidgetLookIntent.self, provider: TasbihProvider()) {
      entry in
      TasbihView(entry: entry)
        .environment(\.layoutDirection, WidgetStore.direction)
    }
    .contentMarginsDisabled()
    .configurationDisplayName("تبيان: المسبحة")
    .description("الذكر الذي تعدّه، وزر يعدّ دون فتح التطبيق")
    .supportedFamilies(tasbihFamilies)
  }
}

// The lock screen's circular count exists on iOS only.
#if os(iOS)
private let tasbihFamilies: [WidgetFamily] = [.systemSmall, .systemMedium, .accessoryCircular]
#else
private let tasbihFamilies: [WidgetFamily] = [.systemSmall, .systemMedium]
#endif

/// The extension's widgets: the actions and the misbaha, and on iOS the
/// recitation's live activity.
@main
struct TibyanActionsBundle: WidgetBundle {
  var body: some Widget {
    TibyanActionsWidget()
    TibyanTasbihWidget()
    #if os(iOS)
    RecitationLiveActivity()
    #endif
  }
}
