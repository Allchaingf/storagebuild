import Foundation
import Combine
import UserNotifications
import SwiftUI

// MARK: - AppSettings
class AppSettings: ObservableObject {
    @AppStorage("theme")    var themeRaw: String = "system"
    @AppStorage("currency") var currency: String = "USD"
    @AppStorage("units")    var units: String    = "Metric"
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = false
    @AppStorage("weeklyReminder")       var weeklyReminder: Bool = false
    @AppStorage("deadlineAlert")        var deadlineAlert: Bool  = false
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false

    var colorScheme: ColorScheme? {
        switch themeRaw {
        case "light": return .light
        case "dark":  return .dark
        default:      return nil
        }
    }

    var currencySymbol: String {
        switch currency {
        case "USD": return "$"
        case "EUR": return "€"
        case "GBP": return "£"
        case "RUB": return "₽"
        default:    return "$"
        }
    }
}

// MARK: - AppViewModel
class AppViewModel: ObservableObject {
    @Published var projects: [StorageProject] = []
    @Published var rooms:    [StorageRoom]    = []
    @Published var boxes:    [StorageBox]     = []
    @Published var items:    [StorageItem]    = []
    @Published var tasks:    [StorageTask]    = []
    @Published var moves:    [StorageMove]    = []

    @Published var currentProjectId: UUID?

    private let projectsKey = "sb_projects"
    private let roomsKey    = "sb_rooms"
    private let boxesKey    = "sb_boxes"
    private let itemsKey    = "sb_items"
    private let tasksKey    = "sb_tasks"
    private let movesKey    = "sb_moves"
    private let currentKey  = "sb_currentProjectId"

    init() { load() }

    // MARK: - Computed
    var currentProject: StorageProject? {
        if let id = currentProjectId { return projects.first(where: { $0.id == id }) }
        return projects.first(where: { $0.status == .active }) ?? projects.first
    }

    func rooms(for projectId: UUID) -> [StorageRoom] { rooms.filter { $0.projectId == projectId } }
    func boxes(for projectId: UUID) -> [StorageBox]  { boxes.filter  { $0.projectId == projectId } }
    func boxes(inRoom roomId: UUID) -> [StorageBox]   { boxes.filter  { $0.roomId == roomId } }
    func items(for projectId: UUID) -> [StorageItem] { items.filter  { $0.projectId == projectId } }
    func items(inBox boxId: UUID) -> [StorageItem]    { items.filter  { $0.boxId == boxId } }
    func items(inRoom roomId: UUID) -> [StorageItem]  { items.filter  { $0.roomId == roomId && $0.boxId == nil } }
    func tasks(for projectId: UUID?) -> [StorageTask] { tasks.filter { $0.projectId == projectId } }

    func itemCount(forBox boxId: UUID) -> Int { items.filter { $0.boxId == boxId }.count }
    func boxCount(forRoom roomId: UUID) -> Int { boxes.filter { $0.roomId == roomId }.count }

    func locationName(for item: StorageItem) -> String {
        if let boxId = item.boxId, let box = boxes.first(where: { $0.id == boxId }) { return "📦 \(box.name)" }
        if let roomId = item.roomId, let room = rooms.first(where: { $0.id == roomId }) { return "🏠 \(room.name)" }
        return "Unknown"
    }

    func roomName(for id: UUID?) -> String {
        guard let id = id else { return "—" }
        return rooms.first(where: { $0.id == id })?.name ?? "—"
    }

    func boxName(for id: UUID?) -> String {
        guard let id = id else { return "—" }
        return boxes.first(where: { $0.id == id })?.name ?? "—"
    }

    var todayTasks: [StorageTask] {
        let cal = Calendar.current
        return tasks.filter { t in
            guard let d = t.dueDate else { return false }
            return cal.isDateInToday(d) && !t.isCompleted
        }
    }

    var overdueTasks: [StorageTask] {
        tasks.filter { t in
            guard let d = t.dueDate else { return false }
            return d < Date() && !t.isCompleted
        }
    }

    var searchAll: (String) -> [StorageItem] = { _ in [] }

    func searchItems(_ query: String) -> [StorageItem] {
        guard !query.isEmpty else { return [] }
        let q = query.lowercased()
        return items.filter {
            $0.name.lowercased().contains(q) ||
            $0.notes.lowercased().contains(q) ||
            $0.category.rawValue.lowercased().contains(q)
        }
    }

