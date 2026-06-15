import SwiftUI

struct ReportsView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var appeared = false
    @State private var showShareSheet = false
    @State private var shareText = ""

    var report: AppViewModel.ReportData {
        vm.reportData(for: vm.currentProject?.id)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Summary cards
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    SBStatCard(title: "Total Items",  value: "\(report.totalItems)",
                               icon: "archivebox.fill", color: .sbPrimary)
                    SBStatCard(title: "Total Boxes",  value: "\(report.totalBoxes)",
                               icon: "cube.box.fill",   color: .sbOrange)
                    SBStatCard(title: "Zones",        value: "\(report.totalRooms)",
                               icon: "square.grid.2x2.fill", color: .sbSuccess)
                    SBStatCard(title: "Tasks Done",   value: "\(report.completedTasks)/\(report.completedTasks + report.pendingTasks)",
                               icon: "checklist",      color: Color(hex: "A855F7"))
                }
                .padding(.horizontal, 16)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.05), value: appeared)

                // Total value
                if report.totalValue > 0 {
                    HStack {
                        Image(systemName: "banknote.fill").foregroundColor(.sbSuccess).font(.system(size: 20))
                        Text("Total Item Value")
                            .font(.system(size: 15, weight: .semibold)).foregroundColor(.sbTextPrimary)
                        Spacer()
                        Text("$\(String(format: "%.2f", report.totalValue))")
                            .font(.system(size: 18, weight: .bold)).foregroundColor(.sbSuccess)
                    }
                    .sbCard()
                    .padding(.horizontal, 16)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: appeared)
                }

                // Items by Category Chart
                if !report.itemsByCategory.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        SBSectionHeader(title: "Items by Category")
                        let total = report.itemsByCategory.reduce(0) { $0 + $1.1 }
                        let chartColors = ["3B82F6", "F97316", "22C55E", "A855F7", "EC4899", "F59E0B", "14B8A6", "EF4444", "94A3B8"]
                        ForEach(Array(report.itemsByCategory.prefix(8).enumerated()), id: \.offset) { idx, entry in
                            let progress = total > 0 ? Double(entry.1) / Double(total) : 0
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(entry.0)
                                        .font(.system(size: 13, weight: .medium)).foregroundColor(.sbTextPrimary)
                                    Spacer()
                                    Text("\(entry.1)")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(Color(hex: chartColors[idx % chartColors.count]))
                                    Text("(\(Int(progress * 100))%)")
                                        .font(.system(size: 11)).foregroundColor(.sbTextInactive)
                                }
                                SBProgressBar(progress: appeared ? progress : 0,
                                              color: Color(hex: chartColors[idx % chartColors.count]))
                                    .animation(.spring(response: 0.8, dampingFraction: 0.8)
                                        .delay(0.2 + Double(idx) * 0.08), value: appeared)
                            }
                        }
                    }
                    .sbCard()
                    .padding(.horizontal, 16)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.15), value: appeared)
                }

                // Room Progress
                if !report.roomProgress.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        SBSectionHeader(title: "Status by Room")
                        ForEach(Array(report.roomProgress.enumerated()), id: \.offset) { idx, entry in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(entry.0)
                                        .font(.system(size: 13, weight: .medium)).foregroundColor(.sbTextPrimary)
                                    Spacer()
                                    Text("\(Int(entry.1 * 100))%")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(progressColor(entry.1))
                                }
                                SBProgressBar(progress: appeared ? entry.1 : 0,
                                              color: progressColor(entry.1))
                                    .animation(.spring(response: 0.8, dampingFraction: 0.8)
                                        .delay(0.3 + Double(idx) * 0.1), value: appeared)
                            }
                        }
                    }
                    .sbCard()
                    .padding(.horizontal, 16)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: appeared)
                }

                // Task Progress
                if report.completedTasks + report.pendingTasks > 0 {
                    VStack(alignment: .leading, spacing: 16) {
                        SBSectionHeader(title: "Task Progress")
                        let total = report.completedTasks + report.pendingTasks
                        let done  = Double(report.completedTasks) / Double(total)
                        VStack(spacing: 10) {
                            HStack {
                                Text("Completed").font(.system(size: 13)).foregroundColor(.sbTextSecondary)
                                Spacer()
                                Text("\(report.completedTasks) of \(total)")
                                    .font(.system(size: 13, weight: .semibold)).foregroundColor(.sbSuccess)
                            }
                            SBProgressBar(progress: appeared ? done : 0, color: .sbSuccess)
                                .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.4), value: appeared)
                        }
                        // Mini donut style
                        HStack(spacing: 16) {
                            donutSegment(value: report.completedTasks, label: "Done",    color: .sbSuccess)
                            donutSegment(value: report.pendingTasks,   label: "Pending", color: .sbOrange)
                            donutSegment(value: vm.overdueTasks.count, label: "Overdue", color: .sbError)
                        }
                    }
                    .sbCard()
                    .padding(.horizontal, 16)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.25), value: appeared)
                }

                // Actions
                HStack(spacing: 12) {
                    Button("Export PDF") { generateShareText() }
                        .buttonStyle(SBPrimaryButton())
                    Button("Share") { generateShareText() }
                        .buttonStyle(SBSecondaryButton())
                }
                .padding(.horizontal, 16)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.35), value: appeared)

                Spacer(minLength: 20)
            }
            .padding(.top, 16)
        }
        .background(Color.sbBg.ignoresSafeArea())
        .navigationTitle("Reports")
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(text: shareText)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) { appeared = true }
        }
        .onDisappear { appeared = false }
    }

    func progressColor(_ value: Double) -> Color {
        if value >= 0.75 { return .sbSuccess }
        if value >= 0.40 { return .sbPrimary }
        if value >= 0.20 { return .sbOrange }
        return .sbError
    }

    func donutSegment(value: Int, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle().stroke(color.opacity(0.15), lineWidth: 8).frame(width: 60, height: 60)
                Text("\(value)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(color)
            }
            Text(label).font(.system(size: 11)).foregroundColor(.sbTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func generateShareText() {
        let project = vm.currentProject?.name ?? "All Projects"
        var lines = ["StorageBuild Report — \(project)",
                     "Generated: \(DateFormatter.sbDate.string(from: Date()))",
                     "",
                     "SUMMARY",
                     "Items: \(report.totalItems)",
                     "Boxes: \(report.totalBoxes)",
                     "Rooms: \(report.totalRooms)",
                     "Tasks: \(report.completedTasks) done / \(report.pendingTasks) pending",
                     "Total Value: $\(String(format: "%.2f", report.totalValue))",
                     "",
                     "ITEMS BY CATEGORY"]
        for (cat, count) in report.itemsByCategory {
            lines.append("  \(cat): \(count)")
        }
        shareText = lines.joined(separator: "\n")
        showShareSheet = true
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var text: String
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
