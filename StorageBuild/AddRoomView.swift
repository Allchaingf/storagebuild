import SwiftUI

struct AddRoomView: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode

    var editing: StorageRoom? = nil

    @State private var name   = ""
    @State private var floor  = 0
    @State private var area   = ""
    @State private var notes  = ""
    @State private var status: RoomStatus = .active
    @State private var showValidation = false
    @State private var saved  = false

    var isEditing: Bool { editing != nil }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 14) {
                    SBSectionHeader(title: "Room Details")
                    SBTextField(placeholder: "Room Name (e.g. Living Room)", text: $name, icon: "house")
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Floor").font(.system(size: 12, weight: .medium)).foregroundColor(.sbTextSecondary)
                            Stepper("Floor \(floor)", value: $floor, in: 0...50)
                                .labelsHidden()
                            Text("Floor: \(floor)").font(.system(size: 14)).foregroundColor(.sbTextPrimary)
                        }
                        Spacer()
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Area (m²)").font(.system(size: 12, weight: .medium)).foregroundColor(.sbTextSecondary)
                            SBTextField(placeholder: "0", text: $area, icon: "ruler")
                                .keyboardType(.decimalPad)
                        }
                    }
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Status")
                    HStack(spacing: 8) {
                        ForEach(RoomStatus.allCases, id: \.self) { s in
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { status = s }
                            } label: {
                                Text(s.rawValue)
                                    .font(.system(size: 12, weight: status == s ? .semibold : .regular))
                                    .foregroundColor(status == s ? Color(hex: s.colorHex) : .sbTextSecondary)
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(status == s ? Color(hex: s.colorHex).opacity(0.12) : Color.sbCard2)
                                    .cornerRadius(8)
                                    .overlay(RoundedRectangle(cornerRadius: 8)
                                        .stroke(status == s ? Color(hex: s.colorHex).opacity(0.4) : Color.clear, lineWidth: 1))
                            }
                        }
                    }
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Notes")
                    SBTextField(placeholder: "Optional notes...", text: $notes, isMultiline: true)
                }
                .sbCard()

                if showValidation && name.isEmpty {
                    Text("Room name is required")
                        .font(.system(size: 13)).foregroundColor(.sbError)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button(isEditing ? "Save Changes" : "Save Room") { saveRoom() }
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
        .navigationTitle(isEditing ? "Edit Room" : "New Room")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.sbTextSecondary)
            }
        }
        .onAppear {
            if let r = editing {
                name = r.name; floor = r.floor
                area = r.area > 0 ? String(format: "%.0f", r.area) : ""
                notes = r.notes; status = r.status
            }
        }
    }

    private func saveRoom() {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { showValidation = true; return }
        let areaVal = Double(area) ?? 0
        let projectId = vm.currentProject?.id ?? UUID()

        if isEditing, var r = editing {
            r.name = name; r.floor = floor; r.area = areaVal
            r.notes = notes; r.status = status
            vm.updateRoom(r)
        } else {
            let r = StorageRoom(projectId: projectId, name: name, floor: floor,
                                area: areaVal, notes: notes, status: status)
            vm.addRoom(r)
        }
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}
