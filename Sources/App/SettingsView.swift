import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: ScheduleStore
    @State private var showingResetConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Чётные и нечётные недели") {
                    DatePicker(
                        "Любая чётная неделя начинается с",
                        selection: $store.weekAnchor,
                        displayedComponents: .date
                    )
                    Text("Выберите понедельник, который считается чётной неделей. Пары с типом «Каждая неделя» от этого не зависят.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Как добавить виджет") {
                    Text("1. Выйдите на главный экран и удерживайте пустое место.\n2. Нажмите «+» или кнопку редактирования в левом верхнем углу.\n3. Найдите «Расписание» и добавьте виджет нужного размера.")
                        .font(.subheadline)
                }

                Section {
                    Button("Очистить всё расписание", role: .destructive) {
                        showingResetConfirmation = true
                    }
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
            .alert("Очистить расписание?", isPresented: $showingResetConfirmation) {
                Button("Очистить", role: .destructive) { store.reset() }
                Button("Отмена", role: .cancel) {}
            }
        }
    }
}

#Preview {
    SettingsView(store: ScheduleStore())
}
