import Foundation
import Observation
import CryptoKit
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif
#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

// MARK: - Where accounts and gardens are saved
//
// • Before Firebase is added to the project:
//     Accounts and each account's garden are saved on this iPhone only
//     (UserDefaults). Sign up / log in works, but only on the same phone.
//
// • After adding the Firebase package (FirebaseAuth + FirebaseFirestore)
//   and GoogleService-Info.plist:
//     Accounts → Firebase Authentication (email + password)
//     Garden   → Cloud Firestore, collection "users", one document per user:
//                users/{uid} = { name, garden (JSON text), updatedAt }
//     Logging in on another device downloads the garden from Firestore.
//
// Nothing else needs changing: this file switches automatically with #if canImport.

struct SproutAccount: Codable, Equatable {
    var id: String
    var email: String
    var name: String
    var isGuest: Bool
}

enum AccountError: LocalizedError {
    case missingName, invalidEmail, weakPassword, passwordsDontMatch, emailTaken, wrongDetails, network, needsCloud, other(String)

    var errorDescription: String? {
        switch self {
        case .missingName: return "Please add your name."
        case .invalidEmail: return "That email doesn’t look right."
        case .weakPassword: return "Use at least 6 characters for your password."
        case .passwordsDontMatch: return "The passwords don’t match. Type the same password twice."
        case .needsCloud: return "Password reset needs the online account system (Firebase)."
        case .emailTaken: return "There’s already an account with that email. Try logging in."
        case .wrongDetails: return "Incorrect details. Check your email and password."
        case .network: return "Couldn’t connect. Check your internet and try again."
        case .other(let message): return message
        }
    }

    /// Turns a Firebase error into a friendly message.
    static func from(_ error: Error) -> AccountError {
        if let known = error as? AccountError { return known }
        switch (error as NSError).code {
        case 17007: return .emailTaken
        case 17008: return .invalidEmail
        case 17026: return .weakPassword
        case 17009, 17011, 17004: return .wrongDetails
        case 17020: return .network
        default: return .other(error.localizedDescription)
        }
    }
}

@Observable
final class AccountService {

    private(set) var account: SproutAccount?

    @ObservationIgnored private weak var appState: AppState?
    @ObservationIgnored private var uploadTask: Task<Void, Never>?

    private static let accountKey = "sprout.account"
    private static let localAccountsKey = "sprout.localAccounts"

    /// True once the Firebase packages are added to the project.
    static var usesCloud: Bool {
        #if canImport(FirebaseAuth) && canImport(FirebaseFirestore)
        return true
        #else
        return false
        #endif
    }

    /// Shown to users so they know where their garden is saved.
    static var storageNote: String {
        usesCloud
            ? "Your garden is saved to your account, so you can log in on other devices."
            : "For now your account is saved on this iPhone only."
    }

    init() {
        if let saved = UserDefaults.standard.data(forKey: Self.accountKey) {
            account = try? JSONDecoder().decode(SproutAccount.self, from: saved)
        }
    }

    /// Call once when the app starts, so changes are backed up after each save.
    func connect(to appState: AppState) {
        self.appState = appState
        appState.onSave = { [weak self] data in
            self?.scheduleUpload(data)
        }
    }

    // MARK: - Sign up, log in, guest, log out

    func signUp(name: String, email: String, password: String, confirmPassword: String) async throws {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let email = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !name.isEmpty else { throw AccountError.missingName }
        guard email.contains("@"), email.contains(".") else { throw AccountError.invalidEmail }
        guard password.count >= 6 else { throw AccountError.weakPassword }
        guard password == confirmPassword else { throw AccountError.passwordsDontMatch }

        #if canImport(FirebaseAuth) && canImport(FirebaseFirestore)
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let change = result.user.createProfileChangeRequest()
            change.displayName = name
            try await change.commitChanges()
            setAccount(SproutAccount(id: result.user.uid, email: email, name: name, isGuest: false))
        } catch {
            throw AccountError.from(error)
        }
        #else
        var records = Self.localRecords()
        guard records[email] == nil else { throw AccountError.emailTaken }
        let record = LocalRecord(id: UUID().uuidString, name: name, passwordHash: Self.hash(password, email: email))
        records[email] = record
        Self.saveLocalRecords(records)
        setAccount(SproutAccount(id: record.id, email: email, name: name, isGuest: false))
        #endif

