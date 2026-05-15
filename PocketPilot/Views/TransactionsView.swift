import SwiftUI
import SwiftData

struct TransactionsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var monetization: MonetizationManager
    @Query private var transactions: [TransactionEntry]

    @StateObject private var viewModel = TransactionListViewModel()
    @State private var showingAdd = false
    @State private var exportURL: URL?

    var body: some View {
        List {
            filtersSection

            Section("All Transactions") {
                ForEach(viewModel.filtered(transactions)) { tx in
                    HStack {
                        Image(systemName: tx.category.iconName)
                            .foregroundStyle(tx.category.color)
                        VStack(alignment: .leading) {
                            Text(tx.category.displayName).fontWeight(.semibold)
                            Text(tx.note.isEmpty ? "No note" : tx.note)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text(tx.amount, format: .currency(code: "USD"))
                                .foregroundStyle(tx.type == .expense ? .red : .green)
                            Text(tx.date, style: .date)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: delete)
            }
        }
        .searchable(text: $viewModel.query, prompt: "Search by note or category")
        .navigationTitle("Transactions")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                if monetization.isPremiumUnlocked {
                    if let exportURL {
                        ShareLink(item: exportURL) {
                            Label("Export", systemImage: "square.and.arrow.up")
                        }
                    } else {
                        Button("Export") { exportCSV() }
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAdd = true
                } label: {
                    Label("Add", systemImage: "plus.circle.fill")
                }
            }
        }
        .sheet(isPresented: $showingAdd) {
            AddTransactionView()
        }
    }

    private var filtersSection: some View {
        Section("Filters") {
            Picker("Type", selection: $viewModel.selectedType) {
                Text("All").tag(Optional<EntryType>.none)
                Text("Expense").tag(Optional(EntryType.expense))
                Text("Income").tag(Optional(EntryType.income))
            }

            Picker("Category", selection: $viewModel.selectedCategory) {
                Text("All").tag(Optional<TransactionCategory>.none)
                ForEach(TransactionCategory.allCases) { category in
                    Text(category.displayName).tag(Optional(category))
                }
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(viewModel.filtered(transactions)[index])
        }
    }

    private func exportCSV() {
        do {
            exportURL = try CSVExporter().export(transactions: transactions)
        } catch {
            exportURL = nil
        }
    }
}

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = AddTransactionViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $viewModel.type) {
                    ForEach(EntryType.allCases) { type in
                        Text(type.rawValue.capitalized).tag(type)
                    }
                }

                TextField("Amount", text: $viewModel.amountText)
                    .keyboardType(.decimalPad)

                Picker("Category", selection: $viewModel.selectedCategory) {
                    ForEach(TransactionCategory.allCases) { category in
                        Text(category.displayName).tag(category)
                    }
                }

                DatePicker("Date", selection: $viewModel.date, displayedComponents: .date)
                TextField("Note", text: $viewModel.note)
            }
            .navigationTitle("New Entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.save(context: modelContext)
                        dismiss()
                    }
                    .disabled(!viewModel.isValid)
                }
            }
        }
    }
}
