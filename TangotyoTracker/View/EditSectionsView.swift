import SwiftUI
import SwiftData

struct EditSectionsView: View {
    @Environment(\.modelContext) private var context
    @State var viewModel: WordBookViewModel
    var onDismiss: () -> Void

    var body: some View {
        Form {
            Section("各章の単語数を入力してください") {
                ForEach(0..<viewModel.sectionWordCounts.count, id: \.self) { index in
                    HStack {
                        Text("Chapter \(index + 1)")
                        Spacer()
                        TextField("単語数",
                                  value: $viewModel.sectionWordCounts[index],
                                  format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }
            }
        }
        .navigationTitle(viewModel.name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("戻る") { onDismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    viewModel.save(context: context)
                    onDismiss()
                }
            }
        }
    }
}

#Preview {
    let vm = WordBookViewModel()
    vm.totalSectionCount = 3
    vm.confirmSectionCount()
    return EditSectionsView(viewModel: vm, onDismiss: {})
        .modelContainer(for: WordBook.self, inMemory: true)
}
