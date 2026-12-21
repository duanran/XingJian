import SwiftUI

struct AgeAlbumView: View {
    private struct Preview {
        let age: Int
        let data: Data
    }

    @AppStorage("ageAlbum.currentAge") private var ageText = ""
    @State private var photo: Data?
    @State private var original: UIImage?
    @State private var anchors: [Int: UIImage] = [:]
    @State private var showingFormal = false
    @State private var loadingPhoto = false
    @State private var position = AgeAlbumTimeline.midpoint
    @State private var versions: [Int: URL] = [:]
    @State private var preview: Preview?
    @State private var job = ImageJob()
    @FocusState private var editingAge: Bool

    init(photo: Data?) {
        _photo = State(initialValue: photo)
        _original = State(initialValue: photo.flatMap { UIImage(data: $0) })
    }

    private var currentAge: Int? {
        guard let age = Int(ageText), AgeAlbumTimeline.supportedAges.contains(age) else { return nil }
        return age
    }

    private var targetAge: Int? {
        currentAge.map { AgeAlbumTimeline.age(at: position, currentAge: $0) }
    }

    private var missingAnchors: [Int] {
        [AgeAlbumTimeline.youngest, AgeAlbumTimeline.oldest].filter { anchors[$0] == nil }
    }

    var body: some View {
        StarPage {
            VStack(alignment: .leading, spacing: 18) {
                PhotoInputView(photo: $photo, loading: $loadingPhoto, showsPreview: false)
                if let photo, let original {
                    currentAgeInput
                    if let currentAge, let targetAge {
                        timeline(currentAge: currentAge, targetAge: targetAge)
                    }
                    if showingFormal, let preview, preview.age == targetAge {
                        Text("AI 年龄想象 · \(preview.age) 岁")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(StarStyle.accent)
                        GeneratedImageView(data: preview.data, original: photo, useComparisonSlider: true)
                            .id(preview.age)
                    } else {
                        if !anchors.isEmpty {
                            Text("本地过渡预览")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(StarStyle.secondary)
                        }
                        AgeBlendPreview(original: original, young: anchors[AgeAlbumTimeline.youngest],
                                        old: anchors[AgeAlbumTimeline.oldest], position: position)
                    }
                } else {
                    Text("选一张单人照片。设置当前年龄后，就能看看其他年龄的样子。")
                        .font(.subheadline)
                        .foregroundStyle(StarStyle.secondary)
                }
            }
            .disabled(job.running)
            ImageJobStatus(job: job)
        }
        .navigationTitle("年龄相册")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(job.running)
        .dismissKeyboardOnOutsideTap(whileEditing: editingAge) { editingAge = false }
        .sheet(isPresented: $job.showSettings) { APISettingsView() }
        .onChange(of: photo) {
            original = photo.flatMap { UIImage(data: $0) }
            resetAlbum()
        }
        .onChange(of: position) { showingFormal = false }
        .onChange(of: currentAge) { resetAlbum() }
        .onChange(of: targetAge) { showSavedVersion() }
    }

