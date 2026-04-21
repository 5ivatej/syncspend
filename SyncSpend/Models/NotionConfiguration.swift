import Foundation

struct NotionConfiguration: Codable, Equatable, Sendable {
    var isEnabled = false
    var integrationToken = ""
    var databaseID = ""
    var titleProperty = "Name"
    var amountProperty = "Amount"
    var dateProperty = "Date"
    var categoryProperty = "Category"
    var paymentMethodProperty = "Payment Method"
    var notesProperty = "Notes"

    var isComplete: Bool {
        !integrationToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !databaseID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
