//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import Foundation
import Combine

protocol TodoEditorPresenterProtocol: ObservableObject {
    var title: String { get set }
    var desc: String { get set }
    var isEditing: Bool { get }
    var createdAt: Date? { get } 
    func save()
    func cancel()
}
