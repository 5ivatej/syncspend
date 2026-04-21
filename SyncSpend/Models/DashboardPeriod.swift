import Foundation

enum DashboardPeriod: String, CaseIterable, Identifiable {
    case week = "7D"
    case month = "Month"
    case quarter = "3M"
    case year = "Year"

    var id: String { rawValue }

    func dateRange(relativeTo now: Date = .now, calendar: Calendar = .current) -> DateInterval {
        let start: Date
        switch self {
        case .week:
            start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) ?? now
        case .month:
            start = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        case .quarter:
            start = calendar.date(byAdding: .month, value: -2, to: calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now) ?? now
        case .year:
            start = calendar.date(from: calendar.dateComponents([.year], from: now)) ?? now
        }

        return DateInterval(start: start, end: now.addingTimeInterval(1))
    }
}
