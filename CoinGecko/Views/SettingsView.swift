//
//  SettingsView.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @State private var showingAbout = false
    @State private var showingClearCacheAlert = false
    
    var body: some View {
        NavigationView {
            List {
                // Theme Section
                Section("Appearance") {
                    ForEach(AppTheme.allCases, id: \.self) { theme in
                        HStack {
                            Text(theme.displayName)
                            
                            Spacer()
                            
                            if themeManager.currentTheme == theme {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.primaryGreen)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            themeManager.currentTheme = theme
                        }
                    }
                }
                
                // Data Section
                Section("Data") {
                    Button("Clear Cache") {
                        showingClearCacheAlert = true
                    }
                    .foregroundColor(.red)
                    
                    Button("Refresh All Data") {
                        // This would trigger a refresh of all cached data
                        CacheManager.shared.clearCache()
                    }
                    .foregroundColor(.blue)
                }
                
                // About Section
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("API Provider")
                        Spacer()
                        Text("CoinGecko")
                            .foregroundColor(.gray)
                    }
                    
                    Button("About CoinGecko") {
                        showingAbout = true
                    }
                    .foregroundColor(.blue)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Clear Cache", isPresented: $showingClearCacheAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Clear", role: .destructive) {
                    CacheManager.shared.clearCache()
                }
            } message: {
                Text("This will clear all cached data and require an internet connection to reload.")
            }
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // App Icon and Name
                    VStack(spacing: 16) {
                        Image(systemName: "bitcoinsign.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.primaryGreen)
                        
                        Text("CoinGecko Portfolio")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Track your cryptocurrency investments with real-time data")
                            .font(.body)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Features
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Features")
                            .font(.headline)
                        
                        FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Real-time Prices", description: "Live cryptocurrency prices from CoinGecko API")
                        FeatureRow(icon: "briefcase.fill", title: "Portfolio Tracking", description: "Track your investments and calculate profit/loss")
                        FeatureRow(icon: "magnifyingglass", title: "Search & Filter", description: "Find cryptocurrencies quickly with advanced search")
                        FeatureRow(icon: "moon.fill", title: "Dark Mode", description: "Beautiful dark and light themes")
                        FeatureRow(icon: "arrow.clockwise", title: "Auto Refresh", description: "Automatic price updates every 30 seconds")
                    }
                    
                    // API Information
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Data Provider")
                            .font(.headline)
                        
                        HStack {
                            Image(systemName: "globe")
                                .foregroundColor(.primaryGreen)
                                .frame(width: 20)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("CoinGecko API")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                Text("World's largest independent crypto data aggregator")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                        }
                    }
                    
                    // Disclaimer
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Disclaimer")
                            .font(.headline)
                        
                        Text("This app is for informational purposes only. Cryptocurrency investments are subject to market risks. Please do your own research before making investment decisions.")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .padding()
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.primaryGreen)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(ThemeManager())
}
