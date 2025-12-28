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
        ZStack{
            Color("color-bg")
                .edgesIgnoringSafeArea(.all)
            VStack{
                Spacer()
                VStack{
                    Image("chef")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .clipped()
                    
                    Text("Flavortown")
                        .font(Font.custom("Jua-Regular", fixedSize: 48))
                        .foregroundColor(Color("text-body"))
                }
                
                VStack{
                    SecureField("API Key", text: $apiKey)
                        .font(Font.custom("Jua-Regular", fixedSize: 16))
                        .padding()
                        .background(Color("color-bg"))
                        .cornerRadius(12)
                        .overlay{
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color("blue-500"), lineWidth: 4)
                        }
                        .padding(.horizontal, 40)
                    
                    TextField("Display Name", text: $displayName)
                        .font(Font.custom("Jua-Regular", fixedSize: 16))
                        .padding()
                        .background(Color("color-bg"))
                        .cornerRadius(12)
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color("yellow-300"), lineWidth: 4)
                            
                        }
                        .padding(.horizontal, 40)
                        .padding(.vertical, 4)
                }
                
                Button("save") {
                    save()
                }
                .foregroundColor(.white)
                .font(Font.custom("Jua-Regular", fixedSize: 16))
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color("text-muted"))
                .cornerRadius(6)
                .frame(width: 120, height: 30)
                
                if let error = error {
                    Text(error)
                        .foregroundColor(Color("red-500"))
                        .font(.subheadline)
                        .padding(.top, 10)
                }
            

                
                Spacer()
            }
        }
    }
    
    private func save() {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !key.isEmpty else {
            error = "an api key is required";
            return
        }
        guard !name.isEmpty else {
            error = "a display name is required";
            return
        }
        
        error = nil
        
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
