import SwiftUI
import Combine

let rGold = gardenLight
let rCream = Color(red:1,green:0.953,blue:0.878)
let rBack = gardenInk
let rPanel = Color(red:0.10,green:0.16,blue:0.13)
struct r19: View {
 @Environment(\.nativeLaunchLink) private var nativeLaunchLink
 @EnvironmentObject var x: r8
 @Environment(\.dynamicTypeSize) private var dynamicType
 @State var tab = 0
 @State var settings = false
 @State var discard = false
 @State var day = Date.now
 @State var offset = 0
 @State private var category = FocusCategory.other
 @State private var library: FocusLibrary?
 @State private var gardenFilter: String?
 @State var entry = ""
 @State var editID: String?
 @State var editor = false
 private let pulse = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

 #if DEBUG && targetEnvironment(simulator)
 @State private var gardenPath: [String] = []

 init() {}

 init(screenshot: ScreenshotScreen, demo: p09) {
  switch screenshot {
  case .focusTimer:
   break
  case .taskList:
   _tab = State(initialValue: 1)
  case .gardenGallery:
   _library = State(initialValue: .gardens)
  case .gardenCollection, .sessionRecord:
   _tab = State(initialValue: 2)
   if let fruit = demo.branchFruit {
    _day = State(initialValue: fruit.at)
    if screenshot == .sessionRecord { _gardenPath = State(initialValue: [fruit.id]) }
   }
  case .weeklyProgress:
   _tab = State(initialValue: 3)
   let currentDays = demo.weeklyActivity().filter { $0.completed > 0 }.count
   let priorDays = demo.weeklyActivity(-1).filter { $0.completed > 0 }.count
   _offset = State(initialValue: priorDays > currentDays ? -1 : 0)
  }
 }
 #endif

 var body: some View {
  TabView(selection: $tab) {
   NavigationStack { clock }.tabItem { Label(zv("tab.timer"),systemImage:"timer") }.tag(0)
   NavigationStack { tasks }.tabItem { Label(zv("tab.tasks"),systemImage:"checklist") }.tag(1)
   gardenStack.tabItem { Label(zv("tab.basket"),systemImage:"leaf") }.tag(2)
   NavigationStack { week }.tabItem { Label(zv("tab.week"),systemImage:"chart.bar.xaxis") }.tag(3)
  }.tint(rGold).foregroundStyle(rCream)
   .sheet(isPresented: $settings) { options }
   .sheet(isPresented: $editor) { taskEditor }
   .sheet(item: $library) { librarySheet($0) }
   .confirmationDialog(zv("discard.title"), isPresented: $discard, titleVisibility: .visible) {
    Button(zv("discard.action"),role:.destructive) { x.rD8() }
    Button(zv("cancel"),role:.cancel) {}
   } message: { Text(zv(x.a.run?.work == true ? "discard.body" : "discard.rest")) }
   .alert(zv("save.title"),isPresented: Binding(get: { x.problem != nil },set: { if !$0 { x.problem = nil } })) { Button(zv("ok")) { x.problem = nil } } message: { Text(x.problem ?? "") }
   .onReceive(pulse) { _ in x.rT2() }
   .onChange(of: nativeLaunchLink, initial: true) { _, event in if event?.url.host == "timer" { tab = 0 } }
 }

 @ViewBuilder private var gardenStack: some View {
  #if DEBUG && targetEnvironment(simulator)
  if x.screenshot != nil {
   NavigationStack(path: $gardenPath) {
    basket.navigationDestination(for: String.self) { id in
     if let session = x.a.sessions.first(where: { $0.id == id }) {
      sessionDetail(session)
     }
    }
   }
  } else {
   NavigationStack { basket }
  }
  #else
  NavigationStack { basket }
  #endif
 }

 private func shell<C: View>(@ViewBuilder _ content: () -> C) -> some View {
  ScrollView { content().frame(maxWidth: 920).padding(22).frame(maxWidth:.infinity) }.background(rBack).toolbar { ToolbarItem(placement:.topBarTrailing) { Button { settings = true } label: { Image(systemName:"slider.horizontal.3") }.accessibilityLabel(zv("settings")) } }
 }
 private var clock: some View {
  GeometryReader { viewport in
   let size = viewport.size
   let artworkHeight = UIDevice.current.userInterfaceIdiom == .pad && size.width >= 660 && size.height > size.width
    ? min(780, size.height * (dynamicType.isAccessibilitySize ? 0.44 : 0.64))
    : nil
   let compactArtworkHeight = UIDevice.current.userInterfaceIdiom == .phone
    ? min(220, max(184, size.height * 0.245))
    : 228
   clockContent(portraitArtworkHeight: artworkHeight, compactArtworkHeight: compactArtworkHeight)
  }.navigationTitle(zv("tab.timer")).navigationBarTitleDisplayMode(.inline)
 }

