import SwiftUI

struct GeneratedImageView: View {
    let data: Data
    var original: Data?
    var useComparisonSlider = false
    @State private var showingOriginal = false
    @State private var saving = false
    @State private var message: String?

    private var displayed: Data { (showingOriginal ? original : nil) ?? data }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if useComparisonSlider, let original, let before = UIImage(data: original),
               let after = UIImage(data: data) {
                ImageComparisonView(original: before, edited: after)
            } else {
                defaultPreview
            }

            Button(saving ? "正在保存…" : "保存生成图到相册") {
                guard !saving else { return }
                saving = true
                Task {
                    defer { saving = false }
                    do {
                        try await ImageFiles.saveToPhotos(data)
                        message = "已保存到相册。"
                    } catch {
                        message = error.localizedDescription
                    }
                }
            }
            .buttonStyle(StarButtonStyle())
            .disabled(saving)
            .accessibilityIdentifier("image.save")
        }
        .alert("保存图片", isPresented: Binding(
            get: { message != nil }, set: { if !$0 { message = nil } }
        )) {
            Button("好", role: .cancel) { message = nil }
        } message: {
            Text(message ?? "")
        }
    }

    private var defaultPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            if original != nil {
                Picker("对比图片", selection: $showingOriginal) {
                    Text("生成图").tag(false)
                    Text("原图").tag(true)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("image.compare")
            }

            if let image = UIImage(data: displayed) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .accessibilityLabel(showingOriginal ? "原图" : "生成图")
                    .accessibilityIdentifier("image.result")
            } else {
                Text("无法打开图片。")
            }

        }
    }

}

struct ImageJobStatus: View {
    let job: ImageJob

    var body: some View {
        if job.running {
            ProgressView("正在生成图片…")
                .accessibilityIdentifier("image.running")
        }
        if let message = job.message {
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.red)
                .accessibilityIdentifier("image.status")
        }
    }
}
