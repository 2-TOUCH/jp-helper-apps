import SwiftUI
import StoreKit

/// Minimal StoreKit 2 store for a single non-consumable "Pro" unlock.
@MainActor
final class ProStore: ObservableObject {
    @Published var isPro: Bool
    @Published var product: Product?
    @Published var busy = false
    @Published var message: String?

    private let productID: String
    private let key = "isProUnlocked"

    init(productID: String) {
        self.productID = productID
        self.isPro = UserDefaults.standard.bool(forKey: key)
    }

    var priceText: String {
        product?.displayPrice ?? "—"
    }

    func load() async {
        if isPro { return }
        do {
            let products = try await Product.products(for: [productID])
            product = products.first
        } catch {
            message = "商品情報を取得できませんでした（\(error.localizedDescription)）"
        }
    }

    func purchase() async {
        busy = true
        defer { busy = false }
        if product == nil { await load() }
        guard let product else {
            message = "商品情報を取得できませんでした。通信環境を確認してください。"
            return
        }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    if transaction.revocationDate == nil { unlock() }
                }
            case .pending:
                message = "購入は承認待ちです。"
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            message = error.localizedDescription
        }
    }

    func restore() async {
        busy = true
        defer { busy = false }
        do {
            try await AppStore.sync()
            for await result in Transaction.currentEntitlements {
                if case .verified(let transaction) = result, transaction.revocationDate == nil {
                    unlock()
                    return
                }
            }
            message = "復元できる購入が見つかりませんでした。"
        } catch {
            message = error.localizedDescription
        }
    }

    func unlock() {
        isPro = true
        UserDefaults.standard.set(true, forKey: key)
    }
}
