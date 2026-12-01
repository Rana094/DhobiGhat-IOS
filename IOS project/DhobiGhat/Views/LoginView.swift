import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var auth: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var isRegistering = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case email
        case password
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    headerView

                    VStack(spacing: 16) {
                        fieldsCard

                        if let errorMessage = auth.errorMessage {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundStyle(.red)
                                Text(errorMessage)
                                    .font(.footnote)
                                    .foregroundStyle(.red)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(12)
                            .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        primaryActionButton
                    }

                    toggleModeButton
                }
                .padding(.horizontal, 24)
                .padding(.top, 44)
                .padding(.bottom, 32)
                .frame(maxWidth: 420)
                .frame(maxWidth: .infinity)
            }
            .disabled(auth.isLoading)
            .scrollDismissesKeyboard(.interactively)
            .background(Color.blue.opacity(0.06).ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var headerView: some View {
        VStack(spacing: 12) {
            Image("AppLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 84, height: 84)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color.blue.opacity(0.22), radius: 10, x: 0, y: 5)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text("DhobiGhat")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Smart Laundry Day Planner")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text(isRegistering ? "Create an account to save your laundry plans." : "Sign in to plan your laundry days.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var fieldsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Image(systemName: "envelope")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .frame(width: 22)
                    TextField("Email address", text: $email)
                        .font(.body)
                        .keyboardType(.emailAddress)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .focused($focusedField, equals: .email)
                        .onSubmit { focusedField = .password }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 15)

                Divider()
                    .padding(.leading, 50)

                HStack(spacing: 12) {
                    Image(systemName: "lock")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .frame(width: 22)
                    SecureField("Password", text: $password)
                        .font(.body)
                        .textContentType(isRegistering ? .newPassword : .password)
                        .submitLabel(.go)
                        .focused($focusedField, equals: .password)
                        .onSubmit { submit() }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 15)
            }
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            )

            if isRegistering {
                Text("Use at least 6 characters for your password.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
            }
        }
    }

    private var primaryActionButton: some View {
        Button {
            focusedField = nil
            submit()
        } label: {
            HStack(spacing: 8) {
                if auth.isLoading {
                    ProgressView()
                        .tint(.white)
                    Text(isRegistering ? "Creating account…" : "Logging in…")
                } else {
                    Text(isRegistering ? "Create account" : "Log in")
                }
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .buttonBorderShape(.roundedRectangle(radius: 14))
    }

    private var toggleModeButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                isRegistering.toggle()
                password = ""
                auth.errorMessage = nil
            }
        } label: {
            HStack(spacing: 5) {
                Text(isRegistering ? "Already have an account?" : "New here?")
                    .foregroundStyle(.secondary)
                Text(isRegistering ? "Log in" : "Create an account")
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)
            }
            .font(.callout)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }

    private func submit() {
        guard !auth.isLoading else { return }
        Task {
            if isRegistering {
                await auth.register(email: email, password: password)
            } else {
                await auth.login(email: email, password: password)
            }
        }
    }
}
