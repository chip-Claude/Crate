import SwiftUI

struct CompanyListView: View {
    @EnvironmentObject var store: CrateStore
    @State private var showingAddCompany = false

    var body: some View {
        NavigationStack {
            List {
                if store.companies.isEmpty {
                    ContentUnavailableView(
                        "No Companies",
                        systemImage: "building.2",
                        description: Text("Tap + to add a company and start tracking crates.")
                    )
                } else {
                    ForEach(store.companies) { company in
                        NavigationLink(destination: CompanyDetailView(company: company)) {
                            CompanyRow(company: company)
                        }
                    }
                    .onDelete(perform: store.deleteCompanies)
                }
            }
            .navigationTitle("Crate Tracker")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddCompany = true
                    } label: {
                        Label("Add Company", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddCompany) {
                AddCompanyView()
            }
        }
    }
}

struct CompanyRow: View {
    @EnvironmentObject var store: CrateStore
    let company: Company

    var balance: Int { store.balance(for: company) }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(company.name)
                    .font(.headline)
                Text(balanceLabel)
                    .font(.subheadline)
                    .foregroundStyle(balanceColor)
            }
            Spacer()
            Text("\(abs(balance))")
                .font(.title2.bold())
                .foregroundStyle(balanceColor)
        }
        .padding(.vertical, 4)
    }

    private var balanceLabel: String {
        if balance > 0 { return "They owe you" }
        if balance < 0 { return "You owe them" }
        return "Even"
    }

    private var balanceColor: Color {
        if balance > 0 { return .green }
        if balance < 0 { return .red }
        return .secondary
    }
}
