import SwiftUI
import UIKit

enum CircleMarkup {
    static let ink = UIColor(red: 0.92, green: 0.20, blue: 0.41, alpha: 1)

    static func normalized(_ point: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(x: min(max(point.x / max(size.width, 1), 0), 1),
                y: min(max(point.y / max(size.height, 1), 0), 1))
    }

    static func path(_ points: [CGPoint], in size: CGSize) -> Path {
        Path { path in
            guard let first = points.first else { return }
            func scaled(_ point: CGPoint) -> CGPoint {
                CGPoint(x: point.x * size.width, y: point.y * size.height)
            }
            path.move(to: scaled(first))
            for point in points.dropFirst() {
                path.addLine(to: scaled(point))
            }
        }
    }

    static func lineWidth(for size: CGSize) -> CGFloat {
        max(2, min(size.width, size.height) * 0.014)
    }

    static func png(strokes: [[CGPoint]], image: CGImage) -> Data {
        let size = CGSize(width: image.width, height: image.height)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).pngData { renderer in
            let ctx = renderer.cgContext
            ctx.setStrokeColor(ink.cgColor)
            ctx.setLineWidth(lineWidth(for: size))
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            for stroke in strokes {
                ctx.addPath(path(stroke, in: size).cgPath)
                ctx.strokePath()
            }
        }
    }

    static func outputSize(for image: CGImage) -> String {
        let ratio = min(max(Double(image.width) / Double(image.height), 1.0 / 3), 3)
        let shortEdge = Int((64 / (max(ratio, 1 / ratio).squareRoot())).rounded(.up)) * 16
        let longEdge = min(shortEdge * 3, Int((Double(shortEdge) * max(ratio, 1 / ratio) / 16).rounded()) * 16)
        return ratio >= 1 ? "\(longEdge)x\(shortEdge)" : "\(shortEdge)x\(longEdge)"
    }
}

struct CircleMarkupCanvas: View {
    let photo: UIImage
    @Binding var strokes: [[CGPoint]]
    @State private var draft: [CGPoint] = []

    var body: some View {
        GeometryReader { geometry in
            let ratio = photo.size.width / max(photo.size.height, 1)
            let width = min(geometry.size.width, geometry.size.height * ratio)
            let size = CGSize(width: width, height: width / max(ratio, 0.001))
            Image(uiImage: photo)
                .resizable()
                .frame(width: size.width, height: size.height)
                .overlay {
                    Canvas { context, size in
                        let style = StrokeStyle(lineWidth: CircleMarkup.lineWidth(for: size),
                                                lineCap: .round, lineJoin: .round)
                        for stroke in strokes + [draft] {
                            context.stroke(CircleMarkup.path(stroke, in: size),
                                           with: .color(Color(uiColor: CircleMarkup.ink)), style: style)
                        }
                    }
                    .allowsHitTesting(false)
                }
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .contentShape(Rectangle())
                .gesture(draw(in: size))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("原图标注画布")
                .accessibilityIdentifier("circle.canvas")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: 310)
    }

    private func draw(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 3)
            .onChanged { value in
                if draft.isEmpty { draft.append(CircleMarkup.normalized(value.startLocation, in: size)) }
                draft.append(CircleMarkup.normalized(value.location, in: size))
            }
            .onEnded { value in
                draft.append(CircleMarkup.normalized(value.location, in: size))
                if draft.count > 1 { strokes.append(draft) }
                draft = []
            }
    }
}
