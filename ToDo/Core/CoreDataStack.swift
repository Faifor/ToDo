//
//  CoreDataStack.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import CoreData

final class CoreDataStack {
    static let shared = CoreDataStack()

    let persistentContainer: NSPersistentContainer
    var viewContext: NSManagedObjectContext { persistentContainer.viewContext }

    init(
        inMemory: Bool = false,
        modelBundle: Bundle = Bundle(for: Todo.self),
        modelName: String = "ToDo",
        configurationName: String? = nil
    ) {
        guard let model = NSManagedObjectModel.mergedModel(from: [modelBundle]) else {
            fatalError("Failed to load NSManagedObjectModel from bundle: \(modelBundle)")
        }

        persistentContainer = NSPersistentContainer(name: modelName, managedObjectModel: model)

        let description: NSPersistentStoreDescription
        if inMemory {
            description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
        } else {
            description = persistentContainer.persistentStoreDescriptions.first ?? NSPersistentStoreDescription()
        }

        if let explicitConfig = configurationName {
            if model.configurations.contains(explicitConfig) {
                description.configuration = explicitConfig
            } else {
                assertionFailure("Requested Core Data configuration '\(explicitConfig)' does not exist in the model.")
            }
        } else {
            description.configuration = nil
        }

        persistentContainer.persistentStoreDescriptions = [description]

        persistentContainer.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved Core Data error: \(error), \(error.userInfo)")
            }
        }

        viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        viewContext.automaticallyMergesChangesFromParent = true
    }

    func newBackgroundContext() -> NSManagedObjectContext {
        let ctx = persistentContainer.newBackgroundContext()
        ctx.mergePolicy = NSMergeByPropertyStoreTrumpMergePolicy
        return ctx
    }
}
