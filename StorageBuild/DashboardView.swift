import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showAddProject = false
    @State private var showProjects   = false
    @State private var showReports    = false
    @State private var showSearch     = false
    @State private var showTasks      = false
    @State private var appeared       = false

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Active Project Card
                    activeProjectCard

                    // Stats row
                    statsRow
                        .padding(.horizontal, 16)

                    // Today Actions
                    if !vm.todayTasks.isEmpty {
                        todaySection
                    }

                    // Warnings
                    if !vm.overdueTasks.isEmpty {
                        warningsSection
                    }

                    // Progress
                    progressSection

                    Spacer(minLength: 20)
                }
                .padding(.top, 8)
            }
            .background(Color.sbBg.ignoresSafeArea())
            .navigationTitle("Dashboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showSearch = true } label: {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.sbPrimary)
                    }
                }
            }
            .sheet(isPresented: $showAddProject)  { NavigationView { AddProjectView() } }
            .sheet(isPresented: $showProjects)    { NavigationView { ProjectsView() } }
            .sheet(isPresented: $showReports)     { NavigationView { ReportsView() } }
            .sheet(isPresented: $showSearch)      { SearchView() }
            .sheet(isPresented: $showTasks)       { NavigationView { TasksView() } }
        }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) { appeared = true } }
    }

    // MARK: - Active Project Card
    var activeProjectCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let project = vm.currentProject {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Circle().fill(Color.sbSuccess).frame(width: 8, height: 8)
                            Text("Active Project")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.sbSuccess)
                        }
                        Text(project.name)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                        Text(project.address.isEmpty ? project.objectType : project.address)
                            .font(.system(size: 14))
                            .foregroundColor(Color.white.opacity(0.8))
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Started")
                            .font(.system(size: 11))
                            .foregroundColor(Color.white.opacity(0.7))
                        Text(DateFormatter.sbDate.string(from: project.startDate))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .padding(20)

                Rectangle().fill(Color.white.opacity(0.15)).frame(height: 0.5)

                HStack(spacing: 0) {
                    dashMiniStat(value: "\(vm.rooms(for: project.id).count)",  label: "Zones",  icon: "square.grid.2x2")
                    dashMiniStat(value: "\(vm.boxes(for: project.id).count)",  label: "Boxes",  icon: "cube.box")
                    dashMiniStat(value: "\(vm.items(for: project.id).count)",  label: "Items",  icon: "archivebox")
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 36)).foregroundColor(Color.white.opacity(0.8))
                    Text("No active project").font(.system(size: 18, weight: .semibold)).foregroundColor(.white)
                    Text("Create a project to start organizing your renovation")
                        .font(.system(size: 14)).foregroundColor(Color.white.opacity(0.75)).multilineTextAlignment(.center)
                    Button("Add Project") { showAddProject = true }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color(hex: "2563EB"))
                        .padding(.horizontal, 20).padding(.vertical, 10)
                        .background(Color.white)
                        .cornerRadius(10)
                }
                .padding(24)
                .frame(maxWidth: .infinity)
            }
        }
        .background(
            LinearGradient(colors: [Color(hex: "1E3A5F"), Color(hex: "2563EB")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(20)
        .shadow(color: Color.sbPrimary.opacity(0.3), radius: 16, x: 0, y: 6)
        .padding(.horizontal, 16)
        .offset(y: appeared ? 0 : 20)
        .opacity(appeared ? 1 : 0)
    }

    func dashMiniStat(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 16)).foregroundColor(Color.white.opacity(0.8))
            Text(value).font(.system(size: 20, weight: .bold)).foregroundColor(.white)
            Text(label).font(.system(size: 11)).foregroundColor(Color.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - Stats Row
    var statsRow: some View {
        HStack(spacing: 12) {
            SBStatCard(title: "Pending Tasks",  value: "\(vm.tasks.filter { !$0.isCompleted }.count)",
                       icon: "checklist",        color: .sbPrimary)
            SBStatCard(title: "Overdue",        value: "\(vm.overdueTasks.count)",
                       icon: "exclamationmark.circle", color: .sbError)
        }
        .offset(y: appeared ? 0 : 20)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.15), value: appeared)
    }

    // MARK: - Today
    var todaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SBSectionHeader(title: "Today Actions",
                            action: "All Tasks") { showTasks = true }
            ForEach(vm.todayTasks.prefix(3)) { task in
                TodayTaskRow(task: task)
            }
        }
        .padding(.horizontal, 16)
        .offset(y: appeared ? 0 : 16)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: appeared)
    }

    // MARK: - Warnings
    var warningsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SBSectionHeader(title: "Warnings")
            ForEach(vm.overdueTasks.prefix(3)) { task in
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.sbError).font(.system(size: 18))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.title).font(.system(size: 14, weight: .semibold)).foregroundColor(.sbTextPrimary)
                        if let d = task.dueDate {
                            Text("Due: \(DateFormatter.sbDate.string(from: d))")
                                .font(.system(size: 12)).foregroundColor(.sbError)
                        }
                    }
                    Spacer()
                }
                .padding(12)
                .background(Color.sbError.opacity(0.06))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.sbError.opacity(0.2), lineWidth: 1))
            }
        }
        .padding(.horizontal, 16)
        .offset(y: appeared ? 0 : 16)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.25), value: appeared)
    }

    // MARK: - Progress
    var progressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SBSectionHeader(title: "Progress", action: "Report") { showReports = true }

            if let project = vm.currentProject {
                let projectRooms = vm.rooms(for: project.id)
                if projectRooms.isEmpty {
                    Text("Add rooms to see progress")
                        .font(.system(size: 14)).foregroundColor(.sbTextInactive)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                } else {
                    ForEach(projectRooms.prefix(4)) { room in
                        let total = vm.boxCount(forRoom: room.id)
                        let boxIds = Set(vm.boxes(inRoom: room.id).map { $0.id })
                        let inBoxes = vm.items.filter { $0.boxId.map { boxIds.contains($0) } ?? false }.count
                        let itemsInRoom = vm.items(inRoom: room.id).count + inBoxes
                        let progress = total == 0 ? 0.0 : min(Double(itemsInRoom) / Double(max(total * 2, 1)), 1.0)
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(room.name).font(.system(size: 14, weight: .semibold)).foregroundColor(.sbTextPrimary)
                                Spacer()
                                Text("\(total) boxes").font(.system(size: 12)).foregroundColor(.sbTextSecondary)
                                SBBadge(text: room.status.rawValue, color: Color(hex: room.status.colorHex))
                            }
                            SBProgressBar(progress: progress)
                        }
                        .padding(12)
                        .sbCard(0)
                    }
                }
            } else {
                Text("No active project")
                    .font(.system(size: 14)).foregroundColor(.sbTextInactive)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }

            HStack(spacing: 12) {
                Button("Add Project") { showAddProject = true }.buttonStyle(SBPrimaryButton())
                Button("Open Report") { showReports  = true }.buttonStyle(SBSecondaryButton())
            }
        }
        .padding(.horizontal, 16)
        .offset(y: appeared ? 0 : 16)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: appeared)
    }
}

// MARK: - Today Task Row
struct TodayTaskRow: View {
    @EnvironmentObject var vm: AppViewModel
    var task: StorageTask

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    vm.toggleTask(task)
                }
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(task.isCompleted ? .sbSuccess : .sbTextInactive)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(task.isCompleted ? .sbTextInactive : .sbTextPrimary)
                    .strikethrough(task.isCompleted)
                if let d = task.dueDate {
                    Text("Due \(DateFormatter.sbDate.string(from: d))")
                        .font(.system(size: 12)).foregroundColor(.sbTextInactive)
                }
            }
            Spacer()
            SBBadge(text: task.priority.rawValue, color: Color(hex: task.priority.colorHex))
        }
        .padding(12)
        .sbCard(0)
    }
}
