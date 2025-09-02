//
//  GlobalMarketViewModel.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import Foundation
import Combine
import SwiftUI

// MARK: - Global Market ViewModel
@MainActor
class GlobalMarketViewModel: ObservableObject {
    @Published var globalData: GlobalData?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isRefreshing = false
    
    private let repository: CryptocurrencyRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: Timer?
    
    init(repository: CryptocurrencyRepositoryProtocol = CryptocurrencyRepository()) {
        self.repository = repository
        startPeriodicRefresh()
    }
    
    deinit {
        refreshTimer?.invalidate()
    }
    
    private func startPeriodicRefresh() {
        // Refresh global market data every 60 seconds
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: true) { [weak self] _ in
            self?.loadGlobalMarketData()
        }
    }
    
    func loadGlobalMarketData() {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        repository.fetchGlobalMarketData()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] globalMarketData in
                    self?.globalData = globalMarketData.data
                }
            )
            .store(in: &cancellables)
    }
    
    func refreshGlobalMarketData() {
        isRefreshing = true
        loadGlobalMarketData()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isRefreshing = false
        }
    }
    
    var formattedTotalMarketCap: String {
        guard let marketCap = globalData?.totalMarketCap?["usd"] else { return "N/A" }
        return formatLargeNumber(marketCap)
    }
    
    var formattedTotalVolume: String {
        guard let volume = globalData?.totalVolume?["usd"] else { return "N/A" }
        return formatLargeNumber(volume)
    }
    
    var formattedMarketCapChange: String {
        guard let change = globalData?.marketCapChangePercentage24hUsd else { return "N/A" }
        let sign = change >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", change))%"
    }
    
    var marketCapChangeColor: Color {
        guard let change = globalData?.marketCapChangePercentage24hUsd else { return .gray }
        return change >= 0 ? .green : .red
    }
    
    var bitcoinDominance: String {
        guard let dominance = globalData?.marketCapPercentage?["btc"] else { return "N/A" }
        return String(format: "%.1f%%", dominance)
    }
    
    var ethereumDominance: String {
        guard let dominance = globalData?.marketCapPercentage?["eth"] else { return "N/A" }
        return String(format: "%.1f%%", dominance)
    }
    
    private func formatLargeNumber(_ number: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        
        if number >= 1_000_000_000_000 {
            return "$\(String(format: "%.2f", number / 1_000_000_000_000))T"
        } else if number >= 1_000_000_000 {
            return "$\(String(format: "%.2f", number / 1_000_000_000))B"
        } else if number >= 1_000_000 {
            return "$\(String(format: "%.2f", number / 1_000_000))M"
        } else if number >= 1_000 {
            return "$\(String(format: "%.2f", number / 1_000))K"
        } else {
            return formatter.string(from: NSNumber(value: number)) ?? "N/A"
        }
    }
    
    func retry() {
        loadGlobalMarketData()
    }
}
