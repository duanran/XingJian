import SwiftUI

struct CircleEditView: View {
    @State private var photo: Data?
    @State private var preview: UIImage?
    @State private var loading = false
    @State private var strokes: [[CGPoint]] = []
    @State private var preset = CircleEditPreset.hair
    @State private var option: String?
    @State private var input = ""
    @State private var job = ImageJob()
    @FocusState private var editingInput: Bool

    init(photo: Data?) {
        _photo = State(initialValue: photo)
        _preview = State(initialValue: photo.flatMap { UIImage(data: $0) })
    }

    private var text: String { input.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var ready: Bool {
        preview?.cgImage != nil && !strokes.isEmpty && !loading && !job.running
            && (!text.isEmpty || option != nil)
    }

    var body: some View {
        StarPage {
            if let result = job.data, let photo {
                GeneratedImageView(data: result, original: photo, useComparisonSlider: true)
                Button("沿用原图和圈选，再改一次") { job.clear() }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .accessibilityIdentifier("circle.retry")
            } else {
                editor
                    .disabled(job.running)
            }
            ImageJobStatus(job: job)
        }
        .dismissKeyboardOnOutsideTap(whileEditing: editingInput) { editingInput = false }
        .navigationTitle("圈一下就改")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(job.running)
        .sheet(isPresented: $job.showSettings) { APISettingsView() }
        .onChange(of: photo) {
            preview = photo.flatMap { UIImage(data: $0) }
            strokes = []
            job.clear()
        }
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 14) {
            PhotoInputView(photo: $photo, loading: $loading, showsPreview: false)
            if let preview {
                Picker("改造部位", selection: $preset) {
                    ForEach(CircleEditPreset.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .onChange(of: preset) {
                    option = nil
                    input = ""
                }
                .accessibilityIdentifier("circle.preset")

                Text(preset.drawingHint)
                    .font(.subheadline)
                    .foregroundStyle(StarStyle.secondary)
                CircleMarkupCanvas(photo: preview, strokes: $strokes)
                HStack {
                    Text(strokes.isEmpty ? "还没有圈选" : "已标注 \(strokes.count) 笔")
                        .font(.footnote)
                        .foregroundStyle(StarStyle.secondary)
                        .accessibilityIdentifier("circle.markupStatus")
                    Spacer()
                    Button("撤销") {
                        if !strokes.isEmpty { strokes.removeLast() }
                    }
                        .disabled(strokes.isEmpty)
                        .accessibilityIdentifier("circle.undo")
                    Button("清除") { strokes = [] }
                        .disabled(strokes.isEmpty)
                }

                if !preset.options.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(preset.options, id: \.self) { item in
                                Button(item) {
                                    option = item
                                    input = ""
                                }
                                .buttonStyle(.bordered)
                                .tint(option == item ? StarStyle.accent : StarStyle.secondary)
                                .accessibilityAddTraits(option == item ? .isSelected : [])
                            }
                        }
                    }
                }

                TextField(preset.textHint, text: $input, axis: .vertical)
                    .lineLimit(2...4)
                    .padding(12)
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))
                    .focused($editingInput)
                    .onChange(of: input) {
                        if !text.isEmpty { option = nil }
                    }
                    .accessibilityIdentifier("circle.prompt")
                Text("生成时会将原图和圈选标注发给 OpenAI。")
                    .font(.footnote)
                    .foregroundStyle(StarStyle.secondary)
                Button("生成改造图", action: generate)
                    .buttonStyle(StarButtonStyle())
                    .disabled(!ready)
                    .opacity(ready ? 1 : 0.5)
                    .accessibilityIdentifier("circle.generate")
            } else {
                Text("选一张照片，就可以圈出想改的地方。")
                    .font(.subheadline)
                    .foregroundStyle(StarStyle.secondary)
            }
        }
    }

    private func generate() {
        guard ready, let photo, let raster = preview?.cgImage else { return }
        editingInput = false
        let markup = CircleMarkup.png(strokes: strokes, image: raster)
        let prompt = """
        粉色手绘线用来指出想编辑的区域或对象。\(preset.instruction(option: option, text: text))
        尽量保留与此要求无关的区域和原有构图。成图中去掉所有粉色标注线。
        """
        job.start(prompt: prompt, source: photo, markup: markup, size: ImageFiles.editOutputSize(for: raster), kind: .edited)
    }
}
