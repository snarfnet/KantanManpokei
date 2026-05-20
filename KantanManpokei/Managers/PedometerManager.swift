import Foundation
import CoreMotion
import Combine

class PedometerManager: ObservableObject {
    @Published var todaySteps: Int = 0
    @Published var todayDistance: Double = 0 // meters
    @Published var todayCalories: Double = 0
    @Published var goalSteps: Int = 6000
    @Published var weekHistory: [StepRecord] = []
    @Published var isAvailable = true
    @Published var stepLength: Double = 0.6 // meters, adjustable

    private let pedometer = CMPedometer()
    private let calendar = Calendar.current

    init() {
        loadSettings()
        checkAvailability()
    }

    func checkAvailability() {
        isAvailable = CMPedometer.isStepCountingAvailable()
    }

    func startTracking() {
        loadTodayData()
        loadWeekHistory()
        startLiveUpdates()
    }

    // MARK: - Today
    private func loadTodayData() {
        let startOfDay = calendar.startOfDay(for: Date())

        pedometer.queryPedometerData(from: startOfDay, to: Date()) { [weak self] data, error in
            guard let self, let data else { return }
            DispatchQueue.main.async {
                self.todaySteps = data.numberOfSteps.intValue
                self.todayDistance = data.distance?.doubleValue ?? Double(self.todaySteps) * self.stepLength
                self.todayCalories = Double(self.todaySteps) * 0.04 // rough estimate
            }
        }
    }

    private func startLiveUpdates() {
        let startOfDay = calendar.startOfDay(for: Date())

        pedometer.startUpdates(from: startOfDay) { [weak self] data, error in
            guard let self, let data else { return }
            DispatchQueue.main.async {
                self.todaySteps = data.numberOfSteps.intValue
                self.todayDistance = data.distance?.doubleValue ?? Double(self.todaySteps) * self.stepLength
                self.todayCalories = Double(self.todaySteps) * 0.04
            }
        }
    }

    // MARK: - Week History
    func loadWeekHistory() {
        var records: [StepRecord] = []
        let group = DispatchGroup()

        for dayOffset in 1...7 {
            guard let dayStart = calendar.date(byAdding: .day, value: -dayOffset, to: calendar.startOfDay(for: Date())),
                  let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { continue }

            group.enter()
            pedometer.queryPedometerData(from: dayStart, to: dayEnd) { data, error in
                defer { group.leave() }
                let steps = data?.numberOfSteps.intValue ?? 0
                let dist = data?.distance?.doubleValue ?? Double(steps) * 0.6
                let cal = Double(steps) * 0.04
                records.append(StepRecord(date: dayStart, steps: steps, distance: dist, calories: cal))
            }
        }

        group.notify(queue: .main) { [weak self] in
            self?.weekHistory = records.sorted { $0.date < $1.date }
        }
    }

    // MARK: - Goal
    var goalProgress: Double {
        guard goalSteps > 0 else { return 0 }
        return min(Double(todaySteps) / Double(goalSteps), 1.0)
    }

    var isGoalReached: Bool {
        todaySteps >= goalSteps
    }

    // MARK: - Settings
    func saveSettings() {
        UserDefaults.standard.set(goalSteps, forKey: "goal_steps")
        UserDefaults.standard.set(stepLength, forKey: "step_length")
    }

    private func loadSettings() {
        let saved = UserDefaults.standard.integer(forKey: "goal_steps")
        goalSteps = saved > 0 ? saved : 6000
        let len = UserDefaults.standard.double(forKey: "step_length")
        stepLength = len > 0 ? len : 0.6
    }

    func stop() {
        pedometer.stopUpdates()
    }
}
