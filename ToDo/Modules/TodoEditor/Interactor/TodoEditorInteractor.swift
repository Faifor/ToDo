//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import Foundation
import CoreData

final class TodoEditorInteractor: TodoEditorInteractorProtocol {
    private let stack = CoreDataStack.shared
    private let repo: TodoRepositoryProtocol = TodoRepository()
    
    func create(title: String, desc: String?) {
        let ctx = stack.viewContext
        ctx.performAndWait {
            do {
                _ = try repo.create(title: title, desc: desc, in: ctx)
            } catch {
                print("Create error: \(error)")
            }
        }
    }
    
    func update(objectID: NSManagedObjectID, title: String, desc: String?) {
        let ctx = stack.viewContext
        ctx.performAndWait {
            do {
                if let todo = try? ctx.existingObject(with: objectID) as? Todo {
                    try repo.update(todo, title: title, desc: desc, completed: todo.completed, in: ctx)
                }
            } catch {
                print("Update error: \(error)")
            }
        }
    }
}
