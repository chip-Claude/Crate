import Foundation
import Combine

class CrateStore: ObservableObject {
    @Published var companies: [Company] = []
    @Published var transactions: [CrateTransaction] = []

    private let companiesKey = "crate.companies"
    private let transactionsKey = "crate.transactions"

    init() {
        load()
    }

    // MARK: - Persistence

    private func load() {
        if let data = UserDefaults.standard.data(forKey: companiesKey),
           let decoded = try? JSONDecoder().decode([Company].self, from: data) {
            companies = decoded
        }
        if let data = UserDefaults.standard.data(forKey: transactionsKey),
           let decoded = try? JSONDecoder().decode([CrateTransaction].self, from: data) {
            transactions = decoded
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(companies) {
            UserDefaults.standard.set(data, forKey: companiesKey)
        }
        if let data = try? JSONEncoder().encode(transactions) {
            UserDefaults.standard.set(data, forKey: transactionsKey)
        }
    }

    // MARK: - Companies

    func addCompany(name: String) {
        companies.append(Company(name: name))
        save()
    }

    func deleteCompanies(at offsets: IndexSet) {
        let ids = offsets.map { companies[$0].id }
        companies.remove(atOffsets: offsets)
        transactions.removeAll { ids.contains($0.companyId) }
        save()
    }

    // MARK: - Transactions

    func transactions(for company: Company) -> [CrateTransaction] {
        transactions
            .filter { $0.companyId == company.id }
            .sorted { $0.date > $1.date }
    }

    /// Positive = company owes you. Negative = you owe them.
    func balance(for company: Company) -> Int {
        let txns = transactions(for: company)
        let given    = txns.filter { $0.type == .give    }.reduce(0) { $0 + $1.quantity }
        let received = txns.filter { $0.type == .receive }.reduce(0) { $0 + $1.quantity }
        return given - received
    }

    func addTransaction(companyId: UUID, quantity: Int, type: TransactionType, date: Date, notes: String) {
        let txn = CrateTransaction(companyId: companyId, date: date, quantity: quantity, type: type, notes: notes)
        transactions.append(txn)
        save()
    }

    func deleteTransaction(_ transaction: CrateTransaction) {
        transactions.removeAll { $0.id == transaction.id }
        save()
    }
}
