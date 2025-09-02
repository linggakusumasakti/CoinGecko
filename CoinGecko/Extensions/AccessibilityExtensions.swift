//
//  AccessibilityExtensions.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI

// MARK: - Accessibility Extensions
extension View {
    func accessibilityLabel(_ label: String) -> some View {
        self.accessibilityLabel(Text(label))
    }
    
    func accessibilityHint(_ hint: String) -> some View {
        self.accessibilityHint(Text(hint))
    }
    
    func accessibilityValue(_ value: String) -> some View {
        self.accessibilityValue(Text(value))
    }
    
    func accessibilityHeading(_ level: AccessibilityHeadingLevel) -> some View {
        self.accessibilityAddTraits(.isHeader)
    }
    
    func accessibilityButton() -> some View {
        self.accessibilityAddTraits(.isButton)
    }
    
    func accessibilityImage() -> some View {
        self.accessibilityAddTraits(.isImage)
    }
}

// MARK: - Cryptocurrency Accessibility
extension Cryptocurrency {
    var accessibilityLabel: String {
        return "\(name), \(symbol.uppercased()), current price \(formattedPrice), \(formattedPriceChange) change in 24 hours"
    }
    
    var accessibilityValue: String {
        var value = "Price: \(formattedPrice)"
        if let rank = marketCapRank {
            value += ", Market cap rank: \(rank)"
        }
        return value
    }
}

// MARK: - Portfolio Item Accessibility
extension PortfolioItem {
    var accessibilityLabel: String {
        return "\(name), \(symbol.uppercased()), quantity \(String(format: "%.6f", quantity)), purchase price \(String(format: "%.2f", purchasePrice)) dollars"
    }
    
    var accessibilityValue: String {
        return "Current value: \(String(format: "%.2f", currentValue)) dollars, profit loss: \(String(format: "%.2f", profitLoss)) dollars, \(String(format: "%.2f", profitLossPercentage)) percent"
    }
}

// MARK: - Accessibility Views
struct AccessibleCryptocurrencyRow: View {
    let cryptocurrency: Cryptocurrency
    let onAddToPortfolio: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Coin Image
            AsyncImage(url: URL(string: cryptocurrency.image)) { image in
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
            .accessibilityImage()
            .accessibilityLabel("\(cryptocurrency.name) logo")
            
            // Coin Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(cryptocurrency.name)
                        .font(.headline)
                        .lineLimit(1)
                        .accessibilityHeading(.h3)
                    
                    Text(cryptocurrency.symbol.uppercased())
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(4)
                        .accessibilityLabel("Symbol \(cryptocurrency.symbol.uppercased())")
                    
                    Spacer()
                }
                
                if let rank = cryptocurrency.marketCapRank {
                    Text("Rank #\(rank)")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .accessibilityLabel("Market cap rank \(rank)")
                }
            }
            
            Spacer()
            
            // Price Info
            VStack(alignment: .trailing, spacing: 4) {
                Text(cryptocurrency.formattedPrice)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .accessibilityLabel("Current price \(cryptocurrency.formattedPrice)")
                
                HStack(spacing: 4) {
                    Image(systemName: cryptocurrency.priceChangeColor == "green" ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption)
                        .foregroundColor(cryptocurrency.priceChangeColor == "green" ? .green : .red)
                        .accessibilityHidden(true)
                    
                    Text(cryptocurrency.formattedPriceChange)
                        .font(.caption)
                        .foregroundColor(cryptocurrency.priceChangeColor == "green" ? .green : .red)
                        .accessibilityLabel("\(cryptocurrency.formattedPriceChange) change in 24 hours")
                }
            }
            
            // Add to Portfolio Button
            Button(action: onAddToPortfolio) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.primaryGreen)
                    .font(.title2)
            }
            .accessibilityButton()
            .accessibilityLabel("Add \(cryptocurrency.name) to portfolio")
            .accessibilityHint("Double tap to add this cryptocurrency to your portfolio")
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(cryptocurrency.accessibilityLabel)
        .accessibilityValue(cryptocurrency.accessibilityValue)
    }
}

struct AccessiblePortfolioItemCard: View {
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
                .accessibilityImage()
                .accessibilityLabel("\(item.name) logo")
                
                // Coin Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.headline)
                        .lineLimit(1)
                        .accessibilityHeading(.h3)
                    
                    Text(item.symbol.uppercased())
                        .font(.caption)
                        .foregroundColor(.gray)
                        .accessibilityLabel("Symbol \(item.symbol.uppercased())")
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
                    .accessibilityButton()
                    .accessibilityLabel("Edit \(item.name) holdings")
                    .accessibilityHint("Double tap to edit quantity and purchase price")
                    
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                    .accessibilityButton()
                    .accessibilityLabel("Delete \(item.name) from portfolio")
                    .accessibilityHint("Double tap to remove this cryptocurrency from your portfolio")
                }
            }
            
            // Holdings Info
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Quantity")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .accessibilityLabel("Quantity")
                    
                    Text("\(String(format: "%.6f", item.quantity))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .accessibilityLabel("\(String(format: "%.6f", item.quantity)) \(item.symbol.uppercased())")
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Text("Purchase Price")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .accessibilityLabel("Purchase price")
                    
                    Text("$\(String(format: "%.2f", item.purchasePrice))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .accessibilityLabel("\(String(format: "%.2f", item.purchasePrice)) dollars")
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Current Value")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .accessibilityLabel("Current value")
                    
                    Text("$\(String(format: "%.2f", item.currentValue))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .accessibilityLabel("\(String(format: "%.2f", item.currentValue)) dollars")
                }
            }
            
            // Profit/Loss
            HStack {
                Text("P&L")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .accessibilityLabel("Profit and loss")
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: item.profitLoss >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption)
                        .foregroundColor(item.profitLoss >= 0 ? .green : .red)
                        .accessibilityHidden(true)
                    
                    Text("$\(String(format: "%.2f", item.profitLoss))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(item.profitLoss >= 0 ? .green : .red)
                        .accessibilityLabel("\(String(format: "%.2f", item.profitLoss)) dollars")
                    
                    Text("(\(String(format: "%.2f", item.profitLossPercentage))%)")
                        .font(.caption)
                        .foregroundColor(item.profitLoss >= 0 ? .green : .red)
                        .accessibilityLabel("\(String(format: "%.2f", item.profitLossPercentage)) percent")
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(item.accessibilityLabel)
        .accessibilityValue(item.accessibilityValue)
        .sheet(isPresented: $showingEditSheet) {
            EditPortfolioItemView(
                item: item,
                onSave: onEdit
            )
        }
    }
}
