import Foundation

enum TransactionType: String, Codable, CaseIterable {
    case give
    case receive

    var label: String {
        switch self {
        case .give:    return "Gave"
        case .receive: return "Received"
        }
    }
}

struct CrateTransaction: Identifiable, Codable {
    var id: UUID
    var companyId: UUID
    var date: Date
    var quantity: Int
    var type: TransactionType
    var notes: String

    init(
        id: UUID = UUID(),
        companyId: UUID,
        date: Date = Date(),
        quantity: Int,
        type: TransactionType,
        notes: String = ""
    ) {
        self.id = id
        self.companyId = companyId
        self.date = date
        self.quantity = quantity
        self.type = type
        self.notes = notes
    }
}
