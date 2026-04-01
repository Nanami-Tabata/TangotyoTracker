import SwiftUI

struct WordBookHeaderCard: View {
    let wordBook: WordBook
    @Binding var selectedSection: WordSection?
    @Binding var checkedWords: [UUID: [Int: Int]]
    
    var baseColor: Color {
            Color(hex: wordBook.colorHex)
        }

    
    var sortedSections: [WordSection] {
        wordBook.sections.sorted { $0.order < $1.order }
    }
    
    var daysLeft: Int? {
        guard let end = wordBook.targetEndDate else { return nil }
        let days = Calendar.current.dateComponents([.day], from: .now, to: end).day ?? 0
        return days
    }
    
    var timeProgress: Double {
        guard let end = wordBook.targetEndDate else { return 0 }
        let total = end.timeIntervalSince(wordBook.startDate)
        let elapsed = Date.now.timeIntervalSince(wordBook.startDate)
        return min(max(elapsed / total, 0), 1)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // チャプタータブ
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(sortedSections) { section in
                        Button {
                            withAnimation { selectedSection = section }
                        } label: {
                            Text(section.title)
                                .font(.system(size: 11))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(selectedSection?.id == section.id ? Color.teal : Color(.systemGray6))
                                .foregroundStyle(selectedSection?.id == section.id ? .white : .secondary)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            
            Divider()
            
            // リング＋スタッツ
            HStack(spacing: 16) {
                if let section = selectedSection {
                    let sectionChecked = checkedWords[section.id] ?? [:]
                    LapRingView(
                        section: section,
                        targetLaps: wordBook.targetLaps,
                        checkedWords: checkedWords[section.id] ?? [:],
                        baseColor: baseColor
                    )
                    .frame(width: 110, height: 110)
                    .id(checkedWords[section.id]?.count ?? 0)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        let checkedCount = sectionChecked.count
                        let masteryPct = Int(Double(checkedCount) / Double(section.wordCount) * 100)
                        StatItem(value: "\(section.lapCount)", label: "完了周回数", color: .teal)
                        StatItem(value: "\(Int(section.masteryRate * 100))%", label: "1周目習熟度", color: .primary)
                        StatItem(value: "\(section.wordCount - section.maxReachedIndex)", label: "残り語数", color: .primary)
                    }
                }
            }
            .padding(16)
            
            // 凡例
            HStack(spacing: 10) {
                ForEach(0..<wordBook.targetLaps, id: \.self) { i in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(lapColor(lap: i + 1, target: wordBook.targetLaps, baseColor: baseColor))
                            .frame(width: 9, height: 9)
                        Text("\(i + 1)周目")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.bottom, 12)
            
            Divider()
            
            // 日付
            VStack(spacing: 8) {
                HStack {
                    DateBlock(date: wordBook.startDate, label: "学習開始日")
                    Spacer()
                    Image(systemName: "arrow.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    Spacer()
                    if let end = wordBook.targetEndDate {
                        DateBlock(date: end, label: "目標終了日")
                    } else {
                        VStack {
                            Text("未設定")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("目標終了日")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                if wordBook.targetEndDate != nil {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color(.systemGray6))
                                .frame(height: 4)
                            RoundedRectangle(cornerRadius: 2)
                                .fill(baseColor)
                                .frame(width: geo.size.width * timeProgress, height: 4)
                        }
                    }
                    .frame(height: 4)
                    
                    if let days = daysLeft {
                        HStack {
                            Spacer()
                            Text("残り\(days)日")
                                .font(.caption)
                                .foregroundStyle(days < 30 ? .orange : .secondary)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(.systemGray5), lineWidth: 0.5)
        )
    }
}

// MARK: - LapRingView

struct LapRingView: View {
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
                let pct = lapProgress(lapIndex: lapIndex)
                let circ = 2 * Double.pi * r
                
                // トラック
                var trackPath = Path()
                trackPath.addArc(center: CGPoint(x: cx, y: cy), radius: r,
                                 startAngle: .degrees(0), endAngle: .degrees(360), clockwise: false)
                context.stroke(trackPath, with: .color(Color(.systemGray6)), lineWidth: strokeWidth)
                
                // フィル
                if pct > 0 {
                    var fillPath = Path()
                    fillPath.addArc(center: CGPoint(x: cx, y: cy), radius: r,
                                    startAngle: .degrees(-90),
                                    endAngle: .degrees(-90 + 360 * pct), clockwise: false)
                    context.stroke(fillPath, with: .color(lapColor(lap: lapIndex + 1, target: targetLaps, baseColor: baseColor)),
                                   style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round))
                }
            }
        }
    }
    
    private func lapProgress(lapIndex: Int) -> Double {
        let count = checkedWords.values.filter { $0 >= lapIndex + 1 }.count
        return Double(count) / Double(section.wordCount)
    }
}

// MARK: - 小パーツ

struct StatItem: View {
    let value: String
    let label: String
    var color: Color = .primary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.title2)
                .fontWeight(.medium)
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

struct DateBlock: View {
    let date: Date
    let label: String
    
    var body: some View {
        VStack(spacing: 2) {
            Text(date.formatted(.dateTime.month().day()))
                .font(.subheadline)
                .fontWeight(.medium)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - 周回色

