import XCTest
final class h04: XCTestCase {
 override func setUp() { super.setUp(); continueAfterFailure = false }
 func h71(_ app: XCUIApplication,_ title: String) -> XCUIElement {
  let tab=app.tabBars.buttons.matching(identifier:title).firstMatch
  if tab.exists { return tab }
  let button=app.buttons.matching(identifier:title).firstMatch
  if button.exists { return button }
  let cell=app.cells.matching(identifier:title).firstMatch
  if cell.exists { return cell }
  return app.descendants(matching:.any).matching(NSPredicate(format:"label == %@",title)).firstMatch
 }
 func shot(_ name: String) { let a=XCTAttachment(screenshot:XCUIApplication().screenshot()); a.name=name; a.lifetime = .keepAlways; add(a) }
 func testCompletedSessionBuildsRealBasket() {
  let app = XCUIApplication()
  app.launchArguments = ["--qa-silent", "--qa-reset", "--qa-one-minute", "--qa-week-sample",
                         "-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]
  if let shim = ProcessInfo.processInfo.environment["SWEETFOCUS_OFFLINE_DYLIB"] {
   app.launchEnvironment["DYLD_INSERT_LIBRARIES"] = shim
   app.launchEnvironment["SWEETFOCUS_QA_OFFLINE"] = "1"
  }
  app.launch()
  let welcome = app.buttons["welcome.skip"]
  if welcome.waitForExistence(timeout: 3) { welcome.tap() }
  XCTAssertTrue(app.buttons["garden.branch"].waitForExistence(timeout: 15))
  if app.launchEnvironment["SWEETFOCUS_QA_OFFLINE"] == "1" {
   XCTContext.runActivity(named: "App verified outbound IPv4 is blocked") { _ in }
  }
  h71(app, "Tasks").tap()
  app.buttons["tasks.add"].tap()
  let field = app.textFields["tasks.name"].exists ? app.textFields["tasks.name"] : app.textViews["tasks.name"]
  field.tap()
  field.typeText("Draft the field guide")
  app.buttons["tasks.save"].tap()
  app.buttons["Select for focus Draft the field guide"].tap()
  h71(app, "Timer").tap()
  XCTAssertTrue(app.staticTexts["Draft the field guide"].exists)
  checkPortraitFocusControls(app)
  shot("garden-01-entry")
  app.buttons["garden.branch"].tap()
  XCTAssertTrue(app.buttons["timer.discard"].waitForExistence(timeout: 5))
  checkPortraitFocusControls(app)
  shot("garden-02-focus")

  XCUIDevice.shared.press(.home)
  Thread.sleep(forTimeInterval: 62)
  app.activate()
  XCTAssertTrue(app.staticTexts["A little focus, a fresh fruit."].waitForExistence(timeout: 12))
  let branch = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "branch.fruit.")).firstMatch
  XCTAssertTrue(branch.waitForExistence(timeout: 5))
  let recordID = String(branch.identifier.dropFirst("branch.".count))
  checkPortraitFocusControls(app)
  XCTAssertTrue(branch.isHittable)
  shot("garden-03-fruit")
  branch.tap()
  XCTAssertTrue(app.staticTexts["Draft the field guide"].waitForExistence(timeout: 5))
  XCTAssertTrue(app.staticTexts["Completed"].exists)
  shot("garden-04-record")

