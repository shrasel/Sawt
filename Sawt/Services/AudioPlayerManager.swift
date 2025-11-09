//
//  AudioPlayerManager.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import Foundation
import AVFoundation
import MediaPlayer
import Combine
import UIKit

/// Manages audio playback with CarPlay integration
@MainActor
class AudioPlayerManager: NSObject, ObservableObject {
    
    static let shared = AudioPlayerManager()
    
    // MARK: - Published Properties
    @Published private(set) var isPlaying = false
    @Published private(set) var currentAyah: AudioAyah?
    @Published private(set) var currentSurah: AudioEditionData?
    @Published private(set) var playbackRate: Float = 1.0
    @Published private(set) var isLooping = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    
    // MARK: - Private Properties
    private var player: AVPlayer?
    private var timeObserver: Any?
    private let audioCache = AudioCacheManager.shared
    
    // MARK: - Initialization
    private override init() {
        super.init()
        setupAudioSession()
        setupRemoteCommandCenter()
        setupAudioInterruptionHandling()
    }
    
    // MARK: - Audio Session Setup
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            // Configure for background playback with CarPlay support
            // Remove .mixWithOthers to ensure our audio has priority for Now Playing
            try session.setCategory(
                .playback,
                mode: .spokenAudio,
                options: [.allowBluetoothA2DP, .allowAirPlay]
            )
            try session.setActive(true)
            
            // Enable Now Playing info for Dynamic Island
            UIApplication.shared.beginReceivingRemoteControlEvents()
            
