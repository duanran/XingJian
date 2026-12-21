import Foundation

struct QuizBank: Identifiable {
    struct Axis {
        let title: String
        let descriptions: [String]
    }

    let id: String
    let title: String
    let subtitle: String
    let questions: [QuizQuestion]
    let axes: [Axis]

    static let all = [
        Self(id: "social", title: "社交性格", subtitle: "加入对话与恢复精力", questions: QuizQuestion.social, axes: [
            Axis(title: "参与方式", descriptions: [
                "你倾向于主动开启交流。", "你习惯等到有合适的话题或时机再加入。", "你倾向于先观察，或先听别人聊。"
            ]),
            Axis(title: "恢复精力", descriptions: [
                "和熟悉的人一起活动，通常能让你放松。", "你偏好把一起活动和独处的时间搭配起来。", "按自己的节奏独处，通常能让你放松。"
            ])
        ]),
        Self(id: "relationship", title: "心动与相处", subtitle: "表达好感与沟通节奏", questions: QuizQuestion.relationship, axes: [
            Axis(title: "表达好感", descriptions: [
                "你倾向于让对方直接知道你的好感。", "你愿意用小行动试着表达好感。", "你倾向于给自己时间确认感受。"
            ]),
            Axis(title: "沟通节奏", descriptions: [
                "你倾向于及时说明自己的想法。", "你会先给一句回应，再商量合适的时间聊。", "你偏好理清思路后再沟通。"
            ])
        ]),
        Self(id: "decision", title: "行动与决策", subtitle: "规划、探索与应对未知", questions: QuizQuestion.decision, axes: [
            Axis(title: "开始行动", descriptions: [
                "你更愿意先尝试，边做边调整。", "你习惯给自己定一个大致方向，再试一小步。", "你倾向于先整理计划，再着手行动。"
            ]),
            Axis(title: "面对未知", descriptions: [
                "遇到未知，你愿意试一试新的做法。", "你习惯先做一次成本较小的尝试。", "你倾向于选更熟悉、有把握的方式。"
            ])
        ]),
        Self(id: "money", title: "金钱习惯", subtitle: "体验、实用与储蓄之间的取舍", questions: QuizQuestion.money, axes: [
            Axis(title: "分配余量", descriptions: [
                "有额外余量时，你倾向于留一部分给喜欢的体验。", "你常在近期体验和长远计划之间分配。", "你倾向于优先留作储蓄。"
            ]),
            Axis(title: "购物取舍", descriptions: [
                "你较在意物品的独特性或带来的体验。", "你会在喜欢和实际用途之间找一个平衡。", "你更愿意把钱花在近期用得上的东西上。"
            ])
        ])
    ]
}
