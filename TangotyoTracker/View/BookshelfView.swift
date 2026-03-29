import SwiftUI
import SwiftData

struct BookshelfView: View {
    @Query private var wordBooks: [WordBook]
    @State private var showAddSheet = false
    @State private var selectedBook: WordBook? = nil
    @Environment(\.modelContext) private var context
 
    var body: some View {
        NavigationStack {
            List {
                ForEach(wordBooks) { book in
                    NavigationLink(destination: WordBookDetailView(wordBook: book)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(book.name)
                                .font(.headline)
                            Text("\(book.totalSectionCount)章 · \(book.totalWordCount)語")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete { indexSet in  // ← 追加
                                    for index in indexSet {
                                        context.delete(wordBooks[index])
                                    }
                                }
            }
            .navigationTitle("本棚")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                RegisterWordBookView()
            }
            .sheet(item: $selectedBook) { book in  // ← 追加
                            RecordView(wordBook: book)
                        }
            .overlay {
                if wordBooks.isEmpty {
                    ContentUnavailableView(
                        "単語帳がありません",
                        systemImage: "books.vertical",
                        description: Text("右上の＋ボタンから追加してください")
                    )
                }
            }
        }
    }
}

#Preview {
    BookshelfView()
        .modelContainer(for: WordBook.self, inMemory: true)
}