    // MARK: - Projects CRUD
    func addProject(_ p: StorageProject) {
        var proj = p; proj.updatedAt = Date()
        projects.append(proj)
        if currentProjectId == nil { currentProjectId = proj.id }
        save()
    }

    func updateProject(_ p: StorageProject) {
        guard let i = projects.firstIndex(where: { $0.id == p.id }) else { return }
        var proj = p; proj.updatedAt = Date()
        projects[i] = proj
        save()
    }

    func deleteProject(_ p: StorageProject) {
        let pid = p.id
        projects.removeAll { $0.id == pid }
        rooms.removeAll   { $0.projectId == pid }
        let rids = boxes.filter { $0.projectId == pid }.map { $0.id }
        boxes.removeAll { $0.projectId == pid }
        items.removeAll { $0.projectId == pid || rids.contains($0.boxId ?? UUID()) }
        tasks.removeAll { $0.projectId == pid }
        if currentProjectId == pid { currentProjectId = projects.first?.id }
        save()
    }

    // MARK: - Rooms CRUD
    func addRoom(_ r: StorageRoom) {
        var room = r; room.updatedAt = Date()
        rooms.append(room); save()
    }

    func updateRoom(_ r: StorageRoom) {
        guard let i = rooms.firstIndex(where: { $0.id == r.id }) else { return }
        var room = r; room.updatedAt = Date()
        rooms[i] = room; save()
    }

    func deleteRoom(_ r: StorageRoom) {
        rooms.removeAll { $0.id == r.id }
        boxes.filter { $0.roomId == r.id }.forEach { var b = $0; b.roomId = nil; updateBox(b) }
        save()
    }

    // MARK: - Boxes CRUD
    func addBox(_ b: StorageBox) {
        var box = b; box.updatedAt = Date()
        boxes.append(box); save()
    }

    func updateBox(_ b: StorageBox) {
        guard let i = boxes.firstIndex(where: { $0.id == b.id }) else { return }
        var box = b; box.updatedAt = Date()
        boxes[i] = box; save()
    }

    func deleteBox(_ b: StorageBox) {
        boxes.removeAll { $0.id == b.id }
        items.filter { $0.boxId == b.id }.forEach { var it = $0; it.boxId = nil; it.status = .inRoom; updateItem(it) }
        save()
    }

    func moveBox(_ box: StorageBox, to roomId: UUID?) {
        var b = box; b.roomId = roomId; b.updatedAt = Date()
        updateBox(b)
    }

    // MARK: - Items CRUD
    func addItem(_ it: StorageItem) {
        var item = it; item.updatedAt = Date()
        items.append(item); save()
    }

    func updateItem(_ it: StorageItem) {
        guard let i = items.firstIndex(where: { $0.id == it.id }) else { return }
        var item = it; item.updatedAt = Date()
        items[i] = item; save()
    }

    func deleteItem(_ it: StorageItem) {
        items.removeAll { $0.id == it.id }; save()
    }

    func moveItem(_ item: StorageItem, toBox boxId: UUID?, toRoom roomId: UUID?) {
        let from = locationName(for: item)
        var it = item
        it.boxId  = boxId
        it.roomId = roomId
        it.status = boxId != nil ? .inBox : (roomId != nil ? .inRoom : .moved)
        it.updatedAt = Date()
        updateItem(it)
        let to = locationName(for: it)
        let move = StorageMove(itemId: item.id, itemName: item.name,
                               fromLocation: from, toLocation: to,
                               date: Date(), notes: "")
        moves.append(move); save()
    }

    // MARK: - Tasks CRUD
    func addTask(_ t: StorageTask) {
        var task = t; task.updatedAt = Date()
        tasks.append(task); save()
    }

    func updateTask(_ t: StorageTask) {
        guard let i = tasks.firstIndex(where: { $0.id == t.id }) else { return }
        var task = t; task.updatedAt = Date()
        tasks[i] = task; save()
    }

    func deleteTask(_ t: StorageTask) {
        tasks.removeAll { $0.id == t.id }; save()
    }

    func toggleTask(_ t: StorageTask) {
        var task = t
        task.isCompleted.toggle()
        task.updatedAt = Date()
        updateTask(task)
    }

