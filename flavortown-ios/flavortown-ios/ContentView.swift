//
//  ContentView.swift
//  flavortown-ios
//
//  Created by divpreet singh on 26/12/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var apiKey: String = Keychain.readApi() ?? ""
    @State private var displayName: String = Keychain.readDisplay() ?? ""
    @State private var error: String?
    
    @State private var setupComp: Bool = false
    
    var body: some View {
        Group {
            if setupComp {
                HomeView(api: API(apiKey: apiKey), displayName: displayName, signOut: signOut)
            } else {
                setupView
            }
        }
        .onAppear {
            let savedKey = (Keychain.readApi() ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let savedName = (Keychain.readDisplay() ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            
            setupComp = !savedKey.isEmpty && !savedName.isEmpty
            
        }
    }
    private var setupView: some View {
        NavigationStack{
            Form {
                Section("Flavortown") {
                    Text("Enter your API key and flavortown display name to continue")
                        .foregroundStyle(.secondary)
                }
                Section("Credentials") {
                    SecureField("API Key", text: $apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("Display Name", text: $displayName)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                if let error {
                    Section{
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
                
                Section {
                    Button("Continue") {
                        save()
                    }
                    .disabled(apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationTitle("set up")
        }
    }
    
    private func save() {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !key.isEmpty else {
            error = "api key is required";
            return
        }
        guard !name.isEmpty else {
            error = "display name is required";
            return
        }
        
        let ok1 = Keychain.saveApi(key)
        let ok2 = Keychain.saveDisplay(name)
        
        if ok1 && ok2{
            error = nil
            
            // reload from keychain cuz bugs suck
            apiKey = Keychain.readApi() ?? key
            displayName = Keychain.readDisplay () ?? name
            setupComp = true
        } else {
            error = "couldnt save credentials, try again!"
        }
    }
    
    private func signOut() {
        Keychain.deleteApiKey()
        Keychain.deleteDisplay()
        apiKey = ""
        displayName = ""
        error = nil
        setupComp = false
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
