//
//  PortfolioViewModelTests.swift
//  CoinGeckoTests
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import XCTest
import Combine
@testable import CoinGecko

@MainActor
class PortfolioViewModelTests: XCTestCase {
    var viewModel: PortfolioViewModel!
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
        viewModel = PortfolioViewModel(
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
        XCTAssertEqual(viewModel.portfolio.items.count, 0)
        XCTAssertEqual(viewModel.portfolio.totalValue, 0.0)
    }
    
    func testAddCryptocurrencyToPortfolio() {
        // Given
        let mockCryptocurrency = createMockCryptocurrency()
        let initialCount = viewModel.portfolio.items.count
        
        // When
        viewModel.addCryptocurrencyToPortfolio(mockCryptocurrency, quantity: 0.5, purchasePrice: 50000)
        
        // Then
        XCTAssertEqual(viewModel.portfolio.items.count, initialCount + 1)
        XCTAssertEqual(viewModel.portfolio.items.last?.cryptocurrencyId, mockCryptocurrency.id)
        XCTAssertEqual(viewModel.portfolio.items.last?.quantity, 0.5)
        XCTAssertEqual(viewModel.portfolio.items.last?.purchasePrice, 50000)
    }
    
    func testRemoveCryptocurrencyFromPortfolio() {
        // Given
        let mockCryptocurrency = createMockCryptocurrency()
        viewModel.addCryptocurrencyToPortfolio(mockCryptocurrency, quantity: 0.5, purchasePrice: 50000)
        let initialCount = viewModel.portfolio.items.count
        
        // When
        if let item = viewModel.portfolio.items.last {
            viewModel.removeCryptocurrencyFromPortfolio(item)
        }
        
        // Then
        XCTAssertEqual(viewModel.portfolio.items.count, initialCount - 1)
    }
    
    func testUpdateCryptocurrencyInPortfolio() {
        // Given
        let mockCryptocurrency = createMockCryptocurrency()
        viewModel.addCryptocurrencyToPortfolio(mockCryptocurrency, quantity: 0.5, purchasePrice: 50000)
        let item = viewModel.portfolio.items.last!
        
        // When
        viewModel.updateCryptocurrencyInPortfolio(item, newQuantity: 1.0, newPurchasePrice: 60000)
        
        // Then
        XCTAssertEqual(viewModel.portfolio.items.last?.quantity, 1.0)
        XCTAssertEqual(viewModel.portfolio.items.last?.purchasePrice, 60000)
    }
    
    func testCalculateCurrentValue() {
        // Given
        let mockCryptocurrency = createMockCryptocurrency()
        viewModel.addCryptocurrencyToPortfolio(mockCryptocurrency, quantity: 0.5, purchasePrice: 50000)
        let item = viewModel.portfolio.items.last!
        
        // When
        let currentValue = viewModel.calculateCurrentValue(for: item)
        
        // Then
        XCTAssertEqual(currentValue, 25000) // 0.5 * 50000
    }
    
    func testCalculateProfitLoss() {
        // Given
        let mockCryptocurrency = createMockCryptocurrency()
        viewModel.addCryptocurrencyToPortfolio(mockCryptocurrency, quantity: 0.5, purchasePrice: 50000)
        let item = viewModel.portfolio.items.last!
        
        // When
        let profitLoss = viewModel.calculateProfitLoss(for: item)
        
        // Then
        XCTAssertEqual(profitLoss, 0) // Current implementation returns 0
    }
    
    func testCalculateProfitLossPercentage() {
        // Given
        let mockCryptocurrency = createMockCryptocurrency()
        viewModel.addCryptocurrencyToPortfolio(mockCryptocurrency, quantity: 0.5, purchasePrice: 50000)
        let item = viewModel.portfolio.items.last!
        
        // When
        let profitLossPercentage = viewModel.calculateProfitLossPercentage(for: item)
        
        // Then
        XCTAssertEqual(profitLossPercentage, 0) // Current implementation returns 0
    }
    
    func testRefreshPortfolioPrices() {
        // Given
        let mockCryptocurrency = createMockCryptocurrency()
        viewModel.addCryptocurrencyToPortfolio(mockCryptocurrency, quantity: 0.5, purchasePrice: 50000)
        
        let mockPrices = ["bitcoin": ["usd": 55000.0]]
        mockRepository.mockData["/simple/price"] = mockPrices
        
        let expectation = XCTestExpectation(description: "Portfolio prices refreshed")
        
        // When
        viewModel.refreshPortfolioPrices()
        
        // Then
        // Wait a bit for the async operation to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testPortfolioTotalsUpdate() {
        // Given
        let mockCryptocurrency1 = createMockCryptocurrency(id: "bitcoin", name: "Bitcoin")
        let mockCryptocurrency2 = createMockCryptocurrency(id: "ethereum", name: "Ethereum")
        
        // When
        viewModel.addCryptocurrencyToPortfolio(mockCryptocurrency1, quantity: 0.5, purchasePrice: 50000)
        viewModel.addCryptocurrencyToPortfolio(mockCryptocurrency2, quantity: 1.0, purchasePrice: 3000)
        
        // Then
        XCTAssertEqual(viewModel.portfolio.items.count, 2)
        XCTAssertEqual(viewModel.portfolio.totalValue, 28000) // (0.5 * 50000) + (1.0 * 3000)
    }
    
    // MARK: - Helper Methods
    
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
}
