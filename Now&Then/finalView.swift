//
//  SwiftUIView.swift
//  Now&Then
//
//  Created by Joseph Allen Blessman on 1/15/25.
//

import SwiftUI

struct finalView: View {
    let thenImages: [Int: UIImage]
    let nowImages: [Int: UIImage]
    @StateObject private var storageManager = PersistentStorageManager.shared
    @State private var showingNowImages: [Int: Bool] = [1: false, 2: false, 3: false, 4: false]
    @State private var saveConfirmation: Bool = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.824, green: 0.749, blue: 0.671), .white]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Title and Date (if available)
                    VStack(spacing: 6) {
                        let title = UserDefaults.standard.string(forKey: "memory_title") ?? ""
                        if !title.isEmpty {
                            Text(title)
                                .font(.title)
                                .bold()
                        }
                        if let ts = UserDefaults.standard.object(forKey: "memory_date") as? Double {
                            let date = Date(timeIntervalSince1970: ts)
                            Text(date.formatted(date: .abbreviated, time: .omitted))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.top)
                    Text("Tap images to switch between Then & Now")
                        .font(.headline)
                        .padding()
                    
                    ForEach(1...4, id: \.self) { index in
                        VStack {
                            Text("Memory \(index)")
                                .font(.title2)
                                .padding(.bottom, 5)
                            
                            if let thenImage = thenImages[index],
                               let nowImage = nowImages[index + 4] {
                                ZStack {
                                    // Then image
                                    Image(uiImage: thenImage)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 300, height: 300)
                                        .clipShape(RoundedRectangle(cornerRadius: 25))
                                        .opacity(showingNowImages[index] ?? false ? 0 : 1)
                                    
                                    // Now image
                                    Image(uiImage: nowImage)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 300, height: 300)
                                        .clipShape(RoundedRectangle(cornerRadius: 25))
                                        .opacity(showingNowImages[index] ?? false ? 1 : 0)
                                }
                                .animation(.easeInOut(duration: 0.5), value: showingNowImages[index])
                                .onTapGesture {
                                    showingNowImages[index]?.toggle()
                                }
                                
                                Text(showingNowImages[index] ?? false ? "Now" : "Then")
                                    .font(.subheadline)
                                    .foregroundColor(.blue)
                                    .padding(.top, 5)

                                // Then/Now description text shown beneath the label
                                Text(memoryText(for: index, isNow: showingNowImages[index] ?? false))
                                    .font(.body)
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)

                // Save button
                Button(action: saveMemoriesSet) {
                    Text("Save Memories")
                        .font(.headline)
                        .padding()
                }
                .alert("Memories Saved", isPresented: $saveConfirmation) {
                    Button("OK", role: .cancel) {}
                }
            }
        }
    }

    // MARK: - Helpers
    private func memoryText(for index: Int, isNow: Bool) -> String {
        // Legacy keys: text1..text4 are Then; text5..text8 are Now
        let key = isNow ? "text\(index + 4)" : "text\(index)"
        return storageManager.loadText(forKey: key)
    }

    // MARK: - Save Set
    private func saveMemoriesSet() {
        let title = UserDefaults.standard.string(forKey: "memory_title") ?? ""
        let dateTs = UserDefaults.standard.object(forKey: "memory_date") as? Double
        let date = dateTs != nil ? Date(timeIntervalSince1970: dateTs!) : Date()

        for idx in 1...4 {
            let thenText = storageManager.loadText(forKey: "text\(idx)")
            let nowText = storageManager.loadText(forKey: "text\(idx + 4)")

            var thenPath: String? = nil
            if let img = thenImages[idx] {
                thenPath = storageManager.saveImageToPath(img, forKey: "memory_\(UUID().uuidString)_then_\(idx)")
            }

            var nowPath: String? = nil
            if let img = nowImages[idx + 4] {
                nowPath = storageManager.saveImageToPath(img, forKey: "memory_\(UUID().uuidString)_now_\(idx)")
            }

            let memory = Memory(title: title, date: date, thenImagePath: thenPath, thenText: thenText, nowImagePath: nowPath, nowText: nowText)
            storageManager.addMemory(memory)
        }

        saveConfirmation = true
    }
}

#Preview {
    finalView(thenImages: [:], nowImages: [:])
}
