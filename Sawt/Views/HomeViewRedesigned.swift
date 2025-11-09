//
//  HomeViewRedesigned.swift
//  Sawt
//
//  Modern, Clean Home Screen
//

import SwiftUI

struct HomeViewRedesigned: View {
    
    @State private var selectedTab: HomeTab? = nil
    @State private var lastPlayedSurah: Surah? = nil
    @State private var recentSurahs: [Surah] = []
    @StateObject private var viewModel = SurahListViewModel()
    @EnvironmentObject private var audioPlayer: AudioPlayerManager
    
    enum HomeTab {
        case quran
        case dua
        case adhan
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    // Header: Greeting + Subtitle
                    headerSection
                    
                    // Continue Listening Card (if active)
                    if let lastPlayed = lastPlayedSurah {
                        ContinueListeningSection(surah: lastPlayed)
                            .environmentObject(audioPlayer)
                    } else if audioPlayer.currentSurah != nil {
                        ContinueListeningSection()
                            .environmentObject(audioPlayer)
                    }
                    
                    // Quick Actions Pills
                    quickActionsPills
                    
                    // Recently Played (if available)
                    if !recentSurahs.isEmpty {
                        recentlyPlayedSection
                    }
                    
                    // Browse Blocks (2-up cards)
                    browseBlocksSection
                    
                    // Bottom spacing for mini player
                    if audioPlayer.currentSurah != nil {
                        Color.clear.frame(height: 100)
                    }
                }
                .padding(.vertical, Theme.Spacing.lg)
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .task {
                await loadRecentHistory()
            }
            .navigationDestination(item: $selectedTab) { tab in
                switch tab {
                case .quran:
                    SurahListViewRedesigned()
                case .dua:
                    ComingSoonView(feature: "Dua")
                case .adhan:
                    ComingSoonView(feature: "Adhan")
                }
            }
                    .overlay(alignment: .bottom) {
            MiniPlayerRedesigned()
                .environmentObject(audioPlayer)
        }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            // Greeting
            Text("As-salamu alaykum")
                .font(Theme.Typography.largeTitle)
                .foregroundColor(Theme.Colors.primaryText)
            
