import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var vm: AppViewModel
    @Environment(\.presentationMode) var presentationMode

    @State private var showResetAlert   = false
    @State private var showBackupAlert  = false
    @State private var showShareSheet   = false
    @State private var exportData       = ""
    @State private var savedToast       = false
    @State private var notifStatus      = ""

    let currencies = ["USD", "EUR", "GBP", "RUB", "AED", "CNY"]
    let unitOptions = ["Metric", "Imperial"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                // Appearance
                VStack(spacing: 0) {
                    settingsSectionHeader("Appearance")
                    VStack(spacing: 0) {
                        settingsRow {
                            HStack {
                                settingsIcon("paintpalette.fill", color: .sbPrimary)
                                Text("Theme").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                Spacer()
                                Picker("", selection: $settings.themeRaw) {
                                    Text("System").tag("system")
                                    Text("Light").tag("light")
                                    Text("Dark").tag("dark")
                                }
                                .pickerStyle(.segmented)
                                .frame(width: 180)
                            }
                        }
                    }
                }
                .sbCard(0).cornerRadius(16)

                // Units & Currency
                VStack(spacing: 0) {
                    settingsSectionHeader("Measurements")
                    VStack(spacing: 0) {
                        settingsRow {
                            HStack {
                                settingsIcon("ruler.fill", color: .sbOrange)
                                Text("Units").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                Spacer()
                                Picker("", selection: $settings.units) {
                                    ForEach(unitOptions, id: \.self) { Text($0) }
                                }
                                .pickerStyle(.segmented)
                                .frame(width: 150)
                            }
                        }
                        divider()
                        settingsRow {
                            HStack {
                                settingsIcon("dollarsign.circle.fill", color: .sbSuccess)
                                Text("Currency").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                Spacer()
                                Picker("", selection: $settings.currency) {
                                    ForEach(currencies, id: \.self) { Text($0) }
                                }
                                .pickerStyle(.menu)
                                .foregroundColor(.sbPrimary)
                            }
                        }
                    }
                }
                .sbCard(0).cornerRadius(16)

                // Notifications
                VStack(spacing: 0) {
                    settingsSectionHeader("Notifications")
                    VStack(spacing: 0) {
                        settingsRow {
                            HStack {
                                settingsIcon("bell.fill", color: Color(hex: "A855F7"))
                                Text("Enable Notifications").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                Spacer()
                                Toggle("", isOn: $settings.notificationsEnabled)
                                    .tint(.sbPrimary)
                                    .onChange(of: settings.notificationsEnabled) { val in
                                        if val {
                                            UNUserNotificationCenter.current().requestAuthorization(
                                                options: [.alert, .badge, .sound]) { granted, _ in
                                                DispatchQueue.main.async {
                                                    if !granted {
                                                        settings.notificationsEnabled = false
                                                        notifStatus = "Permission denied. Go to Settings app."
                                                    } else {
                                                        notifStatus = "Notifications enabled."
                                                        vm.scheduleNotifications(settings: settings)
                                                    }
                                                }
                                            }
                                        } else {
                                            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
                                            notifStatus = "Notifications disabled."
                                        }
                                    }
                            }
                        }
                        if settings.notificationsEnabled {
                            divider()
                            settingsRow {
                                HStack {
                                    settingsIcon("calendar.badge.clock", color: .sbOrange)
                                    Text("Weekly Reminder").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                    Spacer()
                                    Toggle("", isOn: $settings.weeklyReminder)
                                        .tint(.sbPrimary)
                                        .onChange(of: settings.weeklyReminder) { _ in
                                            vm.scheduleNotifications(settings: settings)
                                        }
                                }
                            }
                            divider()
                            settingsRow {
                                HStack {
                                    settingsIcon("exclamationmark.circle.fill", color: .sbError)
                                    Text("Deadline Alerts").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                    Spacer()
                                    Toggle("", isOn: $settings.deadlineAlert)
                                        .tint(.sbPrimary)
                                        .onChange(of: settings.deadlineAlert) { _ in
                                            vm.scheduleNotifications(settings: settings)
                                        }
                                }
                            }
                        }
                        if !notifStatus.isEmpty {
                            Text(notifStatus)
                                .font(.system(size: 12)).foregroundColor(.sbTextInactive)
                                .padding(.horizontal, 16).padding(.bottom, 8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .sbCard(0).cornerRadius(16)

                // Data
                VStack(spacing: 0) {
                    settingsSectionHeader("Data")
                    VStack(spacing: 0) {
                        settingsRow {
                            Button {
                                exportJSON()
                            } label: {
                                HStack {
                                    settingsIcon("square.and.arrow.up.fill", color: .sbPrimary)
                                    Text("Export Data").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundColor(.sbTextInactive).font(.system(size: 13))
                                }
                            }
                        }
                        divider()
                        settingsRow {
                            Button { showBackupAlert = true } label: {
                                HStack {
                                    settingsIcon("arrow.clockwise.icloud.fill", color: .sbSuccess)
                                    Text("Backup").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundColor(.sbTextInactive).font(.system(size: 13))
                                }
                            }
                        }
                        divider()
                        settingsRow {
                            Button { showResetAlert = true } label: {
                                HStack {
                                    settingsIcon("trash.fill", color: .sbError)
                                    Text("Reset All Data").font(.system(size: 15)).foregroundColor(.sbError)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundColor(.sbTextInactive).font(.system(size: 13))
                                }
                            }
                        }
                    }
                }
                .sbCard(0).cornerRadius(16)

                // About
                VStack(spacing: 0) {
                    settingsSectionHeader("About")
                    VStack(spacing: 0) {
                        settingsRow {
                            HStack {
                                settingsIcon("info.circle.fill", color: .sbPrimary)
                                Text("Version").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                Spacer()
                                Text("1.0.0").font(.system(size: 14)).foregroundColor(.sbTextSecondary)
                            }
                        }
                        divider()
                        settingsRow {
                            HStack {
                                settingsIcon("map.fill", color: .sbOrange)
                                Text("App").font(.system(size: 15)).foregroundColor(.sbTextPrimary)
                                Spacer()
                                Text("StorageBuild").font(.system(size: 14)).foregroundColor(.sbTextSecondary)
                            }
                        }
                    }
                }
                .sbCard(0).cornerRadius(16)

                // Save button with confirmation
                Button("Save Settings") { saveSettings() }
                    .buttonStyle(SBPrimaryButton())
                    .padding(.horizontal, 0)

                if savedToast {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.sbSuccess)
                        Text("Settings saved").font(.system(size: 14)).foregroundColor(.sbSuccess)
                    }
                    .transition(.opacity)
                }

                Spacer(minLength: 20)
            }
            .padding(16)
        }
        .background(Color.sbBg.ignoresSafeArea())
        .navigationTitle("Settings")
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Done") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.sbPrimary)
            }
        }
        .alert("Reset All Data?", isPresented: $showResetAlert) {
            Button("Reset", role: .destructive) { resetAllData() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("All projects, rooms, boxes, items, tasks and moves will be permanently deleted.")
        }
        .alert("Backup", isPresented: $showBackupAlert) {
            Button("OK") {}
        } message: {
            Text("Your data is automatically saved to device storage. Export Data to create a file backup.")
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(text: exportData)
        }
    }

    // MARK: - Helpers
    @ViewBuilder
    func settingsSectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(.sbTextInactive)
            .tracking(0.8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 4)
    }

    @ViewBuilder
    func settingsRow<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(.horizontal, 16).padding(.vertical, 12)
    }

    @ViewBuilder
    func settingsIcon(_ name: String, color: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(color)
                .frame(width: 28, height: 28)
            Image(systemName: name)
                .font(.system(size: 14))
                .foregroundColor(.white)
        }
        .padding(.trailing, 4)
    }

    @ViewBuilder
    func divider() -> some View {
        Rectangle().fill(Color.sbDivider).frame(height: 0.5).padding(.leading, 48)
    }

    private func saveSettings() {
        vm.scheduleNotifications(settings: settings)
        withAnimation { savedToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { savedToast = false }
        }
    }

    private func resetAllData() {
        vm.projects.removeAll(); vm.rooms.removeAll()
        vm.boxes.removeAll(); vm.items.removeAll()
        vm.tasks.removeAll(); vm.moves.removeAll()
        vm.currentProjectId = nil
        vm.save()
        settings.hasCompletedOnboarding = false
    }

    private func exportJSON() {
        let enc = JSONEncoder(); enc.dateEncodingStrategy = .iso8601; enc.outputFormatting = .prettyPrinted
        var parts: [String] = []
        if let d = try? enc.encode(vm.projects), let s = String(data: d, encoding: .utf8) {
            parts.append("=== PROJECTS ===\n\(s)")
        }
        if let d = try? enc.encode(vm.items), let s = String(data: d, encoding: .utf8) {
            parts.append("=== ITEMS ===\n\(s)")
        }
        if let d = try? enc.encode(vm.boxes), let s = String(data: d, encoding: .utf8) {
            parts.append("=== BOXES ===\n\(s)")
        }
        exportData = parts.joined(separator: "\n\n")
        showShareSheet = true
    }
}
