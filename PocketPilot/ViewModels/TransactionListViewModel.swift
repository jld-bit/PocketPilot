import Foundation

@MainActor
final class TransactionListViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var selectedType: EntryType?
    @Published var selectedCategory: TransactionCategory?

    func filtered(_ transactions: [TransactionEntry]) -> [TransactionEntry] {
        transactions.filter { tx in
            let queryMatch: Bool
            if query.isEmpty {
                queryMatch = true
            } else {
                queryMatch = tx.note.localizedCaseInsensitiveContains(query) ||
                    tx.category.displayName.localizedCaseInsensitiveContains(query)
            }

            let typeMatch = selectedType == nil || tx.type == selectedType
            let categoryMatch = selectedCategory == nil || tx.category == selectedCategory
            return queryMatch && typeMatch && categoryMatch
        }
        .sorted { $0.date > $1.date }
    }
}
