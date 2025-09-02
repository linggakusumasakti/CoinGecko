//
//  CryptocurrencyListView.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI

struct CryptocurrencyListView: View {
    @StateObject private var viewModel = CryptocurrencyListViewModel()
    @State private var showingAddToPortfolio = false
    @State private var selectedCryptocurrency: Cryptocurrency?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                SearchBar(text: $viewModel.searchText)
                    .padding(.horizontal)
                    .padding(.top, 8)
                
                // Content
                if viewModel.isLoading && viewModel.cryptocurrencies.isEmpty {
                    LoadingView()
                } else if let errorMessage = viewModel.errorMessage {
                    ErrorView(message: errorMessage) {
                        viewModel.retry()
                    }
                } else {
                    CryptocurrencyList(
                        cryptocurrencies: viewModel.cryptocurrencies,
                        isLoading: viewModel.isLoading,
                        isRefreshing: viewModel.isRefreshing,
                        onRefresh: {
                            viewModel.refreshCryptocurrencies()
                        },
                        onLoadMore: {
                            viewModel.loadMoreCryptocurrencies()
                        },
                        onAddToPortfolio: { cryptocurrency in
                            selectedCryptocurrency = cryptocurrency
                            showingAddToPortfolio = true
                        }
                    )
                }
            }
            .navigationTitle("Cryptocurrencies")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAddToPortfolio) {
                if let cryptocurrency = selectedCryptocurrency {
                    AddToPortfolioView(cryptocurrency: cryptocurrency) { quantity, purchasePrice in
                        viewModel.addToPortfolio(cryptocurrency, quantity: quantity, purchasePrice: purchasePrice)
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search cryptocurrencies...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button("Clear") {
                    text = ""
                }
                .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct CryptocurrencyList: View {
    let cryptocurrencies: [Cryptocurrency]
    let isLoading: Bool
    let isRefreshing: Bool
    let onRefresh: () -> Void
    let onLoadMore: () -> Void
    let onAddToPortfolio: (Cryptocurrency) -> Void
    
    var body: some View {
        List {
            ForEach(cryptocurrencies) { cryptocurrency in
                CryptocurrencyRowView(cryptocurrency: cryptocurrency) {
                    onAddToPortfolio(cryptocurrency)
                }
                .onAppear {
                    if cryptocurrency.id == cryptocurrencies.last?.id {
                        onLoadMore()
                    }
                }
            }
            
            if isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                        .padding()
                    Spacer()
                }
            }
        }
        .refreshable {
            onRefresh()
        }
    }
}

struct CryptocurrencyRowView: View {
    let cryptocurrency: Cryptocurrency
    let onAddToPortfolio: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Coin Image
            AsyncImage(url: URL(string: cryptocurrency.image)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "bitcoinsign.circle")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 40, height: 40)
            .clipShape(Circle())
            
            // Coin Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(cryptocurrency.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Text(cryptocurrency.symbol.uppercased())
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(4)
                    
                    Spacer()
                }
                
                if let rank = cryptocurrency.marketCapRank {
                    Text("Rank #\(rank)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            // Price Info
            VStack(alignment: .trailing, spacing: 4) {
                Text(cryptocurrency.formattedPrice)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 4) {
                    Image(systemName: cryptocurrency.priceChangeColor == "green" ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption)
                        .foregroundColor(cryptocurrency.priceChangeColor == "green" ? .green : .red)
                    
                    Text(cryptocurrency.formattedPriceChange)
                        .font(.caption)
                        .foregroundColor(cryptocurrency.priceChangeColor == "green" ? .green : .red)
                }
            }
            
            // Add to Portfolio Button
            Button(action: onAddToPortfolio) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.green)
                    .font(.title2)
            }
        }
        .padding(.vertical, 4)
    }
}

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading cryptocurrencies...")
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ErrorView: View {
    let message: String
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Error")
                .font(.headline)
            
            Text(message)
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Retry", action: onRetry)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    CryptocurrencyListView()
}
