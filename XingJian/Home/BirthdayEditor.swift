import SwiftUI

struct BirthdayEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var month: Int
    @State private var day: Int
    @State private var override: Int
    let save: (Int, Int, Int) -> Void

    init(month: Int, day: Int, override: Int, save: @escaping (Int, Int, Int) -> Void) {
        _month = State(initialValue: max(month, 1))
        _day = State(initialValue: max(day, 1))
        _override = State(initialValue: override)
        self.save = save
    }

    private var lastDay: Int {
        [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][month - 1]
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("出生月日") {
                    Picker("月份", selection: $month) {
                        ForEach(1...12, id: \.self) { Text("\($0) 月").tag($0) }
                    }
                    Picker("日期", selection: $day) {
                        ForEach(1...lastDay, id: \.self) { Text("\($0) 日").tag($0) }
                    }
                }
                Section {
                    Picker("星座", selection: $override) {
                        Text("自动 · \(Zodiac.from(month: month, day: day).name)").tag(-1)
                        ForEach(Zodiac.allCases) { Text($0.name).tag($0.rawValue) }
                    }
                } footer: {
                    Text("如果生日在星座交界日，可以手动选择星座。")
                }
            }
            .navigationTitle("生日与星座")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: month) {
                day = min(day, lastDay)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save(month, day, override)
                        dismiss()
                    }
                    .accessibilityIdentifier("birthday.save")
                }
            }
        }
    }
}
