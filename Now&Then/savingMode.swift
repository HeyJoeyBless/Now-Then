//
//  savingMode.swift
//  Now&Then
//
//  Created by Joseph Allen Blessman on 1/27/25.
//

import UIKit
import SwiftUI

// MARK: - Image Saver
// Helper class to save images to photo library
class ImageSaver: NSObject {
    func writeToPhotoLibrary(image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(saveCompleted), nil)
    }
    
    @objc func saveCompleted(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer){
         print("Save completed")
    }
}

// MARK: - Memory Model
// Data structure to store a complete memory with Then and Now components
struct Memory: Identifiable, Codable {
    let id: UUID
    var title: String
    var date: Date
    var thenImagePath: String?
    var thenText: String
    var nowImagePath: String?
    var nowText: String
    
    init(title: String = "", date: Date = Date(), thenImagePath: String? = nil, thenText: String = "", nowImagePath: String? = nil, nowText: String = "") {
        self.id = UUID()
        self.title = title
        self.date = date
        self.thenImagePath = thenImagePath
        self.thenText = thenText
        self.nowImagePath = nowImagePath
        self.nowText = nowText
    }
    
    // Helper function to get then image
    func getThenImage() -> UIImage? {
        guard let path = thenImagePath else { return nil }
        return loadImageFromPath(path)
    }
    
    // Helper function to get now image
    func getNowImage() -> UIImage? {
        guard let path = nowImagePath else { return nil }
        return loadImageFromPath(path)
    }
    
    private func loadImageFromPath(_ path: String) -> UIImage? {
        // Support both:
        // - Legacy absolute paths ("/var/mobile/.../Documents/then_x.jpg")
        // - New, safer relative filenames ("then_x.jpg")
        let imageURL: URL = {
            if path.contains("/") {
                return URL(fileURLWithPath: path)
            } else {
                let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                return documents.appendingPathComponent(path)
            }
        }()
        
        // Check if file exists
        guard FileManager.default.fileExists(atPath: imageURL.path) else {
            #if DEBUG
            print("⚠️ Image file does not exist at path: \(imageURL.path)")
            #endif
            return nil
        }
        
        // Try to load the image data
        do {
            let data = try Data(contentsOf: imageURL)
            guard let image = UIImage(data: data) else {
                #if DEBUG
                print("⚠️ Failed to create UIImage from data at path: \(imageURL.path)")
                #endif
                return nil
            }
            return image
        } catch {
            #if DEBUG
            print("⚠️ Error loading image from path \(imageURL.path): \(error.localizedDescription)")
            #endif
            return nil
        }
    }
}

// MARK: - Persistent Storage Manager
// Centralized storage manager for all memories and user data
class PersistentStorageManager: ObservableObject {
    static let shared = PersistentStorageManager()
    
    @Published var memories: [Memory] = []
    
    // Key for storing memories in UserDefaults
    private let memoriesKey = "saved_memories"
    
    private init() {
        loadMemories()
    }
    
    // MARK: - Memory Storage (New Implementation)
    // Save all memories to UserDefaults
    func saveMemories() {
        if let encoded = try? JSONEncoder().encode(memories) {
            UserDefaults.standard.set(encoded, forKey: memoriesKey)
        }
    }
    
    // Load all memories from UserDefaults
    func loadMemories() {
        if let data = UserDefaults.standard.data(forKey: memoriesKey),
           let decoded = try? JSONDecoder().decode([Memory].self, from: data) {
            // Migrate old absolute paths -> relative filenames for robustness.
            var didMigrate = false
            memories = decoded.map { memory in
                var m = memory
                if let p = m.thenImagePath, p.contains("/Documents/") {
                    m.thenImagePath = URL(fileURLWithPath: p).lastPathComponent
                    didMigrate = true
                }
                if let p = m.nowImagePath, p.contains("/Documents/") {
                    m.nowImagePath = URL(fileURLWithPath: p).lastPathComponent
                    didMigrate = true
                }
                return m
            }
            if didMigrate {
                saveMemories()
            }
        }
    }
    
    // Add a new memory
    func addMemory(_ memory: Memory) {
        memories.append(memory)
        saveMemories()
    }
    
