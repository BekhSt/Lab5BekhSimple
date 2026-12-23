import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = CoinViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.coins.isEmpty {
                    ProgressView("Завантаження…")
                } else if let message = viewModel.errorMessage {
                    VStack(spacing: 12) {
                        Text(message).multilineTextAlignment(.center)
                        Button("Повторити") {
                            Task { await viewModel.loadCoins() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                } else {
                    List(viewModel.coins) { coin in
                        coinRow(coin)
                    }
                    .listStyle(.plain)
                    .refreshable { await viewModel.loadCoins() }
                }
            }
            .navigationTitle("Криптовалюти")
        }
        .task { await viewModel.loadCoins() }
    }

    // Кожний рядок показує ціну, добову зміну та капіталізацію.
    private func coinRow(_ coin: Coin) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: coin.image) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                Image(systemName: "dollarsign.circle").foregroundColor(.secondary)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(coin.name).font(.headline)
                    Spacer()
                    if let price = coin.price {
                        Text(price, format: .currency(code: "USD").precision(.fractionLength(2...6)))
                            .fontWeight(.semibold)
                    } else {
                        Text("—")
                    }
                }
                HStack {
                    Text(coin.symbol.uppercased()).foregroundColor(.secondary)
                    Spacer()
                    if let change = coin.change {
                        Text("24 год: \(change, specifier: "%.2f")%")
                            .foregroundColor(change < 0 ? .red : .green)
                    }
                }
                .font(.subheadline)

                if let cap = coin.marketCap {
                    Text("Капіталізація: \(cap, format: .currency(code: "USD").precision(.fractionLength(0)))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 6)
    }
}
