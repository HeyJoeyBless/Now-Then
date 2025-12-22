//
//  MemoriesListView.swift
//  Now&Then
//
//  Browse multiple saved memories
//

import SwiftUI

struct MemoriesListView: View {
    @StateObject private var storageManager = PersistentStorageManager.shared
    @State private var showingColorPicker = false
    @AppStorage("backgroundColor") private var backgroundColorHex: String = "4FBF00"
    
    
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
    
    // Get memories sorted by date (most recent first)
    private var sortedMemories: [Memory] {
        storageManager.memories.sorted { $0.date > $1.date }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient - customizable color
                LinearGradient(
                    gradient: Gradient(colors: [
                        backgroundColor,
                        backgroundColor.opacity(0.7)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if sortedMemories.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 60))
                            .foregroundColor(secondaryTextColor)
                        Text("No Memories Yet")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(primaryTextColor)
                        Text("Create your first memory from the Home tab")
                            .font(.subheadline)
                            .foregroundColor(secondaryTextColor)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    let showScrollWheel = sortedMemories.count > 1
                    
                    // Main scroll view for all memories (shows a vertical scroll "wheel" when there are 2+ items)
                    ScrollView(showsIndicators: showScrollWheel) {
                        LazyVStack(spacing: 16) {
                            ForEach(sortedMemories) { memory in
                                MemoryRowView(
                                    memory: memory,
                                    primaryTextColor: primaryTextColor,
                                    secondaryTextColor: secondaryTextColor,
                                    onDelete: {
                                        storageManager.deleteMemory(withId: memory.id)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 20)
                    }
                    // Make it easy to start scrolling from anywhere in the list area
                    .contentShape(Rectangle())
                    .scrollIndicators(showScrollWheel ? .visible : .hidden)
                    // Apple Music-style: briefly flash the scroll indicator when the view appears (only if it can scroll).
                    .background(ScrollIndicatorFlasher(enabled: showScrollWheel))
                }
            }
            .navigationTitle("Memories")
            .navigationBarTitleDisplayMode(.large)
            // Make the navigation title ("Memories") adapt to the selected background.
            // Black background => dark color scheme => white title. Light backgrounds => black title.
            .toolbarColorScheme(backgroundColor.isLight() ? .light : .dark, for: .navigationBar)
            // Keep the bar visually blending into our gradient.
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingColorPicker = true
                    }) {
                        Image(systemName: "paintbrush.fill")
                            .foregroundColor(primaryTextColor)
                    }
                }
            }
            .sheet(isPresented: $showingColorPicker) {
                BackgroundColorPickerView(selectedColorHex: $backgroundColorHex)
            }
        }
    }
}

// Row view showing "then" image in Apple Music style with swipe-to-delete
struct MemoryRowView: View {
    let memory: Memory
    let primaryTextColor: Color
    let secondaryTextColor: Color
    let onDelete: () -> Void
    
    @State private var swipeOffset: CGFloat = 0
    @State private var showingDetail = false
    @State private var tileHeight: CGFloat = 0
    
    private let deleteButtonWidth: CGFloat = 64
    private let cornerRadius: CGFloat = 18
    
    private var thenImage: UIImage? {
        memory.getThenImage()
    }
    
