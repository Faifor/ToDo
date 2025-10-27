//
//  ToDoTests.swift
//  ToDoTests
//
//  Created by Данила Спиридонов on 27.10.2025.
//

import Testing
import CoreData
@testable import ToDo


@Suite("DTO Decoding")
struct DTOTests {

    @Test("Decodes TodosResponseDTO with items")
    func decodesTodosResponse() async throws {
        let json = """
        {
          "todos": [
            { "id": 1, "todo": "Buy milk", "completed": false },
            { "id": 2, "todo": "Read book", "completed": true }
          ]
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(TodosResponseDTO.self, from: json)
        #expect(decoded.todos.count == 2)
        #expect(decoded.todos[0].id == 1)
        #expect(decoded.todos[0].todo == "Buy milk")
        #expect(decoded.todos[0].completed == false)
        #expect(decoded.todos[1].id == 2)
        #expect(decoded.todos[1].todo == "Read book")
        #expect(decoded.todos[1].completed == true)
    }

    @Test("Decodes single TodoDTO")
    func decodesSingleTodo() async throws {
        let json = """
        { "id": 42, "todo": "Write tests", "completed": false }
        """.data(using: .utf8)!

        let dto = try JSONDecoder().decode(TodoDTO.self, from: json)
        #expect(dto.id == 42)
        #expect(dto.todo == "Write tests")
        #expect(dto.completed == false)
    }
}


@MainActor
@Suite("TodoRepository")
struct TodoRepositoryTests {

    private let env = TestCoreData()
    private let repo: TodoRepositoryProtocol = TodoRepository()

    @Test("Create -> Fetch -> Update -> Delete flow")
    func crudFlow() async throws {
        let ctx = env.context

        let created = try repo.create(title: "Task A", desc: "Desc A", in: ctx)
        #expect(created.objectID.isTemporaryID == false)
        #expect(created.title == "Task A")
        #expect(created.desc == "Desc A")
        #expect(created.completed == false)

        let all = try repo.fetchAll(in: ctx, query: nil)
        #expect(all.contains(where: { $0.objectID == created.objectID }))

        try repo.update(created, title: "Task A+", desc: "Desc A+", completed: true, in: ctx)
        let updated = try repo.fetchAll(in: ctx, query: "A+")
        #expect(updated.first?.title == "Task A+")
        #expect(updated.first?.desc == "Desc A+")
        #expect(updated.first?.completed == true)

        if let obj = updated.first {
            try repo.delete(obj, in: ctx)
        }
        let afterDelete = try repo.fetchAll(in: ctx, query: nil)
        #expect(afterDelete.contains(where: { $0.objectID == created.objectID }) == false)
    }

    @Test("Fetch with query filters and sorts by createdAt descending")
    func fetchQueryAndSort() async throws {
        let ctx = env.context

        let oldDate = Date(timeIntervalSinceNow: -3600)
        let newDate = Date()

        let t1 = try env.makeTodo(title: "Buy milk", desc: "At store", completed: false, createdAt: oldDate)
        let t2 = try env.makeTodo(title: "Call Mike", desc: "Discuss work", completed: false, createdAt: newDate)
        let t3 = try env.makeTodo(title: "Read book", desc: "Swift", completed: true, createdAt: newDate.addingTimeInterval(-10))

        let filtered = try repo.fetchAll(in: ctx, query: "mi")
        #expect(filtered.count == 2)

        let all = try repo.fetchAll(in: ctx, query: nil)
        #expect(all.first?.objectID == t2.objectID)
        #expect(all.last?.objectID == t1.objectID)
    }

    @Test("Import remote DTOs creates records once")
    func importRemoteCreates() async throws {
        let ctx = env.context
        let dtos = [
            TodoDTO(id: 1, todo: "One", completed: false),
            TodoDTO(id: 2, todo: "Two", completed: true),
        ]
        try repo.importRemote(dtos, in: ctx)
        let fetched = try repo.fetchAll(in: ctx, query: nil)
        #expect(fetched.count >= 2)

        try repo.importRemote(dtos, in: ctx)
        let fetched2 = try repo.fetchAll(in: ctx, query: nil)
        #expect(fetched2.count == fetched.count + 2)
    }
}

@MainActor
@Suite("TodosListPresenter")
struct TodosListPresenterTests {

    private let env = TestCoreData()

    private func makePresenter(items: [Todo] = [],
                               configure: (MockInteractor, MockRouter) -> Void = { _,_  in }) -> TodosListPresenter {
        let interactor = MockInteractor()
        let router = MockRouter()
        interactor.onFetchLocal = { _ in items }
        configure(interactor, router)
        return TodosListPresenter(interactor: interactor, router: router)
    }

    @Test("onAppear triggers import, reload and ends loading")
    func onAppearReloads() async throws {
        let t = try env.makeTodo(title: "Test", desc: nil, completed: false)
        var provided: [Todo] = [t]

        let presenter = makePresenter(items: provided) { interactor, _ in
            interactor.onInitialImport = {
            }
        }

        presenter.onAppear()

        #expect(presenter.isLoading == false)
        #expect(presenter.items.count == 1)
        #expect(presenter.items.first?.objectID == t.objectID)
    }

    @Test("setSearch updates query and reloads items")
    func setSearchReloads() async throws {
        let t1 = try env.makeTodo(title: "Milk", desc: nil)
        let t2 = try env.makeTodo(title: "Call", desc: nil)

        var capturedQuery: String?
        let presenter = makePresenter { interactor, _ in
            interactor.onFetchLocal = { query in
                capturedQuery = query
                return query?.lowercased().contains("mi") == true ? [t1] : [t1, t2]
            }
        }

        presenter.setSearch("mi")

        #expect(capturedQuery == "mi")
        #expect(presenter.items.count == 1)
        #expect(presenter.items.first?.objectID == t1.objectID)
    }

    @Test("toggleCompleted forwards to interactor")
    func toggleCompletedCallsInteractor() async throws {
        let t = try env.makeTodo(title: "Toggle me", desc: nil, completed: false)

        var toggled: Todo?
        let presenter = makePresenter { interactor, _ in
            interactor.onToggle = { todo in toggled = todo }
            interactor.onFetchLocal = { _ in [t] }
        }

        presenter.toggleCompleted(t)

        #expect(toggled?.objectID == t.objectID)
        #expect(presenter.items.count == 1)
    }

    @Test("delete by indexSet deletes correct item")
    func deleteByIndexSet() async throws {
        let t1 = try env.makeTodo(title: "First", desc: nil)
        let t2 = try env.makeTodo(title: "Second", desc: nil)

        var deleted: Todo?
        var current = [t1, t2]

        let presenter = makePresenter(items: current) { interactor, _ in
            interactor.onDelete = { todo in
                deleted = todo
                current.removeAll { $0.objectID == todo.objectID }
            }
            interactor.onFetchLocal = { _ in current }
        }

        presenter.delete(IndexSet(integer: 0))

        #expect(deleted?.objectID == t1.objectID)
        #expect(presenter.items.count == 1)
        #expect(presenter.items.first?.objectID == t2.objectID)
    }

    @Test("router is called for add and edit")
    func routesToEditor() async throws {
        let t = try env.makeTodo(title: "Edit me")

        let router = MockRouter()
        let interactor = MockInteractor()
        let presenter = TodosListPresenter(interactor: interactor, router: router)

        presenter.addTapped()
        #expect(router.didRouteToEditor == true)
        #expect(router.lastEdited == nil)

        presenter.editTapped(t)
        #expect(router.lastEdited?.objectID == t.objectID)
    }
}

