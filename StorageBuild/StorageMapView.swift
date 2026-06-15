import SwiftUI

struct StorageMapView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showAddBox  = false
    @State private var showSearch  = false
    @State private var showMoveItem = false
    @State private var selectedBox: StorageBox?
    @State private var selectedRoom: StorageRoom?
    @State private var expandedRooms: Set<UUID> = []

    var projectId: UUID? { vm.currentProject?.id }
    var rooms: [StorageRoom] { projectId.map { vm.rooms(for: $0) } ?? vm.rooms }
    var unassignedBoxes: [StorageBox] {
        let all = projectId.map { vm.boxes(for: $0) } ?? vm.boxes
        return all.filter { $0.roomId == nil }
    }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    if rooms.isEmpty && unassignedBoxes.isEmpty {
                        SBEmptyState(
                            icon: "map", title: "Storage Map Empty",
                            subtitle: "Add rooms and boxes to visualize your storage layout",
                            buttonTitle: "Add Box") { showAddBox = true }
                    } else {
                        // Rooms with boxes
                        ForEach(rooms) { room in
                            let roomBoxes  = vm.boxes(inRoom: room.id)
                            let totalItems = roomBoxes.reduce(0) { $0 + vm.itemCount(forBox: $1.id) }
                            RoomMapCard(room: room,
                                       boxes: roomBoxes,
                                       totalItems: totalItems,
                                       isExpanded: expandedRooms.contains(room.id),
                                       onToggle: { toggleRoom(room.id) },
                                       onBoxTap: { box in selectedBox = box },
                                       onAddBox: { selectedRoom = room; showAddBox = true })
                        }

                        // Unassigned boxes
                        if !unassignedBoxes.isEmpty {
                            UnassignedBoxesCard(boxes: unassignedBoxes,
                                               onBoxTap: { selectedBox = $0 })
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.sbBg.ignoresSafeArea())
            .navigationTitle("Storage Map")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        Button { showSearch = true } label: {
                            Image(systemName: "magnifyingglass").foregroundColor(.sbPrimary)
                        }
                        Button { showAddBox = true } label: {
                            Image(systemName: "plus.circle.fill").foregroundColor(.sbPrimary)
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddBox) {
                NavigationView { AddBoxView(preselectedRoom: selectedRoom) }
                    .onDisappear { selectedRoom = nil }
            }
            .sheet(isPresented: $showSearch) { SearchView() }
            .sheet(item: $selectedBox)       { box in NavigationView { BoxDetailView(box: box) } }
        }
    }

    private func toggleRoom(_ id: UUID) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            if expandedRooms.contains(id) { expandedRooms.remove(id) } else { expandedRooms.insert(id) }
        }
    }
}

// MARK: - Room Map Card
struct RoomMapCard: View {
    var room: StorageRoom
    var boxes: [StorageBox]
    var totalItems: Int = 0
    var isExpanded: Bool
    var onToggle: () -> Void
    var onBoxTap: (StorageBox) -> Void
    var onAddBox: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: onToggle) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(hex: room.status.colorHex).opacity(0.12))
                            .frame(width: 36, height: 36)
                        Image(systemName: "square.grid.2x2.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: room.status.colorHex))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(room.name).font(.system(size: 15, weight: .semibold)).foregroundColor(.sbTextPrimary)
                        Text("\(boxes.count) boxes · \(totalItems) items")
                            .font(.system(size: 11)).foregroundColor(.sbTextSecondary)
                    }
                    Spacer()
                    SBBadge(text: room.status.rawValue, color: Color(hex: room.status.colorHex))
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.sbTextInactive)
                }
                .padding(14)
            }

            if isExpanded {
                Rectangle().fill(Color.sbDivider).frame(height: 0.5).padding(.horizontal, 14)

                if boxes.isEmpty {
                    Button(action: onAddBox) {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.dotted")
                                .foregroundColor(.sbPrimary).font(.system(size: 18))
                            Text("Add Box to \(room.name)")
                                .font(.system(size: 14)).foregroundColor(.sbPrimary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(16)
                    }
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                        ForEach(boxes) { box in
                            BoxMapCell(box: box) { onBoxTap(box) }
                        }
                        Button(action: onAddBox) {
                            VStack(spacing: 6) {
                                Image(systemName: "plus").font(.system(size: 20)).foregroundColor(.sbPrimary)
                                Text("Add").font(.system(size: 11, weight: .semibold)).foregroundColor(.sbPrimary)
                            }
                            .frame(height: 80)
                            .frame(maxWidth: .infinity)
                            .background(Color.sbPrimary.opacity(0.06))
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Color.sbPrimary.opacity(0.3), style: StrokeStyle(lineWidth: 1.5, dash: [6])))
                        }
                    }
                    .padding(14)
                }
            }
        }
        .background(Color.sbCard)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Box Map Cell
