//
//  thenPage.swift
//  Now&Then
//
//  Created by Joseph Allen Blessman on 1/13/25.
//

import SwiftUI
import PhotosUI

struct thenPage2: View {
    let thenImages: [Int: UIImage]
    @StateObject private var storageManager = PersistentStorageManager.shared
    @State var text5: String = ""
    @State var text6: String = ""
    @State var text7: String = ""
    @State var text8: String = ""
    
    // Changed to Optional UIImage to safely handle nil cases
    @State private var selectedImages: [Int: UIImage?] = [:]
    @State private var showingImagePicker: [Int: Bool] = [5: false, 6: false, 7: false, 8: false]
    
    init(thenImages: [Int: UIImage]) {
        self.thenImages = thenImages
        
        // Load saved data on initialization
        let manager = PersistentStorageManager.shared
        _text5 = State(initialValue: manager.loadText(forKey: "text5"))
        _text6 = State(initialValue: manager.loadText(forKey: "text6"))
        _text7 = State(initialValue: manager.loadText(forKey: "text7"))
        _text8 = State(initialValue: manager.loadText(forKey: "text8"))
        
        // Load saved images - properly handle Optional
        var images: [Int: UIImage?] = [:]
        for i in 5...8 {
            images[i] = manager.loadImage(forKey: "image\(i)")
        }
        _selectedImages = State(initialValue: images)
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.524, green: 0.749, blue: 0.671), .white]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                Spacer()
                    .padding(.bottom, 300)
                VStack {
                    HStack {
                        Text("5)")
                            .font(.largeTitle)
                            .padding(.leading, 10)
                        TextField("Enter your Now", text: $text5, axis: .vertical)
                            .lineLimit(3, reservesSpace: true)
                            .onChange(of: text5) { newValue in
                                storageManager.saveText(newValue, forKey: "text5")
                            }
                        ZStack {
                            GlassTile(width: 100, height: 100, cornerRadius: 25, showShimmer: selectedImages[5] != nil)
                            
                            if let image = selectedImages[5], let unwrappedImage = image {
                                Image(uiImage: unwrappedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 25))
                            }
                            
                            Button("Select Image") {
                                showingImagePicker[5] = true
                            }
                            .foregroundColor(.white)
                        }
                        .sheet(isPresented: Binding(
                            get: { showingImagePicker[5] ?? false },
                            set: { showingImagePicker[5] = $0 }
                        )) {
                            ImagePicker(image: Binding(
                                get: { selectedImages[5] ?? nil },
                                set: { selectedImages[5] = $0 }
                            ), key: "image5")
                        }
                    }
                    .position(x: 200, y: -200)
                    .padding(.bottom, 150)
                    
                    HStack {
                        Text("6)")
                            .font(.largeTitle)
                            .padding(.leading, 10)
                        TextField("Enter your Now", text: $text6, axis: .vertical)
                            .lineLimit(3, reservesSpace: true)
                            .onChange(of: text6) { newValue in
                                storageManager.saveText(newValue, forKey: "text6")
                            }
                        ZStack {
                            GlassTile(width: 100, height: 100, cornerRadius: 25, showShimmer: selectedImages[6] != nil)
                            
                            if let image = selectedImages[6], let unwrappedImage = image {
                                Image(uiImage: unwrappedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 25))
                            }
                            
                            Button("Select Image") {
                                showingImagePicker[6] = true
                            }
                            .foregroundColor(.white)
                        }
                        .sheet(isPresented: Binding(
                            get: { showingImagePicker[6] ?? false },
                            set: { showingImagePicker[6] = $0 }
                        )) {
                            ImagePicker(image: Binding(
                                get: { selectedImages[6] ?? nil },
                                set: { selectedImages[6] = $0 }
                            ), key: "image6")
                        }
                    }
                    .position(x: 200, y: -220)
                    .padding(.bottom, 130)
                    
                    HStack {
                        Text("7)")
                            .font(.largeTitle)
                            .padding(.leading, 10)
                        TextField("Enter Your Now", text: $text7, axis: .vertical)
                            .lineLimit(3, reservesSpace: true)
                            .onChange(of: text7) { newValue in
                                storageManager.saveText(newValue, forKey: "text7")
                            }
                        ZStack {
                            GlassTile(width: 100, height: 100, cornerRadius: 25, showShimmer: selectedImages[7] != nil)
                            
                            if let image = selectedImages[7], let unwrappedImage = image {
                                Image(uiImage: unwrappedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 25))
                            }
                            
                            Button("Select Image") {
                                showingImagePicker[7] = true
                            }
                            .foregroundColor(.white)
                        }
                        .sheet(isPresented: Binding(
                            get: { showingImagePicker[7] ?? false },
                            set: { showingImagePicker[7] = $0 }
                        )) {
                            ImagePicker(image: Binding(
                                get: { selectedImages[7] ?? nil },
                                set: { selectedImages[7] = $0 }
                            ), key: "image7")
                        }
                    }
                    .position(x: 200, y: -240)
                    .padding(.bottom, 120)
                    
                    HStack {
                        Text("8)")
                            .font(.largeTitle)
                            .padding(.leading, 10)
                        TextField("Enter Your Now", text: $text8, axis: .vertical)
                            .lineLimit(3, reservesSpace: true)
                            .onChange(of: text8) { newValue in
                                storageManager.saveText(newValue, forKey: "text8")
                            }
                        ZStack {
                            GlassTile(width: 100, height: 100, cornerRadius: 25, showShimmer: selectedImages[8] != nil)
                            
                            if let image = selectedImages[8], let unwrappedImage = image {
                                Image(uiImage: unwrappedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 25))
                            }
                            
                            Button("Select Image") {
                                showingImagePicker[8] = true
                            }
                            .foregroundColor(.white)
                        }
                        .sheet(isPresented: Binding(
                            get: { showingImagePicker[8] ?? false },
                            set: { showingImagePicker[8] = $0 }
                        )) {
                            ImagePicker(image: Binding(
                                get: { selectedImages[8] ?? nil },
                                set: { selectedImages[8] = $0 }
                            ), key: "image8")
                        }
                    }
                    .position(x: 200, y: -250)
                    
                    NavigationLink(destination: finalView(thenImages: thenImages, nowImages: selectedImages.compactMapValues { $0 })) {
                        Text("One more step!")
                            .padding(.leading, 190)
                    }
                }
            }
        }
    }

    // Note: Save button moved to finalView
}

// MARK: - Removed Duplicate ImagePicker
// ImagePicker is now defined in ImagePickerComponent.swift to avoid duplication

#Preview {
    thenPage2(thenImages: [:])
}