 private func clockContent(portraitArtworkHeight: CGFloat?, compactArtworkHeight: CGFloat) -> some View {
  let garden = x.a.branchGarden
  let landscape = GardenLandscape.theme(for: garden.id)
  return shell {
   VStack(alignment: .leading, spacing: compactArtworkHeight < 228 ? 16 : 19) {
    HStack(alignment: .top) {
     VStack(alignment: .leading, spacing: 3) {
      Text(verbatim: appDisplayName).font(.caption.weight(.semibold)).tracking(2.6).foregroundStyle(gardenLight)
      Text(garden.title).font(.system(.largeTitle, design: .serif).weight(.semibold))
       .accessibilityAddTraits(.isHeader)
     }
     Spacer(minLength: 10)
     Button { library = .gardens } label: {
      Image(systemName: "leaf").font(.title3).frame(width: 46, height: 46)
       .background(.white.opacity(0.06), in: Circle())
       .overlay(Circle().strokeBorder(.white.opacity(0.15)))
     }.buttonStyle(.plain).accessibilityLabel(zv("library.gardens")).disabled(x.a.run != nil)
    }

    Group {
     if let portraitArtworkHeight {
      VStack(spacing: 0) {
       branchScene(garden, landscape, markerScale: 1.35).frame(height: portraitArtworkHeight)
       ViewThatFits(in: .horizontal) {
        HStack(spacing: 0) {
         dial.frame(minWidth: 300, maxWidth: .infinity)
         Rectangle().fill(gardenPaper.opacity(0.18)).frame(width: 1, height: 110)
          .accessibilityHidden(true)
         supporting.padding(20).frame(minWidth: 273, maxWidth: .infinity)
        }
        VStack(spacing: 0) {
         dial
         supporting.padding([.horizontal, .bottom], 18)
        }
       }
      }
     } else {
      ViewThatFits(in: .horizontal) {
       HStack(spacing: 0) {
        branchScene(garden, landscape).frame(width: 456, height: 350)
        dial.frame(minWidth: 288, maxWidth: .infinity)
       }.fixedSize(horizontal: false, vertical: true)
       VStack(spacing: 0) {
        branchScene(garden, landscape).frame(height: compactArtworkHeight)
        dial
       }
      }
     }
    }.background(Color(red: 0.095, green: 0.16, blue: 0.125))
     .clipShape(RoundedRectangle(cornerRadius: 26))
     .overlay(RoundedRectangle(cornerRadius: 26).strokeBorder(.white.opacity(0.15)))

    if portraitArtworkHeight == nil { supporting }
    HStack(alignment: .firstTextBaseline, spacing: 14) {
     Label(zvf("count.fruitToday", x.a.pN4(.now)), systemImage: "leaf.fill")
     Label(zvf("count.streakDays", x.a.pS7()), systemImage: "flame")
    }.font(.caption.weight(.medium)).foregroundStyle(gardenPaper.opacity(0.72))
   }.foregroundStyle(gardenPaper)
  }
 }

 private func branchScene(_ garden: FocusGarden, _ landscape: GardenLandscape, markerScale: CGFloat = 1) -> some View {
  let fruit = x.a.branchFruit
  let run = x.a.run
  let growing = run?.work == true
  var animated = run?.end != nil && growing
  #if DEBUG && targetEnvironment(simulator)
  if x.screenshot != nil { animated = false }
  #endif
  return GeometryReader { geo in
   ZStack(alignment: .topLeading) {
    GardenArtwork(landscape: landscape, animated: animated)
    LinearGradient(colors: [.black.opacity(0.37), .clear, .clear],
                   startPoint: .bottom, endPoint: .top).allowsHitTesting(false)
    Group {
     if let fruit {
      NavigationLink { sessionDetail(fruit) } label: {
       branchMarker { GardenFruit(id: garden.id, large: true) }
      }.buttonStyle(.plain)
       .accessibilityLabel(zv("garden.viewFruit") + " · " + sessionTitle(fruit))
       .accessibilityIdentifier("branch.fruit.\(fruit.id)")
     } else {
      Button { x.rF4() } label: {
       branchMarker { GardenBud(growing: growing) }
      }.buttonStyle(.plain)
       .accessibilityLabel(zv("garden.branch") + " · " + zv(primaryAction))
       .accessibilityIdentifier("garden.branch")
     }
    }.scaleEffect(markerScale)
     .position(x: geo.size.width * landscape.tip.x, y: geo.size.height * landscape.tip.y + 13)
   }
  }
 }

