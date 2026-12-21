import SwiftUI

struct StudioView: View {
    @State private var textOnly = false
    @State private var photo: Data?
    @State private var loadingPhoto = false
    @State private var theme = PhotoTheme.anime
    @State private var prompt = ""
    @State private var job = ImageJob()
    @FocusState private var editingInput: Bool

    private var customText: String { prompt.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var canGenerate: Bool {
        if job.running { return false }
        if textOnly { return !customText.isEmpty }
        return photo != nil && !loadingPhoto && (theme != .custom || !customText.isEmpty)
    }

    var body: some View {
        StarPage {
            if let output = job.data {
                GeneratedImageView(data: output, original: textOnly ? nil : photo)
                Button(textOnly ? "继续创作" : "保留原图，再改一次") { job.clear() }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .accessibilityIdentifier("studio.continue")
            } else {
                composer
            }
            ImageJobStatus(job: job)
        }
        .dismissKeyboardOnOutsideTap(whileEditing: editingInput) { editingInput = false }
        .navigationTitle("照片改造")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(job.running)
        .sheet(isPresented: $job.showSettings) { APISettingsView() }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 18) {
            Picker("创作方式", selection: $textOnly) {
                Text("改造照片").tag(false)
                Text("仅用文字").tag(true)
            }
            .pickerStyle(.segmented)
            .disabled(loadingPhoto)
            .accessibilityIdentifier("studio.mode")

            if !textOnly {
                editEntry("圈一下就改", detail: "圈头发、上衣或背景，改你选中的地方。",
                          icon: "pencil.tip.crop.circle", id: "studio.circleEdit") {
                    CircleEditView(photo: photo)
                }
                editEntry("年龄相册", detail: "从 13 岁到 80 岁，看看不同年龄的自己。",
                          icon: "clock.arrow.circlepath", id: "studio.ageAlbum") {
                    AgeAlbumView(photo: photo)
                }

                editEntry("试妆镜", detail: "试妆、换发型、戴耳饰，看看搭在一起的效果。",
                          icon: "sparkles", id: "studio.makeup") {
                    MakeupStudioView(photo: photo)
                }

                PhotoInputView(photo: $photo, loading: $loadingPhoto)

                Picker("改造主题", selection: $theme) {
                    Section("亚洲写真") {
                        ForEach(PhotoTheme.asian) { Text($0.rawValue).tag($0) }
                    }
                    Section("欧美写真") {
                        ForEach(PhotoTheme.western) { Text($0.rawValue).tag($0) }
                    }
                    Section("插画与复古") {
                        ForEach(PhotoTheme.classic) { Text($0.rawValue).tag($0) }
                    }
                    Text(PhotoTheme.custom.rawValue).tag(PhotoTheme.custom)
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("studio.theme")
            }

            TextField(
                textOnly || theme == .custom ? "描述你想要的画面" : "补充要求（可选）",
                text: $prompt, axis: .vertical
            )
            .lineLimit(3...7)
            .padding(12)
            .background(.white, in: RoundedRectangle(cornerRadius: 14))
            .focused($editingInput)
            .accessibilityIdentifier("studio.prompt")

            if !textOnly {
                Text("请使用有权处理的照片。开始生成后，参考图会发送至图像服务进行本次编辑。")
                    .font(.footnote)
                    .foregroundStyle(StarStyle.secondary)
            }

            Button(textOnly ? "生成图片" : "生成改造图") {
                guard canGenerate else { return }
                editingInput = false
                let editPrompt = ["保留参考照片中的主要人物或物件。", theme.prompt, customText]
                    .filter { !$0.isEmpty }.joined(separator: "\n")
                job.start(
                    prompt: textOnly ? customText : editPrompt,
                    source: textOnly ? nil : photo,
                    size: "1024x1024",
                    kind: textOnly ? .text : .edited
                )
            }
            .buttonStyle(StarButtonStyle())
            .disabled(!canGenerate)
            .opacity(canGenerate ? 1 : 0.5)
            .accessibilityIdentifier("studio.generate")
        }
        .disabled(job.running)
    }

    private func editEntry<Destination: View>(
        _ title: String, detail: String, icon: String, id: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink(destination: destination) {
            HStack {
                Image(systemName: icon)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(StarStyle.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .accessibilityHidden(true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .disabled(loadingPhoto)
        .accessibilityIdentifier(id)
    }

}
