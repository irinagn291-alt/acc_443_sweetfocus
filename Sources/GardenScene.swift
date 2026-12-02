import SwiftUI

let gardenInk = Color(red: 0.045, green: 0.095, blue: 0.083)
let gardenPaper = Color(red: 0.98, green: 0.94, blue: 0.83)
let gardenLight = Color(red: 0.84, green: 0.91, blue: 0.57)

private func pigment(_ value: UInt32) -> Color {
 Color(red: Double(value >> 16 & 255) / 255, green: Double(value >> 8 & 255) / 255,
       blue: Double(value & 255) / 255)
}

struct GardenLandscape {
 enum Plant { case orchard, silo, trellis, beds, palm }
 let plant: Plant
 let top: UInt32
 let horizon: UInt32
 let foliage: UInt32
 let ground: UInt32
 let light: UInt32
 let sunX: Double
 let night: Bool

 init(_ plant: Plant, _ top: UInt32, _ horizon: UInt32, _ foliage: UInt32, _ ground: UInt32,
      _ light: UInt32, _ sunX: Double, night: Bool = false) {
  self.plant = plant
  self.top = top
  self.horizon = horizon
  self.foliage = foliage
  self.ground = ground
  self.light = light
  self.sunX = sunX
  self.night = night
 }

 static let all: [String: Self] = [
  "orchard": .init(.orchard, 0x213B35, 0xB99B68, 0x477653, 0x233F32, 0xFFE1A5, 0.26),
  "citrus": .init(.silo, 0x325761, 0xFFA876, 0x597346, 0x284735, 0xFFE3A0, 0.23),
  "pear": .init(.silo, 0x4D6B6A, 0xC0CA85, 0x71915D, 0x324C3B, 0xFFFFC1, 0.53),
  "berry": .init(.beds, 0x3D344D, 0xE99B9F, 0x598263, 0x392F44, 0xFFCDAC, 0.22),
  "lemon": .init(.orchard, 0x527576, 0xDFC47C, 0x859058, 0x464E32, 0xFFF0A3, 0.53),
  "vine": .init(.trellis, 0x1C2842, 0x7C6599, 0x53756C, 0x303551, 0xDFD6FF, 0.20, night: true),
  "peach": .init(.orchard, 0x5D4754, 0xF9BA90, 0x6E8255, 0x474739, 0xFFDEAD, 0.34),
  "cherry": .init(.silo, 0x442C43, 0xE4808B, 0x85637B, 0x3A384E, 0xFFE0BE, 0.49),
  "mango": .init(.palm, 0x275877, 0xEBC76D, 0x59784C, 0x2F4844, 0xFFE89E, 0.21),
  "melon": .init(.beds, 0x23505A, 0x83B99F, 0x5D8460, 0x26483F, 0xDFE8AC, 0.56),
  "kiwi": .init(.trellis, 0x263E37, 0x8FA66E, 0x6B975B, 0x2A4D3D, 0xE7EBAC, 0.31),
  "pineapple": .init(.palm, 0x472F56, 0xDF937B, 0x60916B, 0x33404A, 0xFFD98D, 0.55)
 ]

 static func theme(for id: String) -> Self { all[id] ?? all[defaultGardenID]! }
 var seed: Int { Int(top % 997) }
 var tip: UnitPoint {
  switch plant {
  case .orchard: UnitPoint(x: 0.59, y: 0.43)
  case .silo: UnitPoint(x: 0.47, y: 0.53)
  case .trellis: UnitPoint(x: 0.61, y: 0.39)
  case .beds: UnitPoint(x: 0.52, y: 0.61)
  case .palm: UnitPoint(x: 0.43, y: 0.44)
  }
 }
}

struct GardenArtwork: View {
 let landscape: GardenLandscape
 var animated = false
 @Environment(\.accessibilityReduceMotion) private var reduceMotion

