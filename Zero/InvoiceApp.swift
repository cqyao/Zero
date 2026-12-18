import SwiftUI
import SwiftData

@main
struct InvoiceApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [Client.self, Invoice.self, LineItem.self])
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            InvoiceListView()
                .tabItem { Label("Invoices", systemImage: "doc.text") }
            ClientListView()
                .tabItem { Label("Clients", systemImage: "person.2") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
