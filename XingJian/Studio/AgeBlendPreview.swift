import SwiftUI

struct AgeBlendPreview: View {
    let original: UIImage
    let young: UIImage?
    let old: UIImage?
    let position: Double

    private var endpoint: UIImage? {
        position < AgeAlbumTimeline.midpoint ? young : old
    }

    var body: some View {
        Image(uiImage: original)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: 320)
            .overlay {
                if let endpoint {
                    GeometryReader { geometry in
                        Image(uiImage: endpoint)
                            .resizable()
                            .scaledToFit()
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .opacity(AgeAlbumTimeline.previewOpacity(at: position))
                    }
                    .allowsHitTesting(false)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("年龄过渡预览")
            .accessibilityIdentifier("age.localPreview")
    }
}
