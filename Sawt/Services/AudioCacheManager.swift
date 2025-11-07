//
//  AudioCacheManager.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import Foundation

/// Manages local caching of audio files with LRU eviction
actor AudioCacheManager {
    
    static let shared = AudioCacheManager()
    
    private let fileManager = FileManager.default
    private let cacheDirectory: URL
    private let maxCacheSize: Int64 = 500_000_000 // 500 MB
    
    private init() {
        // Setup cache directory
        let cachesDir = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        cacheDirectory = cachesDir.appendingPathComponent("QuranAudio", isDirectory: true)
        
        // Create directory if needed
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
    
    // MARK: - Public Methods
    
    /// Get cached audio URL if available
    func getCachedAudioURL(for remoteURL: String) async -> URL? {
        let fileName = cacheFileName(from: remoteURL)
        let localURL = cacheDirectory.appendingPathComponent(fileName)
        
        guard fileManager.fileExists(atPath: localURL.path) else {
            return nil
        }
        
        // Update access time
        try? fileManager.setAttributes(
            [.modificationDate: Date()],
            ofItemAtPath: localURL.path
        )
        
        return localURL
    }
    
    /// Cache audio from remote URL
    func cacheAudio(from remoteURLString: String) async {
        guard let remoteURL = URL(string: remoteURLString) else { return }
        
        let fileName = cacheFileName(from: remoteURLString)
        let localURL = cacheDirectory.appendingPathComponent(fileName)
        
        // Skip if already cached
        guard !fileManager.fileExists(atPath: localURL.path) else { return }
        
        do {
            let (tempURL, _) = try await URLSession.shared.download(from: remoteURL)
            try fileManager.moveItem(at: tempURL, to: localURL)
            
            // Clean up cache if needed
            await cleanupCacheIfNeeded()
        } catch {
            print("Failed to cache audio: \(error)")
        }
    }
    
    /// Check if audio is cached
    func isAudioCached(for remoteURL: String) async -> Bool {
        let fileName = cacheFileName(from: remoteURL)
        let localURL = cacheDirectory.appendingPathComponent(fileName)
        return fileManager.fileExists(atPath: localURL.path)
    }
    
    /// Get total cache size in bytes
    func getCacheSize() async -> Int64 {
        guard let urls = try? fileManager.contentsOfDirectory(
            at: cacheDirectory,
            includingPropertiesForKeys: [.fileSizeKey]
        ) else {
            return 0
        }
        
        var totalSize: Int64 = 0
        for url in urls {
            if let resourceValues = try? url.resourceValues(forKeys: [.fileSizeKey]),
               let fileSize = resourceValues.fileSize {
                totalSize += Int64(fileSize)
            }
        }
        return totalSize
    }
    
    /// Clear all cached audio
    func clearCache() async {
        try? fileManager.removeItem(at: cacheDirectory)
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
    
    // MARK: - Private Helpers
    
    private func cacheFileName(from urlString: String) -> String {
        // Use hash of URL as filename to avoid special characters
        let hash = urlString.hash
        return "ayah_\(abs(hash)).mp3"
    }
    
    /// Remove oldest files when cache exceeds limit (LRU)
    private func cleanupCacheIfNeeded() async {
        let currentSize = await getCacheSize()
        
        guard currentSize > maxCacheSize else { return }
        
        guard let urls = try? fileManager.contentsOfDirectory(
            at: cacheDirectory,
            includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey]
        ) else {
            return
        }
        
        // Sort by modification date (oldest first)
        let sortedURLs = urls.sorted { url1, url2 in
            let date1 = (try? url1.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
            let date2 = (try? url2.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
            return date1 < date2
        }
        
        var totalSize = currentSize
        
        // Delete oldest files until under limit
        for url in sortedURLs {
            guard totalSize > maxCacheSize else { break }
            
            if let fileSize = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize {
                try? fileManager.removeItem(at: url)
                totalSize -= Int64(fileSize)
            }
        }
    }
}
