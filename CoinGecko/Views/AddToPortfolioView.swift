//
//  AddToPortfolioView.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI

struct AddToPortfolioView: View {
    let cryptocurrency: Cryptocurrency
    let onAdd: (Double, Double) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var quantity: String = ""
    @State private var purchasePrice: String = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Cryptocurrency Info
                VStack(spacing: 16) {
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
                    .frame(width: 60, height: 60)
                    .clipShape(Circle())
                    
                    VStack(spacing: 4) {
                        Text(cryptocurrency.name)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(cryptocurrency.symbol.uppercased())
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                    
                    if let currentPrice = cryptocurrency.currentPrice {
                        Text("Current Price: $\(String(format: "%.2f", currentPrice))")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Input Fields
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Quantity")
                            .font(.headline)
                        
                        TextField("Enter quantity", text: $quantity)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Purchase Price (USD)")
                            .font(.headline)
                        
                        TextField("Enter purchase price", text: $purchasePrice)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                    }
                }
                
                // Calculation Preview
                if let quantityValue = Double(quantity), let priceValue = Double(purchasePrice), quantityValue > 0, priceValue > 0 {
                    VStack(spacing: 8) {
                        Text("Investment Value")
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
                
                Spacer()
            }
            .padding()
            .navigationTitle("Add to Portfolio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addToPortfolio()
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
    }
    
    private var isValidInput: Bool {
        guard let quantityValue = Double(quantity),
              let priceValue = Double(purchasePrice) else {
            return false
        }
        return quantityValue > 0 && priceValue > 0
    }
    
    private func addToPortfolio() {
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
        
        onAdd(quantityValue, priceValue)
        dismiss()
    }
}

struct AddCryptocurrencyToPortfolioView: View {
    let onAdd: (Cryptocurrency, Double, Double) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CryptocurrencyListViewModel()
    @State private var searchText = ""
    @State private var selectedCryptocurrency: Cryptocurrency?
    @State private var quantity: String = ""
    @State private var purchasePrice: String = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                SearchBar(text: $searchText)
                    .padding()
                
                if let selected = selectedCryptocurrency {
                    // Selected Cryptocurrency Form
                    ScrollView {
                        VStack(spacing: 24) {
                            // Cryptocurrency Info
                            VStack(spacing: 16) {
                                AsyncImage(url: URL(string: selected.image)) { image in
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
                                    Text(selected.name)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                    
                                    Text(selected.symbol.uppercased())
                                        .font(.headline)
                                        .foregroundColor(.gray)
                                }
                                
                                if let currentPrice = selected.currentPrice {
                                    Text("Current Price: $\(String(format: "%.2f", currentPrice))")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            
                            // Input Fields
                            VStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Quantity")
                                        .font(.headline)
                                    
                                    TextField("Enter quantity", text: $quantity)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .keyboardType(.decimalPad)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Purchase Price (USD)")
                                        .font(.headline)
                                    
                                    TextField("Enter purchase price", text: $purchasePrice)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .keyboardType(.decimalPad)
                                }
                            }
                            
                            // Calculation Preview
                            if let quantityValue = Double(quantity), let priceValue = Double(purchasePrice), quantityValue > 0, priceValue > 0 {
                                VStack(spacing: 8) {
                                    Text("Investment Value")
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
                        }
                        .padding()
                    }
                } else {
                    // Cryptocurrency List
                    if viewModel.isLoading {
                        LoadingView()
                    } else {
                        List(viewModel.cryptocurrencies) { cryptocurrency in
                            CryptocurrencyRowView(cryptocurrency: cryptocurrency) {
                                selectedCryptocurrency = cryptocurrency
                            }
                        }
                    }
                }
            }
            .navigationTitle(selectedCryptocurrency == nil ? "Select Cryptocurrency" : "Add to Portfolio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                if selectedCryptocurrency != nil {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Back") {
                            selectedCryptocurrency = nil
                        }
                    }
                    
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Add") {
                            addToPortfolio()
                        }
                        .disabled(!isValidInput)
                    }
                }
            }
            .alert("Invalid Input", isPresented: $showingAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
        }
        .onChange(of: searchText) { newValue, _ in
            if newValue.isEmpty {
                viewModel.loadCryptocurrencies()
            } else {
                viewModel.searchCryptocurrencies(query: newValue)
            }
        }
        .onAppear {
            viewModel.loadCryptocurrencies()
        }
    }
    
    private var isValidInput: Bool {
        guard let quantityValue = Double(quantity),
              let priceValue = Double(purchasePrice) else {
            return false
        }
        return quantityValue > 0 && priceValue > 0
    }
    
    private func addToPortfolio() {
        guard let selected = selectedCryptocurrency,
              let quantityValue = Double(quantity),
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
        
        onAdd(selected, quantityValue, priceValue)
        dismiss()
    }
}

#Preview {
    AddToPortfolioView(
        cryptocurrency: Cryptocurrency(
            id: "bitcoin",
            symbol: "btc",
            name: "Bitcoin",
            image: "https://assets.coingecko.com/coins/images/1/large/bitcoin.png",
            currentPrice: 50000,
            marketCap: 1000000000000,
            marketCapRank: 1,
            fullyDilutedValuation: nil,
            totalVolume: nil,
            high24h: nil,
            low24h: nil,
            priceChange24h: nil,
            priceChangePercentage24h: nil,
            marketCapChange24h: nil,
            marketCapChangePercentage24h: nil,
            circulatingSupply: nil,
            totalSupply: nil,
            maxSupply: nil,
            ath: nil,
            athChangePercentage: nil,
            athDate: nil,
            atl: nil,
            atlChangePercentage: nil,
            atlDate: nil,
            lastUpdated: nil,
            sparklineIn7d: nil
        )
    ) { _, _ in }
}
