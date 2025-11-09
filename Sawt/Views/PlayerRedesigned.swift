//
//  MiniPlayerRedesigned.swift
//  Sawt
//
//  Minimal Mini Player with Progress Ring
//

import SwiftUI

struct MiniPlayerRedesigned: View {
    
    @EnvironmentObject private var audioPlayer: AudioPlayerManager
    @State private var showFullPlayer = false
    
    // Computed progress
    private var progress: CGFloat {
        guard audioPlayer.duration > 0 else { return 0 }
        return CGFloat(audioPlayer.currentTime / audioPlayer.duration)
    }
    
    var body: some View {
        if audioPlayer.isPlaying || (!audioPlayer.isPlaying && audioPlayer.currentAyah != nil) {
            Button {
                withAnimation(.easeInOut(duration: 0.22)) {
                    showFullPlayer = true
                }
            } label: {
                HStack(spacing: Theme.Spacing.md) {
                    // Cover with progress ring
                    ZStack {
                        Circle()
                            .stroke(Theme.Colors.strokeLight, lineWidth: 2)
                            .frame(width: 48, height: 48)
                        
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(
                                Theme.Colors.accent,
                                style: StrokeStyle(lineWidth: 2, lineCap: .round)
                            )
                            .frame(width: 48, height: 48)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 0.3), value: progress)
                        
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Theme.Colors.primary)
                    }
                    
                    // Track info
                    VStack(alignment: .leading, spacing: 2) {
                        if let surah = audioPlayer.currentSurah {
                            Text(surah.englishName)
                                .font(Theme.Typography.headline)
                                .foregroundColor(Theme.Colors.primaryText)
                                .lineLimit(1)
                        }
                        
                        if let ayah = audioPlayer.currentAyah {
                            Text("Ayah \(ayah.numberInSurah)")
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.Colors.secondaryText)
                                .lineLimit(1)
                        }
                    }
                    
                    Spacer()
                    
