import Foundation

struct StepRecord: Identifiable {
    let id = UUID()
    let date: Date
    let steps: Int
    let distance: Double // meters
    let calories: Double

    var dateLabel: String {
        let f = DateFormatter()
        f.dateFormat = "M/d"
        return f.string(from: date)
    }

    var weekdayLabel: String {
        let f = DateFormatter()
        f.locale = Locale.current
        f.dateFormat = "E"
        return f.string(from: date)
    }
}