 var body: some View {
  TimelineView(.animation(minimumInterval: 1.0 / 16, paused: !animated || reduceMotion)) { time in
   Canvas(opaque: true) { context, size in
    let painter = GardenPainter(context: context, size: size, theme: landscape)
    painter.paint(time: animated && !reduceMotion ? time.date.timeIntervalSinceReferenceDate : 0)
   }
  }.accessibilityHidden(true).allowsHitTesting(false)
 }
}

private struct GardenPainter {
 let context: GraphicsContext
 let size: CGSize
 let theme: GardenLandscape

 var scale: Double { min(size.width / 400, size.height / 250) }
 func point(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x * size.width, y: y * size.height) }
 func sample(_ index: Int, _ salt: Int) -> Double {
  let n = (index * 2591 + salt * 769 + theme.seed * 401) % 16127
  return Double((n * n + 1349 * n) % 16127) / 16127
 }
 func shape(_ color: Color, _ draw: (inout Path) -> Void) {
  var path = Path()
  draw(&path)
  path.closeSubpath()
  context.fill(path, with: .color(color))
 }
 func line(_ color: Color, _ width: Double, _ draw: (inout Path) -> Void) {
  var path = Path()
  draw(&path)
  context.stroke(path, with: .color(color),
                 style: StrokeStyle(lineWidth: width * scale, lineCap: .round, lineJoin: .round))
 }
 func oval(_ x: Double, _ y: Double, _ width: Double, _ height: Double, _ color: Color) {
  let center = point(x, y)
  let rect = CGRect(x: center.x - width * scale / 2, y: center.y - height * scale / 2,
                    width: width * scale, height: height * scale)
  context.fill(Path(ellipseIn: rect), with: .color(color))
 }

 func paint(time: Double) {
  let sky = Path(CGRect(origin: .zero, size: size))
  context.fill(sky, with: .linearGradient(Gradient(stops: [
   .init(color: pigment(theme.top), location: 0), .init(color: pigment(theme.horizon), location: 0.70),
   .init(color: pigment(theme.ground), location: 1)
  ]), startPoint: .zero, endPoint: point(0, 1)))
  atmosphere()
  hills()
  distantTrees()
  foreground()
  mainPlant()
  highlights(time)
 }

 func atmosphere() {
  let sun = pigment(theme.light)
  if theme.night {
   for i in 0..<32 { oval(sample(i, 1), sample(i, 7) * 0.60, 1.5, 1.5, sun.opacity(0.65)) }
  }
  oval(theme.sunX, 0.28, 110, 110, sun.opacity(0.12))
  oval(theme.sunX, 0.28, 86, 86, sun.opacity(0.19))
  oval(theme.sunX, 0.28, 67, 67, sun)
  for i in 0..<22 {
   let x = sample(i, 37) * 0.92
   let y = 0.14 + sample(i, 4) * 0.52
   let span = 0.012 + sample(i, 13) * 0.15
   line(sun.opacity(i.isMultiple(of: 3) ? 0.15 : 0.08), i.isMultiple(of: 3) ? 1.5 : 0.6) {
    $0.move(to: point(x, y)); $0.addLine(to: point(x + span, y))
   }
  }
 }

 func hills() {
  for i in 0..<3 {
   let y = 0.56 + Double(i) * 0.09
   let lift = 0.10 + sample(i, 83) * 0.08
   shape(pigment(theme.ground).opacity(0.36 + Double(i) * 0.30)) {
    $0.move(to: point(0, y - lift * 0.54))
    $0.addCurve(to: point(1, y - lift),
                control1: point(0.35, y - lift * 2), control2: point(0.64, y + lift))
    $0.addLine(to: point(1, 1)); $0.addLine(to: point(0, 1))
   }
  }
  shape(pigment(theme.horizon).opacity(0.35)) {
   $0.move(to: point(0.48, 0.66))
   $0.addQuadCurve(to: point(0.24, 1), control: point(0.45, 0.78))
   $0.addLine(to: point(0.60, 1))
   $0.addQuadCurve(to: point(0.49, 0.66), control: point(0.52, 0.79))
  }
 }

 func distantTrees() {
  for i in 0..<25 {
   let x = Double(i) / 24 + (sample(i, 2) - 0.5) * 0.055
   let y = 0.67 + abs(x - 0.50) * 0.14 + sample(i, 8) * 0.04
   let h = 0.03 + sample(i, 11) * 0.08
   let leaf = pigment(theme.foliage).opacity(0.60)
   line(pigment(theme.ground), 1.2) {
    $0.move(to: point(x, y)); $0.addLine(to: point(x - 0.006, y - h))
   }
   if theme.plant == .silo || theme.plant == .palm {
    leafShape(x, y - h * 0.67, -0.003, -h * 0.55, leaf)
   } else {
    oval(x, y - h * 0.6, h * 170, h * 200, leaf)
   }
  }
 }

 func foreground() {
  let ground = pigment(theme.ground)
  shape(ground) {
   $0.move(to: point(0, 0.85)); $0.addQuadCurve(to: point(1, 0.79), control: point(0.45, 0.96))
   $0.addLine(to: point(1, 1)); $0.addLine(to: point(0, 1))
  }
  for i in 0..<66 {
   let x = sample(i, 26)
   let y = 0.80 + sample(i, 6) * 0.20
   let h = 0.012 + sample(i, 19) * 0.053
   let green = pigment(theme.foliage).opacity(0.18 + sample(i, 53) * 0.52)
   leafShape(x, y, (sample(i, 44) - 0.5) * 0.07, -h, green)
   if i.isMultiple(of: 7) { oval(x + 0.004, y - h, 2.5, 2.5, pigment(theme.light).opacity(0.62)) }
  }
 }

 func mainPlant() {
  let wood = pigment(theme.ground).opacity(0.96)
  let foliage = pigment(theme.foliage)
  let tip = theme.tip
  switch theme.plant {
  case .orchard, .silo:
   let tall = theme.plant == .silo
   branch(from: (1.05, 0.99), to: (0.79, 0.05), control: (0.78, 0.64), width: tall ? 24 : 34, color: wood)
   branch(from: (0.90, 0.72), to: (0.95, 0.10), control: (1.02, 0.36), width: 15, color: wood)
   branch(from: (0.86, 0.44), to: (0.58, 0.08), control: (0.70, 0.31), width: 8, color: wood)
   branch(from: (0.85, 0.55), to: (tip.x, tip.y), control: (0.76, tip.y - 0.05), width: 8, color: wood)
   branch(from: (0.95, 0.71), to: (0.58, 0.74), control: (0.79, 0.56), width: 7, color: wood)
   cluster(0.80, 0.19, w: tall ? 0.15 : 0.27, h: tall ? 0.24 : 0.15, amount: 94)
   cluster(0.99, 0.34, w: 0.19, h: tall ? 0.23 : 0.14, amount: 60)
   cluster(0.71, 0.63, w: 0.16, h: 0.10, amount: 42)
  case .trellis:
   for x in [0.09, 0.87] {
    line(wood, 7) { $0.move(to: point(x, 0.92)); $0.addLine(to: point(x, 0.31)) }
   }
   line(wood, 6) { $0.move(to: point(0.03, 0.42)); $0.addQuadCurve(to: point(0.95, 0.42), control: point(0.49, -0.24)) }
   line(wood, 4) { $0.move(to: point(0.05, 0.47)); $0.addQuadCurve(to: point(0.94, 0.47), control: point(0.49, -0.06)) }
   branch(from: (0.88, 0.58), to: (tip.x, tip.y), control: (0.74, 0.12), width: 9, color: foliage)
   cluster(0.25, 0.22, w: 0.28, h: 0.10, amount: 63)
   cluster(0.80, 0.25, w: 0.25, h: 0.13, amount: 69)
   cluster(0.88, 0.54, w: 0.10, h: 0.16, amount: 39)
  case .beds:
   cluster(0.13, 0.75, w: 0.22, h: 0.20, amount: 72)
   cluster(0.88, 0.74, w: 0.23, h: 0.21, amount: 69)
   branch(from: (0.76, 0.89), to: (tip.x, tip.y), control: (0.64, 0.58), width: 7, color: foliage)
   branch(from: (0.42, 0.91), to: (0.26, 0.64), control: (0.52, 0.78), width: 5, color: foliage)
  case .palm:
   branch(from: (0.99, 0.97), to: (0.76, 0.25), control: (0.81, 0.67), width: 24, color: wood)
   for i in 0..<9 {
    let x = (Double(i) - 4) * 0.081
    let y = -0.24 + abs(Double(i) - 4) * 0.092
    leafShape(0.76, 0.26, x, y, pigment(theme.foliage).opacity(0.68 + sample(i, 23) * 0.32))
   }
   branch(from: (0.76, 0.28), to: (tip.x, tip.y), control: (0.49, 0.22), width: 6, color: foliage)
   cluster(0.19, 0.84, w: 0.18, h: 0.10, amount: 35)
  }
  leafShape(tip.x + 0.012, tip.y - 0.045, -0.075, -0.075, foliage)
  leafShape(tip.x + 0.026, tip.y - 0.065, 0.08, -0.058, pigment(theme.horizon).opacity(0.80))
 }

 func branch(from a: (Double, Double), to b: (Double, Double), control c: (Double, Double),
             width: Double, color: Color) {
  line(color, width) { $0.move(to: point(a.0, a.1)); $0.addQuadCurve(to: point(b.0, b.1), control: point(c.0, c.1)) }
  line(pigment(theme.light).opacity(0.24), max(1, width * 0.1)) {
   $0.move(to: point(a.0 - 0.006, a.1))
   $0.addQuadCurve(to: point(b.0, b.1), control: point(c.0 - 0.01, c.1 - 0.013))
  }
 }
 func leafShape(_ x: Double, _ y: Double, _ dx: Double, _ dy: Double, _ color: Color) {
  let a = point(x, y); let b = point(x + dx, y + dy)
  let mid = point(x + dx * 0.52, y + dy * 0.52)
  let bend = CGPoint(x: -dy * size.height * 0.23, y: dx * size.width * 0.23)
  shape(color) {
   $0.move(to: a); $0.addQuadCurve(to: b, control: CGPoint(x: mid.x + bend.x, y: mid.y + bend.y))
   $0.addQuadCurve(to: a, control: CGPoint(x: mid.x - bend.x, y: mid.y - bend.y))
  }
 }
 func cluster(_ centerX: Double, _ centerY: Double, w: Double, h: Double, amount: Int) {
  for i in 0..<amount {
   let angle = sample(i, Int(centerX * 100)) * 2 * .pi
   let radius = sqrt(sample(i, Int(centerY * 300)))
   let x = centerX + cos(angle) * radius * w
   let y = centerY + sin(angle) * radius * h
   let dx = (sample(i, 31) - 0.5) * 0.11
   let dy = 0.014 + sample(i, 63) * 0.06
   let shade = i.isMultiple(of: 9) ? theme.horizon : (i.isMultiple(of: 3) ? theme.ground : theme.foliage)
   leafShape(x, y, dx, -dy, pigment(shade).opacity(0.50 + sample(i, 48) * 0.45))
  }
 }
 func highlights(_ time: Double) {
  let light = pigment(theme.light)
  for i in 0..<36 {
   let phase = Double(i) * 0.83 + time * 0.70
   let x = sample(i, 29) + sin(phase) * 0.012
   let y = 0.20 + sample(i, 91) * 0.69 + cos(phase) * 0.014
   let dim = 0.30 + 0.22 * sin(phase)
   oval(x, y, i.isMultiple(of: 4) ? 2.8 : 1.4, i.isMultiple(of: 4) ? 2.8 : 1.4, light.opacity(dim))
  }
 }
}

