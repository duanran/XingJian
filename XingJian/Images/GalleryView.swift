import SwiftUI

struct GalleryView: View {
    @State private var entries: [ImageFiles.Entry] = []
    @State private var errorMessage: String?

    var body: some View {
        Group {
            if let errorMessage {
                ContentUnavailableView("无法读取历史", systemImage: "photo.badge.exclamationmark",
                                       description: Text(errorMessage))
            } else if entries.isEmpty {
                ContentUnavailableView("还没有作品", systemImage: "photo.stack",
                                       description: Text("生成成功的图片会保存在这里。"))
            } else {
                List(entries) { entry in
                    NavigationLink {
                        GalleryEntryView(entry: entry)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.title).font(.headline)
                            Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("作品历史")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            do {
                entries = try ImageFiles.entries()
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

private struct GalleryEntryView: View {
    let entry: ImageFiles.Entry
    @State private var data: Data?

    var body: some View {
        StarPage {
            if let data {
                GeneratedImageView(data: data)
            } else {
                Text("无法打开此作品。")
            }
        }
        .navigationTitle(entry.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            data = try? Data(contentsOf: entry.id, options: .mappedIfSafe)
        }
    }
}
