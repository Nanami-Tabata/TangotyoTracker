import SwiftUI

func lapColor(lap: Int, target: Int, baseColor: Color) -> Color {
    if lap == 0 { return Color(.systemGray6) }

    var hue: CGFloat = 0
    var saturation: CGFloat = 0
    var brightness: CGFloat = 0
    var alpha: CGFloat = 0

    UIColor(baseColor).getHue(
        &hue,
        saturation: &saturation,
        brightness: &brightness,
        alpha: &alpha
    )

    let progress = Double(lap) / Double(max(target, 1))

    let adjustedSaturation = saturation * (0.4 + 0.6 * progress)
    let adjustedBrightness = brightness * (1.2 - 0.4 * progress)

    return Color(
        hue: Double(hue),
        saturation: Double(min(adjustedSaturation, 1.0)),
        brightness: Double(min(adjustedBrightness, 1.0))
    )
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

    func toHex() -> String? {
        let uiColor = UIColor(self)
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(
            format: "#%02X%02X%02X",
            Int(r * 255),
            Int(g * 255),
            Int(b * 255)
        )
    }
}
