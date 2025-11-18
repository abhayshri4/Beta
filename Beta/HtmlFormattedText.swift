//
//  HtmlFormattedText.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI
import UIKit // <-- Needs UIKit!

// This helper view renders HTML text
struct htmlFormattedText: UIViewRepresentable {
    let html: String

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.isEditable = false
        textView.isSelectable = true
        textView.isScrollEnabled = true
        textView.backgroundColor = .clear
        textView.textContainerInset = .zero // Remove padding
        textView.textContainer.lineFragmentPadding = 0 // Remove padding
        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        // Convert the HTML string to an AttributedString
        guard let data = html.data(using: .utf8) else { return }
        
        let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [
            .documentType: NSAttributedString.DocumentType.html,
            .characterEncoding: String.Encoding.utf8.rawValue
        ]
        
        if let attributedString = try? NSAttributedString(data: data, options: options, documentAttributes: nil) {
            // Apply a default font size
            let mutableString = NSMutableAttributedString(attributedString: attributedString)
            mutableString.addAttributes(
                [.font: UIFont.systemFont(ofSize: 18)], // Set font size
                range: NSMakeRange(0, mutableString.length)
            )
            uiView.attributedText = mutableString
        } else {
            uiView.text = html // Fallback
        }
    }
}
