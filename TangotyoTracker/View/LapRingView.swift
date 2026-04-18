import SwiftUI

struct LapRingView: View {
    @State private var animatedProgress: [Int: Double] = [:]

    let section: WordSection
    let targetLaps: Int
    var checkedWords: [Int: Int]
    var baseColor: Color

    var body: some View {
        Canvas { context, size in
            let cx = size.width / 2
            let cy = size.height / 2
            let maxR = min(cx, cy) - 4
            let strokeWidth: CGFloat = 8
            let gap: CGFloat = 4

            for i in 0..<targetLaps {
                let lapIndex = targetLaps - 1 - i
                let r = maxR - CGFloat(i) * (strokeWidth + gap)
                let pct = animatedProgress[lapIndex] ?? 0
                let circ = 2 * Double.pi * r

                var trackPath = Path()
                trackPath.addArc(center: CGPoint(x: cx, y: cy), radius: r,
                                 startAngle: .degrees(0), endAngle: .degrees(360), clockwise: false)
                context.stroke(trackPath, with: .color(Color(.systemGray6)), lineWidth: strokeWidth)

                if pct > 0 {
                    var fillPath = Path()
                    fillPath.addArc(center: CGPoint(x: cx, y: cy), radius: r,
                                    startAngle: .degrees(-90),
                                    endAngle: .degrees(-90 + 360 * pct), clockwise: false)
                    context.stroke(
                        fillPath,
                        with: .color(lapColor(lap: lapIndex + 1, target: targetLaps, baseColor: baseColor)),
                        style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                    )
                }
            }
        }
        .onAppear {
            for i in 0..<targetLaps {
                animatedProgress[i] = 0
            }
            withAnimation(.easeOut(duration: 1.0)) {
                for i in 0..<targetLaps {
                    animatedProgress[i] = lapProgress(lapIndex: i)
                }
            }
        }
        .onChange(of: checkedWords) { _, _ in
            withAnimation(.easeOut(duration: 0.5)) {
                for i in 0..<targetLaps {
                    animatedProgress[i] = lapProgress(lapIndex: i)
                }
            }
        }
    }

    private func lapProgress(lapIndex: Int) -> Double {
        let count = checkedWords.values.filter { $0 >= lapIndex + 1 }.count
        return Double(count) / Double(section.wordCount)
    }
}
