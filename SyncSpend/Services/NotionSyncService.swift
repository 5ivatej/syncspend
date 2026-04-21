import Foundation

struct NotionExpensePayload: Sendable {
    let id: UUID
    let amount: Double
    let merchant: String
    let note: String
    let categoryName: String
    let paymentMethodName: String
    let createdAt: Date
}

enum NotionSyncError: LocalizedError {
    case incompleteConfiguration
    case invalidResponse
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .incompleteConfiguration:
            "Notion settings are incomplete."
        case .invalidResponse:
            "Notion returned an invalid response."
        case .apiError(let message):
            message
        }
    }
}

struct NotionSyncService {
    func validate(configuration: NotionConfiguration) async throws {
        guard configuration.isComplete else {
            throw NotionSyncError.incompleteConfiguration
        }

        var request = URLRequest(url: URL(string: "https://api.notion.com/v1/databases/\(configuration.databaseID)")!)
        request.httpMethod = "GET"
        request.setValue("Bearer \(configuration.integrationToken)", forHTTPHeaderField: "Authorization")
        request.setValue("2022-06-28", forHTTPHeaderField: "Notion-Version")

        let (_, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NotionSyncError.invalidResponse
        }

        guard (200 ... 299).contains(httpResponse.statusCode) else {
            throw NotionSyncError.apiError("Notion validation failed with status code \(httpResponse.statusCode).")
        }
    }

    func sync(expenses: [NotionExpensePayload], configuration: NotionConfiguration) async throws -> Int {
        guard configuration.isComplete else {
            throw NotionSyncError.incompleteConfiguration
        }

        var syncedCount = 0
        for expense in expenses {
            try await createPage(for: expense, configuration: configuration)
            syncedCount += 1
        }
        return syncedCount
    }

    private func createPage(for expense: NotionExpensePayload, configuration: NotionConfiguration) async throws {
        var request = URLRequest(url: URL(string: "https://api.notion.com/v1/pages")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(configuration.integrationToken)", forHTTPHeaderField: "Authorization")
        request.setValue("2022-06-28", forHTTPHeaderField: "Notion-Version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let title = expense.merchant.isEmpty ? expense.categoryName : expense.merchant
        let payload = NotionCreatePagePayload(
            parent: .init(databaseID: configuration.databaseID),
            properties: [
                configuration.titleProperty: .title([.init(text: .init(content: title))]),
                configuration.amountProperty: .number(expense.amount),
                configuration.dateProperty: .date(.init(start: ISO8601DateFormatter().string(from: expense.createdAt))),
                configuration.categoryProperty: .richText([.init(text: .init(content: expense.categoryName))]),
                configuration.paymentMethodProperty: .richText([.init(text: .init(content: expense.paymentMethodName))]),
                configuration.notesProperty: .richText([.init(text: .init(content: expense.note))])
            ]
        )

        request.httpBody = try JSONEncoder().encode(payload)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NotionSyncError.invalidResponse
        }

        guard (200 ... 299).contains(httpResponse.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "Unknown API error."
            throw NotionSyncError.apiError(message)
        }
    }
}

private struct NotionCreatePagePayload: Encodable {
    struct Parent: Encodable {
        let databaseID: String

        enum CodingKeys: String, CodingKey {
            case databaseID = "database_id"
        }
    }

    let parent: Parent
    let properties: [String: NotionPropertyValue]
}

private enum NotionPropertyValue: Encodable {
    case title([RichTextObject])
    case number(Double)
    case date(DateProperty)
    case richText([RichTextObject])

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .title(let value):
            try container.encode(value, forKey: .title)
        case .number(let value):
            try container.encode(value, forKey: .number)
        case .date(let value):
            try container.encode(value, forKey: .date)
        case .richText(let value):
            try container.encode(value, forKey: .richText)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case title
        case number
        case date
        case richText = "rich_text"
    }
}

private struct RichTextObject: Encodable {
    struct TextContent: Encodable {
        let content: String
    }

    let text: TextContent
}

private struct DateProperty: Encodable {
    let start: String
}
