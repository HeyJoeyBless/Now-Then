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
    
    // Predefined color options
    let colorOptions: [(name: String, hex: String)] = [
        ("Green (Default)", "4FBF00"),
        ("Blue", "007AFF"),
        ("Purple", "AF52DE"),
        ("Pink", "FF2D55"),
        ("Orange", "FF9500"),
        ("Teal", "5AC8FA"),
        ("Indigo", "5856D6"),
        ("Red", "FF3B30"),
        ("White", "FFFFFF"),
        ("Black", "000000"),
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

