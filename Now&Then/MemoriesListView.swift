//
//  MemoriesListView.swift
//  Now&Then
//
//  Browse multiple saved memories
//

import SwiftUI

struct MemoriesListView: View {
    @StateObject private var storageManager = PersistentStorageManager.shared
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(storageManager.memories) { memory in
                    NavigationLink(destination: FinalMemoryView(memory: memory)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(memory.title.isEmpty ? "Untitled Memory" : memory.title)
                                .font(.headline)
                            Text(memory.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .onDelete(perform: delete)
            }
            .navigationTitle("Saved Memories")
        }
    }
    
    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let memory = storageManager.memories[index]
            storageManager.deleteMemory(withId: memory.id)
        }
    }
}

struct FinalMemoryView: View {
    let memory: Memory
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if !memory.title.isEmpty {
                    Text(memory.title)
                        .font(.title)
                        .bold()
                }
                Text(memory.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // Then
                if let thenImage = memory.getThenImage() {
                    Image(uiImage: thenImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 320)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                if !memory.thenText.isEmpty {
                    Text(memory.thenText)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                Divider().padding(.vertical)
                
                // Now
                if let nowImage = memory.getNowImage() {
                    Image(uiImage: nowImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 320)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                if !memory.nowText.isEmpty {
                    Text(memory.nowText)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }
            .padding()
        }
    }
}



