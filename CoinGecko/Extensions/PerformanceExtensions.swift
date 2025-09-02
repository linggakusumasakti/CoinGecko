//
//  PerformanceExtensions.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import SwiftUI
import Combine

// MARK: - Performance Optimizations
extension View {
    func optimizeForLargeLists() -> some View {
        self
            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            .listRowSeparator(.hidden)
    }
    
    func lazyLoading() -> some View {
        self
            .onAppear {
                // Trigger lazy loading when view appears
            }
    }
}

// MARK: - Image Caching
class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSString, UIImage>()
    private let fileManager = FileManager.default
    private let cacheDirectory: URL
    
    private init() {
        // Create cache directory
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        cacheDirectory = documentsPath.appendingPathComponent("ImageCache")
        
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        
        // Configure memory cache
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024 // 50MB
    }
    
    func image(for url: String) -> UIImage? {
        let key = NSString(string: url)
        
        // Check memory cache first
        if let image = cache.object(forKey: key) {
            return image
        }
        
        // Check disk cache
        let fileName = url.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "unknown"
        let fileURL = cacheDirectory.appendingPathComponent(fileName)
        
        if let data = try? Data(contentsOf: fileURL),
           let image = UIImage(data: data) {
            cache.setObject(image, forKey: key)
            return image
        }
        
        return nil
    }
    
    func setImage(_ image: UIImage, for url: String) {
        let key = NSString(string: url)
        cache.setObject(image, forKey: key)
        
        // Save to disk
        let fileName = url.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "unknown"
        let fileURL = cacheDirectory.appendingPathComponent(fileName)
        
        if let data = image.jpegData(compressionQuality: 0.8) {
            try? data.write(to: fileURL)
        }
    }
    
    func clearCache() {
        cache.removeAllObjects()
        try? fileManager.removeItem(at: cacheDirectory)
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
}

// MARK: - Optimized AsyncImage
struct OptimizedAsyncImage: View {
    let url: String
    let placeholder: Image
    let content: (Image) -> AnyView
    
    @State private var image: UIImage?
    @State private var isLoading = false
    
    init(
        url: String,
        placeholder: Image = Image(systemName: "photo"),
        @ViewBuilder content: @escaping (Image) -> AnyView
    ) {
        self.url = url
        self.placeholder = placeholder
        self.content = content
    }
    
    var body: some View {
        Group {
            if let image = image {
                content(Image(uiImage: image))
            } else if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                placeholder
                    .foregroundColor(.gray)
            }
        }
        .onAppear {
            loadImage()
        }
    }
    
    private func loadImage() {
        // Check cache first
        if let cachedImage = ImageCache.shared.image(for: url) {
            self.image = cachedImage
            return
        }
        
        isLoading = true
        
        guard let imageURL = URL(string: url) else {
            isLoading = false
            return
        }
        
        URLSession.shared.dataTask(with: imageURL) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let data = data, let downloadedImage = UIImage(data: data) {
                    ImageCache.shared.setImage(downloadedImage, for: url)
                    self.image = downloadedImage
                }
            }
        }.resume()
    }
}

// MARK: - Memory Management
class MemoryManager: ObservableObject {
    static let shared = MemoryManager()
    
    private var memoryWarningObserver: NSObjectProtocol?
    
    private init() {
        setupMemoryWarningObserver()
    }
    
    deinit {
        if let observer = memoryWarningObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    private func setupMemoryWarningObserver() {
        memoryWarningObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleMemoryWarning()
        }
    }
    
    private func handleMemoryWarning() {
        // Clear image cache
        ImageCache.shared.clearCache()
        
        // Clear other caches if needed
        CacheManager.shared.clearCache()
        
        print("Memory warning received - caches cleared")
    }
}

// MARK: - Lazy Loading Manager
class LazyLoadingManager: ObservableObject {
    @Published var loadedItems: Set<String> = []
    private let batchSize = 20
    
    func shouldLoadItem(at index: Int, totalCount: Int) -> Bool {
        return index < totalCount && index < loadedItems.count + batchSize
    }
    
    func markItemAsLoaded(_ id: String) {
        loadedItems.insert(id)
    }
    
    func reset() {
        loadedItems.removeAll()
    }
}

// MARK: - Background Task Manager
class BackgroundTaskManager {
    private var backgroundTaskID: UIBackgroundTaskIdentifier = .invalid
    
    func startBackgroundTask() {
        backgroundTaskID = UIApplication.shared.beginBackgroundTask(withName: "CoinGeckoRefresh") {
            self.endBackgroundTask()
        }
    }
    
    func endBackgroundTask() {
        if backgroundTaskID != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTaskID)
            backgroundTaskID = .invalid
        }
    }
}

// MARK: - Performance Monitoring
class PerformanceMonitor {
    static let shared = PerformanceMonitor()
    
    private var startTimes: [String: CFAbsoluteTime] = [:]
    
    private init() {}
    
    func startTiming(for operation: String) {
        startTimes[operation] = CFAbsoluteTimeGetCurrent()
    }
    
    func endTiming(for operation: String) -> TimeInterval {
        guard let startTime = startTimes[operation] else {
            return 0
        }
        
        let duration = CFAbsoluteTimeGetCurrent() - startTime
        startTimes.removeValue(forKey: operation)
        
        #if DEBUG
        print("⏱️ \(operation) took \(String(format: "%.3f", duration)) seconds")
        #endif
        
        return duration
    }
}

// MARK: - View Performance Extensions
extension View {
    func performanceMonitor(_ operation: String) -> some View {
        self
            .onAppear {
                PerformanceMonitor.shared.startTiming(for: operation)
            }
            .onDisappear {
                PerformanceMonitor.shared.endTiming(for: operation)
            }
    }
    
    func memoryOptimized() -> some View {
        self
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didReceiveMemoryWarningNotification)) { _ in
                // Handle memory warning if needed
            }
    }
}

// MARK: - Efficient List Performance
struct EfficientList<Item: Identifiable, Content: View>: View {
    let items: [Item]
    let content: (Item) -> Content
    let onLoadMore: (() -> Void)?
    
    @StateObject private var lazyLoadingManager = LazyLoadingManager()
    
    init(
        items: [Item],
        onLoadMore: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.items = items
        self.onLoadMore = onLoadMore
        self.content = content
    }
    
    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                content(item)
                    .onAppear {
                        if index == items.count - 1 {
                            onLoadMore?()
                        }
                    }
            }
        }
    }
}
