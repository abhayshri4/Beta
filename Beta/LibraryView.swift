//
//  LibraryView.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI

struct LibraryView: View {
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading) {
                    // Category Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            CategoryChip(title: "Languages", icon: "character.bubble")
                            CategoryChip(title: "Anatomy", icon: "lungs")
                            CategoryChip(title: "Medical", icon: "cross.case")
                        }
                        .padding(.horizontal)
                    }
                    
                    // Editor's Choice
                    Text("Editor's choice")
                        .font(.title2.bold())
                        .padding([.top, .horizontal])
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(mockFeaturedDecks) { deck in
                                FeaturedDeckCard(deck: deck)
                            }
                        }
                        .padding()
                    }
                    
                    DeckCategorySection(
                        title: "Medical",
                        decks: mockMedicalDecks
                    )
                    
                    DeckCategorySection(
                        title: "Geography",
                        decks: mockGeographyDecks
                    )
                    
                    DeckCategorySection(
                        title: "Anatomy",
                        decks: mockAnatomyDecks
                    )
                }
            }
            .navigationTitle("Library")
            .searchable(text: $searchText, prompt: "Search decks...")
            .background(Color(UIColor.systemGray6))
        }
    }
}


// --- Reusable Components for LibraryView ---

struct CategoryChip: View {
    let title: String
    let icon: String
    
    var body: some View {
        Button(action: {}) {
            Label(title, systemImage: icon)
                .font(.headline)
                .padding(.vertical, 10)
                .padding(.horizontal, 16)
                .background(Color(UIColor.systemBackground))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct FeaturedDeckCard: View {
    let deck: Deck
    
    var body: some View {
        VStack(alignment: .leading) {
            Image(systemName: deck.iconName)
                .font(.system(size: 40))
                .padding(20)
                .background(deck.color)
                .clipShape(Circle())
            
            Spacer()
            
            Text(deck.title)
                .font(.headline)
                .lineLimit(2)
            Text("\(deck.cardCount) cards")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .frame(width: 150, height: 180)
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(20)
    }
}

struct DeckCategorySection: View {
    let title: String
    let decks: [Deck]
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.title2.bold())
                .padding(.horizontal)
            
            VStack(spacing: 0) {
                ForEach(decks) { deck in
                    SimpleDeckRow(deck: deck)
                }
            }
            .background(Color(UIColor.systemBackground))
            .cornerRadius(10)
            .padding(.horizontal)
        }
        .padding(.vertical)
    }
}

struct SimpleDeckRow: View {
    let deck: Deck
    
    var body: some View {
        NavigationLink(destination: DeckDetailView(deck: deck)) {
            HStack(spacing: 16) {
                Image(systemName: deck.iconName)
                    .font(.title)
                    .frame(width: 50, height: 50)
                    .background(deck.color)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                
                VStack(alignment: .leading) {
                    Text(deck.title)
                        .font(.headline)
                    Text("\(deck.cardCount) cards")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                Spacer()
            }
            .padding()
        }
        .buttonStyle(.plain)
    }
}
