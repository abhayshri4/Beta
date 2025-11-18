//
//  Models.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI

// A struct for a single flashcard
struct Flashcard: Identifiable {
    let id = UUID()
    var prompt: String // This stores HTML
    var answer: String // This stores HTML
    var imagePath: String? = nil // Stores the file path to the image
}

// A Deck now holds flashcards
struct Deck: Identifiable {
    let id = UUID()
    let title: String
    let cardCount: Int
    let iconName: String
    let color: Color
    var flashcards: [Flashcard]
}


// --- MOCK DATA ---
// We start with an empty list, as the parser will load the real decks
let mockMyDecks: [Deck] = []

// --- Mock data for the Library tab ---
let mockMedicalDecks: [Deck] = [
    Deck(title: "Amino Acids (for MCAT)", cardCount: 115, iconName: "testtube.2", color: .green.opacity(0.2), flashcards: []),
    Deck(title: "MCAT Biochemistry (Kaplan Based)", cardCount: 285, iconName: "dna", color: .blue.opacity(0.2), flashcards: []),
    Deck(title: "MCAT Biology", cardCount: 953, iconName: "lungs", color: .red.opacity(0.2), flashcards: [])
]

let mockFeaturedDecks: [Deck] = [
    Deck(title: "Amino Acids (for MCAT)", cardCount: 115, iconName: "testtube.2", color: .green.opacity(0.2), flashcards: [])
]

let mockAnatomyDecks: [Deck] = [
    Deck(title: "Anatomy Bones: Skull, Vertebra...", cardCount: 443, iconName: "figure.body", color: .gray.opacity(0.2), flashcards: []),
    Deck(title: "Bone Anatomy", cardCount: 710, iconName: "medical.cross", color: .gray.opacity(0.2), flashcards: [])
]

let mockGeographyDecks: [Deck] = [
    Deck(title: "The United States of America", cardCount: 50, iconName: "map", color: .blue.opacity(0.2), flashcards: []),
    Deck(title: "Ultimate Geography v1.0", cardCount: 309, iconName: "globe.americas", color: .blue.opacity(0.2), flashcards: [])
]
