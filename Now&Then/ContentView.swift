//
//  ContentView.swift
//  Now&Then
//
//  Created by Joseph Allen Blessman on 1/13/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var storageManager = PersistentStorageManager.shared
    
    var body: some View {
       
            
        NavigationStack{
            ZStack{
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.blue)
                    .frame(width: 300, height: 100)
                    
                Text("Welcome to...")
                    .font(.headline)
                    .bold()
                    .baselineOffset(50)
                    .foregroundColor(Color.white)
                Text("Now & Then")
                    .font(.largeTitle)
                    .foregroundColor(Color.white)
                    .padding(.vertical, 20)
            }
            VStack(spacing: 24) {
                NavigationLink(destination: thenPage()){
                    Text("Let's get started!")
                }

                NavigationLink(destination: MemoriesListView()) {
                    Text("View Saved Memories")
                }

                Button("Clear All Saved Data") {
                    storageManager.clearAllMemories()
                }
                .foregroundColor(.red)
            }
            
        }
    
       
    }
}

#Preview {
    ContentView()
}
