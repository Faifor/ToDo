//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import Foundation

protocol TodosListInteractorProtocol: AnyObject {
    func initialImportIfNeeded(completion: @escaping () -> Void)
    func fetchLocal(query: String?, completion: @escaping ([Todo]) -> Void)
    func toggle(_ todo: Todo)
    func delete(_ todo: Todo)
}
