//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import Foundation
import Combine

protocol TodosListPresenterProtocol: ObservableObject {
    var items: [Todo] { get }
    var searchText: String { get }
    func onAppear()
    func addTapped()
    func editTapped(_ todo: Todo)
    func toggleCompleted(_ todo: Todo)
    func delete(_ indexSet: IndexSet)
    func delete(_ todo: Todo)
    func setSearch(_ text: String)
    func refresh()
}
