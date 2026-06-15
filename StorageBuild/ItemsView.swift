import SwiftUI

struct ItemsView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showAdd       = false
    @State private var selectedItem: StorageItem?
    @State private var deleteTarget: StorageItem?
    @State private var showDeleteAlert = false
    @State private var filterCategory: ItemCategory? = nil
    @State private var filterStatus: ItemStatus? = nil
    @State private var searchText   = ""
    @State private var sortBy       = "name"

    var projectId: UUID? { vm.currentProject?.id }

    var allItems: [StorageItem] {
        projectId.map { vm.items(for: $0) } ?? vm.items
    }

    var filteredItems: [StorageItem] {
        var result = allItems
        if let cat = filterCategory { result = result.filter { $0.category == cat } }
        if let st  = filterStatus   { result = result.filter { $0.status == st } }
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.notes.localizedCaseInsensitiveContains(searchText) ||
                $0.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        switch sortBy {
        case "category": return result.sorted { $0.category.rawValue < $1.category.rawValue }
        case "value":    return result.sorted { $0.value > $1.value }
        default:         return result.sorted { $0.name < $1.name }
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                searchBar
                categoryFilterBar
                sortBar

                if filteredItems.isEmpty {
                    SBEmptyState(icon: "archivebox", title: "No Items",
                                 subtitle: "Add items to track everything during your renovation",
                                 buttonTitle: "Add Item") { showAdd = true }
                        .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredItems) { item in
                            ItemRow(item: item, locationName: vm.locationName(for: item))
                            .contentShape(Rectangle())
                            .onTapGesture { selectedItem = item }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    deleteTarget = item; showDeleteAlert = true
                                } label: { Label("Delete", systemImage: "trash") }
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
            .navigationTitle("Items (\(allItems.count))")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill").foregroundColor(.sbPrimary)
                    }
                }
            }
            .sheet(isPresented: $showAdd)      { NavigationView { AddItemView() } }
            .sheet(item: $selectedItem)        { it in NavigationView { ItemDetailView(item: it) } }
            .alert("Delete Item?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) { if let it = deleteTarget { vm.deleteItem(it) } }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundColor(.sbTextInactive)
            TextField("Search items...", text: $searchText).font(.system(size: 15))
            if !searchText.isEmpty {
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.sbTextInactive)
                }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(Color.sbCard)
        .cornerRadius(12)
        .padding(.horizontal, 16).padding(.vertical, 8)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 1)
    }

    var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: filterCategory == nil) { filterCategory = nil }
                ForEach(ItemCategory.allCases, id: \.self) { cat in
                    FilterChip(title: cat.rawValue, isSelected: filterCategory == cat) {
                        filterCategory = filterCategory == cat ? nil : cat
                    }
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 4)
        }
    }

    var sortBar: some View {
        HStack {
            Text("\(filteredItems.count) items")
                .font(.system(size: 12)).foregroundColor(.sbTextInactive)
            Spacer()
            Menu {
                Button("Name A→Z")     { sortBy = "name" }
                Button("Category")     { sortBy = "category" }
                Button("Value High→Low") { sortBy = "value" }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.arrow.down")
                    Text("Sort")
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.sbPrimary)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 6)
    }
}

// MARK: - Item Row
struct ItemRow: View {
    var item: StorageItem
    var locationName: String

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: item.status.colorHex).opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: item.category.icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color(hex: item.status.colorHex))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name).font(.system(size: 15, weight: .semibold)).foregroundColor(.sbTextPrimary)
                HStack(spacing: 6) {
                    Text(item.category.rawValue).font(.system(size: 11)).foregroundColor(.sbTextSecondary)
                    Text("·").foregroundColor(.sbTextInactive).font(.system(size: 10))
                    Text(locationName).font(.system(size: 11)).foregroundColor(.sbTextSecondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                SBBadge(text: item.status.rawValue, color: Color(hex: item.status.colorHex))
                if item.value > 0 {
                    Text("$\(String(format: "%.0f", item.value))")
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(.sbTextSecondary)
                }
            }
        }
        .padding(12).sbCard(0)
    }
}

// MARK: - Compact Row (used in BoxDetailView)
struct ItemRowCompact: View {
    var item: StorageItem

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: item.category.icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: item.status.colorHex))
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name).font(.system(size: 14, weight: .semibold)).foregroundColor(.sbTextPrimary)
                Text(item.category.rawValue).font(.system(size: 11)).foregroundColor(.sbTextSecondary)
            }
            Spacer()
            SBBadge(text: item.status.rawValue, color: Color(hex: item.status.colorHex))
        }
        .padding(.vertical, 8)
        Rectangle().fill(Color.sbDivider).frame(height: 0.5)
    }
}
