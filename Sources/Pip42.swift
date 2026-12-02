import Foundation
import ActivityKit

let appDisplayName = "SweetFocus"
let zvGroup = "group.com.fruitfocus.app"
let zvCloud = "iCloud.com.fruitfocus.app"
func zv(_ key: String) -> String { NSLocalizedString(key, comment: "") }
let defaultGardenID = "orchard"
enum FocusLocalization {
 static let base = "en-US"
 static let markets = [
  "en-US", "en-GB", "en-CA", "fr-CA", "en-AU", "de-DE", "fr-FR", "it-IT",
  "nl-NL", "ja-JP", "ko-KR", "sv-SE", "da-DK", "nb-NO", "fi-FI", "pt-BR"
 ]
 static let localizations = markets + ["en", "de", "fr"]
 private static let languageCodes = Set(localizations.compactMap {
  Locale.Language(identifier: $0).languageCode
 })

 private static func supportedPreference(in languages: [String]) -> String? {
  languages.first { identifier in
   guard let code = Locale.Language(identifier: identifier).languageCode else { return false }
   return languageCodes.contains(code)
  }
 }

 static func language(for preferences: [String]) -> String {
  guard let match = supportedPreference(in: preferences) else { return base }
  return Bundle.preferredLocalizations(from: localizations, forPreferences: [match]).first ?? base
 }

 static func formatLocale(preferences: [String], regionSettings: Locale) -> Locale {
  guard let match = supportedPreference(in: preferences) else { return Locale(identifier: base) }
  let language = Locale.Language(identifier: match)
  var components = Locale.Components(locale: regionSettings)
  components.languageComponents.languageCode = language.languageCode
  components.languageComponents.script = language.script
  return Locale(components: components)
 }

 static var formatLocale: Locale {
  formatLocale(preferences: Locale.preferredLanguages, regionSettings: .autoupdatingCurrent)
 }

 static func countdown(_ seconds: Double) -> String {
  Duration.seconds(ceil(seconds)).formatted(
   .time(pattern: .minuteSecond(padMinuteToLength: 2)).locale(formatLocale))
 }
}

func zvf(_ key: String, _ arguments: CVarArg...) -> String {
 String(format: zv(key), locale: FocusLocalization.formatLocale, arguments: arguments)
}

let zvFruit = ["🍎", "🍊", "🍐", "🍓", "🍋", "🍇"]

enum FocusCategory: String, Codable, CaseIterable, Identifiable {
 case writing, study, creative, planning, admin, other
 var id: String { rawValue }
 var title: String { zv("category." + rawValue) }
}

struct p42: Codable, Identifiable, Equatable {
 var id: String = UUID().uuidString
 var at: Date
 var seconds: Double
 var task: String
 var kind: Int
 var interrupted: Bool?
 var plannedSeconds: Double?
 var category: FocusCategory?
 var gardenID: String?
 var ritualID: String?
 var programID: String?

 var isCompleted: Bool { interrupted != true }
 var planned: Double { plannedSeconds ?? seconds }
}
struct p17: Codable, Identifiable, Equatable {
 var id: String = UUID().uuidString
 var name: String
 var done = false
 var category: FocusCategory?
}
struct p83: Codable, Equatable {
 var id: String = UUID().uuidString
 var work: Bool
 var length: Double
 var remaining: Double
 var end: Date?
 var task: String
 var category: FocusCategory?
 var gardenID: String?
 var ritualID: String?
 var programID: String?
 func pL9(_ now: Date) -> Double { max(0, end?.timeIntervalSince(now) ?? remaining) }
}
struct p09: Codable {
 var pE4: Int?
 var work = 25
 var rest = 5
 var nextRest = false
 var run: p83?
 var fruits: [p42] = []
 var tasks: [p17] = []
 var chosen: String?
 var daily = false
 var streakNotice = false
 var hour = 9
 var minute = 0
 var streakHour = 19
 var cloud = false
 var uploaded: Set<String> = []
 var cloudOwner: String?
 var completedNote = false
 var branchSessionID: String?
 var interruptedSessions: [p42]?
 var gardenID: String?
 var ritualID: String?
 var programID: String?
 var challengeWeekdays: Set<Int>?

 var sessions: [p42] { (fruits + (interruptedSessions ?? [])).sorted { $0.at < $1.at } }