            // Subtitle (simple, no Resume button)
            Text("Recite and reflect on the Quran")
                .font(Theme.Typography.callout)
                .foregroundColor(Theme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.Spacing.lg)
    }
    
    // MARK: - Quick Actions Pills
    private var quickActionsPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                QuickActionPill(icon: "magnifyingglass", title: "Search") {
                    // Search action
                }
                
                QuickActionPill(icon: "arrow.down.circle", title: "Downloaded") {
                    // Filter downloaded
                }
                
                QuickActionPill(icon: "heart", title: "Favorites") {
                    // Show favorites
                }
                
                QuickActionPill(icon: "person.wave.2", title: "Reciters") {
                    // Choose reciter
                }
                
                QuickActionPill(icon: "book.closed", title: "Juz") {
                    // Browse by Juz
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
    
    // MARK: - Recently Played
    private var recentlyPlayedSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Recently Played")
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.Colors.primaryText)
                .padding(.horizontal, Theme.Spacing.lg)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.Spacing.md) {
                    ForEach(recentSurahs) { surah in
                        RecentSurahChip(surah: surah, progress: 0.0)
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)
            }
        }
    }
    
    // MARK: - Browse Blocks
    private var browseBlocksSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Browse")
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.Colors.primaryText)
                .padding(.horizontal, Theme.Spacing.lg)
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: Theme.Spacing.md),
                GridItem(.flexible(), spacing: Theme.Spacing.md)
            ], spacing: Theme.Spacing.md) {
                BrowseCard(icon: "book.closed.fill", title: "All Surahs", count: "114") {
                    selectedTab = .quran
                }
                
                BrowseCard(icon: "square.grid.3x3.fill", title: "By Juz", count: "30") {
                    // Browse Juz
                }
                
                BrowseCard(icon: "person.wave.2.fill", title: "Reciters", count: "12") {
                    // Browse reciters
                }
                
                BrowseCard(icon: "clock.arrow.circlepath", title: "Last Read", count: nil) {
                    // Last read
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
    
    // MARK: - Helper Methods
    private func loadRecentHistory() async {
        // Load surahs first
        await viewModel.loadSurahs()
        
        // Get last played from Core Data
        if let lastPlayed = PersistenceController.shared.getLastPlayedAyah() {
            lastPlayedSurah = viewModel.surahs.first { $0.id == lastPlayed.surahNumber }
        }
        
        // Get recent history and filter for distinct/unique surahs only
        let historyEntities = PersistenceController.shared.fetchRecentHistory(limit: 20)
        
        // Use a Set to track seen surah numbers and filter duplicates
        var seenSurahNumbers = Set<Int>()
        var uniqueSurahs: [Surah] = []
        
        for entity in historyEntities {
            let surahNumber = Int(entity.surahNumber)
            
            // Only add if we haven't seen this surah before
            if !seenSurahNumbers.contains(surahNumber) {
                if let surah = viewModel.surahs.first(where: { $0.id == surahNumber }) {
                    uniqueSurahs.append(surah)
                    seenSurahNumbers.insert(surahNumber)
                }
            }
            
            // Stop once we have 5 unique surahs
            if uniqueSurahs.count >= 5 {
                break
            }
        }
        
        recentSurahs = uniqueSurahs
    }
}

// MARK: - Continue Listening Section
struct ContinueListeningSection: View {
    @EnvironmentObject var audioPlayer: AudioPlayerManager
    let surah: Surah?
    
    init(surah: Surah? = nil) {
        self.surah = surah
    }
    
    // Helper properties to work with both Surah and AudioEditionData
    private var displayName: String? {
        if let surah = surah {
            return surah.englishName
        } else if let audioSurah = audioPlayer.currentSurah {
            return audioSurah.englishName
        }
        return nil
    }
    
    private var displayAyahCount: Int? {
        if let surah = surah {
            return surah.numberOfAyahs
        } else if let audioSurah = audioPlayer.currentSurah {
            return audioSurah.ayahs.count
        }
        return nil
    }
    
    var body: some View {
        // Check if we have something to display
        guard let name = displayName, let ayahCount = displayAyahCount else {
            return AnyView(EmptyView())
        }
        
        let ayah = audioPlayer.currentAyah
        let progress = ayah != nil ? CGFloat(ayah!.numberInSurah) / CGFloat(ayahCount) : 0.0
        
        return AnyView(
            VStack(spacing: 0) {
                // Card content
                HStack(spacing: Theme.Spacing.md) {
                    // Progress ring
                    ZStack {
                        Circle()
                            .stroke(Theme.Colors.strokeLight, lineWidth: 3)
                            .frame(width: 56, height: 56)
                        
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(Theme.Colors.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .frame(width: 56, height: 56)
                            .rotationEffect(.degrees(-90))
                        
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Theme.Colors.primary)
                    }
                    
                    // Info
                    VStack(alignment: .leading, spacing: 4) {
                        Text(name)
                            .font(Theme.Typography.headline)
                            .foregroundColor(Theme.Colors.primaryText)
                        
                        if let ayah = ayah {
                            Text("Ayah \(ayah.numberInSurah) of \(ayahCount)")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.secondaryText)
                        } else {
                            Text("\(ayahCount) ayahs")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.secondaryText)
                        }
                    }
                    
                    Spacer()
                    
                    // Play button
                    Button {
                        if let ayah = ayah {
                            audioPlayer.togglePlayPause()
                        } else {
                            // Navigate to surah detail
                        }
                    } label: {
                        Image(systemName: ayah != nil && audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Theme.Colors.primary)
                            .clipShape(Circle())
                    }
                }
                .padding(Theme.Spacing.md)
            }
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Theme.CornerRadius.lg)
            .shadow(color: Theme.Elevation.low.color, radius: Theme.Elevation.low.radius, y: Theme.Elevation.low.y)
            .padding(.horizontal, Theme.Spacing.lg)
        )
    }
}

// MARK: - Quick Action Pill
struct QuickActionPill: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                Text(title)
                    .font(Theme.Typography.callout)
            }
            .foregroundColor(Theme.Colors.primaryText)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Theme.CornerRadius.pill)
            .shadow(color: Theme.Elevation.low.color, radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Recent Surah Chip
struct RecentSurahChip: View {
    let surah: Surah
    let progress: Double
    
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            // Progress ring
            ZStack {
                Circle()
                    .stroke(Theme.Colors.strokeLight, lineWidth: 2)
                    .frame(width: 48, height: 48)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Theme.Colors.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 48, height: 48)
                    .rotationEffect(.degrees(-90))
                
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.Colors.primary)
            }
            
            // Surah name
            Text(surah.englishName)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.primaryText)
                .lineLimit(1)
        }
        .frame(width: 80)
        .padding(Theme.Spacing.sm)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.md)
        .shadow(color: Theme.Elevation.low.color, radius: 2, y: 1)
    }
}

// MARK: - Browse Card
struct BrowseCard: View {
    let icon: String
    let title: String
    let count: String?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .light))
                    .foregroundColor(Theme.Colors.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(Theme.Typography.headline)
                        .foregroundColor(Theme.Colors.primaryText)
                    
                    if let count = count {
                        Text(count)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 140)
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Theme.CornerRadius.lg)
            .shadow(color: Theme.Elevation.low.color, radius: Theme.Elevation.low.radius, y: Theme.Elevation.low.y)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeViewRedesigned()
        .environmentObject(AudioPlayerManager.shared)
}
