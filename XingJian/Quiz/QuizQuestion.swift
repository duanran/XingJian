import Foundation

struct QuizQuestion: Identifiable {
    let id: String
    let title: String
    let imageDescription: String
    let details: [String]
    let prompt: String
    let choices: [String]
}

extension QuizQuestion {
    static let social = [
        Self(
            id: "rain-lounge",
            title: "雨夜观景厅",
            imageDescription: "雨窗旁，两个人在聊天，右侧有一把空着的绿椅。",
            details: ["聊天的两个人", "空着的绿椅", "有雨滴的窗"],
            prompt: "第一次来到几乎没人认识的聚会，你通常怎么开始？",
            choices: ["走向正在聊天的人，打个招呼", "先看看有没有熟人，再找机会加入", "先找个安静的位置，待一会儿", "看场合和那天的精力"]
        ),
        Self(
            id: "dinner",
            title: "朋友聚餐",
            imageDescription: "朋友围坐在烛光下，桌边还有一把空椅子。",
            details: ["烛光", "空椅子", "桌上的花束"],
            prompt: "和熟悉的人聚餐，你通常怎么参与聊天？",
            choices: ["先讲件最近遇到的事", "聊到我熟悉的话题时接上", "喜欢听大家聊，偶尔说几句", "每次都不太一样"]
        ),
        Self(
            id: "gallery",
            title: "安静展览",
            imageDescription: "画廊里有一幅大画，远处有一位访客。",
            details: ["巨幅画作", "拱门", "远处的访客"],
            prompt: "忙了一天后去看展，怎样逛会让你更放松？",
            choices: ["和朋友边走边聊各自喜欢的作品", "先一个人逛一会儿，之后再和朋友碰面", "自己慢慢看，按喜欢的节奏停留", "看当天的精力和同行的人"]
        ),
        Self(
            id: "market",
            title: "夜间市集",
            imageDescription: "灯笼下有一个花摊，前面是市场的小路。",
            details: ["花摊", "灯笼", "向前延伸的小路"],
            prompt: "到了热闹的市集，你会怎么逛？",
            choices: ["走到感兴趣的摊位，和摊主聊几句", "先四处走走，有想问的再开口", "看看摊位和街景，享受逛街本身", "看同行的人和当天的心情"]
        ),
        Self(
            id: "weekend",
            title: "周末客厅",
            imageDescription: "阳光下的茶几上放着一本书、一壶茶和一部手机。",
            details: ["摊开的书", "一壶热茶", "亮着屏幕的手机"],
            prompt: "忙碌一周后，怎样安排周末能让你恢复精力？",
            choices: ["约喜欢的朋友出门，边走边聊", "和一两个熟人待一会儿，再留时间给自己", "一个人看书、散步或发会儿呆", "看这一周有多累"]
        )
    ]
}
