import SwiftUI

func lapColor(lap: Int, target: Int) -> Color {
    if lap == 0 { return Color(.systemGray6) }
    let stops: [Color] = [
        Color(hex: "#9FE1CB"),
        Color(hex: "#1D9E75"),
        Color(hex: "#085041"),
    ]
    let index = Int(Double(lap - 1) / Double(max(target - 1, 1)) * Double(stops.count - 1))
    return stops[min(index, stops.count - 1)]
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
