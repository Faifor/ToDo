//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import Foundation
import Combine
import CoreData

final class TodoEditorPresenter: TodoEditorPresenterProtocol {
    @Published var title: String
    @Published var desc: String
    let isEditing: Bool
    let createdAt: Date?
    
    private let interactor: TodoEditorInteractorProtocol
    private let router: TodoEditorRouterProtocol
    private let objectID: NSManagedObjectID?
    
    init(editing: Todo?, interactor: TodoEditorInteractorProtocol, router: TodoEditorRouterProtocol) {
        self.objectID = editing?.objectID
        self.title = editing?.title ?? ""
        self.desc = editing?.desc ?? ""
        self.isEditing = editing != nil
        self.createdAt = editing?.createdAt
        self.interactor = interactor
        self.router = router
    }
    
    func save() {
        if let id = objectID {
            interactor.update(objectID: id, title: title, desc: desc)
        } else {
            interactor.create(title: title, desc: desc)
        }
        router.close()
    }
    
    func cancel() {
        router.close()
    }
    
    func persistOnDisappear() {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let d = desc.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty || !d.isEmpty else { return }
        
        if let id = objectID {
            interactor.update(objectID: id, title: t, desc: d)
        } else {
            interactor.create(title: t, desc: d)
        }
    }
}
