import SwiftUI

struct BoxesView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showAdd    = false
    @State private var editItem: StorageBox?
    @State private var deleteTarget: StorageBox?
    @State private var showDeleteAlert = false
    @State private var filterRoomId: UUID? = nil
    @State private var searchText = ""

    var projectId: UUID? { vm.currentProject?.id }

    var allBoxes: [StorageBox] {
        projectId.map { vm.boxes(for: $0) } ?? vm.boxes
    }

    var filteredBoxes: [StorageBox] {
        var result = allBoxes
        if filterRoomId == UUID.zero {
            result = result.filter { $0.roomId == nil }
        } else if let rid = filterRoomId {
            result = result.filter { $0.roomId == rid }
        }
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.label.localizedCaseInsensitiveContains(searchText)
            }
        }
        return result
    }

    var rooms: [StorageRoom] { projectId.map { vm.rooms(for: $0) } ?? vm.rooms }

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundColor(.sbTextInactive)
                TextField("Search boxes...", text: $searchText)
                    .font(.system(size: 15))
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.sbTextInactive)
                    }
                }
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(Color.sbCard)
            .cornerRadius(12)
            .padding(.horizontal, 16).padding(.vertical, 8)
            .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 1)

            // Room filter
            if !rooms.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isSelected: filterRoomId == nil) { filterRoomId = nil }
                        FilterChip(title: "Unassigned", isSelected: filterRoomId == UUID.zero,
                                   color: .sbOrange) {
                            filterRoomId = filterRoomId == UUID.zero ? nil : UUID.zero
                        }
                        ForEach(rooms) { room in
                            FilterChip(title: room.name, isSelected: filterRoomId == room.id,
                                       color: Color(hex: room.status.colorHex)) {
                                filterRoomId = filterRoomId == room.id ? nil : room.id
                            }
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 4)
                }
            }

            if filteredBoxes.isEmpty {
                SBEmptyState(icon: "archivebox", title: "No Boxes",
                             subtitle: "Create boxes to store and track your items",
                             buttonTitle: "Add Box") { showAdd = true }
                    .frame(maxHeight: .infinity)
            } else {
                List {
                    ForEach(filteredBoxes) { box in
                        BoxListRow(box: box, itemCount: vm.itemCount(forBox: box.id),
                                   roomName: vm.roomName(for: box.roomId))
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                deleteTarget = box; showDeleteAlert = true
                            } label: { Label("Delete", systemImage: "trash") }
                            Button { editItem = box } label: {
                                Label("Edit", systemImage: "pencil")
                            }.tint(.sbPrimary)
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
        .navigationTitle("Boxes (\(allBoxes.count))")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAdd = true } label: {
                    Image(systemName: "plus.circle.fill").foregroundColor(.sbPrimary)
                }
            }
        }
        .sheet(isPresented: $showAdd)  { NavigationView { AddBoxView() } }
        .sheet(item: $editItem)        { b in NavigationView { AddBoxView(editing: b) } }
        .alert("Delete Box?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                if let b = deleteTarget { vm.deleteBox(b) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Items in this box will be unassigned.")
        }
    }
}

struct BoxListRow: View {
    var box: StorageBox
    var itemCount: Int
    var roomName: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: box.colorHex).opacity(0.15))
                    .frame(width: 46, height: 46)
                Image(systemName: "archivebox.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: box.colorHex))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(box.name).font(.system(size: 15, weight: .semibold)).foregroundColor(.sbTextPrimary)
                if !box.label.isEmpty {
                    Text(box.label).font(.system(size: 12)).foregroundColor(.sbTextSecondary)
                }
                Label(roomName, systemImage: "mappin.circle")
                    .font(.system(size: 11)).foregroundColor(.sbTextInactive)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(itemCount)").font(.system(size: 20, weight: .bold)).foregroundColor(.sbTextPrimary)
                Text("items").font(.system(size: 11)).foregroundColor(.sbTextInactive)
            }
        }
        .padding(12)
        .sbCard(0)
    }
}

extension UUID {
    static var zero: UUID { UUID(uuidString: "00000000-0000-0000-0000-000000000000")! }
}
