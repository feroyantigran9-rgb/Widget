import Foundation

/// Тип недели, на которой читается пара.
enum WeekType: String, Codable, CaseIterable, Identifiable {
    case all = "Каждая неделя"
    case even = "Чётная неделя"
    case odd = "Нечётная неделя"

    var id: String { rawValue }
}

/// Одно занятие в расписании.
struct Lesson: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String = "Предмет"
    var room: String = ""
    var teacher: String = ""
    /// 1 = понедельник, ..., 7 = воскресенье
    var weekday: Int = 1
    var startHour: Int = 9
    var startMinute: Int = 0
    var durationMinutes: Int = 90
    var weekType: WeekType = .all
    /// HEX-цвет вида #RRGGBB
    var colorHex: String = "#3B82F6"

    var startTimeText: String {
        String(format: "%02d:%02d", startHour, startMinute)
    }

    var endTimeText: String {
        let total = startHour * 60 + startMinute + durationMinutes
        return String(format: "%02d:%02d", (total / 60) % 24, total % 60)
    }
}

/// Конкретное занятие с привязкой к дате (для виджета).
struct LessonOccurrence: Identifiable {
    let lesson: Lesson
    let start: Date
    let end: Date

    var id: String {
        "\(lesson.id.uuidString)-\(start.timeIntervalSince1970)"
    }
}

/// Расчёт ближайших занятий по расписанию.
enum ScheduleCalculator {
    /// `anchor` — дата начала любой чётной недели (выбирается в настройках).
    static func occurrences(
        from lessons: [Lesson],
        anchor: Date,
        from date: Date = Date(),
        days: Int = 14,
        calendar: Calendar = .current
    ) -> [LessonOccurrence] {
        guard lessons.isEmpty == false else { return [] }

        let startOfToday = calendar.startOfDay(for: date)
        let anchorWeekStart = calendar.dateInterval(of: .weekOfYear, for: anchor)?.start ?? anchor
        var result: [LessonOccurrence] = []

        for dayOffset in 0..<days {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: startOfToday) else { continue }

            let rawWeekday = calendar.component(.weekday, from: day) // 1 = воскресенье
            let mondayBasedWeekday = rawWeekday == 1 ? 7 : rawWeekday - 1

            let daysSinceAnchor = calendar.dateComponents([.day], from: anchorWeekStart, to: day).day ?? 0
            let weekIndex = Int(floor(Double(daysSinceAnchor) / 7.0))
            let isEvenWeek = weekIndex % 2 == 0

            for lesson in lessons where lesson.weekday == mondayBasedWeekday {
                switch lesson.weekType {
                case .all: break
                case .even where !isEvenWeek: continue
                case .odd where isEvenWeek: continue
                default: break
                }

                var components = calendar.dateComponents([.year, .month, .day], from: day)
                components.hour = lesson.startHour
                components.minute = lesson.startMinute
                components.second = 0

                guard let start = calendar.date(from: components),
                      let end = calendar.date(byAdding: .minute, value: lesson.durationMinutes, to: start),
                      end > date else { continue }

                result.append(LessonOccurrence(lesson: lesson, start: start, end: end))
            }
        }

        return result.sorted { $0.start < $1.start }
    }
}
