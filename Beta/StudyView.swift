//
//  StudyView.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI

struct StudyView: View {
    let deck: Deck
    
    @State private var currentIndex = 0
    @State private var isFlipped = false
    
    private var progress: Double {
        guard !deck.flashcards.isEmpty else { return 0 }
        return Double(currentIndex + 1) / Double(deck.flashcards.count)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // --- Progress Bar ---
            GeometryReader { geo in
                Rectangle()
                    .fill(Color(UIColor.systemGray5))
                Rectangle()
                    .fill(Color.green)
                    .frame(width: geo.size.width * progress)
            }
            .frame(height: 4)
            .animation(.easeInOut, value: progress)
            
            // --- Card Count ---
            Text(deck.flashcards.isEmpty ? "0 / 0" : "\(currentIndex + 1) / \(deck.flashcards.count)")
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding()
            
            // --- The Card ---
            if deck.flashcards.isEmpty {
                Spacer()
                Text("This deck has no flashcards!")
                Spacer()
            } else {
                FlashcardView(
                    card: deck.flashcards[currentIndex],
                    isFlipped: $isFlipped
                )
            }
            
            // --- Bottom Controls ---
            if !isFlipped {
                Button(action: {
                    withAnimation { isFlipped = true }
                }) {
                    HStack {
                        Image(systemName: "hand.tap")
                        Text("Tap to show answer")
                    }
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding()
                }
                .frame(height: 100)
            } else {
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        AnswerButton(title: "Again", time: "a minute", color: .red) {
                            goToNextCard()
                        }
                        AnswerButton(title: "Hard", time: "5 minutes", color: .orange) {
                            goToNextCard()
                        }
                    }
                    HStack(spacing: 10) {
                        AnswerButton(title: "Good", time: "10 minutes", color: .green) {
                            goToNextCard()
                        }
                        AnswerButton(title: "Easy", time: "18 days", color: .blue) {
                            goToNextCard()
                        }
                    }
                }
                .padding()
                .frame(height: 140)
            }
        }
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            currentIndex = 0
            isFlipped = false
        }
    }
    
    func goToNextCard() {
        if currentIndex < deck.flashcards.count - 1 {
            currentIndex += 1
            isFlipped = false
        } else {
            // User finished the deck
        }
    }
}


// --- Reusable Component for the Card ---

struct FlashcardView: View {
    let card: Flashcard
    @Binding var isFlipped: Bool
    
    private var textToShow: String {
        isFlipped ? card.answer : card.prompt
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            htmlFormattedText(html: textToShow)
                .padding()
            
            // --- AsyncImage loads image from file path in background ---
            if isFlipped, let path = card.imagePath {
                let imageURL = URL(fileURLWithPath: path)
                
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(10)
                            .padding()
                    case .failure:
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    case .empty:
                        ProgressView()
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    @unknown default:
                        EmptyView()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(25)
        .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
        .padding()
    }
}


// --- Reusable Button for Grading ---

struct AnswerButton: View {
    let title: String
    let time: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(time)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(color.opacity(0.8))
            .cornerRadius(10)
        }
    }
}