    // MARK: - Persistence
    func save() {
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        if let d = try? enc.encode(projects)  { UserDefaults.standard.set(d, forKey: projectsKey) }
        if let d = try? enc.encode(rooms)     { UserDefaults.standard.set(d, forKey: roomsKey) }
        if let d = try? enc.encode(boxes)     { UserDefaults.standard.set(d, forKey: boxesKey) }
        if let d = try? enc.encode(items)     { UserDefaults.standard.set(d, forKey: itemsKey) }
        if let d = try? enc.encode(tasks)     { UserDefaults.standard.set(d, forKey: tasksKey) }
        if let d = try? enc.encode(moves)     { UserDefaults.standard.set(d, forKey: movesKey) }
        if let id = currentProjectId { UserDefaults.standard.set(id.uuidString, forKey: currentKey) }
    }

    func load() {
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        let ud = UserDefaults.standard
        if let d = ud.data(forKey: projectsKey), let v = try? dec.decode([StorageProject].self, from: d) { projects = v }
        if let d = ud.data(forKey: roomsKey),    let v = try? dec.decode([StorageRoom].self,    from: d) { rooms    = v }
        if let d = ud.data(forKey: boxesKey),    let v = try? dec.decode([StorageBox].self,     from: d) { boxes    = v }
        if let d = ud.data(forKey: itemsKey),    let v = try? dec.decode([StorageItem].self,    from: d) { items    = v }
        if let d = ud.data(forKey: tasksKey),    let v = try? dec.decode([StorageTask].self,    from: d) { tasks    = v }
        if let d = ud.data(forKey: movesKey),    let v = try? dec.decode([StorageMove].self,    from: d) { moves    = v }
        if let s = ud.string(forKey: currentKey), let id = UUID(uuidString: s) { currentProjectId = id }
    }

    // MARK: - Notifications
    func scheduleNotifications(settings: AppSettings) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        guard settings.notificationsEnabled else { return }

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            guard granted else { return }
            DispatchQueue.main.async { [weak self] in
                self?.doSchedule(settings: settings)
            }
        }
    }

    private func doSchedule(settings: AppSettings) {
        if settings.weeklyReminder {
            let content = UNMutableNotificationContent()
            content.title = "Weekly Storage Check"
            content.body  = "Time to review your storage zones and tasks."
            content.sound = .default
            var dc = DateComponents(); dc.weekday = 2; dc.hour = 9
            let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
            let req = UNNotificationRequest(identifier: "weekly", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
        }

        if settings.deadlineAlert {
            for task in tasks.filter({ !$0.isCompleted }) {
                guard let due = task.dueDate, due > Date() else { continue }
                let content = UNMutableNotificationContent()
                content.title = "Task Due: \(task.title)"
                content.body  = task.notes.isEmpty ? "Don't forget to complete this task." : task.notes
                content.sound = .default
                let alertDate = Calendar.current.date(byAdding: .hour, value: -24, to: due) ?? due
                guard alertDate > Date() else { continue }
                let dc = Calendar.current.dateComponents([.year,.month,.day,.hour,.minute], from: alertDate)
                let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: false)
                let req = UNNotificationRequest(identifier: "task-\(task.id)", content: content, trigger: trigger)
                UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
            }
        }
    }

    // MARK: - Reports
    struct ReportData {
        var totalItems: Int
        var totalBoxes: Int
        var totalRooms: Int
        var completedTasks: Int
        var pendingTasks: Int
        var totalValue: Double
        var itemsByCategory: [(String, Int)]
        var roomProgress: [(String, Double)]
    }

    func reportData(for projectId: UUID?) -> ReportData {
        let pid = projectId ?? currentProject?.id
        let pitems = pid.map { items(for: $0) } ?? items
        let pboxes = pid.map { boxes(for: $0) } ?? boxes
        let prooms = pid.map { rooms(for: $0) } ?? rooms
        let ptasks = tasks.filter { t in pid == nil || t.projectId == pid }

        let byCategory = Dictionary(grouping: pitems, by: { $0.category.rawValue })
            .map { ($0.key, $0.value.count) }
            .sorted { $0.1 > $1.1 }

        let roomProgress = prooms.map { room -> (String, Double) in
            let total = pboxes.filter { $0.roomId == room.id }.count
            let done  = pitems.filter { $0.roomId == room.id }.count
            let progress = total == 0 ? 0.0 : min(Double(done) / Double(max(total * 3, 1)), 1.0)
            return (room.name, progress)
        }

        return ReportData(
            totalItems: pitems.count,
            totalBoxes: pboxes.count,
            totalRooms: prooms.count,
            completedTasks: ptasks.filter { $0.isCompleted }.count,
            pendingTasks:   ptasks.filter { !$0.isCompleted }.count,
            totalValue:     pitems.reduce(0) { $0 + $1.value },
            itemsByCategory: byCategory,
            roomProgress: roomProgress
        )
    }
}
