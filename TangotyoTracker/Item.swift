//
//  Item.swift
//  TangotyoTracker
//
//  Created by 田畑七海 on 2026/03/25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
