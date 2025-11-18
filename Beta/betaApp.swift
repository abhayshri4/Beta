//
//  betaApp.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI

@main
struct betaApp: App { // Renamed to 'betaApp'
    
    // 1. Create the DeckStore and keep it alive
    @StateObject private var deckStore = DeckStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                // 2. Inject the store into our environment
                .environmentObject(deckStore)
        }
    }
}

// This view sets up the main 3-tab bar
struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
            
            LibraryView()
                .tabItem {
                    Label("Library", systemImage: "books.vertical")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
    }
}