 private func branchMarker<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
  ZStack {
   Circle().fill(Color(red: 0.15, green: 0.21, blue: 0.14).opacity(0.75))
    .overlay(Circle().strokeBorder(gardenPaper.opacity(0.78), lineWidth: 1.2))
    .frame(width: 59, height: 59)
   content().accessibilityHidden(true)
  }.frame(width: 76, height: 76).contentShape(Rectangle())
 }

 private var primaryAction: String {
  guard let run = x.a.run else { return x.a.nextRest ? "start.rest" : "start.focus" }
  return run.end == nil ? "resume" : "pause"
 }

 private var dial: some View {
  let run = x.a.run
  let work = run?.work ?? !x.a.nextRest
  let finished = x.a.completedNote
  return VStack(alignment: .leading, spacing: 11) {
   ViewThatFits(in: .horizontal) {
    HStack(spacing: 10) { phaseLabel(work); Spacer(minLength: 8); stateLabel }
    VStack(alignment: .leading, spacing: 4) { phaseLabel(work); stateLabel }
   }
   TimelineView(.periodic(from: .now, by: 1)) { context in
    let total = run?.length ?? Double((x.a.nextRest ? x.a.rest : x.a.work) * 60)
    let left = run?.pL9(context.date) ?? total
    VStack(alignment: .leading, spacing: 6) {
     Text(FocusLocalization.countdown(left))
      .font(.system(size: 60, weight: .medium, design: .serif)).monospacedDigit()
      .lineLimit(1).minimumScaleFactor(0.6)
      .accessibilityIdentifier("timer.remaining")
      .accessibilityLabel(zv("remaining") + " " + Duration.seconds(left).formatted(.units(allowed:[.minutes,.seconds],width:.wide).locale(FocusLocalization.formatLocale)))
     ProgressView(value: run == nil ? 0 : min(1, max(0, 1 - left / max(1, total))))
      .tint(gardenLight).accessibilityHidden(true)
    }
   }
   if finished {
    Label(zv(x.a.nextRest ? "session.collected" : "session.rested"), systemImage: "checkmark.circle.fill")
     .font(.footnote.weight(.semibold)).foregroundStyle(gardenLight)
   }
   Button { x.rF4() } label: {
    Label(zv(primaryAction), systemImage: run != nil && run?.end != nil ? "pause.fill" : "play.fill")
     .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 11)
     .padding(.horizontal, 10).frame(minHeight: 44)
     .background(gardenLight, in: RoundedRectangle(cornerRadius: 12))
     .foregroundStyle(gardenInk)
   }.buttonStyle(.plain).accessibilityIdentifier("timer.primary")
   if run != nil {
    Button(zv("discard.action")) { discard = true }.font(.footnote).foregroundStyle(gardenPaper)
     .padding(.vertical, 4).accessibilityIdentifier("timer.discard")
   } else if x.a.nextRest {
    Button(zv("skip.rest")) { x.rK6 { $0.nextRest = false; $0.completedNote = false } }
     .font(.footnote).foregroundStyle(gardenPaper).padding(.vertical, 4)
   }
  }.padding(18)
 }

 private func phaseLabel(_ work: Bool) -> some View {
  Label(zv(work ? "phase.focus" : "phase.rest"), systemImage: work ? "viewfinder" : "leaf")
   .font(.caption.weight(.bold)).foregroundStyle(gardenLight)
 }

 private var stateLabel: some View {
  Text(zv(x.a.run == nil ? "timer.ready" : (x.a.run?.end == nil ? "timer.paused" : "timer.running")))
   .font(.caption).foregroundStyle(gardenPaper.opacity(0.82))
 }

 private var currentTask: String {
  if let run = x.a.run { return run.task.isEmpty ? zv("task.noSelection") : run.task }
  return x.a.tasks.first { $0.id == x.a.chosen && !$0.done }?.name ?? zv("task.noSelection")
 }

 private var supporting: some View {
  VStack(alignment: .leading, spacing: 12) {
   VStack(alignment: .leading, spacing: 5) {
    Text(zv("task.current")).font(.caption.weight(.semibold)).foregroundStyle(gardenLight)
    Text(currentTask).font(.system(.title2, design: .serif)).fixedSize(horizontal: false, vertical: true)
   }
   ViewThatFits(in: .horizontal) {
    HStack(spacing: 15) { taskButton; ritualButton }
    VStack(alignment: .leading, spacing: 12) { taskButton; ritualButton }
   }
   if let ritual = FocusRitual.find(x.a.run != nil ? x.a.run?.ritualID : x.a.ritualID) {
    Text(ritual.title).font(.headline)
    Text(ritual.cue).font(.subheadline).foregroundStyle(gardenPaper.opacity(0.78))
   }
  }.frame(maxWidth: .infinity, alignment: .leading)
   .padding(.leading, 14)
   .overlay(alignment: .leading) { Rectangle().fill(gardenLight.opacity(0.62)).frame(width: 2) }
 }

 private var taskButton: some View {
  Button { tab = 1 } label: { Label(zv("task.choose"), systemImage: "arrow.up.right") }
   .font(.subheadline.weight(.medium))
 }

 private var ritualButton: some View {
  Button { library = .rituals } label: { Label(zv("library.rituals"), systemImage: "metronome") }
   .font(.subheadline.weight(.medium)).disabled(x.a.run != nil)
 }

 private func sessionTitle(_ session: p42) -> String {
  session.task.isEmpty ? zv("phase.focus") : session.task
 }
 private func metric(_ value: Int,_ key: String,_ icon: String) -> some View {
  VStack(alignment:.leading,spacing:7) { Image(systemName:icon).foregroundStyle(rGold).accessibilityHidden(true); Text(value, format: .number).font(.system(size:34,weight:.bold,design:.rounded)); Text(zv(key)).font(.caption).foregroundStyle(rCream.opacity(0.6)) }.accessibilityElement(children:.combine)
 }
 private var tasks: some View {
  List {
   Section { Text(zv("task.explanation")).foregroundStyle(.secondary).listRowBackground(Color.clear) }
   ForEach(x.a.tasks) { t in
    HStack(spacing:14) {
     Button { x.rK6 { a in if let i = a.tasks.firstIndex(where: { $0.id == t.id }) { a.tasks[i].done.toggle(); if a.tasks[i].done && a.chosen == t.id { a.chosen = nil } } } } label: { Image(systemName:t.done ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(t.done ? rGold : rCream.opacity(0.5)) }.buttonStyle(.borderless).accessibilityLabel(zv(t.done ? "task.reopen" : "task.complete") + " " + t.name)
     VStack(alignment: .leading, spacing: 4) {
      Text(t.name).strikethrough(t.done).foregroundStyle(t.done ? rCream.opacity(0.4) : rCream)
      Text((t.category ?? .other).title).font(.caption).foregroundStyle(.secondary)
     }.frame(maxWidth:.infinity,alignment:.leading)
     Button { x.rK6 { $0.chosen = $0.chosen == t.id ? nil : t.id } } label: { Image(systemName:x.a.chosen == t.id ? "scope" : "plus.circle").font(.title3) }.buttonStyle(.borderless).disabled(t.done).accessibilityLabel(zv("task.select") + " " + t.name).accessibilityAddTraits(x.a.chosen == t.id ? .isSelected : [])
    }.padding(.vertical,9).listRowBackground(rPanel)
    .swipeActions { Button(role:.destructive) { x.rK6 { a in a.tasks.removeAll { $0.id == t.id }; if a.chosen == t.id { a.chosen = nil } } } label: { Label(zv("delete"),systemImage:"trash") }; Button { editID = t.id; entry = t.name; category = t.category ?? .other; editor = true } label: { Label(zv("edit"),systemImage:"pencil") }.tint(rGold) }
   }
   if x.a.tasks.isEmpty { empty("checklist", "task.empty", "task.emptyBody").listRowBackground(Color.clear) }
  }.scrollContentBackground(.hidden).background(rBack).navigationTitle(zv("tab.tasks"))
   .toolbar { ToolbarItem(placement:.topBarTrailing) { Button { entry = ""; editID = nil; category = .other; editor = true } label: { Label(zv("task.add"),systemImage:"plus") }.accessibilityIdentifier("tasks.add") } }
 }
 private var taskEditor: some View {
  NavigationStack {
   Form { TextField(zv("task.name"),text:$entry,axis:.vertical).lineLimit(1...5).onChange(of:entry) { _,v in if v.count > 200 { entry = String(v.prefix(200)) } } .accessibilityIdentifier("tasks.name")
    Picker(zv("category.label"), selection: $category) {
     ForEach(FocusCategory.allCases) { Text($0.title).tag($0) }
    }
   }
    .navigationTitle(zv(editID == nil ? "task.add" : "task.edit"))
    .toolbar { ToolbarItem(placement:.cancellationAction) { Button(zv("cancel")) { editor = false } }; ToolbarItem(placement:.confirmationAction) { Button(zv("save")) {
     let text = entry.trimmingCharacters(in:.whitespacesAndNewlines)
     x.rK6 { a in if let id = editID, let i = a.tasks.firstIndex(where: { $0.id == id }) { a.tasks[i].name = text; a.tasks[i].category = category } else { a.tasks.append(p17(name:text, category:category)) } }; editor = false
    }.disabled(entry.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty).accessibilityIdentifier("tasks.save") } }
  }.tint(rGold)
 }
 private var basket: some View {
  let visibleGarden = FocusGarden.all.first { $0.id == gardenFilter } ?? x.a.garden
  let landscape = GardenLandscape.theme(for: visibleGarden.id)
  let history = Array(x.a.sessions(on: day).reversed())
  let fruits = history.filter { record in
   record.isCompleted && (gardenFilter == nil || gardenFilter == (record.gardenID ?? defaultGardenID))
  }
  return shell {
   VStack(alignment: .leading, spacing: 22) {
    GeometryReader { geo in
     ZStack(alignment: .topLeading) {
      GardenArtwork(landscape: landscape)
      LinearGradient(colors: [.black.opacity(0.65), .clear, .clear],
                     startPoint: .topLeading, endPoint: .bottomTrailing)
       .allowsHitTesting(false)
      VStack(alignment: .leading, spacing: 9) {
       Text(visibleGarden.title).font(.system(.title, design: .serif).bold())
       Button { library = .gardens } label: { Label(zv("library.gardens"), systemImage: "leaf") }
        .buttonStyle(.plain).font(.subheadline.weight(.semibold))
      }.padding(18)
      if let fruit = fruits.first {
       NavigationLink { sessionDetail(fruit) } label: {
        branchMarker { GardenFruit(id: fruit.gardenID ?? defaultGardenID, large: true) }
       }.buttonStyle(.plain)
        .accessibilityLabel(zv("garden.viewFruit") + " · " + sessionTitle(fruit))
        .accessibilityIdentifier("fruit.\(fruit.id)")
        .position(x: geo.size.width * landscape.tip.x, y: geo.size.height * landscape.tip.y + 13)
      }
     }
    }.frame(height: 252).clipShape(RoundedRectangle(cornerRadius: 24))
    DatePicker(zv("basket.day"), selection: $day, in: ...Date.now, displayedComponents: .date)
    ViewThatFits(in: .horizontal) {
     HStack {
      gardenFilterPicker
      Spacer()
      gardenStats(fruits)
     }
     VStack(alignment: .leading, spacing: 12) { gardenFilterPicker; gardenStats(fruits) }
    }
    if fruits.isEmpty { empty("leaf", "basket.empty", "basket.emptyBody") }
    if !fruits.isEmpty {
     Divider().overlay(gardenLight.opacity(0.22))
     ForEach(fruits.dropFirst()) { fruit in
      NavigationLink { sessionDetail(fruit) } label: {
       gardenRecord(fruit, fruit: true)
      }.buttonStyle(.plain).accessibilityIdentifier("fruit.\(fruit.id)")
     }
    }
    if !history.isEmpty {
     Text(zv("session.history")).font(.system(.title2, design: .serif).bold())
     VStack(spacing: 0) {
      ForEach(history) { session in
       NavigationLink { sessionDetail(session) } label: {
        gardenRecord(session, fruit: false)
       }.buttonStyle(.plain)
       Divider().overlay(gardenLight.opacity(0.16))
      }
     }
    }
   }.foregroundStyle(gardenPaper)
  }.navigationTitle(zv("tab.basket"))
 }

 private var gardenFilterPicker: some View {
  Picker(zv("garden.filter"), selection: $gardenFilter) {
   Text(zv("garden.all")).tag(nil as String?)
   ForEach(FocusGarden.all) { Text($0.title).tag(Optional($0.id)) }
  }.pickerStyle(.menu)
 }

 private func gardenStats(_ fruits: [p42]) -> some View {
  let minutes = Int(fruits.reduce(0) { $0 + $1.seconds } / 60)
  return HStack(spacing: 12) {
   Label(zvf("count.fruitCollected", fruits.count), systemImage: "basket")
   Label(zvf("count.focusMinutes", minutes), systemImage: "clock")
  }.font(.caption).foregroundStyle(gardenPaper.opacity(0.78))
 }

 private func gardenRecord(_ session: p42, fruit: Bool) -> some View {
  HStack(spacing: 14) {
   if fruit {
    GardenFruit(id: session.gardenID ?? defaultGardenID, large: false).accessibilityHidden(true)
   } else {
    Image(systemName: session.isCompleted ? "leaf" : "stop.circle")
     .foregroundStyle(gardenLight).frame(width: 26).accessibilityHidden(true)
   }
   VStack(alignment: .leading, spacing: 4) {
    Text(sessionTitle(session)).font(.headline)
    Text(zv(session.isCompleted ? "session.finished" : "session.interrupted"))
     .font(.subheadline).foregroundStyle(gardenPaper.opacity(0.74))
   }
   Spacer()
   Text(session.at, style: .time).font(.caption).foregroundStyle(gardenLight)
   Image(systemName: "chevron.right").font(.caption).foregroundStyle(gardenLight).accessibilityHidden(true)
  }.padding(.vertical, 11).contentShape(Rectangle())
 }

 private func sessionDetail(_ session: p42) -> some View {
  let garden = FocusGarden.all.first { $0.id == session.gardenID }
  return shell {
   VStack(alignment: .leading, spacing: 22) {
    HStack(alignment: .center, spacing: 13) {
     if session.isCompleted {
      GardenFruit(id: garden?.id ?? defaultGardenID, large: true).accessibilityHidden(true)
     } else {
      Image(systemName: "stop.circle").font(.largeTitle).foregroundStyle(gardenLight).accessibilityHidden(true)
     }
     VStack(alignment: .leading, spacing: 7) {
      Text(sessionTitle(session)).font(.system(.largeTitle, design: .serif).bold())
      Text(session.at, format: .dateTime.year().month().day().hour().minute())
       .font(.subheadline).foregroundStyle(gardenPaper.opacity(0.74))
     }
    }
    Label(zv(session.isCompleted ? "session.finished" : "session.interrupted"),
          systemImage: session.isCompleted ? "checkmark.circle.fill" : "stop.circle")
     .foregroundStyle(gardenLight)
    Divider().overlay(gardenLight.opacity(0.23))
    if let category = session.category { LabeledContent(zv("category.label"), value: category.title) }
    if let garden { LabeledContent(zv("tab.basket"), value: garden.title) }
    if let ritual = FocusRitual.find(session.ritualID) { Text(ritual.title) }
    if let program = FocusProgram.find(session.programID) { Text(program.title) }
    LabeledContent(zv("time.planned"), value: duration(session.planned))
    LabeledContent(zv("time.actual"), value: duration(session.seconds))
   }.frame(maxWidth: .infinity, alignment: .leading).foregroundStyle(gardenPaper)
  }.navigationTitle(zv("session.detail"))
   .accessibilityIdentifier("session.detail")
 }
 private func duration(_ seconds: Double) -> String {
  Duration.seconds(seconds).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .abbreviated)
   .locale(FocusLocalization.formatLocale))
 }
 private var week: some View {
  shell {
   let activity = x.a.weeklyActivity(offset)
   let days = activity.map(\.id)
   let count = activity.reduce(0) { $0 + $1.completed }
   let minutes = activity.reduce(0) { $0 + $1.minutes }
   let maxMinutes = max(1, activity.map(\.minutes).max() ?? 1)
   VStack(alignment:.leading,spacing:24) {
    HStack {
     Button { offset -= 1 } label: { Image(systemName:"chevron.left").padding(10) }.accessibilityLabel(zv("week.previous"))
     Spacer(); VStack { Text(days[0],format:.dateTime.month(.abbreviated).day()); Text(days[6],format:.dateTime.month(.abbreviated).day()).foregroundStyle(rCream.opacity(0.55)) }.font(.headline); Spacer()
     Button { offset += 1 } label: { Image(systemName:"chevron.right").padding(10) }.disabled(offset >= 0).accessibilityLabel(zv("week.next"))
    }
    VStack(alignment: .leading, spacing: 14) {
     Text(zv("week.harvest")).font(.system(.title, design: .serif).bold())
     Text(zv("focus.minutes")).font(.subheadline).foregroundStyle(gardenPaper.opacity(0.76))
     if dynamicType.isAccessibilitySize {
      LazyVGrid(columns: [GridItem(.adaptive(minimum: 96))], spacing: 12) {
       ForEach(activity) { plot($0, maximum: maxMinutes) }
      }
     } else {
      HStack(spacing: 4) {
       ForEach(activity) { plot($0, maximum: maxMinutes) }
      }
     }
    }.padding(16).background(gardenLight.opacity(0.06), in: RoundedRectangle(cornerRadius: 22))
    LazyVGrid(columns: [GridItem(.adaptive(minimum: 125), alignment: .topLeading)], spacing: 16) {
     metric(count, "week.fruits", "basket.fill")
     metric(minutes, "focus.minutes", "clock")
     metric(x.a.pS7(), "streak.days", "flame.fill")
     metric(x.a.longestStreak(), "streak.record", "flag.fill")
    }.padding(.vertical, 12)
    Divider().overlay(gardenLight.opacity(0.25))
    weekComparison(activity)
    if offset == 0 { weekPlans(activity) }
    Text(zv("week.explanation")).font(.subheadline).foregroundStyle(rCream.opacity(0.55))
    ShareLink(item: x.export, preview: SharePreview(exportTitle)) { Label(zv("export"),systemImage:"square.and.arrow.up") }.padding(.vertical,10)
   }
  }.navigationTitle(zv("tab.week"))
 }
 private func plot(_ summary: FocusDay, maximum: Int) -> some View {
  let date = summary.id
  let today = Calendar.current.isDateInToday(date)
  return Button { day = date; gardenFilter = nil; tab = 2 } label: {
   VStack(spacing: 6) {
    Text(date, format: .dateTime.weekday(.abbreviated))
     .font(.caption).lineLimit(1).minimumScaleFactor(0.7)
    PlantingPlot(minutes: summary.minutes, maximum: maximum, today: today)
     .frame(height: 84)
    Text(summary.minutes, format: .number).font(.caption.monospacedDigit().weight(.semibold))
   }.frame(maxWidth: .infinity)
    .padding(.vertical, 7)
    .foregroundStyle(today ? gardenLight : gardenPaper)
    .background(today ? gardenLight.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 8))
  }.buttonStyle(.plain)
   .disabled(date > .now)
   .accessibilityLabel(date.formatted(.dateTime.weekday(.wide).year().month(.wide).day().locale(FocusLocalization.formatLocale)))
   .accessibilityValue(zvf("count.focusMinutes", summary.minutes))
   .accessibilityIdentifier("week.plot.\(date.timeIntervalSinceReferenceDate)")
 }

 private func weekComparison(_ activity: [FocusDay]) -> some View {
  let times = x.a.timeByCategory(activity)
  return VStack(alignment: .leading, spacing: 16) {
   Text(zv("time.comparison")).font(.title2.bold())
   if times.isEmpty {
    Text(zv("week.empty")).foregroundStyle(.secondary)
   } else {
    ForEach(times) { time in
     VStack(alignment: .leading, spacing: 8) {
      Text(time.id?.title ?? zv("category.none")).font(.headline)
      LabeledContent(zv("time.planned"), value: duration(time.planned))
      LabeledContent(zv("time.actual"), value: duration(time.actual))
     }.padding(16).background(rPanel, in: RoundedRectangle(cornerRadius: 16))
    }
    Text(zv("week.completions")).font(.headline)
    ForEach(activity.filter { !$0.sessions.isEmpty }) { day in
     LabeledContent(day.id.formatted(.dateTime.weekday(.wide).locale(FocusLocalization.formatLocale)),
                    value: progress(day.completed, of: day.sessions.count))
    }
   }
  }
 }

 private func weekPlans(_ activity: [FocusDay]) -> some View {
  let weekdays = Calendar.current
  let challenge = x.a.challengeProgress(activity)
  return VStack(alignment: .leading, spacing: 20) {
   VStack(alignment: .leading, spacing: 12) {
    Text(zv("challenge.title")).font(.title2.bold())
    Text(zv("challenge.body")).foregroundStyle(.secondary)
    Text(progress(challenge, of: 3)).accessibilityIdentifier("challenge.progress")
    ProgressView(value: Double(min(challenge, 3)), total: 3)
    DisclosureGroup(zv("challenge.days")) {
     ForEach(activity) { day in
      let weekday = weekdays.component(.weekday, from: day.id)
      Toggle(day.id.formatted(.dateTime.weekday(.wide).locale(FocusLocalization.formatLocale)), isOn: Binding(
       get: { x.a.challengeWeekdays?.contains(weekday) == true },
       set: { enabled in
        x.rK6 { state in
         var selected = state.challengeWeekdays ?? []
         if enabled { selected.insert(weekday) } else { selected.remove(weekday) }
         state.challengeWeekdays = selected
        }
       }))
     }
    }
   }.padding(18).background(rPanel, in: RoundedRectangle(cornerRadius: 18))
   VStack(alignment: .leading, spacing: 12) {
    Text(zv("library.programs")).font(.title2.bold())
    if let program = FocusProgram.find(x.a.programID) {
     let completed = x.a.programProgress(program, in: activity)
     Text(program.title).font(.headline)
     Text(program.cue).foregroundStyle(.secondary)
     Text(progress(completed, of: program.target)).accessibilityIdentifier("program.progress")
     ProgressView(value: Double(min(completed, program.target)), total: Double(program.target))
    }
    Button { library = .programs } label: { Label(zv("program.choose"), systemImage: "calendar.badge.plus") }
     .disabled(x.a.run != nil)
   }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
    .background(rPanel, in: RoundedRectangle(cornerRadius: 18))
  }
 }

 private func progress(_ completed: Int, of total: Int) -> String {
  zvf("week.progress", completed, total)
 }

 private func librarySheet(_ kind: FocusLibrary) -> some View {
  NavigationStack {
   Group {
    if kind == .gardens {
     gardenGallery
    } else {
     List {
      switch kind {
      case .gardens: EmptyView()
    case .rituals:
     ForEach(FocusRitual.all) { ritual in
      Button {
       x.rK6 { $0.select(ritual) }
       library = nil
      } label: {
       VStack(alignment: .leading, spacing: 6) {
        Text(ritual.title).font(.headline)
        ritualTimes(ritual)
        Text(ritual.cue).foregroundStyle(.secondary)
       }.padding(.vertical, 4)
      }.accessibilityIdentifier("ritual." + ritual.id)
     }
    case .programs:
     ForEach(FocusProgram.all) { program in
      Button {
       x.rK6 { $0.select(program) }
       library = nil
      } label: {
       VStack(alignment: .leading, spacing: 6) {
        Text(program.title).font(.headline)
        Text(program.cue).foregroundStyle(.secondary)
        if let ritual = FocusRitual.find(program.ritualID) { ritualTimes(ritual) }
        Text(zvf("program.goal", program.target)).font(.subheadline)
       }.padding(.vertical, 4)
      }.accessibilityIdentifier("program." + program.id)
     }
    }
     }
    }
   }.navigationTitle(zv(kind.rawValue))
    .toolbar { ToolbarItem(placement: .cancellationAction) { Button(zv("done")) { library = nil } } }
  }.tint(rGold)
 }

 private var gardenGallery: some View {
  ScrollView {
   LazyVGrid(columns: [GridItem(.adaptive(minimum: dynamicType.isAccessibilitySize ? 250 : 146))], spacing: 16) {
    ForEach(FocusGarden.all) { garden in
     Button {
      x.rK6 { $0.gardenID = garden.id }
      gardenFilter = garden.id
      library = nil
     } label: {
      VStack(alignment: .leading, spacing: 8) {
       GardenArtwork(landscape: GardenLandscape.theme(for: garden.id))
        .frame(height: 110).clipShape(RoundedRectangle(cornerRadius: 13))
       HStack {
        Text(garden.title).font(.system(.headline, design: .serif))
        Spacer(minLength: 0)
        if x.a.garden.id == garden.id { Image(systemName: "checkmark").foregroundStyle(gardenLight) }
       }.frame(maxWidth: .infinity, alignment: .leading)
      }.contentShape(Rectangle())
     }.buttonStyle(.plain)
      .accessibilityAddTraits(x.a.garden.id == garden.id ? [.isSelected] : [])
      .accessibilityIdentifier("garden." + garden.id)
    }
   }.padding(18)
  }.background(gardenInk).foregroundStyle(gardenPaper)
 }

 private func ritualTimes(_ ritual: FocusRitual) -> some View {
  VStack(alignment: .leading, spacing: 2) {
   Text(zv("phase.focus") + " · " + duration(Double(ritual.minutes * 60)))
   Text(zv("phase.rest") + " · " + duration(Double(ritual.breakMinutes * 60)))
  }.font(.subheadline)
 }

 private func empty(_ image: String,_ title: String,_ body: String) -> some View {
  VStack(spacing:16) { Image(systemName:image).font(.system(size:43,weight:.light)).foregroundStyle(rGold); Text(zv(title)).font(.title3.bold()); Text(zv(body)).font(.subheadline).foregroundStyle(rCream.opacity(0.6)).multilineTextAlignment(.center) }.padding(.vertical,38).frame(maxWidth:.infinity)
 }
 private var versionLabel: String {
  let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
  let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
  return "\(appDisplayName) · \(version) (\(build))"
 }

 private var options: some View {
  NavigationStack {
   Form {
    Section(zv("settings.rhythm")) {
     Stepper(value:Binding(get:{x.a.work},set:{v in x.rK6{$0.work=v; $0.ritualID=nil; $0.programID=nil}}),in:1...120) { HStack { Text(zv("phase.focus")); Spacer(); Text(Duration.seconds(x.a.work*60).formatted(.units(allowed:[.minutes],width:.abbreviated).locale(FocusLocalization.formatLocale))).foregroundStyle(rGold) } }.disabled(x.a.run != nil).accessibilityIdentifier("settings.work")
     Stepper(value:Binding(get:{x.a.rest},set:{v in x.rK6{$0.rest=v; $0.ritualID=nil; $0.programID=nil}}),in:1...60) { HStack { Text(zv("phase.rest")); Spacer(); Text(Duration.seconds(x.a.rest*60).formatted(.units(allowed:[.minutes],width:.abbreviated).locale(FocusLocalization.formatLocale))).foregroundStyle(rGold) } }.disabled(x.a.run != nil)
     Text(zv("settings.rhythmBody")).font(.caption).foregroundStyle(.secondary)
    }
    Section {
     Text(zv("notice.explain"))
     Text(x.noticeLine).font(.caption).foregroundStyle(.secondary)
     Button(zv("notice.allow")) { Task { await x.rN8() } }
     Toggle(zv("notice.daily"),isOn:Binding(get:{x.a.daily},set:{v in x.rK6{$0.daily=v}}))
     DatePicker(zv("notice.time"),selection:Binding(get:{Calendar.current.date(bySettingHour:x.a.hour,minute:x.a.minute,second:0,of:.now)!},set:{v in x.rK6{$0.hour=Calendar.current.component(.hour,from:v); $0.minute=Calendar.current.component(.minute,from:v)}}),displayedComponents:.hourAndMinute)
     Toggle(zv("notice.streakToggle"),isOn:Binding(get:{x.a.streakNotice},set:{v in x.rK6{$0.streakNotice=v}}))
     Stepper(value:Binding(get:{x.a.streakHour},set:{v in x.rK6{$0.streakHour=v}}),in:0...23) { HStack { Text(zv("notice.evening")); Spacer(); Text(Calendar.current.date(bySettingHour:x.a.streakHour,minute:0,second:0,of:.now)!,style:.time) } }
     Text(zv("notice.window")).font(.caption).foregroundStyle(.secondary)
     Link(zv("system.settings"),destination:URL(string:UIApplication.openSettingsURLString)!)
    } header: { Text(zv("settings.reminders")) }
   Fbe69b(encode: x.preparebe69b, apply: x.acceptbe69b)
    Section(zv("privacy")) { Text(zv("privacy.body")).font(.subheadline); Text(zv("privacy.activity")).font(.caption).foregroundStyle(.secondary); Text(verbatim: versionLabel).font(.caption).foregroundStyle(.secondary) }
   }.navigationTitle(zv("settings")).toolbar { ToolbarItem(placement:.confirmationAction) { Button(zv("done")) { settings=false } } }
  }.tint(rGold).presentationDragIndicator(.visible)
 }
}

