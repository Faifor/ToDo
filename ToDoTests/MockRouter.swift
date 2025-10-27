//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 27.10.2025.
//

@testable import ToDo

final class MockRouter: TodosListRouterProtocol {
    private(set) var lastEdited: Todo?
    private(set) var didRouteToEditor = false

    func routeToEditor(editing: Todo?) {
        didRouteToEditor = true
        lastEdited = editing
    }
}
