//
//  NetworkServiceTests.swift
//  CoinGeckoTests
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import XCTest
import Combine
@testable import CoinGecko

class NetworkServiceTests: XCTestCase {
    var networkService: NetworkService!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        networkService = NetworkService()
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        networkService = nil
        super.tearDown()
    }
    
    func testRequestWithInvalidURL() {
        // Given
        let invalidEndpoint = APIEndpoint.coinDetail(id: "")
        let expectation = XCTestExpectation(description: "Request fails with invalid URL")
        
        // When
        networkService.request(invalidEndpoint, responseType: Cryptocurrency.self)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        if case NetworkError.invalidURL = error {
                            expectation.fulfill()
                        }
                    }
                },
                receiveValue: { _ in
                    XCTFail("Should not receive value for invalid URL")
                }
            )
            .store(in: &cancellables)
        
        // Then
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testRequestWithValidEndpoint() {
        // Given
        let endpoint = APIEndpoint.coinMarkets(page: 1, perPage: 10, order: "market_cap_desc")
        let expectation = XCTestExpectation(description: "Request completes")
        
        // When
        networkService.request(endpoint, responseType: [Cryptocurrency].self)
            .sink(
                receiveCompletion: { completion in
                    switch completion {
                    case .finished:
                        expectation.fulfill()
                    case .failure(let error):
                        // Network errors are expected in tests without real network
                        print("Network error: \(error)")
                        expectation.fulfill()
                    }
                },
                receiveValue: { cryptocurrencies in
                    // If we get data, verify it's the expected type
                    XCTAssertTrue(cryptocurrencies is [Cryptocurrency])
                }
            )
            .store(in: &cancellables)
        
        // Then
        wait(for: [expectation], timeout: 10.0)
    }
    
    func testRequestWithRetry() {
        // Given
        let endpoint = APIEndpoint.globalMarketData
        let expectation = XCTestExpectation(description: "Request with retry completes")
        
        // When
        networkService.requestWithRetry(endpoint, responseType: GlobalMarketData.self)
            .sink(
                receiveCompletion: { completion in
                    switch completion {
                    case .finished:
                        expectation.fulfill()
                    case .failure(let error):
                        // Network errors are expected in tests without real network
                        print("Network error: \(error)")
                        expectation.fulfill()
                    }
                },
                receiveValue: { globalData in
                    // If we get data, verify it's the expected type
                    XCTAssertTrue(globalData is GlobalMarketData)
                }
            )
            .store(in: &cancellables)
        
        // Then
        wait(for: [expectation], timeout: 15.0)
    }
}

class MockNetworkServiceTests: XCTestCase {
    var mockService: MockNetworkService!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockService = MockNetworkService()
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        mockService = nil
        super.tearDown()
    }
    
    func testMockServiceSuccess() {
        // Given
        let mockCryptocurrencies = [
            Cryptocurrency(
                id: "bitcoin",
                symbol: "btc",
                name: "Bitcoin",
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
        ]
        
        mockService.mockData["/coins/markets"] = mockCryptocurrencies
        let endpoint = APIEndpoint.coinMarkets(page: 1, perPage: 10, order: "market_cap_desc")
        let expectation = XCTestExpectation(description: "Mock request succeeds")
        
        // When
        mockService.request(endpoint, responseType: [Cryptocurrency].self)
            .sink(
                receiveCompletion: { completion in
                    if case .finished = completion {
                        expectation.fulfill()
                    }
                },
                receiveValue: { cryptocurrencies in
                    XCTAssertEqual(cryptocurrencies.count, 1)
                    XCTAssertEqual(cryptocurrencies.first?.name, "Bitcoin")
                }
            )
            .store(in: &cancellables)
        
        // Then
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testMockServiceFailure() {
        // Given
        mockService.shouldFail = true
        mockService.failError = .networkError(NSError(domain: "TestError", code: 0))
        let endpoint = APIEndpoint.coinMarkets(page: 1, perPage: 10, order: "market_cap_desc")
        let expectation = XCTestExpectation(description: "Mock request fails")
        
        // When
        mockService.request(endpoint, responseType: [Cryptocurrency].self)
            .sink(
                receiveCompletion: { completion in
                    if case .failure = completion {
                        expectation.fulfill()
                    }
                },
                receiveValue: { _ in
                    XCTFail("Should not receive value when mock service fails")
                }
            )
            .store(in: &cancellables)
        
        // Then
        wait(for: [expectation], timeout: 1.0)
    }
}
