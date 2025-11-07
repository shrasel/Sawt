//
//  QuranAPIService.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import Foundation

/// Ultra-fast API Service using Al-Quran Cloud API
/// Most reliable free Quran API with audio support
actor QuranAPIService {
    
    static let shared = QuranAPIService()
    
    // Al-Quran Cloud API - Reliable, fast, free
    private let baseURL = "https://api.alquran.cloud/v1"
    
    private let session: URLSession
    
    // Aggressive in-memory caching for instant responses
    private var surahsCache: [Surah]?
    private var surahDetailCache: [String: AudioEditionData] = [:]
    
    private init() {
        let config = URLSessionConfiguration.default
        config.requestCachePolicy = .returnCacheDataElseLoad
        config.timeoutIntervalForRequest = 10
        config.urlCache = URLCache(
            memoryCapacity: 100_000_000, // 100MB memory cache
            diskCapacity: 200_000_000    // 200MB disk cache
        )
        config.httpMaximumConnectionsPerHost = 10
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Public API Methods
    
    /// Fetch list of all 114 Surahs - INSTANT after first load
    func fetchSurahs() async throws -> [Surah] {
        // Return cached data INSTANTLY
        if let cached = surahsCache {
            return cached
        }
        
        let url = URL(string: "\(baseURL)/surah")!
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw QuranAPIError.invalidResponse
        }
        
        let decoded = try JSONDecoder().decode(SurahListResponse.self, from: data)
        
        // Cache forever for instant future access
        surahsCache = decoded.data
        
        return decoded.data
    }
    
    /// Fetch Surah with audio - BLAZING FAST with cache
    func fetchSurahWithAudio(
        surahNumber: Int,
        reciter: String = "7" // Default: Mishari Rashid Alafasy
    ) async throws -> AudioEditionData {
        let cacheKey = "\(surahNumber)_\(reciter)"
        
        // INSTANT return if cached
        if let cached = surahDetailCache[cacheKey] {
            return cached
        }
        
        // Map reciter ID to Al-Quran Cloud edition identifier
        let editionIdentifier = mapReciterToEdition(reciter)
        
        let url = URL(string: "\(baseURL)/surah/\(surahNumber)/\(editionIdentifier)")!
        
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw QuranAPIError.invalidResponse
        }
        
        let decoded = try JSONDecoder().decode(AudioEditionResponse.self, from: data)
        
        // Cache for INSTANT future access
        surahDetailCache[cacheKey] = decoded.data
        
        return decoded.data
    }
    
    /// Map our reciter IDs to Al-Quran Cloud edition identifiers
    private func mapReciterToEdition(_ reciterId: String) -> String {
        switch reciterId {
        case "7": return "ar.alafasy" // Mishari Alafasy
        case "2": return "ar.abdulbasitmurattal" // Abdul Basit
        case "3": return "ar.abdurrahmaansudais" // Sudais
        case "5": return "ar.minshawi" // Minshawi
        case "1": return "ar.abdulbasitmujawwad" // Abdul Basit Mujawwad
        case "11": return "ar.muhammadayyoub" // Muhammad Ayyub
        case "12": return "ar.shaatree" // Abu Bakr Al-Shatri
        default: return "ar.alafasy" // Default to Alafasy
        }
    }
    
    /// Fetch single ayah - rarely used but supported
    func fetchAyahWithAudio(
        ayahNumber: Int,
        reciter: String = "7"
    ) async throws -> AudioAyah {
        let editionIdentifier = mapReciterToEdition(reciter)
        let url = URL(string: "\(baseURL)/ayah/\(ayahNumber)/\(editionIdentifier)")!
        
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw QuranAPIError.invalidResponse
        }
        
        let decoded = try JSONDecoder().decode(SingleAyahResponse.self, from: data)
        return decoded.data
    }
}

// MARK: - Response Models
private struct SingleAyahResponse: Codable {
    let code: Int
    let status: String
    let data: AudioAyah
}

// MARK: - Error Types
enum QuranAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    case surahNotFound
    case ayahNotFound
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .surahNotFound:
            return "Surah not found"
        case .ayahNotFound:
            return "Ayah not found"
        }
    }
}
