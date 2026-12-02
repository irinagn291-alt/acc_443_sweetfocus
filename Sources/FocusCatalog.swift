import Foundation

struct FocusGarden: Identifiable {
 let id: String
 let symbol: String
 let color: UInt32
 var titleKey: String { "catalog.garden.\(id).title" }
 var title: String { zv(titleKey) }

 static let all: [Self] = [
  .init(id: "orchard", symbol: "🍎", color: 0xD87462),
  .init(id: "citrus", symbol: "🍊", color: 0xFFAB64),
  .init(id: "pear", symbol: "🍐", color: 0xC2B96E),
  .init(id: "berry", symbol: "🍓", color: 0xEF83A3),
  .init(id: "lemon", symbol: "🍋", color: 0xF5D46A),
  .init(id: "vine", symbol: "🍇", color: 0xB997EC),
  .init(id: "peach", symbol: "🍑", color: 0xFFA68E),
  .init(id: "cherry", symbol: "🍒", color: 0xE47885),
  .init(id: "mango", symbol: "🥭", color: 0xA7BD8B),
  .init(id: "melon", symbol: "🍉", color: 0x77C5A3),
  .init(id: "kiwi", symbol: "🥝", color: 0xABC876),
  .init(id: "pineapple", symbol: "🍍", color: 0xE2B65C)
 ]
}

struct FocusRitual: Identifiable {
 let id: String
 let minutes: Int
 let breakMinutes: Int

 init(_ id: String, _ minutes: Int, _ breakMinutes: Int) {
  self.id = id
  self.minutes = minutes
  self.breakMinutes = breakMinutes
 }

 var titleKey: String { "catalog.ritual.\(id).title" }
 var title: String { zv(titleKey) }
 var cueKey: String { "catalog.ritual.\(id).cue" }
 var cue: String { zv(cueKey) }

 static let all: [Self] = [
  .init("clear-start", 5, 1),
  .init("quick-reply", 6, 2),
  .init("open-page", 7, 2),
  .init("priority-sort", 8, 2),
  .init("reading-scan", 9, 2),
  .init("desk-reset", 10, 2),
  .init("sketch-pair", 11, 3),
  .init("note-distill", 12, 3),
  .init("task-breakdown", 13, 3),
  .init("recall-pass", 14, 3),
  .init("one-section", 15, 3),
  .init("rough-diagram", 16, 3),
  .init("admin-sweep", 17, 4),
  .init("practice-set", 18, 4),
  .init("problem-frame", 19, 4),
  .init("revision-pass", 20, 4),
  .init("concept-pair", 21, 4),
  .init("clean-data", 22, 5),
  .init("source-check", 23, 5),
  .init("prototype", 24, 5),
  .init("classic", 25, 5),
  .init("feedback-sort", 26, 5),
  .init("chapter-map", 27, 5),
  .init("plan-tomorrow", 28, 6),
  .init("first-draft", 30, 6),
  .init("example-build", 32, 6),
  .init("debug-pass", 34, 7),
  .init("deep-reading", 36, 7),
  .init("design-pass", 38, 8),
  .init("analysis", 40, 8),
  .init("long-draft", 42, 8),
  .init("focused-build", 45, 9),
  .init("case-study", 48, 10),
  .init("deep-work", 50, 10),
  .init("review-cycle", 55, 10),
  .init("long-form", 60, 12)
 ]
 static func find(_ id: String?) -> Self? { all.first { $0.id == id } }
}

struct FocusProgram: Identifiable {
 let id: String
 let ritualID: String
 let target: Int

 init(_ id: String, _ ritualID: String, _ target: Int) {
  self.id = id
  self.ritualID = ritualID
  self.target = target
 }

 var titleKey: String { "catalog.program.\(id).title" }
 var title: String { zv(titleKey) }
 var cueKey: String { "catalog.program.\(id).cue" }
 var cue: String { zv(cueKey) }

