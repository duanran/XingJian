import SwiftUI

struct PortraitView: View {
    let report: HistoricalReport
    let job: ImageJob

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let data = job.data {
                Text("AI 写实历史人物肖像")
                    .font(.footnote)
                    .foregroundStyle(StarStyle.secondary)
                GeneratedImageView(data: data)
            }

            Button(job.data == nil ? "生成\(report.figure.name)的画像" : "重新生成画像") {
                job.start(prompt: report.portraitPrompt, size: "1024x1536", kind: .portrait)
            }
            .buttonStyle(StarButtonStyle())
            .disabled(job.running)
            .accessibilityIdentifier("portrait.generate")
            ImageJobStatus(job: job)
        }
    }
}
