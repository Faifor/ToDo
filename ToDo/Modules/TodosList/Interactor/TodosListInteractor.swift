//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import Foundation
import CoreData

final class TodosListInteractor: TodosListInteractorProtocol {
    private let api = APIClient()
    private let stack = CoreDataStack.shared
    private let repo: TodoRepositoryProtocol = TodoRepository()
    
    func initialImportIfNeeded(completion: @escaping () -> Void) {
        if UserDefaults.standard.bool(forKey: "imported") {
            completion()
            return
        }
        Task {
            do {
                let dtos = try await api.fetchTodos()
                let ctx = stack.newBackgroundContext()
                ctx.performAndWait {
                    do {
                        try repo.importRemote(dtos, in: ctx)
                    } catch {
                        print("Import error: \(error)")
                    }
                }
                UserDefaults.standard.set(true, forKey: "imported")
            } catch {
                print("Ошибка загрузки: \(error)")
            }
            DispatchQueue.main.async { completion() }
        }
    }
    
    func fetchLocal(query: String?, completion: @escaping ([Todo]) -> Void) {
        let ctx = stack.viewContext
        ctx.perform {
            let todos = (try? self.repo.fetchAll(in: ctx, query: query)) ?? []
            completion(todos)
        }
    }
    
    func toggle(_ todo: Todo) {
        let ctx = stack.viewContext
        ctx.performAndWait {
            do {
                try repo.update(todo, title: todo.title ?? "", desc: todo.desc, completed: !todo.completed, in: ctx)
            } catch {
                print("Toggle error: \(error)")
            }
        }
    }
    
    func delete(_ todo: Todo) {
        let ctx = stack.viewContext
        ctx.performAndWait {
            do {
                try repo.delete(todo, in: ctx)
            } catch {
                print("Delete error: \(error)")
            }
        }
    }
}
