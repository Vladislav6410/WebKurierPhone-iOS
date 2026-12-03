import Foundation

enum PilotIncubator {
    enum Outcome: Equatable {
        case ready, excluded, needsReview
    }

    struct Request: Identifiable {
        let id: Int
        let status: String

        func outcome(alternateConfirmed: Bool) -> Outcome {
            switch status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
            case "готов":
                return .ready
            case "в ремонте":
                return .excluded
            case "готов к выдаче" where alternateConfirmed:
                return .ready
            default:
                return .needsReview
            }
        }
    }

    static let requests = [
        Request(id: 101, status: "готов"),
        Request(id: 104, status: "Готов к выдаче"),
        Request(id: 108, status: "в ремонте")
    ]
}
