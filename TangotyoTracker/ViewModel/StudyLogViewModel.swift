import Foundation
import SwiftData

@Observable
final class StudyLogViewModel {
    var checkedWords: [UUID: [Int: Int]] = [:]  // sectionID: [単語番号: 周回数]

    func checkedCount(for section: WordSection) -> Int {
        checkedWords[section.id]?.count ?? 0
    }

    func totalChecked() -> Int {
        checkedWords.values.reduce(0) { $0 + $1.count }
    }

    func save(context: ModelContext) {
        for (_, words) in checkedWords {
            guard !words.isEmpty else { continue }
            let log = StudyLog(
                studiedAt: .now,
                startWord: words.keys.min() ?? 1,
                endWord: words.keys.max() ?? 1,
                studyDurationSeconds: 0
            )
            context.insert(log)
        }
        checkedWords = [:]
    }
}
