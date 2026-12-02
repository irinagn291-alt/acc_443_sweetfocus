import XCTest
@testable import Orbe
final class p68: XCTestCase {
 func testDeadlineSurvivesSerializationAndCreditsExactlyOnce() throws {
  let now=Date(timeIntervalSince1970:1_800_000_000)
  var a=p09(); a.pX3(now)
  let encoded=try JSONEncoder().encode(a)
  var restored=try JSONDecoder().decode(p09.self,from:encoded)
  XCTAssertFalse(restored.pR8(now.addingTimeInterval(1499)))
  XCTAssertTrue(restored.pR8(now.addingTimeInterval(1500)))
  XCTAssertEqual(restored.fruits.count,1); XCTAssertTrue(restored.nextRest)
  XCTAssertFalse(restored.pR8(now.addingTimeInterval(20000)))
  XCTAssertEqual(restored.fruits.count,1)
  XCTAssertEqual(restored.fruits[0].at,now.addingTimeInterval(1500))
 }
 func testPauseExcludesIdleTimeAndResumeCompletes() {
  let now=Date(timeIntervalSince1970:1_800_000_000)
  var a=p09(); a.pX3(now); a.pJ6(now.addingTimeInterval(100))
  XCTAssertEqual(a.run?.remaining,1400); XCTAssertNil(a.run?.end)
  XCTAssertFalse(a.pR8(now.addingTimeInterval(20000)))
  a.pB9(now.addingTimeInterval(20000))
  XCTAssertTrue(a.pR8(now.addingTimeInterval(21400)))
  XCTAssertEqual(a.fruits.first?.seconds,1500)
 }
 func testBreakNeverAddsFruitAndDoesNotAutostartWork() {
  let now=Date(timeIntervalSince1970:1_800_000_000)
  var a=p09(); a.pX3(now); a.pR8(now.addingTimeInterval(1500)); a.pX3(now.addingTimeInterval(1500))
  XCTAssertEqual(a.run?.work,false); a.pR8(now.addingTimeInterval(1800))
  XCTAssertEqual(a.fruits.count,1); XCTAssertNil(a.run); XCTAssertFalse(a.nextRest)
 }
 func testCancelledWorkAddsNothing() {
  var a=p09(); a.pX3(); a.run=nil
  XCTAssertFalse(a.pR8(.distantFuture)); XCTAssertTrue(a.fruits.isEmpty)
 }
 func testInterruptedFocusPreservesElapsedTimeAndNeverAddsFruit() throws {
  let now = Date(timeIntervalSince1970: 1_800_000_000)
  let task = p17(name: "Read a chapter", category: .study)
  var state = p09()
  state.tasks = [task]
  state.chosen = task.id
  state.gardenID = "citrus"
  state.pX3(now)
  state.pJ6(now.addingTimeInterval(95))
  state.tasks[0].category = .writing
  state.gardenID = "pear"
  state.discardSession(now.addingTimeInterval(3_600))
  state.discardSession(now.addingTimeInterval(3_601))

  let record = try XCTUnwrap(state.sessions.first)
  XCTAssertEqual(state.sessions.count, 1)
  XCTAssertFalse(record.isCompleted)
  XCTAssertEqual(record.seconds, 95)
  XCTAssertEqual(record.planned, 1_500)
  XCTAssertEqual(record.category, .study)
  XCTAssertEqual(record.gardenID, "citrus")
  XCTAssertTrue(state.fruits.isEmpty)
  XCTAssertNil(state.run)
 }

 func testCancelAtDeadlineCompletesInsteadOfInterrupting() {
  let now = Date.now
  var state = p09()
  state.pX3(now)
  state.discardSession(now.addingTimeInterval(1_500))
  XCTAssertEqual(state.fruits.count, 1)
  XCTAssertEqual(state.sessions.count, 1)
  XCTAssertTrue(state.nextRest)
 }