    var body: some View {
        ZStack(alignment: .trailing) {
            // Delete button: completely hidden until a swipe starts
            HStack(spacing: 0) {
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        onDelete()
                    }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: "trash.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                        Text("Delete")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .frame(width: deleteButtonWidth)
                    .frame(height: max(0, tileHeight.isFinite ? tileHeight : 0))
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(Color.red)
                    )
                }
            }
            .opacity(swipeOffset < 0 ? 1 : 0)
            .allowsHitTesting(swipeOffset < 0)
            
            // Main content (Apple Music style): big square cover + centered title
            VStack(spacing: 10) {
                // Cover image
                ZStack {
                    if let thenImage = thenImage {
                        Image(uiImage: thenImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .aspectRatio(1, contentMode: .fit)
                            .clipped()
                    } else {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(Color.gray.opacity(0.2))
                            .aspectRatio(1, contentMode: .fit)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 44))
                                    .foregroundColor(.gray.opacity(0.5))
                            )
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 6)
                .contentShape(Rectangle())
                .onTapGesture {
                    if swipeOffset == 0 {
                        showingDetail = true
                    } else {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            swipeOffset = 0
                        }
                    }
                }
                
                VStack(spacing: 4) {
                    Text(memory.title.isEmpty ? "Untitled Memory" : memory.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(primaryTextColor)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .center)
                    
                    Text(memory.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.system(size: 13))
                        .foregroundColor(secondaryTextColor)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(.horizontal, 6)
            }
            .frame(maxWidth: .infinity)
            // Measure the tile height so the delete button always matches it (stable scrolling with many items).
            .background(
                GeometryReader { geo in
                    Color.clear
                        .onAppear { tileHeight = geo.size.height }
                        .onChange(of: geo.size.height) { _, newValue in tileHeight = newValue }
                }
            )
            .contentShape(Rectangle())
            // Use a simultaneous gesture so vertical ScrollView scrolling stays responsive.
            // Only engage the swipe-to-delete logic when the drag is predominantly horizontal.
            .simultaneousGesture(
                DragGesture(minimumDistance: 10)
                    .onChanged { value in
                        let dx = value.translation.width
                        let dy = value.translation.height
                        guard abs(dx) > abs(dy) else { return }
                        
                        // Swipe RIGHT -> LEFT to reveal delete on the right
                        if dx < -10 {
                            swipeOffset = max(dx, -deleteButtonWidth)
                        } else if swipeOffset < 0 && dx > 0 {
                            let newOffset = swipeOffset + dx
                            swipeOffset = min(newOffset, 0)
                        }
                    }
                    .onEnded { value in
                        let dx = value.translation.width
                        let dy = value.translation.height
                        
                        // If the user was scrolling vertically, close any open delete state and get out.
                        guard abs(dx) > abs(dy) else {
                            if swipeOffset < 0 {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    swipeOffset = 0
                                }
                            }
                            return
                        }
                        
                        if dx < -20 {
                            if swipeOffset < -deleteButtonWidth / 2 {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    swipeOffset = -deleteButtonWidth
                                }
                            } else {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    swipeOffset = 0
                                }
                            }
                        } else if swipeOffset < 0 {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                swipeOffset = 0
                            }
                        }
                    }
            )
            .offset(x: swipeOffset)
            
            NavigationLink(destination: MemoryDetailView(memory: memory), isActive: $showingDetail) {
                EmptyView()
            }
            .hidden()
        }
    }
}

// Detail view showing full memory card with image toggle
struct MemoryDetailView: View {
    let memory: Memory
    @State private var showingNow = false
    @AppStorage("backgroundColor") private var backgroundColorHex: String = "4FBF00"
    
    private var backgroundColor: Color {
        Color(hex: backgroundColorHex)
    }
    
    private var primaryTextColor: Color {
        backgroundColor.textColor()
    }
    
    private var secondaryTextColor: Color {
        backgroundColor.secondaryTextColor()
    }
    
    private var thenImage: UIImage? {
        memory.getThenImage()
    }
    
    private var nowImage: UIImage? {
        memory.getNowImage()
    }
    
    private var canToggle: Bool {
        thenImage != nil && nowImage != nil
    }
    