            print("✅ Audio session configured for background playback, CarPlay, and Dynamic Island")
        } catch {
            print("❌ Failed to setup audio session: \(error)")
        }
    }
    
    /// Reactivate audio session (call when app becomes active or before playback)
    func activateAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setActive(true)
            print("✅ Audio session reactivated")
        } catch {
            print("❌ Failed to reactivate audio session: \(error)")
        }
    }
    
    // MARK: - Audio Interruption Handling
    private func setupAudioInterruptionHandling() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioInterruption),
            name: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance()
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance()
        )
    }
    
    @objc private func handleAudioInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        switch type {
        case .began:
            // Interruption began - pause playback
            pause()
            print("🔇 Audio interrupted")
        case .ended:
            // Interruption ended - try to resume
            if let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt {
                let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                if options.contains(.shouldResume) {
                    // Resume playback
                    do {
                        try AVAudioSession.sharedInstance().setActive(true)
                        play()
                        print("🔊 Audio resumed after interruption")
                    } catch {
                        print("❌ Failed to reactivate audio session: \(error)")
                    }
                }
            }
        @unknown default:
            break
        }
    }
    
    @objc private func handleRouteChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }
        
        switch reason {
        case .newDeviceAvailable:
            // New audio device connected (e.g., headphones, CarPlay)
            print("🎧 New audio device connected")
        case .oldDeviceUnavailable:
            // Audio device disconnected (e.g., headphones unplugged)
            if isPlaying {
                pause()
                print("🔌 Audio device disconnected - paused")
            }
        default:
            break
        }
    }
    
    // MARK: - Remote Command Center (CarPlay & Control Center)
    private func setupRemoteCommandCenter() {
        let commandCenter = MPRemoteCommandCenter.shared()
        
        // Play command
        commandCenter.playCommand.isEnabled = true
        commandCenter.playCommand.addTarget { [weak self] _ in
            self?.play()
            return .success
        }
        
        // Pause command
        commandCenter.pauseCommand.isEnabled = true
        commandCenter.pauseCommand.addTarget { [weak self] _ in
            self?.pause()
            return .success
        }
        
        // Next track (next ayah)
        commandCenter.nextTrackCommand.isEnabled = true
        commandCenter.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in
                await self?.playNextAyah()
            }
            return .success
        }
        
        // Previous track (previous ayah)
        commandCenter.previousTrackCommand.isEnabled = true
        commandCenter.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in
                await self?.playPreviousAyah()
            }
            return .success
        }
        
        // Change playback position
        commandCenter.changePlaybackPositionCommand.isEnabled = true
        commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let self = self,
                  let event = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            self.seek(to: event.positionTime)
            return .success
        }
    }
    
    // MARK: - Playback Control
    
    /// Load and play a specific surah starting from an ayah
    func loadSurah(_ surah: AudioEditionData, startingAyah: Int = 1) async {
        self.currentSurah = surah
        
        guard let ayah = surah.ayahs.first(where: { $0.numberInSurah == startingAyah }) else {
            return
        }
        
        await playAyah(ayah)
    }
    
    /// Play a specific ayah
    func playAyah(_ ayah: AudioAyah) async {
        self.currentAyah = ayah
        
        // Save to playback history
        if let surah = currentSurah {
            PersistenceController.shared.updatePlaybackHistory(
                surahNumber: surah.number,
                ayahNumber: ayah.numberInSurah,
                position: 0
            )
        }
        
        // Check cache first for instant playback
        if let cachedURL = await audioCache.getCachedAudioURL(for: ayah.audio) {
            setupPlayer(with: cachedURL)
            updateNowPlayingInfo()
            play()
        } else {
            // Stream from URL
            guard let url = URL(string: ayah.audio) else { return }
            setupPlayer(with: url)
            updateNowPlayingInfo()
            play()
            
            // Cache in background (non-blocking)
            Task.detached(priority: .background) {
                await self.audioCache.cacheAudio(from: ayah.audio)
            }
        }
    }
    
    func play() {
        // Ensure audio session is active before playing
        activateAudioSession()
        
        player?.play()
        player?.rate = playbackRate
        isPlaying = true
        updateNowPlayingInfo()
    }
    
    func pause() {
        player?.pause()
        isPlaying = false
        updateNowPlayingInfo()
    }
    
    func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }
    
    func seek(to time: TimeInterval) {
        let cmTime = CMTime(seconds: time, preferredTimescale: 600)
        player?.seek(to: cmTime)
    }
    
    func setPlaybackRate(_ rate: Float) {
        playbackRate = rate
        if isPlaying {
            player?.rate = rate
        }
    }
    
    func toggleLoop() {
        isLooping.toggle()
    }
    
    // MARK: - Navigation
    
    func playNextAyah() async {
        guard let currentSurah = currentSurah,
              let currentAyah = currentAyah else { return }
        
        let currentIndex = currentAyah.numberInSurah - 1
        guard currentIndex + 1 < currentSurah.ayahs.count else {
            // End of surah
            pause()
            return
        }
        
        let nextAyah = currentSurah.ayahs[currentIndex + 1]
        await playAyah(nextAyah)
    }
    
    func playPreviousAyah() async {
        guard let currentSurah = currentSurah,
              let currentAyah = currentAyah else { return }
        
        let currentIndex = currentAyah.numberInSurah - 1
        guard currentIndex > 0 else {
            // Beginning of surah - restart current ayah
            seek(to: 0)
            return
        }
        
        let previousAyah = currentSurah.ayahs[currentIndex - 1]
        await playAyah(previousAyah)
    }
    
    // MARK: - Private Helpers
    
    private func setupPlayer(with url: URL) {
        // Remove existing observer
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
        }
        
        // Preload for faster playback
        let asset = AVURLAsset(url: url)
        asset.resourceLoader.preloadsEligibleContentKeys = true
        
        let playerItem = AVPlayerItem(asset: asset)
        playerItem.preferredForwardBufferDuration = 1 // Minimal buffer for instant start
        
        // Create player with automatic waiting disabled for instant playback
        player = AVPlayer(playerItem: playerItem)
        player?.automaticallyWaitsToMinimizeStalling = false // Start immediately
        
        // CRITICAL: Enable background playback
        player?.allowsExternalPlayback = true
        player?.usesExternalPlaybackWhileExternalScreenIsActive = true
        
        // Observe playback time
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            Task { @MainActor in
                self.currentTime = time.seconds
                // Update Now Playing info periodically for lock screen
                if self.isPlaying {
                    self.updateNowPlayingInfo()
                }
            }
        }
        
        // Observe duration
        Task { @MainActor in
            if let duration = try? await playerItem.asset.load(.duration) {
                self.duration = duration.seconds
                // Update Now Playing info with duration
                self.updateNowPlayingInfo()
            }
        }
        
        // Observe end of playback
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                await self?.handlePlaybackEnd()
            }
        }
    }
    
    private func handlePlaybackEnd() async {
        if isLooping {
            seek(to: 0)
            play()
        } else {
            await playNextAyah()
        }
    }
    
    private func updateNowPlayingInfo() {
        guard let ayah = currentAyah,
              let surah = currentSurah else { return }
        
        var nowPlayingInfo = [String: Any]()
        
        // Title and metadata
        nowPlayingInfo[MPMediaItemPropertyTitle] = "Ayah \(ayah.numberInSurah)"
        nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = surah.englishName
        nowPlayingInfo[MPMediaItemPropertyArtist] = surah.edition.englishName
        
        // Playback info
        nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? playbackRate : 0.0
        
        if duration > 0 {
            nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = duration
            nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentTime
        }
        
        // Add artwork for Dynamic Island
        if let image = createArtwork(for: surah) {
            let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
            nowPlayingInfo[MPMediaItemPropertyArtwork] = artwork
        }
        
        // Set media type for better presentation
        nowPlayingInfo[MPNowPlayingInfoPropertyMediaType] = MPNowPlayingInfoMediaType.audio.rawValue
        
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }
    
    /// Create artwork image for Now Playing info (Dynamic Island)
    private func createArtwork(for surah: AudioEditionData) -> UIImage? {
        let size = CGSize(width: 512, height: 512)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        let image = renderer.image { context in
            // Background gradient
            let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [
                    UIColor(red: 0.098, green: 0.635, blue: 0.600, alpha: 1.0).cgColor, // #19A299
                    UIColor(red: 0.098, green: 0.635, blue: 0.600, alpha: 0.8).cgColor
                ] as CFArray,
                locations: [0.0, 1.0]
            )!
            
            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: size.width, y: size.height),
                options: []
            )
            
            // Draw Quran icon
            let iconSize: CGFloat = 256
            let iconRect = CGRect(
                x: (size.width - iconSize) / 2,
                y: (size.height - iconSize) / 2 - 40,
                width: iconSize,
                height: iconSize
            )
            
            if let bookIcon = UIImage(systemName: "book.closed.fill") {
                let config = UIImage.SymbolConfiguration(pointSize: iconSize, weight: .light)
                let configuredIcon = bookIcon.withConfiguration(config)
                UIColor.white.withAlphaComponent(0.9).setFill()
                configuredIcon.draw(in: iconRect, blendMode: .normal, alpha: 0.9)
            }
            
            // Draw surah name
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .center
            
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 48, weight: .bold),
                .foregroundColor: UIColor.white,
                .paragraphStyle: paragraphStyle
            ]
            
            let textRect = CGRect(
                x: 20,
                y: size.height - 120,
                width: size.width - 40,
                height: 100
            )
            
            surah.englishName.draw(in: textRect, withAttributes: attributes)
        }
        
        return image
    }
}
