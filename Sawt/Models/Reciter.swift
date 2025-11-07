//
//  Reciter.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import Foundation

/// Represents a Quran reciter (Qari)
/// Using Quran.com API format (recitation IDs)
struct Reciter: Identifiable, Codable, Hashable, Sendable {
    let identifier: String
    let name: String
    let englishName: String
    let language: String
    let format: String
    
    var id: String { identifier }
    
    // Popular reciters from Quran.com with their recitation IDs
    // These are pre-cached for instant selection
    static let popular: [Reciter] = [
        Reciter(
            identifier: "7",
            name: "مشاري العفاسي",
            englishName: "Mishari Rashid Alafasy",
            language: "ar",
            format: "Murattal"
        ),
        Reciter(
            identifier: "2",
            name: "عبد الباسط عبد الصمد",
            englishName: "Abdul Basit Abdul Samad",
            language: "ar",
            format: "Murattal"
        ),
        Reciter(
            identifier: "3",
            name: "عبد الرحمن السديس",
            englishName: "Abdurrahmaan As-Sudais",
            language: "ar",
            format: "Murattal"
        ),
        Reciter(
            identifier: "5",
            name: "محمد صديق المنشاوي",
            englishName: "Muhammad Siddiq Al-Minshawi",
            language: "ar",
            format: "Murattal"
        ),
        Reciter(
            identifier: "1",
            name: "عبد الباسط عبد الصمد",
            englishName: "Abdul Basit Abdul Samad (Mujawwad)",
            language: "ar",
            format: "Mujawwad"
        ),
        Reciter(
            identifier: "11",
            name: "محمد المحيسني",
            englishName: "Muhammad al-Mohaisany",
            language: "ar",
            format: "Murattal"
        ),
        Reciter(
            identifier: "12",
            name: "ياسر الدوسري",
            englishName: "Yasser Al-Dosari",
            language: "ar",
            format: "Murattal"
        )
    ]
    
    static let `default` = popular[0] // Mishari Alafasy - most popular
}