    var body: some View {
        ZStack {
            // Background gradient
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
                    // Header
                    VStack(spacing: 8) {
                        if !memory.title.isEmpty {
                            Text(memory.title)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(primaryTextColor)
                        }
                        Text(memory.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.subheadline)
                            .foregroundColor(secondaryTextColor)
                    }
                    .padding(.top)
                    
                    // Image with toggle - crossfade animation
                    VStack(spacing: 16) {
                        ZStack {
                            // Then image
                            if let thenImage = thenImage {
                                Image(uiImage: thenImage)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: 350)
                                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
                                    .opacity(showingNow ? 0 : 1)
                                    .animation(.easeInOut(duration: 0.4), value: showingNow)
                            }
                            
                            // Now image
                            if let nowImage = nowImage {
                                Image(uiImage: nowImage)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: 350)
                                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
                                    .opacity(showingNow ? 1 : 0)
                                    .animation(.easeInOut(duration: 0.4), value: showingNow)
                            }
                            
                            // Placeholder when no images
                            if thenImage == nil && nowImage == nil {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(width: 350, height: 300)
                                    
                                    VStack(spacing: 12) {
                                        Image(systemName: "photo")
                                            .font(.system(size: 50))
                                            .foregroundColor(.gray.opacity(0.5))
                                        Text("No Image Available")
                                            .font(.caption)
                                            .foregroundColor(.gray.opacity(0.7))
                                    }
                                }
                            }
                            
                            // Tap gesture overlay
                            if canToggle {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(Color.clear)
                                    .frame(maxWidth: 350)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        withAnimation(.easeInOut(duration: 0.4)) {
                                            showingNow.toggle()
                                        }
                                    }
                            }
                        }
                        
                        // Toggle indicator
                        if canToggle {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(showingNow ? Color.clear : Color.accentColor)
                                    .frame(width: 8, height: 8)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.accentColor, lineWidth: 2)
                                            .opacity(showingNow ? 1 : 0)
                                    )
                                Text(showingNow ? "NOW" : "THEN")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(primaryTextColor)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(backgroundColor.isLight() ? Color.black.opacity(0.08) : Color.white.opacity(0.12))
                            )
                        }
                    }
                    
                    // Text content
                    VStack(spacing: 12) {
                        if showingNow {
                            if !memory.nowText.isEmpty {
                                Text(memory.nowText)
                                    .font(.body)
                                    .foregroundColor(primaryTextColor)
                                    .multilineTextAlignment(.center)
                            }
                        } else {
                            if !memory.thenText.isEmpty {
                                Text(memory.thenText)
                                    .font(.body)
                                    .foregroundColor(primaryTextColor)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct MemoryCardView: View {
    let memory: Memory
    let primaryTextColor: Color
    let secondaryTextColor: Color
    let cardWidth: CGFloat
    let cardHeight: CGFloat
    @StateObject private var storageManager = PersistentStorageManager.shared
    @State private var showingNow = false
    @State private var swipeOffset: CGFloat = 0
    
    // Computed properties for images
    private var thenImage: UIImage? {
        memory.getThenImage()
    }
    
    private var nowImage: UIImage? {
        memory.getNowImage()
    }
    
    private var hasThenImage: Bool {
        thenImage != nil
    }
    
    private var hasNowImage: Bool {
        nowImage != nil
    }
    
    private var canToggle: Bool {
        hasThenImage && hasNowImage
    }
    
    private let deleteButtonWidth: CGFloat = 60
    
    var body: some View {
        ZStack(alignment: .trailing) {
            // Delete button hidden behind card (only visible when swiped right)
            HStack(spacing: 0) {
                Spacer()
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        storageManager.deleteMemory(withId: memory.id)
                    }
                }) {
                    VStack(spacing: 6) {
                        Image(systemName: "trash.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                        Text("Delete")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .frame(width: deleteButtonWidth)
                    .frame(height: cardHeight)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(Color.red)
                    )
                }
            }
            .frame(width: cardWidth + deleteButtonWidth, alignment: .trailing)
            .clipped()
            
            // Main card content
            VStack(spacing: 0) {
                // Image section with crossfade animation
                ZStack(alignment: .topTrailing) {
                    // Then image
                    if let thenImage = thenImage {
                        Image(uiImage: thenImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: cardWidth, height: cardHeight * 0.65)
                            .clipped()
                            .opacity(showingNow ? 0 : 1)
                            .animation(.easeInOut(duration: 0.4), value: showingNow)
                    }
                    
                    // Now image
                    if let nowImage = nowImage {
                        Image(uiImage: nowImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: cardWidth, height: cardHeight * 0.65)
                            .clipped()
                            .opacity(showingNow ? 1 : 0)
                            .animation(.easeInOut(duration: 0.4), value: showingNow)
                    }
                    
                    // Placeholder when no images
                    if thenImage == nil && nowImage == nil {
                        ZStack {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: cardWidth, height: cardHeight * 0.65)
                            
                            VStack(spacing: 12) {
                                Image(systemName: "photo")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray.opacity(0.5))
                                Text("No Image")
                                    .font(.caption)
                                    .foregroundColor(.gray.opacity(0.7))
                            }
                        }
                    }
                    
                    // Toggle indicator - only show if both images exist
                    if canToggle {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(showingNow ? Color.clear : Color.white.opacity(0.9))
                                .frame(width: 8, height: 8)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: 2)
                                        .opacity(showingNow ? 1 : 0)
                                )
                            Text(showingNow ? "NOW" : "THEN")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.black.opacity(0.4))
                                        .background(.ultraThinMaterial)
                                )
                        }
                        .padding(12)
                    } else if hasThenImage || hasNowImage {
                        // Show label for single image
                        HStack(spacing: 8) {
                            Text(hasThenImage ? "THEN" : "NOW")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.black.opacity(0.4))
                                        .background(.ultraThinMaterial)
                                )
                        }
                        .padding(12)
                    }
                }
                
                // Content section - Title and Text
                VStack(alignment: .leading, spacing: 12) {
                    // Title and Date
                    VStack(alignment: .leading, spacing: 4) {
                        Text(memory.title.isEmpty ? "Untitled Memory" : memory.title)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(primaryTextColor)
                        
                        Text(memory.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundColor(secondaryTextColor)
                    }
                    
                    // Text content - shows based on current image
                    if showingNow {
                        if !memory.nowText.isEmpty {
                            Text(memory.nowText)
                                .font(.body)
                                .foregroundColor(primaryTextColor)
                                .lineLimit(3)
                        }
                    } else {
                        if !memory.thenText.isEmpty {
                            Text(memory.thenText)
                                .font(.body)
                                .foregroundColor(primaryTextColor)
                                .lineLimit(3)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 0, style: .continuous)
                        .fill(.ultraThinMaterial)
                )
            }
            .frame(width: cardWidth)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .shadow(color: Color.black.opacity(0.25), radius: 25, x: 0, y: 12)
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .contentShape(Rectangle())
            .gesture(
                    // Combined gesture: tap to toggle, swipe LEFT to delete
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            // Only handle RIGHT swipe (positive x) to reveal delete button on right
                            if value.translation.width > 20 {
                                swipeOffset = min(value.translation.width, deleteButtonWidth)
                            }
                            // Swiping left when delete is visible - close it
                            else if swipeOffset > 0 && value.translation.width < 0 {
                                let newOffset = swipeOffset + value.translation.width
                                swipeOffset = max(newOffset, 0)
                            }
                        }
                        .onEnded { value in
                            // Check if it was a significant RIGHT swipe
                            if value.translation.width > 20 {
                                // Handle delete swipe - snap to fully open if swiped far enough
                                if swipeOffset > deleteButtonWidth / 2 {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        swipeOffset = deleteButtonWidth
                                    }
                                } else {
                                    // Snap back to closed position
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        swipeOffset = 0
                                    }
                                }
                            } else {
                                // It was a tap or small movement - toggle images if possible
                                if canToggle && abs(value.translation.width) < 10 && abs(value.translation.height) < 10 && swipeOffset == 0 {
                                    withAnimation(.easeInOut(duration: 0.4)) {
                                        showingNow.toggle()
                                    }
                                }
                                // Close delete if open (swiped left or tapped)
                                if swipeOffset > 0 {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        swipeOffset = 0
                                    }
                                }
                            }
                        }
                )
            .offset(x: swipeOffset)
        }
        .frame(width: cardWidth + deleteButtonWidth)
    }
}

