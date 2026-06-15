import SwiftUI

struct AddProjectView: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode

    var editing: StorageProject? = nil

    @State private var name       = ""
    @State private var objectType = "Apartment"
    @State private var address    = ""
    @State private var startDate  = Date()
    @State private var notes      = ""
    @State private var showValidation = false
    @State private var saved      = false

    var isEditing: Bool { editing != nil }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 14) {
                    SBSectionHeader(title: "Project Details")
                    SBTextField(placeholder: "Project Name", text: $name, icon: "pencil")
                    Picker("Object Type", selection: $objectType) {
                        ForEach(objectTypes, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)
                    SBTextField(placeholder: "Address / Label (optional)", text: $address, icon: "mappin")
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Timeline")
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .tint(.sbPrimary)
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Notes")
                    SBTextField(placeholder: "Optional notes...", text: $notes, isMultiline: true)
                }
                .sbCard()

                if showValidation && name.isEmpty {
                    Text("Project name is required")
                        .font(.system(size: 13)).foregroundColor(.sbError)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button(isEditing ? "Save Changes" : "Save Project") { saveProject() }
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
        .navigationTitle(isEditing ? "Edit Project" : "New Project")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                    .foregroundColor(.sbTextSecondary)
            }
        }
        .onAppear {
            if let p = editing {
                name = p.name; objectType = p.objectType
                address = p.address; startDate = p.startDate; notes = p.notes
            }
        }
    }

    private func saveProject() {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            showValidation = true; return
        }
        if isEditing, var p = editing {
            p.name = name; p.objectType = objectType
            p.address = address; p.startDate = startDate; p.notes = notes
            vm.updateProject(p)
        } else {
            let p = StorageProject(name: name, objectType: objectType,
                                   address: address, startDate: startDate,
                                   notes: notes, status: .active)
            vm.addProject(p)
        }
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}
