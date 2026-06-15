import SwiftUI
import Combine

struct ItemDetailView: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode

    var item: StorageItem

    @State private var showEdit        = false
    @State private var showMoveItem    = false
    @State private var showAddTask     = false
    @State private var showDeleteAlert = false
    @State private var currentItem: StorageItem

    init(item: StorageItem) {
        self.item = item
        _currentItem = State(initialValue: item)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                VStack(spacing: 12) {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: currentItem.status.colorHex).opacity(0.15))
                                .frame(width: 72, height: 72)
                            Image(systemName: currentItem.category.icon)
                                .font(.system(size: 32))
                                .foregroundColor(Color(hex: currentItem.status.colorHex))
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(currentItem.name)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.sbTextPrimary)
                            SBBadge(text: currentItem.status.rawValue,
                                    color: Color(hex: currentItem.status.colorHex))
                            SBBadge(text: currentItem.category.rawValue, color: .sbPrimary)
                        }
                        Spacer()
                    }
                }
                .sbCard()

                // Details grid
                VStack(spacing: 0) {
                    detailRow(label: "Location", value: vm.locationName(for: currentItem), icon: "mappin.circle")
                    detailRow(label: "Box",      value: vm.boxName(for: currentItem.boxId),  icon: "archivebox")
                    detailRow(label: "Room",     value: vm.roomName(for: currentItem.roomId), icon: "square.grid.2x2")
                    if currentItem.value > 0 {
                        detailRow(label: "Value", value: "$\(String(format: "%.2f", currentItem.value))", icon: "banknote")
                    }
                    detailRow(label: "Added",    value: DateFormatter.sbDate.string(from: currentItem.createdAt), icon: "calendar")
                    detailRow(label: "Updated",  value: DateFormatter.sbDate.string(from: currentItem.updatedAt), icon: "clock")
                }
                .sbCard(0)
                .cornerRadius(16)

                if !currentItem.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        SBSectionHeader(title: "Notes")
                        Text(currentItem.notes)
                            .font(.system(size: 15))
                            .foregroundColor(.sbTextSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .sbCard()
                }

                // Actions
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        Button("Edit Item") { showEdit = true }
                            .buttonStyle(SBPrimaryButton())
                        Button("Move") { showMoveItem = true }
                            .buttonStyle(SBSecondaryButton())
                    }
                    HStack(spacing: 10) {
                        Button("Duplicate") { duplicateItem() }
                            .buttonStyle(SBSecondaryButton())
                        Button("Create Task") { showAddTask = true }
                            .buttonStyle(SBSmallButton(color: .sbOrange))
                            .frame(maxWidth: .infinity)
                    }
                    Button(role: .destructive) { showDeleteAlert = true } label: {
                        Text("Delete Item")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.sbError)
                    }
                }
                .sbCard()

                // Move history for this item
                let itemMoves = vm.moves.filter { $0.itemId == currentItem.id }
                if !itemMoves.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SBSectionHeader(title: "Move History")
                        ForEach(itemMoves.reversed()) { move in
                            HStack(spacing: 10) {
                                Image(systemName: "arrow.right.circle.fill")
                                    .foregroundColor(.sbPrimary).font(.system(size: 14))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(move.fromLocation) → \(move.toLocation)")
                                        .font(.system(size: 13, weight: .medium)).foregroundColor(.sbTextPrimary)
                                    Text(DateFormatter.sbDate.string(from: move.date))
                                        .font(.system(size: 11)).foregroundColor(.sbTextInactive)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .sbCard()
                }
            }
            .padding(16)
        }
        .background(Color.sbBg.ignoresSafeArea())
        .navigationTitle(currentItem.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEdit) {
            NavigationView { AddItemView(editing: currentItem) }
        }
        .sheet(isPresented: $showMoveItem) {
            MoveItemSheet(item: currentItem)
        }
        .sheet(isPresented: $showAddTask) {
            NavigationView { AddTaskView(linkedItemName: currentItem.name) }
        }
        .alert("Delete Item?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                vm.deleteItem(currentItem)
                presentationMode.wrappedValue.dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
        .onReceive(vm.$items) { items in
            if let updated = items.first(where: { $0.id == currentItem.id }) {
                currentItem = updated
            }
        }
    }

    @ViewBuilder
    func detailRow(label: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.sbTextInactive)
                .font(.system(size: 15))
                .frame(width: 24)
            Text(label).font(.system(size: 14)).foregroundColor(.sbTextSecondary)
            Spacer()
            Text(value).font(.system(size: 14, weight: .semibold)).foregroundColor(.sbTextPrimary)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        Rectangle().fill(Color.sbDivider).frame(height: 0.5).padding(.horizontal, 16)
    }

    private func duplicateItem() {
        var copy = currentItem
        copy.id = UUID()
        copy.name = currentItem.name + " (copy)"
        copy.createdAt = Date()
        copy.updatedAt = Date()
        vm.addItem(copy)
    }
}

// MARK: - Move Item Sheet
struct MoveItemSheet: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode
    var item: StorageItem
    @State private var selectedBoxId: UUID?  = nil
    @State private var selectedRoomId: UUID? = nil

    var body: some View {
        NavigationView {
            List {
                Section("Move to Box") {
                    Button {
                        vm.moveItem(item, toBox: nil, toRoom: selectedRoomId)
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        HStack {
                            Text("No box (room only)").foregroundColor(.sbTextPrimary)
                            Spacer()
                            if item.boxId == nil { Image(systemName: "checkmark").foregroundColor(.sbPrimary) }
                        }
                    }
                    ForEach(vm.boxes) { box in
                        Button {
                            vm.moveItem(item, toBox: box.id, toRoom: box.roomId)
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(box.name).foregroundColor(.sbTextPrimary)
                                    Text(vm.roomName(for: box.roomId)).font(.system(size: 11)).foregroundColor(.sbTextSecondary)
                                }
                                Spacer()
                                if item.boxId == box.id { Image(systemName: "checkmark").foregroundColor(.sbPrimary) }
                            }
                        }
                    }
                }
                Section("Move to Room") {
                    ForEach(vm.rooms) { room in
                        Button {
                            vm.moveItem(item, toBox: nil, toRoom: room.id)
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            HStack {
                                Text(room.name).foregroundColor(.sbTextPrimary)
                                Spacer()
                                if item.boxId == nil && item.roomId == room.id {
                                    Image(systemName: "checkmark").foregroundColor(.sbPrimary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Move Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.sbTextSecondary)
                }
            }
        }
    }
}
