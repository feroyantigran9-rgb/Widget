import Foundation
import WidgetKit

/// Хранилище, общее для приложения и виджета (через App Groups).
enum ScheduleRepository {
    private static let lessonsKey = "schedule.lessons.v1"
    private static let anchorKey = "schedule.weekAnchor.v1"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: AppConfig.appGroupID)
    }

    static func loadLessons() -> [Lesson] {
        guard let data = defaults?.data(forKey: lessonsKey) else { return [] }
        return (try? JSONDecoder().decode([Lesson].self, from: data)) ?? []
    }

    static func loadAnchor() -> Date {
        guard let timeInterval = defaults?.double(forKey: anchorKey), timeInterval > 0 else {
            return Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        }
        return Date(timeIntervalSince1970: timeInterval)
    }

    static func save(lessons: [Lesson], anchor: Date) {
        guard let defaults = defaults else { return }
        if let data = try? JSONEncoder().encode(lessons) {
            defaults.set(data, forKey: lessonsKey)
        }
        defaults.set(anchor.timeIntervalSince1970, forKey: anchorKey)
        WidgetCenter.shared.reloadAllTimelines()
    }
}

/// Наблюдаемая обёртка хранилища для SwiftUI-интерфейса.
final class ScheduleStore: ObservableObject {
    @Published var lessons: [Lesson] = ScheduleRepository.loadLessons() {
        didSet { persist() }
    }
    @Published var weekAnchor: Date = ScheduleRepository.loadAnchor() {
        didSet { persist() }
    }

    private var isLoading = true

    init() {
        isLoading = false
    }

    func add(_ lesson: Lesson) {
        lessons.append(lesson)
    }

    func update(_ lesson: Lesson) {
        guard let index = lessons.firstIndex(where: { $0.id == lesson.id }) else { return }
        lessons[index] = lesson
    }

    func remove(_ lesson: Lesson) {
        lessons.removeAll { $0.id == lesson.id }
    }

    func reset() {
        lessons = []
        weekAnchor = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
    }

    private func persist() {
        guard !isLoading else { return }
        ScheduleRepository.save(lessons: lessons, anchor: weekAnchor)
    }
}
