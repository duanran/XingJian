import Foundation
import Security

enum APIKeyStore {
    private static let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "com.xingjian.personal.openai",
        kSecAttrAccount as String: "project-key",
        kSecAttrSynchronizable as String: false
    ]

    static func load() throws -> String? {
        var request = query
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        try check(status)
        guard let data = result as? Data, let key = String(data: data, encoding: .utf8) else {
            throw KeyError.store
        }
        return key
    }

    static func save(_ input: String) throws {
        let value = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty, value.utf8.allSatisfy({ (33...126).contains($0) }) else {
            throw KeyError.invalid
        }
        let data = Data(value.utf8)
        let change = [kSecValueData as String: data]
        let status = SecItemUpdate(query as CFDictionary, change as CFDictionary)
        if status == errSecItemNotFound {
            var item = query
            item[kSecValueData as String] = data
            item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            try check(SecItemAdd(item as CFDictionary, nil))
        } else {
            try check(status)
        }
    }

    static func remove() throws {
        let status = SecItemDelete(query as CFDictionary)
        if status != errSecItemNotFound { try check(status) }
    }

    private static func check(_ status: OSStatus) throws {
        guard status == errSecSuccess else { throw KeyError.store }
    }

    enum KeyError: LocalizedError {
        case invalid
        case store

        var errorDescription: String? {
            switch self {
            case .invalid: "请输入完整的项目 API Key。"
            case .store: "暂时无法访问钥匙串，请解锁设备后重试。"
            }
        }
    }
}
