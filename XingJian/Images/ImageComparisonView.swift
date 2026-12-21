import SwiftUI

struct ImageComparisonView: View {
    let original: UIImage
    let edited: UIImage
    @State private var split = 0.5

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("原图")
                Spacer()
                Text("改后")
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(StarStyle.secondary)

            GeometryReader { geometry in
                let size = geometry.size
                let division = size.width * split
                ZStack(alignment: .leading) {
                    layer(edited, size: size)
                    layer(original, size: size)
                        .mask(alignment: .leading) { Rectangle().frame(width: division) }
                    Rectangle()
                        .fill(.white)
                        .frame(width: 2, height: size.height)
                        .shadow(radius: 1)
                        .offset(x: division - 1)
                    Image(systemName: "slider.horizontal.2.square")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(StarStyle.accent)
                        .frame(width: 40, height: 40)
                        .background(.white, in: Circle())
                        .shadow(radius: 2)
                        .position(x: min(max(division, 20), size.width - 20), y: size.height / 2)
                        .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named("circleComparison"))
                            .onChanged { value in
                                split = min(max(value.location.x / max(size.width, 1), 0), 1)
                            })
                }
                .coordinateSpace(name: "circleComparison")
                .background(.black.opacity(0.92))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .accessibilityHidden(true)
            }
            .aspectRatio(max(original.size.width / max(original.size.height, 1), 0.65), contentMode: .fit)
            .frame(maxHeight: 510)

            Slider(value: $split) { Text("原图与改后图的分界") }
                .accessibilityIdentifier("circle.comparison")
        }
    }

    private func layer(_ image: UIImage, size: CGSize) -> some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .frame(width: size.width, height: size.height)
            .background(.black.opacity(0.92))
    }
}
