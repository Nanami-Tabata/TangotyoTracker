import SwiftUI
import SwiftData

struct RegisterWordBookView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = WordBookViewModel()
    @State private var goToEditSections = false
    @State private var goToColorPicker = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("教材名") {
                    TextField("学習する単語帳名", text: $viewModel.name)
                }

                Section("全ての章の数") {
                    Picker("全部で", selection: $viewModel.totalSectionCount) {
                        ForEach(1...50, id: \.self) { count in
                            Text("\(count)章").tag(count)
                        }
                    }
                }
                
                Section("目標周回数") {
                    Picker("目標周回数", selection: $viewModel.targetLaps) {
                        ForEach(1...10, id: \.self) { count in
                            Text("\(count)周").tag(count)
                        }
                    }
                }
            }
            .navigationTitle("単語帳を追加する")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("次へ") {
                        viewModel.confirmSectionCount()
                        goToColorPicker = true
                    }
                    .disabled(viewModel.name.isEmpty)
                }
            }
            .navigationDestination(isPresented: $goToColorPicker) {
                ColorPickerView(
                    selectedColor: $viewModel.selectedColor,
                    targetLaps: viewModel.targetLaps,
                    onNext: {
                        goToEditSections = true
                    },
                    onCancel: {
                        goToColorPicker = false
                    }
                )
            }
            .navigationDestination(isPresented: $goToEditSections) {
                EditSectionsView(viewModel: viewModel, onDismiss: { dismiss() })
            }
        }
    }
}

#Preview {
    RegisterWordBookView()
        .modelContainer(for: WordBook.self, inMemory: true)
}
