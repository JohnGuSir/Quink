import Foundation

struct Record: Identifiable, Equatable, Codable {
    let id: UUID
    var text: String
    var audioFilePath: String?
    var duration: TimeInterval
    var createdAt: Date
    var isFavorite: Bool
    var language: String?
    var outputMethod: String

    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var formattedDate: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(createdAt) {
            return "今天 " + Self.timeFormatter.string(from: createdAt)
        } else if calendar.isDateInYesterday(createdAt) {
            return "昨天 " + Self.timeFormatter.string(from: createdAt)
        } else if calendar.component(.year, from: createdAt) == calendar.component(.year, from: Date()) {
            return Self.monthDayTimeFormatter.string(from: createdAt)
        } else {
            return Self.fullDateFormatter.string(from: createdAt)
        }
    }

    var formattedTime: String {
        Self.timeFormatter.string(from: createdAt)
    }

    var dateSectionKey: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(createdAt) {
            return "今天"
        } else if calendar.isDateInYesterday(createdAt) {
            return "昨天"
        } else if calendar.component(.year, from: createdAt) == calendar.component(.year, from: Date()) {
            return Self.sectionDateFormatter.string(from: createdAt)
        } else {
            return Self.sectionFullDateFormatter.string(from: createdAt)
        }
    }

    var characterCount: Int {
        text.count
    }

    var hasAudioFile: Bool {
        guard let path = audioFilePath else { return false }
        return FileManager.default.fileExists(atPath: path)
    }

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let monthDayTimeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MM/dd HH:mm"
        return f
    }()

    private static let fullDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy/MM/dd"
        return f
    }()

    private static let sectionDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "M月d日"
        return f
    }()

    private static let sectionFullDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy年M月d日"
        return f
    }()
}

// MARK: - Statistics
struct AppStatistics {
    var totalDays: Int
    var totalCharacters: Int

    var formattedCharacters: String {
        if totalCharacters >= 100_000_000 {
            return String(format: "%.1f亿", Double(totalCharacters) / 100_000_000)
        } else if totalCharacters >= 10_000 {
            return String(format: "%.1f万", Double(totalCharacters) / 10_000)
        } else {
            return "\(totalCharacters)"
        }
    }
}