struct GardenFruit: View {
 let id: String
 let large: Bool

 var body: some View {
  if id == "orchard" {
   Canvas { context, size in
    let x = size.width, y = size.height
    var fruit = Path()
    fruit.move(to: CGPoint(x: x*0.49, y: y*0.31))
    fruit.addCurve(to: CGPoint(x: x*0.12, y: y*0.62), control1: CGPoint(x: x*0.25, y: y*0.15), control2: CGPoint(x: x*0.08, y: y*0.37))
    fruit.addCurve(to: CGPoint(x: x*0.51, y: y*0.91), control1: CGPoint(x: x*0.15, y: y*0.84), control2: CGPoint(x: x*0.32, y: y*0.99))
    fruit.addCurve(to: CGPoint(x: x*0.90, y: y*0.50), control1: CGPoint(x: x*0.78, y: y*1.04), control2: CGPoint(x: x*0.91, y: y*0.77))
    fruit.addCurve(to: CGPoint(x: x*0.49, y: y*0.31), control1: CGPoint(x: x*0.87, y: y*0.25), control2: CGPoint(x: x*0.72, y: y*0.20))
    context.fill(fruit, with: .linearGradient(.init(colors: [pigment(0xFFD58D), pigment(0xF87960), pigment(0xA63145)]),
        startPoint: CGPoint(x:x*0.30,y:y*0.27), endPoint: CGPoint(x:x*0.76,y:y*0.93)))
    context.stroke(fruit, with: .color(pigment(0xFFBB88).opacity(0.7)), lineWidth: 1.2)
    var stem = Path()
    stem.move(to: CGPoint(x:x*0.51,y:y*0.37))
    stem.addQuadCurve(to: CGPoint(x:x*0.57,y:y*0.11), control: CGPoint(x:x*0.48,y:y*0.22))
    context.stroke(stem, with: .color(pigment(0x513E31)), style: .init(lineWidth: 3, lineCap: .round))
    var leaf = Path()
    leaf.move(to: CGPoint(x:x*0.53,y:y*0.25))
    leaf.addQuadCurve(to: CGPoint(x:x*0.89,y:y*0.05), control: CGPoint(x:x*0.62,y:y*0.01))
    leaf.addQuadCurve(to: CGPoint(x:x*0.53,y:y*0.25), control: CGPoint(x:x*0.77,y:y*0.29))
    context.fill(leaf, with: .color(pigment(0xB9CC81)))
    context.fill(Path(ellipseIn: CGRect(x:x*0.25,y:y*0.41,width:x*0.09,height:y*0.13)), with: .color(.white.opacity(0.45)))
   }.frame(width: large ? 76 : 49, height: large ? 76 : 49)
  } else {
   Canvas { context, size in
    let x = size.width, y = size.height
    let point: (Double, Double) -> CGPoint = { CGPoint(x: $0 * x, y: $1 * y) }
    let warm = pigment(FocusGarden.all.first { $0.id == id }?.color ?? 0xD87462)
    let lit = pigment(0xFFF0BD)

    func shade(_ path: Path, upper: CGPoint = .zero, lower: CGPoint? = nil) {
     context.fill(path, with: .linearGradient(.init(colors: [lit.opacity(0.90), warm, warm.opacity(0.72)]),
      startPoint: upper, endPoint: lower ?? point(0.74, 0.87)))
     context.stroke(path, with: .color(lit.opacity(0.57)), lineWidth: 0.75)
    }
    func bulb(_ cx: Double, _ cy: Double, _ w: Double, _ h: Double) {
     let box = CGRect(x:(cx-w/2)*x,y:(cy-h/2)*y,width:w*x,height:h*y)
     shade(Path(ellipseIn:box), upper: point(cx-w*0.35,cy-h*0.33), lower: point(cx+w*0.32,cy+h*0.49))
    }

    var stem = Path()
    stem.move(to: point(0.53, 0.14))
    stem.addQuadCurve(to: point(0.48, 0.40), control: point(0.48, 0.22))
    if id == "cherry" {
     stem.move(to: point(0.53, 0.14))
     stem.addQuadCurve(to: point(0.68, 0.54), control: point(0.73, 0.37))
    }
    context.stroke(stem, with: .color(pigment(0xBBD38C)), style: .init(lineWidth: 2.4, lineCap: .round))

    switch id {
    case "vine":
     for (cx, cy) in [(0.32,0.44),(0.54,0.41),(0.70,0.48),(0.41,0.64),(0.61,0.67),(0.50,0.82)] {
      bulb(cx,cy,0.28,0.29)
     }
    case "cherry":
     bulb(0.34,0.61,0.40,0.40)
     bulb(0.65,0.70,0.41,0.40)
    case "pear", "berry", "mango":
     var fruit = Path()
     if id == "berry" {
      fruit.move(to:point(0.15,0.40))
      fruit.addCurve(to:point(0.53,0.89),control1:point(0.18,0.64),control2:point(0.36,0.85))
      fruit.addCurve(to:point(0.86,0.41),control1:point(0.70,0.86),control2:point(0.85,0.63))
      fruit.addQuadCurve(to:point(0.15,0.40),control:point(0.52,0.17))
     } else {
      fruit.move(to:point(0.52,0.22))
      fruit.addCurve(to:point(0.27,0.85),control1:point(0.32,0.24),control2:point(0.07,0.68))
      fruit.addCurve(to:point(0.81,0.69),control1:point(0.50,1.04),control2:point(0.78,0.94))
      fruit.addCurve(to:point(0.52,0.22),control1:point(0.82,0.44),control2:point(0.64,0.41))
     }
     shade(fruit)
     if id == "berry" {
      for (dotX, dotY) in [(0.31,0.46),(0.48,0.43),(0.67,0.47),(0.40,0.59),(0.58,0.62),(0.49,0.74)] {
       context.fill(Path(ellipseIn:CGRect(x:dotX*x,y:dotY*y,width:x*0.025,height:y*0.04)),with:.color(lit.opacity(0.77)))
      }
     }
    case "lemon":
     var fruit = Path()
     fruit.move(to:point(0.12,0.64))
     fruit.addQuadCurve(to:point(0.93,0.49),control:point(0.32,0.24))
     fruit.addQuadCurve(to:point(0.12,0.64),control:point(0.64,0.99))
     shade(fruit)
    default:
     bulb(0.50,0.60,id == "pineapple" ? 0.56 : 0.72,id == "kiwi" ? 0.51 : 0.64)
     if id == "melon" || id == "pineapple" {
      for i in 0..<4 {
       var line = Path()
       let startX = 0.32 + Double(i) * 0.12
       line.move(to:point(startX,0.38))
       line.addQuadCurve(to:point(startX - 0.01,0.80),control:point(startX + 0.07,0.57))
       context.stroke(line,with:.color(pigment(0x314F41).opacity(0.55)),lineWidth:1.6)
      }
     }
    }
    for i in 0..<(id == "pineapple" ? 3 : 1) {
     let rise = Double(i) * 0.07
     var leaf = Path()
     leaf.move(to:point(0.49,0.29))
     leaf.addQuadCurve(to:point(0.89-rise*3,0.10-rise*0.45),control:point(0.62,0.02))
     leaf.addQuadCurve(to:point(0.49,0.29),control:point(0.78,0.34))
     context.fill(leaf, with:.color(pigment(i.isMultiple(of:2) ? 0xB9CC81 : 0x759A68)))
    }
   }.frame(width: large ? 76 : 49, height: large ? 76 : 49)
  }
 }
}