struct BoxMapCell: View {
    @EnvironmentObject var vm: AppViewModel
    var box: StorageBox
    var onTap: () -> Void

    var itemCount: Int { vm.itemCount(forBox: box.id) }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: box.colorHex).opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: "archivebox.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: box.colorHex))
                }
                Text(box.name)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.sbTextPrimary)
                    .lineLimit(2).multilineTextAlignment(.center)
                Text("\(itemCount) items")
                    .font(.system(size: 10))
                    .foregroundColor(.sbTextInactive)
            }
            .frame(height: 100)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Color.sbCard2)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: box.colorHex).opacity(0.2), lineWidth: 1))
        }
    }
}

// MARK: - Unassigned Boxes Card
struct UnassignedBoxesCard: View {
    var boxes: [StorageBox]
    var onBoxTap: (StorageBox) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "questionmark.square.fill").foregroundColor(.sbOrange).font(.system(size: 16))
                Text("Unassigned Boxes").font(.system(size: 14, weight: .semibold)).foregroundColor(.sbTextPrimary)
                Spacer()
                Text("\(boxes.count)").font(.system(size: 13)).foregroundColor(.sbTextSecondary)
            }
            .padding(.horizontal, 14).padding(.top, 14)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(boxes) { box in
                        BoxMapCell(box: box) { onBoxTap(box) }.frame(width: 100)
                    }
                }
                .padding(.horizontal, 14).padding(.bottom, 14)
            }
        }
        .background(Color.sbCard)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Box Detail
struct BoxDetailView: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode
    var box: StorageBox
    @State private var showAddItem = false
    @State private var showEditBox = false
    @State private var showMoveBox = false
    @State private var selectedRoom: UUID?

    var items: [StorageItem] { vm.items(inBox: box.id) }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Box header card
                VStack(spacing: 12) {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: box.colorHex).opacity(0.15))
                                .frame(width: 64, height: 64)
                            Image(systemName: "archivebox.fill")
                                .font(.system(size: 28))
                                .foregroundColor(Color(hex: box.colorHex))
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(box.name).font(.system(size: 20, weight: .bold)).foregroundColor(.sbTextPrimary)
                            if !box.label.isEmpty {
                                Text(box.label).font(.system(size: 14)).foregroundColor(.sbTextSecondary)
                            }
                            Text(vm.roomName(for: box.roomId)).font(.system(size: 13)).foregroundColor(.sbTextInactive)
                        }
                        Spacer()
                    }
                    HStack(spacing: 12) {
                        Button("Move Box") { showMoveBox = true }
                            .buttonStyle(SBSmallButton(color: .sbOrange))
                        Button("Edit") { showEditBox = true }
                            .buttonStyle(SBSmallButton())
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .sbCard()

                // Items
                VStack(alignment: .leading, spacing: 12) {
                    SBSectionHeader(title: "Items (\(items.count))",
                                    action: "Add Item") { showAddItem = true }
                    if items.isEmpty {
                        Text("No items in this box yet")
                            .font(.system(size: 14)).foregroundColor(.sbTextInactive)
                            .frame(maxWidth: .infinity, alignment: .center).padding()
                    } else {
                        ForEach(items) { item in
                            ItemRowCompact(item: item)
                        }
                    }
                }
                .sbCard()
            }
            .padding(16)
        }
        .background(Color.sbBg.ignoresSafeArea())
        .navigationTitle(box.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddItem) {
            NavigationView { AddItemView(preselectedBoxId: box.id) }
        }
        .sheet(isPresented: $showEditBox) {
            NavigationView { AddBoxView(editing: box) }
        }
        .sheet(isPresented: $showMoveBox) {
            MoveBoxSheet(box: box)
        }
    }
}

// MARK: - Move Box Sheet
struct MoveBoxSheet: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode
    var box: StorageBox
    @State private var selectedRoomId: UUID?

    var body: some View {
        NavigationView {
            List {
                Section("Move to Room") {
                    Button {
                        vm.moveBox(box, to: nil)
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        HStack {
                            Text("Unassigned").foregroundColor(.sbTextPrimary)
                            Spacer()
                            if box.roomId == nil { Image(systemName: "checkmark").foregroundColor(.sbPrimary) }
                        }
                    }
                    ForEach(vm.rooms) { room in
                        Button {
                            vm.moveBox(box, to: room.id)
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            HStack {
                                Text(room.name).foregroundColor(.sbTextPrimary)
                                Spacer()
                                if box.roomId == room.id {
                                    Image(systemName: "checkmark").foregroundColor(.sbPrimary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Move Box")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.sbTextSecondary)
                }
            }
        }
    }
}
