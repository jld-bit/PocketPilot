import Foundation

struct CSVExporter {
    func export(transactions: [TransactionEntry]) throws -> URL {
        let header = "Date,Type,Category,Amount,Note\n"
        let rows = transactions.map { entry in
            let safeNote = entry.note.replacingOccurrences(of: ",", with: " ")
            return "\(entry.date.formatted(date: .abbreviated, time: .omitted)),\(entry.type.rawValue),\(entry.category.displayName),\(entry.amount),\(safeNote)"
        }
        let csv = header + rows.joined(separator: "\n")

        let fileName = "PocketPilot-Transactions-\(Date().formatted(date: .numeric, time: .omitted).replacingOccurrences(of: "/", with: "-" )).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try csv.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
