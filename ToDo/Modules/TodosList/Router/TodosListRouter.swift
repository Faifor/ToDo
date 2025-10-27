//
//  TodosListRouter.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import Foundation

final class TodosListRouter: TodosListRouterProtocol {
    private let appRouter: AppRouter

    init(appRouter: AppRouter) {
        self.appRouter = appRouter
    }

    func routeToEditor(editing: Todo?) {
        appRouter.toEditor(editing)
    }
}
