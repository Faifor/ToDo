//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов на 26.10.2025.
//

import Foundation
import Combine

final class TodosListPresenter: TodosListPresenterProtocol {
    @Published private(set) var items: [Todo] = []
    @Published private(set) var searchText: String = ""
    @Published private(set) var isLoading: Bool = false
    
    private let interactor: TodosListInteractorProtocol
    private let router: TodosListRouterProtocol
    
    init(interactor: TodosListInteractorProtocol, router: TodosListRouterProtocol) {
        self.interactor = interactor
        self.router = router
    }
    
    func onAppear() {
        isLoading = true
        interactor.initialImportIfNeeded { [weak self] in
            self?.reload(finishLoading: true)
        }
    }
    
    func refresh() {
        reload()
    }
    
    private func reload(finishLoading: Bool = false) {
        interactor.fetchLocal(query: searchText) { [weak self] todos in
            self?.items = todos
            if finishLoading {
                self?.isLoading = false
            }
        }
    }
    
    func addTapped() { router.routeToEditor(editing: nil) }
    func editTapped(_ todo: Todo) { router.routeToEditor(editing: todo) }
    func toggleCompleted(_ todo: Todo) { interactor.toggle(todo); reload() }
    
    func delete(_ indexSet: IndexSet) {
        let performDeletion: ([Todo]) -> Void = { [weak self] source in
            guard let self = self else { return }
            for idx in indexSet.sorted(by: >) {
                if source.indices.contains(idx) {
                    self.interactor.delete(source[idx])
                }
            }
            self.reload()
        }
        
        if items.isEmpty {
            interactor.fetchLocal(query: searchText) { [weak self] fetched in
                self?.items = fetched
                performDeletion(fetched)
            }
        } else {
            performDeletion(items)
        }
    }
    
    func delete(_ todo: Todo) {
        interactor.delete(todo)
        reload()
    }
    
    func setSearch(_ text: String) {
        searchText = text
        reload()
    }
}
