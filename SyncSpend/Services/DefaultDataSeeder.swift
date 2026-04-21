import Foundation
import SwiftData

@MainActor
enum DefaultDataSeeder {
    static func seedIfNeeded(context: ModelContext) throws {
        let categoryCount = try context.fetchCount(FetchDescriptor<CategoryDefinition>())
        if categoryCount == 0 {
            defaultCategorySeeds
                .map { CategoryDefinition(name: $0.name, icon: $0.icon, colorHex: $0.colorHex) }
                .forEach(context.insert)
        }

        let paymentCount = try context.fetchCount(FetchDescriptor<PaymentMethodDefinition>())
        if paymentCount == 0 {
            defaultPaymentMethodSeeds
                .map { PaymentMethodDefinition(name: $0.name, icon: $0.icon) }
                .forEach(context.insert)
        }

        if categoryCount == 0 || paymentCount == 0 {
            try context.save()
        }
    }

    private struct CategorySeed: Sendable {
        let name: String
        let icon: String
        let colorHex: String
    }

    private struct PaymentMethodSeed: Sendable {
        let name: String
        let icon: String
    }

    private static let defaultCategorySeeds: [CategorySeed] = [
        .init(name: "Food", icon: "fork.knife", colorHex: "#F97316"),
        .init(name: "Transport", icon: "car.fill", colorHex: "#2563EB"),
        .init(name: "Shopping", icon: "bag.fill", colorHex: "#A855F7"),
        .init(name: "Bills", icon: "bolt.fill", colorHex: "#EAB308"),
        .init(name: "Health", icon: "cross.case.fill", colorHex: "#EF4444"),
        .init(name: "Work", icon: "briefcase.fill", colorHex: "#14B8A6"),
        .init(name: "Entertainment", icon: "popcorn.fill", colorHex: "#EC4899"),
        .init(name: "Other", icon: "square.grid.2x2.fill", colorHex: "#6B7280")
    ]

    private static let defaultPaymentMethodSeeds: [PaymentMethodSeed] = [
        .init(name: "Apple Pay", icon: "iphone"),
        .init(name: "Credit Card", icon: "creditcard.fill"),
        .init(name: "Debit Card", icon: "banknote.fill"),
        .init(name: "Cash", icon: "wallet.pass.fill")
    ]
}
