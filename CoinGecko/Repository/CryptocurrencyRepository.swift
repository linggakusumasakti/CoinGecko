//
//  CryptocurrencyRepository.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import Foundation
import Combine

// MARK: - Repository Protocol
protocol CryptocurrencyRepositoryProtocol {
    func fetchCoins(page: Int, perPage: Int) -> AnyPublisher<[Cryptocurrency], NetworkError>
    func fetchCoinDetail(id: String) -> AnyPublisher<Cryptocurrency, NetworkError>
    func fetchGlobalMarketData() -> AnyPublisher<GlobalMarketData, NetworkError>
    func searchCoins(query: String) -> AnyPublisher<SearchResult, NetworkError>
    func fetchCoinPrices(ids: [String]) -> AnyPublisher<[String: [String: Double]], NetworkError>
}

// MARK: - Repository Implementation
class CryptocurrencyRepository: CryptocurrencyRepositoryProtocol {
    private let networkService: NetworkServiceProtocol
    private let cache: CacheManager
    
    init(networkService: NetworkServiceProtocol = NetworkService(), cache: CacheManager = CacheManager.shared) {
        self.networkService = networkService
        self.cache = cache
    }
    
    func fetchCoins(page: Int, perPage: Int) -> AnyPublisher<[Cryptocurrency], NetworkError> {
        let endpoint = APIEndpoint.coinMarkets(page: page, perPage: perPage, order: "market_cap_desc")
        let cacheKey = "coins_\(page)_\(perPage)"
        
        // Check cache first
        if let cachedData = cache.getCachedData(for: cacheKey, type: [Cryptocurrency].self) {
            return Just(cachedData)
                .setFailureType(to: NetworkError.self)
                .eraseToAnyPublisher()
        }
        
        return networkService.requestWithRetry(endpoint, responseType: [Cryptocurrency].self)
            .handleEvents(receiveOutput: { [weak self] coins in
                self?.cache.setCachedData(coins, for: cacheKey)
            })
            .eraseToAnyPublisher()
    }
    
    func fetchCoinDetail(id: String) -> AnyPublisher<Cryptocurrency, NetworkError> {
        let endpoint = APIEndpoint.coinDetail(id: id)
        let cacheKey = "coin_detail_\(id)"
        
        // Check cache first
        if let cachedData = cache.getCachedData(for: cacheKey, type: Cryptocurrency.self) {
            return Just(cachedData)
                .setFailureType(to: NetworkError.self)
                .eraseToAnyPublisher()
        }
        
        return networkService.requestWithRetry(endpoint, responseType: Cryptocurrency.self)
            .handleEvents(receiveOutput: { [weak self] coin in
                self?.cache.setCachedData(coin, for: cacheKey)
            })
            .eraseToAnyPublisher()
    }
    
    func fetchGlobalMarketData() -> AnyPublisher<GlobalMarketData, NetworkError> {
        let endpoint = APIEndpoint.globalMarketData
        let cacheKey = "global_market_data"
        
        // Check cache first
        if let cachedData = cache.getCachedData(for: cacheKey, type: GlobalMarketData.self) {
            return Just(cachedData)
                .setFailureType(to: NetworkError.self)
                .eraseToAnyPublisher()
        }
        
        return networkService.requestWithRetry(endpoint, responseType: GlobalMarketData.self)
            .handleEvents(receiveOutput: { [weak self] data in
                self?.cache.setCachedData(data, for: cacheKey)
            })
            .eraseToAnyPublisher()
    }
    
    func searchCoins(query: String) -> AnyPublisher<SearchResult, NetworkError> {
        let endpoint = APIEndpoint.search(query: query)
        let cacheKey = "search_\(query)"
        
        // Check cache first
        if let cachedData = cache.getCachedData(for: cacheKey, type: SearchResult.self) {
            return Just(cachedData)
                .setFailureType(to: NetworkError.self)
                .eraseToAnyPublisher()
        }
        
        return networkService.requestWithRetry(endpoint, responseType: SearchResult.self)
            .handleEvents(receiveOutput: { [weak self] result in
                self?.cache.setCachedData(result, for: cacheKey)
            })
            .eraseToAnyPublisher()
    }
    
    func fetchCoinPrices(ids: [String]) -> AnyPublisher<[String: [String: Double]], NetworkError> {
        let endpoint = APIEndpoint.coinPrice(ids: ids)
        let cacheKey = "coin_prices_\(ids.joined(separator: "_"))"
        
        // Check cache first
        if let cachedData = cache.getCachedData(for: cacheKey, type: [String: [String: Double]].self) {
            return Just(cachedData)
                .setFailureType(to: NetworkError.self)
                .eraseToAnyPublisher()
        }
        
        return networkService.requestWithRetry(endpoint, responseType: [String: [String: Double]].self)
            .handleEvents(receiveOutput: { [weak self] prices in
                self?.cache.setCachedData(prices, for: cacheKey)
            })
            .eraseToAnyPublisher()
    }
}

// MARK: - Cache Manager
class CacheManager {
    static let shared = CacheManager()
    private let cache = NSCache<NSString, NSData>()
    private let fileManager = FileManager.default
    private let cacheDirectory: URL
    
    private init() {
        // Create cache directory
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        cacheDirectory = documentsPath.appendingPathComponent("CoinGeckoCache")
        
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        
        // Configure memory cache
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024 // 50MB
    }
    
    func setCachedData<T: Codable>(_ data: T, for key: String) {
        do {
            let encodedData = try JSONEncoder().encode(data)
            let nsData = NSData(data: encodedData)
            cache.setObject(nsData, forKey: NSString(string: key))
            
            // Also save to disk
            let fileURL = cacheDirectory.appendingPathComponent("\(key).json")
            try encodedData.write(to: fileURL)
        } catch {
            print("Failed to cache data for key: \(key), error: \(error)")
        }
    }
    
    func getCachedData<T: Codable>(for key: String, type: T.Type) -> T? {
        // Try memory cache first
        if let nsData = cache.object(forKey: NSString(string: key)) {
            let data = Data(referencing: nsData)
            return try? JSONDecoder().decode(type, from: data)
        }
        
        // Try disk cache
        let fileURL = cacheDirectory.appendingPathComponent("\(key).json")
        if let data = try? Data(contentsOf: fileURL) {
            if let decodedData = try? JSONDecoder().decode(type, from: data) {
                // Restore to memory cache
                let nsData = NSData(data: data)
                cache.setObject(nsData, forKey: NSString(string: key))
                return decodedData
            }
        }
        
        return nil
    }
    
    func clearCache() {
        cache.removeAllObjects()
        try? fileManager.removeItem(at: cacheDirectory)
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
}
