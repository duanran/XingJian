enum CircleEditPreset: String, CaseIterable, Identifiable {
    case hair = "换发色"
    case top = "换上衣"
    case background = "换背景"
    case custom = "自定义"

    var id: String { rawValue }

    var options: [String] {
        switch self {
        case .hair: ["雾粉挑染", "日系栗棕", "莓果红"]
        case .top: ["浅蓝牛仔外套", "芭蕾风针织衫", "白色衬衫"]
        case .background: ["港风霓虹夜街", "法式咖啡馆窗边", "奶油色摄影棚"]
        case .custom: []
        }
    }

    var drawingHint: String {
        switch self {
        case .hair: "沿着头发的外轮廓圈一下。"
        case .top: "圈住想换掉的上衣。"
        case .background: "在人物旁圈一块背景，指向要替换的场景。"
        case .custom: "圈出想改的地方，再写一句你的要求。"
        }
    }

    var textHint: String {
        switch self {
        case .hair: "例如：把头发染成烟灰紫"
        case .top: "例如：换成浅蓝色牛仔外套"
        case .background: "例如：把背景换成雨夜的书店"
        case .custom: "例如：把圈中的手机壳换成透明的"
        }
    }

    func instruction(option: String?, text: String) -> String {
        let change = text.isEmpty ? option ?? "" : text
        switch self {
        case .hair:
            return "针对标注的头发调整发色，目标：\(change)。保留发型、脸和其他区域。"
        case .top:
            return "修改标注对应的上衣，目标：\(change)。保留人物姿势、脸和背景。"
        case .background:
            return "标注指向背景。将背景作为完整场景修改，目标：\(change)。保留前景人物和衣着。"
        case .custom:
            return "按此要求修改标注所指的区域或对象：\(change)。"
        }
    }
}
