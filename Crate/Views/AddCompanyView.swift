import SwiftUI

struct AddCompanyView: View {
    @EnvironmentObject var store: CrateStore
    @Environment(\.dismiss) var dismiss

    @State private var name: String = ""
    @FocusState private var nameFocused: Bool

    var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Company Name") {
                    TextField("e.g. Acme Ltd", text: $name)
                        .focused($nameFocused)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.words)
                }
            }
            .navigationTitle("Add Company")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        store.addCompany(name: trimmedName)
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty)
                }
            }
            .onAppear {
                nameFocused = true
            }
        }
    }
}
