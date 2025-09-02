//
//  CoinGeckoApp.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI

@main
struct CoinGeckoApp: App {
    @StateObject private var themeManager = ThemeManager()
    @StateObject private var portfolioRepository = PortfolioRepository()
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(themeManager)
                .environmentObject(portfolioRepository)
                .preferredColorScheme(themeManager.currentTheme.colorScheme)
        }
    }
}
