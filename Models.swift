import Foundation
import SwiftData

@Model
final class Client {
    var name: String
    var email: String
    var identifier: String
    var dayRate: Double
    var nextInvoiceNumber = 1
    var subjectTemplate: String
    var bodyTemplate: String

    func getNextInvoiceNumber() -> Int {
        let n = max(1, nextInvoiceNumber)
        nextInvoiceNumber = n + 1
        return nextInvoiceNumber
    }
    // Deleting a client keeps its invoices (they store their own copy of the name/email).
    @Relationship(deleteRule: .nullify, inverse: \Invoice.client)
    var invoices: [Invoice] = []

    static let defaultSubject = "Invoice {invoice_number} from {my_name}"
    static let defaultBody = """
    Hi {client},

    Please find attached invoice {invoice_number} for {total}, due on {due_date}.

    Thanks,
    {my_name}
    """

    init(name: String = "",
         email: String = "",
         identifier: String = "",
         dayRate: Double = 0,
         nextInvoiceNumber: Int = 1,
         subjectTemplate: String = Client.defaultSubject,
         bodyTemplate: String = Client.defaultBody) {
        self.name = name
        self.email = email
        self.identifier = identifier
        self.dayRate = dayRate
        self.nextInvoiceNumber = nextInvoiceNumber
        self.subjectTemplate = subjectTemplate
        self.bodyTemplate = bodyTemplate
    }
}

@Model
final class Invoice {
    var number: Int
    var issueDate: Date
    var dueDate: Date
    var clientName: String
    var clientEmail: String
    var clientID: String
    var currencyCode: String
    var taxLabel: String
    var taxRatePercent: Double

    var client: Client?

    @Relationship(deleteRule: .cascade, inverse: \LineItem.invoice)
    var items: [LineItem] = []

    init(number: Int,
         issueDate: Date,
         dueDate: Date,
         clientName: String,
         clientEmail: String,
         clientID: String,
         currencyCode: String,
         taxLabel: String,
         taxRatePercent: Double) {
        self.number = number
        self.issueDate = issueDate
        self.dueDate = dueDate
        self.clientName = clientName
        self.clientEmail = clientEmail
        self.clientID = clientID
        self.currencyCode = currencyCode
        self.taxLabel = taxLabel
        self.taxRatePercent = taxRatePercent
    }

    var displayNumber: String { String(format: "# %@%03d", clientID, number) }
    var subtotal: Double { items.reduce(0) { $0 + $1.total } }
    var taxAmount: Double { subtotal * taxRatePercent / 100 }
    var total: Double { subtotal + taxAmount }
}

@Model
final class LineItem {
    var itemDescription: String
    var quantity: Double   // days worked
    var rate: Double       // rate per day at the time of invoicing
    var invoice: Invoice?

    init(itemDescription: String, quantity: Double, rate: Double) {
        self.itemDescription = itemDescription
        self.quantity = quantity
        self.rate = rate
    }

    var total: Double { quantity * rate }
}