                    // Play/Pause button
                    Button {
                        if audioPlayer.isPlaying {
                            audioPlayer.pause()
                        } else {
                            audioPlayer.play()
                        }
                    } label: {
                        Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Theme.Colors.primaryText)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.sm)
                .background(
                    Theme.Colors.cardBackground
                        .shadow(color: Theme.Elevation.high.color, radius: 16, y: -4)
                )
                .cornerRadius(Theme.CornerRadius.md)
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .buttonStyle(.plain)
            .fullScreenCover(isPresented: $showFullPlayer) {
                FullPlayerRedesigned()
                    .environmentObject(audioPlayer)
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

// MARK: - Full Player Redesigned
struct FullPlayerRedesigned: View {
    
    @EnvironmentObject private var audioPlayer: AudioPlayerManager
    @Environment(\.dismiss) private var dismiss
    @State private var isDragging = false
    @State private var showTranslation = false
    @State private var showSpeedSheet = false
    
    // Computed progress
    private var progress: CGFloat {
        guard audioPlayer.duration > 0 else { return 0 }
        return CGFloat(audioPlayer.currentTime / audioPlayer.duration)
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Theme.Colors.primary.opacity(0.05),
                    Theme.Colors.background,
                    Theme.Colors.background
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                playerHeader
                
                Spacer()
                
                // Current Ayah Text
                ayahDisplay
                
                Spacer()
                
                // Scrubber
                scrubberSection
                
                // Primary Controls
                primaryControls
                    .padding(.top, Theme.Spacing.lg)
                
                // Secondary Controls
                secondaryControls
                    .padding(.top, Theme.Spacing.xl)
                    .padding(.bottom, Theme.Spacing.xxl)
            }
        }
        .sheet(isPresented: $showSpeedSheet) {
            SpeedSelectionSheet()
        }
    }
    
    // MARK: - Player Header
    private var playerHeader: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Theme.Colors.primaryText)
                    .frame(width: 44, height: 44)
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                if let surah = audioPlayer.currentSurah {
                    Text(surah.englishName)
                        .font(Theme.Typography.headline)
                        .foregroundColor(Theme.Colors.primaryText)
                    
                    Text(surah.name)
                        .font(Theme.Typography.callout)
                        .foregroundColor(Theme.Colors.secondaryText)
                }
            }
            
            Spacer()
            
            Button {
                // More options
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 20))
                    .foregroundColor(Theme.Colors.primaryText)
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.md)
    }
    
    // MARK: - Ayah Display
    private var ayahDisplay: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                if let ayah = audioPlayer.currentAyah {
                    // Ayah number
                    HStack(spacing: Theme.Spacing.xs) {
                        Circle()
                            .fill(Theme.Colors.accent)
                            .frame(width: 6, height: 6)
                        
                        Text("Ayah \(ayah.numberInSurah)")
                            .font(Theme.Typography.callout)
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                    
                    // Arabic text
                    Text(ayah.text)
                        .font(Theme.Typography.arabicLargeFallback)
                        .foregroundColor(Theme.Colors.primaryText)
                        .multilineTextAlignment(.center)
                        .lineSpacing(14)
                        .padding(.horizontal, Theme.Spacing.xl)
                        .environment(\.layoutDirection, .rightToLeft)
                    
                    // Translation toggle
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            showTranslation.toggle()
                        }
                    } label: {
                        HStack(spacing: Theme.Spacing.xs) {
                            Text(showTranslation ? "Hide Translation" : "Show Translation")
                                .font(Theme.Typography.callout)
                            Image(systemName: showTranslation ? "chevron.up" : "chevron.down")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(Theme.Colors.primary)
                    }
                    
                    if showTranslation {
                        Text("Translation would appear here")
                            .font(Theme.Typography.body)
                            .foregroundColor(Theme.Colors.secondaryText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, Theme.Spacing.xl)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
            }
            .padding(.vertical, Theme.Spacing.xl)
        }
        .frame(maxHeight: 400)
    }
    
    // MARK: - Scrubber Section
    private var scrubberSection: some View {
        VStack(spacing: Theme.Spacing.sm) {
            // Scrubber
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Track
                    Capsule()
                        .fill(Theme.Colors.strokeLight)
                        .frame(height: 4)
                    
                    // Progress
                    Capsule()
                        .fill(Theme.Colors.accent)
                        .frame(width: geometry.size.width * progress, height: 4)
                    
                    // Thumb
                    Circle()
                        .fill(Theme.Colors.accent)
                        .frame(width: isDragging ? 16 : 12, height: isDragging ? 16 : 12)
                        .offset(x: geometry.size.width * progress - 6)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    isDragging = true
                                    let progress = min(max(0, value.location.x / geometry.size.width), 1)
                                    audioPlayer.seek(to: progress * audioPlayer.duration)
                                }
                                .onEnded { _ in
                                    isDragging = false
                                }
                        )
                }
            }
            .frame(height: 44)
            
            // Time labels
            HStack {
                Text(formatTime(audioPlayer.currentTime))
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
                
                Spacer()
                
                Text(formatTime(audioPlayer.duration))
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
        }
        .padding(.horizontal, Theme.Spacing.xl)
    }
    
    // MARK: - Primary Controls
    private var primaryControls: some View {
        HStack(spacing: Theme.Spacing.xxl) {
            // Previous
            Button {
                Task {
                    await audioPlayer.playPreviousAyah()
                }
            } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Theme.Colors.primaryText)
            }
            .frame(width: 56, height: 56)
            
            // Play/Pause
            Button {
                if audioPlayer.isPlaying {
                    audioPlayer.pause()
                } else {
                    audioPlayer.play()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(Theme.Colors.primary)
                        .frame(width: 72, height: 72)
                        .shadow(color: Theme.Colors.primary.opacity(0.3), radius: 12, y: 6)
                    
                    Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                }
            }
            .scaleEffect(audioPlayer.isPlaying ? 1.0 : 0.95)
            .animation(.easeInOut(duration: 0.15), value: audioPlayer.isPlaying)
            
            // Next
            Button {
                Task {
                    await audioPlayer.playNextAyah()
                }
            } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Theme.Colors.primaryText)
            }
            .frame(width: 56, height: 56)
        }
    }
    
    // MARK: - Secondary Controls
    private var secondaryControls: some View {
        HStack(spacing: Theme.Spacing.lg) {
            // Speed
            Button {
                showSpeedSheet = true
            } label: {
                VStack(spacing: 4) {
                    Text("\(audioPlayer.playbackRate, specifier: "%.1f")×")
                        .font(Theme.Typography.caption.weight(.medium))
                        .foregroundColor(Theme.Colors.primaryText)
                }
                .frame(width: 44, height: 32)
                .background(Theme.Colors.strokeLight)
                .cornerRadius(Theme.CornerRadius.sm)
            }
            
            // Repeat
            Button {
                audioPlayer.toggleLoop()
            } label: {
                Image(systemName: audioPlayer.isLooping ? "repeat.1" : "repeat")
                    .font(.system(size: 18))
                    .foregroundColor(audioPlayer.isLooping ? Theme.Colors.accent : Theme.Colors.secondaryText)
                    .frame(width: 44, height: 32)
            }
            
            Spacer()
            
            // Download
            Button {
                // Download surah
            } label: {
                Image(systemName: "arrow.down.circle")
                    .font(.system(size: 20))
                    .foregroundColor(Theme.Colors.secondaryText)
                    .frame(width: 44, height: 32)
            }
            
            // Share
            Button {
                // Share
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 18))
                    .foregroundColor(Theme.Colors.secondaryText)
                    .frame(width: 44, height: 32)
            }
        }
        .padding(.horizontal, Theme.Spacing.xl)
    }
    
    // MARK: - Helper
    private func formatTime(_ seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}

// MARK: - Speed Selection Sheet
struct SpeedSelectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var audioPlayer: AudioPlayerManager
    
    let speeds: [Float] = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0]
    
    var body: some View {
        NavigationStack {
            List(speeds, id: \.self) { speed in
                Button {
                    audioPlayer.setPlaybackRate(speed)
                    dismiss()
                } label: {
                    HStack {
                        Text("\(speed, specifier: "%.2f")×")
                            .font(Theme.Typography.headline)
                            .foregroundColor(Theme.Colors.primaryText)
                        
                        Spacer()
                        
                        if speed == audioPlayer.playbackRate {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Theme.Colors.primary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .navigationTitle("Playback Speed")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview("Mini Player") {
    VStack {
        Spacer()
        MiniPlayerRedesigned()
            .environmentObject(AudioPlayerManager.shared)
    }
}

#Preview("Full Player") {
    FullPlayerRedesigned()
        .environmentObject(AudioPlayerManager.shared)
}
