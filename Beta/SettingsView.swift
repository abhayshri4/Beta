//
//  SettingsView.swift
//  Beta
//
//  Created by Abhay Shrivastava on 18/11/25.
//

import SwiftUI

struct SettingsView: View {
    @State private var remindersOn = false
    
    var body: some View {
        NavigationStack {
            List {
                // Premium Upsell Banner
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Level Up")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.8))
                        Text("with beta Premium") // Updated name
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        Button("Get Boost") {
                            // Handle premium purchase
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.yellow)
                    }
                    .padding(.vertical)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.indigo.opacity(0.8))
                }
                
                // App Settings
                Section {
                    NavigationLink("Subscription", destination: Text("Subscription Details"))
                    Toggle("Reminders", isOn: $remindersOn)
                    NavigationLink("Language", destination: Text("Language Settings"))
                    
                    Button("Delete data", role: .destructive) {
                        // Handle delete
                    }
                }
                
                // Legal & Support
                Section {
                    NavigationLink("Terms & Conditions", destination: Text("Terms"))
                    NavigationLink("Privacy Policy", destination: Text("Privacy"))
                    NavigationLink("Contact Support", destination: Text("Support"))
                }
            }
            .navigationTitle("Settings")
        }
    }
}
