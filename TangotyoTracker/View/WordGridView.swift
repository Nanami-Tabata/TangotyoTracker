import SwiftUI

struct WordGridView: View {
    let section: WordSection
    let targetLaps: Int
    let baseColor: Color
    @Binding var checkedWords: [Int: Int]  // 単語番号: 周回数
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 3), count: 10)
    let haptic = UIImpactFeedbackGenerator(style: .light)
    
    @State private var cellFrames: [Int: CGRect] = [:]
    @State private var lastCheckedNumber: Int? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("なぞって記録 · 長押しで削除")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            LazyVGrid(columns: columns, spacing: 3) {
                ForEach(1...section.wordCount, id: \.self) { number in
                    let lap = checkedWords[number] ?? 0
                    WordCell(
                        number: number,
                        lap: lap,
                        targetLaps: targetLaps,
                        baseColor: baseColor,
                        onLongPress: {
                            if checkedWords[number] != nil {
                                checkedWords.removeValue(forKey: number)
                                haptic.impactOccurred()
                            }
                        }
                    )
                    .background(
                        GeometryReader { geo in
                            Color.clear.onAppear {
                                cellFrames[number] = geo.frame(in: .named("wordGrid"))
                            }
                        }
                    )
                }
            }
            .coordinateSpace(name: "wordGrid")
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        checkCellAt(point: value.location)
                    }
                    .onEnded { _ in
                        lastCheckedNumber = nil  // 追加
                    }
            )
            
            // 凡例
            HStack(spacing: 8) {
                ForEach(0...targetLaps, id: \.self) { lap in
                    HStack(spacing: 3) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(lapColor(lap: lap, target: targetLaps, baseColor: baseColor))
                            .frame(width: 12, height: 12)
                        Text(lap == 0 ? "未" : "\(lap)周")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.top, 4)
            
            HStack {
                Text("記録済み \(checkedWords.count)語")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("残り \(section.wordCount - checkedWords.count)語")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 14)
        .onAppear {
            haptic.prepare()
        }
    }
    
    private func checkCellAt(point: CGPoint) {
        for (number, frame) in cellFrames {
            if frame.contains(point) {
                if number == lastCheckedNumber { return }
                lastCheckedNumber = number
                
                let current = checkedWords[number] ?? 0
                if current < targetLaps {
                    checkedWords[number] = current + 1
                    haptic.impactOccurred()
                }
                break
            }
        }
    }
}

// MARK: - 周回数に応じた色



// MARK: - WordCell

struct WordCell: View {
    let number: Int
    let lap: Int
    let targetLaps: Int
    let baseColor: Color
    let onLongPress: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Text("\(number)")
            .font(.system(size: 8))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .aspectRatio(1, contentMode: .fit)
            .background(
                isPressed
                ? Color.red.opacity(0.5)
                : lapColor(lap: lap, target: targetLaps, baseColor: baseColor)
            )
            .foregroundStyle(lap == 0 ? Color.secondary : .white)
            .clipShape(RoundedRectangle(cornerRadius: 3))
            .animation(.spring(response: 0.2, dampingFraction: 0.5), value: lap)
            .onLongPressGesture(minimumDuration: 0.4) {
                onLongPress()
            } onPressingChanged: { pressing in
                isPressed = pressing && lap > 0
            }
    }
}

// MARK: - Color hex extension

