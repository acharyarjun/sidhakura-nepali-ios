import SwiftUI

struct OctagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        let r = min(rect.width, rect.height) * 0.48
        for i in 0..<8 {
            let angle = (Double(i) * 45.0 + 22.5) * .pi / 180.0
            let pt = CGPoint(x: cx + CGFloat(cos(angle)) * r, y: cy + CGFloat(sin(angle)) * r)
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }
}

struct TriangleShape: Shape {
    let inverted: Bool
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let pad = rect.width * 0.08
        if inverted {
            p.move(to: CGPoint(x: pad, y: pad * 1.4))
            p.addLine(to: CGPoint(x: rect.width - pad, y: pad * 1.4))
            p.addLine(to: CGPoint(x: rect.midX, y: rect.height - pad))
        } else {
            p.move(to: CGPoint(x: rect.midX, y: pad))
            p.addLine(to: CGPoint(x: pad, y: rect.height - pad * 1.3))
            p.addLine(to: CGPoint(x: rect.width - pad, y: rect.height - pad * 1.3))
        }
        p.closeSubpath()
        return p
    }
}

struct TrafficSignBadgeView: View {
    let sign: TrafficSign
    var size: CGFloat = 78

    var body: some View {
        ZStack {
            backgroundShape
            foregroundContent
            if sign.shape == "circle_red" && sign.symbol.hasPrefix("NO_") {
                Rectangle()
                    .fill(LikhitTheme.crimson)
                    .frame(width: size * 0.68, height: size * 0.08)
                    .rotationEffect(.degrees(45))
            }
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private var backgroundShape: some View {
        let strokeW = size * 0.095
        switch sign.shape {
        case "octagon_red":
            OctagonShape()
                .fill(LikhitTheme.crimson)
                .overlay(OctagonShape().stroke(Color.white, lineWidth: strokeW * 0.35))
        case "inv_triangle_red":
            TriangleShape(inverted: true)
                .fill(Color.white)
                .overlay(TriangleShape(inverted: true).stroke(LikhitTheme.crimson, style: StrokeStyle(lineWidth: strokeW, lineJoin: .round)))
        case "triangle_red":
            TriangleShape(inverted: false)
                .fill(Color.white)
                .overlay(TriangleShape(inverted: false).stroke(LikhitTheme.crimson, style: StrokeStyle(lineWidth: strokeW, lineJoin: .round)))
        case "circle_red_fill":
            ZStack {
                Circle().fill(LikhitTheme.crimson).padding(size * 0.06)
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white)
                    .frame(width: size * 0.58, height: size * 0.15)
            }
        case "circle_blue":
            Circle()
                .fill(LikhitTheme.signBlue)
                .padding(size * 0.06)
                .overlay(Circle().stroke(Color.white, lineWidth: 2).padding(size * 0.09))
        case "circle_red_blue":
            ZStack {
                Circle().fill(LikhitTheme.signBlue).padding(size * 0.08)
                Circle().stroke(LikhitTheme.crimson, lineWidth: strokeW).padding(size * 0.08)
                Rectangle().fill(LikhitTheme.crimson).frame(width: size * 0.72, height: strokeW * 0.85).rotationEffect(.degrees(45))
                if sign.symbol == "NO_STOPPING" {
                    Rectangle().fill(LikhitTheme.crimson).frame(width: size * 0.72, height: strokeW * 0.85).rotationEffect(.degrees(-45))
                }
            }
        case "rect_blue":
            RoundedRectangle(cornerRadius: size * 0.14)
                .fill(LikhitTheme.signBlue)
                .padding(size * 0.07)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.11)
                        .stroke(Color.white, lineWidth: 2)
                        .padding(size * 0.11)
                )
        default:
            Circle()
                .fill(Color.white)
                .padding(size * 0.08)
                .overlay(Circle().stroke(LikhitTheme.crimson, lineWidth: strokeW).padding(size * 0.08))
        }
    }

    @ViewBuilder
    private var foregroundContent: some View {
        let isLightFg = (sign.shape == "circle_blue" || sign.shape == "rect_blue")
        let tint: Color = isLightFg ? .white : Color(red: 15/255, green: 23/255, blue: 42/255)
        let yOffset: CGFloat = sign.shape == "triangle_red" ? size * 0.10 : 0

        switch sign.symbol {
        case "STOP":
            Text("STOP").font(.system(size: size * 0.22, weight: .black)).foregroundColor(.white)
        case "GIVE_WAY", "NO_ENTRY", "NO_PARKING", "NO_STOPPING":
            EmptyView()
        case "SPEED_40":
            Text("40").font(.system(size: size * 0.30, weight: .black)).foregroundColor(tint)
        case "SPEED_60":
            Text("60").font(.system(size: size * 0.30, weight: .black)).foregroundColor(tint)
        case "WEIGHT_5T":
            Text("5T").font(.system(size: size * 0.27, weight: .black)).foregroundColor(tint)
        case "P":
            Text("P").font(.system(size: size * 0.38, weight: .black)).foregroundColor(.white)
        case "H":
            Text("H").font(.system(size: size * 0.38, weight: .black)).foregroundColor(.white)
        case "FIRST_AID":
            Text("+").font(.system(size: size * 0.44, weight: .black)).foregroundColor(LikhitTheme.crimson)
        case "DEAD_END":
            Text("T").font(.system(size: size * 0.36, weight: .black)).foregroundColor(.white)
        default:
            Image(systemName: sfSymbol(for: sign.symbol))
                .font(.system(size: size * 0.34, weight: .bold))
                .foregroundColor(tint)
                .offset(y: yOffset)
        }
    }

    private func sfSymbol(for sym: String) -> String {
        switch sym {
        case "ONE_WAY_UP", "AHEAD_ONLY": return "arrow.up"
        case "KEEP_LEFT": return "arrow.down.left"
        case "NO_HORN": return "speaker.slash.fill"
        case "NO_OVERTAKE": return "car.2.fill"
        case "NO_UTURN": return "arrow.uturn.left"
        case "NO_RIGHT": return "arrow.turn.up.right"
        case "NO_LEFT": return "arrow.turn.up.left"
        case "CURVE_RIGHT": return "arrow.turn.up.right"
        case "CURVE_LEFT": return "arrow.turn.up.left"
        case "HAIRPIN_RIGHT": return "arrow.uturn.right"
        case "CROSSROAD": return "plus"
        case "T_JUNCTION": return "arrow.triangle.branch"
        case "ROUNDABOUT": return "arrow.triangle.2.circlepath"
        case "NARROW_ROAD", "NARROW_BRIDGE": return "arrow.down.right.and.arrow.up.left"
        case "PEDESTRIAN", "ZEBRA_INFO": return "figure.walk"
        case "SCHOOL": return "graduationcap.fill"
        case "SLIPPERY": return "drop.triangle.fill"
        case "STEEP_UP": return "arrow.up.right"
        case "STEEP_DOWN": return "arrow.down.right"
        case "BUMP": return "waveform.path.ecg"
        case "FALLING_ROCKS": return "mountain.2.fill"
        case "ROAD_WORK": return "hammer.fill"
        case "FUEL": return "fuelpump.fill"
        case "FOOD": return "fork.knife"
        case "BUS": return "bus.fill"
        case "PHONE": return "phone.fill"
        case "REST": return "bed.double.fill"
        case "TAXI": return "car.fill"
        case "POLICE": return "shield.fill"
        default: return "exclamationmark.triangle.fill"
        }
    }
}
