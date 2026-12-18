import SwiftUI
import SwiftData

struct InvoiceListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Invoice.number, order: .reverse) private var invoices: [Invoice]

    @State private var showingNew = false
    @State private var payload: EmailPayload?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            List {
                ForEach(invoices) { invoice in
                    Button {
                        resend(invoice)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(invoice.clientName).font(.headline)
                                Text("\(invoice.displayNumber) · \(invoice.issueDate.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(invoice.total.formatted(.currency(code: invoice.currencyCode)))
                        }
                    }
                    .tint(.primary)
                }
                .onDelete { offsets in
                    for index in offsets { context.delete(invoices[index]) }
                }
            }
            .overlay {
                if invoices.isEmpty {
                    ContentUnavailableView("No invoices yet",
                                           systemImage: "doc.text",
                                           description: Text("Add a client, then tap + to create your first invoice."))
                }
            }
            .navigationTitle("Invoices")
            .toolbar {
                Button { showingNew = true } label: { Image(systemName: "plus") }
            }
            .sheet(isPresented: $showingNew) { NewInvoiceView() }
            .sheet(item: $payload) { EmailSheet(payload: $0) }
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

    /// Tapping an existing invoice regenerates the PDF and opens the email again.
    private func resend(_ invoice: Invoice) {
        if let result = InvoiceService.makeEmail(for: invoice) {
            payload = result
        } else {
            errorMessage = "Something went wrong rendering \(invoice.displayNumber)."
        }
    }
}
