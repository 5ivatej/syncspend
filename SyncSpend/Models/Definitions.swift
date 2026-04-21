import Foundation
import SwiftData

@Model
final class CategoryDefinition {
    @Attribute(.unique) var id: UUID
    var name: String
    var icon: String
    var colorHex: String
    var createdAt: Date

    init(id: UUID = UUID(), name: String, icon: String, colorHex: String, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
        self.createdAt = createdAt
    }
}

@Model
final class PaymentMethodDefinition {
    @Attribute(.unique) var id: UUID
    var name: String
    var icon: String
    var createdAt: Date

    init(id: UUID = UUID(), name: String, icon: String, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.icon = icon
        self.createdAt = createdAt
    }
}
