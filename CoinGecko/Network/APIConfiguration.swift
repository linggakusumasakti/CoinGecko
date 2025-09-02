//
//  APIConfiguration.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import Foundation

// MARK: - API Configuration
struct APIConfiguration {
    static let baseURL = "https://api.coingecko.com/api/v3"
    static let apiKey = "CG-fvgki2yVGzjjxUqvaxP4G69b"
    
    // Rate limiting
    static let maxRetries = 3
    static let retryDelay: TimeInterval = 1.0
    static let requestTimeout: TimeInterval = 30.0
    
    // Cache settings
    static let cacheExpirationTime: TimeInterval = 300 // 5 minutes
}

// MARK: - API Endpoints
enum APIEndpoint {
    case coinsList
    case coinMarkets(page: Int, perPage: Int, order: String)
    case coinDetail(id: String)
    case globalMarketData
    case search(query: String)
    case coinPrice(ids: [String])
    
    var path: String {
        switch self {
        case .coinsList:
            return "/coins/list"
        case .coinMarkets:
            return "/coins/markets"
        case .coinDetail(let id):
            return "/coins/\(id)"
        case .globalMarketData:
            return "/global"
        case .search:
            return "/search"
        case .coinPrice:
            return "/simple/price"
        }
    }
    
    var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        
        switch self {
        case .coinsList:
            break
        case .coinMarkets(let page, let perPage, let order):
            items.append(URLQueryItem(name: "vs_currency", value: "usd"))
            items.append(URLQueryItem(name: "order", value: order))
            items.append(URLQueryItem(name: "per_page", value: String(perPage)))
            items.append(URLQueryItem(name: "page", value: String(page)))
            items.append(URLQueryItem(name: "sparkline", value: "true"))
            items.append(URLQueryItem(name: "price_change_percentage", value: "24h"))
        case .coinDetail:
            items.append(URLQueryItem(name: "localization", value: "false"))
            items.append(URLQueryItem(name: "tickers", value: "false"))
            items.append(URLQueryItem(name: "market_data", value: "true"))
            items.append(URLQueryItem(name: "community_data", value: "false"))
            items.append(URLQueryItem(name: "developer_data", value: "false"))
            items.append(URLQueryItem(name: "sparkline", value: "true"))
        case .globalMarketData:
            break
        case .search(let query):
            items.append(URLQueryItem(name: "query", value: query))
        case .coinPrice(let ids):
            items.append(URLQueryItem(name: "ids", value: ids.joined(separator: ",")))
            items.append(URLQueryItem(name: "vs_currencies", value: "usd"))
            items.append(URLQueryItem(name: "include_market_cap", value: "true"))
            items.append(URLQueryItem(name: "include_24hr_vol", value: "true"))
            items.append(URLQueryItem(name: "include_24hr_change", value: "true"))
        }
        
        // Add API key if available
        if !APIConfiguration.apiKey.isEmpty {
            items.append(URLQueryItem(name: "x_cg_demo_api_key", value: APIConfiguration.apiKey))
        }
        
        return items
    }
    
    var url: URL? {
        var components = URLComponents(string: APIConfiguration.baseURL + path)
        components?.queryItems = queryItems
        return components?.url
    }
}
