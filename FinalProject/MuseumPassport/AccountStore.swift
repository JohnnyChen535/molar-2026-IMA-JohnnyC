// Accounts and the online ranking.
// The app talks to Firebase with URLSession and JSON, without adding a package.
// Sign up and sign in: https://firebase.google.com/docs/reference/rest/auth
// Saving and reading records: https://firebase.google.com/docs/firestore/use-rest-api
import Foundation
import Observation

// What the app sends to sign up or sign in.
struct AuthRequest: Codable {
    let email: String
    let password: String
    var displayName: String?
    var returnSecureToken = true
}

// What Firebase sends back after sign up or sign in.
struct AuthReply: Codable {
    let localId: String
    let idToken: String
    let refreshToken: String
    let displayName: String?
}

// What Firebase sends back when it trades the saved token for a new one.
struct TokenReply: Codable {
    let id_token: String
    let refresh_token: String
}

// What Firebase sends back when a request fails.
struct ErrorReply: Codable {
    struct Detail: Codable {
        let message: String
    }
    let error: Detail
}

// One user's record in the database. Firestore wraps every value in an
// object that names its type, like {"stringValue": "Johnny"}.
struct TextValue: Codable {
    let stringValue: String
}

// Whole numbers travel as text, like {"integerValue": "12"}.
struct NumberValue: Codable {
    let integerValue: String
}

struct VisitorFields: Codable {
    let name: TextValue
    let artworks: NumberValue
    let galleries: NumberValue
    let minutes: NumberValue
}

struct VisitorRecord: Codable {
    // The record's path. It ends with the user's id. It is left out when saving.
    var name: String?
    let fields: VisitorFields
}

struct VisitorList: Codable {
    // Missing when nobody has signed up yet.
    var documents: [VisitorRecord]?
}

@MainActor
@Observable
class AccountStore {
    var userID = ""
    var name = ""
    // Everyone in the ranking, loaded from the database.
    var visitors: [Visitor] = []
    var message = ""
    var isBusy = false

    // The short token proves who you are for one hour.
    // The long one is saved on the device and gets a new short token later.
    private var idToken = ""
    private var refreshToken = ""
    private var tokenDate = Date.distantPast

    // This key only says which Firebase project the app uses.
    // The database rules decide what a signed-in user may read and write.
    private let apiKey = "AIzaSyD546F7AI-mvm-Q3_lHssgyMC641dn3SL4"
    private let database = "https://firestore.googleapis.com/v1/projects/museum-passport-5fffb/databases/(default)/documents"

    var isSignedIn: Bool {
        userID != ""
    }

    // Stay signed in after the app closes. The password is never saved.
    init() {
        userID = UserDefaults.standard.string(forKey: "account.userID") ?? ""
        name = UserDefaults.standard.string(forKey: "account.name") ?? ""
        refreshToken = UserDefaults.standard.string(forKey: "account.refreshToken") ?? ""
    }

    func signUp(name: String, email: String, password: String) async {
        if name.isEmpty || name.count > 30 {
            message = "The name needs 1 to 30 characters."
            return
        }
        let request = AuthRequest(email: email, password: password, displayName: name)
        if let reply = await authenticate("signUp", request) {
            startSession(reply, name: name)
        }
    }

    func signIn(email: String, password: String) async {
        let request = AuthRequest(email: email, password: password)
        if let reply = await authenticate("signInWithPassword", request) {
            // An account without a saved name uses the part of the email before @.
            var name = reply.displayName ?? ""
            if name.isEmpty {
                name = String(email.split(separator: "@").first ?? "Visitor")
            }
            startSession(reply, name: String(name.prefix(30)))
        }
    }

    func signOut() {
        userID = ""
        name = ""
        idToken = ""
        refreshToken = ""
        visitors = []
        saveSession()
    }

    // Save your numbers, then load everyone's numbers.
    func sync(_ passport: PassportStore) async {
        if !isSignedIn {
            return
        }
        isBusy = true
        message = ""
        if await renewToken() {
            await upload(passport)
            await loadVisitors()
        }
        isBusy = false
    }

    // Everyone, from the highest number to the lowest.
    func sorted(by kind: RankingKind) -> [Visitor] {
        visitors.sorted { $0.value(for: kind) > $1.value(for: kind) }
    }

    // Your position: 1 is the top. 0 means the ranking has not loaded yet.
    func place(in kind: RankingKind) -> Int {
        var place = 1
        for visitor in sorted(by: kind) {
            if visitor.id == userID {
                return place
            }
            place += 1
        }
        return 0
    }

    private func startSession(_ reply: AuthReply, name: String) {
        userID = reply.localId
        idToken = reply.idToken
        refreshToken = reply.refreshToken
        tokenDate = Date()
        self.name = name
        saveSession()
    }

