import Foundation
import SwiftData

@MainActor
enum PersistenceController {
    static let shared: ModelContainer = {
        do {
            return try makeContainer()
        } catch {
            fatalError("Failed to create SwiftData container: \(error)")
        }
    }()

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([
            Expense.self,
            CategoryDefinition.self,
            PaymentMethodDefinition.self
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            cloudKitDatabase: .none
        )

        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
