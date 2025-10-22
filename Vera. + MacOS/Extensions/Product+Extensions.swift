import Foundation
import StoreKit

extension Product {
    /// Formatted price display for UI
    var displayPrice: String {
        return price.formatted(.currency(code: priceFormatStyle.currencyCode))
    }
    
    /// Price locale for formatting
    var priceLocale: Locale {
        return priceFormatStyle.locale
    }
}