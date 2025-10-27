//
//  AppRouter.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import SwiftUI
import Combine

final class AppRouter: ObservableObject {
    @Published var path: [Route] = []
    
    enum Route: Hashable {
        case editor(Todo?)   
    }
    
    func toEditor(_ todo: Todo?) {
        path.append(.editor(todo))
    }
    
    func closeTop() {
        _ = path.popLast()
    }
}