struct GardenBud: View {
 let growing: Bool

 var body: some View {
  Canvas { context, size in
   let x = size.width / 2, y = size.height / 2
   let width = growing ? 20.0 : 14.0
   let height = growing ? 26.0 : 19.0
   let petal = [pigment(0xFFF3C0), pigment(0xEFC5A8), pigment(0xFFEBCA)]
   for index in 0..<3 {
    var path = Path()
    let bias = Double(index - 1) * width * 0.8
    path.move(to: CGPoint(x:x,y:y+height*0.44))
    path.addQuadCurve(to: CGPoint(x:x+bias,y:y-height*0.66), control: CGPoint(x:x+bias-width*0.70,y:y-height*0.03))
    path.addQuadCurve(to: CGPoint(x:x,y:y+height*0.44), control: CGPoint(x:x+bias+width*0.59,y:y-height*0.34))
    context.fill(path, with: .color(petal[index]))
   }
   var leaf = Path()
   leaf.move(to: CGPoint(x:x,y:y+height*0.31))
   leaf.addQuadCurve(to: CGPoint(x:x+13,y:y+height*0.42), control: CGPoint(x:x+6,y:y+height*0.21))
   leaf.addQuadCurve(to: CGPoint(x:x,y:y+height*0.62), control: CGPoint(x:x+8,y:y+height*0.69))
   context.fill(leaf, with: .color(pigment(0xBFD58A)))
  }.frame(width: 56, height: 56)
 }
}

