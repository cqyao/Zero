import SwiftUI

struct EmailPayload: Identifiable {
    let id = UUID()
    let to: String
    let subject: String
    let body: String
    let pdfURL: URL
}

@MainActor
enum InvoiceService {

    /// Renders the invoice to a PDF in the temp directory. Returns nil on failure.
    static func exportPDF(invoice: Invoice, business: BusinessInfo) -> URL? {
        let renderer = ImageRenderer(content: InvoicePDFView(invoice: invoice, business: business))
        renderer.proposedSize = ProposedViewSize(width: 595, height: 842)

        // The file name becomes the email attachment name, e.g. INV-0001.pdf
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(invoice.displayNumber).pdf")

        var succeeded = false
        renderer.render { size, drawContent in
            var mediaBox = CGRect(origin: .zero, size: size)
            guard let pdf = CGContext(url as CFURL, mediaBox: &mediaBox, nil) else { return }
            pdf.beginPDFPage(nil)
            drawContent(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
            succeeded = true
        }
        return succeeded ? url : nil
    }

    /// Builds the PDF plus the email subject/body from the client's templates.
    static func makeEmail(for invoice: Invoice) -> EmailPayload? {
        let business = BusinessInfo.load()
        guard let pdfURL = exportPDF(invoice: invoice, business: business) else { return nil }

        let values = [
            "client": invoice.clientName,
            "invoice_number": invoice.displayNumber,
            "total": invoice.total.formatted(.currency(code: invoice.currencyCode)),
            "due_date": invoice.dueDate.formatted(date: .long, time: .omitted),
            "my_name": business.name
        ]
        let subjectTemplate = invoice.client?.subjectTemplate ?? Client.defaultSubject
        let bodyTemplate = invoice.client?.bodyTemplate ?? Client.defaultBody

        return EmailPayload(
            to: invoice.clientEmail,
            subject: subjectTemplate.filled(with: values),
            body: bodyTemplate.filled(with: values),
            pdfURL: pdfURL
        )
    }
}
