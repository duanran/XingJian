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
        run(prompts: [prompt], source: source, markup: markup, size: size, saveAs: kind) { _, image, file in
            onResult?(image, file)
        }
    }

    func prepareEdits(
        prompts: [String], source: Data, size: String, onResult: @escaping (Int, Data) -> Void
    ) {
        run(prompts: prompts, source: source, markup: nil, size: size, saveAs: nil) { index, image, _ in
            onResult(index, image)
        }
    }

    private func run(
        prompts: [String], source: Data?, markup: Data?, size: String, saveAs kind: ImageFiles.Kind?,
        onResult: @escaping (Int, Data, URL?) -> Void
    ) {
        guard !running, !prompts.isEmpty else { return }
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
                    let images = OpenAIImages()
                    for (index, prompt) in prompts.enumerated() {
                        let image = try await images.create(prompt: prompt, source: source, markup: markup, size: size, key: key)
                        var file: URL?
                        if let kind {
                            data = image
                            do {
                                file = try ImageFiles.store(image, kind: kind)
                            } catch {
                                message = "图片已生成，写入本地历史失败。你仍可保存到相册。"
                            }
                        }
                        onResult(index, image, file)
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
