import SwiftUI

struct AgeAlbumView: View {
    private struct Preview {
        let age: Int
        let data: Data
    }

    @AppStorage("ageAlbum.currentAge") private var ageText = ""
    @State private var photo: Data?
    @State private var loadingPhoto = false
    @State private var position = AgeAlbumTimeline.midpoint
    @State private var versions: [Int: URL] = [:]
    @State private var preview: Preview?
    @State private var job = ImageJob()
    @FocusState private var editingAge: Bool

    init(photo: Data?) {
        _photo = State(initialValue: photo)
    }

    private var currentAge: Int? {
        guard let age = Int(ageText), AgeAlbumTimeline.supportedAges.contains(age) else { return nil }
        return age
    }

    private var targetAge: Int? {
        currentAge.map { AgeAlbumTimeline.age(at: position, currentAge: $0) }
    }

    var body: some View {
        StarPage {
            VStack(alignment: .leading, spacing: 18) {
                PhotoInputView(photo: $photo, loading: $loadingPhoto, showsPreview: false)
                if let photo, let original = UIImage(data: photo) {
                    currentAgeInput
                    if let currentAge, let targetAge {
                        timeline(currentAge: currentAge, targetAge: targetAge)
                    }
                    if let preview, preview.age == targetAge {
                        Text("AI 年龄想象 · \(preview.age) 岁")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(StarStyle.accent)
                        GeneratedImageView(data: preview.data, original: photo, useComparisonSlider: true)
                            .id(preview.age)
                    } else {
                        Image(uiImage: original)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: 320)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            .accessibilityLabel("原图")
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
        .onChange(of: photo) { resetAlbum() }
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

            if targetAge != currentAge && preview?.age != targetAge {
                Button("生成 \(targetAge) 岁", action: generate)
                    .buttonStyle(StarButtonStyle())
                    .disabled(loadingPhoto)
                    .accessibilityIdentifier("age.generate")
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

    private func generate() {
        guard !job.running, !loadingPhoto, let photo, let raster = UIImage(data: photo)?.cgImage,
              let currentAge, let targetAge, targetAge != currentAge else { return }
        editingAge = false
        job.start(
            prompt: AgeAlbumTimeline.prompt(currentAge: currentAge, targetAge: targetAge),
            source: photo, size: ImageFiles.editOutputSize(for: raster), kind: .edited
        ) { data, file in
            versions[targetAge] = file
            preview = Preview(age: targetAge, data: data)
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
        versions = [:]
        preview = nil
        job.clear()
    }
}
