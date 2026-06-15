import SwiftUI

struct AddItemView: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode

    var editing: StorageItem? = nil
    var preselectedBoxId: UUID? = nil

    @State private var name       = ""
    @State private var category: ItemCategory = .other
    @State private var value      = ""
    @State private var notes      = ""
    @State private var status: ItemStatus = .inBox
    @State private var boxId: UUID?  = nil
    @State private var roomId: UUID? = nil
    @State private var showValidation = false
    @State private var saved      = false
    @State private var addAnother = false

    var isEditing: Bool { editing != nil }
    var projectId: UUID { vm.currentProject?.id ?? UUID() }
    var boxes: [StorageBox] { vm.boxes(for: projectId) }
    var rooms: [StorageRoom] { vm.rooms(for: projectId) }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 14) {
                    SBSectionHeader(title: "Item Details")
                    SBTextField(placeholder: "Item Name", text: $name, icon: "tag")

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category").font(.system(size: 12, weight: .medium)).foregroundColor(.sbTextSecondary)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                            ForEach(ItemCategory.allCases, id: \.self) { cat in
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { category = cat }
                                } label: {
                                    VStack(spacing: 4) {
                                        Image(systemName: cat.icon).font(.system(size: 18))
                                        Text(cat.rawValue).font(.system(size: 10, weight: .medium))
                                    }
                                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                                    .foregroundColor(category == cat ? .sbPrimary : .sbTextSecondary)
                                    .background(category == cat ? Color.sbPrimary.opacity(0.1) : Color.sbCard2)
                                    .cornerRadius(10)
                                    .overlay(RoundedRectangle(cornerRadius: 10)
                                        .stroke(category == cat ? Color.sbPrimary.opacity(0.4) : Color.clear, lineWidth: 1.5))
                                }
                            }
                        }
                    }

                    SBTextField(placeholder: "Value (optional)", text: $value, icon: "banknote")
                        .keyboardType(.decimalPad)
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Location")
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Status").font(.system(size: 12, weight: .medium)).foregroundColor(.sbTextSecondary)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(ItemStatus.allCases, id: \.self) { s in
                                    Button {
                                        withAnimation { status = s }
                                    } label: {
                                        Text(s.rawValue)
                                            .font(.system(size: 12, weight: status == s ? .semibold : .regular))
                                            .foregroundColor(status == s ? Color(hex: s.colorHex) : .sbTextSecondary)
                                            .padding(.horizontal, 12).padding(.vertical, 6)
                                            .background(status == s ? Color(hex: s.colorHex).opacity(0.12) : Color.sbCard2)
                                            .cornerRadius(8)
                                    }
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Box").font(.system(size: 12, weight: .medium)).foregroundColor(.sbTextSecondary)
                        Picker("Box", selection: $boxId) {
                            Text("No box").tag(UUID?.none)
                            ForEach(boxes) { box in
                                Text(box.name).tag(Optional(box.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(Color.sbCard2)
                        .cornerRadius(10)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.sbDivider, lineWidth: 1))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Room").font(.system(size: 12, weight: .medium)).foregroundColor(.sbTextSecondary)
                        Picker("Room", selection: $roomId) {
                            Text("No room").tag(UUID?.none)
                            ForEach(rooms) { room in
                                Text(room.name).tag(Optional(room.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(Color.sbCard2)
                        .cornerRadius(10)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.sbDivider, lineWidth: 1))
                    }
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Notes")
                    SBTextField(placeholder: "Optional comment...", text: $notes, isMultiline: true)
                }
                .sbCard()

                if showValidation && name.isEmpty {
                    Text("Item name is required")
                        .font(.system(size: 13)).foregroundColor(.sbError)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                VStack(spacing: 10) {
                    Button(isEditing ? "Save Changes" : "Save Item") { save(andAnother: false) }
                        .buttonStyle(SBPrimaryButton())
                    if !isEditing {
                        Button("Add Another") { save(andAnother: true) }
                            .buttonStyle(SBSecondaryButton())
                    }
                }

                if saved {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.sbSuccess)
                        Text("Saved!").font(.system(size: 14)).foregroundColor(.sbSuccess)
                    }
                }
            }
            .padding(16)
        }
        .background(Color.sbBg.ignoresSafeArea())
        .navigationTitle(isEditing ? "Edit Item" : "New Item")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.sbTextSecondary)
            }
        }
        .onAppear {
            if let it = editing {
                name = it.name; category = it.category
                value = it.value > 0 ? String(format: "%.2f", it.value) : ""
                notes = it.notes; status = it.status
                boxId = it.boxId; roomId = it.roomId
            } else {
                boxId = preselectedBoxId
                if let bid = preselectedBoxId, let box = vm.boxes.first(where: { $0.id == bid }) {
                    roomId = box.roomId
                    status = .inBox
                }
            }
        }
    }

    private func save(andAnother: Bool) {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { showValidation = true; return }
        let valDouble = Double(value) ?? 0
        if isEditing, var it = editing {
            it.name = name; it.category = category; it.value = valDouble
            it.notes = notes; it.status = status; it.boxId = boxId; it.roomId = roomId
            vm.updateItem(it)
        } else {
            let it = StorageItem(projectId: projectId, boxId: boxId, roomId: roomId,
                                 name: name, category: category, value: valDouble,
                                 notes: notes, status: status)
            vm.addItem(it)
        }
        withAnimation { saved = true }
        if andAnother {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                name = ""; value = ""; notes = ""
                withAnimation { saved = false }
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
}
