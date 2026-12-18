# Invoice App (v1 source files)

A small SwiftUI + SwiftData app: pick a client, enter days worked, and it
generates a consistent PDF invoice and opens a pre-filled email with the PDF attached.

## Set up in Xcode

1. File > New > Project > iOS > App. Name it `InvoiceApp`, Interface: SwiftUI,
   Storage: None (the code sets up SwiftData itself). Set the deployment target to iOS 17.0 or later.
2. Delete the generated `InvoiceAppApp.swift` and `ContentView.swift`.
3. Drag all the `.swift` files from this folder into the project (tick "Copy items if needed").
4. Run on a real iPhone. The Simulator can't send mail, so there you'll get the share sheet instead.
5. In the Settings tab, fill in your business name, address and bank details.
   Then add a client and create an invoice.

## How it works

- `Models.swift`: `Client`, `Invoice`, `LineItem` (SwiftData). Invoices keep a copy of the
  client's name, email and rate, so editing a client later never changes old invoices.
- `InvoicePDFView.swift`: the one fixed invoice layout. Edit it to change how invoices look.
- `InvoiceService.swift`: renders the view to PDF (`ImageRenderer`) and fills the email templates.
- `Mail.swift`: wraps `MFMailComposeViewController`; falls back to the share sheet if Mail isn't set up.
- `BusinessInfo.swift`: your details, stored in UserDefaults and edited on the Settings tab.

## Email template placeholders

`{client}` `{invoice_number}` `{total}` `{due_date}` `{my_name}`

## Known v1 limits

- The PDF is one page, so about 10 line items fit. Each invoice currently has one line item (days x rate).
- Mail opens a draft you tap Send on; iOS doesn't allow silent sending.
- Tapping an invoice in the list re-renders it from the current Settings and reopens the email.
- Invoice numbers are taken when you tap "Create", so cancelling the email still uses a number.
  The invoice is saved and can be resent from the Invoices tab.
- This code was written without being compiled, so expect to fix a few small errors on first build.
