import SwiftUI

struct LessonEditView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Lesson
    @ObservedObject var store: ScheduleStore

    let isNew: Bool
    let onDismiss: () -> Void

    private static let dayNames = [
        "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"
    ]

    init(lesson: Lesson, store: ScheduleStore, onDismiss: @escaping () -> Void) {
        _draft = State(initialValue: lesson)
        self.store = store
        self.isNew = !store.lessons.contains { $0.id == lesson.id }
        self.onDismiss = onDismiss
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Занятие") {
                    TextField("Предмет", text: $draft.title)
                    TextField("Аудитория", text: $draft.room)
                    TextField("Преподаватель (необязательно)", text: $draft.teacher)
                    ColorPicker("Цвет", selection: colorBinding)
                }

                Section("Когда") {
                    Picker("День недели", selection: $draft.weekday) {
                        ForEach(1...7, id: \.self) { day in
                            Text(Self.dayNames[day - 1]).tag(day)
                        }
                    }

                    DatePicker("Начало", selection: startTimeBinding, displayedComponents: .hourAndMinute)

                    Stepper("Длительность: \(draft.durationMinutes) мин", value: $draft.durationMinutes, in: 15...240, step: 15)

                    Picker("Недели", selection: $draft.weekType) {
                        ForEach(WeekType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                }

                if !isNew {
                    Section {
                        Button("Удалить занятие", role: .destructive) {
                            store.remove(draft)
                            finish()
                        }
                    }
                }
            }
            .navigationTitle(isNew ? "Новое занятие" : "Редактирование")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { finish() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { save() }
                }
            }
        }
    }

    private var colorBinding: Binding<Color> {
        Binding(
            get: { Color(hex: draft.colorHex) },
            set: { draft.colorHex = $0.hexString }
        )
    }

    private var startTimeBinding: Binding<Date> {
        Binding(
            get: {
                var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                components.hour = draft.startHour
                components.minute = draft.startMinute
                components.second = 0
                return Calendar.current.date(from: components) ?? Date()
            },
            set: { newDate in
                let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                draft.startHour = components.hour ?? 9
                draft.startMinute = components.minute ?? 0
            }
        )
    }

    private func save() {
        var cleaned = draft
        let trimmedTitle = cleaned.title.trimmingCharacters(in: .whitespacesAndNewlines)
        cleaned.title = trimmedTitle.isEmpty ? "Предмет" : trimmedTitle
        cleaned.room = cleaned.room.trimmingCharacters(in: .whitespacesAndNewlines)
        cleaned.teacher = cleaned.teacher.trimmingCharacters(in: .whitespacesAndNewlines)

        if isNew {
            store.add(cleaned)
        } else {
            store.update(cleaned)
        }
        finish()
    }

    private func finish() {
        dismiss()
        onDismiss()
    }
}

#Preview {
    LessonEditView(lesson: Lesson(), store: ScheduleStore(), onDismiss: {})
}