    private func saveSession() {
        UserDefaults.standard.set(userID, forKey: "account.userID")
        UserDefaults.standard.set(name, forKey: "account.name")
        UserDefaults.standard.set(refreshToken, forKey: "account.refreshToken")
    }

    // action is "signUp" or "signInWithPassword".
    private func authenticate(_ action: String, _ body: AuthRequest) async -> AuthReply? {
        guard let url = URL(string: "https://identitytoolkit.googleapis.com/v1/accounts:\(action)?key=\(apiKey)") else {
            return nil
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONEncoder().encode(body)

        isBusy = true
        message = ""
        let data = await send(request)
        isBusy = false
        if let data {
            return try? JSONDecoder().decode(AuthReply.self, from: data)
        }
        return nil
    }

    // The short token stops working after one hour.
    // After 50 minutes, trade the saved token for a new one.
    private func renewToken() async -> Bool {
        if Date().timeIntervalSince(tokenDate) < 50 * 60 {
            return true
        }
        guard let url = URL(string: "https://securetoken.googleapis.com/v1/token?key=\(apiKey)") else {
            return false
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data("grant_type=refresh_token&refresh_token=\(refreshToken)".utf8)

        if let data = await send(request),
           let reply = try? JSONDecoder().decode(TokenReply.self, from: data) {
            idToken = reply.id_token
            refreshToken = reply.refresh_token
            tokenDate = Date()
            saveSession()
            return true
        }
        return false
    }

    // Save this user's name and numbers in the record users/<user id>.
    private func upload(_ passport: PassportStore) async {
        guard let url = URL(string: "\(database)/users/\(userID)") else {
            return
        }
        let fields = VisitorFields(
            name: TextValue(stringValue: name),
            artworks: NumberValue(integerValue: "\(passport.artworkCount)"),
            galleries: NumberValue(integerValue: "\(passport.galleryTotal)"),
            minutes: NumberValue(integerValue: "\(passport.totalMinutes)"))
        var request = URLRequest(url: url)
        // PATCH makes the record the first time and replaces it after that.
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        request.httpBody = try? JSONEncoder().encode(VisitorRecord(fields: fields))
        _ = await send(request)
    }

    private func loadVisitors() async {
        guard let url = URL(string: "\(database)/users?pageSize=300") else {
            return
        }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        guard let data = await send(request) else {
            return
        }
        do {
            let list = try JSONDecoder().decode(VisitorList.self, from: data)
            visitors = AccountStore.visitors(from: list)
        } catch {
            message = "The ranking could not be read."
        }
    }

    // Turn the database records into the visitors the ranking shows.
    static func visitors(from list: VisitorList) -> [Visitor] {
        var result: [Visitor] = []
        for record in list.documents ?? [] {
            // The path looks like projects/.../documents/users/<user id>.
            let path = record.name ?? ""
            let id = String(path.split(separator: "/").last ?? "")
            let fields = record.fields
            result.append(Visitor(id: id, name: fields.name.stringValue,
                                  artworks: Int(fields.artworks.integerValue) ?? 0,
                                  galleries: Int(fields.galleries.integerValue) ?? 0,
                                  minutes: Int(fields.minutes.integerValue) ?? 0))
        }
        return result
    }

    // Send a request. Returns the answer's data, or nil after setting the message.
    private func send(_ request: URLRequest) async -> Data? {
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, http.statusCode == 200 {
                return data
            }
            if let reply = try? JSONDecoder().decode(ErrorReply.self, from: data) {
                message = AccountStore.plainMessage(reply.error.message)
            } else {
                message = "The server did not accept the request."
            }
        } catch {
            message = "Could not reach the server. Check the internet connection."
        }
        return nil
    }

    // Firebase answers with codes like EMAIL_EXISTS. Turn the common ones into sentences.
    static func plainMessage(_ code: String) -> String {
        if code.hasPrefix("EMAIL_EXISTS") { return "This email already has an account." }
        if code.hasPrefix("INVALID_LOGIN_CREDENTIALS") { return "Wrong email or password." }
        if code.hasPrefix("EMAIL_NOT_FOUND") { return "Wrong email or password." }
        if code.hasPrefix("INVALID_PASSWORD") { return "Wrong email or password." }
        if code.hasPrefix("WEAK_PASSWORD") { return "The password needs at least 6 characters." }
        if code.hasPrefix("INVALID_EMAIL") { return "This email address is not valid." }
        if code.hasPrefix("MISSING_PASSWORD") { return "Enter a password." }
        if code.hasPrefix("TOO_MANY_ATTEMPTS") { return "Too many tries. Wait a moment and try again." }
        // The saved sign-in no longer works.
        if code.hasPrefix("TOKEN_EXPIRED") || code.hasPrefix("USER_NOT_FOUND") || code.contains("REFRESH_TOKEN") {
            return "Please sign out and sign in again."
        }
        return code
    }
}
