import SwiftUI

struct GardenWelcome: View {
 let finish: () -> Void
 @Environment(\.accessibilityReduceMotion) private var reduceMotion
 @State private var page = 0
 @State private var position = 0.0

 private let names = ["bud", "fruit", "clock"]
 private var movement: Animation? { reduceMotion ? nil : .spring(response: 0.48, dampingFraction: 0.86) }

 var body: some View {
  GeometryReader { geo in
   ZStack {
    WelcomeColor(position: position).ignoresSafeArea()
    ScrollView {
     VStack(spacing: 0) {
      HStack {
       Text(verbatim: appDisplayName).font(.caption.weight(.bold)).tracking(3)
       Spacer()
       Button(zv("welcome.skip"), action: finish)
        .font(.subheadline.weight(.semibold)).padding(.horizontal, 12).frame(minHeight: 44)
        .background(.white.opacity(0.10), in: Capsule())
        .accessibilityIdentifier("welcome.skip")
      }
      Spacer(minLength: 0)
      WelcomeArt(position: position).frame(height: min(390, max(240, geo.size.height * 0.45)))
       .accessibilityHidden(true)
      Spacer(minLength: 0)
      VStack(spacing: 10) {
       ViewThatFits(in: .vertical) {
        animatedCopy.frame(minHeight: 126)
        pageCopy(page)
       }
       pageControls
      }
      .padding(.bottom, 14)
     }.padding(.horizontal, 22)
      .frame(maxWidth: 570)
      .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .center)
    }.scrollBounceBehavior(.basedOnSize)
   }.contentShape(Rectangle())
    .simultaneousGesture(drag(width: min(570, geo.size.width)))
    .foregroundStyle(gardenPaper)
    .accessibilityIdentifier("welcome.carousel")
  }
 }

 private var animatedCopy: some View {
  ZStack {
   ForEach(names.indices, id: \.self) { index in
    let shift = Double(index) - position
    pageCopy(index)
     .opacity(max(0, 1 - abs(shift) * 1.98))
     .offset(x: reduceMotion ? 0 : shift * 66)
     .accessibilityHidden(index != page)
   }
  }.clipped()
 }

 private func pageCopy(_ index: Int) -> some View {
  VStack(spacing: 8) {
   Text(zv("welcome." + names[index] + ".title"))
    .font(.system(.largeTitle, design: .serif).weight(.bold))
    .accessibilityAddTraits(.isHeader)
   Text(zv("welcome." + names[index] + ".body"))
    .font(.body).foregroundStyle(gardenPaper.opacity(0.86))
  }.multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
   .frame(maxWidth: .infinity)
   .accessibilityIdentifier("welcome.page." + names[index])
 }

 private var pageControls: some View {
  VStack(spacing: 11) {
   HStack(spacing: 2) {
    ForEach(names.indices, id: \.self) { index in
     Button {
      go(to: index)
     } label: {
      Capsule().fill(index == page ? gardenLight : gardenPaper.opacity(0.35))
       .frame(width: index == page ? 18 : 6, height: 6)
       .frame(width: 44, height: 44)
       .contentShape(Rectangle())
     }.buttonStyle(.plain)
      .accessibilityLabel(zvf("welcome.step", index + 1, names.count))
      .accessibilityAddTraits(index == page ? [.isSelected] : [])
    }
   }
   HStack(spacing: 9) {
    if page > 0 {
     Button {
      go(to: page - 1)
     } label: {
      Image(systemName: "chevron.backward").font(.headline)
       .frame(width: 50, height: 50)
       .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 13))
     }.buttonStyle(.plain).accessibilityLabel(zv("welcome.back"))
      .accessibilityIdentifier("welcome.back")
    }
    Button {
     go(to: page + 1)
    } label: {
     Label(zv(page == names.count - 1 ? "welcome.enter" : "welcome.next"), systemImage: "arrow.forward")
      .font(.headline).frame(maxWidth: .infinity).padding(.horizontal, 14)
      .padding(.vertical, 11).frame(minHeight: 50)
      .foregroundStyle(gardenInk).background(gardenLight, in: RoundedRectangle(cornerRadius: 13))
    }.buttonStyle(.plain).accessibilityIdentifier("welcome.next")
   }
  }
 }

 private func go(to index: Int) {
  if index == names.count {
   finish()
   return
  }
  page = min(names.count - 1, max(0, index))
  withAnimation(movement) { position = Double(page) }
 }

 private func drag(width: Double) -> some Gesture {
  DragGesture(minimumDistance: 12)
   .onChanged { value in
    let x = value.translation.width
    guard !reduceMotion, abs(x) > abs(value.translation.height) else { return }
    position = min(2, max(0, Double(page) - 1.16 * x / width))
   }
   .onEnded { value in
    let x = value.translation.width
    guard abs(x) > abs(value.translation.height) else { go(to: page); return }
    let projected = value.predictedEndTranslation.width
    let advance = x < -width * 0.19 || projected < -width * 0.26
    let reverse = x > width * 0.19 || projected > width * 0.26
    go(to: page + (advance ? 1 : (reverse ? -1 : 0)))
   }
 }
}

