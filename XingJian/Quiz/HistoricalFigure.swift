import Foundation

struct HistoricalFigure {
    let name: String
    let alternateName: String
    let era: String
    let gender: PortraitAppearance
    let element: String
    let approach: QuizResult.Approach
    let theme: String
    let biography: String
    let setting: String
    let source: String

    static let catalogue: [Self] = [
        .init(name: "武则天", alternateName: "Wu Zetian", era: "中国 · 武周", gender: .female,
              element: "火象", approach: .direct, theme: "主动推进",
              biography: "武则天于690年称帝，建立武周。",
              setting: "武周时期宫殿，唐代礼服与暖金殿灯，呈现庄重的帝王肖像",
              source: "https://chiculture.org.hk/sc/china-five-thousand-years/1863"),
        .init(name: "玛丽·居里", alternateName: "Marie Skłodowska-Curie", era: "波兰／法国 · 近代", gender: .female,
              element: "土象", approach: .deliberate, theme: "专注钻研",
              biography: "她研究放射性并参与发现钋和镭，先后获得诺贝尔物理学奖和化学奖。",
              setting: "二十世纪初巴黎实验室，深色长裙，实验笔记与玻璃器皿",
              source: "https://www.mariecurie.org.uk/about-us/our-history/marie-curie-the-scientist"),
        .init(name: "简·奥斯汀", alternateName: "Jane Austen", era: "英国 · 摄政时期", gender: .female,
              element: "风象", approach: .adaptive, theme: "观察与表达",
              biography: "英国小说家，以《傲慢与偏见》等作品描绘日常交往与社会关系。",
              setting: "英国摄政时期，高腰日装、鹅毛笔与书稿，窗边柔和日光",
              source: "https://www.bl.uk/stories/blogs/posts/jane-austen-at-250"),
        .init(name: "李清照", alternateName: "Li Qingzhao", era: "中国 · 宋代", gender: .female,
              element: "水象", approach: .deliberate, theme: "细察与沉思",
              biography: "宋代女词人，著有《如梦令》等词作，也撰写《金石录后序》。",
              setting: "宋代文人书斋，宋式服饰，案上有词稿和金石拓片",
              source: "https://shandong-chorography.org/database/f063/section/29/article/142/"),
        .init(name: "徐霞客", alternateName: "Xu Xiake", era: "中国 · 明代", gender: .male,
              element: "火象", approach: .direct, theme: "亲身探索",
              biography: "明代旅行家，长期实地考察山川地理，留下《徐霞客游记》。",
              setting: "明代旅行衣装、手杖、游记手稿和远处的层叠山岭",
              source: "https://www.ccdi.gov.cn/yaowen/201711/t20171127_150865.html"),
        .init(name: "列奥纳多·达·芬奇", alternateName: "Leonardo da Vinci", era: "意大利 · 文艺复兴", gender: .male,
              element: "土象", approach: .deliberate, theme: "观察与推敲",
              biography: "文艺复兴时期的艺术家，其手稿记录了众多观察、设计和发明构想。",
              setting: "意大利文艺复兴作坊，参考长须形象，桌上有绘图工具和编订手稿",
              source: "https://www.vam.ac.uk/articles/leonardo-da-vincis-notebooks"),
        .init(name: "本杰明·富兰克林", alternateName: "Benjamin Franklin", era: "美国 · 十八世纪", gender: .male,
              element: "风象", approach: .direct, theme: "主动沟通",
              biography: "曾从事印刷和出版，也曾赴法国开展外交工作。",
              setting: "十八世纪印刷作坊与书房，参考其圆框眼镜与当时的外套",
              source: "https://diplomacy.state.gov/encyclopedia/benjamin-franklin-first-american-minister/"),
        .init(name: "苏轼", alternateName: "Su Shi", era: "中国 · 北宋", gender: .male,
              element: "水象", approach: .adaptive, theme: "留有余地",
              biography: "北宋文学家、书法家，留下诗文手稿及《新岁展庆帖》等书迹。",
              setting: "北宋文人衣冠，笔墨书札，远处江面与月色",
              source: "https://www.dpm.org.cn/collection/handwriting/231045.html")
    ]

    static func match(gender: PortraitAppearance, zodiac: Zodiac, findings: [QuizResult.Finding]) -> Self {
        let candidates = catalogue.filter { $0.gender == gender }
        func score(_ figure: Self) -> Int {
            let agreement = findings.count { $0.approach == figure.approach }
            return agreement * 2 + (figure.element == zodiac.element ? 1 : 0)
        }
        // The catalogue has one candidate per element and both supported genders.
        return candidates.max { score($0) < score($1) }!
    }
}