    // Update an existing memory
    func updateMemory(_ memory: Memory) {
        if let index = memories.firstIndex(where: { $0.id == memory.id }) {
            memories[index] = memory
            saveMemories()
        }
    }
    
    // Delete a memory by ID
    func deleteMemory(withId id: UUID) {
        // Delete associated images from disk
        if let memory = memories.first(where: { $0.id == id }) {
            if let path = memory.thenImagePath {
                deleteImageFile(at: path)
            }
            if let path = memory.nowImagePath {
                deleteImageFile(at: path)
            }
        }
        
        // Remove from array
        memories.removeAll { $0.id == id }
        saveMemories()
    }
    
    // Clear all memories
    func clearAllMemories() {
        // Delete all image files
        for memory in memories {
            if let path = memory.thenImagePath {
                deleteImageFile(at: path)
            }
            if let path = memory.nowImagePath {
                deleteImageFile(at: path)
            }
        }
        
        memories.removeAll()
        saveMemories()
    }
    
    // MARK: - Image Storage (Improved)
    // Save image to disk and return a RELATIVE filename (for Memory model).
    // This is more robust than storing the absolute container path.
    func saveImageToPath(_ image: UIImage, forKey key: String) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let filename = "\(key).jpg"
        let imageURL = documentsPath.appendingPathComponent(filename)
        
        do {
            try data.write(to: imageURL)
            return filename
        } catch {
            print("Error saving image: \(error)")
            return nil
        }
    }
    
    // Save image for legacy ImagePicker usage (returns Bool for compatibility)
    func saveImage(_ image: UIImage, forKey key: String) -> Bool {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let imageURL = documentsPath.appendingPathComponent("\(key).jpg")
        
        guard let data = image.jpegData(compressionQuality: 0.8) else { return false }
        
        do {
            try data.write(to: imageURL)
            UserDefaults.standard.set(imageURL.path, forKey: "\(key)_path")
            return true
        } catch {
            print("Error saving image: \(error)")
            return false
        }
    }
    
    // Load image from disk using path
    func loadImage(fromPath path: String) -> UIImage? {
        let imageURL: URL = {
            if path.contains("/") {
                return URL(fileURLWithPath: path)
            } else {
                let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                return documents.appendingPathComponent(path)
            }
        }()
        
        do {
            let data = try Data(contentsOf: imageURL)
            return UIImage(data: data)
        } catch {
            print("Error loading image: \(error)")
            return nil
        }
    }
    
    // Delete image file from disk
    private func deleteImageFile(at path: String) {
        let imageURL: URL = {
            if path.contains("/") {
                return URL(fileURLWithPath: path)
            } else {
                let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                return documents.appendingPathComponent(path)
            }
        }()
        try? FileManager.default.removeItem(at: imageURL)
    }
    
    // MARK: - Legacy Support (for backwards compatibility during transition)
    // These methods maintain compatibility with old storage format
    func saveText(_ text: String, forKey key: String) {
        UserDefaults.standard.set(text, forKey: key)
    }
    
    func loadText(forKey key: String) -> String {
        return UserDefaults.standard.string(forKey: key) ?? ""
    }
    
    // Load image using legacy key system
    func loadImage(forKey key: String) -> UIImage? {
        guard let imagePath = UserDefaults.standard.string(forKey: "\(key)_path") else { return nil }
        
        let imageURL = URL(fileURLWithPath: imagePath)
        
        do {
            let data = try Data(contentsOf: imageURL)
            return UIImage(data: data)
        } catch {
            print("Error loading image: \(error)")
            return nil
        }
    }
    
    // Delete image using legacy key system
    func deleteImage(forKey key: String) {
        if let imagePath = UserDefaults.standard.string(forKey: "\(key)_path") {
            let imageURL = URL(fileURLWithPath: imagePath)
            try? FileManager.default.removeItem(at: imageURL)
            UserDefaults.standard.removeObject(forKey: "\(key)_path")
        }
    }
    
    // MARK: - Clear All Data (Legacy)
    func clearAllData() {
        // Clear all text
        for i in 1...8 {
            UserDefaults.standard.removeObject(forKey: "text\(i)")
        }
        
        // Clear all images
        for i in 1...8 {
            deleteImage(forKey: "image\(i)")
        }
    }
}
