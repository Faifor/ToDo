//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import CoreData

protocol TodoEditorInteractorProtocol: AnyObject {
    func create(title: String, desc: String?)
    func update(objectID: NSManagedObjectID, title: String, desc: String?)
}
