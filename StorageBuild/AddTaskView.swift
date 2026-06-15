import SwiftUI

struct AddTaskView: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode

    var editing: StorageTask? = nil
    var linkedItemName: String? = nil

    @State private var title      = ""
    @State private var notes      = ""
    @State private var priority: TaskPriority = .medium
    @State private var hasDueDate = false
    @State private var dueDate    = Date()
    @State private var showValidation = false
    @State private var saved      = false

    var isEditing: Bool { editing != nil }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 14) {
                    SBSectionHeader(title: "Task Details")
                    SBTextField(placeholder: "Task Title", text: $title, icon: "checkmark.circle")

                    if let linkedName = linkedItemName {
                        HStack(spacing: 8) {
                            Image(systemName: "link").foregroundColor(.sbPrimary).font(.system(size: 14))
                            Text("Linked to: \(linkedName)")
                                .font(.system(size: 13)).foregroundColor(.sbPrimary)
                        }
                        .padding(10)
                        .background(Color.sbPrimary.opacity(0.08))
                        .cornerRadius(8)
                    }
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Priority")
                    HStack(spacing: 10) {
                        ForEach(TaskPriority.allCases, id: \.self) { p in
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { priority = p }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: p.icon).font(.system(size: 14))
                                    Text(p.rawValue).font(.system(size: 14, weight: priority == p ? .semibold : .regular))
                                }
                                .foregroundColor(priority == p ? Color(hex: p.colorHex) : .sbTextSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(priority == p ? Color(hex: p.colorHex).opacity(0.12) : Color.sbCard2)
                                .cornerRadius(10)
                                .overlay(RoundedRectangle(cornerRadius: 10)
                                    .stroke(priority == p ? Color(hex: p.colorHex).opacity(0.4) : Color.clear, lineWidth: 1.5))
                            }
                        }
                    }
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Due Date")
                    Toggle("Set Due Date", isOn: $hasDueDate.animation())
                        .tint(.sbPrimary)
                        .font(.system(size: 15))
                    if hasDueDate {
                        DatePicker("Due Date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(.graphical)
                            .tint(.sbPrimary)
                    }
                }
                .sbCard()

                VStack(spacing: 14) {
                    SBSectionHeader(title: "Notes")
                    SBTextField(placeholder: "Optional notes...", text: $notes, isMultiline: true)
                }
                .sbCard()

                if showValidation && title.isEmpty {
                    Text("Task title is required")
                        .font(.system(size: 13)).foregroundColor(.sbError)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button(isEditing ? "Save Changes" : "Save Task") { saveTask() }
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
        .navigationTitle(isEditing ? "Edit Task" : "New Task")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.sbTextSecondary)
            }
        }
        .onAppear {
            if let t = editing {
                title = t.title; notes = t.notes; priority = t.priority
                if let d = t.dueDate { hasDueDate = true; dueDate = d }
            } else if let linked = linkedItemName {
                title = "Check item: \(linked)"
            }
        }
    }

    private func saveTask() {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { showValidation = true; return }
        let projectId = vm.currentProject?.id
        if isEditing, var t = editing {
            t.title = title; t.notes = notes; t.priority = priority
            t.dueDate = hasDueDate ? dueDate : nil
            vm.updateTask(t)
        } else {
            let t = StorageTask(projectId: projectId, title: title, notes: notes,
                                dueDate: hasDueDate ? dueDate : nil, priority: priority)
            vm.addTask(t)
        }
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}
