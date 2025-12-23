//
//  BackgroundColorPickerView.swift
//  Now&Then
//
//  Background color picker for customizing app appearance
//

import SwiftUI

struct BackgroundColorPickerView: View {
    @Binding var selectedColorHex: String
    @Environment(\.dismiss) var dismiss
    
    // Predefined color options - Brand colors first
    let colorOptions: [(name: String, hex: String)] = [
        ("Stone Gray (Default)", "808080"),
        ("Thenly Gold", "F5A623"),
        ("Warm Amber", "FFAA00"),
        ("Sunset Orange", "FF8C42"),
        ("Slate Gray", "6B6B6B"),
        ("Charcoal", "4A4A4A"),
        ("Deep Navy", "2C3E50"),
        ("Midnight", "1A1A2E"),
        ("Soft Cream", "F5F0E6"),
        ("Pure White", "FFFFFF"),
        ("True Black", "000000"),
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Choose Background Color") {
                    ForEach(colorOptions, id: \.hex) { color in
                        Button(action: {
                            selectedColorHex = color.hex
                        }) {
                            HStack {
                                Circle()
                                    .fill(Color(hex: color.hex))
                                    .frame(width: 30, height: 30)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.primary.opacity(0.2), lineWidth: 1)
                                    )
                                
                                Text(color.name)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                if selectedColorHex == color.hex {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Background Color")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

