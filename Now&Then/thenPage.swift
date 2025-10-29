//
//  thenPage.swift
//  Now&Then
//
//  Created by Joseph Allen Blessman on 1/13/25.
//

import SwiftUI
import UIKit
import PhotosUI

struct thenPage: View {
    @StateObject private var storageManager = PersistentStorageManager.shared
    @State var text: String = ""
    @State var text1 = ""
    @State var text2 = ""
    @State var text3 = ""
    @State var text4 = ""
    // Title and Date for this memory set
    @State private var titleText: String = ""
    @State private var selectedDate: Date = Date()
    // Changed to Optional UIImage to safely handle nil cases
    @State private var selectedImages: [Int: UIImage?] = [:]
    @State private var showingImagePicker: [Int: Bool] = [1: false, 2: false, 3: false, 4: false]
    
    init() {
        // Load saved data on initialization
        let manager = PersistentStorageManager.shared
        _text = State(initialValue: manager.loadText(forKey: "text"))
        _text1 = State(initialValue: manager.loadText(forKey: "text1"))
        _text2 = State(initialValue: manager.loadText(forKey: "text2"))
        _text3 = State(initialValue: manager.loadText(forKey: "text3"))
        _text4 = State(initialValue: manager.loadText(forKey: "text4"))
        // Load title and date (legacy simple storage)
        _titleText = State(initialValue: UserDefaults.standard.string(forKey: "memory_title") ?? "")
        if let ts = UserDefaults.standard.object(forKey: "memory_date") as? Double {
            _selectedDate = State(initialValue: Date(timeIntervalSince1970: ts))
        } else {
            _selectedDate = State(initialValue: Date())
        }
        
        // Load saved images - properly handle Optional
        var images: [Int: UIImage?] = [:]
        for i in 1...4 {
            images[i] = manager.loadImage(forKey: "image\(i)")
        }
        _selectedImages = State(initialValue: images)
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.824, green: 0.749, blue: 1.471), .gray]),
                startPoint: .trailing,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                ScrollView {
                    VStack(spacing: 24) {
                    
                    // First Image and Text Group
                    HStack(spacing: 16) {
                        ZStack {
                            GlassTile(width: 100, height: 100, cornerRadius: 25, showShimmer: selectedImages[1] != nil)
                            
                            if let image = selectedImages[1], let unwrappedImage = image {
                                Image(uiImage: unwrappedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 25))
                            }
                            
                            Button("Select Image") {
                                showingImagePicker[1] = true
                            }
                            .foregroundColor(.white)
                        }
                        .sheet(isPresented: Binding(
                            get: { showingImagePicker[1] ?? false },
                            set: { showingImagePicker[1] = $0 }
                        )) {
                            ImagePicker(image: Binding(
                                get: { selectedImages[1] ?? nil },
                                set: { selectedImages[1] = $0 }
                            ), key: "image1")
                        }
                        
                        Text("1)")
                            .font(.largeTitle)
                        TextField("Type your Then here", text: $text1, axis: .vertical)
                            .lineLimit(3, reservesSpace: true)
                            .onChange(of: text1) { newValue in
                                storageManager.saveText(newValue, forKey: "text1")
                            }
                    }
                    
                    // Second Image and Text Group
                    HStack(spacing: 16) {
                        ZStack {
                            GlassTile(width: 100, height: 100, cornerRadius: 25, showShimmer: selectedImages[2] != nil)
                            
                            if let image = selectedImages[2], let unwrappedImage = image {
                                Image(uiImage: unwrappedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 25))
                            }
                            
                            Button("Select Image") {
                                showingImagePicker[2] = true
                            }
                            .foregroundColor(.white)
                        }
                        .sheet(isPresented: Binding(
                            get: { showingImagePicker[2] ?? false },
                            set: { showingImagePicker[2] = $0 }
                        )) {
                            ImagePicker(image: Binding(
                                get: { selectedImages[2] ?? nil },
                                set: { selectedImages[2] = $0 }
                            ), key: "image2")
                        }
                        
                        Text("2)")
                            .font(.largeTitle)
                        TextField("Type your Then here", text: $text2, axis: .vertical)
                            .lineLimit(3, reservesSpace: true)
                            .onChange(of: text2) { newValue in
                                storageManager.saveText(newValue, forKey: "text2")
                            }
                    }
                    
                    // Third Image and Text Group
                    HStack(spacing: 16) {
                        ZStack {
                            GlassTile(width: 100, height: 100, cornerRadius: 25, showShimmer: selectedImages[3] != nil)
                            
                            if let image = selectedImages[3], let unwrappedImage = image {
                                Image(uiImage: unwrappedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 25))
                            }
                            
                            Button("Select Image") {
                                showingImagePicker[3] = true
                            }
                            .foregroundColor(.white)
                        }
                        .sheet(isPresented: Binding(
                            get: { showingImagePicker[3] ?? false },
                            set: { showingImagePicker[3] = $0 }
                        )) {
                            ImagePicker(image: Binding(
                                get: { selectedImages[3] ?? nil },
                                set: { selectedImages[3] = $0 }
                            ), key: "image3")
                        }
                        
                        Text("3)")
                            .font(.largeTitle)
                        TextField("Type your Then here", text: $text3, axis: .vertical)
                            .lineLimit(3, reservesSpace: true)
                            .onChange(of: text3) { newValue in
                                storageManager.saveText(newValue, forKey: "text3")
                            }
                    }
                    
                    // Fourth Image and Text Group
                    HStack(spacing: 16) {
                        ZStack {
                            GlassTile(width: 100, height: 100, cornerRadius: 25, showShimmer: selectedImages[4] != nil)
                            
                            if let image = selectedImages[4], let unwrappedImage = image {
                                Image(uiImage: unwrappedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 25))
                            }
                            
                            Button("Select Image") {
                                showingImagePicker[4] = true
                            }
                            .foregroundColor(.white)
                           
                        }
                        .sheet(isPresented: Binding(
                            get: { showingImagePicker[4] ?? false },
                            set: { showingImagePicker[4] = $0 }
                        )) {
                            ImagePicker(image: Binding(
                                get: { selectedImages[4] ?? nil },
                                set: { selectedImages[4] = $0 }
                            ), key: "image4")
                        }
                        
                        Text("4)")
                            .font(.largeTitle)
                        TextField("Type your Then here", text: $text4, axis: .vertical)
                            .lineLimit(3, reservesSpace: true)
                            .onChange(of: text4) { newValue in
                                storageManager.saveText(newValue, forKey: "text4")
                            }
                    }
                    }
                }
                .padding()
                
                NavigationLink(destination: thenPage2(thenImages: selectedImages.compactMapValues { $0 })) {
                    Text("Get to the Now")
                }
                .padding(.vertical)
                
            }
        }
    }
}

// MARK: - Removed Duplicate ImagePicker
// ImagePicker is now defined in ImagePickerComponent.swift to avoid duplication

#Preview {
    thenPage()
}
