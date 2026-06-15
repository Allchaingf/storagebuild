import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showAdd   = false
    @State private var editItem: StorageProject?
    @State private var deleteTarget: StorageProject?
    @State private var showDeleteAlert = false

    var body: some View {
        Group {
            if vm.projects.isEmpty {
                SBEmptyState(icon: "folder.badge.plus", title: "No Projects",
                             subtitle: "Create your first renovation project to get started",
                             buttonTitle: "Create Project") { showAdd = true }
            } else {
                List {
                    ForEach(vm.projects) { project in
                        ProjectCard(project: project,
                                    isActive: vm.currentProjectId == project.id)
                        .contentShape(Rectangle())
                        .onTapGesture { vm.currentProjectId = project.id; vm.save() }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                deleteTarget = project
                                showDeleteAlert = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            Button { editItem = project } label: {
                                Label("Edit", systemImage: "pencil")
                            }.tint(.sbPrimary)
                        }
                        .swipeActions(edge: .leading) {
                            if project.status == .active {
                                Button {
                                    var p = project; p.status = .completed; vm.updateProject(p)
                                } label: {
                                    Label("Done", systemImage: "checkmark")
                                }.tint(.sbSuccess)
                            }
                            Button {
                                var p = project; p.status = .archived; vm.updateProject(p)
                            } label: {
                                Label("Archive", systemImage: "archivebox")
                            }.tint(.sbTextSecondary)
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
        .navigationTitle("Projects")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAdd = true } label: {
                    Image(systemName: "plus.circle.fill").foregroundColor(.sbPrimary)
                }
            }
        }
        .sheet(isPresented: $showAdd)  { NavigationView { AddProjectView() } }
        .sheet(item: $editItem)        { p in NavigationView { AddProjectView(editing: p) } }
        .alert("Delete Project?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                if let p = deleteTarget { vm.deleteProject(p) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("All rooms, boxes, and items in this project will be deleted.")
        }
    }
}

struct ProjectCard: View {
    var project: StorageProject
    var isActive: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(isActive ? Color.sbPrimary : Color.sbBg3)
                    .frame(width: 44, height: 44)
                Image(systemName: "folder.fill")
                    .font(.system(size: 20))
                    .foregroundColor(isActive ? .white : .sbTextSecondary)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(project.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.sbTextPrimary)
                    if isActive {
                        Circle().fill(Color.sbSuccess).frame(width: 6, height: 6)
                    }
                }
                HStack(spacing: 8) {
                    Text(project.objectType).font(.system(size: 12)).foregroundColor(.sbTextSecondary)
                    Text("•").foregroundColor(.sbTextInactive).font(.system(size: 10))
                    Text(DateFormatter.sbDate.string(from: project.startDate))
                        .font(.system(size: 12)).foregroundColor(.sbTextSecondary)
                }
            }
            Spacer()
            SBBadge(text: project.status.rawValue, color: Color(hex: project.status.color))
        }
        .padding(14)
        .background(Color.sbCard)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isActive ? Color.sbPrimary.opacity(0.4) : Color.sbDivider, lineWidth: isActive ? 1.5 : 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
}
