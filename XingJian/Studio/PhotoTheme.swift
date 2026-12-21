enum PhotoTheme: String, CaseIterable, Identifiable {
    case anime = "动漫头像"
    case costume = "国风古装"
    case film = "复古胶片"
    case storybook = "童话绘本"
    case starlight = "星空电影海报"
    case koreanBooth = "韩系人生四格"
    case japaneseAiry = "日系清透写真"
    case hongKongNeon = "港风霓虹夜拍"
    case digicam = "Y2K 数码闪光"
    case parisStreet = "法式街头抓拍"
    case balletcore = "蝴蝶结芭蕾风"
    case custom = "自定义"

    var id: String { rawValue }

    static let asian: [Self] = [.koreanBooth, .japaneseAiry, .hongKongNeon]
    static let western: [Self] = [.digicam, .parisStreet, .balletcore]
    static let classic: [Self] = [.anime, .costume, .film, .storybook, .starlight]

    var prompt: String {
        switch self {
        case .anime: "转为原创日系手绘动漫头像，保留五官轮廓、发型和表情。"
        case .costume: "将服装改成古风衣装，背景换成庭院，保留脸部特征与姿势。"
        case .film: "保留构图和衣着，使用暖色胶片色调、细颗粒和自然高光。"
        case .storybook: "转为原创纸上水彩绘本风格，保留人物和场景的主要轮廓。"
        case .starlight: "背景替换为星夜，加入电影海报的轮廓光，保持人物面部清晰，画面不加文字。"
        case .koreanBooth: "制作韩系自拍亭风格的二乘二四格照片，用奶油白留边、浅灰背景和柔和正面光。四格沿用原图人物、人数和衣着，仅轻微变化裁切、视线或表情，画面中不用文字和商标。"
        case .japaneseAiry: "转为日系清透户外写真，使用漫射日光、淡青绿和偏奶白的高光。背景保留空气感，肤色自然，保留人物五官和原有衣着。"
        case .hongKongNeon: "转为港风城市夜街抓拍，用品红招牌光、蓝绿街景和轻微胶片颗粒。脸部用暖色补光，保留原有五官、姿态和年龄，招牌使用无文字色块。"
        case .digicam: "呈现千禧年代便携数码相机的随拍质感，用机顶直闪、冷银与淡紫色、高光溢出和细微数码噪点。保留人物五官、人数与衣着，不加日期、水印或商标。"
        case .parisStreet: "呈现自然的法式街头抓拍，使用浅米色石墙、街边咖啡馆和斜向日光。保留人物、衣着和表情，用轻微运动感和克制的胶片色表现街景。"
        case .balletcore: "加入柔粉、象牙白、细缎带和浅木色镜厅，用轻柔窗光表现蝴蝶结芭蕾风。将缎带作为发饰或场景道具，保留人物原有衣着、脸部特征和年龄。"
        case .custom: ""
        }
    }
}
