//
//  MiniPlayerView.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import SwiftUI

/// Persistent mini player visible across all pages when audio is playing
struct MiniPlayerView: View {
    
    @EnvironmentObject var audioPlayer: AudioPlayerManager
    
    var body: some View {
        if audioPlayer.currentSurah != nil && audioPlayer.currentAyah != nil {
            VStack(spacing: 0) {
                // Divider line
                Divider()
                    .background(Theme.Colors.stroke)
                
                // Mini Player Bar
                miniPlayerBar
                    .background(Theme.Colors.cardBackground)
                    .shadow(
                        color: Theme.Elevation.medium.color,
                        radius: Theme.Elevation.medium.radius,
                        x: Theme.Elevation.medium.x,
                        y: Theme.Elevation.medium.y * -1
                    )
            }
        }
    }
    
    private var miniPlayerBar: some View {
        HStack(spacing: Theme.Spacing.md) {
            // Volume Icon
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 16))
                .foregroundColor(Theme.Colors.accent)
            
            // Surah info
            VStack(alignment: .leading, spacing: 2) {
                if let surah = audioPlayer.currentSurah {
                    Text(surah.englishName)
                        .font(Theme.Typography.headline)
                        .foregroundColor(Theme.Colors.primaryText)
                        .lineLimit(1)
                    
                    if let ayah = audioPlayer.currentAyah {
                        Text("Ayah \(ayah.numberInSurah) of \(surah.numberOfAyahs)")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.secondaryText)
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
            
            // Playback controls
            HStack(spacing: Theme.Spacing.lg) {
                // Previous
                Button {
                    Task {
                        await audioPlayer.playPreviousAyah()
                    }
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.Colors.primaryText)
                }
                .buttonStyle(.plain)
                
                // Play/Pause
                Button {
                    audioPlayer.togglePlayPause()
                } label: {
                    Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.Colors.accent)
                        .frame(width: 36, height: 36)
                        .background(
                            Circle()
                                .fill(Theme.Colors.accentLight)
                        )
                }
                .buttonStyle(.plain)
                
                // Next
                Button {
                    Task {
                        await audioPlayer.playNextAyah()
                    }
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.Colors.primaryText)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .contentShape(Rectangle())
    }
}

#Preview {
    VStack {
        Spacer()
        MiniPlayerView()
            .environmentObject(AudioPlayerManager.shared)
    }
    .background(Theme.Colors.background)
}
