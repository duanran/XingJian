struct MakeupLook: Equatable {
    enum Makeup: String, CaseIterable, Identifiable {
        case original = "原有妆容"
        case korean = "韩系清透"
        case japanese = "日系柔雾"
        case chinese = "国风红妆"
        case french = "法式复古"
        case smoky = "欧美小烟熏"
        case evening = "晚宴微光"

        var id: String { rawValue }

        var detail: String {
            switch self {
            case .original: "保留原妆"
            case .korean: "薄透底妆 · 玫瑰唇"
            case .japanese: "杏桃腮红 · 棕色细眼线"
            case .chinese: "清晰眉形 · 暖红唇"
            case .french: "上扬眼线 · 浆果红唇"
            case .smoky: "灰棕眼影 · 裸棕唇"
            case .evening: "香槟眼妆 · 细腻高光"
            }
        }

        var instruction: String {
            switch self {
            case .original: "保留原图中的妆容和肤色。"
            case .korean: "施以韩系清透妆：薄透底妆、淡粉腮红、润泽玫瑰唇，保留真实皮肤质感。"
            case .japanese: "施以日系柔雾妆：柔雾底妆、杏桃腮红、棕色细眼线。"
            case .chinese: "施以国风红妆：清晰眉形、克制的眼妆、带暖调的红唇。"
            case .french: "施以法式复古妆：自然底妆、轻微上扬眼线和浆果红唇。"
            case .smoky: "施以欧美小烟熏妆：灰棕眼影轻柔晕染、加深眼尾，搭配裸棕唇。"
            case .evening: "施以晚宴微光妆：香槟色眼妆、细腻高光和缎面玫瑰唇。"
            }
        }
    }

    enum Hair: String, CaseIterable, Identifiable {
        case original = "保留原发型"
        case fringe = "法式刘海"
        case bun = "松弛低盘发"
        case waves = "齐肩微卷"

        var id: String { rawValue }

        var instruction: String {
            self == .original ? "保留原图中的发型和发色。" : "将发型调整为\(rawValue)，保留原有发色。"
        }
    }

    enum Earrings: String, CaseIterable, Identifiable {
        case original = "保留原耳饰"
        case pearl = "珍珠耳钉"
        case hoop = "小金圈"
        case silver = "细银耳坠"

        var id: String { rawValue }

        var instruction: String {
            self == .original ? "保留原图中的耳饰状态。" : "在可见耳垂处使用\(rawValue)，保持遮挡关系和尺寸自然。"
        }
    }

    var makeup = Makeup.original
    var hair = Hair.original
    var earrings = Earrings.original

    var changed: Bool { self != Self() }

    var title: String {
        [
            makeup == .original ? nil : makeup.rawValue,
            hair == .original ? nil : hair.rawValue,
            earrings == .original ? nil : earrings.rawValue
        ].compactMap { $0 }.joined(separator: " · ")
    }

    func singleChange(from old: Self) -> String? {
        let differences = [makeup != old.makeup, hair != old.hair, earrings != old.earrings]
        guard differences.filter({ $0 }).count == 1 else { return nil }
        if makeup != old.makeup { return makeup == .original ? nil : makeup.instruction }
        if hair != old.hair { return hair == .original ? nil : hair.instruction }
        return earrings == .original ? nil : earrings.instruction
    }

    func prompt(singleChange: String? = nil) -> String {
        let choices = singleChange.map { "本次只修改这一项：\($0) 保留参考图中已经完成的其他造型。" }
            ?? [makeup.instruction, hair.instruction, earrings.instruction].joined(separator: "\n")
        return """
        编辑这张写实正脸人像，在参考照片的原构图上试妆和搭配。
        \(choices)
        以同一人物、同一表情为首要目标。保留原有五官的形状和位置、脸部轮廓、肤色、表情、姿势、衣着、光线与背景。保留自然皮肤纹理，避免磨皮和改变面部比例。成图为单张人像，无文字或拼贴。
        """
    }
}
