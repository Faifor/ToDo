//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

struct TodosResponseDTO: Decodable {
    let todos: [TodoDTO]
}

struct TodoDTO: Decodable {
    let id: Int
    let todo: String
    let completed: Bool
}
