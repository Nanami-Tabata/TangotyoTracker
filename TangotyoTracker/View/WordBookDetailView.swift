import SwiftUI
import SwiftData

struct WordBookDetailView: View {
    let wordBook: WordBook
    @State private var selectedSection: WordSection?
    @State private var checkedWords: [UUID: [Int: Int]] = [:]

    var sortedSections: [WordSection] {
        wordBook.sections.sorted { $0.order < $1.order }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // ヘッダーカード
                WordBookHeaderCard(
                    wordBook: wordBook,
                    selectedSection: $selectedSection, checkedWords: $checkedWords
                )
                .padding(.horizontal)

                // セクション一覧
                VStack(spacing: 8) {
                    ForEach(sortedSections) { section in
                        SectionProgressRow(section: section, targetLaps: wordBook.targetLaps,
                                           baseColor: Color(hex: wordBook.colorHex),checkedWords: Binding(
                            get: { checkedWords[section.id] ?? [:] },
                            set: { checkedWords[section.id] = $0 }
                        ))
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle(wordBook.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedSection = sortedSections.first
            for section in sortedSections {
                    var restored: [Int: Int] = [:]
                    for log in section.studyLogs {
                        restored[log.startWord] = log.wordLapCount
                    }
                    if !restored.isEmpty {
                        checkedWords[section.id] = restored
                    }
                }
        }
        .onChange(of: checkedWords) { _, newValue in
            print("checkedWords updated: \(newValue)")
        }
    }
}

// MARK: - SectionProgressRow

struct SectionProgressRow: View {
    let section: WordSection
    let targetLaps: Int
    let baseColor: Color
    
    @State private var showGrid = false
    @Binding var checkedWords: [Int: Int]
    @Environment(\.modelContext) private var context
    
    var body: some View {
        Button{
            showGrid = true
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(section.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text("\(section.lapCount)周 · \(section.wordCount)語")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                // 習熟度バー
                VStack(alignment: .trailing, spacing: 4) {
                    let masteryPct = Int(Double(checkedWords.count) / Double(section.wordCount) * 100)
                    let masteryRate = Double(checkedWords.count) / Double(section.wordCount)
                    
                    Text("\(masteryPct)%")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.teal)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color(.systemGray6))
                                .frame(height: 4)
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.teal)
                                .frame(width: geo.size.width * masteryRate, height: 4)
                        }
                    }
                    .frame(width: 80, height: 4)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.systemGray5), lineWidth: 0.5)
            )
        }
        .sheet(isPresented: $showGrid, onDismiss: saveLog) {
            NavigationStack {
                            ScrollView {
                                WordGridView(
                                    section: section,
                                    targetLaps: targetLaps,
                                    baseColor: baseColor, 
                                    checkedWords: $checkedWords
                                )
                                .padding()
                            }
                            .navigationTitle(section.title)
                            .navigationBarTitleDisplayMode(.inline)
                            .toolbar {
                                ToolbarItem(placement: .confirmationAction) {
                                    Button("完了") { showGrid = false }
                                }
                            }
                        }
                    }
        }
    private func saveLog() {
            guard !checkedWords.isEmpty else { return }

            // 既存のStudyLogを削除して上書き
            for log in section.studyLogs {
                context.delete(log)
            }

            // checkedWordsをStudyLogとして保存
            for (wordNumber, lapCount) in checkedWords {
                let log = StudyLog(
                    studiedAt: .now,
                    startWord: wordNumber,
                    endWord: wordNumber,
                    studyDurationSeconds: 0,
                    wordLapCount: lapCount
                )
                log.section = section
                context.insert(log)
            }
        }
    }

    
    #Preview {
        let container = try! ModelContainer(
            for: WordBook.self, WordSection.self, StudyLog.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        
        let book = WordBook(
            name: "英検準1級 でる単",
            startDate: Calendar.current.date(byAdding: .day, value: -45, to: .now)!,
            targetEndDate: Calendar.current.date(byAdding: .day, value: 95, to: .now)!,
            totalSectionCount: 3,
            targetLaps: 3
        )
        let s1 = WordSection(order: 1, title: "Chapter 1", wordCount: 100)
        let s2 = WordSection(order: 2, title: "Chapter 2", wordCount: 100)
        let s3 = WordSection(order: 3, title: "Chapter 3", wordCount: 100)
        
        let log1 = StudyLog(studiedAt: .now, startWord: 1, endWord: 80, studyDurationSeconds: 1200)
        s1.studyLogs = [log1]
        
        book.sections = [s1, s2, s3]
        context.insert(book)
        
        return NavigationStack {
            WordBookDetailView(wordBook: book)
        }
        .modelContainer(container)
    }

