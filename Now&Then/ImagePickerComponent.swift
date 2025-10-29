//
//  ImagePickerComponent.swift
//  Now&Then
//
//  Shared ImagePicker component to avoid duplication
//

import SwiftUI
import PhotosUI

// MARK: - ImagePicker Component
// Reusable image picker component for selecting photos from library
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) var presentationMode
    let imageKey: String
    
    init(image: Binding<UIImage?>, key: String) {
        self._image = image
        self.imageKey = key
    }
    
    // Save image to persistent storage
    func saveImage(_ image: UIImage) {
        PersistentStorageManager.shared.saveImage(image, forKey: imageKey)
    }
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {
        // No updates needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.presentationMode.wrappedValue.dismiss()
            
            guard let provider = results.first?.itemProvider else { return }
            
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    DispatchQueue.main.async {
                        if let image = image as? UIImage {
                            self.parent.image = image
                            // Save the image persistently
                            self.parent.saveImage(image)
                        }
                    }
                }
            }
        }
    }
}


