import Foundation
import Combine

// SwiftUI оновлює екран при зміні властивостей з @Published.
@MainActor
final class CoinViewModel: ObservableObject {
    @Published var coins: [Coin] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = CoinService()

    func loadCoins() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            coins = try await service.fetchCoins()
            if coins.isEmpty {
                errorMessage = "Список монет порожній."
            }
        } catch {
            errorMessage = "Не вдалося завантажити дані CoinGecko. Спробуйте пізніше."
        }
    }
}
