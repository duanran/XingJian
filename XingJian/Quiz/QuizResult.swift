import Foundation

struct QuizAnswer {
    var detail: Int?
    var behavior: Int?
}

struct QuizResult {
    enum Approach: Int {
        case direct, adaptive, deliberate
    }

    struct Finding: Identifiable {
        let id: String
        let description: String
        let evidence: String
        let approach: Approach?
    }

    private static let axisQuestions = [[0, 1], [2, 4]]

    let findings: [Finding]
    let sceneTitle: String
    let sceneEvidence: String
    let visualDetails: [String]

    init?(bank: QuizBank, answers: [QuizAnswer]) {
        guard answers.count == bank.questions.count else { return nil }
        let behavior = answers.compactMap(\.behavior)
        let details = answers.compactMap(\.detail)
        guard behavior.count == answers.count, details.count == answers.count,
              zip(bank.questions, behavior).allSatisfy({ $0.choices.indices.contains($1) }),
              zip(bank.questions, details).allSatisfy({ $0.details.indices.contains($1) }) else { return nil }
        let questions = bank.questions
        findings = bank.axes.indices.map { axisIndex in
            let indices = Self.axisQuestions[axisIndex]
            return Self.finding(
                axis: bank.axes[axisIndex], questions: indices.map { questions[$0] },
                choices: indices.map { behavior[$0] }
            )
        }
        sceneTitle = questions[3].title
        sceneEvidence = Self.evidence(question: questions[3], choice: behavior[3])
        visualDetails = [0, 2, 4].map { questions[$0].details[details[$0]] }
    }

    static func finding(axis: QuizBank.Axis, questions: [QuizQuestion], choices: [Int]) -> Finding {
        let approach = choices[0] == choices[1] ? Approach(rawValue: choices[0]) : nil
        return Finding(
            id: axis.title,
            description: approach.map { axis.descriptions[$0.rawValue] }
                ?? "在\(axis.title)上，你的选择会随场合变化。",
            evidence: zip(questions, choices).map(evidence).joined(separator: "\n"),
            approach: approach
        )
    }

    private static func evidence(question: QuizQuestion, choice: Int) -> String {
        "在「\(question.title)」，你选了「\(question.choices[choice])」。"
    }
}
