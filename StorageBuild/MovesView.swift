import SwiftUI

struct MovesView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var searchText = ""
    @State private var showClearAlert = false

    var filteredMoves: [StorageMove] {
        var result = vm.moves.sorted { $0.date > $1.date }
        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.itemName.lowercased().contains(q) ||
                $0.fromLocation.lowercased().contains(q) ||
                $0.toLocation.lowercased().contains(q)
            }
        }
        return result
    }

    var groupedMoves: [(String, [StorageMove])] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: filteredMoves) { move -> String in
            if cal.isDateInToday(move.date) { return "Today" }
            if cal.isDateInYesterday(move.date) { return "Yesterday" }
            return DateFormatter.sbDate.string(from: move.date)
        }
        let order = ["Today", "Yesterday"]
        let sortedKeys = grouped.keys.sorted { a, b in
            let ai = order.firstIndex(of: a) ?? Int.max
            let bi = order.firstIndex(of: b) ?? Int.max
            if ai != Int.max || bi != Int.max { return ai < bi }
            let dfmt = DateFormatter.sbDate
            let ad = dfmt.date(from: a) ?? Date.distantPast
            let bd = dfmt.date(from: b) ?? Date.distantPast
            return ad > bd
        }
        return sortedKeys.compactMap { k in grouped[k].map { (k, $0) } }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundColor(.sbTextInactive)
                TextField("Search moves...", text: $searchText).font(.system(size: 15))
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

            // Stats
            HStack(spacing: 12) {
                moveStat(value: "\(vm.moves.count)", label: "Total Moves", color: .sbPrimary)
                moveStat(value: "\(vm.moves.filter { Calendar.current.isDateInToday($0.date) }.count)",
                         label: "Today",  color: .sbOrange)
                moveStat(value: "\(Set(vm.moves.map { $0.itemId }).count)", label: "Items Moved", color: .sbSuccess)
            }
            .padding(.horizontal, 16).padding(.vertical, 8)

            if filteredMoves.isEmpty {
                SBEmptyState(
                    icon: "arrow.triangle.2.circlepath",
                    title: "No Moves Recorded",
                    subtitle: searchText.isEmpty
                        ? "Move items between boxes or rooms to see history here"
                        : "No moves match your search"
                )
                .frame(maxHeight: .infinity)
            } else {
                List {
                    ForEach(groupedMoves, id: \.0) { group in
                        Section {
                            ForEach(group.1) { move in
                                MoveRow(move: move)
                                    .listRowBackground(Color.sbBg)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            }
                        } header: {
                            Text(group.0)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.sbTextInactive)
                                .textCase(.uppercase)
                                .padding(.horizontal, 4)
                        }
                    }
                }
                .listStyle(.plain)
                .background(Color.sbBg)
            }
        }
        .background(Color.sbBg.ignoresSafeArea())
        .navigationTitle("Move History")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showClearAlert = true } label: {
                    Image(systemName: "trash").foregroundColor(.sbError)
                }
            }
        }
        .alert("Clear Move History?", isPresented: $showClearAlert) {
            Button("Clear", role: .destructive) { vm.moves.removeAll(); vm.save() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This cannot be undone.")
        }
    }

    func moveStat(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 20, weight: .bold)).foregroundColor(color)
            Text(label).font(.system(size: 11)).foregroundColor(.sbTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.06))
        .cornerRadius(10)
    }
}

struct MoveRow: View {
    var move: StorageMove

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.sbPrimary.opacity(0.1))
                    .frame(width: 40, height: 40)
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.sbPrimary)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(move.itemName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.sbTextPrimary)
                HStack(spacing: 6) {
                    Text(move.fromLocation)
                        .font(.system(size: 12)).foregroundColor(.sbTextSecondary)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10)).foregroundColor(.sbTextInactive)
                    Text(move.toLocation)
                        .font(.system(size: 12)).foregroundColor(.sbPrimary)
                }
                if !move.notes.isEmpty {
                    Text(move.notes).font(.system(size: 11)).foregroundColor(.sbTextInactive).lineLimit(1)
                }
            }
            Spacer()
            Text(DateFormatter.sbDateTime.string(from: move.date))
                .font(.system(size: 10))
                .foregroundColor(.sbTextInactive)
                .multilineTextAlignment(.trailing)
        }
        .padding(12).sbCard(0)
    }
}
