import Foundation
import SwiftData

@MainActor
final class AddTransactionViewModel: ObservableObject {
    @Published var amountText: String = ""
    @Published var selectedCategory: TransactionCategory = .groceries
    @Published var note: String = ""
    @Published var date: Date = .now
    @Published var type: EntryType = .expense

    var amountValue: Double {
        Double(amountText) ?? 0
    }

    var isValid: Bool {
        amountValue > 0
    }

    func save(context: ModelContext) {
        let entry = TransactionEntry(
            amount: amountValue,
            category: selectedCategory,
            note: note,
            date: date,
            type: type
        )
        context.insert(entry)
    }
}
