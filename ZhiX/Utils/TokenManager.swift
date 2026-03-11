import Foundation
import Security

final class TokenManager {
    static let shared = TokenManager()
    private init() {}

    private let service = "com.zhix.club"
    private let tokenAccount = "auth_token"
    private let userAccount = "current_user"

    var token: String? {
        get { keychainRead(account: tokenAccount) }
        set {
            if let value = newValue {
                keychainWrite(account: tokenAccount, value: value)
            } else {
                keychainDelete(account: tokenAccount)
            }
        }
    }

    var isTokenValid: Bool {
        guard let token = token else { return false }
        let parts = token.split(separator: ".")
        guard parts.count == 3,
              let payloadData = base64Decode(String(parts[1])),
              let payload = try? JSONSerialization.jsonObject(with: payloadData) as? [String: Any],
              let exp = payload["exp"] as? TimeInterval else { return false }
        return Date(timeIntervalSince1970: exp) > Date().addingTimeInterval(60)
    }

    func saveUser(_ user: User) {
        if let data = try? JSONEncoder().encode(user) {
            keychainWriteData(account: userAccount, data: data)
        }
    }

    func loadUser() -> User? {
        guard let data = keychainReadData(account: userAccount) else { return nil }
        return try? JSONDecoder().decode(User.self, from: data)
    }

    func clearAll() {
        keychainDelete(account: tokenAccount)
        keychainDelete(account: userAccount)
    }

    // MARK: - Keychain helpers

    private func keychainWrite(account: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }
        keychainWriteData(account: account, data: data)
    }

    private func keychainWriteData(account: String, data: Data) {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ]
        SecItemDelete(query as CFDictionary)
        let attrs: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecValueData: data,
            kSecAttrAccessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        SecItemAdd(attrs as CFDictionary, nil)
    }

    private func keychainRead(account: String) -> String? {
        guard let data = keychainReadData(account: account) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func keychainReadData(account: String) -> Data? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess else { return nil }
        return result as? Data
    }

    private func keychainDelete(account: String) {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ]
        SecItemDelete(query as CFDictionary)
    }

    private func base64Decode(_ string: String) -> Data? {
        var s = string.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        let remainder = s.count % 4
        if remainder > 0 { s += String(repeating: "=", count: 4 - remainder) }
        return Data(base64Encoded: s)
    }
}
