//
//  PortfolioViewModel.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import Foundation
import Combine
import SwiftUI

// MARK: - Portfolio ViewModel
@MainActor
class PortfolioViewModel: ObservableObject {
    @Published var portfolio: Portfolio = Portfolio()
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isRefreshing = false
    @Published var showingAddCoinSheet = false
    @Published var selectedCryptocurrency: Cryptocurrency?
    
    private let repository: CryptocurrencyRepositoryProtocol
    private let portfolioRepository: PortfolioRepository
    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: Timer?
    
    init(repository: CryptocurrencyRepositoryProtocol = CryptocurrencyRepository(),
         portfolioRepository: PortfolioRepository = PortfolioRepository()) {
        self.repository = repository
        self.portfolioRepository = portfolioRepository
        
        setupPortfolioObserver()
        startPeriodicRefresh()
    }
    
    deinit {
        refreshTimer?.invalidate()
    }
    
    private func setupPortfolioObserver() {
        portfolioRepository.$portfolio
            .receive(on: DispatchQueue.main)
            .assign(to: \.portfolio, on: self)
            .store(in: &cancellables)
    }
    
    private func startPeriodicRefresh() {
        // Refresh portfolio prices every 30 seconds
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            self?.refreshPortfolioPrices()
        }
    }
    
    func loadPortfolio() {
        portfolioRepository.loadPortfolio()
        refreshPortfolioPrices()
    }
    
    func refreshPortfolioPrices() {
        guard !portfolio.items.isEmpty else { return }
        
        let coinIds = portfolio.items.map { $0.cryptocurrencyId }
        
        repository.fetchCoinPrices(ids: coinIds)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] prices in
                    self?.updatePortfolioWithPrices(prices)
                }
            )
            .store(in: &cancellables)
    }
    
    func refreshPortfolio() {
        isRefreshing = true
        refreshPortfolioPrices()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isRefreshing = false
        }
    }
    
    private func updatePortfolioWithPrices(_ prices: [String: [String: Double]]) {
        var updatedItems: [PortfolioItem] = []
        
        for item in portfolio.items {
            if let priceData = prices[item.cryptocurrencyId],
               let currentPrice = priceData["usd"] {
                
                let updatedItem = PortfolioItem(
                    id: item.id,
                    cryptocurrencyId: item.cryptocurrencyId,
                    symbol: item.symbol,
                    name: item.name,
                    image: item.image,
                    quantity: item.quantity,
                    purchasePrice: item.purchasePrice,
                    purchaseDate: item.purchaseDate
                )
                updatedItems.append(updatedItem)
            } else {
                updatedItems.append(item)
            }
        }
        
        portfolio.items = updatedItems
        portfolio.updateTotals()
    }
    
    func addCryptocurrencyToPortfolio(_ cryptocurrency: Cryptocurrency, quantity: Double, purchasePrice: Double) {
        let portfolioItem = PortfolioItem(
            id: UUID().uuidString,
            cryptocurrencyId: cryptocurrency.id,
            symbol: cryptocurrency.symbol,
            name: cryptocurrency.name,
            image: cryptocurrency.image,
            quantity: quantity,
            purchasePrice: purchasePrice,
            purchaseDate: Date()
        )
        
        portfolioRepository.addPortfolioItem(portfolioItem)
        showingAddCoinSheet = false
        selectedCryptocurrency = nil
    }
    
    func removeCryptocurrencyFromPortfolio(_ item: PortfolioItem) {
        portfolioRepository.removePortfolioItem(withId: item.id)
    }
    
    func updateCryptocurrencyInPortfolio(_ item: PortfolioItem, newQuantity: Double, newPurchasePrice: Double) {
        let updatedItem = PortfolioItem(
            id: item.id,
            cryptocurrencyId: item.cryptocurrencyId,
            symbol: item.symbol,
            name: item.name,
            image: item.image,
            quantity: newQuantity,
            purchasePrice: newPurchasePrice,
            purchaseDate: item.purchaseDate
        )
        
        portfolioRepository.updatePortfolioItem(updatedItem)
    }
    
    func showAddCoinSheet(for cryptocurrency: Cryptocurrency) {
        selectedCryptocurrency = cryptocurrency
        showingAddCoinSheet = true
    }
    
    func calculateCurrentValue(for item: PortfolioItem) -> Double {
        // This would be calculated based on current market price
        // For now, return the purchase value
        return item.quantity * item.purchasePrice
    }
    
    func calculateProfitLoss(for item: PortfolioItem) -> Double {
        let currentValue = calculateCurrentValue(for: item)
        let purchaseValue = item.quantity * item.purchasePrice
        return currentValue - purchaseValue
    }
    
    func calculateProfitLossPercentage(for item: PortfolioItem) -> Double {
        let purchaseValue = item.quantity * item.purchasePrice
        let profitLoss = calculateProfitLoss(for: item)
        return purchaseValue > 0 ? (profitLoss / purchaseValue) * 100 : 0
    }
    
    func retry() {
        refreshPortfolioPrices()
    }
}
