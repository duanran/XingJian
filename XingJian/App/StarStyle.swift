import SwiftUI

enum StarStyle {
    static let background = Color(red: 0.98, green: 0.96, blue: 0.94)
    static let ink = Color(red: 0.19, green: 0.12, blue: 0.22)
    static let secondary = Color(red: 0.40, green: 0.33, blue: 0.42)
    static let accent = Color(red: 0.35, green: 0.21, blue: 0.42)
}

struct StarButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, 12)
            .foregroundStyle(.white)
            .background(StarStyle.accent, in: RoundedRectangle(cornerRadius: 16))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct StarPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                content
            }
            .frame(maxWidth: 540)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(StarStyle.ink)
        .background(StarStyle.background.ignoresSafeArea())
    }
}
