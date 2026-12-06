import SwiftUI

private struct EditableLesson: Identifiable {
    let id = UUID()
    let lesson: Lesson
}

struct ContentView: View {
    @StateObject private var store = ScheduleStore()
    @State private var editing: EditableLesson?
    @State private var showingSettings = false

    private static let dayNames = [
        "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"
    ]

    var body: some View {
        NavigationStack {
            List {
                if store.lessons.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                        Text("Пока нет пар")
                            .font(.headline)
                        Text("Нажмите «+», чтобы добавить первое занятие. Затем долго нажмите на виджет на главном экране и выберите «Изменить» → «Расписание».")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(1...7, id: \.self) { day in
                        let items = store.lessons
                            .filter { $0.weekday == day }
                            .sorted { $0.startHour * 60 + $0.startMinute < $1.startHour * 60 + $1.startMinute }

                        if !items.isEmpty {
                            Section(Self.dayNames[day - 1]) {
                                ForEach(items) { lesson in
                                    Button {
                                        editing = EditableLesson(lesson: lesson)
                                    } label: {
                                        LessonRow(lesson: lesson)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Расписание")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Настроить") { showingSettings = true }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editing = EditableLesson(lesson: Lesson())
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $editing) { item in
                LessonEditView(
                    lesson: item.lesson,
                    store: store,
                    onDismiss: { editing = nil }
                )
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView(store: store)
            }
        }
    }
}

private struct LessonRow: View {
    let lesson: Lesson

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: lesson.colorHex))
                .frame(width: 5)

            VStack(alignment: .leading, spacing: 2) {
                Text(lesson.title)
                    .font(.headline)
                if lesson.room.isEmpty == false {
                    Text(lesson.room)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if lesson.weekType != .all {
                    Text(lesson.weekType.rawValue)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                Text(lesson.startTimeText)
                    .font(.subheadline.monospacedDigit())
                Text(lesson.endTimeText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
}