 func testBranchKeepsItsOwnFruitAfterReloadAndHidesItInAnotherGarden() throws {
  let now = Date(timeIntervalSince1970: 1_800_000_000)
  var state = p09()
  state.gardenID = "citrus"
  state.pX3(now)
  let branch = try XCTUnwrap(state.run?.id)
  XCTAssertNil(state.branchFruit)
  state.pR8(now.addingTimeInterval(1_500))
  state.pU1([p42(at: now.addingTimeInterval(2_000), seconds: 60, task: "Imported", kind: 1, gardenID: "citrus")])
  state = try JSONDecoder().decode(p09.self, from: JSONEncoder().encode(state))
  XCTAssertEqual(state.branchFruit?.id, branch)
  state.gardenID = "vine"
  XCTAssertNil(state.branchFruit)
  state.gardenID = "citrus"
  XCTAssertEqual(state.branchFruit?.id, branch)
 }

 func testEveryGardenHasAnIllustratedLandscape() {
  XCTAssertEqual(Set(GardenLandscape.all.keys), Set(FocusGarden.all.map(\.id)))
  XCTAssertEqual(Set(GardenLandscape.all.values.map(\.top)).count, 12)
 }

 func testCanonicalDisplayNameInTheApplicationAndWidget() throws {
  let main = Bundle.main
  let widget = main.bundleURL.appendingPathComponent("PlugIns/Glint.appex")
  let expected = Array("SweetFocus".utf8)
  for url in [main.bundleURL, widget] {
   let keys = ["CFBundleDisplayName", "CFBundleName"]
   func verify(_ file: URL) throws {
    let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: file), format: nil)
    let values = try XCTUnwrap(plist as? [String: String], file.path)
    for key in keys {
     let value = try XCTUnwrap(values[key], "\(file.lastPathComponent) \(key)")
     XCTAssertEqual(Array(value.utf8), expected, "\(file.path) \(key)")
    }
   }
   // The main Info.plist contains non-string values alongside the two name keys.
   let plist = try PropertyListSerialization.propertyList(
    from: Data(contentsOf: url.appendingPathComponent("Info.plist")), format: nil)
   let values = try XCTUnwrap(plist as? [String: Any])
   for key in keys {
    XCTAssertEqual(Array((try XCTUnwrap(values[key] as? String)).utf8), expected)
   }
   for locale in FocusLocalization.localizations {
    try verify(url.appendingPathComponent("\(locale).lproj/InfoPlist.strings"))
    if url == main.bundleURL {
     let file = url.appendingPathComponent("\(locale).lproj/Localizable.strings")
     let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: file), format: nil)
     let format = try XCTUnwrap((plist as? [String: String])?["export.filename"])
     XCTAssertEqual(Array(String(format: format, appDisplayName).utf8.prefix(expected.count)), expected)
    }
   }
  }
  XCTAssertEqual(Array(appDisplayName.utf8), expected)
 }

 func testCatalogIDsAndProgramReferences() {
  let gardens = FocusGarden.all
  let rituals = FocusRitual.all
  let programs = FocusProgram.all
  XCTAssertEqual(gardens.count, 12)
  XCTAssertEqual(rituals.count, 36)
  XCTAssertEqual(programs.count, 52)
  XCTAssertEqual(Set(gardens.map(\.id)).count, gardens.count)
  XCTAssertEqual(Set(rituals.map(\.id)).count, rituals.count)
  XCTAssertEqual(Set(rituals.map(\.minutes)).count, rituals.count)
  XCTAssertEqual(Set(programs.map(\.id)).count, programs.count)
  XCTAssertTrue(programs.allSatisfy { FocusRitual.find($0.ritualID) != nil && $0.target > 0 })
 }

 func testCatalogStringsExistInEveryAppLanguage() throws {
  let keys = FocusGarden.all.map(\.titleKey)
   + FocusRitual.all.flatMap { [$0.titleKey, $0.cueKey] }
   + FocusProgram.all.flatMap { [$0.titleKey, $0.cueKey] }
  XCTAssertEqual(keys.count, 188)
  XCTAssertEqual(Set(keys).count, keys.count)

  let missing = "[missing catalog translation]"
  for language in FocusLocalization.localizations {
   let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
   let bundle = try XCTUnwrap(Bundle(path: path), language)
   for key in keys {
    let value = bundle.localizedString(forKey: key, value: missing, table: nil)
    XCTAssertNotEqual(value, missing, "\(language): \(key)")
    XCTAssertFalse(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(language): \(key)")
   }
  }
 }

 func testTierOneLanguageResolutionAndRegionalFormatting() {
  let supported = Bundle.main.localizations.filter { $0 != "Base" }
  XCTAssertEqual(Set(supported), Set(FocusLocalization.localizations))
  for market in FocusLocalization.markets {
   XCTAssertEqual(FocusLocalization.language(for: [market]), market)
   XCTAssertEqual(Bundle.preferredLocalizations(from: supported, forPreferences: [market]).first, market)
  }
  for (deviceLanguage, expected) in [("de", "de"), ("fr", "fr"), ("it", "it-IT"),
                                      ("ja", "ja-JP"), ("nb", "nb-NO")] {
   XCTAssertEqual(FocusLocalization.language(for: [deviceLanguage]), expected)
   XCTAssertEqual(Bundle.preferredLocalizations(from: supported, forPreferences: [deviceLanguage]).first, expected)
  }
  XCTAssertEqual(FocusLocalization.language(for: ["ru-RU", "fr-CA"]), "fr-CA")
  XCTAssertEqual(FocusLocalization.language(for: ["ru-RU", "zh-Hant"]), "en-US")
  XCTAssertEqual(FocusLocalization.language(for: []), "en-US")
  XCTAssertEqual(Bundle.main.developmentLocalization, "en-US")

  let canada = FocusLocalization.formatLocale(preferences: ["fr-CA"], regionSettings: Locale(identifier: "en-CA"))
  XCTAssertEqual(canada.language.languageCode?.identifier, "fr")
  XCTAssertEqual(canada.region?.identifier, "CA")
  let australia = FocusLocalization.formatLocale(preferences: ["en-AU"], regionSettings: Locale(identifier: "en-AU"))
  XCTAssertEqual(australia.region?.identifier, "AU")
  let fallback = FocusLocalization.formatLocale(preferences: ["ru-RU"], regionSettings: Locale(identifier: "ru-RU"))
  XCTAssertEqual(fallback.language.languageCode?.identifier, "en")
  XCTAssertEqual(fallback.region?.identifier, "US")
 }

 func testInstalledAppAndWidgetHaveMatchingTranslationKeys() throws {
  for bundle in [Bundle.main.bundleURL, Bundle.main.bundleURL.appendingPathComponent("PlugIns/Glint.appex")] {
   func keys(_ locale: String) throws -> Set<String> {
    let folder = bundle.appendingPathComponent(locale + ".lproj")
    var installed = Set<String>()
    for file in ["Localizable.strings", "Localizable.stringsdict"] {
     let url = folder.appendingPathComponent(file)
     if FileManager.default.fileExists(atPath: url.path) {
      let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
      installed.formUnion(try XCTUnwrap(plist as? [String: Any], url.path).keys)
     }
    }
    return installed
   }
   let baseKeys = try keys("en-US")
   XCTAssertGreaterThan(baseKeys.count, 330)
   for locale in FocusLocalization.localizations {
    let translated = try keys(locale)
    XCTAssertEqual(baseKeys.subtracting(translated), [], "\(bundle.lastPathComponent) \(locale) missing keys")
    XCTAssertEqual(translated.subtracting(baseKeys), [], "\(bundle.lastPathComponent) \(locale) extra keys")
   }
  }
 }

 func testPluralAndPositionalFormatsFromInstalledCatalog() throws {
  func formatted(_ locale: String, _ key: String, _ arguments: CVarArg...) throws -> String {
   let path = try XCTUnwrap(Bundle.main.path(forResource: locale, ofType: "lproj"), locale)
   let bundle = try XCTUnwrap(Bundle(path: path), locale)
   let pattern = bundle.localizedString(forKey: key, value: nil, table: nil)
   return String(format: pattern, locale: Locale(identifier: locale), arguments: arguments)
  }
  XCTAssertEqual(try formatted("en-US", "count.fruitToday", 0), "0 fruits today")
  XCTAssertEqual(try formatted("en-US", "count.fruitToday", 1), "1 fruit today")
  XCTAssertEqual(try formatted("en-US", "count.fruitToday", 2), "2 fruits today")
  XCTAssertEqual(try formatted("fr-CA", "program.goal", 1), "Objectif hebdomadaire · 1 séance")
  XCTAssertEqual(try formatted("fr-FR", "program.goal", 2), "Objectif hebdomadaire · 2 séances")
  XCTAssertEqual(try formatted("ja-JP", "count.focusMinutes", 2), "集中時間：2分")
  XCTAssertEqual(try formatted("ja-JP", "week.progress", 1, 3), "3回中1回")
  XCTAssertEqual(try formatted("fi-FI", "program.goal", 2), "Viikkotavoite · 2 jaksoa")
 }

 func testWeeklyChartReconcilesWithShareAndFileExport() throws {
  var calendar = Calendar(identifier: .iso8601)
  calendar.timeZone = TimeZone(secondsFromGMT: 0)!
  let monday = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 7)))
  let tuesday = monday.addingTimeInterval(86_400)
  let program = try XCTUnwrap(FocusProgram.find("gentle-start"))
  let focusTask = p17(name: "Outline", category: .writing)
  var state = p09()
  state.select(program)
  state.tasks = [focusTask]
  state.chosen = focusTask.id
  state.challengeWeekdays = [2]
  for start in [monday, monday.addingTimeInterval(600), tuesday] {
   state.nextRest = false
   state.pX3(start)
   XCTAssertTrue(state.pR8(start.addingTimeInterval(300)))
  }
  state.nextRest = false
  state.pX3(tuesday.addingTimeInterval(600))
  state.discardSession(tuesday.addingTimeInterval(675))

  let week = state.weeklyActivity(now: monday, calendar: calendar)
  let decoder = JSONDecoder()
  decoder.dateDecodingStrategy = .iso8601
  let exported = try decoder.decode([p42].self, from: state.exportSessions(useISO8601: true))
  for day in week {
   let seconds = exported.filter { $0.isCompleted && calendar.isDate($0.at, inSameDayAs: day.id) }
    .reduce(0) { $0 + $1.seconds }
   XCTAssertEqual(day.minutes, Int(seconds / 60))
  }
  XCTAssertEqual(week.map(\.minutes), [10, 5, 0, 0, 0, 0, 0])
  XCTAssertEqual(week[1].sessions.map(\.isCompleted), [true, false])
  XCTAssertEqual(state.timeByCategory(week).first?.planned, 1_200)
  XCTAssertEqual(state.timeByCategory(week).first?.actual, 975)
  XCTAssertEqual(state.challengeProgress(week, calendar: calendar), 2)
  XCTAssertEqual(state.programProgress(program, in: week), 3)
  XCTAssertEqual(state.longestStreak(calendar: calendar), 2)
  XCTAssertEqual(state.challengeProgress(state.weeklyActivity(1, now: monday, calendar: calendar), calendar: calendar), 0)

  var imported = p09()
  let file = try JSONDecoder().decode([p42].self, from: state.exportSessions())
  imported.pU1(file)
  imported.pU1(file)
  XCTAssertEqual(imported.sessions, state.sessions)
  XCTAssertEqual(imported.fruits.count, 3)
 }

 func testLegacyRecordAndTimerDecodeWithoutNewFields() throws {
  let data = Data("""
   {"work":25,"rest":5,"nextRest":false,"run":{"id":"pending","work":true,"length":1500,"remaining":1500,"end":1500,"task":"Old task"},"fruits":[{"id":"old","at":0,"seconds":900,"task":"Old task","kind":1}],"tasks":[],"daily":false,"streakNotice":false,"hour":9,"minute":0,"streakHour":19,"cloud":false,"uploaded":[],"completedNote":false}
   """.utf8)
  var state = try JSONDecoder().decode(p09.self, from: data)
  XCTAssertEqual(state.sessions.first?.planned, 900)
  XCTAssertEqual(state.sessions.first?.isCompleted, true)
  XCTAssertTrue(state.pR8(Date(timeIntervalSinceReferenceDate: 1_500)))
  XCTAssertEqual(state.sessions.map(\.id), ["old", "pending"])
 }

 func testTaskIsSnapshotAndOnlyPendingTaskCanBeSelected() {
  var a=p09(); let t=p17(name:"Draft"); a.tasks=[t]; a.chosen=t.id; a.pX3()
  a.tasks[0].name="Edited"; XCTAssertEqual(a.run?.task,"Draft")
  a.run=nil; a.tasks[0].done=true; a.pX3(); XCTAssertEqual(a.run?.task,"")
 }
 func testCloudMergeIsIdempotentAndPreservesLocalRecords() {
  let f=p42(at:.now,seconds:1500,task:"Local",kind:0)
  let g=p42(at:.now.addingTimeInterval(1500),seconds:3000,task:"Other",kind:1)
  var a=p09(); a.fruits=[f]; a.pU1([f,g,g]); a.pU1([g])
  XCTAssertEqual(Set(a.fruits.map(\.id)).count,2); XCTAssertEqual(a.fruits.count,2)
 }
 func testLocalDayAndStreakAcrossMidnightAndMissingDay() {
  var c=Calendar(identifier:.gregorian); c.timeZone=TimeZone(secondsFromGMT:10800)!
  let today=c.date(from:DateComponents(year:2026,month:11,day:15,hour:12))!
  var a=p09()
  for n in [-1,-2,-3] { a.fruits.append(p42(at:c.date(byAdding:.day,value:n,to:today)!,seconds:1500,task:"",kind:0)) }
  XCTAssertEqual(a.pS7(today,c),3)
  XCTAssertEqual(a.pN4(today,c),0)
  a.fruits.append(p42(at:today,seconds:1500,task:"",kind:0))
  XCTAssertEqual(a.pS7(today,c),4); XCTAssertEqual(a.pM6(today,c),25)
  XCTAssertEqual(a.pS7(c.date(byAdding:.day,value:2,to:today)!,c),0)
 }
 func testWeekSpansYearAndUsesCalendarBoundary() {
  var c=Calendar(identifier:.iso8601); c.timeZone=TimeZone(secondsFromGMT:0)!
  let now=c.date(from:DateComponents(year:2027,month:1,day:1))!
  let days=p09().pW2(now:now,calendar:c)
  XCTAssertEqual(days.count,7); XCTAssertEqual(c.component(.weekday,from:days[0]),2)
  XCTAssertEqual(c.component(.year,from:days[0]),2026)
 }
 func testProjectedWidgetHarvestDoesNotMutateSavedSource() {
  let now=Date.now; var source=p09(); source.pX3(now)
  var snapshot=source; snapshot.pR8(now.addingTimeInterval(1500))
  XCTAssertEqual(snapshot.fruits.count,1); XCTAssertTrue(source.fruits.isEmpty); XCTAssertNotNil(source.run)
 }
 func testNewestDurableCopyWinsAfterInterruptedPreferenceWrite() {
  var prefs=p09(); prefs.pE4=7; prefs.tasks=[p17(name:"Old")]
  var disk=prefs; disk.pE4=8; disk.tasks=[p17(name:"Newest")]
  XCTAssertEqual(p64.pB4(prefs,disk).tasks.first?.name,"Newest")
  prefs.pE4=9; prefs.tasks=[p17(name:"Preference write succeeded")]
  XCTAssertEqual(p64.pB4(prefs,disk).tasks.first?.name,"Preference write succeeded")
  XCTAssertEqual(p64.pB4(prefs,nil).tasks.first?.name,"Preference write succeeded")
 }

}
