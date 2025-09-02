//
//  CryptocurrencyListViewModel.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import Foundation
import Combine
import SwiftUI

// MARK: - Cryptocurrency List ViewModel
@MainActor
class CryptocurrencyListViewModel: ObservableObject {
    @Published var cryptocurrencies: [Cryptocurrency] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var isRefreshing = false
    
    private let repository: CryptocurrencyRepositoryProtocol
    private let portfolioRepository: PortfolioRepository
    private var cancellables = Set<AnyCancellable>()
    private var currentPage = 1
    private let pageSize = 50
    
    
    init(repository: CryptocurrencyRepositoryProtocol = CryptocurrencyRepository(), 
         portfolioRepository: PortfolioRepository = PortfolioRepository()) {
        self.repository = repository
        self.portfolioRepository = portfolioRepository
        
        setupSearchPublisher()
        loadCryptocurrencies()
    }
    
    private func setupSearchPublisher() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] searchText in
                if searchText.isEmpty {
                    self?.loadCryptocurrencies()
                } else {
                    self?.searchCryptocurrencies(query: searchText)
                }
            }
            .store(in: &cancellables)
    }
    
    func loadCryptocurrencies() {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        repository.fetchCoins(page: currentPage, perPage: pageSize)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] coins in
                    if self?.currentPage == 1 {
                        self?.cryptocurrencies = coins
                    } else {
                        self?.cryptocurrencies.append(contentsOf: coins)
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func refreshCryptocurrencies() {
        isRefreshing = true
        currentPage = 1
        
        repository.fetchCoins(page: currentPage, perPage: pageSize)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isRefreshing = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] coins in
                    self?.cryptocurrencies = coins
                }
            )
            .store(in: &cancellables)
    }
    
    func loadMoreCryptocurrencies() {
        guard !isLoading else { return }
        currentPage += 1
        loadCryptocurrencies()
    }
    
    func searchCryptocurrencies(query: String) {
        guard !query.isEmpty else { return }
        
        isLoading = true
        errorMessage = nil
        
        repository.searchCoins(query: query)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] searchResult in
                    // Convert search results to cryptocurrency objects
                    self?.cryptocurrencies = searchResult.coins.map { searchCoin in
                        Cryptocurrency(
                            id: searchCoin.id,
                            symbol: searchCoin.symbol,
                            name: searchCoin.name,
                            image: searchCoin.large,
                            currentPrice: nil,
                            marketCap: nil,
                            marketCapRank: searchCoin.marketCapRank,
                            fullyDilutedValuation: nil,
                            totalVolume: nil,
                            high24h: nil,
                            low24h: nil,
                            priceChange24h: nil,
                            priceChangePercentage24h: nil,
                            marketCapChange24h: nil,
                            marketCapChangePercentage24h: nil,
                            circulatingSupply: nil,
                            totalSupply: nil,
                            maxSupply: nil,
                            ath: nil,
                            athChangePercentage: nil,
                            athDate: nil,
                            atl: nil,
                            atlChangePercentage: nil,
                            atlDate: nil,
                            lastUpdated: nil,
                            sparklineIn7d: nil
                        )
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func addToPortfolio(_ cryptocurrency: Cryptocurrency, quantity: Double, purchasePrice: Double) {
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
    }
    
    func isInPortfolio(_ cryptocurrency: Cryptocurrency) -> Bool {
        return portfolioRepository.portfolio.items.contains { $0.cryptocurrencyId == cryptocurrency.id }
    }
    
    func retry() {
        if searchText.isEmpty {
            loadCryptocurrencies()
        } else {
            searchCryptocurrencies(query: searchText)
        }
    }
}
