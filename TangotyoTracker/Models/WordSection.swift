import Foundation
import SwiftData

@Model
final class WordSection {
    var id: UUID
    var order: Int
    var title: String
    var wordCount: Int
    
    @Relationship(deleteRule: .nullify, inverse: \WordBook.sections)
    var wordBook: WordBook?

    @Relationship(deleteRule: .cascade)
    var studyLogs: [StudyLog]
    
    var latestProgress: Int? {
        studyLogs
            .sorted { $0.studiedAt > $1.studiedAt }
            .first?
            .endWord
    }

    //全周回を通じて最も到達した単語インデックス
    var maxReachedIndex: Int {
        studyLogs.map { $0.endWord }.max() ?? 0
    }

    //暗記率（最大到達インデックス / 総単語数）
    var masteryRate: Double {
        guard wordCount > 0 else { return 0 }
        return Double(maxReachedIndex) / Double(wordCount)
    }

    /// このセクションの周回数
    /// → StudyLog の中で wordRange が 1...wordCount を完全にカバーする回数を数える
    var lapCount: Int {
        studyLogs.filter { $0.endWord >= wordCount }.count
    }

    /// このセクションに費やした合計勉強時間（秒）
    

    init(order: Int, title: String, wordCount: Int) {
        self.id        = UUID()
        self.order     = order
        self.title     = title
        self.wordCount = wordCount
        self.studyLogs = []
        
    }
}


