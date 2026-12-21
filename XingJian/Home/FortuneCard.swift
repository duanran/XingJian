import SwiftUI

struct FortuneCard: View {
    let zodiac: Zodiac?
    let date: Date
    let editBirthday: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日星象")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            Text(zodiac.map { "\($0.name) · \($0.element)" } ?? "看看你的星座")
                .font(.system(.largeTitle, design: .serif, weight: .semibold))
                .accessibilityIdentifier("home.zodiac")

            if let fortune = zodiac?.fortune(on: date) {
                Text("今日运势 · \(fortune.title)")
                    .font(.headline)
                Text("\(fortune.theme)\n\(fortune.suggestion)")
                    .font(.subheadline)
            } else {
                Text("设置生日月日，查看你的星座和今日主题。")
                    .font(.subheadline)
            }

            Button(action: editBirthday) {
                Label(zodiac == nil ? "设置生日" : "修改生日或星座", systemImage: "calendar")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(.white.opacity(0.16), in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.birthday")

            if zodiac != nil {
                Text("今日运势仅供娱乐")
                    .font(.caption)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, minHeight: 236, alignment: .bottomLeading)
        .foregroundStyle(.white)
        .background {
            GeometryReader { geometry in
                Image("astrology")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .overlay {
                        LinearGradient(
                            colors: [.black.opacity(0.85), .black.opacity(0.24)],
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        )
                    }
            }
            .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 25))
    }
}
