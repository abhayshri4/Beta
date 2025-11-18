//
//  AddDeckSheet.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI

struct AddDeckSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var isShowingFileImporter: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Add Content")
                .font(.title2.bold())
                .padding(.top)
                .frame(maxWidth: .infinity, alignment: .center)

            // 1. Create Flashcards
            Button(action: {
                print("Create Flashcards Tapped")
                dismiss()
            }) {
                Label("Create Flashcards", systemImage: "plus")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // 2. Explore Library
            Button(action: {
                print("Explore Library Tapped")
                dismiss()
            }) {
                Label("Explore Library", systemImage: "books.vertical")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // 3. Import .apkg
            Button(action: {
                dismiss()
                isShowingFileImporter = true
            }) {
                Label("Import .apkg (from Files)", systemImage: "square.and.arrow.down")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Spacer()
        }
        .padding(.horizontal, 30)
    }
}
