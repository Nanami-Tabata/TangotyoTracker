import SwiftUI
import SwiftData

struct RecordView: View {
    let wordBook: WordBook
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel = StudyLogViewModel()
    @State private var openSectionID: UUID? = nil

    var body: some View {
        let baseColor = Color(hex: wordBook.colorHex)
        NavigationStack {
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(wordBook.sections.sorted { $0.order < $1.order }) { section in
                        SectionRecordRow(
                            targetLaps: wordBook.targetLaps, section: section,
                            isOpen: openSectionID == section.id,
                            baseColor: baseColor,
                            checkedWords: Binding(
                                get: { viewModel.checkedWords[section.id] ?? [:] },
                                set: { viewModel.checkedWords[section.id] = $0 }
                            ),
                            onTap: {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    if openSectionID == section.id {
                                        openSectionID = nil
                                    } else {
                                        openSectionID = section.id
                                    }
                                }
                            }
                        )
                    }
                }
                .padding()
            }
            .navigationTitle(wordBook.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.save(context: context)
                        dismiss()
                    }
                    .disabled(viewModel.totalChecked() == 0)
                }
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Text("合計 \(viewModel.totalChecked())語 記録済み")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding()
                .background(.regularMaterial)
            }
        }
    }
}

struct SectionRecordRow: View {
    let targetLaps: Int
    let section: WordSection
    let isOpen: Bool
    let baseColor: Color
    @Binding var checkedWords: [Int: Int]
    let onTap: () -> Void

    var isChecked: Bool { checkedWords.count > 0 }

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onTap) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .stroke(isChecked ? Color.teal : Color(.systemGray4), lineWidth: 1.5)
                            .frame(width: 24, height: 24)
                        if isChecked {
                            Circle()
                                .fill(Color.teal)
                                .frame(width: 24, height: 24)
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(section.title)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(isChecked ? Color.teal : .primary)
                        Text(isChecked ? "\(checkedWords.count)語 記録済み" : "\(section.wordCount)語")
                            .font(.caption)
                            .foregroundStyle(isChecked ? Color.teal.opacity(0.8) : .secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            }
            .buttonStyle(.plain)

            if isOpen {
                Divider()
                    .padding(.horizontal, 14)
                WordGridView(section: section, targetLaps: targetLaps, baseColor: baseColor, checkedWords: $checkedWords)
                    .transition(.opacity)
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isChecked ? Color.teal : Color(.systemGray5), lineWidth: 0.5)
        )
    }
}
