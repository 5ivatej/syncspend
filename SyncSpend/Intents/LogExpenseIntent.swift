import AppIntents
import Foundation
import SwiftData

struct LogExpenseIntent: AppIntent {
    static let title: LocalizedStringResource = "Log Expense"
    static let description = IntentDescription("Quickly save a new expense to SyncSpend.")
    static let openAppWhenRun = false

    @Parameter(title: "Amount")
    var amount: Double

    @Parameter(title: "Merchant", default: "")
    var merchant: String

    @Parameter(title: "Category", default: "Other")
    var categoryName: String

    @Parameter(title: "Payment Method", default: "Apple Pay")
    var paymentMethodName: String

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try PersistenceController.makeContainer()
        let context = container.mainContext

        let category = try context.fetch(FetchDescriptor<CategoryDefinition>())
            .first(where: { $0.name.localizedCaseInsensitiveCompare(categoryName) == .orderedSame })
        let paymentMethod = try context.fetch(FetchDescriptor<PaymentMethodDefinition>())
            .first(where: { $0.name.localizedCaseInsensitiveCompare(paymentMethodName) == .orderedSame })

        let defaults = UserDefaults.standard
        let currencyCode = defaults.string(forKey: AppSettingsStore.Keys.selectedCurrencyCode) ?? Locale.current.currency?.identifier ?? "USD"
        let notionConfiguration = defaults.data(forKey: AppSettingsStore.Keys.notionConfiguration)
            .flatMap { try? JSONDecoder().decode(NotionConfiguration.self, from: $0) } ?? .init()

        let expense = Expense(
            amount: amount,
            currencyCode: currencyCode,
            merchant: merchant,
            note: "",
            categoryName: category?.name ?? "Other",
            categoryIcon: category?.icon ?? "square.grid.2x2.fill",
            categoryColorHex: category?.colorHex ?? "#6B7280",
            paymentMethodName: paymentMethod?.name ?? "Apple Pay",
            paymentMethodIcon: paymentMethod?.icon ?? "iphone",
            syncState: notionConfiguration.isEnabled ? .pending : .localOnly
        )

        context.insert(expense)
        try context.save()

        return .result(dialog: "Logged \(CurrencyFormatter.string(for: amount, currencyCode: currencyCode)).")
    }
}

struct SyncSpendShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        let shortcut = AppShortcut(
            intent: LogExpenseIntent(),
            phrases: [
                "Log expense in \(.applicationName)",
                "Track spending in \(.applicationName)"
            ],
            shortTitle: "Log Expense",
            systemImageName: "plus.circle.fill"
        )

        return [shortcut]
    }
}
