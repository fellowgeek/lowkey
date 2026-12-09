import SwiftUI

nonisolated struct PillSurface: View, Animatable {
    static let drawingInset: CGFloat = 4

    let moves: Bool
    var level: CGFloat

    var animatableData: CGFloat {
        get { level }
        set { level = newValue }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 45, paused: !moves)) { tick in
            Canvas { context, size in
                draw(in: context, size: size, time: tick.date.timeIntervalSinceReferenceDate)
            }
        }
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize, time: TimeInterval) {
        let bounds = CGRect(origin: .zero, size: size).insetBy(dx: Self.drawingInset, dy: Self.drawingInset)
        guard !bounds.isEmpty else { return }
        let radius = min(bounds.height / 2, 18)
        let flow = moves ? phase(at: time, period: 4.8) : 0
        let outline = moves
            ? movingOutline(in: bounds, radius: radius, phase: flow)
            : RoundedRectangle(cornerRadius: radius).path(in: bounds)

        context.fill(outline, with: .linearGradient(
            Gradient(colors: [Color(red: 0.09, green: 0.10, blue: 0.12), Color(white: 0.024)]),
            startPoint: CGPoint(x: bounds.midX, y: bounds.minY),
            endPoint: CGPoint(x: bounds.midX, y: bounds.maxY)
        ))
        drawReflection(in: context, clippedTo: outline, bounds: bounds, phase: flow)

        context.stroke(outline, with: .color(.white.opacity(0.12)), lineWidth: 1)
        let shimmer = moves ? phase(at: time, period: 2.8) : .pi * 1.25
        context.stroke(outline, with: .conicGradient(
            Gradient(stops: [
                .init(color: Color(red: 0.78, green: 0.89, blue: 1).opacity(0.90), location: 0),
                .init(color: Color(red: 0.45, green: 0.67, blue: 0.84).opacity(0.50), location: 0.06),
                .init(color: Color(red: 0.62, green: 0.52, blue: 0.79).opacity(0.23), location: 0.16),
                .init(color: .clear, location: 0.32),
                .init(color: Color(red: 0.98, green: 0.82, blue: 0.65).opacity(0.58), location: 0.52),
                .init(color: Color(red: 0.65, green: 0.65, blue: 0.84).opacity(0.30), location: 0.65),
                .init(color: .clear, location: 0.78),
                .init(color: Color(red: 0.44, green: 0.65, blue: 0.82).opacity(0.38), location: 0.91),
                .init(color: Color(red: 0.78, green: 0.89, blue: 1).opacity(0.90), location: 1)
            ]),
            center: CGPoint(x: bounds.midX, y: bounds.midY), angle: .radians(shimmer)
        ), lineWidth: 1.35)
    }

    private func drawReflection(in context: GraphicsContext, clippedTo outline: Path, bounds: CGRect, phase: Double) {
        let radius = bounds.height * 0.92
        var reflection = context
        reflection.clip(to: outline)
        reflection.translateBy(x: bounds.midX + bounds.width * 0.23 * cos(phase),
                               y: bounds.minY + bounds.height * (0.23 + 0.17 * sin(phase)))
        reflection.scaleBy(x: max(1, bounds.width * 0.58 / radius), y: 1)
        reflection.fill(Path(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2)),
                        with: .radialGradient(Gradient(colors: [
                            Color(red: 0.26, green: 0.34, blue: 0.46).opacity(0.42),
                            Color(red: 0.24, green: 0.19, blue: 0.33).opacity(0.16),
                            .clear
                        ]), center: .zero, startRadius: 0, endRadius: radius))
    }

    private func movingOutline(in bounds: CGRect, radius: CGFloat, phase: Double) -> Path {
        let corners = [
            CGPoint(x: bounds.maxX - radius, y: bounds.minY + radius),
            CGPoint(x: bounds.maxX - radius, y: bounds.maxY - radius),
            CGPoint(x: bounds.minX + radius, y: bounds.maxY - radius),
            CGPoint(x: bounds.minX + radius, y: bounds.minY + radius)
        ]
        let amplitude = 1.2 + 1.85 * min(1, max(0, level))
        var points: [CGPoint] = []

        func sample(from center: CGPoint, angle: Double) {
            let normal = CGPoint(x: cos(angle), y: sin(angle))
            let x = center.x + normal.x * radius
            let y = center.y + normal.y * radius
            let across = (x - bounds.minX) / bounds.width
            let down = (y - bounds.minY) / bounds.height
            let ripple = 0.62 * sin(2 * .pi * (1.3 * across + 0.32 * down) - phase)
                + 0.38 * sin(2 * .pi * (0.47 * across - 0.72 * down) + 2 * phase)
            points.append(CGPoint(x: x + normal.x * amplitude * ripple,
                                  y: y + normal.y * amplitude * ripple))
        }

        for (index, center) in corners.enumerated() {
            let previous = corners[(index + 3) % corners.count]
            let angle = Double(index - 1) * .pi / 2
            for step in 1..<5 {
                let progress = CGFloat(step) / 5
                sample(from: CGPoint(x: previous.x + (center.x - previous.x) * progress,
                                     y: previous.y + (center.y - previous.y) * progress), angle: angle)
            }
            for step in 0...6 {
                sample(from: center, angle: angle + Double(step) * .pi / 12)
            }
        }

        // Join samples at their midpoints to keep the rim smooth as the wave travels.
        var outline = Path()
        outline.move(to: midpoint(points[points.count - 1], points[0]))
        for (index, point) in points.enumerated() {
            outline.addQuadCurve(to: midpoint(point, points[(index + 1) % points.count]), control: point)
        }
        outline.closeSubpath()
        return outline
    }

    private func midpoint(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
        CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }

    private func phase(at time: TimeInterval, period: TimeInterval) -> Double {
        time.truncatingRemainder(dividingBy: period) / period * 2 * .pi
    }
}
