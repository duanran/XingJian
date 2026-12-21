import Foundation
import ImageIO
import UniformTypeIdentifiers
import Photos

enum ImageFiles {
    enum Kind: String {
        case portrait, edited, text

        var title: String {
            switch self {
            case .portrait: "性格画像"
            case .edited: "照片改造"
            case .text: "文字生图"
            }
        }
    }

    struct Entry: Identifiable {
        let id: URL
        let title: String
        let date: Date
    }

    static func preparePhoto(_ data: Data) throws -> Data {
        guard let original = CGImageSourceCreateWithData(data as CFData, nil),
              let thumbnail = CGImageSourceCreateThumbnailAtIndex(original, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 2048
              ] as CFDictionary) else { throw FileError.unreadable }

        let encoded = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            encoded, UTType.jpeg.identifier as CFString, 1, nil
        ) else { throw FileError.unreadable }
        CGImageDestinationAddImage(destination, thumbnail, [
            kCGImageDestinationLossyCompressionQuality: 0.88
        ] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { throw FileError.unreadable }
        return encoded as Data
    }

    static func editOutputSize(for image: CGImage) -> String {
        let ratio = min(max(Double(image.width) / Double(image.height), 1.0 / 3), 3)
        let shortEdge = Int((64 / (max(ratio, 1 / ratio).squareRoot())).rounded(.up)) * 16
        let longEdge = min(shortEdge * 3, Int((Double(shortEdge) * max(ratio, 1 / ratio) / 16).rounded()) * 16)
        return ratio >= 1 ? "\(longEdge)x\(shortEdge)" : "\(shortEdge)x\(longEdge)"
    }

    static func store(_ data: Data, kind: Kind) throws -> URL {
        let url = try directory().appendingPathComponent("\(kind.rawValue)-\(UUID().uuidString).png")
        try data.write(to: url, options: [.atomic, .completeFileProtection])
        return url
    }

    static func entries() throws -> [Entry] {
        let keys: Set<URLResourceKey> = [.creationDateKey]
        let files = try FileManager.default.contentsOfDirectory(
            at: directory(), includingPropertiesForKeys: Array(keys), options: .skipsHiddenFiles
        )
        return files.compactMap { url in
            guard url.pathExtension == "png",
                  let prefix = url.lastPathComponent.split(separator: "-").first,
                  let kind = Kind(rawValue: String(prefix)),
                  let date = try? url.resourceValues(forKeys: keys).creationDate else { return nil }
            return Entry(id: url, title: kind.title, date: date)
        }.sorted { $0.date > $1.date }
    }

    static func saveToPhotos(_ data: Data) async throws {
        let permission = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard permission == .authorized || permission == .limited else { throw FileError.permission }
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
        }
    }

    private static func directory() throws -> URL {
        var url = try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        ).appendingPathComponent("ImageHistory", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        var attributes = URLResourceValues()
        attributes.isExcludedFromBackup = true
        try url.setResourceValues(attributes)
        return url
    }

    enum FileError: LocalizedError {
        case unreadable, permission

        var errorDescription: String? {
            switch self {
            case .unreadable: "无法打开这张图片，请换一张。"
            case .permission: "请在 iOS 设置中允许星见向相册添加照片。"
            }
        }
    }
}
