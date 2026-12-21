import Foundation
import Observation

@MainActor
@Observable
final class ImageJob {
    private(set) var data: Data?
    private(set) var running = false
    var message: String?
    var showSettings = false

    func start(prompt: String, source: Data? = nil, markup: Data? = nil, size: String, kind: ImageFiles.Kind) {
        guard !running else { return }
        message = nil
        do {
            guard let key = try APIKeyStore.load() else {
                showSettings = true
                return
            }
            running = true
            Task {
                defer { running = false }
                do {
                    let image = try await OpenAIImages().create(prompt: prompt, source: source, markup: markup, size: size, key: key)
                    data = image
                    do {
                        try ImageFiles.store(image, kind: kind)
                    } catch {
                        message = "图片已生成，写入本地历史失败。你仍可保存到相册。"
                    }
                } catch {
                    message = error.localizedDescription
                }
            }
        } catch {
            message = error.localizedDescription
        }
    }

    func clear() {
        guard !running else { return }
        data = nil
        message = nil
    }
}
