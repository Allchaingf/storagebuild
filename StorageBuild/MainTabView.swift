import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var selected = 0

    let tabs: [(String, String)] = [
        ("Dashboard", "house.fill"),
        ("Map",       "map.fill"),
        ("Items",     "archivebox.fill"),
        ("Tasks",     "checklist"),
        ("More",      "ellipsis.circle.fill")
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selected {
                case 0: DashboardView()
                case 1: StorageMapView()
                case 2: ItemsView()
                case 3: TasksView()
                case 4: MoreMenuView()
                default: DashboardView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, 72)

            // Custom Tab Bar
            CustomTabBar(selected: $selected, tabs: tabs,
                         badge: badgeCount)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var badgeCount: Int {
        vm.overdueTasks.count
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selected: Int
    var tabs: [(String, String)]
    var badge: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { idx, tab in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        selected = idx
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: tab.1)
                                .font(.system(size: 22, weight: selected == idx ? .semibold : .regular))
                                .foregroundColor(selected == idx ? .sbPrimary : .sbTextInactive)
                                .scaleEffect(selected == idx ? 1.1 : 1.0)
                                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: selected)

                            // Badge for tasks tab
                            if idx == 3 && badge > 0 {
                                Text("\(min(badge, 9))")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 16, height: 16)
                                    .background(Color.sbError)
                                    .clipShape(Circle())
                                    .offset(x: 8, y: -4)
                            }
                        }
                        Text(tab.0)
                            .font(.system(size: 10, weight: selected == idx ? .semibold : .regular))
                            .foregroundColor(selected == idx ? .sbPrimary : .sbTextInactive)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 20)
        .background(
            Color.sbCard
                .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: -4)
        )
        .overlay(Rectangle().frame(height: 0.5).foregroundColor(Color.sbDivider), alignment: .top)
    }
}

// MARK: - More Menu
struct MoreMenuView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showProjects = false
    @State private var showRooms    = false
    @State private var showBoxes    = false
    @State private var showMoves    = false
    @State private var showReports  = false
    @State private var showSettings = false
    @State private var showSearch   = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 12) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        MoreMenuItem(icon: "folder.fill",       title: "Projects",    color: .sbPrimary)    { showProjects = true }
                        MoreMenuItem(icon: "square.grid.2x2",  title: "Rooms",       color: .sbOrange)     { showRooms    = true }
                        MoreMenuItem(icon: "cube.box.fill",    title: "Boxes",       color: Color(hex: "A855F7")) { showBoxes = true }
                        MoreMenuItem(icon: "arrow.triangle.2.circlepath", title: "Moves", color: Color(hex: "14B8A6")) { showMoves = true }
                        MoreMenuItem(icon: "chart.bar.fill",   title: "Reports",     color: Color(hex: "EC4899")) { showReports = true }
                        MoreMenuItem(icon: "magnifyingglass",  title: "Search",      color: Color(hex: "F59E0B")) { showSearch = true }
                    }

                    Button("Settings") { showSettings = true }
                        .buttonStyle(SBSecondaryButton())
                        .padding(.top, 4)
                }
                .padding(16)
            }
            .background(Color.sbBg.ignoresSafeArea())
            .navigationTitle("More")
            .sheet(isPresented: $showProjects) { NavigationView { ProjectsView() } }
            .sheet(isPresented: $showRooms)    { NavigationView { RoomsView() } }
            .sheet(isPresented: $showBoxes)    { NavigationView { BoxesView() } }
            .sheet(isPresented: $showMoves)    { NavigationView { MovesView() } }
            .sheet(isPresented: $showReports)  { NavigationView { ReportsView() } }
            .sheet(isPresented: $showSearch)   { SearchView() }
            .sheet(isPresented: $showSettings) { NavigationView { SettingsView() } }
        }
    }
}

struct MoreMenuItem: View {
    var icon: String
    var title: String
    var color: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(color)
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.sbTextPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(Color.sbCard)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
        }
    }
}
