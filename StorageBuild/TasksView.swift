import SwiftUI

struct TasksView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showAdd    = false
    @State private var editItem: StorageTask?
    @State private var filterTab  = 0  // 0=All, 1=Today, 2=Overdue, 3=Done
    @State private var appeared   = false

    let filters = ["All", "Today", "Overdue", "Done"]

    var displayedTasks: [StorageTask] {
        switch filterTab {
        case 1: return vm.todayTasks
        case 2: return vm.overdueTasks
        case 3: return vm.tasks.filter { $0.isCompleted }
        default: return vm.tasks.sorted { !$0.isCompleted && $1.isCompleted }
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filter tabs
                HStack(spacing: 0) {
                    ForEach(Array(filters.enumerated()), id: \.offset) { idx, f in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { filterTab = idx }
                        } label: {
                            VStack(spacing: 6) {
                                Text(f)
                                    .font(.system(size: 13, weight: filterTab == idx ? .semibold : .regular))
                                    .foregroundColor(filterTab == idx ? .sbPrimary : .sbTextSecondary)
                                    .padding(.top, 8)
                                Rectangle()
                                    .fill(filterTab == idx ? Color.sbPrimary : Color.clear)
                                    .frame(height: 2)
                                    .cornerRadius(1)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 16)
                Rectangle().fill(Color.sbDivider).frame(height: 0.5)

                // Stats row
                HStack(spacing: 12) {
                    taskStat(count: vm.tasks.filter { !$0.isCompleted }.count, label: "Pending",  color: .sbPrimary)
                    taskStat(count: vm.overdueTasks.count,                     label: "Overdue",  color: .sbError)
                    taskStat(count: vm.tasks.filter { $0.isCompleted }.count,  label: "Done",     color: .sbSuccess)
                }
                .padding(.horizontal, 16).padding(.vertical, 12)

                if displayedTasks.isEmpty {
                    SBEmptyState(
                        icon: "checklist",
                        title: filterTab == 3 ? "No Completed Tasks" : "No Tasks",
                        subtitle: filterTab == 3 ? "Complete tasks to see them here" : "Add tasks to stay organized during renovation",
                        buttonTitle: filterTab == 3 ? nil : "Add Task"
                    ) { showAdd = true }
                    .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(displayedTasks) { task in
                            TaskRowView(task: task)
                                .onTapGesture { editItem = task }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) { vm.deleteTask(task) } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    Button { editItem = task } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }.tint(.sbPrimary)
                                }
                                .swipeActions(edge: .leading) {
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            vm.toggleTask(task)
                                        }
                                    } label: {
                                        Label(task.isCompleted ? "Undo" : "Done",
                                              systemImage: task.isCompleted ? "arrow.uturn.left" : "checkmark")
                                    }.tint(task.isCompleted ? .sbOrange : .sbSuccess)
                                }
                                .listRowBackground(Color.sbBg)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                        }
                    }
                    .listStyle(.plain).background(Color.sbBg)
                }
            }
            .background(Color.sbBg.ignoresSafeArea())
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill").foregroundColor(.sbPrimary)
                    }
                }
            }
            .sheet(isPresented: $showAdd)  { NavigationView { AddTaskView() } }
            .sheet(item: $editItem)        { t in NavigationView { AddTaskView(editing: t) } }
        }
    }

    func taskStat(count: Int, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(count)").font(.system(size: 22, weight: .bold)).foregroundColor(color)
            Text(label).font(.system(size: 11)).foregroundColor(.sbTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.06))
        .cornerRadius(10)
    }
}

// MARK: - Task Row
struct TaskRowView: View {
    @EnvironmentObject var vm: AppViewModel
    var task: StorageTask

    var isOverdue: Bool {
        guard let d = task.dueDate else { return false }
        return d < Date() && !task.isCompleted
    }

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { vm.toggleTask(task) }
            } label: {
                ZStack {
                    Circle()
                        .stroke(task.isCompleted ? Color.sbSuccess : Color(hex: task.priority.colorHex),
                                lineWidth: 2)
                        .frame(width: 24, height: 24)
                    if task.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.sbSuccess)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(task.isCompleted ? .sbTextInactive : .sbTextPrimary)
                    .strikethrough(task.isCompleted)
                HStack(spacing: 8) {
                    if let d = task.dueDate {
                        Label(DateFormatter.sbDate.string(from: d), systemImage: "calendar")
                            .font(.system(size: 11))
                            .foregroundColor(isOverdue ? .sbError : .sbTextInactive)
                    }
                    if !task.notes.isEmpty {
                        Text(task.notes).font(.system(size: 11)).foregroundColor(.sbTextInactive).lineLimit(1)
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                SBBadge(text: task.priority.rawValue, color: Color(hex: task.priority.colorHex))
                if isOverdue {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 14)).foregroundColor(.sbError)
                }
            }
        }
        .padding(12).sbCard(0)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isOverdue ? Color.sbError.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}
