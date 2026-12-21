import Foundation
import ImageIO

struct OpenAIImages {
    static let model = "gpt-image-2.6-flare"

    private let session: URLSession

    init(session: URLSession = URLSession(configuration: .ephemeral)) {
        self.session = session
    }

    func create(prompt: String, source: Data?, markup: Data? = nil, size: String, key: String) async throws -> Data {
        let request = try request(prompt: prompt, source: source, markup: markup, size: size, key: key)
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            throw ImageError.network(error.code)
        }
        try Task.checkCancellation()
        guard let response = response as? HTTPURLResponse else { throw ImageError.invalidResponse }
        guard (200..<300).contains(response.statusCode) else { throw ImageError.http(response.statusCode) }
        guard let decoded = try? JSONDecoder().decode(Response.self, from: data),
              let encoded = decoded.data.first?.b64_json,
              let image = Data(base64Encoded: encoded),
              let source = CGImageSourceCreateWithData(image as CFData, nil),
              CGImageSourceGetCount(source) > 0 else {
            throw ImageError.invalidResponse
        }
        return image
    }

    func request(prompt: String, source: Data?, markup: Data? = nil, size: String, key: String) throws -> URLRequest {
        guard markup == nil || source != nil else { throw ImageError.missingMarkupSource }
        let endpoint = source == nil ? "generations" : "edits"
        var request = URLRequest(
            url: URL(string: "https://api.openai.com/v1/images/\(endpoint)")!,
            cachePolicy: .reloadIgnoringLocalCacheData,
            timeoutInterval: 240
        )
        request.httpMethod = "POST"
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")

        let fields = [
            "model": Self.model, "prompt": prompt, "size": size,
            "quality": "medium", "output_format": "png"
        ]
        if let source {
            let boundary = UUID().uuidString
            var body = Data()
            for name in fields.keys.sorted() {
                let field = "--\(boundary)\r\nContent-Disposition: form-data; name=\"\(name)\"\r\n\r\n\(fields[name, default: ""])\r\n"
                body.append(Data(field.utf8))
            }
            func attach(_ data: Data, name: String, filename: String, contentType: String) {
                let header = "--\(boundary)\r\nContent-Disposition: form-data; name=\"\(name)\"; filename=\"\(filename)\"\r\nContent-Type: \(contentType)\r\n\r\n"
                body.append(Data(header.utf8))
                body.append(data)
                body.append(Data("\r\n".utf8))
            }
            attach(source, name: "image", filename: "reference.jpg", contentType: "image/jpeg")
            if let markup {
                attach(markup, name: "markup", filename: "annotation.png", contentType: "image/png")
            }
            body.append(Data("--\(boundary)--\r\n".utf8))
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            request.httpBody = body
        } else {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: fields)
        }
        return request
    }

    private struct Response: Decodable {
        struct Item: Decodable { let b64_json: String? }
        let data: [Item]
    }

    enum ImageError: LocalizedError {
        case missingKey, missingMarkupSource, invalidResponse, http(Int), network(URLError.Code)

        var errorDescription: String? {
            switch self {
            case .missingKey: "请先在设置中录入项目 API Key。"
            case .missingMarkupSource: "上传圈选标注时需要先选择原图。"
            case .invalidResponse: "没有收到可打开的图片，请重试。"
            case .http(401): "图像服务未接受这个 API Key，请检查设置。"
            case .http(403): "当前项目或网络无法访问图像服务，请检查模型权限与网络。"
            case .http(429): "请求受到限制，请检查项目额度或稍后重试。"
            case .http(400): "图像服务未接受这次请求，请检查图片或修改提示词。"
            case .http(let status): "图像请求失败（HTTP \(status)）。"
            case .network(.notConnectedToInternet): "设备未连接互联网，请检查网络后重试。"
            case .network(.dataNotAllowed): "此 App 无法使用网络，请检查联网权限。"
            case .network(.timedOut): "图像请求超时，请稍后重试。"
            case .network(.cancelled): "图像请求已取消。"
            case .network(let code): "无法连接图像服务（网络错误 \(code.rawValue)），请稍后重试。"
            }
        }
    }
}