private enum FocusLibrary: String, Identifiable {
 case gardens = "library.gardens"
 case rituals = "library.rituals"
 case programs = "library.programs"

 var id: String { rawValue }
}

private var exportTitle: String {
 zvf("export.filename", appDisplayName)
}

import UniformTypeIdentifiers

private struct Fbe69b:View {
 let encode:() throws -> Data
 let apply:(Data) throws -> Void
 @State private var exporting=false
 @State private var importing=false
 @State private var document:Envelope?
 @State private var status=""
 private struct Envelope:FileDocument {
  static var readableContentTypes:[UTType]{[.json]}
  let contents:Data
  init(contents:Data){self.contents=contents}
  init(configuration:ReadConfiguration)throws{guard let data=configuration.file.regularFileContents else{throw CocoaError(.fileReadCorruptFile)};contents=data}
  func fileWrapper(configuration:WriteConfiguration)throws->FileWrapper{FileWrapper(regularFileWithContents:contents)}
 }
 var body:some View {
  VStack(alignment:.leading,spacing:12){
   Button {do {let payload=try encode();let obj=try JSONSerialization.jsonObject(with:payload,options:[.fragmentsAllowed])
    document=Envelope(contents:try JSONSerialization.data(withJSONObject:["format":"com.fruitfocus.app/1","payload":obj]));status="";exporting=true
   }catch{status=zv("file.exportFailed")}} label:{Label(zv("file.export"),systemImage:"square.and.arrow.up")}.buttonStyle(.borderless)
   Button {importing=true} label:{Label(zv("file.import"),systemImage:"square.and.arrow.down")}.buttonStyle(.borderless)
   if !status.isEmpty{Text(status).font(.footnote).foregroundStyle(.secondary)}
  }.fileExporter(isPresented:$exporting,document:document,contentType:.json,defaultFilename: exportTitle){
   if case .failure=$0{status=zv("file.exportFailed")}
  }.fileImporter(isPresented:$importing,allowedContentTypes:[.json]){
   do {let url=try $0.get();let scoped=url.startAccessingSecurityScopedResource();defer{if scoped{url.stopAccessingSecurityScopedResource()}}
    guard let size=try url.resourceValues(forKeys:[.fileSizeKey]).fileSize,size>0,size<100_000_000 else{throw CocoaError(.fileReadTooLarge)}
    let raw=try JSONSerialization.jsonObject(with:Data(contentsOf:url))
    guard let envelope=raw as? [String:Any],envelope["format"] as? String=="com.fruitfocus.app/1",let payload=envelope["payload"] else{throw CocoaError(.fileReadCorruptFile)}
    try apply(JSONSerialization.data(withJSONObject:payload,options:[.fragmentsAllowed]));status=zv("file.imported")
   }catch {
    if (error as? CocoaError)?.code != .userCancelled { status=zv("file.importFailed") }
   }
  }
 }
}
