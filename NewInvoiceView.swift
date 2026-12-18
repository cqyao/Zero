import SwiftUI
import SwiftData

struct NewInvoiceView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Client.name) private var clients: [Client]

    @State private var selectedClient: Client?
    @State private var days: Double = 1
    @State private var itemDescription = "Professional services"
    @State private var issueDate = Date()

    @State private var payload: EmailPayload?
    @State private var errorMessage: String?

    private let business = BusinessInfo.load()

    private var dueDate: Date {
        Calendar.current.date(byAdding: .day, value: business.paymentTermsDays, to: issueDate) ?? issueDate
    }
    private var subtotal: Double { days * (selectedClient?.dayRate ?? 0) }
    private var tax: Double { subtotal * business.taxRatePercent / 100 }
    private var canCreate: Bool { selectedClient != nil && days > 0 }

    private func money(_ value: Double) -> String {
        value.formatted(.currency(code: business.currencyCode))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Client") {
                    if clients.isEmpty {
                        Text("Add a client in the Clients tab first.")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Client", selection: $selectedClient) {
                            Text("Select…").tag(nil as Client?)
                            ForEach(clients) { client in
                                Text(client.name).tag(Optional(client))
                            }
                        }
                        if let client = selectedClient {
                            LabeledContent("Day rate", value: money(client.dayRate))
                        }
                    }
                }

                Section("Work") {
                    HStack {
                        Text("Days worked")
                        Spacer()
                        TextField("0", value: $days, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    TextField("Description", text: $itemDescription)
                }

                Section("Dates") {
                    DatePicker("Issue date", selection: $issueDate, displayedComponents: .date)
                    LabeledContent("Due date",
                                   value: dueDate.formatted(date: .abbreviated, time: .omitted))
                }

                Section("Total") {
                    LabeledContent("Subtotal", value: money(subtotal))
                    if business.taxRatePercent > 0 {
                        LabeledContent("\(business.taxLabel) (\(business.taxRatePercent.formatted())%)",
                                       value: money(tax))
                    }
                    LabeledContent("Total", value: money(subtotal + tax))
                        .fontWeight(.semibold)
                }

                Section {
                    Button("Create invoice & email") { createAndEmail() }
                        .disabled(!canCreate)
                }
            }
            .navigationTitle("New Invoice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(item: $payload, onDismiss: { dismiss() }) { EmailSheet(payload: $0) }
            .alert("Couldn't create the PDF", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func createAndEmail() {
        guard let client = selectedClient else { return }

        let invoice = Invoice(
            number: BusinessInfo.takeNextInvoiceNumber(),
            issueDate: issueDate,
            dueDate: dueDate,
            clientName: client.name,
            clientEmail: client.email,
            clientID: client.identifier,
            currencyCode: business.currencyCode,
            taxLabel: business.taxLabel,
            taxRatePercent: business.taxRatePercent
        )
        context.insert(invoice)
        invoice.client = client
        invoice.items = [LineItem(itemDescription: itemDescription,
                                  quantity: days,
                                  rate: client.dayRate)]
        try? context.save()

        if let result = InvoiceService.makeEmail(for: invoice) {
            payload = result
        } else {
            errorMessage = "The invoice was saved as \(invoice.displayNumber), but the PDF failed. You can retry from the Invoices tab."
        }
    }
}
