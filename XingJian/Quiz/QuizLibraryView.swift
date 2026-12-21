import SwiftUI

struct QuizLibraryView: View {
    let zodiac: Zodiac?
    @AppStorage("portrait.appearance") private var savedAppearance = ""
    @AppStorage("portrait.zodiac") private var savedZodiac = -1

    private var appearance: PortraitAppearance? { PortraitAppearance(rawValue: savedAppearance) }
    private var sign: Zodiac? { zodiac ?? Zodiac(rawValue: savedZodiac) }

    var body: some View {
        StarPage {
            appearancePicker
            if let zodiac {
                Label("\(zodiac.name) · \(zodiac.element)", systemImage: "sparkles")
                    .font(.subheadline)
                    .foregroundStyle(StarStyle.secondary)
            } else {
                Picker("选择你的星座", selection: $savedZodiac) {
                    Text("选择你的星座").tag(-1)
                    ForEach(Zodiac.allCases) { Text($0.name).tag($0.rawValue) }
                }
                .accessibilityIdentifier("quiz.zodiac")
            }

            Text("选一套看图题")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)

            Text("五道看图题，另有两至四道情境题，用来完成爱情观和金钱习惯小结。")
                .font(.subheadline)
                .foregroundStyle(StarStyle.secondary)

            ForEach(QuizBank.all) { bank in
                NavigationLink {
                    if let appearance, let sign {
                        QuizView(bank: bank, zodiac: sign, appearance: appearance)
                    }
                } label: {
                    row(bank)
                }
                .buttonStyle(.plain)
                .disabled(appearance == nil || sign == nil)
                .opacity(appearance == nil || sign == nil ? 0.55 : 1)
                .accessibilityIdentifier("bank.\(bank.id)")
            }
        }
        .navigationTitle("历史人物画像")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var appearancePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("选择匹配的性别")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 8) {
                ForEach(PortraitAppearance.allCases) { role in
                    let selected = appearance == role
                    Button {
                        savedAppearance = role.rawValue
                    } label: {
                        Text(role.title)
                            .font(.subheadline.weight(.semibold))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .foregroundStyle(selected ? .white : StarStyle.accent)
                            .background(selected ? StarStyle.accent : .white, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityIdentifier("quiz.appearance.\(role.rawValue)")
                }
            }
            Text("画像会使用同性别的历史人物。")
                .font(.footnote)
                .foregroundStyle(StarStyle.secondary)
        }
    }

    private func row(_ bank: QuizBank) -> some View {
        HStack(spacing: 14) {
            Image(bank.questions[0].id)
                .resizable()
                .scaledToFill()
                .frame(width: 76, height: 76)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(bank.title).font(.headline)
                Text("五道题 · \(bank.subtitle)")
                    .font(.subheadline)
                    .foregroundStyle(StarStyle.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(StarStyle.accent)
                .accessibilityHidden(true)
        }
        .padding(12)
        .background(.white, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}
