//
//  GlobalMarketView.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI

struct GlobalMarketView: View {
    @StateObject private var viewModel = GlobalMarketViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    if viewModel.isLoading && viewModel.globalData == nil {
                        LoadingView()
                    } else if let errorMessage = viewModel.errorMessage {
                        ErrorView(message: errorMessage) {
                            viewModel.retry()
                        }
                    } else if let globalData = viewModel.globalData {
                        // Market Overview Card
                        MarketOverviewCard(globalData: globalData, viewModel: viewModel)
                            .padding(.horizontal)
                        
                        // Market Stats Cards
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            MarketStatCard(
                                title: "Total Market Cap",
                                value: viewModel.formattedTotalMarketCap,
                                subtitle: "24h: \(viewModel.formattedMarketCapChange)",
                                color: viewModel.marketCapChangeColor
                            )
                            
                            MarketStatCard(
                                title: "Total Volume",
                                value: viewModel.formattedTotalVolume,
                                subtitle: "24h trading volume",
                                color: .blue
                            )
                            
                            MarketStatCard(
                                title: "Bitcoin Dominance",
                                value: viewModel.bitcoinDominance,
                                subtitle: "Market share",
                                color: .orange
                            )
                            
                            MarketStatCard(
                                title: "Ethereum Dominance",
                                value: viewModel.ethereumDominance,
                                subtitle: "Market share",
                                color: .blue
                            )
                        }
                        .padding(.horizontal)
                        
                        // Market Trends
                        MarketTrendsView(globalData: globalData)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Global Market")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                viewModel.refreshGlobalMarketData()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            viewModel.loadGlobalMarketData()
        }
    }
}

struct MarketOverviewCard: View {
    let globalData: GlobalData
    let viewModel: GlobalMarketViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Global Market Overview")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("Last updated: \(formatDate(globalData.updatedAt))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                if viewModel.isRefreshing {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Market Cap")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text(viewModel.formattedTotalMarketCap)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("24h Change")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    HStack(spacing: 4) {
                        Image(systemName: (globalData.marketCapChangePercentage24hUsd ?? 0) >= 0 ? "arrow.up.right" : "arrow.down.right")
                            .font(.caption)
                            .foregroundColor(viewModel.marketCapChangeColor)
                        
                        Text(viewModel.formattedMarketCapChange)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(viewModel.marketCapChangeColor)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    private func formatDate(_ timestamp: Int?) -> String {
        guard let ts = timestamp else { return "N/A" }
        let date = Date(timeIntervalSince1970: TimeInterval(ts) / 1000)
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct MarketStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
                .lineLimit(1)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(color)
                .lineLimit(1)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.gray)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct MarketTrendsView: View {
    let globalData: GlobalData
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Market Trends")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 8) {
                TrendRow(
                    title: "Bitcoin",
                    dominance: globalData.marketCapPercentage?["btc"] ?? 0,
                    color: .orange
                )
                
                TrendRow(
                    title: "Ethereum",
                    dominance: globalData.marketCapPercentage?["eth"] ?? 0,
                    color: .blue
                )
                
                TrendRow(
                    title: "Others",
                    dominance: 100 - (globalData.marketCapPercentage?["btc"] ?? 0) - (globalData.marketCapPercentage?["eth"] ?? 0),
                    color: .gray
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct TrendRow: View {
    let title: String
    let dominance: Double
    let color: Color
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text("\(String(format: "%.1f", dominance))%")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
        .padding(.vertical, 4)
        .overlay(
            Rectangle()
                .fill(color.opacity(0.3))
                .frame(width: CGFloat(dominance) * 2, height: 4)
                .cornerRadius(2),
            alignment: .bottomLeading
        )
    }
}

#Preview {
    GlobalMarketView()
}
