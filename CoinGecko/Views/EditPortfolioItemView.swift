//
//  EditPortfolioItemView.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI

struct EditPortfolioItemView: View {
    let item: PortfolioItem
    let onSave: (Double, Double) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var quantity: String = ""
    @State private var purchasePrice: String = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Cryptocurrency Info
                    VStack(spacing: 16) {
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
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                        
                        VStack(spacing: 4) {
                            Text(item.name)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(item.symbol.uppercased())
                                .font(.headline)
                                .foregroundColor(.gray)
                        }
                        
                        Text("Added: \(formatDate(item.purchaseDate))")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Current Holdings
                    VStack(spacing: 12) {
                        Text("Current Holdings")
                            .font(.headline)
                        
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
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Purchase Price")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                Text("$\(String(format: "%.2f", item.purchasePrice))")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Edit Fields
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("New Quantity")
                                .font(.headline)
                            
                            TextField("Enter new quantity", text: $quantity)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.decimalPad)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("New Purchase Price (USD)")
                                .font(.headline)
                            
                            TextField("Enter new purchase price", text: $purchasePrice)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.decimalPad)
                        }
                    }
                    
                    // Calculation Preview
                    if let quantityValue = Double(quantity), let priceValue = Double(purchasePrice), quantityValue > 0, priceValue > 0 {
                        VStack(spacing: 8) {
                            Text("New Investment Value")
                                .font(.headline)
                            
                            Text("$\(String(format: "%.2f", quantityValue * priceValue))")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.primaryGreen)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    
                    // Changes Summary
                    if let quantityValue = Double(quantity), let priceValue = Double(purchasePrice), quantityValue > 0, priceValue > 0 {
                        VStack(spacing: 8) {
                            Text("Changes")
                                .font(.headline)
                            
                            VStack(spacing: 4) {
                                HStack {
                                    Text("Quantity:")
                                    Spacer()
                                    Text("\(String(format: "%.6f", item.quantity)) → \(String(format: "%.6f", quantityValue))")
                                        .fontWeight(.medium)
                                }
                                
                                HStack {
                                    Text("Price:")
                                    Spacer()
                                    Text("$\(String(format: "%.2f", item.purchasePrice)) → $\(String(format: "%.2f", priceValue))")
                                        .fontWeight(.medium)
                                }
                                
                                HStack {
                                    Text("Value:")
                                    Spacer()
                                    Text("$\(String(format: "%.2f", item.quantity * item.purchasePrice)) → $\(String(format: "%.2f", quantityValue * priceValue))")
                                        .fontWeight(.medium)
                                }
                            }
                            .font(.subheadline)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
                .padding()
            }
            .navigationTitle("Edit Holdings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!isValidInput)
                }
            }
            .alert("Invalid Input", isPresented: $showingAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
        }
        .onAppear {
            quantity = String(item.quantity)
            purchasePrice = String(item.purchasePrice)
        }
    }
    
    private var isValidInput: Bool {
        guard let quantityValue = Double(quantity),
              let priceValue = Double(purchasePrice) else {
            return false
        }
        return quantityValue > 0 && priceValue > 0
    }
    
    private func saveChanges() {
        guard let quantityValue = Double(quantity),
              let priceValue = Double(purchasePrice) else {
            alertMessage = "Please enter valid numbers for quantity and price."
            showingAlert = true
            return
        }
        
        if quantityValue <= 0 {
            alertMessage = "Quantity must be greater than 0."
            showingAlert = true
            return
        }
        
        if priceValue <= 0 {
            alertMessage = "Purchase price must be greater than 0."
            showingAlert = true
            return
        }
        
        onSave(quantityValue, priceValue)
        dismiss()
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

#Preview {
    EditPortfolioItemView(
        item: PortfolioItem(
            id: "1",
            cryptocurrencyId: "bitcoin",
            symbol: "btc",
            name: "Bitcoin",
            image: "https://assets.coingecko.com/coins/images/1/large/bitcoin.png",
            quantity: 0.5,
            purchasePrice: 45000,
            purchaseDate: Date()
        )
    ) { _, _ in }
}
