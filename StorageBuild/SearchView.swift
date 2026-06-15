import SwiftUI

struct SearchView: View {
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var query      = ""
    @State private var filterType = "All"
    @State private var selectedItem: StorageItem?
    @State private var appeared   = false

    let types = ["All", "Items", "Boxes", "Rooms"]

    var itemResults: [StorageItem] {
        guard !query.isEmpty else { return [] }
        return vm.searchItems(query)
    }

    var boxResults: [StorageBox] {
        guard !query.isEmpty else { return [] }
        let q = query.lowercased()
        return vm.boxes.filter {
            $0.name.lowercased().contains(q) || $0.label.lowercased().contains(q)
        }
    }

    var roomResults: [StorageRoom] {
        guard !query.isEmpty else { return [] }
        let q = query.lowercased()
        return vm.rooms.filter { $0.name.lowercased().contains(q) }
    }

    var totalCount: Int {
        switch filterType {
        case "Items": return itemResults.count
        case "Boxes": return boxResults.count
        case "Rooms": return roomResults.count
        default:      return itemResults.count + boxResults.count + roomResults.count
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(query.isEmpty ? .sbTextInactive : .sbPrimary)
                    TextField("Search items, boxes, rooms...", text: $query)
                        .font(.system(size: 16))
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Image(systemName: "xmark.circle.fill").foregroundColor(.sbTextInactive)
                        }
                    }
                }
                .padding(14)
                .background(Color.sbCard)
                .cornerRadius(14)
                .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 8)

                // Filter tabs
                HStack(spacing: 0) {
                    ForEach(types, id: \.self) { t in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { filterType = t }
                        } label: {
                            Text(t)
                                .font(.system(size: 14, weight: filterType == t ? .semibold : .regular))
                                .foregroundColor(filterType == t ? .sbPrimary : .sbTextSecondary)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                .overlay(
                    GeometryReader { geo in
                        let w = geo.size.width / CGFloat(types.count)
                        let idx = CGFloat(types.firstIndex(of: filterType) ?? 0)
                        Rectangle()
                            .fill(Color.sbPrimary)
                            .frame(width: w, height: 2)
                            .offset(x: idx * w)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: filterType)
                    }, alignment: .bottom
                )
                .padding(.horizontal, 16)

                Rectangle().fill(Color.sbDivider).frame(height: 0.5)

                // Results
                if query.isEmpty {
                    emptyQueryView
                } else if totalCount == 0 {
                    noResultsView
                } else {
                    resultsList
                }
            }
            .background(Color.sbBg.ignoresSafeArea())
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.sbPrimary)
                }
            }
            .sheet(item: $selectedItem) { it in NavigationView { ItemDetailView(item: it) } }
        }
    }

    var emptyQueryView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 56)).foregroundColor(.sbTextInactive)
            Text("Search your storage").font(.system(size: 18, weight: .semibold)).foregroundColor(.sbTextPrimary)
            Text("Find items, boxes, and rooms instantly")
                .font(.system(size: 14)).foregroundColor(.sbTextSecondary)

            VStack(alignment: .leading, spacing: 8) {
                Text("Try searching for:").font(.system(size: 13, weight: .semibold)).foregroundColor(.sbTextSecondary)
                ForEach(["Sofa", "Living Room", "Box #1", "Electronics", "Documents"], id: \.self) { tip in
                    Button { query = tip } label: {
                        HStack {
                            Image(systemName: "magnifyingglass").font(.system(size: 12)).foregroundColor(.sbTextInactive)
                            Text(tip).font(.system(size: 14)).foregroundColor(.sbPrimary)
                        }
                    }
                }
            }
            .padding(16).sbCard()
            .padding(.horizontal, 32)
            Spacer()
        }
    }

    var noResultsView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "magnifyingglass.circle").font(.system(size: 52)).foregroundColor(.sbTextInactive)
            Text("No results for \"\(query)\"")
                .font(.system(size: 17, weight: .semibold)).foregroundColor(.sbTextPrimary)
            Text("Try a different keyword or check spelling")
                .font(.system(size: 14)).foregroundColor(.sbTextSecondary)
            Spacer()
        }
    }

    var resultsList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("\(totalCount) result\(totalCount == 1 ? "" : "s") for \"\(query)\"")
                    .font(.system(size: 13)).foregroundColor(.sbTextInactive)
                    .padding(.horizontal, 4)

                // Items
                if (filterType == "All" || filterType == "Items") && !itemResults.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SBSectionHeader(title: "Items (\(itemResults.count))")
                        ForEach(itemResults) { item in
                            ItemRow(item: item, locationName: vm.locationName(for: item))
                                .onTapGesture { selectedItem = item }
                        }
                    }
                }

                // Boxes
                if (filterType == "All" || filterType == "Boxes") && !boxResults.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SBSectionHeader(title: "Boxes (\(boxResults.count))")
                        ForEach(boxResults) { box in
                            BoxListRow(box: box, itemCount: vm.itemCount(forBox: box.id),
                                       roomName: vm.roomName(for: box.roomId))
                        }
                    }
                }

                // Rooms
                if (filterType == "All" || filterType == "Rooms") && !roomResults.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SBSectionHeader(title: "Rooms (\(roomResults.count))")
                        ForEach(roomResults) { room in
                            RoomCard(room: room, boxCount: vm.boxCount(forRoom: room.id),
                                     recordCount: vm.items(inRoom: room.id).count)
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}
