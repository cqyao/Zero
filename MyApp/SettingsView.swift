import SwiftUI

struct SettingsView: View {
    @AppStorage(SettingsKey.name) private var name = ""
    @AppStorage(SettingsKey.businessNumber) private var businessNumber = ""
    @AppStorage(SettingsKey.address) private var address = ""
    @AppStorage(SettingsKey.email) private var email = ""
    @AppStorage(SettingsKey.paymentDetails) private var paymentDetails = ""
    @AppStorage(SettingsKey.currency) private var currency = "AUD"
    @AppStorage(SettingsKey.taxLabel) private var taxLabel = "GST"
    @AppStorage(SettingsKey.taxRate) private var taxRate = 0.0
    @AppStorage(SettingsKey.terms) private var terms = 14
    @AppStorage(SettingsKey.nextNumber) private var nextNumber = 1

    var body: some View {
        NavigationStack {
            Form {
                Section("Your business (shown on the PDF)") {
                    TextField("Name", text: $name)
                    TextField("ABN / business number", text: $businessNumber)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    VStack(alignment: .leading) {
                        Text("Address").font(.caption).foregroundStyle(.secondary)
                        TextEditor(text: $address).frame(minHeight: 70)
                    }
                }

                Section("Payment details (bank account etc.)") {
                    TextEditor(text: $paymentDetails).frame(minHeight: 90)
                }

                Section("Invoice defaults") {
                    TextField("Currency code (e.g. AUD)", text: $currency)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                    TextField("Tax label (e.g. GST)", text: $taxLabel)
                    HStack {
                        Text("Tax rate %")
                        Spacer()
                        TextField("0", value: $taxRate, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    Stepper("Payment terms: \(terms) days", value: $terms, in: 0...120)
                    Stepper("Next invoice number: \(nextNumber)", value: $nextNumber, in: 1...99999)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
