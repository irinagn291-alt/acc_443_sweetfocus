import SwiftUI
import WidgetKit
import UserNotifications
import ActivityKit
#if DEBUG && targetEnvironment(simulator)
import Darwin
#endif

#if DEBUG && targetEnvironment(simulator)
enum ScreenshotScreen: String, CaseIterable {
 case focusTimer = "focus-timer"
 case taskList = "task-list"
 case gardenGallery = "garden-gallery"
 case gardenCollection = "garden-collection"
 case sessionRecord = "session-record"
 case weeklyProgress = "weekly-progress"

 static let requested: ScreenshotScreen? = {
  let process = ProcessInfo.processInfo
  let arguments = process.arguments
  let environment = process.environment
  func value(after flag: String) -> String? {
   guard let position = arguments.firstIndex(of: flag), position + 1 < arguments.count else { return nil }
   return arguments[position + 1]
  }
  if let key = value(after: "-ReviewScreen"), let screen = ScreenshotScreen(rawValue: key) { return screen }
  guard arguments.contains("-AppStoreScreenshots") || environment["APPSTORE_SCREENSHOTS"] == "1",
        let value = value(after: "-AppStoreScreenshotScreen") ?? environment["APPSTORE_SCREENSHOT_SCREEN"],
        let index = Int(value), ScreenshotScreen.allCases.indices.contains(index) else { return nil }
  return ScreenshotScreen.allCases[index]
 }()

 func demoState(now: Date = .now) -> p09 {
  var demo = p09()
  demo.work = 1
  demo.gardenID = defaultGardenID
  guard self != .gardenGallery else { return demo }

  let writing = p17(name: "Draft the field guide", category: .writing)
  demo.tasks = [writing]
  demo.chosen = writing.id
  switch self {
  case .focusTimer:
   demo.pX3(now.addingTimeInterval(-15))
  case .taskList:
   demo.tasks += [
    p17(name: "Sketch the trail map", category: .creative),
    p17(name: "Check plant names", done: true, category: .study)
   ]
  case .gardenCollection, .sessionRecord, .weeklyProgress:
   if self == .weeklyProgress { demo.addQAWeekSample(now: now) }
   demo.pX3(now.addingTimeInterval(-60))
   demo.pR8(now)
  case .gardenGallery:
   break
  }
  return demo
 }
}
#endif

#if DEBUG
private extension p09 {
 mutating func addQAWeekSample(now: Date = .now) {
  let calendar = Calendar.current
  let today = calendar.startOfDay(for: now)
  let examples: [(String, FocusCategory, Double)] = [
   ("Review the index", .writing, 1_200), ("Sketch the trail map", .creative, 2_100),
   ("Sort field notes", .planning, 900), ("Check plant names", .study, 1_680),
   ("Outline the next chapter", .writing, 2_400), ("Review the first draft", .writing, 1_500)
  ]
  for (index, example) in examples.enumerated() {
   guard let day = calendar.date(byAdding: .day, value: -index - 1, to: today) else { continue }
   let time = calendar.date(bySettingHour: 10, minute: 0, second: 0, of: day) ?? day
   fruits.append(p42(at: time, seconds: example.2, task: example.0, kind: 0,
                     category: example.1, gardenID: defaultGardenID))
  }
 }
}
#endif

@MainActor final class r8: ObservableObject {
 @Published private var rDay = Calendar.current.startOfDay(for: .now)
 @Published var a: p09
 @Published var cloudLine = zv("cloud.off")
 @Published var noticeLine = zv("notice.unknown")
 @Published var problem: String?
 @Published var busy = false
 private var liveTask: Task<Void, Never>?
 private var rPlan: Task<Void, Never>?
 private var backup: URL? {
  FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?.appendingPathComponent("pip42.json")
 }
 #if DEBUG && targetEnvironment(simulator)
 let screenshot: ScreenshotScreen?
 #endif

