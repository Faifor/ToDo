//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 27.10.2025.
//

@testable import ToDo

final class MockInteractor: TodosListInteractorProtocol {
    var onInitialImport: (() -> Void)?
    var onFetchLocal: ((String?) -> [Todo])?
    var onToggle: ((Todo) -> Void)?
    var onDelete: ((Todo) -> Void)?

    func initialImportIfNeeded(completion: @escaping () -> Void) {
        if let block = onInitialImport {
            block()
        }
        completion()
    }

    func fetchLocal(query: String?, completion: @escaping ([Todo]) -> Void) {
        let result = onFetchLocal?(query) ?? []
        completion(result)
    }

    func toggle(_ todo: Todo) {
        onToggle?(todo)
    }

    func delete(_ todo: Todo) {
        onDelete?(todo)
    }
}
