import SwiftUI

struct QuizChoices: View {
    let title: String
    let choices: [String]
    let identifier: String
    @Binding var selection: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            ForEach(choices.indices, id: \.self) { index in
                let selected = selection == index
                Button {
                    selection = index
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(StarStyle.accent)
                            .accessibilityHidden(true)
                        Text(choices[index])
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 9)
                    .frame(minHeight: 48)
                    .background(
                        selected ? StarStyle.accent.opacity(0.11) : .white,
                        in: RoundedRectangle(cornerRadius: 12)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
                .accessibilityIdentifier("quiz.\(identifier).\(index)")
            }
        }
    }
}