 func exportSessions(useISO8601: Bool = false) throws -> Data {
  let encoder = JSONEncoder()
  if useISO8601 {
   encoder.dateEncodingStrategy = .iso8601
   encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
  }
  return try encoder.encode(sessions)
 }
 mutating func pX3(_ now: Date = .now) {
  guard run == nil else { return }
  let n = Double((nextRest ? rest : work) * 60)
  let task = tasks.first { $0.id == chosen && !$0.done }
  run = p83(work: !nextRest, length: n, remaining: n, end: now.addingTimeInterval(n),
            task: task?.name ?? "", category: task.map { $0.category ?? .other },
            gardenID: gardenID ?? defaultGardenID, ritualID: ritualID, programID: programID)
  if !nextRest { branchSessionID = run?.id }
  completedNote = false
 }
 @discardableResult mutating func pR8(_ now: Date = .now) -> Bool {
  guard let r = run, let e = r.end, e <= now else { return false }
  if r.work && !fruits.contains(where: { $0.id == r.id }) {
   fruits.append(session(from: r, at: e, seconds: r.length, completed: true))
  }
  if r.work { branchSessionID = r.id }
  nextRest = r.work; run = nil; completedNote = true
  return true
 }
 mutating func discardSession(_ now: Date = .now) {
  guard !pR8(now), let run else { return }
  if run.work {
   let elapsed = max(0, min(run.length, run.length - run.pL9(now)))
   interruptedSessions = (interruptedSessions ?? []) + [
    session(from: run, at: now, seconds: elapsed, completed: false)
   ]
  }
  self.run = nil
  nextRest = false
  completedNote = false
 }
 private func session(from run: p83, at date: Date, seconds: Double, completed: Bool) -> p42 {
  p42(id: run.id, at: date, seconds: seconds, task: run.task,
      kind: completed ? fruits.count % zvFruit.count : 0, interrupted: !completed,
      plannedSeconds: run.length, category: run.category, gardenID: run.gardenID,
      ritualID: run.ritualID, programID: run.programID)
 }
 func sessions(on day: Date, calendar: Calendar = .current) -> [p42] {
  sessions.filter { calendar.isDate($0.at, inSameDayAs: day) }
 }
 mutating func pJ6(_ now: Date = .now) {
  guard !pR8(now), var r = run, r.end != nil else { return }
  r.remaining = r.pL9(now); r.end = nil; run = r
 }
 mutating func pB9(_ now: Date = .now) {
  guard var r = run, r.end == nil else { return }
  r.end = now.addingTimeInterval(r.remaining); run = r
 }
 func pN4(_ day: Date, _ c: Calendar = .current) -> Int { fruits.filter { c.isDate($0.at, inSameDayAs: day) }.count }
 func pM6(_ day: Date, _ c: Calendar = .current) -> Int {
  Int(fruits.filter { c.isDate($0.at, inSameDayAs: day) }.reduce(0) { $0 + $1.seconds } / 60)
 }
 func pW2(_ offset: Int = 0, now: Date = .now, calendar c: Calendar = .current) -> [Date] {
  let a = c.dateInterval(of: .weekOfYear, for: now)!.start
  return (0..<7).compactMap { c.date(byAdding: .day, value: offset * 7 + $0, to: a) }
 }
 func pS7(_ now: Date = .now, _ c: Calendar = .current) -> Int {
  var d = c.startOfDay(for: now)
  if pN4(d,c) == 0 { d = c.date(byAdding: .day, value: -1, to: d)! }
  var n = 0
  while pN4(d,c) > 0 { n += 1; d = c.date(byAdding: .day, value: -1, to: d)! }
  return n
 }
 mutating func pU1(_ incoming: [p42]) {
  var ids = Set(sessions.map(\.id))
  for x in incoming where ids.insert(x.id).inserted {
   if x.isCompleted { fruits.append(x) }
   else {
    if interruptedSessions == nil { interruptedSessions = [] }
    interruptedSessions?.append(x)
   }
  }
  fruits.sort { $0.at < $1.at }
 }
}
enum p64 {
 static var defaults: UserDefaults { UserDefaults(suiteName: zvGroup) ?? .standard }
 static func read() -> p09 { guard let d = defaults.data(forKey: "pip42.state"), let a = try? JSONDecoder().decode(p09.self, from: d) else { return p09() }; return a }
 static func pB4(_ a: p09, _ b: p09?) -> p09 { guard let b else { return a }; return (b.pE4 ?? 0) >= (a.pE4 ?? 0) ? b : a }
 static func write(_ a: p09) throws { defaults.set(try JSONEncoder().encode(a), forKey: "pip42.state") }
}
struct p55: ActivityAttributes {
 struct ContentState: Codable, Hashable {
  var end: Date
  var start: Date
  var paused: Bool
  var left: Double
  var finished: Bool
 }
 var work: Bool
 var task: String
 var session: String
}