 init() {
  #if DEBUG && targetEnvironment(simulator)
  let screenshot = ScreenshotScreen.requested
  self.screenshot = screenshot
  if let screenshot {
   // The capture store lives in memory for this launch.
   a = screenshot.demoState()
   return
  }
  #endif
  #if DEBUG
  let rReset = ProcessInfo.processInfo.arguments.contains("--qa-reset")
  if rReset { p64.defaults.removeObject(forKey: "pip42.state") }
  #else
  let rReset = false
  #endif
  a = p64.read()
  if !rReset, let u = backup, let d = try? Data(contentsOf: u), let v = try? JSONDecoder().decode(p09.self, from: d) { a = p64.pB4(a,v) }
  #if DEBUG
  if ProcessInfo.processInfo.arguments.contains("--qa-one-minute") { a.work = 1 }
  if rReset && ProcessInfo.processInfo.arguments.contains("--qa-week-sample") {
   a.addQAWeekSample()
  }
  #endif
  a.pR8(); rQ4()
 }
 func rQ4() {
  #if DEBUG && targetEnvironment(simulator)
  guard screenshot == nil else { return }
  #endif
  a.pE4 = (a.pE4 ?? 0) + 1
  do {
   try p64.write(a)
   if let u = backup {
    try FileManager.default.createDirectory(at: u.deletingLastPathComponent(), withIntermediateDirectories: true)
    try JSONEncoder().encode(a).write(to: u, options: .atomic)
   }
  } catch { problem = zv("save.error") }
  WidgetCenter.shared.reloadAllTimelines()
 }
 func rK6(_ f: (inout p09) -> Void) {
  f(&a); rQ4()
  Task { await rH5() }
 }
 func rF4() {
  if a.run == nil { a.pX3() }
  else if a.run?.end == nil { a.pB9() }
  else { a.pJ6() }
  rQ4(); rV1(); Task { await rH5() }
 }
 func rD8() { a.discardSession(); rQ4(); rV1(); Task { await rH5() } }
 func rT2() {
  let now = Date.now
  #if DEBUG && targetEnvironment(simulator)
  if screenshot != nil {
   if let end = a.run?.end, end <= now { a.pR8(now) }
   return
  }
  #endif
  let day = Calendar.current.startOfDay(for: now)
  if day != rDay { rDay = day; WidgetCenter.shared.reloadAllTimelines(); Task { await rH5() } }
  guard let end = a.run?.end, end <= now else { return }
  if a.pR8(now) { rQ4(); rV1(); Task { await rH5(); if a.cloud { await rC3() } } }
 }
 func rA7() {
  rT2(); rV1()
  Task { await rH5(); if a.cloud { await rC3() } }
 }
 func rN8() async {
  #if DEBUG && targetEnvironment(simulator)
  guard screenshot == nil else { return }
  #endif
  do { _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert,.sound,.badge]); await rH5() }
  catch { noticeLine = zv("notice.denied") }
 }
 func rH5() async {
  #if DEBUG && targetEnvironment(simulator)
  guard screenshot == nil else { return }
  #endif
  let prior = rPlan
  prior?.cancel()
  let fresh = Task { @MainActor in
   if let prior { await prior.value }
   guard !Task.isCancelled else { return }
   await rZ2()
  }
  rPlan = fresh
  await fresh.value
 }
 private func rZ2() async {
  let c = UNUserNotificationCenter.current()
  let st = await c.notificationSettings()
  guard !Task.isCancelled else { return }
  let allowed = st.authorizationStatus == .authorized || st.authorizationStatus == .provisional || st.authorizationStatus == .ephemeral
  noticeLine = allowed ? zv("notice.enabled") : (st.authorizationStatus == .notDetermined ? zv("notice.unknown") : zv("notice.denied"))
  let ids = ["ff.end","ff.daily"] + (0..<7).map { "ff.streak.\($0)" }
  c.removePendingNotificationRequests(withIdentifiers: ids)
  guard allowed else { return }
  func content(_ title: String, _ body: String) -> UNMutableNotificationContent { let n = UNMutableNotificationContent(); n.title = zv(title); n.body = zv(body);
   #if DEBUG
   if !ProcessInfo.processInfo.arguments.contains("--qa-silent") { n.sound = .default }
   #else
   n.sound = .default
   #endif
   return n }
  do {
   if let run = a.run, let end = run.end, end > .now {
    try await c.add(UNNotificationRequest(identifier: "ff.end", content: content(run.work ? "notice.harvest" : "notice.restEnd", run.work ? "notice.harvestBody" : "notice.restBody"), trigger: UNTimeIntervalNotificationTrigger(timeInterval: max(1,end.timeIntervalSinceNow), repeats: false)))
   }
   guard !Task.isCancelled else { return }
   if a.daily {
    try await c.add(UNNotificationRequest(identifier: "ff.daily", content: content("notice.focus","notice.focusBody"), trigger: UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: a.hour, minute: a.minute), repeats: true)))
   }
   guard !Task.isCancelled else { return }
   if a.streakNotice {
    let c1 = Calendar.current
    for i in 0..<7 {
     guard !Task.isCancelled else { return }
     let day = c1.date(byAdding: .day, value: i, to: .now)!
     guard a.pN4(day) == 0, let time = c1.date(bySettingHour: a.streakHour, minute: 0, second: 0, of: day), time > .now else { continue }
     let parts = c1.dateComponents([.year,.month,.day,.hour,.minute], from: time)
     try await c.add(UNNotificationRequest(identifier: "ff.streak.\(i)", content: content("notice.streak","notice.streakBody"), trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)))
    }
   }
  } catch { if !Task.isCancelled { noticeLine = zv("notice.error") } }
 }
 func rV1() {
  #if DEBUG && targetEnvironment(simulator)
  guard screenshot == nil else { return }
  #endif
  liveTask?.cancel()
  let run = a.run
  liveTask = Task {
   if let run {
    let now = Date.now
    let content = p55.ContentState(end: run.end ?? now.addingTimeInterval(run.remaining), start: (run.end ?? now.addingTimeInterval(run.remaining)).addingTimeInterval(-run.length), paused: run.end == nil, left: run.remaining, finished: false)
    for old in Activity<p55>.activities where old.attributes.session != run.id {
     await old.end(nil,dismissalPolicy:.immediate)
    }
    guard !Task.isCancelled else { return }
    if let old = Activity<p55>.activities.first(where: { $0.attributes.session == run.id }) {
     await old.update(ActivityContent(state: content, staleDate: run.end))
    } else if ActivityAuthorizationInfo().areActivitiesEnabled {
     do { _ = try Activity.request(attributes: p55(work: run.work, task: run.task, session: run.id), content: ActivityContent(state: content, staleDate: run.end), pushType: nil) }
     catch { /* Timer remains usable when the system declines a Live Activity. */ }
    }
   } else {
    for old in Activity<p55>.activities {
     var c = old.content.state; c.finished = true
     await old.end(ActivityContent(state: c, staleDate: nil), dismissalPolicy: .immediate)
    }
   }
  }
 }
 func rC3() async {}
 func preparebe69b() throws -> Data { try a.exportSessions() }
 func acceptbe69b(_ data:Data) throws {
  let incoming = try JSONDecoder().decode([p42].self, from:data)
  a.pU1(incoming);rQ4()
 }

 var export: String {
  guard let data = try? a.exportSessions(useISO8601: true) else { return "[]" }
  return String(decoding: data, as: UTF8.self)
 }
}
final class r71: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
 func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool { UNUserNotificationCenter.current().delegate = self; return true }
 func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotScreen.requested != nil { return [] }
  #endif
  return [.banner,.sound]
 }
}
@main struct r03: App {
 @UIApplicationDelegateAdaptor(r71.self) var d
 @StateObject private var x = r8()
 @AppStorage("sweetfocus.welcomeSeen") private var welcomeSeen = false
 @State private var showsBrand = true
 @Environment(\.scenePhase) var phase
 @Environment(\.accessibilityReduceMotion) private var reduceMotion

