import Foundation
import SwiftData

@Model
final class StudyLog {
    var id: UUID
    var studiedAt: Date              // 勉強した日時
    var startWord: Int               // 何番から
    var endWord: Int                 // 何番まで
    var studyDurationSeconds: Int    // 勉強時間（秒）
    var memo: String
    var wordLapCount: Int  // その単語の周回数

    var section: WordSection?

    init(
        studiedAt: Date = .now,
        startWord: Int,
        endWord: Int,
        studyDurationSeconds: Int = 0,
        wordLapCount: Int = 1,
        memo: String = ""
    ) {
        self.id                   = UUID()
        self.studiedAt            = studiedAt
        self.startWord            = startWord
        self.endWord              = endWord
        self.studyDurationSeconds = studyDurationSeconds
        self.memo                 = memo
        self.wordLapCount         = wordLapCount
    }
}
