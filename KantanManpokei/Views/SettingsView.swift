import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var pm: PedometerManager
    @Environment(\.dismiss) var dismiss
    @State private var goalText = ""

    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.98, green: 0.97, blue: 0.95).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Goal setting
                        settingSection(title: String(localized: "settings_goal"), icon: "target") {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(String(localized: "settings_goal_desc"))
                                    .font(.system(size: 14, design: .rounded))
                                    .foregroundColor(.gray)

                                HStack(spacing: 12) {
                                    ForEach([3000, 5000, 6000, 8000, 10000], id: \.self) { goal in
                                        Button {
                                            pm.goalSteps = goal
                                            pm.saveSettings()
                                            goalText = "\(goal)"
                                        } label: {
                                            Text("\(goal / 1000)k")
                                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                                .foregroundColor(pm.goalSteps == goal ? .white : .gray)
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 14)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .fill(pm.goalSteps == goal
                                                              ? Color(red: 0.3, green: 0.75, blue: 0.45)
                                                              : Color.gray.opacity(0.1))
                                                )
                                        }
                                    }
                                }
                            }
                        }

                        // Step length
                        settingSection(title: String(localized: "settings_stride"), icon: "ruler") {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(String(localized: "settings_stride_desc"))
                                    .font(.system(size: 14, design: .rounded))
                                    .foregroundColor(.gray)

                                HStack {
                                    Text(String(format: "%.0f cm", pm.stepLength * 100))
                                        .font(.system(size: 28, weight: .bold, design: .rounded))
                                        .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))

                                    Spacer()

                                    Stepper("", value: $pm.stepLength, in: 0.3...1.2, step: 0.05)
                                        .labelsHidden()
                                        .onChange(of: pm.stepLength) { _, _ in
                                            pm.saveSettings()
                                        }
                                }
                            }
                        }

                        // About
                        settingSection(title: String(localized: "settings_about"), icon: "info.circle") {
                            Text(String(localized: "settings_about_text"))
                                .font(.system(size: 13, design: .rounded))
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle(String(localized: "settings_title"))
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(String(localized: "settings_done")) {
                        dismiss()
                    }
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                }
            }
        }
    }

    private func settingSection<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.3, green: 0.75, blue: 0.45))
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.3, blue: 0.35))
            }

            VStack(alignment: .leading, spacing: 8) {
                content()
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        }
    }
}
