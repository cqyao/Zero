import SwiftUI
import MessageUI

/// Shows the Mail compose sheet if Mail is set up on the device,
/// otherwise falls back to the share sheet (PDF + body text).
struct EmailSheet: View {
    let payload: EmailPayload
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if MFMailComposeViewController.canSendMail() {
            MailComposeView(payload: payload) { dismiss() }
                .ignoresSafeArea()
        } else {
            ShareSheet(items: [payload.body, payload.pdfURL])
                .ignoresSafeArea()
        }
    }
}

struct MailComposeView: UIViewControllerRepresentable {
    let payload: EmailPayload
    let onFinish: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        vc.setToRecipients([payload.to])
        vc.setSubject(payload.subject)
        vc.setMessageBody(payload.body, isHTML: false)
        if let data = try? Data(contentsOf: payload.pdfURL) {
            vc.addAttachmentData(data,
                                 mimeType: "application/pdf",
                                 fileName: payload.pdfURL.lastPathComponent)
        }
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let onFinish: () -> Void
        init(onFinish: @escaping () -> Void) { self.onFinish = onFinish }

        func mailComposeController(_ controller: MFMailComposeViewController,
                                   didFinishWith result: MFMailComposeResult,
                                   error: Error?) {
            onFinish()
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
