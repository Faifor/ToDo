//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import Foundation
import CoreData

protocol TodoRepositoryProtocol {
    func importRemote(_ dtos: [TodoDTO], in ctx: NSManagedObjectContext) throws
    func fetchAll(in ctx: NSManagedObjectContext, query: String?) throws -> [Todo]
    func create(title: String, desc: String?, in ctx: NSManagedObjectContext) throws -> Todo
    func update(_ todo: Todo, title: String, desc: String?, completed: Bool, in ctx: NSManagedObjectContext) throws
    func delete(_ todo: Todo, in ctx: NSManagedObjectContext) throws
}

final class TodoRepository: TodoRepositoryProtocol {
    func importRemote(_ dtos: [TodoDTO], in ctx: NSManagedObjectContext) throws {
        for dto in dtos {
            let obj = Todo(context: ctx)
            obj.id = Int64(dto.id)
            obj.title = dto.todo
            obj.desc = ""
            obj.completed = dto.completed
            obj.createdAt = Date()
        }
        try ctx.save()
    }
    
    func fetchAll(in ctx: NSManagedObjectContext, query: String?) throws -> [Todo] {
        let req: NSFetchRequest<Todo> = Todo.fetchRequest()
        if let q = query, !q.isEmpty {
            req.predicate = NSPredicate(format: "title CONTAINS[cd] %@ OR desc CONTAINS[cd] %@", q, q)
        }
        req.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return try ctx.fetch(req)
    }
    
    func create(title: String, desc: String?, in ctx: NSManagedObjectContext) throws -> Todo {
        let obj = Todo(context: ctx)
        obj.id = Int64(Date().timeIntervalSince1970)
        obj.title = title
        obj.desc = desc
        obj.createdAt = Date()
        obj.completed = false
        try ctx.save()
        return obj
    }
    
    func update(_ todo: Todo, title: String, desc: String?, completed: Bool, in ctx: NSManagedObjectContext) throws {
        todo.title = title
        todo.desc = desc
        todo.completed = completed
        try ctx.save()
    }
    
    func delete(_ todo: Todo, in ctx: NSManagedObjectContext) throws {
        ctx.delete(todo)
        try ctx.save()
    }
}