        appState?.setName(name)
        if let data = appState?.data { await upload(data) }
    }

    func logIn(email: String, password: String) async throws {
        let email = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard email.contains("@") else { throw AccountError.invalidEmail }
        guard !password.isEmpty else { throw AccountError.wrongDetails }

        #if canImport(FirebaseAuth) && canImport(FirebaseFirestore)
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            let uid = result.user.uid
            let snapshot = try await Firestore.firestore().collection("users").document(uid).getDocument()
            let name = (snapshot.data()?["name"] as? String) ?? result.user.displayName ?? ""
            setAccount(SproutAccount(id: uid, email: email, name: name, isGuest: false))

            if let text = snapshot.data()?["garden"] as? String,
               let json = text.data(using: .utf8),
               let garden = try? JSONDecoder().decode(AppData.self, from: json) {
                appState?.replaceAll(with: garden)
            } else if let data = appState?.data {
                await upload(data)
            }
            if !name.isEmpty { appState?.setName(name) }
        } catch {
            throw AccountError.from(error)
        }
        #else
        let records = Self.localRecords()
        guard let record = records[email], record.passwordHash == Self.hash(password, email: email) else {
            throw AccountError.wrongDetails
        }
        setAccount(SproutAccount(id: record.id, email: email, name: record.name, isGuest: false))
        if let saved = UserDefaults.standard.data(forKey: Self.gardenKey(record.id)),
           let garden = try? JSONDecoder().decode(AppData.self, from: saved) {
            appState?.replaceAll(with: garden)
        }
        appState?.setName(record.name)
        #endif
    }

    /// Emails a link to reset the password. The link opens a page where the user
    /// types a new password twice (see web/reset-password.html).
    /// For privacy it doesn't say whether the email has an account.
    func sendPasswordReset(email: String) async throws {
        let email = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard email.contains("@"), email.contains(".") else { throw AccountError.invalidEmail }
        #if canImport(FirebaseAuth)
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
        } catch {
            let mapped = AccountError.from(error)
            // Don't reveal whether an account exists
            if case .wrongDetails = mapped { return }
            throw mapped
        }
        #else
        throw AccountError.needsCloud
        #endif
    }

    /// Use the app without an account (saved on this phone only).
    func continueAsGuest() {
        setAccount(SproutAccount(id: UUID().uuidString, email: "", name: "", isGuest: true))
    }

    /// Saves a last copy, signs out and clears this phone, ready for the next person.
    func logOut() async {
        uploadTask?.cancel()
        if let data = appState?.data, account?.isGuest == false { await upload(data) }
        #if canImport(FirebaseAuth)
        try? Auth.auth().signOut()
        #endif
        account = nil
        UserDefaults.standard.removeObject(forKey: Self.accountKey)
        appState?.resetAll()
    }

    // MARK: - Cloud backup

    private func scheduleUpload(_ data: AppData) {
        guard let account, !account.isGuest else { return }
        uploadTask?.cancel()
        uploadTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.usesCloud ? 2 : 0.2))
            guard !Task.isCancelled else { return }
            await self?.upload(data)
        }
    }

    private func upload(_ data: AppData) async {
        #if canImport(FirebaseAuth) && canImport(FirebaseFirestore)
        guard let uid = Auth.auth().currentUser?.uid,
              let json = try? JSONEncoder().encode(data),
              let text = String(data: json, encoding: .utf8) else { return }
        try? await Firestore.firestore().collection("users").document(uid).setData([
            "name": data.user.name,
            "garden": text,
            "updatedAt": FieldValue.serverTimestamp()
        ], merge: true)
        #else
        guard let account, !account.isGuest,
              let json = try? JSONEncoder().encode(data) else { return }
        UserDefaults.standard.set(json, forKey: Self.gardenKey(account.id))
        #endif
    }

    private static func gardenKey(_ id: String) -> String { "sprout.garden." + id }

    // MARK: - Helpers

    private func setAccount(_ newAccount: SproutAccount) {
        account = newAccount
        if let encoded = try? JSONEncoder().encode(newAccount) {
            UserDefaults.standard.set(encoded, forKey: Self.accountKey)
        }
    }

    /// Accounts saved on this phone (used until Firebase is connected).
    private struct LocalRecord: Codable {
        var id: String
        var name: String
        var passwordHash: String
    }

    private static func localRecords() -> [String: LocalRecord] {
        guard let saved = UserDefaults.standard.data(forKey: localAccountsKey),
              let records = try? JSONDecoder().decode([String: LocalRecord].self, from: saved) else { return [:] }
        return records
    }

    private static func saveLocalRecords(_ records: [String: LocalRecord]) {
        if let encoded = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(encoded, forKey: localAccountsKey)
        }
    }

    /// Passwords are never stored as plain text.
    private static func hash(_ password: String, email: String) -> String {
        let digest = SHA256.hash(data: Data((email + ":" + password).utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
