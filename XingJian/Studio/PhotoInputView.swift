import AVFoundation
import PhotosUI
import SwiftUI

struct PhotoInputView: View {
    @Binding var photo: Data?
    @Binding var loading: Bool
    var showsPreview = true
    @State private var selected: PhotosPickerItem?
    @State private var showCamera = false
    @State private var issue: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if showsPreview, let photo, let preview = UIImage(data: photo) {
                Image(uiImage: preview)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .accessibilityLabel("原图预览")
            }

            HStack(spacing: 18) {
                Button { openCamera() } label: {
                    Label("拍一张", systemImage: "camera")
                }
                .accessibilityIdentifier("studio.camera")

                PhotosPicker(selection: $selected, matching: .images, photoLibrary: .shared()) {
                    Label("从相册选", systemImage: "photo")
                }
                .accessibilityIdentifier("studio.library")
            }
            .font(.subheadline.weight(.semibold))
            .disabled(loading)

            if loading { ProgressView("正在打开原图…") }
            if let issue {
                Text(issue).font(.footnote).foregroundStyle(.red)
            }
        }
        .task(id: selected) {
            guard let selected else { return }
            issue = nil
            loading = true
            defer { loading = false; self.selected = nil }
            do {
                guard let source = try await selected.loadTransferable(type: Data.self) else {
                    throw ImageFiles.FileError.unreadable
                }
                let prepared = try await Self.prepare(source)
                try Task.checkCancellation()
                photo = prepared
            } catch is CancellationError {
                return
            } catch {
                issue = error.localizedDescription
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { captured in
                showCamera = false
                guard let captured else { return }
                loading = true
                issue = nil
                Task {
                    defer { loading = false }
                    do { photo = try await Self.prepare(captured) }
                    catch { issue = error.localizedDescription }
                }
            }
            .ignoresSafeArea()
        }
    }

    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            issue = "此设备无法拍照，仍可从相册选图。"
            return
        }
        Task {
            let allowed = await AVCaptureDevice.requestAccess(for: .video)
            if allowed {
                issue = nil
                showCamera = true
            } else {
                issue = "请在 iOS 设置中允许星见使用相机。"
            }
        }
    }

    private static func prepare(_ source: Data) async throws -> Data {
        try await Task.detached(priority: .userInitiated) {
            try ImageFiles.preparePhoto(source)
        }.value
    }
}
