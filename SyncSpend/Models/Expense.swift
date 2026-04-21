import Foundation
import SwiftData

enum ExpenseSyncState: String, Codable, CaseIterable, Sendable {
    case localOnly
    case pending
    case synced
    case failed
}

@Model
final class Expense {
    @Attribute(.unique) var id: UUID
    var amount: Double
    var currencyCode: String
    var merchant: String
    var note: String
    var categoryName: String
    var categoryIcon: String
    var categoryColorHex: String
    var paymentMethodName: String
    var paymentMethodIcon: String
    var createdAt: Date
    var updatedAt: Date
    var remotePageID: String?
    var lastSyncedAt: Date?
    var syncStateRawValue: String

    init(
        id: UUID = UUID(),
        amount: Double,
        currencyCode: String,
        merchant: String,
        note: String,
        categoryName: String,
        categoryIcon: String,
        categoryColorHex: String,
        paymentMethodName: String,
        paymentMethodIcon: String,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        remotePageID: String? = nil,
        lastSyncedAt: Date? = nil,
        syncState: ExpenseSyncState = .localOnly
    ) {
        self.id = id
        self.amount = amount
        self.currencyCode = currencyCode
        self.merchant = merchant
        self.note = note
        self.categoryName = categoryName
        self.categoryIcon = categoryIcon
        self.categoryColorHex = categoryColorHex
        self.paymentMethodName = paymentMethodName
        self.paymentMethodIcon = paymentMethodIcon
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.remotePageID = remotePageID
        self.lastSyncedAt = lastSyncedAt
        self.syncStateRawValue = syncState.rawValue
    }

    var syncState: ExpenseSyncState {
        get { ExpenseSyncState(rawValue: syncStateRawValue) ?? .localOnly }
        set { syncStateRawValue = newValue.rawValue }
    }
}

struct ExpenseDraft: Sendable {
    var amount: Double = 0
    var merchant: String = ""
    var note: String = ""
    var categoryName: String = ""
    var categoryIcon: String = ""
    var categoryColorHex: String = "#6B7280"
    var paymentMethodName: String = ""
    var paymentMethodIcon: String = ""
    var createdAt: Date = .now
}

extension ExpenseDraft {
    init(expense: Expense) {
        amount = expense.amount
        merchant = expense.merchant
        note = expense.note
        categoryName = expense.categoryName
        categoryIcon = expense.categoryIcon
        categoryColorHex = expense.categoryColorHex
        paymentMethodName = expense.paymentMethodName
        paymentMethodIcon = expense.paymentMethodIcon
        createdAt = expense.createdAt
    }
}
