//
//  PortfolioView.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI

struct PortfolioView: View {
    @StateObject private var viewModel = PortfolioViewModel()
    @State private var showingAddCoinSheet = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if viewModel.portfolio.items.isEmpty {
                    EmptyPortfolioView {
                        showingAddCoinSheet = true
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            // Portfolio Summary
                            PortfolioSummaryCard(portfolio: viewModel.portfolio)
                                .padding(.horizontal)
                            
                            // Portfolio Items
                            ForEach(viewModel.portfolio.items) { item in
                                PortfolioItemCard(
                                    item: item,
                                    onEdit: { newQuantity, newPrice in
                                        viewModel.updateCryptocurrencyInPortfolio(item, newQuantity: newQuantity, newPurchasePrice: newPrice)
                                    },
                                    onDelete: {
                                        viewModel.removeCryptocurrencyFromPortfolio(item)
                                    }
                                )
                                .padding(.horizontal)
                            }
                        }
                        .padding(.vertical)
                    }
                    .refreshable {
                        viewModel.refreshPortfolio()
                    }
                }
            }
            .navigationTitle("Portfolio")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddCoinSheet = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddCoinSheet) {
                AddCryptocurrencyToPortfolioView { cryptocurrency, quantity, purchasePrice in
                    viewModel.addCryptocurrencyToPortfolio(cryptocurrency, quantity: quantity, purchasePrice: purchasePrice)
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            viewModel.loadPortfolio()
        }
    }
}

struct PortfolioSummaryCard: View {
    let portfolio: Portfolio
    
    var body: some View {
        VStack(spacing: 16) {
            // Total Value
            VStack(spacing: 8) {
                Text("Total Portfolio Value")
                    .font(.headline)
                    .foregroundColor(.gray)
                
                Text("$\(String(format: "%.2f", portfolio.totalValue))")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            
            // Profit/Loss
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("Total P&L")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("$\(String(format: "%.2f", portfolio.totalProfitLoss))")
                        .font(.headline)
                        .foregroundColor(portfolio.totalProfitLoss >= 0 ? .green : .red)
                }
                
                VStack(spacing: 4) {
                    Text("P&L %")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("\(String(format: "%.2f", portfolio.totalProfitLossPercentage))%")
                        .font(.headline)
                        .foregroundColor(portfolio.totalProfitLossPercentage >= 0 ? .green : .red)
                }
            }
            
            // Portfolio Stats
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("Assets")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("\(portfolio.items.count)")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                VStack(spacing: 4) {
                    Text("Avg. Return")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("\(String(format: "%.1f", portfolio.totalProfitLossPercentage))%")
                        .font(.headline)
                        .foregroundColor(portfolio.totalProfitLossPercentage >= 0 ? .green : .red)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

struct PortfolioItemCard: View {
    let item: PortfolioItem
    let onEdit: (Double, Double) -> Void
    let onDelete: () -> Void
    
    @State private var showingEditSheet = false
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                // Coin Image
                AsyncImage(url: URL(string: item.image)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "bitcoinsign.circle")
                                .foregroundColor(.gray)
                        )
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
                
                // Coin Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Text(item.symbol.uppercased())
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Actions
                HStack(spacing: 12) {
                    Button(action: {
                        showingEditSheet = true
                    }) {
                        Image(systemName: "pencil")
                            .foregroundColor(.blue)
                    }
                    
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                }
            }
            
            // Holdings Info
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Quantity")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("\(String(format: "%.6f", item.quantity))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Text("Purchase Price")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("$\(String(format: "%.2f", item.purchasePrice))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Current Value")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("$\(String(format: "%.2f", item.currentValue))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }
            
            // Profit/Loss
            HStack {
                Text("P&L")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: item.profitLoss >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption)
                        .foregroundColor(item.profitLoss >= 0 ? .green : .red)
                    
                    Text("$\(String(format: "%.2f", item.profitLoss))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(item.profitLoss >= 0 ? .green : .red)
                    
                    Text("(\(String(format: "%.2f", item.profitLossPercentage))%)")
                        .font(.caption)
                        .foregroundColor(item.profitLoss >= 0 ? .green : .red)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        .sheet(isPresented: $showingEditSheet) {
            EditPortfolioItemView(
                item: item,
                onSave: onEdit
            )
        }
    }
}

struct EmptyPortfolioView: View {
    let onAddCoin: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "briefcase")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text("Your Portfolio is Empty")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Start building your cryptocurrency portfolio by adding your first coin.")
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button("Add Your First Coin", action: onAddCoin)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    PortfolioView()
}
