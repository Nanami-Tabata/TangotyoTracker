import Foundation
import SwiftData

@Model
final class WordBook {
    @Attribute(.unique) var id: UUID
    var name: String
    var startDate: Date
    var targetEndDate: Date?
    var totalSectionCount: Int = 0
    var targetLaps: Int = 2
    var colorHex: String = "#1D9E75"
    
    @Relationship(deleteRule: .cascade)
        var sections: [WordSection]
       
        var totalWordCount: Int {
            sections.reduce(0) { $0 + $1.wordCount }
        }
        
     
        init(
            name: String,
            startDate: Date = .now,
            targetEndDate: Date? = nil,
            isPinned: Bool = false,
            totalSectionCount: Int = 0,
            targetLaps: Int = 2,
            colorHex: String = "#1D9E75"
        ) {
            self.id            = UUID()
            self.name          = name
            self.startDate     = startDate
            self.targetEndDate = targetEndDate
            self.sections      = []
            self.totalSectionCount = totalSectionCount
            self.targetLaps = targetLaps
            self.colorHex = colorHex
        }
    
}

