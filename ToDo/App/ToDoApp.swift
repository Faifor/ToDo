//
//  ToDoApp.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import SwiftUI
import CoreData

@main
struct ToDoApp: App {
    @StateObject var appRouter = AppRouter()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $appRouter.path) {
                TodosListView(presenter: buildListPresenter())
                    .navigationDestination(for: AppRouter.Route.self) { route in
                        switch route {
                        case .editor(let todo):
                            TodoEditorView(presenter: buildEditorPresenter(editing: todo))
                        }
                    }
            }
            .environmentObject(appRouter)
        }
    }
    
    private func buildListPresenter() -> TodosListPresenter {
        let router = TodosListRouter(appRouter: appRouter)
        let interactor = TodosListInteractor()
        return TodosListPresenter(interactor: interactor, router: router)
    }
    
    private func buildEditorPresenter(editing: Todo?) -> TodoEditorPresenter {
        let router = TodoEditorRouter(appRouter: appRouter)
        let interactor = TodoEditorInteractor()
        return TodoEditorPresenter(editing: editing, interactor: interactor, router: router)
    }
}
