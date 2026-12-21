import SwiftUI

struct HomeView: View {
    @AppStorage("birthday.month") private var month = 0
    @AppStorage("birthday.day") private var day = 0
    @AppStorage("zodiac.override") private var override = -1
    @State private var editingBirthday = false
    @State private var editingAPI = false

    private var zodiac: Zodiac? {
        guard (1...12).contains(month), day > 0 else { return nil }
        return Zodiac(rawValue: override) ?? Zodiac.from(month: month, day: day)
    }

    var body: some View {
        StarPage {
            TimelineView(.everyMinute) { context in
                FortuneCard(zodiac: zodiac, date: context.date) {
                    editingBirthday = true
                }
            }

            Text("开始探索")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)

            NavigationLink {
                QuizLibraryView(zodiac: zodiac)
            } label: {
                entryRow("历史人物画像", description: "答题匹配历史名人，查看性格和相处小结", symbol: "sparkles")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.personality")

            NavigationLink {
                StudioView()
            } label: {
                entryRow("照片改造", description: "用照片尝试新的画风", symbol: "photo.on.rectangle")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.studio")
        }
        .navigationTitle("星见")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    GalleryView()
                } label: {
                    Label("作品历史", systemImage: "clock.arrow.circlepath")
                }
                .accessibilityIdentifier("home.history")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { editingAPI = true } label: {
                    Label("图像 API 设置", systemImage: "gearshape")
                }
                .accessibilityIdentifier("home.settings")
            }
        }
        .sheet(isPresented: $editingAPI) { APISettingsView() }
        .sheet(isPresented: $editingBirthday) {
            BirthdayEditor(month: month, day: day, override: override) { month, day, override in
                self.month = month
                self.day = day
                self.override = override
            }
        }
    }

    private func entryRow(_ title: String, description: String, symbol: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .frame(width: 44, height: 44)
                .foregroundStyle(StarStyle.accent)
                .background(StarStyle.accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.headline)
                Text(description).font(.subheadline).foregroundStyle(StarStyle.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(StarStyle.secondary)
                .accessibilityHidden(true)
        }
        .padding(14)
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
}
