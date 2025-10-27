//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 27.10.2025.
//

import Foundation
import CoreData
@testable import ToDo

struct TestCoreData {
    let stack: CoreDataStack
    let context: NSManagedObjectContext

    init() {
        self.stack = CoreDataStack(inMemory: true)
        self.context = stack.viewContext
    }

    @discardableResult
    func makeTodo(title: String,
                  desc: String? = nil,
                  completed: Bool = false,
                  createdAt: Date = Date()) throws -> Todo {
        let todo = Todo(context: context)
        todo.id = Int64(Date().timeIntervalSince1970)
        todo.title = title
        todo.desc = desc
        todo.completed = completed
        todo.createdAt = createdAt
        try context.save()
        return todo
    }
}
