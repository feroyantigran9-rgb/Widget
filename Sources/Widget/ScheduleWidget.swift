import WidgetKit
import SwiftUI

struct ScheduleWidget: Widget {
    let kind = "ScheduleWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ScheduleProvider()) { entry in
            ScheduleWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Расписание")
        .description("Ближайшие пары из приложения «Расписание».")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct ScheduleProvider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        let demo = Lesson(title: "Математика", room: "А-101", weekday: 1, startHour: 9, startMinute: 0)
        let start = Calendar.current.nextDate(
            after: Date(),
            matching: DateComponents(hour: 9, minute: 0),
            matchingPolicy: .nextTime
        ) ?? Date()
        return ScheduleEntry(
            date: Date(),
            occurrences: [LessonOccurrence(lesson: demo, start: start, end: start.addingTimeInterval(90 * 60))]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        completion(makeEntry(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let now = Date()
        let lessons = ScheduleRepository.loadLessons()
        let anchor = ScheduleRepository.loadAnchor()
        let all = ScheduleCalculator.occurrences(from: lessons, anchor: anchor, from: now, days: 14)

        guard !all.isEmpty else {
            let entry = ScheduleEntry(date: now, occurrences: [])
            completion(Timeline(entries: [entry], policy: .after(now.addingTimeInterval(3600))))
            return
        }

        // Границы времени: начало и конец каждой пары. На каждой границе
        // виджет пересчитывает, какая пара «сейчас», а какая следующая.
        var boundaries: [Date] = [now]
        for occurrence in all {
            if occurrence.start > now { boundaries.append(occurrence.start) }
            if occurrence.end > now { boundaries.append(occurrence.end) }
        }

        let entries = Array(Set(boundaries)).sorted().map { date in
            ScheduleEntry(
                date: date,
                occurrences: all.filter { $0.end > date }
            )
        }

        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func makeEntry(at date: Date) -> ScheduleEntry {
        ScheduleEntry(
            date: date,
            occurrences: ScheduleCalculator.occurrences(
                from: ScheduleRepository.loadLessons(),
                anchor: ScheduleRepository.loadAnchor(),
                from: date,
                days: 14
            )
        )
    }
}
