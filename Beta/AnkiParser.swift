//
//  AnkiParser.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI
import Foundation
import ZIPFoundation
import SQLite

// --- Helper to get a safe folder name ---
private extension String {
    func sanitizedForFileName() -> String {
        let invalidChars = CharacterSet(charactersIn: "\\/:*?\"<>|")
        return self.components(separatedBy: invalidChars).joined(separator: "_")
    }
}

struct AnkiParser {
    
    // --- FILE I/O HELPERS ---
    
    private func getAppDocumentsDirectory() -> URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private func getDeckMediaDirectory(deckTitle: String) -> URL? {
        let deckMediaDir = getAppDocumentsDirectory()
            .appendingPathComponent("DeckMedia")
            .appendingPathComponent(deckTitle.sanitizedForFileName())
        
        do {
            try FileManager.default.createDirectory(at: deckMediaDir, withIntermediateDirectories: true)
            return deckMediaDir
        } catch {
            print("Error creating media directory: \(error)")
            return nil
        }
    }
    
    // --- TEXT/HTML PARSING HELPERS ---
    
    private func extractImageName(from html: String) -> String? {
        let regex = try? NSRegularExpression(pattern: "<img[^>]+src=[\"']([^\"']+)[\"'][^>]*>")
        let range = NSRange(location: 0, length: html.utf16.count)
        
        if let match = regex?.firstMatch(in: html, options: [], range: range) {
            if let captureRange = Range(match.range(at: 1), in: html) {
                return String(html[captureRange])
            }
        }
        return nil
    }
    
    private func removeImageTags(from html: String) -> String {
        let regex = try? NSRegularExpression(pattern: "<img[^>]*>")
        let range = NSRange(location: 0, length: html.utf16.count)
        return regex?.stringByReplacingMatches(in: html, options: [], range: range, withTemplate: "") ?? html
    }
    
    private func removeAnkiSyntax(from html: String) -> String {
        var cleanHtml = html
        let clozeRegex = try? NSRegularExpression(pattern: "\\{\\{c\\d+::(.*?)\\}\\}")
        let clozeRange = NSRange(location: 0, length: cleanHtml.utf16.count)
        cleanHtml = clozeRegex?.stringByReplacingMatches(in: cleanHtml, options: [], range: clozeRange, withTemplate: "$1") ?? cleanHtml
        
        let soundRegex = try? NSRegularExpression(pattern: "\\[sound:([^\\]]+)\\]")
        let soundRange = NSRange(location: 0, length: cleanHtml.utf16.count)
        cleanHtml = soundRegex?.stringByReplacingMatches(in: cleanHtml, options: [], range: soundRange, withTemplate: "") ?? cleanHtml
        
        return cleanHtml
    }
    
    // --- MEDIA PARSING (Inverted) ---
    
    private func parseMediaManifest(at tempDir: URL) -> [String: String]? {
        let mediaFileUrl = tempDir.appendingPathComponent("media")
        do {
            let data = try Data(contentsOf: mediaFileUrl)
            let originalMap = try JSONDecoder().decode([String: String].self, from: data)
            
            var invertedMap = [String: String]()
            for (key, value) in originalMap {
                invertedMap[value] = key
            }
            return invertedMap
            
        } catch {
            print("Parser: Could not parse 'media' manifest as JSON. (\(error.localizedDescription)). Media will be unavailable for this deck.")
            return nil
        }
    }
    
    // --- MAIN PARSER FUNCTION ---
    
    func parseDeck(url: URL) -> Deck? {
        let fileManager = FileManager.default
        let tempDir = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let deckTitle = url.lastPathComponent
            .replacingOccurrences(of: ".apkg", with: "")
            .replacingOccurrences(of: ".APKG", with: "")

        do {
            try fileManager.createDirectory(at: tempDir, withIntermediateDirectories: true)
        } catch {
            print("Parser Error: Failed to create temp dir: \(error)")
            return nil
        }
        
        defer {
            try? fileManager.removeItem(at: tempDir)
            print("Parser: Cleaned up temp directory.")
        }
        
        do {
            // 1. Unzip
            try fileManager.unzipItem(at: url, to: tempDir)
            
            // 2. Find DB
            let dbURL_v21 = tempDir.appendingPathComponent("collection.anki21")
            let dbURL_v2 = tempDir.appendingPathComponent("collection.anki2")
            let dbURL = fileManager.fileExists(atPath: dbURL_v21.path) ? dbURL_v21 : dbURL_v2
            
            if !fileManager.fileExists(atPath: dbURL.path) {
                print("Parser Error: No database found.")
                return nil
            }
            
            // 3. Create permanent media folder
            guard let permanentMediaDir = getDeckMediaDirectory(deckTitle: deckTitle) else {
                print("Parser Error: Could not create permanent media folder.")
                return nil
            }
            
            // 4. Parse the 'media' JSON manifest
            let mediaMap = parseMediaManifest(at: tempDir)
            
            var flashcards: [Flashcard] = []
            
            // 5. Connect and Read DB
            try {
                let db = try Connection(dbURL.path, readonly: true)
                let notes = Table("notes")
                let flds = Expression<String>("flds")

                for note in try db.prepare(notes) {
                    let fields = note[flds].components(separatedBy: "\u{001f}")
                    
                    var imagePath: String? = nil
                    var promptHtml = ""
                    var answerHtml = ""
                    
                    let fileName = url.lastPathComponent.lowercased()
                    
                    // --- ⚠️ This is where you customize for each deck ---
                    
                    if fileName.contains("abdomen") {
                        // Rule for "Anatomy-Abdomen"
                        if fields.count >= 3 {
                            promptHtml = fields[1] // Your field number
                            answerHtml = fields[2] // Your field number
                        }
                    } else {
                        // Default rule for "anatomy.apkg" and any others
                        if fields.count >= 2 {
                            promptHtml = fields[0]
                            answerHtml = fields[1]
                        }
                    }
                    
                    // 6. Extract Image Path
                    let imageName = extractImageName(from: promptHtml) ?? extractImageName(from: answerHtml)
                    if let imageName = imageName, let mediaMap = mediaMap, let realFileName = mediaMap[imageName] {
                        let sourcePath = tempDir.appendingPathComponent(realFileName)
                        let destPath = permanentMediaDir.appendingPathComponent(realFileName)
                        
                        if fileManager.fileExists(atPath: sourcePath.path) && !fileManager.fileExists(atPath: destPath.path) {
                            try fileManager.copyItem(at: sourcePath, to: destPath)
                        }
                        if fileManager.fileExists(atPath: destPath.path) {
                            imagePath = destPath.path
                        }
                    }
                    
                    // 7. Clean and save text
                    var prompt = removeImageTags(from: promptHtml)
                    var answer = removeImageTags(from: answerHtml)
                    prompt = removeAnkiSyntax(from: prompt)
                    answer = removeAnkiSyntax(from: answer)
                    
                    if !prompt.isEmpty && !answer.isEmpty {
                        flashcards.append(Flashcard(prompt: prompt, answer: answer, imagePath: imagePath))
                    }
                }
            }()
            
            if flashcards.isEmpty {
                print("Parser Warning: No flashcards found for \(url.lastPathComponent). Check your field order logic.")
                return nil
            }
            
            return Deck(
                title: deckTitle,
                cardCount: flashcards.count,
                iconName: "doc.text.fill",
                color: .green.opacity(0.2),
                flashcards: flashcards
            )
            
        } catch {
            print("--- REAL PARSER FAILED ---")
            print("Error parsing .apkg: \(error)")
            return nil
        }
    }
}
