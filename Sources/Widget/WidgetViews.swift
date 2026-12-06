import SwiftUI
import WidgetKit

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let occurrences: [LessonOccurrence]
}

struct ScheduleWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ScheduleEntry

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                smallView
            case .systemMedium:
                mediumView
            default:
                largeView
            }
        }
        .widgetURL(URL(string: "schedulewidget://open"))
    }

    private var upcoming: [LessonOccurrence] {
        entry.occurrences.filter { $0.end > entry.date }
    }

    private var current: LessonOccurrence? {
        upcoming.first { $0.start <= entry.date && $0.end > entry.date }
    }

    private var next: LessonOccurrence? {
        upcoming.first { $0.start > entry.date }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Расписание", systemImage: "calendar")
                .font(.caption)
                .foregroundStyle(.secondary)

            if let shown = current ?? next {
                Text(shown.lesson.title)
                    .font(.headline)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                HStack(spacing: 4) {
                    Text(Self.time(shown.start))
                    Text("–")
                    Text(Self.time(shown.end))
                }
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)

                if shown.lesson.room.isEmpty == false {
                    Text(shown.lesson.room)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                if let following = upcoming.first(where: { $0.start > shown.start }) {
                    Text("Далее: \(following.lesson.title) в \(Self.time(following.start))")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                } else {
                    Text(current != nil ? "Сейчас идёт пара" : "Больше пар сегодня нет")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            } else {
                Spacer()
                Text("Ближайших пар нет")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var mediumView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label("Ближайшие пары", systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(entry.date, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Divider()

            if upcoming.isEmpty {
                Spacer()
                Text("Ближайших пар нет")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            } else {
                ForEach(Array(upcoming.prefix(3))) { occurrence in
                    OccurrenceRow(
                        occurrence: occurrence,
                        isNow: occurrence.id == current?.id
                    )
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Расписание", systemImage: "calendar")
                .font(.caption)
                .foregroundStyle(.secondary)

            if upcoming.isEmpty {
                Spacer()
                Text("Ближайших пар нет")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            } else {
                ForEach(Array(grouped.enumerated()), id: \.offset) { _, group in
                    Text(group.title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    ForEach(group.items) { occurrence in
                        OccurrenceRow(
                            occurrence: occurrence,
                            isNow: occurrence.id == current?.id
                        )
                    }
                }
            }
        }
    }

    private var grouped: [(title: String, items: [LessonOccurrence])] {
        var result: [(String, [LessonOccurrence])] = []
        for occurrence in Array(upcoming.prefix(12)) {
            let title = Self.dayTitle(occurrence.start)
            if let index = result.firstIndex(where: { $0.0 == title }) {
                result[index].1.append(occurrence)
            } else {
                result.append((title, [occurrence]))
            }
        }
        return result
    }

    private static func time(_ date: Date) -> String {
        date.formatted(.dateTime.hour().minute())
    }

    private static func dayTitle(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Сегодня" }
        if calendar.isDateInTomorrow(date) { return "Завтра" }
        return date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }
}

private struct OccurrenceRow: View {
    let occurrence: LessonOccurrence
    let isNow: Bool

    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(hex: occurrence.lesson.colorHex))
                .frame(width: 3)

            VStack(alignment: .leading, spacing: 1) {
                Text(occurrence.lesson.title)
                    .font(.subheadline.weight(isNow ? .bold : .semibold))
                    .lineLimit(1)
                if occurrence.lesson.room.isEmpty == false {
                    Text(occurrence.lesson.room)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 1) {
                Text(Self.time(occurrence.start))
                    .font(.caption.monospacedDigit())
                Text(Self.time(occurrence.end))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private static func time(_ date: Date) -> String {
        date.formatted(.dateTime.hour().minute())
    }
}
