import SwiftUI

struct QuizResultView: View {
    let report: HistoricalReport
    let revise: () -> Void
    @State private var job = ImageJob()

    var body: some View {
        StarPage {
            portraitMatch

            reportCard("你的性格特点", findings: report.personality.findings) {
                Divider()
                Text(report.personality.sceneEvidence)
                    .font(.subheadline)
                    .foregroundStyle(StarStyle.secondary)
            }

            reportCard("爱情观", findings: report.love) { EmptyView() }

            reportCard("财运与金钱习惯", findings: report.money) {
                Divider()
                Text("财运 · 星象娱乐")
                    .font(.subheadline.weight(.semibold))
                Text(report.moneyFortune)
                    .font(.subheadline)
                    .foregroundStyle(StarStyle.secondary)
            }

            VStack(alignment: .leading, spacing: 8) {
                sectionTitle("相处提醒")
                Text(report.relationshipReminder)
                    .font(.subheadline)
                    .accessibilityIdentifier("result.relationshipReminder")
            }

            Button("返回修改答案", action: revise)
                .frame(maxWidth: .infinity, minHeight: 44)
                .disabled(job.running)
                .accessibilityIdentifier("result.revise")
        }
        .navigationBarBackButtonHidden(job.running)
        .sheet(isPresented: $job.showSettings) { APISettingsView() }
    }

    private var portraitMatch: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("你匹配到")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(StarStyle.accent)
            Text(report.figure.name)
                .font(.system(.largeTitle, design: .serif, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("result.historicalFigure")
            Text("\(report.figure.era) · \(report.figure.gender.title) · \(report.figure.theme)")
                .font(.subheadline.weight(.medium))
            Text(report.figure.biography)
                .font(.subheadline)
            if let source = URL(string: report.figure.source) {
                Link("查看人物资料", destination: source)
                    .font(.subheadline)
            }
            Text(report.rationale)
                .font(.subheadline)
                .accessibilityIdentifier("result.matchRationale")
            Text("人物配对结合情境作答和星座意象，用于自我探索。")
                .font(.footnote)
                .foregroundStyle(StarStyle.secondary)
            PortraitView(report: report, job: job)
                .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
    }

    private func reportCard<Footer: View>(
        _ title: String, findings: [QuizResult.Finding], @ViewBuilder footer: () -> Footer
    ) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            sectionTitle(title)
            ForEach(findings) { finding in
                VStack(alignment: .leading, spacing: 5) {
                    Text(finding.id)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(StarStyle.accent)
                    Text(finding.description)
                        .font(.subheadline.weight(.medium))
                    Text(finding.evidence)
                        .font(.footnote)
                        .foregroundStyle(StarStyle.secondary)
                        .accessibilityIdentifier("result.evidence.\(finding.id)")
                }
            }
            footer()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 16))
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.title3.bold()).accessibilityAddTraits(.isHeader)
    }
}
