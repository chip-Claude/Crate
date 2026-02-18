import SwiftUI

struct CompanyDetailView: View {
    @EnvironmentObject var store: CrateStore
    let company: Company
    @State private var showingAddTransaction = false

    var balance: Int { store.balance(for: company) }
    var transactions: [CrateTransaction] { store.transactions(for: company) }

    var body: some View {
        List {
            Section {
                BalanceSummary(balance: balance, companyName: company.name)
            }

            Section("Transactions") {
                if transactions.isEmpty {
                    Text("No transactions yet. Tap + to record one.")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                } else {
                    ForEach(transactions) { transaction in
                        TransactionRow(transaction: transaction)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.deleteTransaction(transaction)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
        .navigationTitle(company.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddTransaction = true
                } label: {
                    Label("Add Transaction", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddTransaction) {
            AddTransactionView(company: company)
        }
    }
}

struct BalanceSummary: View {
    let balance: Int
    let companyName: String

    var body: some View {
        VStack(spacing: 6) {
            Text("Balance")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("\(abs(balance))")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundStyle(balanceColor)
            Text(balanceLabel)
                .font(.callout)
                .foregroundStyle(balanceColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var balanceLabel: String {
        if balance > 0 { return "\(companyName) owes you \(balance) crate\(balance == 1 ? "" : "s")" }
        if balance < 0 { return "You owe \(companyName) \(abs(balance)) crate\(abs(balance) == 1 ? "" : "s")" }
        return "You're even"
    }

    private var balanceColor: Color {
        if balance > 0 { return .green }
        if balance < 0 { return .red }
        return .secondary
    }
}

struct TransactionRow: View {
    let transaction: CrateTransaction

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.type == .give ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                .foregroundStyle(transaction.type == .give ? .green : .red)
                .font(.title2)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(transaction.type.label) \(transaction.quantity) crate\(transaction.quantity == 1 ? "" : "s")")
                    .font(.headline)
                if !transaction.notes.isEmpty {
                    Text(transaction.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text(Self.dateFormatter.string(from: transaction.date))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
