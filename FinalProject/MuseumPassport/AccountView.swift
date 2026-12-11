import SwiftUI

// Sign in, create an account, or sign out.
struct AccountView: View {
    @Environment(AccountStore.self) private var account
    @Environment(PassportStore.self) private var passport
    @State private var isNewAccount = false
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        List {
            if account.isSignedIn {
                Section {
                    LabeledContent("Name", value: account.name)
                }
                Section {
                    Button("Sign out", role: .destructive) {
                        account.signOut()
                    }
                }
            } else {
                Section {
                    Picker("Account", selection: $isNewAccount) {
                        Text("Sign in").tag(false)
                        Text("Create account").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    if isNewAccount {
                        TextField("Name shown in the ranking", text: $name)
                            .textContentType(.nickname)
                    }
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Password", text: $password)
                        .textContentType(isNewAccount ? .newPassword : .password)
                }

                Section {
                    Button(isNewAccount ? "Create account" : "Sign in") {
                        Task {
                            if isNewAccount {
                                await account.signUp(name: name, email: email, password: password)
                            } else {
                                await account.signIn(email: email, password: password)
                            }
                            // Put your numbers in the ranking right away.
                            await account.sync(passport)
                            password = ""
                        }
                    }
                    .disabled(account.isBusy || email.isEmpty || password.isEmpty)

                    // Signing in takes a moment on a slow network.
                    if account.isBusy {
                        ProgressView()
                    }

                    if account.message != "" {
                        Text(account.message).foregroundStyle(.red)
                    }
                }
            }
        }
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.inline)
    }
}
