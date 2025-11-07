//
//  SurahDetailView.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import SwiftUI

/// Clean ayah view with simplified player
struct SurahDetailView: View {
    
    let surah: Surah
    
    @StateObject private var viewModel: SurahDetailViewModel
    @EnvironmentObject private var audioPlayer: AudioPlayerManager
    
    init(surah: Surah) {
        self.surah = surah
        _viewModel = StateObject(wrappedValue: SurahDetailViewModel(surah: surah))
    }
    
    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                loadingView
            } else if let error = viewModel.error {
                errorView(message: error)
            } else {
                surahContent
            }
        }
        .navigationTitle("Surah \(surah.id)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Picker("Reciter", selection: $viewModel.selectedReciter) {
                        ForEach(Reciter.popular) { reciter in
                            Text(reciter.englishName).tag(reciter)
                        }
                    }
                } label: {
                    Image(systemName: "person.wave.2")
                        .foregroundColor(Theme.Colors.accent)
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    // Share functionality
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(Theme.Colors.accent)
                }
            }
        }
        .task {
            await viewModel.loadSurahDetail()
        }
        .onChange(of: viewModel.selectedReciter) { _, _ in
            Task {
                await viewModel.loadSurahDetail()
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(Theme.Colors.accent)
            
            Text("Loading Ayahs...")
                .font(Theme.Typography.headline)
                .foregroundColor(Theme.Colors.primaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var surahContent: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // Surah Header
                surahHeader
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.top, Theme.Spacing.lg)
                    .padding(.bottom, Theme.Spacing.md)
                
                // Bismillah (except for Surah 9 and Surah 1)
                if surah.id != 1 && surah.id != 9 {
                    bismillahCard
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.bottom, Theme.Spacing.lg)
                }
                
                // Ayahs
                ForEach(viewModel.ayahs, id: \.number) { ayah in
                    AyahRow(
                        ayah: ayah,
                        isPlaying: audioPlayer.currentAyah?.number == ayah.number,
                        onTap: {
                            Task {
                                await viewModel.playAyah(ayah)
                            }
                        }
                    )
                    
                    Divider()
                        .background(Theme.Colors.stroke)
                        .padding(.leading, Theme.Spacing.md)
                }
                
                // Bottom spacing for mini player
                Color.clear.frame(height: 100)
            }
        }
        .overlay(alignment: .bottom) {
            MiniPlayerView()
                .environmentObject(audioPlayer)
        }
    }
    
    private var surahHeader: some View {
        VStack(spacing: Theme.Spacing.sm) {
            // Arabic name
            Text(surah.name)
                .font(Theme.Typography.arabicLarge)
                .foregroundColor(Theme.Colors.primaryText)
            
            // English name & translation
            Text(surah.englishName)
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.Colors.primaryText)
            
            Text(surah.englishNameTranslation)
                .font(Theme.Typography.callout)
                .foregroundColor(Theme.Colors.secondaryText)
            
            // Metadata
            HStack(spacing: Theme.Spacing.sm) {
                Label("\(surah.numberOfAyahs) Ayahs", systemImage: "book.closed")
                Text("•")
                Text(surah.revelationType.rawValue.capitalized)
            }
            .font(Theme.Typography.caption)
            .foregroundColor(Theme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var bismillahCard: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ")
                .font(Theme.Typography.arabicMedium)
                .foregroundColor(Theme.Colors.primaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.accentLight)
        .cornerRadius(Theme.CornerRadius.md)
    }
    
    private func errorView(message: String) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.secondaryText)
            
            Text("Something went wrong")
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.Colors.primaryText)
            
            Text(message)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)
            
            Button {
                Task { await viewModel.loadSurahDetail() }
            } label: {
                Text("Retry")
                    .font(Theme.Typography.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .padding(.vertical, Theme.Spacing.md)
                    .background(Theme.Colors.accent)
                    .cornerRadius(Theme.CornerRadius.md)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Ayah Row
struct AyahRow: View {
    let ayah: AudioAyah
    let isPlaying: Bool
    let onTap: () -> Void
    
    @State private var isCached = false
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: Theme.Spacing.md) {
                // Number & Status
                HStack {
                    // Number
                    HStack(spacing: 6) {
                        Circle()
                            .fill(isPlaying ? Theme.Colors.accent : Theme.Colors.secondaryText.opacity(0.2))
                            .frame(width: 8, height: 8)
                        
                        Text("\(ayah.numberInSurah)")
                            .font(Theme.Typography.headline)
                            .foregroundColor(isPlaying ? Theme.Colors.accent : Theme.Colors.secondaryText)
                    }
                    
                    Spacer()
                    
                    // Status icons
                    HStack(spacing: Theme.Spacing.sm) {
                        if isPlaying {
                            Image(systemName: "waveform")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.Colors.accent)
                        }
                        
                        if isCached {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.Colors.success)
                        }
                        
                        Button {
                            // Bookmark action
                        } label: {
                            Image(systemName: "bookmark")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.Colors.secondaryText)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // Arabic Text
                Text(ayah.text)
                    .font(Theme.Typography.arabicBody)
                    .foregroundColor(Theme.Colors.primaryText)
                    .multilineTextAlignment(.trailing)
                    .lineSpacing(8)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(Theme.Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(isPlaying ? Theme.Colors.accentLight : Color.clear)
        .accessibilityLabel("Ayah \(ayah.numberInSurah)")
        .accessibilityHint(isPlaying ? "Currently playing" : "Double tap to play")
        .task(id: ayah.number) {
            isCached = await AudioCacheManager.shared.isAudioCached(for: ayah.audio)
        }
    }
}

// MARK: - Modern Ayah Card (Legacy)
private struct ModernAyahCard: View {
    let ayah: AudioAyah
    let isPlaying: Bool
    let onTap: () -> Void
    
    @State private var isCached = false
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 16) {
                // Ayah number and status
                HStack {
                    // Ayah number badge
                    HStack(spacing: 6) {
                        Image(systemName: isPlaying ? "waveform" : "circle.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text("\(ayah.numberInSurah)")
                            .font(.system(size: 13, weight: .bold))
                    }
                    .foregroundStyle(isPlaying ? Color(red: 0.4, green: 0.7, blue: 1.0) : .white.opacity(0.6))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(isPlaying ? Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.2) : Color.white.opacity(0.08))
                    )
                    
                    Spacer()
                    
                    // Play indicator
                    if isPlaying {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color(red: 0.4, green: 0.7, blue: 1.0))
                                .frame(width: 6, height: 6)
                            Text("Playing")
                                .font(.caption2)
                                .foregroundStyle(Color(red: 0.4, green: 0.7, blue: 1.0))
                        }
                    } else if isCached {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.green.opacity(0.8))
                    }
                }
                
                // Arabic text
                Text(ayah.text)
                    .font(.system(size: 22, weight: .medium, design: .serif))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.trailing)
                    .lineSpacing(8)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(20)
            .background(
                ZStack {
                    // Card background
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(
                            isPlaying ?
                            LinearGradient(
                                colors: [
                                    Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.15),
                                    Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.08)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ) :
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.08),
                                    Color.white.opacity(0.04)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Border
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(
                            isPlaying ?
                            Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.3) :
                            Color.white.opacity(0.1),
                            lineWidth: 1.5
                        )
                    
                    // Glow effect when playing
                    if isPlaying {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.1),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 200
                                )
                            )
                    }
                }
            )
            .shadow(
                color: isPlaying ? Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.2) : .black.opacity(0.2),
                radius: isPlaying ? 12 : 8,
                x: 0,
                y: 4
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ayah \(ayah.numberInSurah)")
        .accessibilityHint(isPlaying ? "Currently playing" : "Double tap to play")
        .task(id: ayah.number) {
            isCached = await AudioCacheManager.shared.isAudioCached(for: ayah.audio)
        }
    }
}

