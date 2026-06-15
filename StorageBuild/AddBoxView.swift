import SwiftUI

struct AddBoxView: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode

    var editing: StorageBox? = nil
    var preselectedRoom: StorageRoom? = nil
    var preselectedRoomId: UUID? = nil

    @State private var name       = ""
    @State private var label      = ""
    @State private var colorHex   = "3B82F6"
    @State private var roomId: UUID? = nil
    @State private var notes      = ""
    @State private var showValidation = false
    @State private var saved      = false

    var isEditing: Bool { editing != nil }
    var rooms: [StorageRoom] { vm.currentProject.map { vm.rooms(for: $0.id) } ?? vm.rooms }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 14) {
                    SBSectionHeader(title: "Box Details")
                    SBTextField(placeholder: "Box Name", text: $name, icon: "archivebox")
                    SBTextField(placeholder: "Label / Description", text: $label, icon: "tag")
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Color")
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 10) {
                        ForEach(boxColors, id: \.self) { hex in
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { colorHex = hex }
                            } label: {
                                ZStack {
                                    Circle().fill(Color(hex: hex)).frame(width: 32, height: 32)
                                    if colorHex == hex {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                        }
                    }
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Storage Zone")
                    if rooms.isEmpty {
                        Text("No rooms available — add a room first")
                            .font(.system(size: 13)).foregroundColor(.sbTextInactive)
                    } else {
                        Picker("Room", selection: $roomId) {
                            Text("None (Unassigned)").tag(UUID?.none)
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
                    SBTextField(placeholder: "Optional notes...", text: $notes, isMultiline: true)
                }
                .sbCard()

                if showValidation && name.isEmpty {
                    Text("Box name is required")
                        .font(.system(size: 13)).foregroundColor(.sbError)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button(isEditing ? "Save Changes" : "Save Box") { saveBox() }
                    .buttonStyle(SBPrimaryButton())

                if saved {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.sbSuccess)
                        Text("Saved successfully").font(.system(size: 14)).foregroundColor(.sbSuccess)
                    }
                }
            }
            .padding(16)
        }
        .background(Color.sbBg.ignoresSafeArea())
        .navigationTitle(isEditing ? "Edit Box" : "New Box")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.sbTextSecondary)
            }
        }
        .onAppear {
            if let b = editing {
                name = b.name; label = b.label
                colorHex = b.colorHex; roomId = b.roomId; notes = b.notes
            } else {
                roomId = preselectedRoom?.id ?? preselectedRoomId
            }
        }
    }

    private func saveBox() {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { showValidation = true; return }
        let projectId = vm.currentProject?.id ?? UUID()
        if isEditing, var b = editing {
            b.name = name; b.label = label; b.colorHex = colorHex
            b.roomId = roomId; b.notes = notes
            vm.updateBox(b)
        } else {
            let b = StorageBox(projectId: projectId, roomId: roomId,
                               name: name, label: label, colorHex: colorHex, notes: notes)
            vm.addBox(b)
        }
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}
