//
//  SurahListViewRedesigned.swift
//  Sawt
//
//  Clean Surah List with Fast Search & Filters
//

import SwiftUI

struct SurahListViewRedesigned: View {
    
    @StateObject private var viewModel = SurahListViewModel()
    @EnvironmentObject private var audioPlayer: AudioPlayerManager
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedFilter: FilterType = .all
    @State private var scrollOffset: CGFloat = 0
    
    // Computed property for dynamic font size based on scroll
    private var titleFont: Font {
        let normalSize: CGFloat = 28
        let compactSize: CGFloat = 20
        let threshold: CGFloat = 50
        
        if scrollOffset > threshold {
            return .system(size: compactSize, weight: .bold)
        } else if scrollOffset > 0 {
            let progress = scrollOffset / threshold
            let size = normalSize - (progress * (normalSize - compactSize))
            return .system(size: size, weight: .bold)
        }
        return .system(size: normalSize, weight: .bold)
    }
    
    enum FilterType: String, CaseIterable {
        case all = "All"
        case downloaded = "Downloaded"
        case favorites = "Favorites"
        case meccan = "Meccan"
        case medinan = "Medinan"
    }
    
    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Header (scroll-aware)
                customHeader
                
                // Search Bar (sticky)
                searchBar
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.Colors.background)
                
                // Filter Chips (sticky)
                filterChips
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.bottom, Theme.Spacing.sm)
                    .background(Theme.Colors.background)
                
                // Surah List with scroll detection
                if viewModel.isLoading {
                    loadingView
                } else if let error = viewModel.error {
                    errorView(message: error)
                } else {
                    surahListWithScrollDetection
                }
            }
        }
        .navigationBarHidden(true)
        .task {
            await viewModel.loadSurahs()
        }
        .overlay(alignment: .bottom) {
            MiniPlayerRedesigned()
                .environmentObject(audioPlayer)
        }
    }
    
    // MARK: - Custom Header (Scroll-Aware)
    private var customHeader: some View {
        HStack(spacing: Theme.Spacing.md) {
            // Back button (left)
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Theme.Colors.primaryText)
                    .frame(width: 44, height: 44)
            }
            
            Spacer()
            
            // Title (centered)
            Text("Surahs")
                .font(titleFont)
                .foregroundColor(Theme.Colors.primaryText)
                .animation(.easeInOut(duration: 0.2), value: scrollOffset)
            
            Spacer()
            
            // Empty space for symmetry (same width as back button)
            Color.clear
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.sm)
        .background(Theme.Colors.background)
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16))
                .foregroundColor(Theme.Colors.secondaryText)
            
            TextField("Search surahs...", text: $searchText)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.primaryText)
            
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.Colors.tertiaryText)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.pill)
        .shadow(color: Theme.Elevation.low.color, radius: 2, y: 1)
    }
    
    // MARK: - Filter Chips
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(FilterType.allCases, id: \.self) { filter in
                    FilterChipButton(
                        title: filter.rawValue,
                        isSelected: selectedFilter == filter
                    ) {
                        withAnimation(Theme.Animation.fast) {
                            selectedFilter = filter
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Surah List with Scroll Detection
    private var surahListWithScrollDetection: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.sm) {
                // Scroll detection using GeometryReader at the top
                GeometryReader { geo in
                    Color.clear
                        .preference(key: ScrollOffsetPreferenceKey.self, value: -geo.frame(in: .named("scroll")).minY)
                }
                .frame(height: 0)
                
                ForEach(filteredSurahs) { surah in
                    NavigationLink(destination: SurahDetailViewRedesigned(surah: surah)) {
                        SurahRowModern(surah: surah)
                    }
                }
                
                // Extra space if mini player is showing
                if audioPlayer.currentSurah != nil {
                    Color.clear.frame(height: 100)
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
        .coordinateSpace(name: "scroll")
        .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
            scrollOffset = value
        }
    }
    
    // MARK: - Preference Key for Scroll Offset
    struct ScrollOffsetPreferenceKey: PreferenceKey {
        static var defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
            value = nextValue()
        }
    }
    
    // MARK: - Surah List (Legacy - Kept for reference)
    private var surahList: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.sm) {
                ForEach(filteredSurahs) { surah in
                    NavigationLink(destination: SurahDetailViewRedesigned(surah: surah)) {
                        SurahRowModern(surah: surah)
                    }
                }
                
                // Extra space if mini player is showing
                if audioPlayer.currentSurah != nil {
                    Color.clear.frame(height: 100)
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
    
    private var filteredSurahs: [Surah] {
        var surahs = viewModel.surahs
        
        // Apply filter
        switch selectedFilter {
        case .all:
            break
        case .downloaded:
            // Filter downloaded (placeholder)
            break
        case .favorites:
            // Filter favorites (placeholder)
            break
        case .meccan:
            surahs = surahs.filter { $0.revelationType == .meccan }
        case .medinan:
            surahs = surahs.filter { $0.revelationType == .medinan }
        }
        
        // Apply search
        if !searchText.isEmpty {
            surahs = surahs.filter { surah in
                surah.englishName.localizedCaseInsensitiveContains(searchText) ||
                surah.name.localizedCaseInsensitiveContains(searchText) ||
                surah.englishNameTranslation.localizedCaseInsensitiveContains(searchText) ||
                String(surah.id).contains(searchText)
            }
        }
        
        return surahs
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(Theme.Colors.primary)
            
            Text("Loading Surahs...")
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
                Task { await viewModel.loadSurahs() }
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
}

// MARK: - Surah Row Modern
struct SurahRowModern: View {
    let surah: Surah
    
    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            // Number capsule
            Text("\(surah.id)")
                .font(Theme.Typography.callout.weight(.semibold))
                .foregroundColor(Theme.Colors.primary)
                .frame(width: 40, height: 40)
                .background(Theme.Colors.accentLight)
                .clipShape(Circle())
            
            // Info stack
            VStack(alignment: .leading, spacing: 4) {
                // Arabic name + English
                HStack {
                    Text(surah.englishName)
                        .font(Theme.Typography.headline)
                        .foregroundColor(Theme.Colors.primaryText)
                    
                    Spacer()
                    
                    Text(surah.name)
                        .font(Theme.Typography.arabicCaptionFallback)
                        .foregroundColor(Theme.Colors.primaryText)
                }
                
                // Translation + Ayah count
                HStack {
                    Text(surah.englishNameTranslation)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                    
                    Text("•")
                        .foregroundColor(Theme.Colors.tertiaryText)
                    
                    Text("\(surah.numberOfAyahs) ayahs")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                }
            }
            
            // Icons (download status, favorite)
            HStack(spacing: Theme.Spacing.xs) {
                // Placeholder for download/favorite icons
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.Colors.tertiaryText)
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.md)
        .contentShape(Rectangle())
    }
}

// MARK: - Filter Chip Button
struct FilterChipButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typography.callout.weight(isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : Theme.Colors.primaryText)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(isSelected ? Theme.Colors.primary : Theme.Colors.cardBackground)
                .cornerRadius(Theme.CornerRadius.pill)
                .shadow(color: isSelected ? Theme.Colors.primary.opacity(0.2) : Theme.Elevation.low.color, radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        SurahListViewRedesigned()
            .environmentObject(AudioPlayerManager.shared)
    }
}