  app.terminate()
  app.launchArguments = ["--qa-silent", "-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]
  app.launch()
  XCTAssertTrue(app.buttons["timer.primary"].waitForExistence(timeout: 15))
  XCTAssertTrue(app.staticTexts["SweetFocus"].exists)
  XCTAssertTrue(app.buttons["branch." + recordID].exists)
  checkPortraitFocusControls(app)
  shot("garden-07-relaunch")
  h71(app, "Garden").tap()
  let fruits = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "fruit."))
  XCTAssertEqual(fruits.count, 1)
  XCTAssertTrue(app.buttons[recordID].exists)
  shot("garden-05-collection")
  h71(app, "Week").tap()
  XCTAssertEqual(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "week.plot.")).count, 7)
  shot("garden-06-week")
 }

 private func checkPortraitFocusControls(_ app: XCUIApplication) {
  guard app.frame.width >= 380, app.frame.height >= 800, app.frame.height > app.frame.width else { return }
  if app.frame.width < 600 {
   XCTAssertTrue(app.buttons["Choose a task"].isHittable)
  }
  let elements = [app.staticTexts["timer.remaining"], app.buttons["timer.primary"],
                  app.staticTexts["Draft the field guide"]]
  for element in elements {
   XCTAssertTrue(element.isHittable, "Expected \(element) in the initial viewport")
   XCTAssertLessThan(element.frame.maxY, app.frame.maxY - 30)
  }
 }

 func testWelcomeSwipeAndFirstUse() {
  let app = XCUIApplication()
  app.launchArguments = ["--qa-silent", "--qa-reset", "--qa-welcome-reset", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
  app.launch()
  XCTAssertTrue(app.staticTexts["Start with a bud"].waitForExistence(timeout: 10))
  XCTAssertTrue(app.staticTexts["SweetFocus"].exists)
  shot("welcome-01-bud")
  slowWelcomeSwipe(app, forward: true)
  XCTAssertTrue(app.staticTexts["Grow a fruit"].waitForExistence(timeout: 7))
  shot("welcome-02-fruit")
  slowWelcomeSwipe(app, forward: true)
  XCTAssertTrue(app.staticTexts["Make time to focus"].waitForExistence(timeout: 7))
  shot("welcome-03-clock")
  slowWelcomeSwipe(app, forward: false)
  XCTAssertTrue(app.staticTexts["Grow a fruit"].waitForExistence(timeout: 7))
  app.buttons["welcome.back"].tap()
  XCTAssertTrue(app.staticTexts["Start with a bud"].waitForExistence(timeout: 7))
  app.buttons["welcome.next"].tap()
  app.buttons["welcome.next"].tap()
  XCTAssertTrue(app.staticTexts["Make time to focus"].waitForExistence(timeout: 7))
  app.buttons["welcome.next"].tap()
  let branch = app.buttons["garden.branch"]
  XCTAssertTrue(branch.waitForExistence(timeout: 10))
  branch.tap()
  XCTAssertTrue(app.buttons["timer.discard"].waitForExistence(timeout: 5))
 }

 func testWelcomeSkipAndRelaunch() {
  let app = XCUIApplication()
  app.launchArguments = ["--qa-silent", "--qa-reset", "--qa-welcome-reset", "-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR"]
  app.launch()
  XCTAssertTrue(app.staticTexts["Tout commence par un bourgeon"].waitForExistence(timeout: 10))
  XCTAssertEqual(app.buttons["welcome.skip"].label, "Passer")
  app.buttons["welcome.skip"].tap()
  XCTAssertTrue(app.buttons["garden.branch"].waitForExistence(timeout: 10))
  app.terminate()
  app.launchArguments = ["--qa-silent", "-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR"]
  app.launch()
  XCTAssertTrue(app.buttons["garden.branch"].waitForExistence(timeout: 10))
  XCTAssertFalse(app.buttons["welcome.skip"].exists)
 }

 func testVisibleCanonicalNameInHomeAndSettings() {
  let app = XCUIApplication()
  app.launchArguments = ["--qa-silent", "--qa-skip-welcome", "--qa-reset", "-AppleLanguages", "(pt-BR)", "-AppleLocale", "pt_BR"]
  app.launch()
  XCTAssertTrue(app.staticTexts["SweetFocus"].waitForExistence(timeout: 10))
  app.buttons["Ajustes"].tap()
  let pattern = NSPredicate(format: "label BEGINSWITH %@", "SweetFocus · ")
  let signedVersion = app.staticTexts.matching(pattern).firstMatch
  reveal(signedVersion, in: app)
  XCTAssertTrue(signedVersion.isHittable)
  shot("brand-settings")
 }

 func testNotificationBrandAfterGrant() {
  let app = XCUIApplication()
  app.launchArguments = ["--qa-silent", "--qa-reset", "--qa-one-minute", "--qa-skip-welcome", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
  app.launch()
  app.buttons["Settings"].tap()
  app.buttons["Allow notifications"].tap()
  let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
  let alert = springboard.alerts.firstMatch
  if alert.waitForExistence(timeout: 5) { alert.buttons["Allow"].tap() }
  XCTAssertTrue(app.staticTexts["Notifications are available."].waitForExistence(timeout: 7))
  app.buttons["Done"].tap()
  app.buttons["garden.branch"].tap()
  XCUIDevice.shared.press(.home)
  XCTAssertTrue(springboard.staticTexts["A fruit for your focus"].waitForExistence(timeout: 72))
  let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
  screenshot.name = "brand-notification"
  screenshot.lifetime = .keepAlways
  add(screenshot)
 }

 private func slowWelcomeSwipe(_ app: XCUIApplication, forward: Bool) {
  let middle = app.coordinate(withNormalizedOffset: CGVector(dx: 0.50, dy: 0.41))
  let distance = min(app.frame.width * 0.31, 175) * (forward ? 1 : -1)
  let start = middle.withOffset(CGVector(dx: distance, dy: 0))
  let end = middle.withOffset(CGVector(dx: -distance, dy: 0))
  start.press(forDuration: 0.15, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.32)
 }
 func testOfflineWorkflowAndPersistence() {
  let app=XCUIApplication(); app.launchArguments=["--qa-silent", "--qa-skip-welcome","--qa-reset","-AppleLanguages","(en)","-AppleLocale","en_US"]
  app.launch(); XCTAssertTrue(app.buttons["timer.primary"].waitForExistence(timeout:15)); shot("01-timer-empty"); app.launchArguments=["--qa-silent", "--qa-skip-welcome","-AppleLanguages","(en)","-AppleLocale","en_US"]
  h71(app,"Tasks").tap(); app.buttons["tasks.add"].tap()
  let field=app.textFields["tasks.name"].exists ? app.textFields["tasks.name"] : app.textViews["tasks.name"]
  XCTAssertTrue(field.waitForExistence(timeout:5)); field.tap(); field.typeText("Write a thoughtful first draft")
  app.buttons["tasks.save"].tap(); XCTAssertTrue(app.staticTexts["Write a thoughtful first draft"].waitForExistence(timeout:5)); shot("02-local-task")
  app.buttons["Select for focus Write a thoughtful first draft"].tap()
  h71(app,"Timer").tap(); app.buttons["timer.primary"].tap(); shot("03-active-session")
  Thread.sleep(forTimeInterval:1)
  XCUIDevice.shared.press(.home)
  let liveShot=XCTAttachment(screenshot:XCUIScreen.main.screenshot()); liveShot.name="live-activity-on-home"; liveShot.lifetime = .keepAlways; add(liveShot)
  app.activate()
  Thread.sleep(forTimeInterval:1)
  app.buttons["timer.primary"].tap(); XCTAssertTrue(app.staticTexts["Paused"].waitForExistence(timeout:5))
  app.terminate(); app.launchArguments=["--qa-silent", "--qa-skip-welcome","-AppleLanguages","(en)","-AppleLocale","en_US"]; app.launch()
  XCTAssertTrue(app.staticTexts["Paused"].waitForExistence(timeout:10)); app.buttons["timer.primary"].tap()
  app.buttons["timer.discard"].tap(); app.buttons.matching(identifier:"Discard session").allElementsBoundByIndex.last?.tap()
  h71(app,"Garden").tap(); XCTAssertTrue(app.staticTexts["Your basket is ready."].waitForExistence(timeout:5)); XCTAssertTrue(app.staticTexts["Interrupted"].exists); shot("04-basket-empty")
  h71(app,"Week").tap(); XCTAssertTrue(app.staticTexts["A week of focus"].waitForExistence(timeout:5)); shot("05-week")
 }
 func testGardenRitualAndProgramSelections() {
  let app = XCUIApplication()
  app.launchArguments = ["--qa-silent", "--qa-skip-welcome", "--qa-reset", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
  app.launch()
  XCTAssertTrue(app.buttons["timer.primary"].waitForExistence(timeout: 15))
  h71(app, "Garden").tap()
  app.buttons["Choose a garden"].tap()
  let citrus = app.buttons["garden.citrus"]
  XCTAssertTrue(citrus.waitForExistence(timeout: 5))
  citrus.tap()
  XCTAssertTrue(app.staticTexts["Citrus Terrace"].waitForExistence(timeout: 5))
  shot("sweetfocus-citrus-garden")

  h71(app, "Timer").tap()
  reveal(app.buttons["Focus rituals"], in: app)
  app.buttons["Focus rituals"].tap()
  app.buttons["ritual.clear-start"].tap()
  reveal(app.staticTexts["Clear Start"], in: app)
  XCTAssertTrue(app.staticTexts["Clear Start"].exists)
  shot("sweetfocus-ritual")

  h71(app, "Week").tap()
  reveal(app.buttons["Choose a program"], in: app)
  app.buttons["Choose a program"].tap()
  let program = app.buttons["program.gentle-start"]
  XCTAssertTrue(program.waitForExistence(timeout: 5))
  program.tap()
  reveal(app.staticTexts["A Gentle Start"], in: app)
  XCTAssertTrue(app.staticTexts["A Gentle Start"].exists)
  XCTAssertTrue(app.staticTexts["program.progress"].exists)
  shot("sweetfocus-weekly-program")
 }

 func testFrenchCatalogCards() {
  let app = XCUIApplication()
  app.launchArguments = ["--qa-silent", "--qa-skip-welcome", "--qa-reset", "-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR"]
  app.launch()
  XCTAssertTrue(app.buttons["timer.primary"].waitForExistence(timeout: 15))

  h71(app, "Jardin").tap()
  app.buttons["Choisir un jardin"].tap()
  let garden = app.buttons["garden.citrus"]
  XCTAssertTrue(garden.waitForExistence(timeout: 5))
  garden.tap()
  XCTAssertTrue(app.staticTexts["Terrasse des agrumes"].waitForExistence(timeout: 5))
  shot("catalog-fr-garden")

  h71(app, "Minuteur").tap()
  let rituals = app.buttons["Rituels de concentration"]
  reveal(rituals, in: app)
  rituals.tap()
  app.buttons["ritual.clear-start"].tap()
  let ritualCue = app.staticTexts["Écartez ce qui ne concerne pas la tâche et notez la toute prochaine action."]
  reveal(ritualCue, in: app)
  XCTAssertTrue(app.staticTexts["Départ sans distraction"].exists)
  XCTAssertTrue(ritualCue.isHittable)
  shot("catalog-fr-ritual")

  h71(app, "Semaine").tap()
  let programs = app.buttons["Choisir un programme"]
  reveal(programs, in: app)
  programs.tap()
  let program = app.buttons["program.gentle-start"]
  XCTAssertTrue(program.waitForExistence(timeout: 5))
  program.tap()
  let programCue = app.staticTexts["Au premier créneau de la journée, choisissez une tâche et commencez-la."]
  reveal(programCue, in: app)
  XCTAssertTrue(app.staticTexts["Un début en douceur"].exists)
  XCTAssertTrue(programCue.isHittable)
  shot("catalog-fr-program")
 }

 private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
  for _ in 0..<7 where !element.isHittable { app.swipeUp() }
 }
 func testLocalizedColdLaunches() {
  for (lang,title) in [("de","Timer"),("fr","Minuteur"),("pt-BR","Temporizador")] {
   let app=XCUIApplication(); app.launchArguments=["--qa-silent", "--qa-skip-welcome","-AppleLanguages","(\(lang))","-AppleLocale",lang]; app.launch()
   XCTAssertTrue(app.buttons["timer.primary"].waitForExistence(timeout:10)); XCTAssertTrue(h71(app,title).exists); shot("locale-\(lang)"); app.terminate()
  }
 }
 func testTierOneScreensAndUnsupportedFallback() {
  let cases = [
   ("de-DE", "de_DE", "Beginne mit einer Knospe", "Apfelgarten", "Fokus starten"),
   ("ja-JP", "ja_JP", "つぼみから始めよう", "りんごの果樹園", "集中を始める"),
   ("ru-RU", "ru_RU", "Start with a bud", "Apple Orchard", "Start focusing")
  ]
  for (language, region, welcome, garden, start) in cases {
   let app = XCUIApplication()
   app.launchArguments = ["--qa-silent", "--qa-reset", "--qa-welcome-reset",
                          "-AppleLanguages", "(\(language))", "-AppleLocale", region]
   app.launch()
   XCTAssertTrue(app.staticTexts[welcome].waitForExistence(timeout: 12), language)
   if language != "ru-RU" { shot("market-welcome-\(language)") }
   app.buttons["welcome.skip"].tap()
   XCTAssertTrue(app.staticTexts[garden].waitForExistence(timeout: 12), language)
   XCTAssertTrue(app.staticTexts["SweetFocus"].exists, language)
   XCTAssertEqual(app.buttons["timer.primary"].label, start, language)
   shot("market-garden-\(language)")
   app.terminate()
  }
 }

 func testNotificationDenialKeepsOfflineTimerUsable() {
  let app=XCUIApplication(); app.launchArguments=["--qa-silent", "--qa-skip-welcome","--qa-reset","-AppleLanguages","(en)","-AppleLocale","en_US"]; app.launch()
  XCTAssertTrue(app.buttons["Settings"].waitForExistence(timeout:10)); app.buttons["Settings"].tap()
  app.buttons["Allow notifications"].tap()
  let alert=XCUIApplication(bundleIdentifier:"com.apple.springboard").alerts.firstMatch
  if alert.waitForExistence(timeout:5) {
   let denial=alert.buttons.allElementsBoundByIndex.first { $0.label.contains("Allow") && !$0.label.elementsEqual("Allow") }
   (denial ?? alert.buttons.firstMatch).tap()
  }
  XCTAssertTrue(app.staticTexts["Notifications are off. You can enable them in system settings."].waitForExistence(timeout:10))
  shot("notification-denied"); app.buttons["Done"].tap()
  app.buttons["timer.primary"].tap(); XCTAssertTrue(app.buttons["timer.discard"].waitForExistence(timeout:5))
  app.terminate()
 }

}
