import SwiftUI

struct PilotIncubatorView: View {
    private enum Output: String, CaseIterable {
        case prompt = "Промпт"
        case agent = "Карточка агента"
    }

    @State private var idea = ""
    @State private var output: Output = .prompt
    @State private var alternateConfirmed = false
    @State private var ranExample = false

    private var normalizedIdea: String {
        idea.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var material: String {
        switch output {
        case .prompt:
            return """
            Задача: \(normalizedIdea)
            Уточни, какие данные и правила нужны для задачи. Сформулируй ожидаемый результат и покажи основания для каждого решения. Если правило ещё не подтверждено, выдели спорные примеры и задай вопрос владельцу процесса.
            """
        case .agent:
            return """
            Цель: \(normalizedIdea)
            Источник: согласованный набор данных.
            Запуск: вручную по запросу пользователя.
            Действия: прочитать данные и подготовить отчёт.
            Результат: отчёт с причинами решений и отдельным списком спорных случаев.
            Уточнение: при неизвестном правиле обратиться к владельцу процесса.
            Приёмка: проверить обычный, исключаемый и спорный случаи.
            """
        }
    }

    private var exampleResults: [String] {
        PilotIncubator.requests.map { request in
            "№\(request.id) · \(request.status) — \(label(for: request.outcome(alternateConfirmed: alternateConfirmed)))"
        }
    }

    var body: some View {
        Form {
            Section("От идеи до проверенного агента") {
                Text("Промпт задаёт разовую инструкцию. Карточка агента описывает повторяемую задачу, её правила и результат.")
                TextField("Что Вы хотите получить?", text: $idea, axis: .vertical)
                    .lineLimit(2...5)
                Button("Заполнить пример про ноутбуки") {
                    idea = "Сформировать список ноутбуков, готовых к выдаче."
                }
                Picker("Результат", selection: $output) {
                    ForEach(Output.allCases, id: \.self) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                if !normalizedIdea.isEmpty {
                    Text(material)
                        .textSelection(.enabled)
                }
            }

            Section("Учебный прогон · ноутбуки") {
                Text("Сначала выполните прогон без подтверждения. Запишите результат для №104, затем подтвердите правило владельца сервиса и повторите.")
                Toggle("Статус «Готов к выдаче» подтверждён владельцем", isOn: $alternateConfirmed)
                    .onChange(of: alternateConfirmed) { _ in ranExample = false }
                Button("Прогнать три учебные заявки") { ranExample = true }
                if let url = URL(string: "https://vladislav6410.github.io/WebKurierSite/student-agent-demo.html") {
                    Link("Открыть демо на сайте", destination: url)
                }
                if ranExample {
                    ForEach(exampleResults, id: \.self) { result in
                        Text(result)
                    }
                }
            }

            Section {
                if !normalizedIdea.isEmpty {
                    ShareLink(item: exportText) {
                        Label("Экспортировать результат", systemImage: "square.and.arrow.up")
                    }
                }
            } footer: {
                Text("Для зачёта покажите, как изменился результат №104, и объясните, почему №101 и №108 сохранили свои результаты.")
            }
        }
        .navigationTitle("Инкубатор")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var exportText: String {
        let draft = "\(output.rawValue)\n\n\(material)"
        guard ranExample else { return draft }
        return ([draft, "\nУчебный прогон · ноутбуки"] + exampleResults).joined(separator: "\n")
    }

    private func label(for outcome: PilotIncubator.Outcome) -> String {
        switch outcome {
        case .ready: return "к выдаче"
        case .excluded: return "вне списка"
        case .needsReview: return "уточнить статус"
        }
    }
}
