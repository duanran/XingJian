import Foundation

struct QuizPlan {
    struct Step {
        let question: QuizQuestion
        let section: String
        let needsVisualChoice: Bool

        func isComplete(_ answer: QuizAnswer) -> Bool {
            guard let choice = answer.behavior, question.choices.indices.contains(choice) else { return false }
            guard needsVisualChoice else { return true }
            return answer.detail.map(question.details.indices.contains) ?? false
        }
    }

    let bank: QuizBank
    let steps: [Step]
    private let loveBank: QuizBank
    private let moneyBank: QuizBank

    init(bank: QuizBank) {
        self.bank = bank
        loveBank = QuizBank.all.first { $0.id == "relationship" }!
        moneyBank = QuizBank.all.first { $0.id == "money" }!
        let core = bank.questions.map { Step(question: $0, section: bank.title, needsVisualChoice: true) }
        let love = Self.extraSteps(current: bank, reference: loveBank, indices: [2, 4], section: "爱情观补充题")
        let money = Self.extraSteps(current: bank, reference: moneyBank, indices: [0, 1], section: "金钱习惯补充题")
        steps = core + love + money
    }

    private static func extraSteps(current: QuizBank, reference: QuizBank, indices: [Int], section: String) -> [Step] {
        guard current.id != reference.id else { return [] }
        return indices.map { Step(question: reference.questions[$0], section: section, needsVisualChoice: false) }
    }

    func report(answers: [QuizAnswer], zodiac: Zodiac, gender: PortraitAppearance) -> HistoricalReport? {
        guard answers.count == steps.count,
              zip(steps, answers).allSatisfy({ $0.isComplete($1) }),
              let personality = QuizResult(bank: bank, answers: Array(answers.prefix(bank.questions.count))) else {
            return nil
        }

        func findings(for reference: QuizBank, axis: Int, questionIndices: [Int]) -> [QuizResult.Finding] {
            if bank.id == reference.id { return personality.findings }
            let questions = questionIndices.map { reference.questions[$0] }
            let choices = questions.compactMap { question in
                steps.firstIndex { $0.question.id == question.id }.flatMap { answers[$0].behavior }
            }
            return [QuizResult.finding(axis: reference.axes[axis], questions: questions, choices: choices)]
        }

        let love = findings(for: loveBank, axis: 1, questionIndices: [2, 4])
        let money = findings(for: moneyBank, axis: 0, questionIndices: [0, 1])
        return HistoricalReport(
            figure: HistoricalFigure.match(gender: gender, zodiac: zodiac, findings: personality.findings),
            zodiac: zodiac, personality: personality, love: love, money: money
        )
    }
}

struct HistoricalReport {
    let figure: HistoricalFigure
    let zodiac: Zodiac
    let personality: QuizResult
    let love: [QuizResult.Finding]
    let money: [QuizResult.Finding]

    var rationale: String {
        let aligned = personality.findings.filter { $0.approach == figure.approach }
        let behavior = aligned.isEmpty
            ? "这份答卷里的行为倾向较分散，匹配主要参考星座意象。"
            : "「\(aligned.map(\.id).joined(separator: "、"))」的作答和「\(figure.theme)」这一匹配主题相呼应。"
        let stars = figure.element == zodiac.element
            ? "\(zodiac.name)的\(zodiac.element)意象也与人物卡相符。"
            : "\(zodiac.name)参与匹配，最终由答题相似度决定。"
        return behavior + stars
    }

    var moneyFortune: String {
        switch zodiac.element {
        case "火象": "星象主题是「先试再定」。留心一时兴起的开销，让喜欢的事情先有个小预算。"
        case "土象": "星象主题是「整理余量」。可以把近期要用的和想积累的目标分开记。"
        case "风象": "星象主题是「比较再选」。给自己多一点时间了解选项，看看哪个更合日常需要。"
        default: "星象主题是「留一点余地」。注意情绪如何影响消费，给临时开销留一点弹性。"
        }
    }

    var relationshipReminder: String {
        switch love.last?.approach {
        case .direct:
            "留意一遇到分歧就反复回避、约好之后沟通却总是失约的人。你可以先确认对方愿不愿意约一个具体时间谈。"
        case .adaptive:
            "留意嘴上同意给彼此时间，却多次打乱约定或临时改变沟通节奏的人。观察对方是否愿意重新协商并遵守约定。"
        case .deliberate:
            "留意在你还需要整理思路时反复催促你立刻表态，或把你的暂停解读成拒绝的人。可以先说明你会在什么时候回复。"
        case nil:
            "留意反复忽略你明确表达过的边界、在你说不后仍然施压的人。优先观察这些行为是否重复发生。"
        }
    }

    var portraitPrompt: String {
        """
        生成历史人物\(figure.name)（\(figure.alternateName)，\(figure.era)，\(figure.gender.title)）的竖版写实肖像，呈现博物馆历史复原摄影的质感。
        人物身份、年代与服饰优先。根据已知的历史肖像表现可辨认的特征，史料不明处采用符合时代的合理演绎。\(figure.setting)。
        人物采用自然的人体比例和五官，保留真实皮肤纹理、细碎发丝和衣料纤维。用柔和侧光塑造面部，色彩克制，背景层次分明。避免动漫式大眼、勾线和塑料质感。
        将塔罗意象做成照片外缘极细的金线与小月相。\(zodiac.name)的\(zodiac.element)意象仅作为角落纹样，确保人物主体保持真人摄影质感。
        可选背景道具：\(personality.visualDetails.joined(separator: "、"))。画面只选用符合时代的道具。
        人物居中，采用半身构图。画面无文字、牌名或测试结果。
        """
    }
}
