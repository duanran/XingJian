import SwiftUI

struct APISettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var input = ""
    @State private var hasKey = false
    @State private var issue: String?
    @FocusState private var editingInput: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("项目 API Key", text: $input)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($editingInput)
                        .submitLabel(.done)
                        .onSubmit { editingInput = false }
                        .accessibilityIdentifier("api.key")
                    if hasKey {
                        Label("钥匙串已有密钥", systemImage: "checkmark.circle")
                        Button("移除已保存的密钥", role: .destructive) {
                            do {
                                try APIKeyStore.remove()
                                hasKey = false
                            } catch {
                                issue = error.localizedDescription
                            }
                        }
                    }
                } footer: {
                    Text("密钥保存在当前设备的钥匙串。生图使用你自己的 OpenAI API 项目并按该项目计费。")
                }
            }
            .dismissKeyboardOnOutsideTap(whileEditing: editingInput) { editingInput = false }
            .navigationTitle("图像 API 设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                        .accessibilityIdentifier("api.close")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        do {
                            try APIKeyStore.save(input)
                            dismiss()
                        } catch {
                            issue = error.localizedDescription
                        }
                    }
                    .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("api.save")
                }
            }
            .task {
                do {
                    hasKey = try APIKeyStore.load() != nil
                } catch {
                    issue = error.localizedDescription
                }
            }
            .alert("密钥设置", isPresented: Binding(
                get: { issue != nil }, set: { if !$0 { issue = nil } }
            )) {
                Button("好", role: .cancel) { issue = nil }
            } message: {
                Text(issue ?? "")
            }
        }
    }
}