struct PlantingPlot: View {
 let minutes: Int
 let maximum: Int
 let today: Bool

 var body: some View {
  Canvas { context, size in
   let w = size.width, h = size.height
   let soilY = h * 0.74
   let sproutY = soilY - CGFloat(minutes == 0 ? 0.10 : 0.18 + 0.40 * Double(minutes) / Double(maximum)) * h
   var soil = Path()
   soil.move(to: CGPoint(x:w*0.08,y:soilY))
   soil.addQuadCurve(to: CGPoint(x:w*0.94,y:soilY), control: CGPoint(x:w*0.49,y:soilY-h*0.21))
   soil.addLine(to: CGPoint(x:w*0.80,y:h*0.96))
   soil.addQuadCurve(to: CGPoint(x:w*0.18,y:h*0.96), control: CGPoint(x:w*0.48,y:h*1.03))
   soil.closeSubpath()
   context.fill(soil, with: .linearGradient(.init(colors:[pigment(today ? 0x9E7858 : 0x665245),pigment(0x312F2A)]),
           startPoint: CGPoint(x:0,y:soilY-h*0.15), endPoint: CGPoint(x:0,y:h)))
   for i in 0..<3 {
    let lineY = soilY + (Double(i) * 0.047 - 0.016) * h
    var furrow = Path()
    furrow.move(to: CGPoint(x:w*0.18,y:lineY)); furrow.addQuadCurve(to: CGPoint(x:w*0.82,y:lineY), control: CGPoint(x:w*0.47,y:lineY-h*0.07))
    context.stroke(furrow, with:.color(pigment(0xDEB087).opacity(0.52)), lineWidth:0.9)
   }
   var plant = Path()
   plant.move(to: CGPoint(x:w*0.48,y:soilY))
   plant.addQuadCurve(to: CGPoint(x:w*0.54,y:sproutY), control: CGPoint(x:w*0.46,y:(soilY+sproutY)/2))
   let leaf = pigment(minutes > 0 ? 0xC6D985 : 0x819570)
   context.stroke(plant, with:.color(leaf), style:.init(lineWidth:minutes > 0 ? 2 : 1, lineCap:.round))
   let count = minutes == 0 ? 1 : 3
   for i in 0..<count {
    let y = sproutY + Double(i) * (soilY-sproutY) / Double(count+1) + h*0.045
    let x = w*0.51
    let tip = w * (i.isMultiple(of:2) ? 0.22 : 0.82)
    var leafPath = Path()
    leafPath.move(to: CGPoint(x:x,y:y)); leafPath.addQuadCurve(to: CGPoint(x:tip,y:y-h*0.13), control: CGPoint(x:tip,y:y-h*0.02))
    leafPath.addQuadCurve(to: CGPoint(x:x,y:y), control: CGPoint(x:x,y:y-h*0.13))
    context.fill(leafPath, with:.color(leaf))
   }
   if minutes > 0 {
    let d = min(13, w*0.31)
    context.fill(Path(ellipseIn:CGRect(x:w*0.54-d/2,y:sproutY-d*0.8,width:d,height:d)), with:.color(pigment(0xF29A79)))
   }
  }.accessibilityHidden(true)
 }
}
