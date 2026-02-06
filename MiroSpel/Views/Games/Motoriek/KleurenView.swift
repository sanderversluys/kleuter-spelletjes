import SwiftUI

struct KleurenView: View {
    @EnvironmentObject var progress: PlayerProgress
    @Environment(\.dismiss) private var dismiss

    @State private var lines: [ColorLine] = []
    @State private var currentLine: ColorLine?
    @State private var selectedColor: Color = .red
    @State private var shapeIndex = 0
    @State private var showCelebration = false
    @State private var score = 0
    @State private var shapePath: Path?
    @State private var shapeRect: CGRect = .zero

    private let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .purple, .pink]
    private let totalShapes = 5

    var body: some View {
        VStack(spacing: 12) {
            progressBar

            colorPicker

            canvasArea

            HStack(spacing: 16) {
                Button {
                    lines = []
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 60, height: 60)
                        .background(.gray, in: Circle())
                }

                Button {
                    calculateScore()
                } label: {
                    Text("Klaar!")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 140, height: 60)
                        .background(.green, in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }
        .padding()
        .navigationTitle("Kleur het Plaatje")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if showCelebration {
                CelebrationView(stars: calculatedStars) {
                    progress.updateStars(gameId: "kleuren", newStars: calculatedStars)
                    dismiss()
                }
            }
        }
        .onAppear {
            SpeechManager.shared.speak("Kleur het plaatje netjes in!")
        }
    }

    private var progressBar: some View {
        HStack(spacing: 4) {
            ForEach(0..<totalShapes, id: \.self) { index in
                RoundedRectangle(cornerRadius: 4)
                    .fill(index < shapeIndex ? Color.green : Color.gray.opacity(0.2))
                    .frame(height: 8)
            }
        }
    }

    private var colorPicker: some View {
        HStack(spacing: 12) {
            ForEach(colors, id: \.self) { color in
                Circle()
                    .fill(color)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .stroke(.white, lineWidth: selectedColor == color ? 3 : 0)
                    )
                    .shadow(color: selectedColor == color ? color.opacity(0.5) : .clear, radius: 4)
                    .onTapGesture {
                        selectedColor = color
                        HapticsManager.shared.selection()
                    }
            }
        }
    }

    private var canvasArea: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.gray.opacity(0.2), lineWidth: 1)
                    )

                Canvas { context, size in
                    // Draw colored lines
                    for line in lines {
                        var path = Path()
                        guard let first = line.points.first else { continue }
                        path.move(to: first)
                        for point in line.points.dropFirst() {
                            path.addLine(to: point)
                        }
                        context.stroke(path, with: .color(line.color), lineWidth: line.lineWidth)
                    }

                    // Draw current line
                    if let current = currentLine {
                        var path = Path()
                        guard let first = current.points.first else { return }
                        path.move(to: first)
                        for point in current.points.dropFirst() {
                            path.addLine(to: point)
                        }
                        context.stroke(path, with: .color(current.color), lineWidth: current.lineWidth)
                    }
                }

                // Shape outline on top
                shapeOutline(in: geo.size)
                    .stroke(.black, lineWidth: 3)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let point = value.location
                        if currentLine == nil {
                            currentLine = ColorLine(color: selectedColor, lineWidth: 20, points: [point])
                        } else {
                            currentLine?.points.append(point)
                        }
                    }
                    .onEnded { _ in
                        if let line = currentLine {
                            lines.append(line)
                            currentLine = nil
                        }
                    }
            )
            .onAppear {
                shapeRect = CGRect(origin: .zero, size: geo.size)
            }
        }
    }

    private func shapeOutline(in size: CGSize) -> Path {
        let centerX = size.width / 2
        let centerY = size.height / 2
        let shapeSize = min(size.width, size.height) * 0.35

        switch shapeIndex % 5 {
        case 0: return starPath(center: CGPoint(x: centerX, y: centerY), size: shapeSize)
        case 1: return heartPath(center: CGPoint(x: centerX, y: centerY), size: shapeSize)
        case 2: return housePath(center: CGPoint(x: centerX, y: centerY), size: shapeSize)
        case 3: return treePath(center: CGPoint(x: centerX, y: centerY), size: shapeSize)
        default: return circlePath(center: CGPoint(x: centerX, y: centerY), size: shapeSize)
        }
    }

    private func starPath(center: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        let points = 5
        for i in 0..<points * 2 {
            let angle = (Double(i) * .pi / Double(points)) - .pi / 2
            let radius = i % 2 == 0 ? size : size * 0.4
            let x = center.x + CGFloat(cos(angle)) * radius
            let y = center.y + CGFloat(sin(angle)) * radius
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
            else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        path.closeSubpath()
        return path
    }

    private func heartPath(center: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        let width = size * 2
        let height = size * 2
        let x = center.x - width / 2
        let y = center.y - height / 2.5

        path.move(to: CGPoint(x: center.x, y: y + height))
        path.addCurve(
            to: CGPoint(x: x, y: y + height * 0.3),
            control1: CGPoint(x: center.x - width * 0.1, y: y + height * 0.7),
            control2: CGPoint(x: x, y: y + height * 0.5)
        )
        path.addArc(center: CGPoint(x: x + width * 0.25, y: y + height * 0.3),
                     radius: width * 0.25, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        path.addArc(center: CGPoint(x: x + width * 0.75, y: y + height * 0.3),
                     radius: width * 0.25, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        path.addCurve(
            to: CGPoint(x: center.x, y: y + height),
            control1: CGPoint(x: x + width, y: y + height * 0.5),
            control2: CGPoint(x: center.x + width * 0.1, y: y + height * 0.7)
        )
        return path
    }

    private func housePath(center: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        let halfW = size
        let halfH = size * 0.8
        // Walls
        path.move(to: CGPoint(x: center.x - halfW, y: center.y))
        path.addLine(to: CGPoint(x: center.x - halfW, y: center.y + halfH))
        path.addLine(to: CGPoint(x: center.x + halfW, y: center.y + halfH))
        path.addLine(to: CGPoint(x: center.x + halfW, y: center.y))
        // Roof
        path.addLine(to: CGPoint(x: center.x, y: center.y - halfH))
        path.closeSubpath()
        return path
    }

    private func treePath(center: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        // Trunk
        let trunkW = size * 0.2
        let trunkH = size * 0.5
        path.addRect(CGRect(x: center.x - trunkW / 2, y: center.y + size * 0.2,
                            width: trunkW, height: trunkH))
        // Crown (triangle)
        path.move(to: CGPoint(x: center.x, y: center.y - size))
        path.addLine(to: CGPoint(x: center.x - size * 0.8, y: center.y + size * 0.2))
        path.addLine(to: CGPoint(x: center.x + size * 0.8, y: center.y + size * 0.2))
        path.closeSubpath()
        return path
    }

    private func circlePath(center: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        path.addEllipse(in: CGRect(x: center.x - size, y: center.y - size,
                                    width: size * 2, height: size * 2))
        return path
    }

    private var calculatedStars: Int {
        let avgScore = totalShapes > 0 ? score / max(shapeIndex, 1) : 0
        if avgScore >= 70 { return 3 }
        if avgScore >= 40 { return 2 }
        return 1
    }

    private func calculateScore() {
        // Estimate how well the child colored inside the lines
        guard !lines.isEmpty else {
            SpeechManager.shared.speak("Kleur eerst het plaatje in!")
            return
        }

        var insideCount = 0
        var totalCount = 0

        for line in lines {
            for point in line.points {
                totalCount += 1
                if isInsideShape(point) {
                    insideCount += 1
                }
            }
        }

        let percentage = totalCount > 0 ? (insideCount * 100) / totalCount : 0
        score += percentage

        shapeIndex += 1
        lines = []

        if shapeIndex >= totalShapes {
            showCelebration = true
        } else {
            let feedback = percentage >= 70 ? "Super!" : percentage >= 40 ? "Goed gedaan!" : "Probeer nog eens!"
            SpeechManager.shared.speak(feedback)
            SoundManager.shared.playCorrect()
            HapticsManager.shared.success()
        }
    }

    private func isInsideShape(_ point: CGPoint) -> Bool {
        let path = shapeOutline(in: shapeRect.size)
        return path.contains(point)
    }
}

private struct ColorLine: Identifiable {
    let id = UUID()
    let color: Color
    let lineWidth: CGFloat
    var points: [CGPoint]
}

#Preview {
    NavigationStack {
        KleurenView()
            .environmentObject(PlayerProgress())
    }
}
