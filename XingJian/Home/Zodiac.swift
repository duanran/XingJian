import Foundation

enum Zodiac: Int, CaseIterable, Identifiable {
    case aries, taurus, gemini, cancer, leo, virgo
    case libra, scorpio, sagittarius, capricorn, aquarius, pisces

    var id: Int { rawValue }

    var name: String {
        ["白羊座", "金牛座", "双子座", "巨蟹座", "狮子座", "处女座",
         "天秤座", "天蝎座", "射手座", "摩羯座", "水瓶座", "双鱼座"][rawValue]
    }

    var element: String {
        ["火象", "土象", "风象", "水象"][rawValue % 4]
    }

    static func from(month: Int, day: Int) -> Self {
        let startDays = [20, 19, 21, 20, 21, 22, 23, 23, 23, 24, 23, 22]
        let index = (month + 8 + (day >= startDays[month - 1] ? 1 : 0)) % 12
        return allCases[index]
    }

    struct Fortune {
        let title: String
        let theme: String
        let suggestion: String
    }

    func fortune(on date: Date) -> Fortune {
        let calendar = Calendar(identifier: .gregorian)
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let day = (parts.year ?? 0) * 372 + (parts.month ?? 0) * 31 + (parts.day ?? 0)
        let forecasts = [
            Fortune(title: "开口", theme: "风象 · 连接", suggestion: "和让你自在的人聊一句最近想说的话。"),
            Fortune(title: "留白", theme: "水象 · 感受", suggestion: "给自己留一段不被打扰的时间。"),
            Fortune(title: "整理", theme: "土象 · 安定", suggestion: "先做手边最轻松的一件事。"),
            Fortune(title: "出发", theme: "火象 · 尝试", suggestion: "挑一件好奇了很久的事，今天先试一小步。"),
            Fortune(title: "慢一点", theme: "水象 · 回顾", suggestion: "记下今天让你觉得舒服的一个细节。"),
            Fortune(title: "换个位置", theme: "风象 · 新鲜感", suggestion: "换条路走，看看平时有没有漏掉的细节。")
        ]
        return forecasts[(day + rawValue) % forecasts.count]
    }
}
