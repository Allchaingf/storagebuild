import SwiftUI

struct RoomsView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showAdd    = false
    @State private var editItem: StorageRoom?
    @State private var filterStatus: RoomStatus? = nil
    @State private var deleteTarget: StorageRoom?
    @State private var showDeleteAlert = false

    var projectId: UUID? { vm.currentProject?.id }

    var filteredRooms: [StorageRoom] {
        let all = projectId.map { vm.rooms(for: $0) } ?? vm.rooms
        if let s = filterStatus { return all.filter { $0.status == s } }
        return all
    }

    var body: some View {
        VStack(spacing: 0) {
            // Filter Bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isSelected: filterStatus == nil) { filterStatus = nil }
                    ForEach(RoomStatus.allCases, id: \.self) { s in
                        FilterChip(title: s.rawValue, isSelected: filterStatus == s,
                                   color: Color(hex: s.colorHex)) { filterStatus = s }
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
            }
            .background(Color.sbBg)

            if filteredRooms.isEmpty {
                SBEmptyState(icon: "square.grid.2x2", title: "No Rooms",
                             subtitle: "Add storage zones to organize your renovation",
                             buttonTitle: "Add Room") { showAdd = true }
                    .frame(maxHeight: .infinity)
            } else {
                List {
                    ForEach(filteredRooms) { room in
                        RoomCard(room: room,
                                 boxCount: vm.boxCount(forRoom: room.id),
                                 recordCount: vm.items(inRoom: room.id).count)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                deleteTarget = room; showDeleteAlert = true
                            } label: { Label("Delete", systemImage: "trash") }
                            Button { editItem = room } label: {
                                Label("Edit", systemImage: "pencil")
                            }.tint(.sbPrimary)
                        }
                        .swipeActions(edge: .leading) {
                            ForEach(RoomStatus.allCases.filter { $0 != room.status }, id: \.self) { s in
                                Button {
                                    var r = room; r.status = s; vm.updateRoom(r)
                                } label: {
                                    Label(s.rawValue, systemImage: "arrow.triangle.2.circlepath")
                                }.tint(Color(hex: s.colorHex))
                            }
                        }
                        .listRowBackground(Color.sbBg)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    }
                }
                .listStyle(.plain)
                .background(Color.sbBg)
            }
        }
        .background(Color.sbBg.ignoresSafeArea())
        .navigationTitle("Rooms & Zones")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAdd = true } label: {
                    Image(systemName: "plus.circle.fill").foregroundColor(.sbPrimary)
                }
            }
        }
        .sheet(isPresented: $showAdd)   { NavigationView { AddRoomView() } }
        .sheet(item: $editItem)         { r in NavigationView { AddRoomView(editing: r) } }
        .alert("Delete Room?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                if let r = deleteTarget { vm.deleteRoom(r) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Boxes will be unassigned. Items will remain.")
        }
    }
}

// MARK: - Room Card
struct RoomCard: View {
    var room: StorageRoom
    var boxCount: Int
    var recordCount: Int

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: room.status.colorHex).opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: room.status.colorHex))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(room.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.sbTextPrimary)
                HStack(spacing: 10) {
                    if room.floor > 0 {
                        Label("Floor \(room.floor)", systemImage: "building.2")
                            .font(.system(size: 11)).foregroundColor(.sbTextSecondary)
                    }
                    if room.area > 0 {
                        Label("\(String(format: "%.0f", room.area)) m²", systemImage: "ruler")
                            .font(.system(size: 11)).foregroundColor(.sbTextSecondary)
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                SBBadge(text: room.status.rawValue, color: Color(hex: room.status.colorHex))
                HStack(spacing: 8) {
                    Label("\(boxCount)", systemImage: "cube.box")
                        .font(.system(size: 11)).foregroundColor(.sbTextInactive)
                    Label("\(recordCount)", systemImage: "archivebox")
                        .font(.system(size: 11)).foregroundColor(.sbTextInactive)
                }
            }
        }
        .padding(14)
        .sbCard(0)
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    var title: String
    var isSelected: Bool
    var color: Color = .sbPrimary
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? (color == .sbPrimary ? .white : color) : .sbTextSecondary)
                .padding(.horizontal, 14).padding(.vertical, 6)
                .background(isSelected ? (color == .sbPrimary ? Color.sbPrimary : color.opacity(0.15)) : Color.sbCard)
                .cornerRadius(20)
                .overlay(RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.clear : Color.sbDivider, lineWidth: 1))
        }
    }
}
