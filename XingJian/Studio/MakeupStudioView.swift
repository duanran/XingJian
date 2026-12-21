import SwiftUI

struct MakeupStudioView: View {
    private struct Result {
        let look: MakeupLook
        let image: Data
    }

    @State private var photo: Data?
    @State private var loadingPhoto = false
    @State private var look = MakeupLook()
    @State private var result: Result?
    @State private var showingResult = false
    @State private var job = ImageJob()

    private let columns = [GridItem(.adaptive(minimum: 140), spacing: 10)]

    init(photo: Data?) {
        _photo = State(initialValue: photo)
    }

    var body: some View {
        StarPage {
            if showingResult, let result, let photo {
                Text(result.look.title)
                    .font(.title3.weight(.semibold))
                    .accessibilityIdentifier("makeup.result.look")
                GeneratedImageView(data: result.image, original: photo, useComparisonSlider: true)
                Button("调整搭配") { showingResult = false }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .accessibilityIdentifier("makeup.adjust")
            } else {
                composer
                    .disabled(job.running)
            }
            ImageJobStatus(job: job)
        }
        .navigationTitle("试妆镜")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(job.running)
        .sheet(isPresented: $job.showSettings) { APISettingsView() }
        .onChange(of: photo) {
            result = nil
            showingResult = false
            job.clear()
        }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("选一张清晰的单人正脸照。试戴耳饰时，照片里最好能看到耳朵。")
                .font(.subheadline)
                .foregroundStyle(StarStyle.secondary)
            PhotoInputView(photo: $photo, loading: $loadingPhoto)

            Text("妆容").font(.headline).accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                ForEach(MakeupLook.Makeup.allCases) { style in
                    makeupOption(style)
                }
            }

            Picker("发型", selection: $look.hair) {
                ForEach(MakeupLook.Hair.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.menu)
            .accessibilityIdentifier("makeup.hair")

            Picker("耳饰", selection: $look.earrings) {
                ForEach(MakeupLook.Earrings.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.menu)
            .accessibilityIdentifier("makeup.earrings")

            if result?.look == look {
                Button("查看上一次试妆") { showingResult = true }
                    .buttonStyle(StarButtonStyle())
            } else {
                Text("生成时会将参考照片发送至图像服务。")
                    .font(.footnote)
                    .foregroundStyle(StarStyle.secondary)
                Button("试这个造型", action: generate)
                    .buttonStyle(StarButtonStyle())
                    .disabled(photo == nil || loadingPhoto || !look.changed)
                    .accessibilityIdentifier("makeup.generate")
            }
        }
    }

    private func makeupOption(_ item: MakeupLook.Makeup) -> some View {
        let selected = look.makeup == item
        return Button {
            look.makeup = item
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.rawValue).font(.subheadline.weight(.semibold))
                Text(item.detail).font(.caption).foregroundStyle(StarStyle.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 55, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(selected ? StarStyle.accent.opacity(0.12) : .white,
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(StarStyle.accent.opacity(selected ? 0.65 : 0), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.rawValue)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func generate() {
        guard let photo, !loadingPhoto, look.changed, !job.running else { return }
        let submittedLook = look
        let change = result.flatMap { submittedLook.singleChange(from: $0.look) }
        do {
            let source: Data
            if change != nil, let result {
                source = try ImageFiles.preparePhoto(result.image)
            } else {
                source = photo
            }
            guard let raster = UIImage(data: source)?.cgImage else {
                throw ImageFiles.FileError.unreadable
            }
            job.start(
                prompt: submittedLook.prompt(singleChange: change),
                source: source, size: ImageFiles.editOutputSize(for: raster), kind: .edited
            ) { data, _ in
                result = Result(look: submittedLook, image: data)
                showingResult = true
            }
        } catch {
            job.message = error.localizedDescription
        }
    }
}
