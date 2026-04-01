import SwiftUI

struct ColorPickerView: View {
    @Binding var selectedColor: Color
    let targetLaps: Int
    let onNext: () -> Void
    let onCancel: () -> Void

    let presetColors: [Color] = [
        Color(hex: "#1D9E75"),
        Color(hex: "#378ADD"),
        Color(hex: "#7F77DD"),
        Color(hex: "#D85A30"),
        Color(hex: "#D4537E"),
        Color(hex: "#BA7517"),
        Color(hex: "#639922"),
        Color(hex: "#5F5E5A"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // カラーピッカー
                    VStack(alignment: .leading, spacing: 12) {
                        Text("カラーを選択")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)

                        // プリセットカラー
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                            ForEach(presetColors, id: \.self) { color in
                                Circle()
                                    .fill(color)
                                    .frame(width: 52, height: 52)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.primary, lineWidth: selectedColor == color ? 3 : 0)
                                            .padding(-3)
                                    )
                                    .onTapGesture {
                                        selectedColor = color
                                    }
                            }
                        }
                        .padding(.horizontal)

                        // カスタムカラーピッカー
                        HStack {
                            Text("カスタム")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            ColorPicker("", selection: $selectedColor)
                                .labelsHidden()
                        }
                        .padding(.horizontal)
                    }

                    Divider()

                    // 配色プレビュー
                    VStack(alignment: .leading, spacing: 12) {
                        Text("配色プレビュー")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)

                        VStack(spacing: 8) {
                            ForEach(1...targetLaps, id: \.self) { lap in
                                HStack(spacing: 12) {
                                    Text("\(lap)周目")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .frame(width: 40, alignment: .leading)

                                    // グリッドのサンプル
                                    HStack(spacing: 4) {
                                        ForEach(0..<10, id: \.self) { _ in
                                            RoundedRectangle(cornerRadius: 3)
                                                .fill(lapColor(lap: lap, target: targetLaps, baseColor: selectedColor))
                                                .frame(width: 24, height: 24)
                                        }
                                    }
                                }
                            }

                            // 未学習のサンプル
                            HStack(spacing: 12) {
                                Text("未学習")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 40, alignment: .leading)
                                HStack(spacing: 4) {
                                    ForEach(0..<10, id: \.self) { _ in
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(Color(.systemGray6))
                                            .frame(width: 24, height: 24)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("グリッドのカラー")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { onCancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("次へ") { onNext() }
                }
            }
        }
    }
}

#Preview {
    ColorPickerView(
        selectedColor: .constant(Color(hex: "#1D9E75")),
        targetLaps: 3,
        onNext: {},
        onCancel: {}
    )
}