 init() {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotScreen.requested != nil {
   UIView.setAnimationsEnabled(false)
   return
  }
  #endif
  #if DEBUG
  if ProcessInfo.processInfo.arguments.contains("--qa-welcome-reset") {
   UserDefaults.standard.removeObject(forKey: "sweetfocus.welcomeSeen")
  }
  #if targetEnvironment(simulator)
  verifyOfflineQA()
  #endif
  #endif
 }

 #if DEBUG && targetEnvironment(simulator)
 private func verifyOfflineQA() {
  guard ProcessInfo.processInfo.environment["SWEETFOCUS_QA_OFFLINE"] == "1" else { return }
  let fd = socket(AF_INET, SOCK_STREAM, 0)
  precondition(fd >= 0)
  defer { close(fd) }
  var address = sockaddr_in(sin_len: UInt8(MemoryLayout<sockaddr_in>.size), sin_family: sa_family_t(AF_INET),
                            sin_port: UInt16(1).bigEndian, sin_addr: in_addr(s_addr: INADDR_LOOPBACK.bigEndian),
                            sin_zero: (0, 0, 0, 0, 0, 0, 0, 0))
  let result = withUnsafePointer(to: &address) {
   $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
    connect(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
   }
  }
  precondition(result == -1 && errno == ENETDOWN, "QA network restriction did not load")
 }
 #endif

 private var showsWelcome: Bool {
  #if DEBUG
  if ProcessInfo.processInfo.arguments.contains("--qa-skip-welcome") { return false }
  #endif
  return !welcomeSeen
 }

 var body: some Scene {
  WindowGroup {
      WebLaunchView { _ in
          Group {
    #if DEBUG && targetEnvironment(simulator)
    if let screenshot = ScreenshotScreen.requested {
     r19(screenshot: screenshot, demo: x.a).environmentObject(x)
      .transaction { $0.disablesAnimations = true }
    } else {
     launchContent
    }
    #else
    launchContent
    #endif
   }.environment(\.locale, FocusLocalization.formatLocale)
    .preferredColorScheme(.dark)
    .onChange(of: phase) { _, value in if value == .active { x.rA7() } }
      }
  }
 }

 @ViewBuilder private var launchContent: some View {
  if showsBrand {
   ZStack {
    gardenInk.ignoresSafeArea()
    Text(verbatim: appDisplayName).font(.system(size: 38, weight: .semibold))
     .foregroundStyle(gardenPaper)
   }.task {
    #if DEBUG
    let length = ProcessInfo.processInfo.arguments.contains("--qa-capture-launch-screen") ? 3_000 : 180
    #else
    let length = 180
    #endif
    try? await Task.sleep(for: .milliseconds(length))
    if !Task.isCancelled { showsBrand = false }
   }
  } else if showsWelcome {
   GardenWelcome {
    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.26)) { welcomeSeen = true }
   }.transition(.opacity)
  } else {
   r19().environmentObject(x).transition(.opacity)
  }
 }
}
