import SwiftUI

struct ContentView: View {
    @EnvironmentObject var pm: PedometerManager
    @State private var showSettings = false

    var body: some View {
        ZStack {
            // Warm white background
            Color(red: 0.98, green: 0.97, blue: 0.95)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                header
                    .padding(.top, 8)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Goal ring + steps
                        goalRingView
                            .padding(.top, 20)

                        // Distance + Calories
                        statsRow

                        // Week chart
                        weekChartView

                        // Goal reached celebration
                        if pm.isGoalReached {
                            goalCelebration
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }

                // Ad banner
                BannerAdView(adUnitID: AdMobManager.shared.bannerAdUnitID)
                    .frame(height: 50)
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .onAppear {
            pm.startTracking()
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            Text(String(localized: "app_title"))
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.3, green: 0.3, blue: 0.35))

            Spacer()

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.gray)
                    .padding(8)
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Goal Ring
    private var goalRingView: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.gray.opacity(0.15), lineWidth: 20)
                .frame(width: 260, height: 260)

            // Progress ring
            Circle()
                .trim(from: 0, to: pm.goalProgress)
                .stroke(
                    pm.isGoalReached ? Color.orange : Color(red: 0.3, green: 0.75, blue: 0.45),
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )
                .frame(width: 260, height: 260)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1.0), value: pm.goalProgress)

            // Center text
            VStack(spacing: 4) {
                Text(String(localized: "label_steps"))
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.gray)

                Text("\(pm.todaySteps)")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
                    .contentTransition(.numericText())
                    .animation(.easeInOut, value: pm.todaySteps)

                Text(String(localized: "label_goal \(pm.goalSteps)"))
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.gray.opacity(0.7))
            }
        }
    }

    // MARK: - Stats Row
    private var statsRow: some View {
        HStack(spacing: 16) {
            statCard(
                icon: "figure.walk",
                value: String(format: "%.1f", pm.todayDistance / 1000),
                unit: "km",
                label: String(localized: "label_distance")
            )

            statCard(
                icon: "flame.fill",
                value: String(format: "%.0f", pm.todayCalories),
                unit: "kcal",
                label: String(localized: "label_calories")
            )
        }
    }

    private func statCard(icon: String, value: String, unit: String, label: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(red: 0.3, green: 0.75, blue: 0.45))

            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
                Text(unit)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.gray)
            }

            Text(label)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }

    // MARK: - Week Chart
    private var weekChartView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "label_week"))
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.3, green: 0.3, blue: 0.35))

            if pm.weekHistory.isEmpty {
                Text(String(localized: "label_no_data"))
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
            } else {
                HStack(alignment: .bottom, spacing: 8) {
                    let maxSteps = max(pm.weekHistory.map(\.steps).max() ?? 1, pm.goalSteps)

                    ForEach(pm.weekHistory) { record in
                        VStack(spacing: 4) {
                            Text("\(record.steps)")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(.gray)

                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    record.steps >= pm.goalSteps
                                        ? Color.orange
                                        : Color(red: 0.3, green: 0.75, blue: 0.45).opacity(0.7)
                                )
                                .frame(height: max(CGFloat(record.steps) / CGFloat(maxSteps) * 120, 4))

                            Text(record.weekdayLabel)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.gray)

                            Text(record.dateLabel)
                                .font(.system(size: 10, design: .rounded))
                                .foregroundColor(.gray.opacity(0.6))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 180)

                // Goal line label
                HStack {
                    Rectangle()
                        .fill(Color.orange.opacity(0.4))
                        .frame(height: 1)
                    Text(String(localized: "label_goal_line \(pm.goalSteps)"))
                        .font(.system(size: 10, design: .rounded))
                        .foregroundColor(.orange.opacity(0.6))
                        .fixedSize()
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }

    // MARK: - Celebration
    private var goalCelebration: some View {
        VStack(spacing: 8) {
            Text("🎉")
                .font(.system(size: 50))
            Text(String(localized: "goal_reached"))
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.orange)
            Text(String(localized: "goal_congrats"))
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.orange.opacity(0.08))
        .cornerRadius(16)
    }
}