 static let all: [Self] = [
  .init("gentle-start", "clear-start", 3),
  .init("early-window", "one-section", 3),
  .init("lunch-window", "note-distill", 3),
  .init("late-window", "revision-pass", 3),
  .init("close-loops", "quick-reply", 4),
  .init("quiet-inbox", "admin-sweep", 3),
  .init("finish-pages", "one-section", 5),
  .init("draft-order", "first-draft", 3),
  .init("draft-starts", "open-page", 4),
  .init("tidy-language", "revision-pass", 4),
  .init("proof-notes", "source-check", 3),
  .init("long-document", "long-draft", 3),
  .init("read-better", "reading-scan", 4),
  .init("read-deep", "deep-reading", 3),
  .init("learn-by-doing", "practice-set", 4),
  .init("remember", "recall-pass", 4),
  .init("teach", "example-build", 3),
  .init("compare", "concept-pair", 3),
  .init("study-map", "chapter-map", 3),
  .init("practice-errors", "practice-set", 3),
  .init("draw-relationships", "rough-diagram", 4),
  .init("take-stock", "priority-sort", 3),
  .init("reduce-scope", "task-breakdown", 4),
  .init("define-success", "problem-frame", 3),
  .init("tomorrow-ready", "plan-tomorrow", 4),
  .init("fewer-switches", "classic", 4),
  .init("repeat-checkpoint", "classic", 5),
  .init("morning-tools", "desk-reset", 3),
  .init("fresh-ideas", "sketch-pair", 4),
  .init("follow-a-constraint", "design-pass", 3),
  .init("quick-proofs", "prototype", 3),
  .init("feedback-week", "feedback-sort", 3),
  .init("testable-work", "focused-build", 3),
  .init("fix-a-snag", "debug-pass", 4),
  .init("clean-inputs", "clean-data", 3),
  .init("evidence-week", "analysis", 3),
  .init("case-comparison", "case-study", 3),
  .init("revisit-a-decision", "source-check", 3),
  .init("protected-block", "deep-work", 3),
  .init("big-deliverable", "long-form", 3),
  .init("review-before-send", "review-cycle", 3),
  .init("small-wins", "task-breakdown", 5),
  .init("mixed-days", "one-section", 4),
  .init("better-breaks", "classic", 3),
  .init("first-hard-thing", "problem-frame", 3),
  .init("restart-notes", "long-draft", 3),
  .init("handoff", "note-distill", 3),
  .init("attention-audit", "clear-start", 4),
  .init("steady-progress", "focused-build", 4),
  .init("end-week-review", "analysis", 3),
  .init("light-week", "priority-sort", 3),
  .init("year-in-review", "review-cycle", 3)
 ]
 static func find(_ id: String?) -> Self? { all.first { $0.id == id } }
}

struct FocusDay: Identifiable {
 let id: Date
 let sessions: [p42]
 var completed: Int { sessions.filter(\.isCompleted).count }
 var minutes: Int { Int(sessions.filter(\.isCompleted).reduce(0) { $0 + $1.seconds } / 60) }
}

struct FocusTime: Identifiable {
 let id: FocusCategory?
 let planned: Double
 let actual: Double
}

extension p09 {
 var garden: FocusGarden { FocusGarden.all.first { $0.id == gardenID } ?? FocusGarden.all[0] }

 var branchGarden: FocusGarden {
  guard let id = run?.gardenID else { return garden }
  return FocusGarden.all.first { $0.id == id } ?? garden
 }

 var branchFruit: p42? {
  guard run?.work != true else { return nil }
  if let branchSessionID {
   return fruits.first { $0.id == branchSessionID && ($0.gardenID ?? defaultGardenID) == branchGarden.id }
  }
  guard completedNote && nextRest else { return nil }
  return fruits.last { ($0.gardenID ?? defaultGardenID) == branchGarden.id }
 }

 mutating func select(_ ritual: FocusRitual) {
  work = ritual.minutes
  rest = ritual.breakMinutes
  ritualID = ritual.id
  programID = nil
 }

 mutating func select(_ program: FocusProgram) {
  guard let ritual = FocusRitual.find(program.ritualID) else { return }
  select(ritual)
  programID = program.id
 }

 func weeklyActivity(_ offset: Int = 0, now: Date = .now, calendar: Calendar = .current) -> [FocusDay] {
  let byDay = Dictionary(grouping: sessions) { calendar.startOfDay(for: $0.at) }
  return pW2(offset, now: now, calendar: calendar).map { day in
   FocusDay(id: day, sessions: byDay[day] ?? [])
  }
 }

 func timeByCategory(_ days: [FocusDay]) -> [FocusTime] {
  let byCategory = Dictionary(grouping: days.flatMap(\.sessions)) { session in
   session.category ?? (session.task.isEmpty ? nil : .other)
  }
  return (FocusCategory.allCases.map(Optional.some) + [nil]).compactMap { category in
   guard let records = byCategory[category] else { return nil }
   return FocusTime(id: category, planned: records.reduce(0) { $0 + $1.planned },
                    actual: records.reduce(0) { $0 + $1.seconds })
  }
 }

 func longestStreak(calendar: Calendar = .current) -> Int {
  let days = Set(fruits.map { calendar.startOfDay(for: $0.at) }).sorted()
  var previous: Date?
  var current = 0
  var best = 0
  for day in days {
   let consecutive = previous.flatMap { calendar.date(byAdding: .day, value: 1, to: $0) } == day
   current = consecutive ? current + 1 : 1
   best = max(best, current)
   previous = day
  }
  return best
 }

 func challengeProgress(_ days: [FocusDay], calendar: Calendar = .current) -> Int {
  days.filter { challengeWeekdays?.contains(calendar.component(.weekday, from: $0.id)) == true }
   .reduce(0) { $0 + $1.completed }
 }

 func programProgress(_ program: FocusProgram, in days: [FocusDay]) -> Int {
  days.flatMap(\.sessions).filter { $0.isCompleted && $0.programID == program.id }.count
 }
}
