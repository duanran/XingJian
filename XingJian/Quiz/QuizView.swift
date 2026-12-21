import SwiftUI

struct QuizView: View {
    let zodiac: Zodiac
    let appearance: PortraitAppearance
    private let plan: QuizPlan
    @State private var answers: [QuizAnswer]
    @State private var index = 0
    @State private var showResult = false

    init(bank: QuizBank, zodiac: Zodiac, appearance: PortraitAppearance) {
        let plan = QuizPlan(bank: bank)
        self.plan = plan
        self.zodiac = zodiac
        self.appearance = appearance
        _answers = State(initialValue: Array(repeating: QuizAnswer(), count: plan.steps.count))
    }

    var body: some View {
        Group {
            if showResult, let report = plan.report(answers: answers, zodiac: zodiac, gender: appearance) {
                QuizResultView(report: report) { showResult = false }
            } else {
                questionPage.id(index)
            }
        }
        .navigationTitle(showResult ? "你的历史人物匹配" : plan.steps[index].section)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var questionPage: some View {
        let step = plan.steps[index]
        let question = step.question
        let count = plan.steps.count
        let ready = step.isComplete(answers[index])
        return StarPage {
            VStack(alignment: .leading, spacing: 8) {
                Text("第 \(index + 1) 题 / 共 \(count) 题")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(StarStyle.accent)
                    .accessibilityIdentifier("quiz.progress")
                ProgressView(value: Double(index + 1), total: Double(count))
                    .accessibilityHidden(true)
                Text(question.title)
                    .font(.title.bold())
                    .accessibilityAddTraits(.isHeader)
            }

            if step.needsVisualChoice {
                Image(question.id)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .accessibilityLabel(question.imageDescription)
                QuizChoices(
                    title: "你第一眼注意到了什么？",
                    choices: question.details, identifier: "detail", selection: $answers[index].detail
                )
            }

            QuizChoices(
                title: question.prompt,
                choices: question.choices, identifier: "behavior", selection: $answers[index].behavior
            )

            Button(index == count - 1 ? "查看匹配" : "下一题") {
                if index == count - 1 {
                    showResult = true
                } else {
                    index += 1
                }
            }
            .buttonStyle(StarButtonStyle())
            .disabled(!ready)
            .opacity(ready ? 1 : 0.45)
            .accessibilityIdentifier("quiz.next")

            if index > 0 {
                Button("上一题") { index -= 1 }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .accessibilityIdentifier("quiz.previous")
            }
        }
    }
}