// MARK: - Modern Playback Controls
private struct ModernPlaybackControls: View {
    
    @EnvironmentObject var audioPlayer: AudioPlayerManager
    
    var body: some View {
        VStack(spacing: 0) {
            // Glassmorphic container
            VStack(spacing: 16) {
                // Current ayah info
                if let ayah = audioPlayer.currentAyah,
                   let surah = audioPlayer.currentSurah {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(surah.englishName)
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text("Ayah \(ayah.numberInSurah) of \(surah.numberOfAyahs)")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        
                        Spacer()
                        
                        Text(surah.edition.englishName)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.6))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                }
                
                // Main playback controls
                HStack(spacing: 40) {
                    // Previous
                    Button {
                        Task {
                            await audioPlayer.playPreviousAyah()
                        }
                    } label: {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white)
                    }
                    .accessibilityLabel("Previous ayah")
                    
                    // Play/Pause
                    Button {
                        audioPlayer.togglePlayPause()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.4, green: 0.7, blue: 1.0),
                                            Color(red: 0.5, green: 0.75, blue: 1.0)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 64, height: 64)
                                .shadow(color: Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.4), radius: 12, x: 0, y: 4)
                            
                            Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(.white)
                                .offset(x: audioPlayer.isPlaying ? 0 : 2)
                        }
                    }
                    .accessibilityLabel(audioPlayer.isPlaying ? "Pause" : "Play")
                    
                    // Next
                    Button {
                        Task {
                            await audioPlayer.playNextAyah()
                        }
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white)
                    }
                    .accessibilityLabel("Next ayah")
                }
                
                // Additional controls
                HStack {
                    // Loop
                    Button {
                        audioPlayer.toggleLoop()
                    } label: {
                        Image(systemName: audioPlayer.isLooping ? "repeat.1" : "repeat")
                            .font(.system(size: 16))
                            .foregroundStyle(audioPlayer.isLooping ? Color(red: 0.4, green: 0.7, blue: 1.0) : .white.opacity(0.5))
                    }
                    .accessibilityLabel("Loop current ayah")
                    
                    Spacer()
                    
                    // Playback speed
                    Menu {
                        ForEach([0.75, 1.0, 1.25, 1.5], id: \.self) { speed in
                            Button("\(speed, specifier: "%.2f")x") {
                                audioPlayer.setPlaybackRate(Float(speed))
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "gauge.with.dots.needle.50percent")
                            Text("\(audioPlayer.playbackRate, specifier: "%.2f")x")
                        }
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.1))
                        )
                    }
                    .accessibilityLabel("Playback speed")
                }
            }
            .padding(20)
            .background(
                ZStack {
                    // Glassmorphic background
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.15, green: 0.15, blue: 0.25).opacity(0.95),
                                    Color(red: 0.1, green: 0.1, blue: 0.2).opacity(0.95)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            Color.white.opacity(0.2),
                                            Color.white.opacity(0.05)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                    
                    // Subtle glow
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.08),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                }
            )
            .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: -5)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
    }
}

#Preview {
    NavigationStack {
        SurahDetailView(surah: Surah(
            id: 1,
            name: "Al-Fatihah",
            englishName: "The Opening",
            englishNameTranslation: "The Opening",
            numberOfAyahs: 7,
            revelationType: .meccan
        ))
    }
    .environmentObject(AudioPlayerManager.shared)
}
