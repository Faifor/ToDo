//
//  ToDoApp.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import SwiftUI
import CoreData

@main
struct ToDoApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
