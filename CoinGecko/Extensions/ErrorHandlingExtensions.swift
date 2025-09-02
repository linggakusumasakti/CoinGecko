//
//  ErrorHandlingExtensions.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI
import Combine

// MARK: - Error Handling Extensions
extension View {
    func handleError<T: Error>(_ error: T?, retryAction: @escaping () -> Void) -> some View {
        self.overlay(
            Group {
                if let error = error {
                    ErrorOverlayView(error: error, retryAction: retryAction)
                }
            }
        )
    }
    
    func withErrorHandling<T: Error>(
        _ error: T?,
        retryAction: @escaping () -> Void,
        dismissAction: @escaping () -> Void = {}
    ) -> some View {
        self.alert("Error", isPresented: .constant(error != nil)) {
            Button("Retry") {
                retryAction()
            }
            Button("Dismiss") {
                dismissAction()
            }
        } message: {
            Text(error?.localizedDescription ?? "An unknown error occurred")
        }
    }
}

// MARK: - Error Overlay View
struct ErrorOverlayView: View {
    let error: Error
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Something went wrong")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(error.localizedDescription)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            HStack(spacing: 16) {
                Button("Retry") {
                    retryAction()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Dismiss") {
                    // Dismiss action would be handled by parent view
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .padding()
    }
}

// MARK: - Network Error Extensions
extension NetworkError {
    var isRetryable: Bool {
        switch self {
        case .networkError, .timeout, .serverError:
            return true
        case .invalidURL, .noData, .decodingError, .rateLimited:
            return false
        }
    }
    
    var retryDelay: TimeInterval {
        switch self {
        case .rateLimited:
            return 60.0 // Wait 1 minute for rate limit
        case .timeout:
            return 5.0 // Wait 5 seconds for timeout
        case .serverError:
            return 2.0 // Wait 2 seconds for server errors
        default:
            return 1.0 // Default 1 second delay
        }
    }
    
    var userFriendlyMessage: String {
        switch self {
        case .invalidURL:
            return "The request URL is invalid. Please try again."
        case .noData:
            return "No data was received from the server. Please check your connection and try again."
        case .decodingError:
            return "The data received was in an unexpected format. Please try again later."
        case .networkError:
            return "Network connection error. Please check your internet connection and try again."
        case .serverError(let code):
            return "Server error (\(code)). Please try again later."
        case .rateLimited:
            return "Too many requests. Please wait a moment before trying again."
        case .timeout:
            return "Request timed out. Please check your connection and try again."
        }
    }
}

// MARK: - Retry Mechanism
class RetryManager {
    private var retryCounts: [String: Int] = [:]
    private let maxRetries = 3
    
    func shouldRetry(for key: String, error: NetworkError) -> Bool {
        let currentCount = retryCounts[key] ?? 0
        return currentCount < maxRetries && error.isRetryable
    }
    
    func incrementRetryCount(for key: String) {
        retryCounts[key, default: 0] += 1
    }
    
    func resetRetryCount(for key: String) {
        retryCounts[key] = 0
    }
    
    func getRetryDelay(for key: String, error: NetworkError) -> TimeInterval {
        let currentCount = retryCounts[key] ?? 0
        return error.retryDelay * Double(currentCount + 1) // Exponential backoff
    }
}

// MARK: - Publisher Extensions
extension Publisher {
    func retryWithBackoff<T: Error>(
        maxRetries: Int = 3,
        delay: TimeInterval = 1.0,
        errorType: T.Type
    ) -> AnyPublisher<Output, Failure> where Failure == T {
        return self.catch { error -> AnyPublisher<Output, Failure> in
            if let networkError = error as? NetworkError,
               networkError.isRetryable {
                return Just(())
                    .delay(for: .seconds(networkError.retryDelay), scheduler: DispatchQueue.main)
                    .flatMap { _ in
                        self.retryWithBackoff(maxRetries: maxRetries - 1, delay: delay * 2, errorType: errorType)
                    }
                    .eraseToAnyPublisher()
            } else {
                return Fail(error: error)
                    .eraseToAnyPublisher()
            }
        }
        .eraseToAnyPublisher()
    }
}

// MARK: - Loading State Management
@MainActor
class LoadingStateManager: ObservableObject {
    @Published var isLoading = false
    @Published var error: Error?
    @Published var retryCount = 0
    
    private let maxRetries = 3
    
    func startLoading() {
        isLoading = true
        error = nil
    }
    
    func stopLoading() {
        isLoading = false
    }
    
    func setError(_ error: Error) {
        self.error = error
        isLoading = false
    }
    
    func clearError() {
        error = nil
        retryCount = 0
    }
    
    func canRetry() -> Bool {
        return retryCount < maxRetries
    }
    
    func incrementRetryCount() {
        retryCount += 1
    }
    
    func resetRetryCount() {
        retryCount = 0
    }
}

// MARK: - Error Toast
struct ErrorToast: View {
    let message: String
    let onDismiss: () -> Void
    
    @State private var isVisible = false
    
    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.white)
            
            Text(message)
                .foregroundColor(.white)
                .font(.subheadline)
            
            Spacer()
            
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .foregroundColor(.white)
            }
        }
        .padding()
        .background(Color.red)
        .cornerRadius(8)
        .padding(.horizontal)
        .offset(y: isVisible ? 0 : -100)
        .animation(.spring(), value: isVisible)
        .onAppear {
            isVisible = true
        }
        .onDisappear {
            isVisible = false
        }
    }
}
