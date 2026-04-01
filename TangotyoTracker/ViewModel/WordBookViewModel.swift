import Foundation
import SwiftData
import SwiftUI

@Observable
final class WordBookViewModel {
    var name: String = ""
    var totalSectionCount: Int = 1
    var sectionWordCounts: [Int] = [100]
    var targetLaps: Int = 2// 章ごとの単語数
    var colorHex: String = "#1D9E75"
    var selectedColor: Color = Color(hex: "#1D9E75")

    // 章数が変わったら配列を自動調整
    // 削除
    func updateSectionCount(_ count: Int) {
        totalSectionCount = count
        if count > sectionWordCounts.count {
            let diff = count - sectionWordCounts.count
            sectionWordCounts.append(contentsOf: Array(repeating: 100, count: diff))
        } else {
            sectionWordCounts = Array(sectionWordCounts.prefix(count))
        }
    }

    // 追加
    func confirmSectionCount() {
        sectionWordCounts = Array(repeating: 100, count: totalSectionCount)
    }

    // 単語帳を保存する
    func save(context: ModelContext) {
        let book = WordBook(
            name: name,
            totalSectionCount: totalSectionCount,
            targetLaps: targetLaps,
            colorHex: selectedColor.toHex() ?? "#1D9E75"
        )
        for (index, wordCount) in sectionWordCounts.enumerated() {
            let section = WordSection(
                order: index + 1,
                title: "Chapter \(index + 1)",
                wordCount: wordCount
            )
            section.wordBook = book
            book.sections.append(section)
            context.insert(section)
        }
        context.insert(book)
        reset()
    }

    // 入力をリセット
    private func reset() {
        name = ""
        totalSectionCount = 1
        sectionWordCounts = [100]
    }
    
    func delete(wordBook: WordBook, context: ModelContext) {
        context.delete(wordBook)
    }
    
}
