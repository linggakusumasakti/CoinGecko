//
//  CoreDataManager.swift
//  CoinGecko
//
//  Created by Lingga Kusuma Sakti on 02/09/25.
//

import Foundation
import CoreData
import Combine

// MARK: - Core Data Manager
class CoreDataManager: ObservableObject {
    static let shared = CoreDataManager()
    
    private init() {}
    
    // MARK: - Core Data Stack
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(
            name: "CoinGeckoDataModel",
            managedObjectModel: CoreDataManager.makeModel()
        )
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Core Data error: \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()
    
    var viewContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }

    // MARK: - Programmatic Model
    private static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        // Entity: PortfolioItemEntity
        let entity = NSEntityDescription()
        entity.name = "PortfolioItemEntity"
        entity.managedObjectClassName = "NSManagedObject"

        func makeAttribute(_ name: String, _ type: NSAttributeType, optional: Bool = false) -> NSAttributeDescription {
            let attr = NSAttributeDescription()
            attr.name = name
            attr.attributeType = type
            attr.isOptional = optional
            return attr
        }

        let id = makeAttribute("id", .stringAttributeType)
        let cryptocurrencyId = makeAttribute("cryptocurrencyId", .stringAttributeType)
        let symbol = makeAttribute("symbol", .stringAttributeType)
        let name = makeAttribute("name", .stringAttributeType)
        let image = makeAttribute("image", .stringAttributeType)
        let quantity = makeAttribute("quantity", .doubleAttributeType)
        let purchasePrice = makeAttribute("purchasePrice", .doubleAttributeType)
        let purchaseDate = makeAttribute("purchaseDate", .dateAttributeType)

        entity.properties = [id, cryptocurrencyId, symbol, name, image, quantity, purchasePrice, purchaseDate]

        model.entities = [entity]
        return model
    }
    
    // MARK: - Save Context
    func save() {
        let context = persistentContainer.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Core Data save error: \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    // MARK: - Portfolio Operations
    func savePortfolioItem(_ item: PortfolioItem) {
        let context = viewContext
        let entity = NSEntityDescription.entity(forEntityName: "PortfolioItemEntity", in: context)!
        let managedObject = NSManagedObject(entity: entity, insertInto: context)
        
        managedObject.setValue(item.id, forKey: "id")
        managedObject.setValue(item.cryptocurrencyId, forKey: "cryptocurrencyId")
        managedObject.setValue(item.symbol, forKey: "symbol")
        managedObject.setValue(item.name, forKey: "name")
        managedObject.setValue(item.image, forKey: "image")
        managedObject.setValue(item.quantity, forKey: "quantity")
        managedObject.setValue(item.purchasePrice, forKey: "purchasePrice")
        managedObject.setValue(item.purchaseDate, forKey: "purchaseDate")
        
        save()
    }
    
    func fetchPortfolioItems() -> [PortfolioItem] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PortfolioItemEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "purchaseDate", ascending: false)]
        
        do {
            let entities = try viewContext.fetch(request)
            return entities.map { entity in
                PortfolioItem(
                    id: entity.value(forKey: "id") as? String ?? "",
                    cryptocurrencyId: entity.value(forKey: "cryptocurrencyId") as? String ?? "",
                    symbol: entity.value(forKey: "symbol") as? String ?? "",
                    name: entity.value(forKey: "name") as? String ?? "",
                    image: entity.value(forKey: "image") as? String ?? "",
                    quantity: entity.value(forKey: "quantity") as? Double ?? 0.0,
                    purchasePrice: entity.value(forKey: "purchasePrice") as? Double ?? 0.0,
                    purchaseDate: entity.value(forKey: "purchaseDate") as? Date ?? Date()
                )
            }
        } catch {
            print("Failed to fetch portfolio items: \(error)")
            return []
        }
    }
    
    func deletePortfolioItem(withId id: String) {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PortfolioItemEntity")
        request.predicate = NSPredicate(format: "id == %@", id)
        
        do {
            let entities = try viewContext.fetch(request)
            for entity in entities {
                viewContext.delete(entity)
            }
            save()
        } catch {
            print("Failed to delete portfolio item: \(error)")
        }
    }
    
    func updatePortfolioItem(_ item: PortfolioItem) {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PortfolioItemEntity")
        request.predicate = NSPredicate(format: "id == %@", item.id)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                entity.setValue(item.quantity, forKey: "quantity")
                entity.setValue(item.purchasePrice, forKey: "purchasePrice")
                save()
            }
        } catch {
            print("Failed to update portfolio item: \(error)")
        }
    }
    
    // MARK: - Background Context
    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        persistentContainer.performBackgroundTask(block)
    }
}

// MARK: - Portfolio Repository
class PortfolioRepository: ObservableObject {
    @Published var portfolio: Portfolio = Portfolio()
    private let coreDataManager = CoreDataManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadPortfolio()
    }
    
    func loadPortfolio() {
        let items = coreDataManager.fetchPortfolioItems()
        portfolio.items = items
        portfolio.updateTotals()
    }
    
    func addPortfolioItem(_ item: PortfolioItem) {
        coreDataManager.savePortfolioItem(item)
        portfolio.addItem(item)
    }
    
    func removePortfolioItem(withId id: String) {
        coreDataManager.deletePortfolioItem(withId: id)
        portfolio.removeItem(withId: id)
    }
    
    func updatePortfolioItem(_ item: PortfolioItem) {
        coreDataManager.updatePortfolioItem(item)
        loadPortfolio() // Reload to get updated data
    }
    
    func updatePortfolioWithCurrentPrices(_ prices: [String: Double]) {
        for i in 0..<portfolio.items.count {
            let item = portfolio.items[i]
            if let currentPrice = prices[item.cryptocurrencyId] {
                // Update current value calculation
                let updatedItem = PortfolioItem(
                    id: item.id,
                    cryptocurrencyId: item.cryptocurrencyId,
                    symbol: item.symbol,
                    name: item.name,
                    image: item.image,
                    quantity: item.quantity,
                    purchasePrice: item.purchasePrice,
                    purchaseDate: item.purchaseDate
                )
                portfolio.items[i] = updatedItem
            }
        }
        portfolio.updateTotals()
    }
}