    private var currentAgeInput: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("当前年龄")
                    .font(.headline)
                Spacer()
                TextField("13–80", text: $ageText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 84)
                    .padding(10)
                    .background(.white, in: RoundedRectangle(cornerRadius: 10))
                    .focused($editingAge)
                    .accessibilityLabel("当前年龄")
                    .accessibilityIdentifier("age.current")
                    .onChange(of: ageText) { _, text in
                        let digits = text.compactMap(\.wholeNumberValue).prefix(2).map(String.init).joined()
                        if ageText != digits { ageText = digits }
                    }
                Text("岁").foregroundStyle(StarStyle.secondary)
            }
            if !ageText.isEmpty && currentAge == nil {
                Text("请输入 13 至 80 岁之间的年龄。")
                    .font(.footnote)
                    .foregroundStyle(StarStyle.secondary)
            }
        }
    }

    private func timeline(currentAge: Int, targetAge: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(targetAge == currentAge ? "现在的我 · \(currentAge) 岁" : "看看 \(targetAge) 岁的我")
                .font(.title3.weight(.semibold))
                .accessibilityIdentifier("age.target")

            Slider(value: $position) { Text("选择目标年龄") }
                .accessibilityValue("\(targetAge) 岁")
                .accessibilityIdentifier("age.timeline")

            HStack {
                timelineTick("\(AgeAlbumTimeline.youngest) 岁", position: 0, id: "age.youngest")
                Spacer()
                timelineTick("现在", position: AgeAlbumTimeline.midpoint, id: "age.now")
                Spacer()
                timelineTick("\(AgeAlbumTimeline.oldest) 岁", position: 1, id: "age.oldest")
            }

            if !missingAnchors.isEmpty {
                let label = anchors.isEmpty ? "准备年龄预览" : "继续准备年龄预览"
                Button(label, action: preparePreview)
                    .buttonStyle(StarButtonStyle())
                    .disabled(loadingPhoto)
                    .accessibilityIdentifier("age.prepare")
                Text("首次生成 13 岁和 80 岁的预览图。准备好以后，拖动滑杆可在手机上实时预览。")
                    .font(.footnote)
                    .foregroundStyle(StarStyle.secondary)
            }

            if targetAge != currentAge && !showingFormal {
                Button(preview?.age == targetAge ? "查看 \(targetAge) 岁正式照片" : "生成 \(targetAge) 岁正式照片") {
                    if preview?.age == targetAge {
                        showingFormal = true
                    } else {
                        generate()
                    }
                }
                .buttonStyle(StarButtonStyle())
                .disabled(loadingPhoto)
                .accessibilityIdentifier("age.generate")
            }

            if !missingAnchors.isEmpty || (targetAge != currentAge && preview?.age != targetAge) {
                Text("生成时会将这张照片发给 OpenAI。")
                    .font(.footnote)
                    .foregroundStyle(StarStyle.secondary)
            }
        }
    }

    private func timelineTick(_ label: String, position: Double, id: String) -> some View {
        Button { self.position = position } label: {
            Text(label)
                .font(.footnote.weight(.medium))
                .frame(minWidth: 44, minHeight: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(StarStyle.secondary)
        .accessibilityIdentifier(id)
    }

    private func preparePreview() {
        guard !job.running, !loadingPhoto, let photo, let raster = original?.cgImage, let currentAge else { return }
        let ages = missingAnchors
        guard !ages.isEmpty else { return }
        editingAge = false
        showingFormal = false
        job.prepareEdits(
            prompts: ages.map { AgeAlbumTimeline.prompt(currentAge: currentAge, targetAge: $0) },
            source: photo, size: ImageFiles.editOutputSize(for: raster)
        ) { index, data in
            anchors[ages[index]] = UIImage(data: data)
        }
    }

    private func generate() {
        guard !job.running, !loadingPhoto, let photo, let raster = original?.cgImage,
              let currentAge, let targetAge, targetAge != currentAge else { return }
        editingAge = false
        job.start(
            prompt: AgeAlbumTimeline.prompt(currentAge: currentAge, targetAge: targetAge),
            source: photo, size: ImageFiles.editOutputSize(for: raster), kind: .edited
        ) { data, file in
            versions[targetAge] = file
            preview = Preview(age: targetAge, data: data)
            showingFormal = true
        }
    }

    private func showSavedVersion() {
        if !job.running { job.message = nil }
        guard let targetAge else { preview = nil; return }
        guard preview?.age != targetAge else { return }
        if let file = versions[targetAge], let data = try? Data(contentsOf: file, options: .mappedIfSafe) {
            preview = Preview(age: targetAge, data: data)
        } else {
            preview = nil
        }
    }

    private func resetAlbum() {
        position = AgeAlbumTimeline.midpoint
        anchors = [:]
        versions = [:]
        showingFormal = false
        preview = nil
        job.clear()
    }
}
