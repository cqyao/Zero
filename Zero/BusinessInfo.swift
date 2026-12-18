import Foundation

enum SettingsKey {
    static let name = "business.name"
    static let address = "business.address"
    static let email = "business.email"
    static let businessNumber = "business.number"      // e.g. "ABN 12 345 678 901"
    static let paymentDetails = "business.paymentDetails"
    static let currency = "business.currency"
    static let taxLabel = "business.taxLabel"
    static let taxRate = "business.taxRate"
    static let terms = "business.paymentTermsDays"
    static let nextNumber = "business.nextInvoiceNumber"
}

/// Your own details, stored in UserDefaults and edited on the Settings tab.
struct BusinessInfo {
    var name: String
    var address: String
    var email: String
    var businessNumber: String
    var paymentDetails: String
    var currencyCode: String
    var taxLabel: String
    var taxRatePercent: Double
    var paymentTermsDays: Int

    static func load() -> BusinessInfo {
        let d = UserDefaults.standard
        return BusinessInfo(
            name: d.string(forKey: SettingsKey.name) ?? "",
            address: d.string(forKey: SettingsKey.address) ?? "",
            email: d.string(forKey: SettingsKey.email) ?? "",
            businessNumber: d.string(forKey: SettingsKey.businessNumber) ?? "",
            paymentDetails: d.string(forKey: SettingsKey.paymentDetails) ?? "",
            currencyCode: d.string(forKey: SettingsKey.currency) ?? "AUD",
            taxLabel: d.string(forKey: SettingsKey.taxLabel) ?? "GST",
            taxRatePercent: d.double(forKey: SettingsKey.taxRate),
            paymentTermsDays: d.object(forKey: SettingsKey.terms) as? Int ?? 14
        )
    }

    /// Returns the next invoice number and increments the counter.
    static func takeNextInvoiceNumber() -> Int {
        let d = UserDefaults.standard
        let n = max(1, d.integer(forKey: SettingsKey.nextNumber))
        d.set(n + 1, forKey: SettingsKey.nextNumber)
        return n
    }
}

extension String {
    /// Replaces {placeholders} such as {client} with the given values.
    func filled(with values: [String: String]) -> String {
        values.reduce(self) { text, pair in
            text.replacingOccurrences(of: "{\(pair.key)}", with: pair.value)
        }
    }
}