struct FinalMemoryView: View {
    let memory: Memory
    @State private var showingNow = false
    @AppStorage("backgroundColor") private var backgroundColorHex: String = "4FBF00"
    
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
    
    private var thenImage: UIImage? {
        memory.getThenImage()
    }
    
    private var nowImage: UIImage? {
        memory.getNowImage()
    }
    
    private var currentImage: UIImage? {
        showingNow ? nowImage : thenImage
    }
    
    private var canToggle: Bool {
        thenImage != nil && nowImage != nil
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    if !memory.title.isEmpty {
                        Text(memory.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(primaryTextColor)
                    }
                    Text(memory.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.subheadline)
                        .foregroundColor(secondaryTextColor)
                }
                .padding(.top)
                
                // Image with toggle - crossfade animation
                VStack(spacing: 16) {
                    ZStack {
                        // Then image
                        if let thenImage = thenImage {
                            Image(uiImage: thenImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 350)
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
                                .opacity(showingNow ? 0 : 1)
                                .animation(.easeInOut(duration: 0.4), value: showingNow)
                        }
                        
                        // Now image
                        if let nowImage = nowImage {
                            Image(uiImage: nowImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 350)
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
                                .opacity(showingNow ? 1 : 0)
                                .animation(.easeInOut(duration: 0.4), value: showingNow)
                        }
                        
                        // Placeholder when no images
                        if thenImage == nil && nowImage == nil {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: 350, height: 300)
                                
                                VStack(spacing: 12) {
                                    Image(systemName: "photo")
                                        .font(.system(size: 50))
                                        .foregroundColor(.gray.opacity(0.5))
                                    Text("No Image Available")
                                        .font(.caption)
                                        .foregroundColor(.gray.opacity(0.7))
                                }
                            }
                        }
                        
                        // Tap gesture overlay
                        if canToggle {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color.clear)
                                .frame(maxWidth: 350)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.4)) {
                                        showingNow.toggle()
                                    }
                                }
                        }
                    }
                    
                    // Toggle button - only show if both images exist
                    if canToggle {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.4)) {
                                showingNow.toggle()
                            }
                        }) {
                            HStack(spacing: 12) {
                                Text(showingNow ? "NOW" : "THEN")
                                    .font(.system(size: 14, weight: .semibold))
                                
                                Image(systemName: "arrow.left.arrow.right")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(Color.accentColor)
                            )
                        }
                    }
                }
                
                // Text content
                if showingNow {
                    if !memory.nowText.isEmpty {
                        Text(memory.nowText)
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                } else {
                    if !memory.thenText.isEmpty {
                        Text(memory.thenText)
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Extension to create Color from hex string (shared across app)
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 79, 191, 0) // Default to #4FBF00
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    // Check if color is light or dark
    func isLight() -> Bool {
        // Convert to UIColor to get RGB components
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        // Calculate luminance using relative luminance formula
        let luminance = (0.299 * red + 0.587 * green + 0.114 * blue)
        
        // If luminance is greater than 0.5, it's a light color
        return luminance > 0.5
    }
    
    // Get appropriate text color based on background
    func textColor() -> Color {
        return isLight() ? Color.black : Color.white
    }
    
    // Get appropriate secondary text color
    func secondaryTextColor() -> Color {
        if isLight() {
            return Color(white: 0.3) // Dark grey for light backgrounds
        } else {
            return Color(white: 0.7) // Light grey for dark backgrounds
        }
    }
}

// MARK: - Scroll indicator flasher (Apple Music-style)
// SwiftUI doesn't expose "flash scroll indicators" directly, so we walk up the view hierarchy
// to find the underlying UIScrollView and call `flashScrollIndicators()`.
struct ScrollIndicatorFlasher: UIViewRepresentable {
    let enabled: Bool
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    func makeUIView(context: Context) -> UIView {
        UIView(frame: .zero)
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        guard enabled else { return }
        guard context.coordinator.didFlash == false else { return }
        
        DispatchQueue.main.async {
            guard let scrollView = uiView.findSuperview(of: UIScrollView.self) else { return }
            scrollView.flashScrollIndicators()
            context.coordinator.didFlash = true
        }
    }
    
    final class Coordinator {
        var didFlash = false
    }
}

private extension UIView {
    func findSuperview<T: UIView>(of type: T.Type) -> T? {
        var view: UIView? = self
        while let current = view {
            if let match = current as? T { return match }
            view = current.superview
        }
        return nil
    }
}



