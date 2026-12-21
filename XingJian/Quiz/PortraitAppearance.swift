enum PortraitAppearance: String, CaseIterable, Identifiable {
    case female, male

    var id: Self { self }

    var title: String {
        switch self {
        case .female: "女性"
        case .male: "男性"
        }
    }
}
