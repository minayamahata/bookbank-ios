//
//  BookBankApp.swift
//  BookBank
//
//  Created by YAMAHATA Mina on 2025/11/22.
//

import SwiftUI
import CoreData

@main
struct BookBankApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
