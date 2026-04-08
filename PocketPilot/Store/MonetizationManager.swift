import Foundation
import StoreKit

@MainActor
final class MonetizationManager: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var purchasedProductIDs: Set<String> = []

    private let premiumProductID = "com.pocketpilot.premium.yearly"

    var isPremiumUnlocked: Bool {
        purchasedProductIDs.contains(premiumProductID)
    }

    var allowedCategoryCount: Int {
        isPremiumUnlocked ? Int.max : 5
    }

    var canCreateMultipleBudgets: Bool {
        isPremiumUnlocked
    }

    func loadProducts() async {
        do {
            products = try await Product.products(for: [premiumProductID])
            await refreshPurchasedProducts()
        } catch {
            products = []
        }
    }

    func buyPremium() async -> Bool {
        guard let product = products.first(where: { $0.id == premiumProductID }) else { return false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    purchasedProductIDs.insert(transaction.productID)
                    await transaction.finish()
                    return true
                case .unverified:
                    return false
                }
            case .pending, .userCancelled:
                return false
            @unknown default:
                return false
            }
        } catch {
            return false
        }
    }

    func refreshPurchasedProducts() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                purchasedProductIDs.insert(transaction.productID)
            }
        }
    }
}
