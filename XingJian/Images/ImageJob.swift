import Foundation
import Observation

@MainActor
@Observable
final class ImageJob {
    private(set) var data: Data?
    private(set) var running = false
    var message: String?
    var showSettings = false

    func start(
        prompt: String, source: Data? = nil, markup: Data? = nil, size: String,
        kind: ImageFiles.Kind, onResult: ((Data, URL?) -> Void)? = nil
    ) {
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
                    let file: URL?
                    do {
                        file = try ImageFiles.store(image, kind: kind)
                    } catch {
                        file = nil
                        message = "图片已生成，写入本地历史失败。你仍可保存到相册。"
                    }
                    onResult?(image, file)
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
