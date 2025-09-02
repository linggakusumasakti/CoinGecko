//
//  CryptocurrencyListViewModelTests.swift
//  CoinGeckoTests
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import XCTest
import Combine
@testable import CoinGecko

@MainActor
class CryptocurrencyListViewModelTests: XCTestCase {
    var viewModel: CryptocurrencyListViewModel!
    var mockRepository: MockNetworkService!
    var mockPortfolioRepository: PortfolioRepository!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockNetworkService()
        mockPortfolioRepository = PortfolioRepository()
        cancellables = Set<AnyCancellable>()
        
        // Create a mock repository that uses the mock network service
        let mockCryptocurrencyRepository = CryptocurrencyRepository(networkService: mockRepository)
        viewModel = CryptocurrencyListViewModel(
            repository: mockCryptocurrencyRepository,
            portfolioRepository: mockPortfolioRepository
        )
    }
    
    override func tearDown() {
        cancellables = nil
        viewModel = nil
        mockRepository = nil
        mockPortfolioRepository = nil
        super.tearDown()
    }
    
    func testInitialState() {
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(viewModel.cryptocurrencies.count, 0)
        XCTAssertEqual(viewModel.searchText, "")
    }
    
    func testLoadCryptocurrenciesSuccess() {
        // Given
        let mockCryptocurrencies = createMockCryptocurrencies()
        mockRepository.mockData["/coins/markets"] = mockCryptocurrencies
        
        let expectation = XCTestExpectation(description: "Cryptocurrencies loaded")
        
        // When
        viewModel.loadCryptocurrencies()
        
        // Then
        viewModel.$cryptocurrencies
            .dropFirst() // Skip initial empty state
            .sink { cryptocurrencies in
                XCTAssertEqual(cryptocurrencies.count, 2)
                XCTAssertEqual(cryptocurrencies.first?.name, "Bitcoin")
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testLoadCryptocurrenciesFailure() {
        // Given
        mockRepository.shouldFail = true
        mockRepository.failError = .networkError(NSError(domain: "TestError", code: 0))
        
        let expectation = XCTestExpectation(description: "Error message set")
        
        // When
        viewModel.loadCryptocurrencies()
        
        // Then
        viewModel.$errorMessage
            .dropFirst() // Skip initial nil state
            .sink { errorMessage in
                XCTAssertNotNil(errorMessage)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testSearchCryptocurrencies() {
        // Given
        let mockSearchResult = createMockSearchResult()
        mockRepository.mockData["/search"] = mockSearchResult
        
        let expectation = XCTestExpectation(description: "Search results loaded")
        
        // When
        viewModel.searchCryptocurrencies(query: "bitcoin")
        
        // Then
        viewModel.$cryptocurrencies
            .dropFirst() // Skip initial empty state
            .sink { cryptocurrencies in
                XCTAssertEqual(cryptocurrencies.count, 1)
                XCTAssertEqual(cryptocurrencies.first?.name, "Bitcoin")
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testAddToPortfolio() {
        // Given
        let mockCryptocurrency = createMockCryptocurrency()
        let initialPortfolioCount = mockPortfolioRepository.portfolio.items.count
        
        // When
        viewModel.addToPortfolio(mockCryptocurrency, quantity: 0.5, purchasePrice: 50000)
        
        // Then
        XCTAssertEqual(mockPortfolioRepository.portfolio.items.count, initialPortfolioCount + 1)
        XCTAssertEqual(mockPortfolioRepository.portfolio.items.last?.cryptocurrencyId, mockCryptocurrency.id)
    }
    
    func testIsInPortfolio() {
        // Given
        let mockCryptocurrency = createMockCryptocurrency()
        viewModel.addToPortfolio(mockCryptocurrency, quantity: 0.5, purchasePrice: 50000)
        
        // When & Then
        XCTAssertTrue(viewModel.isInPortfolio(mockCryptocurrency))
        
        // Test with different cryptocurrency
        let differentCryptocurrency = createMockCryptocurrency(id: "ethereum", name: "Ethereum")
        XCTAssertFalse(viewModel.isInPortfolio(differentCryptocurrency))
    }
    
    // MARK: - Helper Methods
    
    private func createMockCryptocurrencies() -> [Cryptocurrency] {
        return [
            createMockCryptocurrency(id: "bitcoin", name: "Bitcoin"),
            createMockCryptocurrency(id: "ethereum", name: "Ethereum")
        ]
    }
    
    private func createMockCryptocurrency(id: String = "bitcoin", name: String = "Bitcoin") -> Cryptocurrency {
        return Cryptocurrency(
            id: id,
            symbol: id,
            name: name,
            image: "https://example.com/image.png",
            currentPrice: 50000,
            marketCap: 1000000000000,
            marketCapRank: 1,
            fullyDilutedValuation: nil,
            totalVolume: nil,
            high24h: nil,
            low24h: nil,
            priceChange24h: nil,
            priceChangePercentage24h: 5.0,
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
    
    private func createMockSearchResult() -> SearchResult {
        return SearchResult(
            coins: [
                SearchCoin(
                    id: "bitcoin",
                    name: "Bitcoin",
                    symbol: "btc",
                    marketCapRank: 1,
                    thumb: "https://example.com/thumb.png",
                    large: "https://example.com/large.png"
                )
            ]
        )
    }
}
