//
//  ContentView.swift
//  Now&Then
//
//  Created by Joseph Allen Blessman on 1/13/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var storageManager = PersistentStorageManager.shared
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            MemoriesListView()
                .tabItem {
                    Label("Memories", systemImage: "photo.on.rectangle")
                }
                .tag(1)
        }
    }
}

struct HomeView: View {
    @StateObject private var storageManager = PersistentStorageManager.shared
    @State private var showingMemoryCreator = false
    @AppStorage("backgroundColor") private var backgroundColorHex: String = "808080"
    
    // Background color from hex
    private var backgroundColor: Color {
        Color(hex: backgroundColorHex)
    }
    
    // Text colors based on background
    private var primaryTextColor: Color {
        backgroundColor.textColor()
    }
    
    private var secondaryTextColor: Color {
        backgroundColor.secondaryTextColor()
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient - uses shared color preference
                LinearGradient(
                    gradient: Gradient(colors: [
                        backgroundColor,
                        backgroundColor.opacity(0.7)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // App Title
                        VStack(spacing: 8) {
                           
                            
                            Image(.logo)
                                .resizable()
                                .frame(width: 350, height: 300)
                                .padding(.top, -30)
                                .padding(.bottom, -50)
                            
                            Text("Capture your memories")
                                .font(.subheadline)
                                .foregroundColor(.white)
                        }
                        .padding(.top, 20)
                        
                        // Create Memory Button
                        Button(action: {
                            showingMemoryCreator = true
                        }) {
                            GlassTile(width: 280, height: 120, cornerRadius: 24, showShimmer: true)
                                .overlay(
                                    VStack(spacing: 12) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 40))
                                            .foregroundColor(.white)
                                        Text("Create Memory")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                    }
                                )
                        }
                        .padding(.vertical, 20)
                        
                        // Stats Section
                        if !storageManager.memories.isEmpty {
                            VStack(spacing: 16) {
                                Text("Your Memories")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.accentColor)
                                
                                HStack(spacing: 30) {
                                    StatCard(
                                        icon: "photo.on.rectangle",
                                        count: storageManager.memories.count,
                                        label: "Total"
                                    )
                                    
                                    StatCard(
                                        icon: "calendar",
                                        count: recentMemoriesCount,
                                        label: "This Month"
                                    )
                                }
                            }
                            .padding()
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingMemoryCreator) {
                MemoryCreatorView()
            }
        }
    }
    
    private var recentMemoriesCount: Int {
        let calendar = Calendar.current
        let now = Date()
        return storageManager.memories.filter { memory in
            calendar.isDate(memory.date, equalTo: now, toGranularity: .month)
        }.count
    }
}

struct StatCard: View {
    let icon: String
    let count: Int
    let label: String
    @AppStorage("backgroundColor") private var backgroundColorHex: String = "808080"
    
    // Background color from hex
    private var backgroundColor: Color {
        Color(hex: backgroundColorHex)
    }
    
    // Text colors based on background
    private var primaryTextColor: Color {
        backgroundColor.textColor()
    }
    
    private var secondaryTextColor: Color {
        backgroundColor.secondaryTextColor()
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
            Text("\(count)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.accentColor)
            Text(label)
                .font(.caption)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            GlassTile(width: .infinity, height: 100, cornerRadius: 16)
        )
    }
}

struct MemoryCreatorView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var storageManager = PersistentStorageManager.shared
    
    @State private var title: String = ""
    @State private var thenImage: UIImage?
    @State private var nowImage: UIImage?
    @State private var thenText: String = ""
    @State private var nowText: String = ""
    @State private var showingThenPicker = false
    @State private var showingNowPicker = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Memory Details") {
                    TextField("Memory Title (Optional)", text: $title)
                }
                
                Section("Then") {
                    if let image = thenImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    Button(action: {
                        showingThenPicker = true
                    }) {
                        Label("Select Photo", systemImage: "photo")
                    }
                    
                    TextField("Describe the 'Then' moment...", text: $thenText, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Now") {
                    if let image = nowImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    Button(action: {
                        showingNowPicker = true
                    }) {
                        Label("Select Photo", systemImage: "photo")
                    }
                    
                    TextField("Describe the 'Now' moment...", text: $nowText, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Create Memory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveMemory()
                    }
                    .disabled(!canSave)
                }
            }
            .sheet(isPresented: $showingThenPicker) {
                ImagePicker(image: $thenImage, key: "then_temp_\(UUID().uuidString)")
            }
            .sheet(isPresented: $showingNowPicker) {
                ImagePicker(image: $nowImage, key: "now_temp_\(UUID().uuidString)")
            }
        }
    }
    
    private var canSave: Bool {
        // App Store / UX requirement: only allow saving once BOTH photos are selected.
        thenImage != nil && nowImage != nil
    }
    
    private func saveMemory() {
        // Safety guard: don't allow saving unless both images exist.
        guard let thenImage, let nowImage else { return }
        
        let thenPath = storageManager.saveImageToPath(thenImage, forKey: "then_\(UUID().uuidString)")
        let nowPath = storageManager.saveImageToPath(nowImage, forKey: "now_\(UUID().uuidString)")
        
        let memory = Memory(
            title: title,
            date: Date(),
            thenImagePath: thenPath,
            thenText: thenText,
            nowImagePath: nowPath,
            nowText: nowText
        )
        
        storageManager.addMemory(memory)
        dismiss()
    }
}


#Preview {
    ContentView()
}

