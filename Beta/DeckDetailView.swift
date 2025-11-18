//
//  DeckDetailView.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI

struct DeckDetailView: View {
    let deck: Deck
    
    @State private var searchText = ""
    let cardsForToday = 20
    
    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                // LazyVStack makes scrolling fast even with 1000s of cards
                LazyVStack(alignment: .leading, spacing: 24) {
                    
                    TodaySummaryView(cardsForToday: cardsForToday)
                    
                    DeckProgressView(deck: deck)
                    
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search...", text: $searchText)
                    }
                    .padding()
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    
                    Text("Cards")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ForEach(deck.flashcards) { card in
                        CardPreviewRow(card: card)
                    }
                    
                    Color.clear.frame(height: 100)
                }
            }
            
            // Floating "Study deck" Button
            NavigationLink(destination: StudyView(deck: deck)) {
                Text("Study deck")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(16)
                    .shadow(radius: 5, y: 5)
            }
            .padding()
            .background(Color(UIColor.systemBackground).opacity(0.8))
        }
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {}) { Image(systemName: "gearshape") }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {}) { Image(systemName: "plus.rectangle.on.rectangle") }
            }
        }
    }
}


// --- Reusable Sub-Views for DeckDetailView ---

struct TodaySummaryView: View {
    let cardsForToday: Int
    var body: some View {
        VStack(alignment: .leading) {
            Text("Cards for today")
                .font(.headline)
            HStack(spacing: 20) {
                ZStack {
                    Circle()
                        .stroke(Color(UIColor.systemGray5), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: 1.0)
                        .stroke(Color.blue, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(cardsForToday)")
                        .font(.largeTitle.bold())
                }
                .frame(width: 100, height: 100)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Circle().fill(Color(UIColor.systemGray4)).frame(width: 10, height: 10)
                        Text("Not studied (\(cardsForToday))")
                    }
                    HStack {
                        Circle().fill(Color.green).frame(width: 10, height: 10)
                        Text("To review (0)")
                    }
                }
                .font(.subheadline)
                Spacer()
            }
        }
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct DeckProgressView: View {
    let deck: Deck
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(deck.cardCount) cards in deck")
                .font(.headline)
            Capsule()
                .fill(Color(UIColor.systemGray4))
                .frame(height: 8)
            HStack {
                Circle().fill(Color(UIColor.systemGray4)).frame(width: 8, height: 8)
                Text("\(deck.cardCount) Not stu...")
                Circle().fill(Color.green).frame(width: 8, height: 8)
                Text("0 Learning")
                Circle().fill(Color.blue).frame(width: 8, height: 8)
                Text("0 Mastered")
            }
            .font(.caption)
            .foregroundColor(.gray)
        }
        .padding()
    }
}

struct CardPreviewRow: View {
    let card: Flashcard
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Image(systemName: "clock")
                Text("not studied")
                Spacer()
                Image(systemName: "photo.on.rectangle")
            }
            .font(.caption)
            .foregroundColor(.gray)
            
            Divider()
            
            htmlFormattedText(html: card.prompt)
                .frame(height: 50)
                .clipped()
        }
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}
