import SwiftUI

/// The single fixed invoice layout (A4 at 72 dpi = 595 x 842 pt).
/// Every invoice is rendered from this view, so they always look identical.
struct InvoicePDFView: View {
    let invoice: Invoice
    let business: BusinessInfo

    private func money(_ value: Double) -> String {
        value.formatted(.currency(code: invoice.currencyCode))
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .semibold))
            .foregroundStyle(.secondary)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            // Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("INVOICE").font(.system(size: 28, weight: .bold))
                    Text(invoice.displayNumber)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(business.name).font(.system(size: 14, weight: .semibold))
                    if !business.businessNumber.isEmpty { Text(business.businessNumber) }
                    if !business.address.isEmpty { Text(business.address) }
                    if !business.email.isEmpty { Text(business.email) }
                }
                .font(.system(size: 11))
                .multilineTextAlignment(.trailing)
            }

            Divider()

            // Bill to + dates
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    label("BILL TO")
                    Text(invoice.clientName).font(.system(size: 13, weight: .semibold))
                    Text(invoice.clientEmail).font(.system(size: 11))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    label("ISSUE DATE")
                    Text(invoice.issueDate.formatted(date: .long, time: .omitted))
                    label("DUE DATE").padding(.top, 4)
                    Text(invoice.dueDate.formatted(date: .long, time: .omitted))
                }
                .font(.system(size: 11))
            }

            // Line items
            VStack(spacing: 0) {
                HStack {
                    Text("Description").frame(maxWidth: .infinity, alignment: .leading)
                    Text("Days").frame(width: 50, alignment: .trailing)
                    Text("Rate").frame(width: 90, alignment: .trailing)
                    Text("Amount").frame(width: 90, alignment: .trailing)
                }
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.vertical, 8)

                Divider()

                ForEach(invoice.items) { item in
                    HStack(alignment: .top) {
                        Text(item.itemDescription).frame(maxWidth: .infinity, alignment: .leading)
                        Text(item.quantity.formatted()).frame(width: 50, alignment: .trailing)
                        Text(money(item.rate)).frame(width: 90, alignment: .trailing)
                        Text(money(item.total)).frame(width: 90, alignment: .trailing)
                    }
                    .font(.system(size: 12))
                    .padding(.vertical, 8)
                    Divider()
                }
            }

            // Totals
            VStack(alignment: .trailing, spacing: 6) {
                HStack {
                    Text("Subtotal")
                    Text(money(invoice.subtotal)).frame(width: 110, alignment: .trailing)
                }
                if invoice.taxRatePercent > 0 {
                    HStack {
                        Text("\(invoice.taxLabel) (\(invoice.taxRatePercent.formatted())%)")
                        Text(money(invoice.taxAmount)).frame(width: 110, alignment: .trailing)
                    }
                }
                HStack {
                    Text("Total").fontWeight(.bold)
                    Text(money(invoice.total)).fontWeight(.bold).frame(width: 110, alignment: .trailing)
                }
                .font(.system(size: 14))
                .padding(.top, 4)
            }
            .font(.system(size: 12))
            .frame(maxWidth: .infinity, alignment: .trailing)

            // Payment details
            if !business.paymentDetails.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    label("PAYMENT DETAILS")
                    Text(business.paymentDetails).font(.system(size: 11))
                }
                .padding(.top, 8)
            }
        }
        .padding(40)
        .frame(width: 595, height: 842, alignment: .topLeading)
        .foregroundStyle(.black)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }
}
