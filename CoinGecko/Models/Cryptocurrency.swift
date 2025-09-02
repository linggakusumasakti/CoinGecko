//
//  Cryptocurrency.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import Foundation

// MARK: - Cryptocurrency Models
struct Cryptocurrency: Codable, Identifiable {
    let id: String
    let symbol: String
    let name: String
    let image: String
    let currentPrice: Double?
    let marketCap: Double?
    let marketCapRank: Int?
    let fullyDilutedValuation: Double?
    let totalVolume: Double?
    let high24h: Double?
    let low24h: Double?
    let priceChange24h: Double?
    let priceChangePercentage24h: Double?
    let marketCapChange24h: Double?
    let marketCapChangePercentage24h: Double?
    let circulatingSupply: Double?
    let totalSupply: Double?
    let maxSupply: Double?
    let ath: Double?
    let athChangePercentage: Double?
    let athDate: String?
    let atl: Double?
    let atlChangePercentage: Double?
    let atlDate: String?
    let lastUpdated: String?
    let sparklineIn7d: SparklineIn7d?
    
    enum CodingKeys: String, CodingKey {
        case id, symbol, name, image
        case currentPrice = "current_price"
        case marketCap = "market_cap"
        case marketCapRank = "market_cap_rank"
        case fullyDilutedValuation = "fully_diluted_valuation"
        case totalVolume = "total_volume"
        case high24h = "high_24h"
        case low24h = "low_24h"
        case priceChange24h = "price_change_24h"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case marketCapChange24h = "market_cap_change_24h"
        case marketCapChangePercentage24h = "market_cap_change_percentage_24h"
        case circulatingSupply = "circulating_supply"
        case totalSupply = "total_supply"
        case maxSupply = "max_supply"
        case ath
        case athChangePercentage = "ath_change_percentage"
        case athDate = "ath_date"
        case atl
        case atlChangePercentage = "atl_change_percentage"
        case atlDate = "atl_date"
        case lastUpdated = "last_updated"
        case sparklineIn7d = "sparkline_in_7d"
    }
    
    var formattedPrice: String {
        guard let price = currentPrice else { return "N/A" }
        return String(format: "$%.2f", price)
    }
    
    var formattedPriceChange: String {
        guard let change = priceChangePercentage24h else { return "N/A" }
        let sign = change >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", change))%"
    }
    
    var priceChangeColor: String {
        guard let change = priceChangePercentage24h else { return "gray" }
        return change >= 0 ? "green" : "red"
    }
}

struct SparklineIn7d: Codable {
    let price: [Double]?
}

// MARK: - Portfolio Models
struct PortfolioItem: Codable, Identifiable {
    let id: String
    let cryptocurrencyId: String
    let symbol: String
    let name: String
    let image: String
    let quantity: Double
    let purchasePrice: Double
    let purchaseDate: Date
    
    var currentValue: Double {
        // This will be calculated based on current market price
        return quantity * purchasePrice
    }
    
    var profitLoss: Double {
        // This will be calculated based on current market price vs purchase price
        return 0.0
    }
    
    var profitLossPercentage: Double {
        // This will be calculated based on current market price vs purchase price
        return 0.0
    }
}

struct Portfolio: Codable {
    var items: [PortfolioItem] = []
    var totalValue: Double = 0.0
    var totalProfitLoss: Double = 0.0
    var totalProfitLossPercentage: Double = 0.0
    
    mutating func addItem(_ item: PortfolioItem) {
        items.append(item)
        updateTotals()
    }
    
    mutating func removeItem(withId id: String) {
        items.removeAll { $0.id == id }
        updateTotals()
    }
    
    mutating func updateTotals() {
        totalValue = items.reduce(0) { $0 + $1.currentValue }
        totalProfitLoss = items.reduce(0) { $0 + $1.profitLoss }
        totalProfitLossPercentage = totalValue > 0 ? (totalProfitLoss / totalValue) * 100 : 0
    }
}

// MARK: - API Response Models
struct CoinGeckoResponse: Codable {
    let data: [Cryptocurrency]
}

struct GlobalMarketData: Codable {
    let data: GlobalData
}

struct GlobalData: Codable {
    let totalMarketCap: [String: Double]?
    let totalVolume: [String: Double]?
    let marketCapPercentage: [String: Double]?
    let marketCapChangePercentage24hUsd: Double?
    let updatedAt: Int?
    
    enum CodingKeys: String, CodingKey {
        case totalMarketCap = "total_market_cap"
        case totalVolume = "total_volume"
        case marketCapPercentage = "market_cap_percentage"
        case marketCapChangePercentage24hUsd = "market_cap_change_percentage_24h_usd"
        case updatedAt = "updated_at"
    }
}

// MARK: - Search Models
struct SearchResult: Codable {
    let coins: [SearchCoin]
}

struct SearchCoin: Codable, Identifiable {
    let id: String
    let name: String
    let symbol: String
    let marketCapRank: Int?
    let thumb: String
    let large: String
    
    enum CodingKeys: String, CodingKey {
        case id, name, symbol, thumb, large
        case marketCapRank = "market_cap_rank"
    }
}
