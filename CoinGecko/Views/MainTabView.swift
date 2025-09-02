//
//  MainTabView.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var portfolioRepository: PortfolioRepository
    
    var body: some View {
        TabView {
            CryptocurrencyListView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Coins")
                }
            
            PortfolioView()
                .tabItem {
                    Image(systemName: "briefcase.fill")
                    Text("Portfolio")
                }
            
            GlobalMarketView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Market")
                }
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
        }
        .accentColor(.primaryGreen)
    }
}
