//
//  DeckStore.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI
import Combine

class DeckStore: ObservableObject {
    
    @Published var myDecks: [Deck]
    private let parser = AnkiParser()
    
    init() {
        // 1. Load mock decks immediately so the app isn't empty
        self.myDecks = mockMyDecks
        
        // 2. Start the (slow) parsing on a background thread
        loadBundledDecks()
    }
    
    func importDeck(deck: Deck) {
        // Use MainActor to safely update the @Published array
        DispatchQueue.main.async {
            self.myDecks.append(deck)
        }
    }
    
    // This function runs in the background
    func loadBundledDecks() {
        Task(priority: .background) {
            
            var loadedDecks: [Deck] = []
            
            guard let fileURLs = Bundle.main.urls(forResourcesWithExtension: "apkg", subdirectory: nil) else {
                print("No .apkg files found in the app bundle.")
                return
            }
            
            print("Found \(fileURLs.count) .apkg files.")

            for url in fileURLs {
                print("Parsing: \(url.lastPathComponent)")
                
                if let deck = self.parser.parseDeck(url: url) {
                    loadedDecks.append(deck)
                    print("Successfully parsed \(deck.cardCount) cards from \(deck.title)")
                } else {
                    print("Failed to parse \(url.lastPathComponent)")
                }
            }
            
            // Switch back to the Main Thread to update the UI
            await MainActor.run {
                self.myDecks.append(contentsOf: loadedDecks)
            }
        }
    }
}
