//
//  SurahDetailViewRedesigned.swift
//  Sawt
//
//  Modern Surah Detail with Clean Ayah List
//

import SwiftUI

struct SurahDetailViewRedesigned: View {
    
    let surah: Surah
    
    @StateObject private var viewModel: SurahDetailViewModel
    @EnvironmentObject private var audioPlayer: AudioPlayerManager
    @Environment(\.dismiss) private var dismiss
    @State private var showReciterSheet = false
    @State private var showSpeedSheet = false
    @State private var isDownloading = false
    @State private var downloadProgress: Double = 0.0
    
    init(surah: Surah) {
        self.surah = surah
        _viewModel = StateObject(wrappedValue: SurahDetailViewModel(surah: surah))
    }
    
    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Header
                customHeader
                
                if viewModel.isLoading {
                    loadingView
                } else if let error = viewModel.error {
                    errorView(message: error)
                } else {
                    surahContent
                }
            }
        }
        .navigationBarHidden(true)
        .task {
            await viewModel.loadSurahDetail()
        }
        .onChange(of: viewModel.selectedReciter) { _, _ in
            Task {
                await viewModel.loadSurahDetail()
            }
        }
        .overlay(alignment: .bottom) {
            MiniPlayerRedesigned()
                .environmentObject(audioPlayer)
        }
        .sheet(isPresented: $showReciterSheet) {
            ReciterSelectionSheet(
                selectedReciter: $viewModel.selectedReciter,
                reciters: Reciter.popular
            )
        }
    }
    
    // MARK: - Custom Header
    private var customHeader: some View {
        VStack(spacing: 0) {
            HStack {
                // Back button
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Theme.Colors.primaryText)
                        .frame(width: 44, height: 44)
                }
                
                Spacer()
                
                // Actions
                HStack(spacing: Theme.Spacing.sm) {
                    Button {
                        Task {
                            await downloadSurah()
                        }
                    } label: {
                        if isDownloading {
                            ProgressView()
                                .scaleEffect(0.8)
                                .frame(width: 44, height: 44)
                        } else {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(Theme.Colors.primary)
                                .frame(width: 44, height: 44)
                        }
                    }
                    .disabled(isDownloading)
                    
                    Button {
                        // Favorite
                    } label: {
                        Image(systemName: "heart")
                            .font(.system(size: 20))
                            .foregroundColor(Theme.Colors.primaryText)
                            .frame(width: 44, height: 44)
                    }
                    
                    Button {
                        // Share
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 20))
                            .foregroundColor(Theme.Colors.primaryText)
                            .frame(width: 44, height: 44)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.top, Theme.Spacing.sm)
            
            // Surah Header Info
            VStack(spacing: Theme.Spacing.sm) {
                Text(surah.name)
                    .font(Theme.Typography.arabicLargeFallback)
                    .foregroundColor(Theme.Colors.primaryText)
                
                Text(surah.englishName)
                    .font(Theme.Typography.title1)
                    .foregroundColor(Theme.Colors.primaryText)
                
                Text(surah.englishNameTranslation)
                    .font(Theme.Typography.callout)
                    .foregroundColor(Theme.Colors.secondaryText)
                
                HStack(spacing: Theme.Spacing.xs) {
                    Text("\(surah.numberOfAyahs) ayahs")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                    
                    Text("•")
                        .foregroundColor(Theme.Colors.tertiaryText)
                    
                    Text(surah.revelationType.rawValue.capitalized)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                }
            }
            .padding(.vertical, Theme.Spacing.md)
            
            Divider()
                .background(Theme.Colors.stroke)
        }
    }
    
    // MARK: - Controls Bar
    private var controlsBar: some View {
        HStack(spacing: Theme.Spacing.sm) {
            // Reciter selector
            Button {
                showReciterSheet = true
            } label: {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "person.wave.2")
                        .font(.system(size: 14))
                    Text(viewModel.selectedReciter.englishName)
                        .font(Theme.Typography.callout)
                        .lineLimit(1)
                }
                .foregroundColor(Theme.Colors.primaryText)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Colors.cardBackground)
                .cornerRadius(Theme.CornerRadius.pill)
                .shadow(color: Theme.Elevation.low.color, radius: 2, y: 1)
            }
            
            Spacer()
            
            // Speed button
            Button {
                showSpeedSheet = true
            } label: {
                HStack(spacing: Theme.Spacing.xxs) {
                    Text("\(audioPlayer.playbackRate, specifier: "%.1f")×")
                        .font(Theme.Typography.callout.weight(.medium))
                }
                .foregroundColor(Theme.Colors.primaryText)
                .frame(width: 44, height: 32)
                .background(Theme.Colors.cardBackground)
                .cornerRadius(Theme.CornerRadius.sm)
                .shadow(color: Theme.Elevation.low.color, radius: 2, y: 1)
            }
            
            // Repeat button
            Button {
                audioPlayer.toggleLoop()
            } label: {
                Image(systemName: audioPlayer.isLooping ? "repeat.1" : "repeat")
                    .font(.system(size: 16))
                    .foregroundColor(audioPlayer.isLooping ? Theme.Colors.primary : Theme.Colors.primaryText)
                    .frame(width: 44, height: 32)
                    .background(Theme.Colors.cardBackground)
                    .cornerRadius(Theme.CornerRadius.sm)
                    .shadow(color: Theme.Elevation.low.color, radius: 2, y: 1)
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.Colors.background)
    }
    
    // MARK: - Surah Content
    private var surahContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Controls
                controlsBar
                
                // Bismillah (except Surah 9 and 1)
                if surah.id != 1 && surah.id != 9 {
                    bismillahCard
                        .padding(.horizontal, Theme.Spacing.lg)
                        .padding(.vertical, Theme.Spacing.md)
                }
                
                // Ayah List
                LazyVStack(spacing: 0) {
                    ForEach(viewModel.ayahs, id: \.number) { ayah in
                        AyahRowRedesigned(
                            ayah: ayah,
                            isPlaying: audioPlayer.currentAyah?.number == ayah.number,
                            onTap: {
                                Task {
                                    await viewModel.playAyah(ayah)
                                }
                            }
                        )
                        
                        if ayah.number < viewModel.ayahs.last?.number ?? 0 {
                            Divider()
                                .background(Theme.Colors.stroke)
                                .padding(.leading, Theme.Spacing.lg)
                        }
                    }
                }
                
                // Bottom spacing for mini player
                Color.clear.frame(height: 120)
            }
        }
    }
    
    // MARK: - Bismillah Card
    private var bismillahCard: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ")
                .font(Theme.Typography.arabicMediumFallback)
                .foregroundColor(Theme.Colors.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.md)
        .background(
            LinearGradient(
                colors: [
                    Theme.Colors.accentLight,
                    Theme.Colors.accentLight.opacity(0.3)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(Theme.CornerRadius.md)
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(Theme.Colors.primary)
            
            Text("Loading Ayahs...")
                .font(Theme.Typography.callout)
                .foregroundColor(Theme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Error View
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
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.Colors.primary)
                    .cornerRadius(Theme.CornerRadius.pill)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Helper Methods
    private func downloadSurah() async {
        isDownloading = true
        downloadProgress = 0.0
        
        let totalAyahs = viewModel.ayahs.count
        var downloaded = 0
        
        for ayah in viewModel.ayahs {
            await AudioCacheManager.shared.cacheAudio(from: ayah.audio)
            downloaded += 1
            downloadProgress = Double(downloaded) / Double(totalAyahs)
        }
        
        isDownloading = false
    }
}

// MARK: - Ayah Row Redesigned
struct AyahRowRedesigned: View {
    let ayah: AudioAyah
    let isPlaying: Bool
    let onTap: () -> Void
    
    @State private var isCached = false
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .trailing, spacing: Theme.Spacing.md) {
                // Controls row
                HStack {
                    // Ayah number
                    HStack(spacing: 4) {
                        Circle()
                            .fill(isPlaying ? Theme.Colors.accent : Theme.Colors.strokeLight)
                            .frame(width: 6, height: 6)
                        
                        Text("\(ayah.numberInSurah)")
                            .font(Theme.Typography.callout.weight(.medium))
                            .foregroundColor(isPlaying ? Theme.Colors.primary : Theme.Colors.secondaryText)
                    }
                    
                    Spacer()
                    
                    // Action icons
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
                            // Bookmark
                        } label: {
                            Image(systemName: "bookmark")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.Colors.secondaryText)
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            // Copy
                        } label: {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.Colors.secondaryText)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // Arabic text (RTL)
                Text(ayah.text)
                    .font(Theme.Typography.arabicBodyFallback)
                    .foregroundColor(Theme.Colors.primaryText)
                    .multilineTextAlignment(.trailing)
                    .lineSpacing(10)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .environment(\.layoutDirection, .rightToLeft)
            }
            .padding(Theme.Spacing.lg)
            .contentShape(Rectangle())
            .background(isPlaying ? Theme.Colors.accentLight : Color.clear)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ayah \(ayah.numberInSurah)")
        .accessibilityHint(isPlaying ? "Currently playing" : "Double tap to play")
        .task(id: ayah.number) {
            isCached = await AudioCacheManager.shared.isAudioCached(for: ayah.audio)
        }
    }
}

// MARK: - Reciter Selection Sheet
struct ReciterSelectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedReciter: Reciter
    let reciters: [Reciter]
    
    var body: some View {
        NavigationStack {
            List(reciters) { reciter in
                Button {
                    selectedReciter = reciter
                    dismiss()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(reciter.englishName)
                                .font(Theme.Typography.headline)
                                .foregroundColor(Theme.Colors.primaryText)
                            
                            Text(reciter.name)
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.Colors.secondaryText)
                        }
                        
                        Spacer()
                        
                        if reciter.id == selectedReciter.id {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Theme.Colors.primary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .navigationTitle("Select Reciter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    NavigationStack {
        SurahDetailViewRedesigned(surah: Surah(
            id: 1,
            name: "الفاتحة",
            englishName: "Al-Fatihah",
            englishNameTranslation: "The Opening",
            numberOfAyahs: 7,
            revelationType: .meccan
        ))
    }
    .environmentObject(AudioPlayerManager.shared)
}
