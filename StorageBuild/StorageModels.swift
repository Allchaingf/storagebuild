import Foundation

// MARK: - Project
struct StorageProject: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var objectType: String
    var address: String
    var startDate: Date
    var notes: String
    var status: ProjectStatus
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}

enum ProjectStatus: String, Codable, CaseIterable {
    case active = "Active"
    case completed = "Completed"
    case archived = "Archived"

    var color: String {
        switch self {
        case .active:    return "3B82F6"
        case .completed: return "22C55E"
        case .archived:  return "94A3B8"
        }
    }
}

let objectTypes = ["Apartment", "House", "Office", "Studio", "Garage", "Other"]

// MARK: - Room / Zone
struct StorageRoom: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID
    var name: String
    var floor: Int
    var area: Double
    var notes: String
    var status: RoomStatus
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}

enum RoomStatus: String, Codable, CaseIterable {
    case active  = "Active"
    case packing = "Packing"
    case packed  = "Packed"
    case cleared = "Cleared"

    var colorHex: String {
        switch self {
        case .active:  return "3B82F6"
        case .packing: return "F97316"
        case .packed:  return "FACC15"
        case .cleared: return "22C55E"
        }
    }
}

// MARK: - Box
struct StorageBox: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID
    var roomId: UUID?
    var name: String
    var label: String
    var colorHex: String = "3B82F6"
    var notes: String
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}

let boxColors = ["3B82F6", "22C55E", "F97316", "EF4444", "A855F7", "EC4899", "14B8A6", "F59E0B"]

// MARK: - Item
struct StorageItem: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID
    var boxId: UUID?
    var roomId: UUID?
    var name: String
    var category: ItemCategory
    var value: Double
    var notes: String
    var status: ItemStatus
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}

enum ItemCategory: String, Codable, CaseIterable {
    case furniture   = "Furniture"
    case electronics = "Electronics"
    case clothing    = "Clothing"
    case kitchen     = "Kitchen"
    case documents   = "Documents"
    case tools       = "Tools"
    case books       = "Books"
    case decor       = "Decor"
    case other       = "Other"

    var icon: String {
        switch self {
        case .furniture:   return "bed.double"
        case .electronics: return "desktopcomputer"
        case .clothing:    return "tshirt"
        case .kitchen:     return "fork.knife"
        case .documents:   return "doc.text"
        case .tools:       return "wrench.and.screwdriver"
        case .books:       return "books.vertical"
        case .decor:       return "paintpalette"
        case .other:       return "archivebox"
        }
    }
}

enum ItemStatus: String, Codable, CaseIterable {
    case inBox  = "In Box"
    case inRoom = "In Room"
    case moved  = "Moved"
    case lost   = "Lost"
    case found  = "Found"

    var colorHex: String {
        switch self {
        case .inBox:  return "3B82F6"
        case .inRoom: return "F97316"
        case .moved:  return "A855F7"
        case .lost:   return "EF4444"
        case .found:  return "22C55E"
        }
    }
}

// MARK: - Task
struct StorageTask: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID?
    var title: String
    var notes: String
    var dueDate: Date?
    var isCompleted: Bool = false
    var priority: TaskPriority
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}

enum TaskPriority: String, Codable, CaseIterable {
    case low    = "Low"
    case medium = "Medium"
    case high   = "High"

    var colorHex: String {
        switch self {
        case .low:    return "22C55E"
        case .medium: return "F97316"
        case .high:   return "EF4444"
        }
    }

    var icon: String {
        switch self {
        case .low:    return "arrow.down.circle"
        case .medium: return "minus.circle"
        case .high:   return "arrow.up.circle"
        }
    }
}

// MARK: - Move
struct StorageMove: Identifiable, Codable {
    var id: UUID = UUID()
    var itemId: UUID
    var itemName: String
    var fromLocation: String
    var toLocation: String
    var date: Date
    var notes: String
    var createdAt: Date = Date()
}

// MARK: - Date Formatters
extension DateFormatter {
    static let sbDate: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()

    static let sbDateTime: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .short
        return f
    }()
}
