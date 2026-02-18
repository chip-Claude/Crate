import SwiftUI

struct AddTransactionView: View {
    @EnvironmentObject var store: CrateStore
    @Environment(\.dismiss) var dismiss
    let company: Company

    @State private var quantity: Int = 1
    @State private var type: TransactionType = .give
    @State private var date: Date = Date()
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Direction") {
                    Picker("Type", selection: $type) {
                        Text("I Gave Crates").tag(TransactionType.give)
                        Text("I Received Crates").tag(TransactionType.receive)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Quantity") {
                    HStack {
                        Text("Crates")
                        Spacer()
                        TextField("1", value: $quantity, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    Stepper("", value: $quantity, in: 1...99999)
                        .labelsHidden()
                }

                Section("Date") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                Section("Notes (optional)") {
                    TextField("e.g. delivery #123", text: $notes, axis: .vertical)
                        .lineLimit(1...4)
                }
            }
            .navigationTitle(type == .give ? "Give Crates" : "Receive Crates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.addTransaction(
                            companyId: company.id,
                            quantity: max(1, quantity),
                            type: type,
                            date: date,
                            notes: notes.trimmingCharacters(in: .whitespaces)
                        )
                        dismiss()
                    }
                    .disabled(quantity < 1)
                }
            }
        }
    }
}
