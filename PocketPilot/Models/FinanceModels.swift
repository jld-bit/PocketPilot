import Foundation
import SwiftData
import SwiftUI

enum EntryType: String, Codable, CaseIterable, Identifiable {
    case expense
    case income

    var id: String { rawValue }
}

enum TransactionCategory: String, Codable, CaseIterable, Identifiable {
    case groceries
    case transport
    case dining
    case entertainment
    case utilities
    case health
    case shopping
    case salary
    case freelance
    case other

    var id: String { rawValue }

    var displayName: String {
        rawValue.capitalized
    }

    var iconName: String {
        switch self {
        case .groceries: return "cart.fill"
        case .transport: return "car.fill"
        case .dining: return "fork.knife"
        case .entertainment: return "gamecontroller.fill"
        case .utilities: return "bolt.fill"
        case .health: return "heart.fill"
        case .shopping: return "bag.fill"
        case .salary: return "banknote.fill"
        case .freelance: return "briefcase.fill"
        case .other: return "square.grid.2x2.fill"
        }
    }

    var color: Color {
        switch self {
        case .groceries: return .green
        case .transport: return .blue
        case .dining: return .orange
        case .entertainment: return .purple
        case .utilities: return .yellow
        case .health: return .red
        case .shopping: return .pink
        case .salary: return .mint
        case .freelance: return .teal
        case .other: return .gray
        }
    }
}

@Model
final class TransactionEntry {
    var amount: Double
    var categoryRawValue: String
    var note: String
    var date: Date
    var typeRawValue: String
    var createdAt: Date

    init(amount: Double, category: TransactionCategory, note: String, date: Date, type: EntryType) {
        self.amount = amount
        self.categoryRawValue = category.rawValue
        self.note = note
        self.date = date
        self.typeRawValue = type.rawValue
        self.createdAt = .now
    }

    var category: TransactionCategory {
        get { TransactionCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }

    var type: EntryType {
        get { EntryType(rawValue: typeRawValue) ?? .expense }
        set { typeRawValue = newValue.rawValue }
    }
}

@Model
final class CategoryBudget {
    var monthKey: String
    var categoryRawValue: String
    var limitAmount: Double

    init(month: Date, category: TransactionCategory, limitAmount: Double) {
        self.monthKey = month.monthKey
        self.categoryRawValue = category.rawValue
        self.limitAmount = limitAmount
    }

    var category: TransactionCategory {
        get { TransactionCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }
}

@Model
final class SavingsGoal {
    var name: String
    var targetAmount: Double
    var currentAmount: Double
    var targetDate: Date?
    var createdAt: Date

    init(name: String, targetAmount: Double, currentAmount: Double = 0, targetDate: Date? = nil) {
        self.name = name
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.targetDate = targetDate
        self.createdAt = .now
    }

    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(currentAmount / targetAmount, 1)
    }
}

@Model
final class BillReminder {
    var name: String
    var amount: Double
    var dueDate: Date
    var repeatsMonthly: Bool
    var notificationIdentifier: String

    init(name: String, amount: Double, dueDate: Date, repeatsMonthly: Bool) {
        self.name = name
        self.amount = amount
        self.dueDate = dueDate
        self.repeatsMonthly = repeatsMonthly
        self.notificationIdentifier = UUID().uuidString
    }
}

@Model
final class AppSettings {
    var hasCompletedOnboarding: Bool
    var selectedCurrencyCode: String

    init(hasCompletedOnboarding: Bool = false, selectedCurrencyCode: String = "USD") {
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.selectedCurrencyCode = selectedCurrencyCode
    }
}

extension Date {
    var monthKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        return formatter.string(from: self)
    }
}
