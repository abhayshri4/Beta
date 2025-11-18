//
//  HomeView.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI
import UniformTypeIdentifiers // For .fileImporter

// --- Reusable Components for HomeView ---

struct StreakView: View {
    let days = ["M", "T", "W", "T", "F", "S", "S"]
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("0")
                    .font(.system(size: 60, weight: .bold))
                Text("days streak")
                    .font(.title2)
                    .fontWeight(.medium)
                    .offset(y: -5)
                Spacer()
                Image(systemName: "trophy").font(.title).foregroundColor(.gray)
            }
            HStack(spacing: 12) {
                ForEach(0..<7) { index in
                    Text(days[index])
                        .font(.headline)
                        .frame(width: 40, height: 40)
                        .background(Color.gray.opacity(0.2))
                        .clipShape(Circle())
                }
            }
        }
        .padding()
        .background(Color(UIColor.systemGray6))
        .cornerRadius(20)
        .padding(.horizontal)
    }
}

struct DeckRow: View {
    let deck: Deck
    let cardsDue: Int
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: deck.iconName)
                .font(.title)
                .foregroundColor(.red)
                .frame(width: 50, height: 50)
                .background(deck.color)
                .clipShape(Circle())
            VStack(alignment: .leading) {
                Text(deck.title)
                    .font(.headline)
                    .lineLimit(1)
                Text("\(cardsDue) cards")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// --- Custom File Type Definition ---
extension UTType {
    static var apkg: UTType {
        UTType(importedAs: "com.ankiapp.apkg")
    }
}


// --- Main Home View ---

struct HomeView: View {
    
    @EnvironmentObject var deckStore: DeckStore
    @State private var isShowingAddSheet = false
    @State private var isShowingFileImporter = false
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        StreakView()
                        
                        Text("My Decks")
                            .font(.title2.bold())
                            .padding(.horizontal)
                        
                        // Loop over the DECKSTORE's decks
                        ForEach(deckStore.myDecks) { deck in
                            NavigationLink(destination: DeckDetailView(deck: deck)) {
                                DeckRow(deck: deck, cardsDue: deck.flashcards.count)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal)
                    }
                }
                .navigationTitle("Welcome")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Image(systemName: "graduationcap.circle.fill")
                            .font(.title)
                            .foregroundColor(.yellow)
                    }
                }
                
                // Floating Action Button (+)
                Button(action: { isShowingAddSheet = true }) {
                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(.white)
                        .padding(24)
                        .background(Color.blue)
                        .clipShape(Circle())
                        .shadow(radius: 10)
                }
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $isShowingAddSheet) {
            AddDeckSheet(
                isShowingFileImporter: $isShowingFileImporter
            )
            .presentationDetents([.height(220)])
        }
        .fileImporter(
            isPresented: $isShowingFileImporter,
            allowedContentTypes: [.apkg],
            onCompletion: { result in
                handleFileImport(result: result)
            }
        )
    }
    
    // --- Helper Functions ---
    
    func handleFileImport(result: Result<URL, Error>) {
        // This handles files from the user's "Files" app
        switch result {
        case .success(let url):
            let shouldStopAccessing = url.startAccessingSecurityScopedResource()
            defer {
                if shouldStopAccessing {
                    url.stopAccessingSecurityScopedResource()
                }
            }
            
            print("Importing file from: \(url.path)")
            
            // Run the parse on a background thread
            Task(priority: .userInitiated) {
                let parser = AnkiParser()
                if let deck = parser.parseDeck(url: url) {
                    // Update the UI on the main thread
                    await MainActor.run {
                        deckStore.importDeck(deck: deck)
                    }
                    print("Successfully parsed \(deck.cardCount) cards from user file.")
                } else {
                    print("Failed to parse deck from user file.")
                }
            }
            
        case .failure(let error):
            print("File import failed: \(error.localizedDescription)")
        }
    }
}
