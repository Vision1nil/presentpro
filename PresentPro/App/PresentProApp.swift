//
//  PresentProApp.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import SwiftUI
import SwiftData

@main
struct PresentProApp: App {
    @StateObject private var session = AppSession()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
            TranscriptSession.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
        }
        .modelContainer(sharedModelContainer)
    }
}
