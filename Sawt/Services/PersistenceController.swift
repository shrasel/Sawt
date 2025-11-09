//
//  PersistenceController.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import CoreData

/// Manages Core Data stack for local persistence
class PersistenceController {
    
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Sawt")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    // MARK: - Preview Support
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.container.viewContext
        
        // Add sample data for previews
        let bookmark = BookmarkEntity(context: context)
        bookmark.id = UUID()
        bookmark.surahNumber = 1
        bookmark.ayahNumber = 1
        bookmark.createdAt = Date()
        
        try? context.save()
        return controller
    }()
    
    // MARK: - Save Context
    func save() {
        let context = container.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Failed to save context: \(error)")
            }
        }
    }
}

// MARK: - Bookmark Operations
extension PersistenceController {
    
    /// Add a bookmark for a specific ayah
    func addBookmark(surahNumber: Int, ayahNumber: Int) {
        let context = container.viewContext
        
        // Check if bookmark already exists
        let fetchRequest: NSFetchRequest<BookmarkEntity> = BookmarkEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "surahNumber == %d AND ayahNumber == %d",
            surahNumber,
            ayahNumber
        )
        
        if let existing = try? context.fetch(fetchRequest).first {
            // Already bookmarked
            return
        }
        
        let bookmark = BookmarkEntity(context: context)
        bookmark.id = UUID()
        bookmark.surahNumber = Int32(surahNumber)
        bookmark.ayahNumber = Int32(ayahNumber)
        bookmark.createdAt = Date()
        
        save()
    }
    
    /// Remove a bookmark
    func removeBookmark(surahNumber: Int, ayahNumber: Int) {
        let context = container.viewContext
        
        let fetchRequest: NSFetchRequest<BookmarkEntity> = BookmarkEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "surahNumber == %d AND ayahNumber == %d",
            surahNumber,
            ayahNumber
        )
        
        if let bookmark = try? context.fetch(fetchRequest).first {
            context.delete(bookmark)
            save()
        }
    }
    
    /// Check if an ayah is bookmarked
    func isBookmarked(surahNumber: Int, ayahNumber: Int) -> Bool {
        let context = container.viewContext
        
        let fetchRequest: NSFetchRequest<BookmarkEntity> = BookmarkEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "surahNumber == %d AND ayahNumber == %d",
            surahNumber,
            ayahNumber
        )
        
        return (try? context.fetch(fetchRequest).first) != nil
    }
    
    /// Fetch all bookmarks
    func fetchAllBookmarks() -> [BookmarkEntity] {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<BookmarkEntity> = BookmarkEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        return (try? context.fetch(fetchRequest)) ?? []
    }
}

// MARK: - Playback History Operations
extension PersistenceController {
    
    /// Update playback history
    func updatePlaybackHistory(surahNumber: Int, ayahNumber: Int, position: TimeInterval) {
        let context = container.viewContext
        
        // Find or create history entry
        let fetchRequest: NSFetchRequest<PlaybackHistoryEntity> = PlaybackHistoryEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "surahNumber == %d AND ayahNumber == %d",
            surahNumber,
            ayahNumber
        )
        
        let history: PlaybackHistoryEntity
        if let existing = try? context.fetch(fetchRequest).first {
            history = existing
        } else {
            history = PlaybackHistoryEntity(context: context)
            history.id = UUID()
            history.surahNumber = Int32(surahNumber)
            history.ayahNumber = Int32(ayahNumber)
        }
        
        history.lastPlayedAt = Date()
        history.playbackPosition = position
        
        save()
    }
    
    /// Get last played ayah
    func getLastPlayedAyah() -> (surahNumber: Int, ayahNumber: Int)? {
        let context = container.viewContext
        
        let fetchRequest: NSFetchRequest<PlaybackHistoryEntity> = PlaybackHistoryEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "lastPlayedAt", ascending: false)]
        fetchRequest.fetchLimit = 1
        
        guard let history = try? context.fetch(fetchRequest).first else {
            return nil
        }
        
        return (Int(history.surahNumber), Int(history.ayahNumber))
    }
    
    /// Fetch recent playback history
    func fetchRecentHistory(limit: Int = 5) -> [PlaybackHistoryEntity] {
        let context = container.viewContext
        
        let fetchRequest: NSFetchRequest<PlaybackHistoryEntity> = PlaybackHistoryEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "lastPlayedAt", ascending: false)]
        fetchRequest.fetchLimit = limit
        
        return (try? context.fetch(fetchRequest)) ?? []
    }
}