private struct WelcomeColor: View, Animatable {
 var position: Double
 var animatableData: Double { get { position } set { position = newValue } }

 var body: some View {
  LinearGradient(colors: [
   welcomeColor(0x263E36, 0x5D3149, 0x1B3D51, position),
   welcomeColor(0x41593B, 0x723C44, 0x254751, position),
   welcomeColor(0x132A22, 0x30222E, 0x122C28, position)
  ], startPoint: .topTrailing, endPoint: .bottomLeading)
 }
}

private func welcomeColor(_ a: UInt32, _ b: UInt32, _ c: UInt32, _ progress: Double) -> Color {
 let p = min(2, max(0, progress))
 let start = p <= 1 ? a : b
 let end = p <= 1 ? b : c
 let t = p <= 1 ? p : p - 1
 func component(_ shift: Int) -> Double {
  let first = Double((start >> shift) & 255)
  let last = Double((end >> shift) & 255)
  return (first + (last - first) * t) / 255
 }
 return Color(red: component(16), green: component(8), blue: component(0))
}

private struct WelcomeArt: View, Animatable {
 var position: Double
 var animatableData: Double { get { position } set { position = newValue } }

 var body: some View {
  Canvas { context, size in
   let p = min(2, max(0, position))
   let width = min(size.width, size.height * 1.25)
   let radius = width * (p <= 1 ? 0.24 + 0.06 * p : 0.30 + 0.015 * (p - 1))
   let center = CGPoint(x: size.width * (0.50 + 0.045 * sin(p * .pi / 2)), y: size.height * (0.52 - p * 0.025))
   let stem = CGPoint(x: center.x, y: center.y - radius * (0.59 + 0.13 * p))
   let glow = welcomeColor(0xEFDA9E, 0xFFB88C, 0xA7E0CE, p)

   for i in 0..<4 {
    let r = radius * (1.25 + 0.25 * Double(i))
    let point = CGPoint(x: center.x - width * 0.05 * p, y: center.y)
    context.stroke(Path(ellipseIn: CGRect(x: point.x-r, y: point.y-r, width: r*2, height: r*2)),
                   with: .color(glow.opacity(0.17 - Double(i) * 0.026)), lineWidth: 1)
   }
   for i in 0..<28 {
    let angle = Double(i) * 2.399 + p * (i.isMultiple(of: 2) ? 0.48 : -0.24)
    let distance = radius * (1.32 + Double((i * 13) % 17) / 29.0)
    let d = i.isMultiple(of: 5) ? 3.2 : 1.5
    let x = center.x + cos(angle) * distance, y = center.y + sin(angle) * distance
    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: d, height: d)), with: .color(glow.opacity(0.63)))
   }

   var branch = Path()
   branch.move(to: CGPoint(x: size.width + 10, y: size.height * (0.84 - 0.12 * p)))
   branch.addQuadCurve(to: CGPoint(x: size.width * (0.31 + 0.04 * p), y: stem.y - radius * 0.23),
                       control: CGPoint(x: size.width * (0.83 - 0.12 * p), y: stem.y - radius * (0.2 + p * 0.15)))
   context.stroke(branch, with: .color(welcomeColor(0x91A662, 0xB68D65, 0x788D6B, p)),
                  style: .init(lineWidth: width * 0.034, lineCap: .round))
   let leafOrigin = CGPoint(x: stem.x + radius * (0.30 + 0.18 * p), y: stem.y - radius * 0.15)
   drawLeaf(context, at: leafOrigin, width: radius, progress: p)

   let silhouette = contour(at: center, radius: radius, progress: p)
   let face = welcomeColor(0xE2B8A0, 0xF26862, 0x223D43, p)
   let highlight = welcomeColor(0xFFF0B7, 0xFFBB86, 0x5A817A, p)
   context.fill(silhouette, with: .linearGradient(.init(colors: [highlight, face]),
                startPoint: CGPoint(x: center.x-radius, y: center.y-radius),
                endPoint: CGPoint(x: center.x+radius, y: center.y+radius)))
   context.stroke(silhouette, with: .color(glow.opacity(0.80)), lineWidth: 1.6)
   let bloom = 1 - min(1, p)
   if bloom > 0 {
    for index in [-1, 1] {
     var petal = Path()
     petal.move(to: CGPoint(x: center.x, y: center.y + radius * 0.88))
     petal.addQuadCurve(to: CGPoint(x: center.x + radius * Double(index) * 0.50, y: center.y - radius * 0.52),
                       control: CGPoint(x: center.x + radius * Double(index) * 0.65, y: center.y + radius * 0.18))
     context.stroke(petal, with: .color(Color.white.opacity(bloom * 0.52)), lineWidth: 1.4)
    }
   }
   let dial = max(0, p - 1)
   if dial > 0 { drawDial(context, center: center, radius: radius, alpha: dial) }
  }
 }

 private func contour(at center: CGPoint, radius: Double, progress: Double) -> Path {
  var path = Path()
  for i in 0...128 {
   let angle = Double(i) / 128 * 2 * .pi
   let s = sin(angle)
   let c = cos(angle)
   let bud = CGPoint(x: c * (0.64 - 0.15 * s), y: s * 1.04)
   let indent = max(0, -s)
   let apple = CGPoint(x: c * (1 - 0.12 * s), y: s * 0.89 + 0.22 * pow(indent, 16))
   let circle = CGPoint(x: c, y: s)
   let source = progress <= 1 ? bud : apple
   let target = progress <= 1 ? apple : circle
   let t = progress <= 1 ? progress : progress - 1
   let point = CGPoint(x: center.x + radius * (source.x + (target.x - source.x) * t),
                       y: center.y + radius * (source.y + (target.y - source.y) * t))
   if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
  }
  path.closeSubpath()
  return path
 }

 private func drawLeaf(_ context: GraphicsContext, at origin: CGPoint, width: Double, progress: Double) {
  let tip = CGPoint(x: origin.x + width * (0.76 + 0.16 * progress), y: origin.y - width * (0.69 - 0.11 * progress))
  var leaf = Path()
  leaf.move(to: origin)
  leaf.addQuadCurve(to: tip, control: CGPoint(x: origin.x + width * 0.10, y: tip.y - width * 0.24))
  leaf.addQuadCurve(to: origin, control: CGPoint(x: tip.x - width * 0.03, y: origin.y + width * 0.30))
  context.fill(leaf, with: .color(welcomeColor(0xC5CA78, 0xDDCA77, 0xBBDA8D, progress)))
  var vein = Path()
  vein.move(to: origin)
  vein.addQuadCurve(to: tip, control: CGPoint(x: origin.x + width * 0.53, y: origin.y - width * 0.42))
  context.stroke(vein, with: .color(gardenInk.opacity(0.55)), lineWidth: 1.4)
 }

 private func drawDial(_ context: GraphicsContext, center: CGPoint, radius: Double, alpha: Double) {
  for i in 0..<24 {
   let a = Double(i) / 24 * 2 * .pi
   let reach = i.isMultiple(of: 2) ? 0.72 : 0.80
   var tick = Path()
   tick.move(to: CGPoint(x: center.x + cos(a) * radius * reach, y: center.y + sin(a) * radius * reach))
   tick.addLine(to: CGPoint(x: center.x + cos(a) * radius * 0.87, y: center.y + sin(a) * radius * 0.87))
   context.stroke(tick, with: .color(gardenPaper.opacity(alpha * 0.88)),
                  style: .init(lineWidth: i.isMultiple(of: 2) ? 2 : 1, lineCap: .round))
  }
  var hands = Path()
  hands.move(to: CGPoint(x: center.x - radius * 0.31, y: center.y + radius * (0.11 + 0.11 * (1-alpha))))
  hands.addLine(to: center)
  hands.addLine(to: CGPoint(x: center.x + radius * 0.33, y: center.y - radius * (0.50 + 0.08 * alpha)))
  context.stroke(hands, with: .color(gardenLight.opacity(alpha)), style: .init(lineWidth: 3.8, lineCap: .round, lineJoin: .round))
 }
}
