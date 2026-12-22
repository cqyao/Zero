import SwiftUI
import SwiftData

struct ClientListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Client.name) private var clients: [Client]

    @State private var showingAdd = false
    @State private var editingClient: Client?

    var body: some View {
        NavigationStack {
            List {
                ForEach(clients) { client in
                    Button {
                        editingClient = client
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(client.name).font(.headline)
                                Text(client.email)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(client.dayRate.formatted(.currency(code: BusinessInfo.load().currencyCode)) + "/day")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .tint(.primary)
                }
                .onDelete { offsets in
                    for index in offsets { context.delete(clients[index]) }
                }
            }
            .overlay {
                if clients.isEmpty {
                    ContentUnavailableView("No clients yet",
                                           systemImage: "person.2",
                                           description: Text("Tap + to add a client with their rate and email template."))
                }
            }
            .navigationTitle("Clients")
            .toolbar {
                Button { showingAdd = true } label: { Image(systemName: "plus") }
            }
            .sheet(isPresented: $showingAdd) { ClientEditor(client: nil) }
            .sheet(item: $editingClient) { ClientEditor(client: $0) }
        }
    }
}

struct ClientEditor: View {
    let client: Client?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Client.name) private var clients: [Client]

    @State private var name: String
    @State private var email: String
    @State private var identifier: String
    @State private var rateCents: Int
    @State private var showingRatePad = false
    @State private var nextInvoiceNumber = 1
    @State private var subjectTemplate: String
    @State private var bodyTemplate: String

    init(client: Client?) {
        self.client = client
        _name = State(initialValue: client?.name ?? "")
        _email = State(initialValue: client?.email ?? "")
        _identifier = State(initialValue: client?.identifier ?? "")
        _rateCents = State(initialValue: Int(((client?.dayRate ?? 0) * 100).rounded()))
        _nextInvoiceNumber = State(initialValue: client?.nextInvoiceNumber ?? 1)
        _subjectTemplate = State(initialValue: client?.subjectTemplate ?? Client.defaultSubject)
        _bodyTemplate = State(initialValue: client?.bodyTemplate ?? Client.defaultBody)
    }

    // save() below keeps using `dayRate`; it's now derived from the pad's cents value.
    private var dayRate: Double { Double(rateCents) / 100 }

    private var rateText: String {
        dayRate.formatted(.currency(code: BusinessInfo.load().currencyCode))
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !email.isEmpty && !idExist
    }
    
    private var idExist: Bool {
        let cleanID = identifier.uppercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanID.isEmpty else { return false }
        
        return clients.contains { client in
            let clientID = client.identifier.uppercased().trimmingCharacters(in: .whitespacesAndNewlines)
            return cleanID == clientID && name != client.name
        }
    }

    private let maxIDLength = 3
    var body: some View {
        NavigationStack {
            Form {
                Section("Client") {
                    TextField("Name", text: $name)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    // The ID field and warning label
                    VStack(alignment: .leading, spacing: 4) {
                        TextField("ID", text: $identifier)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.characters)
                            .onChange(of: identifier) {
                                let cleaned = identifier
                                    .prefix(maxIDLength)
                                    .filter { !$0.isWhitespace }
                                identifier = String(cleaned)
                            }
                        if idExist {
                            Label("ID already exists.", systemImage: "exclamationmark.triangle.fill")
                                .font(.footnote)
                                .foregroundStyle(.orange)
                                .transition(.opacity)
                        }
                    }
                        
                    Button {
                        showingRatePad = true
                    } label: {
                        HStack {
                            Text("Day rate").foregroundStyle(.primary)
                            Spacer()
                            Text(rateText)
                                .foregroundStyle(rateCents == 0 ? .secondary : .primary)
                        }
                    }
                    Stepper("Next invoice number: \(nextInvoiceNumber)", value: $nextInvoiceNumber, in: 1...999)
                }

                Section {
                    TextField("Subject", text: $subjectTemplate)
                    TextEditor(text: $bodyTemplate)
                        .frame(minHeight: 160)
                } header: {
                    Text("Email template")
                } footer: {
                    Text("Placeholders: {client} {invoice_number} {total} {due_date} {my_name}")
                }
            }
            .navigationTitle(client == nil ? "New Client" : "Edit Client")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingRatePad) {
                RatePadSheet(cents: $rateCents)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.disabled(!canSave)
                }
            }
        }
    }

    private func save() {
        if let client {
            client.name = name
            client.email = email
            client.identifier = identifier
            client.dayRate = dayRate
            client.nextInvoiceNumber = nextInvoiceNumber
            client.subjectTemplate = subjectTemplate
            client.bodyTemplate = bodyTemplate
        } else {
            context.insert(Client(name: name,
                                  email: email,
                                  identifier: identifier,
                                  dayRate: dayRate,
                                  nextInvoiceNumber: nextInvoiceNumber,
                                  subjectTemplate: subjectTemplate,
                                  bodyTemplate: bodyTemplate))
        }
        dismiss()
    }
}

/// Bottom sheet with the amount and the custom number pad.
struct RatePadSheet: View {
    @Binding var cents: Int
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text("Day rate")
                .font(.headline)
                .foregroundStyle(.secondary)
                .padding(.top, 24)

            Text((Double(cents) / 100).formatted(.currency(code: BusinessInfo.load().currencyCode)))
                .font(.system(size: 44, weight: .semibold).monospacedDigit())

            NumberPad(cents: $cents) { dismiss() }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(480)])
        .presentationBackground(Color(.systemGroupedBackground))
    }
}
