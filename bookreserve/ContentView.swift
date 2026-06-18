import PhotosUI
import SwiftUI

// MARK: - App Entry

private enum AppTab: Int, CaseIterable {
    case home, catalog, reservations, profile

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .catalog: return "magnifyingglass"
        case .reservations: return "heart.fill"
        case .profile: return "person.fill"
        }
    }

    var title: String {
        switch self {
        case .home: return "Home"
        case .catalog: return "Catalog"
        case .reservations: return "Reservations"
        case .profile: return "Profile"
        }
    }

    var compactTitle: String {
        switch self {
        case .home: return "Home"
        case .catalog: return "Catalog"
        case .reservations: return "Reserve"
        case .profile: return "Profile"
        }
    }
}

private enum AdminTab: Int, CaseIterable {
    case dashboard, books, reservations, profile

    var icon: String {
        switch self {
        case .dashboard: return "house.fill"
        case .books: return "plus.app.fill"
        case .reservations: return "cart.fill"
        case .profile: return "person.fill"
        }
    }

    var title: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .books: return "Books"
        case .reservations: return "Reservations"
        case .profile: return "Profile"
        }
    }

    var compactTitle: String {
        switch self {
        case .dashboard: return "Dash"
        case .books: return "Books"
        case .reservations: return "Reserve"
        case .profile: return "Profile"
        }
    }
}

private enum AuthMode {
    case login, register, verifyEmail, forgotPassword, resetPassword
}

private enum ResponsiveLayout {
    static let contentMaxWidth: CGFloat = 720
    static let navMaxWidth: CGFloat = 560
    static let bottomContentPadding: CGFloat = 176

    static func horizontalPadding(for width: CGFloat) -> CGFloat {
        width < 360 ? 12 : 16
    }

    static func headerHeight(for width: CGFloat) -> CGFloat {
        if width < 360 { return 126 }
        if width < 430 { return 140 }
        return 152
    }

    static func featuredCardWidth(for width: CGFloat) -> CGFloat {
        let inset: CGFloat = width < 360 ? 56 : 88
        let maxWidth: CGFloat = width >= 700 ? 340 : 292
        return min(maxWidth, max(228, width - inset))
    }

    static func detailHorizontalPadding(for width: CGFloat) -> CGFloat {
        if width < 360 { return 14 }
        if width >= 700 { return 28 }
        return 20
    }

    static func detailCoverHeight(for size: CGSize) -> CGFloat {
        let horizontalPadding = detailHorizontalPadding(for: size.width)
        let availableWidth = max(240, size.width - horizontalPadding * 2)
        let widthTarget = availableWidth * (size.width < 360 ? 0.58 : 0.64)
        let heightTarget = size.height * (size.height < 760 ? 0.22 : 0.24)
        let maxHeight: CGFloat = size.width >= 700 ? 300 : 240
        return min(maxHeight, max(170, min(widthTarget, heightTarget)))
    }

    static func detailTitleSize(for size: CGSize) -> CGFloat {
        if size.width < 360 || size.height < 720 { return 25 }
        if size.width >= 700 { return 34 }
        return 30
    }
}

struct ContentView: View {
    @StateObject private var viewModel = AppViewModel()

    var body: some View {
        Group {
            if viewModel.isAuthenticated {
                RootShell()
                    .environmentObject(viewModel)
            } else {
                AuthView()
                    .environmentObject(viewModel)
            }
        }
        .task { await viewModel.loadBooks() }
        .alert("BookReserve", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("BookReserve", isPresented: Binding(
            get: { viewModel.successMessage != nil },
            set: { if !$0 { viewModel.successMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.successMessage ?? "")
        }
    }
}

private struct IsometricBooksLogo: View {
    let size: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height

            // Book bottom (blue)
            var coverB = Path()
            coverB.move(to: CGPoint(x: w * 0.15, y: h * 0.72))
            coverB.addLine(to: CGPoint(x: w * 0.70, y: h * 0.72))
            coverB.addLine(to: CGPoint(x: w * 0.78, y: h * 0.66))
            coverB.addLine(to: CGPoint(x: w * 0.23, y: h * 0.66))
            coverB.closeSubpath()
            context.fill(coverB, with: .color(Color(red: 0.12, green: 0.53, blue: 0.90)))

            var pagesB = Path()
            pagesB.move(to: CGPoint(x: w * 0.70, y: h * 0.72))
            pagesB.addLine(to: CGPoint(x: w * 0.78, y: h * 0.66))
            pagesB.addLine(to: CGPoint(x: w * 0.78, y: h * 0.85))
            pagesB.addLine(to: CGPoint(x: w * 0.70, y: h * 0.91))
            pagesB.closeSubpath()
            context.fill(pagesB, with: .color(Color(red: 0.89, green: 0.95, blue: 0.99)))

            var spineB = Path()
            spineB.move(to: CGPoint(x: w * 0.15, y: h * 0.72))
            spineB.addLine(to: CGPoint(x: w * 0.23, y: h * 0.66))
            spineB.addLine(to: CGPoint(x: w * 0.23, y: h * 0.85))
            spineB.addLine(to: CGPoint(x: w * 0.15, y: h * 0.91))
            spineB.closeSubpath()
            context.fill(spineB, with: .color(Color(red: 0.08, green: 0.40, blue: 0.75)))

            // Book middle (gray)
            var coverM = Path()
            coverM.move(to: CGPoint(x: w * 0.20, y: h * 0.52))
            coverM.addLine(to: CGPoint(x: w * 0.75, y: h * 0.52))
            coverM.addLine(to: CGPoint(x: w * 0.83, y: h * 0.46))
            coverM.addLine(to: CGPoint(x: w * 0.28, y: h * 0.46))
            coverM.closeSubpath()
            context.fill(coverM, with: .color(Color(red: 0.26, green: 0.26, blue: 0.26)))

            var pagesM = Path()
            pagesM.move(to: CGPoint(x: w * 0.75, y: h * 0.52))
            pagesM.addLine(to: CGPoint(x: w * 0.83, y: h * 0.46))
            pagesM.addLine(to: CGPoint(x: w * 0.83, y: h * 0.65))
            pagesM.addLine(to: CGPoint(x: w * 0.75, y: h * 0.71))
            pagesM.closeSubpath()
            context.fill(pagesM, with: .color(Color(red: 0.96, green: 0.96, blue: 0.96)))

            var spineM = Path()
            spineM.move(to: CGPoint(x: w * 0.20, y: h * 0.52))
            spineM.addLine(to: CGPoint(x: w * 0.28, y: h * 0.46))
            spineM.addLine(to: CGPoint(x: w * 0.28, y: h * 0.65))
            spineM.addLine(to: CGPoint(x: w * 0.20, y: h * 0.71))
            spineM.closeSubpath()
            context.fill(spineM, with: .color(Color(red: 0.13, green: 0.13, blue: 0.13)))

            // Book top (red)
            var coverT = Path()
            coverT.move(to: CGPoint(x: w * 0.24, y: h * 0.32))
            coverT.addLine(to: CGPoint(x: w * 0.79, y: h * 0.32))
            coverT.addLine(to: CGPoint(x: w * 0.87, y: h * 0.26))
            coverT.addLine(to: CGPoint(x: w * 0.32, y: h * 0.26))
            coverT.closeSubpath()
            context.fill(coverT, with: .color(Color(red: 0.94, green: 0.33, blue: 0.31)))

            var pagesT = Path()
            pagesT.move(to: CGPoint(x: w * 0.79, y: h * 0.32))
            pagesT.addLine(to: CGPoint(x: w * 0.87, y: h * 0.26))
            pagesT.addLine(to: CGPoint(x: w * 0.87, y: h * 0.45))
            pagesT.addLine(to: CGPoint(x: w * 0.79, y: h * 0.51))
            pagesT.closeSubpath()
            context.fill(pagesT, with: .color(Color(red: 1.0, green: 0.92, blue: 0.93)))

            var spineT = Path()
            spineT.move(to: CGPoint(x: w * 0.24, y: h * 0.32))
            spineT.addLine(to: CGPoint(x: w * 0.32, y: h * 0.26))
            spineT.addLine(to: CGPoint(x: w * 0.32, y: h * 0.45))
            spineT.addLine(to: CGPoint(x: w * 0.24, y: h * 0.51))
            spineT.closeSubpath()
            context.fill(spineT, with: .color(Color(red: 0.78, green: 0.16, blue: 0.16)))

            // Page lines
            for i in 0..<9 {
                let offset = CGFloat(i) * 2
                context.stroke(
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.70, y: h * 0.73 + offset))
                        p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.67 + offset))
                    },
                    with: .color(.white.opacity(0.5)), lineWidth: 0.8
                )
                context.stroke(
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.75, y: h * 0.53 + offset))
                        p.addLine(to: CGPoint(x: w * 0.83, y: h * 0.47 + offset))
                    },
                    with: .color(.white.opacity(0.5)), lineWidth: 0.8
                )
                context.stroke(
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.79, y: h * 0.33 + offset))
                        p.addLine(to: CGPoint(x: w * 0.87, y: h * 0.27 + offset))
                    },
                    with: .color(.white.opacity(0.5)), lineWidth: 0.8
                )
            }
        }
        .frame(width: size, height: size)
        .padding(20)
    }
}

private struct BookReserveLogo: View {
    let size: CGFloat
    var showShadow = true

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(LinearGradient(colors: [Brand.sky, Brand.purple], startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle()
                .fill(.white.opacity(0.18))
                .frame(width: size * 0.52, height: size * 0.52)
                .offset(x: -size * 0.24, y: -size * 0.24)
            RoundedRectangle(cornerRadius: size * 0.16, style: .continuous)
                .fill(.white.opacity(0.16))
                .frame(width: size * 0.56, height: size * 0.68)
                .rotationEffect(.degrees(-8))
                .offset(x: -size * 0.06, y: size * 0.05)
            RoundedRectangle(cornerRadius: size * 0.16, style: .continuous)
                .fill(.white.opacity(0.24))
                .frame(width: size * 0.56, height: size * 0.68)
                .rotationEffect(.degrees(8))
                .offset(x: size * 0.07, y: size * 0.01)
            Image(systemName: "book.closed.fill")
                .font(.system(size: size * 0.42, weight: .heavy))
                .foregroundStyle(.white)
            Image(systemName: "bookmark.fill")
                .font(.system(size: size * 0.22, weight: .bold))
                .foregroundStyle(Brand.sky)
                .offset(x: size * 0.22, y: -size * 0.22)
        }
        .frame(width: size, height: size)
        .overlay(
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .stroke(.white.opacity(0.24), lineWidth: max(1, size * 0.02))
        )
        .shadow(color: showShadow ? .black.opacity(0.28) : .clear, radius: showShadow ? 18 : 0, x: 0, y: showShadow ? 12 : 0)
        .accessibilityLabel("BookReserve")
    }
}

// MARK: - Auth (Android-matching design)

private struct AuthAnimatedBackground: View {
    @State private var wave1: Double = 0
    @State private var wave2: Double = 360
    @State private var orbFloat: Double = 0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.067, green: 0.094, blue: 0.153),
                    Color(red: 0.122, green: 0.161, blue: 0.216),
                    Color(red: 0.192, green: 0.180, blue: 0.506),
                    Color(red: 0.263, green: 0.220, blue: 0.792)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { context, size in
                let w = size.width
                let h = size.height

                let x1 = w * 0.2 + sin(wave1 * .pi / 180) * 40
                let y1 = h * 0.15 + cos(wave1 * .pi / 180) * 30
                context.fill(
                    Path(ellipseIn: CGRect(x: x1 - 150, y: y1 - 150, width: 300, height: 300)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.576, green: 0.773, blue: 0.992).opacity(0.12), .clear]),
                        center: CGPoint(x: x1, y: y1), startRadius: 0, endRadius: 150
                    )
                )

                let x2 = w * 0.8 + sin(wave2 * .pi / 180) * 35
                let y2 = h * 0.35 + cos(wave2 * .pi / 180) * 25
                context.fill(
                    Path(ellipseIn: CGRect(x: x2 - 125, y: y2 - 125, width: 250, height: 250)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.769, green: 0.710, blue: 0.992).opacity(0.10), .clear]),
                        center: CGPoint(x: x2, y: y2), startRadius: 0, endRadius: 125
                    )
                )

                let x3 = w * 0.5 + sin(orbFloat * .pi / 50) * 30
                let y3 = h * 0.7 + cos(orbFloat * .pi / 50) * 20
                context.fill(
                    Path(ellipseIn: CGRect(x: x3 - 100, y: y3 - 100, width: 200, height: 200)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.655, green: 0.953, blue: 0.816).opacity(0.08), .clear]),
                        center: CGPoint(x: x3, y: y3), startRadius: 0, endRadius: 100
                    )
                )

                for i in 0...20 {
                    let dotX = w * CGFloat((i * 67 + 13) % 100) / 100
                    let dotY = h * CGFloat((i * 43 + 7) % 100) / 100
                    let pulse = (sin((wave1 + Double(i) * 30) * .pi / 180) * 0.5 + 0.5) * 0.25
                    let r: CGFloat = i % 4 == 0 ? 2.5 : 1.5
                    context.fill(
                        Path(ellipseIn: CGRect(x: dotX - r, y: dotY - r, width: r * 2, height: r * 2)),
                        with: .color(.white.opacity(pulse))
                    )
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) { wave1 = 360 }
            withAnimation(.linear(duration: 25).repeatForever(autoreverses: false)) { wave2 = 0 }
            withAnimation(.linear(duration: 30).repeatForever(autoreverses: false)) { orbFloat = 100 }
        }
    }
}

private struct AuthLogoBox: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.231, green: 0.510, blue: 0.965), Color(red: 0.545, green: 0.361, blue: 0.965)], startPoint: .topLeading, endPoint: .bottomTrailing))
            IsometricBooksLogo(size: size * 0.65)
        }
        .frame(width: size, height: size)
    }
}

private struct AuthGradientButton: View {
    let title: String
    let isLoading: Bool
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(
                        colors: enabled && !isLoading
                            ? [Color(red: 0.231, green: 0.510, blue: 0.965), Color(red: 0.545, green: 0.361, blue: 0.965)]
                            : [Color(red: 0.231, green: 0.510, blue: 0.965).opacity(0.4), Color(red: 0.545, green: 0.361, blue: 0.965).opacity(0.4)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
        }
        .disabled(!enabled || isLoading)
    }
}

private struct AuthOutlinedField: View {
    let label: String
    @Binding var text: String
    var icon: String
    var keyboard: UIKeyboardType = .default
    var isSecure: Bool = false
    @State private var showPassword = false
    @FocusState private var isFocused: Bool

    private var focusColor: Color { Color(red: 0.376, green: 0.647, blue: 0.980) }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(.white.opacity(0.5))
                .frame(width: 24)

            ZStack(alignment: .leading) {
                if text.isEmpty && !isFocused {
                    Text(label)
                        .foregroundStyle(.white.opacity(0.5))
                        .font(.system(size: 16))
                }
                if isSecure && !showPassword {
                    SecureField("", text: $text)
                        .focused($isFocused)
                        .textInputAutocapitalization(.never)
                        .font(.system(size: 16))
                } else {
                    TextField("", text: $text)
                        .focused($isFocused)
                        .keyboardType(keyboard)
                        .textInputAutocapitalization(.never)
                        .font(.system(size: 16))
                }
            }

            if isSecure {
                Button { showPassword.toggle() } label: {
                    Image(systemName: showPassword ? "eye.fill" : "eye.slash.fill")
                        .font(.body)
                        .foregroundStyle(.white.opacity(0.5))
                }
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 16)
        .frame(height: 58)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white.opacity(isFocused ? 0.08 : 0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isFocused ? focusColor : .white.opacity(0.15), lineWidth: isFocused ? 1.5 : 1)
        )
        .overlay(alignment: .topLeading) {
            if isFocused || !text.isEmpty {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(isFocused ? focusColor : .white.opacity(0.5))
                    .padding(.horizontal, 6)
                    .background(Color(red: 0.067, green: 0.094, blue: 0.153).opacity(0.9))
                    .offset(x: 14, y: -8)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isFocused)
    }
}

private struct AuthBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.left")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.1), in: Circle())
        }
    }
}

private struct AuthView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var authMode: AuthMode = .login
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var verificationCode = ""
    @State private var resetCode = ""
    @State private var newPassword = ""

    var body: some View {
        ZStack {
            AuthAnimatedBackground()

            Group {
                switch authMode {
                case .login: loginScreen
                case .register: registerScreen
                case .verifyEmail: verifyEmailScreen
                case .forgotPassword: forgotPasswordScreen
                case .resetPassword: resetPasswordScreen
                }
            }
            .transition(.asymmetric(
                insertion: .opacity.combined(with: .move(edge: .trailing)),
                removal: .opacity.combined(with: .move(edge: .leading))
            ))
        }
    }

    // MARK: - Sign In

    private var loginScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 60)

                AuthLogoBox(size: 80)

                Spacer().frame(height: 20)

                Text("BookReserve")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(.white)

                Spacer().frame(height: 6)

                Text("Your library, always with you")
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.6))

                Spacer().frame(height: 48)

                VStack(alignment: .leading, spacing: 0) {
                    Text("Welcome back")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer().frame(height: 4)
                    Text("Sign in to your account")
                        .font(.system(size: 15))
                        .foregroundStyle(.white.opacity(0.5))

                    Spacer().frame(height: 28)

                    AuthOutlinedField(label: "Email address", text: $email, icon: "envelope.fill", keyboard: .emailAddress)

                    Spacer().frame(height: 16)

                    AuthOutlinedField(label: "Password", text: $password, icon: "lock.fill", isSecure: true)

                    Spacer().frame(height: 12)

                    HStack {
                        Spacer()
                        Button {
                            withAnimation(.easeInOut(duration: 0.4)) { authMode = .forgotPassword }
                        } label: {
                            Text("Forgot password?")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color(red: 0.376, green: 0.647, blue: 0.980))
                        }
                    }

                    Spacer().frame(height: 28)

                    AuthGradientButton(
                        title: "Sign In",
                        isLoading: viewModel.isLoading,
                        enabled: !email.isEmpty && !password.isEmpty
                    ) {
                        Task { await viewModel.login(email: email, password: password) }
                    }

                    Spacer().frame(height: 32)

                    HStack {
                        Rectangle().fill(.white.opacity(0.1)).frame(height: 1)
                        Text("or").font(.system(size: 13)).foregroundStyle(.white.opacity(0.4))
                        Rectangle().fill(.white.opacity(0.1)).frame(height: 1)
                    }

                    Spacer().frame(height: 28)

                    HStack {
                        Spacer()
                        Text("Don't have an account? ")
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.5))
                        Button {
                            withAnimation(.easeInOut(duration: 0.4)) { authMode = .register }
                        } label: {
                            Text("Sign up")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color(red: 0.376, green: 0.647, blue: 0.980))
                        }
                        Spacer()
                    }

                    Spacer().frame(height: 40)
                }
            }
            .padding(.horizontal, 28)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Sign Up

    private var registerScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 20)

                AuthBackButton {
                    withAnimation(.easeInOut(duration: 0.4)) { authMode = .login }
                }

                Spacer().frame(height: 16)

                Text("Create Account")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                Spacer().frame(height: 6)
                Text("Fill in the details to get started")
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.5))

                Spacer().frame(height: 32)

                AuthOutlinedField(label: "Full name", text: $name, icon: "person.fill")

                Spacer().frame(height: 14)

                AuthOutlinedField(label: "Email address", text: $email, icon: "envelope.fill", keyboard: .emailAddress)

                Spacer().frame(height: 14)

                AuthOutlinedField(label: "Password", text: $password, icon: "lock.fill", isSecure: true)

                Spacer().frame(height: 14)

                AuthOutlinedField(label: "Confirm password", text: $confirmPassword, icon: "lock.fill", isSecure: true)

                Spacer().frame(height: 28)

                AuthGradientButton(
                    title: "Create Account",
                    isLoading: viewModel.isLoading,
                    enabled: !name.isEmpty && !email.isEmpty && !password.isEmpty && !confirmPassword.isEmpty
                ) {
                    Task {
                        guard password == confirmPassword else {
                            viewModel.errorMessage = "Passwords do not match."
                            return
                        }
                        guard password.count >= 6 else {
                            viewModel.errorMessage = "Password must be at least 6 characters."
                            return
                        }
                        await viewModel.register(name: name, email: email, password: password)
                        if viewModel.successMessage != nil {
                            withAnimation(.easeInOut(duration: 0.4)) { authMode = .verifyEmail }
                        }
                    }
                }

                Spacer().frame(height: 28)

                HStack {
                    Spacer()
                    Text("Already have an account? ")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.5))
                    Button {
                        withAnimation(.easeInOut(duration: 0.4)) { authMode = .login }
                    } label: {
                        Text("Sign in")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(red: 0.376, green: 0.647, blue: 0.980))
                    }
                    Spacer()
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 28)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Verify Email

    private var verifyEmailScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 20)

                AuthBackButton {
                    withAnimation(.easeInOut(duration: 0.4)) { authMode = .register }
                }

                Spacer().frame(height: 24)

                Image(systemName: "envelope.open.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Color(red: 0.376, green: 0.647, blue: 0.980))
                    .frame(width: 64, height: 64)
                    .background(Color(red: 0.231, green: 0.510, blue: 0.965).opacity(0.15), in: Circle())

                Spacer().frame(height: 24)

                Text("Check your email")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                Spacer().frame(height: 8)
                Text("We sent a verification code to")
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.5))
                Text(email)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color(red: 0.376, green: 0.647, blue: 0.980))

                Spacer().frame(height: 36)

                AuthOutlinedField(label: "Verification code", text: $verificationCode, icon: "number")

                Spacer().frame(height: 28)

                AuthGradientButton(
                    title: "Verify Email",
                    isLoading: viewModel.isLoading,
                    enabled: !verificationCode.isEmpty
                ) {
                    Task { await viewModel.verifyEmail(email: email, code: verificationCode) }
                }

                Spacer().frame(height: 20)

                Button {
                    Task { await viewModel.resendVerification(email: email) }
                } label: {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 14))
                        Text("Resend code")
                            .font(.system(size: 15, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .foregroundStyle(Color(red: 0.376, green: 0.647, blue: 0.980))
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.white.opacity(0.15), lineWidth: 1)
                    )
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 28)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Forgot Password

    private var forgotPasswordScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 20)

                AuthBackButton {
                    withAnimation(.easeInOut(duration: 0.4)) { authMode = .login }
                }

                Spacer().frame(height: 24)

                Image(systemName: "lock.rotation")
                    .font(.system(size: 32))
                    .foregroundStyle(Color(red: 0.961, green: 0.620, blue: 0.043))
                    .frame(width: 64, height: 64)
                    .background(Color(red: 0.961, green: 0.620, blue: 0.043).opacity(0.15), in: Circle())

                Spacer().frame(height: 24)

                Text("Forgot password?")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                Spacer().frame(height: 8)
                Text("No worries, we'll send you a reset code to your email address.")
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.5))
                    .lineSpacing(4)

                Spacer().frame(height: 36)

                AuthOutlinedField(label: "Email address", text: $email, icon: "envelope.fill", keyboard: .emailAddress)

                Spacer().frame(height: 28)

                AuthGradientButton(
                    title: "Send Reset Code",
                    isLoading: viewModel.isLoading,
                    enabled: !email.isEmpty
                ) {
                    Task {
                        await viewModel.forgotPassword(email: email)
                        if viewModel.successMessage != nil {
                            withAnimation(.easeInOut(duration: 0.4)) { authMode = .resetPassword }
                        }
                    }
                }

                Spacer().frame(height: 28)

                HStack {
                    Spacer()
                    Text("Remember your password? ")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.5))
                    Button {
                        withAnimation(.easeInOut(duration: 0.4)) { authMode = .login }
                    } label: {
                        Text("Sign in")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(red: 0.376, green: 0.647, blue: 0.980))
                    }
                    Spacer()
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 28)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Reset Password

    private var resetPasswordScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 20)

                AuthBackButton {
                    withAnimation(.easeInOut(duration: 0.4)) { authMode = .forgotPassword }
                }

                Spacer().frame(height: 24)

                Text("Reset Password")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                Spacer().frame(height: 8)
                Text("A code was sent to \(email)")
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.5))

                Spacer().frame(height: 32)

                AuthOutlinedField(label: "Reset code", text: $resetCode, icon: "number")

                Spacer().frame(height: 14)

                AuthOutlinedField(label: "New password", text: $newPassword, icon: "lock.fill", isSecure: true)

                Spacer().frame(height: 14)

                AuthOutlinedField(label: "Confirm new password", text: $confirmPassword, icon: "lock.fill", isSecure: true)

                Spacer().frame(height: 28)

                AuthGradientButton(
                    title: "Reset Password",
                    isLoading: viewModel.isLoading,
                    enabled: !resetCode.isEmpty && !newPassword.isEmpty && !confirmPassword.isEmpty
                ) {
                    Task {
                        guard newPassword == confirmPassword else {
                            viewModel.errorMessage = "Passwords do not match."
                            return
                        }
                        guard newPassword.count >= 6 else {
                            viewModel.errorMessage = "Password must be at least 6 characters."
                            return
                        }
                        await viewModel.resetPassword(email: email, code: resetCode, newPassword: newPassword)
                        if viewModel.successMessage != nil {
                            withAnimation(.easeInOut(duration: 0.4)) { authMode = .login }
                        }
                    }
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 28)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Root Shell

private struct RootShell: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var selectedUserTab: AppTab = .home
    @State private var selectedAdminTab: AdminTab = .dashboard
    @State private var selectedBook: BookDTO?
    @State private var showingAdminEditor = false
    @State private var editingBook: BookDTO?
    @State private var showNotifications = false
    @State private var bookToDelete: BookDTO?

    var body: some View {
        ZStack {
            AppBackground()

            Group {
                if viewModel.isAdmin {
                    switch selectedAdminTab {
                    case .dashboard:
                        AdminDashboardScreen(
                            onNewBook: { editingBook = nil; showingAdminEditor = true },
                            onViewBooks: { selectedAdminTab = .books }
                        )
                    case .books:
                        AdminBooksScreen(
                            onAddBook: { editingBook = nil; showingAdminEditor = true },
                            onEditBook: { book in editingBook = book; showingAdminEditor = true },
                            onDeleteBook: { bookToDelete = $0 }
                        )
                    case .reservations:
                        AdminReservationsScreen()
                    case .profile:
                        ProfileScreen()
                    }
                } else {
                    switch selectedUserTab {
                    case .home:
                        HomeScreen(
                            onSearchTap: { selectedUserTab = .catalog },
                            onBookTap: { selectedBook = $0 },
                            onReserve: { book in Task { await viewModel.reserve(book) } },
                            onNotificationTap: { showNotifications = true }
                        )
                    case .catalog:
                        CatalogScreen(
                            onBookTap: { selectedBook = $0 },
                            onReserve: { book in Task { await viewModel.reserve(book) } }
                        )
                    case .reservations:
                        ReservationsScreen()
                    case .profile:
                        ProfileScreen()
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomNavigationContainer {
                bottomNavigation
            }
        }
        .alert("Delete Book", isPresented: Binding(
            get: { bookToDelete != nil },
            set: { if !$0 { bookToDelete = nil } }
        )) {
            Button("Cancel", role: .cancel) { bookToDelete = nil }
            Button("Delete", role: .destructive) {
                if let book = bookToDelete {
                    Task {
                        await viewModel.deleteBook(bookId: book.id)
                        bookToDelete = nil
                    }
                }
            }
        } message: {
            Text("Are you sure you want to delete \"\(bookToDelete?.title ?? "")\"?")
        }
        .sheet(item: $selectedBook) { book in
            BookDetailSheet(book: book) {
                Task { await viewModel.reserve(book) }
            }
            .environmentObject(viewModel)
        }
        .sheet(isPresented: $showingAdminEditor) {
            AdminBookEditorView(book: editingBook)
                .environmentObject(viewModel)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsSheet()
                .environmentObject(viewModel)
                .presentationDetents([.large])
        }
    }

    @ViewBuilder
    private var bottomNavigation: some View {
        if viewModel.isAdmin {
            AdminFloatingBottomNav(selectedTab: $selectedAdminTab)
        } else {
            FloatingBottomNav(selectedTab: $selectedUserTab)
        }
    }
}

// MARK: - Home Screen

private struct HomeScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let onSearchTap: () -> Void
    let onBookTap: (BookDTO) -> Void
    let onReserve: (BookDTO) -> Void
    let onNotificationTap: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let pageWidth = proxy.size.width
            let horizontalPadding = ResponsiveLayout.horizontalPadding(for: pageWidth)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    HeaderBand(
                        availableWidth: pageWidth,
                        unreadCount: viewModel.unreadNotificationCount,
                        onNotificationTap: onNotificationTap
                    )

                    VStack(alignment: .leading, spacing: pageWidth < 360 ? 16 : 20) {
                        HeroSearchCard(availableWidth: pageWidth, onTap: onSearchTap)
                            .padding(.top, -8)

                        SectionHeader(title: "Featured books", action: "View all")
                        if viewModel.featuredBooks.isEmpty {
                            EmptyInlineMessage(text: "No featured books yet.")
                                .padding(.horizontal, horizontalPadding)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: pageWidth < 360 ? 10 : 14) {
                                    ForEach(viewModel.featuredBooks) { book in
                                        FeaturedBookCard(book: book, availableWidth: pageWidth) {
                                            onBookTap(book)
                                        } onReserve: {
                                            onReserve(book)
                                        }
                                    }
                                }
                                .padding(.horizontal, horizontalPadding)
                            }
                        }

                        SectionHeader(title: "Categories", action: "Browse")
                        CategoryScroller(selectedCategory: $viewModel.selectedCategory)

                        if !viewModel.languages.filter({ $0 != "All" }).isEmpty {
                            SectionHeader(title: "Language", action: "Filter")
                            LanguageScroller(selectedLanguage: $viewModel.selectedLanguage)
                        }

                        SectionHeader(title: "Popular now", action: "Top picks")
                        if viewModel.popularBooks.isEmpty {
                            EmptyBooksView()
                        } else {
                            BookGrid(
                                books: Array(viewModel.popularBooks.prefix(8)),
                                onBookTap: onBookTap,
                                onReserve: onReserve
                            )
                        }

                        if viewModel.booksPage < viewModel.booksTotalPages {
                            Button {
                                Task { await viewModel.loadMoreBooks() }
                            } label: {
                                HStack {
                                    if viewModel.isLoadingMore { ProgressView().tint(.white) }
                                    Text("Load more books")
                                        .font(.headline.weight(.heavy))
                                    Image(systemName: "arrow.right")
                                }
                                .frame(maxWidth: .infinity).frame(height: 54)
                                .foregroundStyle(.white)
                                .background(LinearGradient(colors: [Brand.sky, Brand.purple], startPoint: .leading, endPoint: .trailing))
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                            }
                            .padding(.horizontal, horizontalPadding)
                        }
                    }
                    .padding(.bottom, ResponsiveLayout.bottomContentPadding)
                }
            }
            .refreshable { await viewModel.loadBooks() }
        }
    }
}

// MARK: - Catalog Screen

private struct CatalogScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let onBookTap: (BookDTO) -> Void
    let onReserve: (BookDTO) -> Void
    @State private var isGridMode = true

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                PageTitle(title: "Catalog", subtitle: "Search every shelf")
                SearchInput(text: $viewModel.searchText, onSubmit: {
                    Task { await viewModel.searchBooks() }
                })

                HStack(spacing: 10) {
                    ViewModeButton(icon: "square.grid.2x2.fill", label: "Grid", selected: isGridMode) { isGridMode = true }
                    ViewModeButton(icon: "list.bullet", label: "List", selected: !isGridMode) { isGridMode = false }
                    Spacer()
                }
                .padding(.horizontal, 16)

                CategoryScroller(selectedCategory: $viewModel.selectedCategory)

                if !viewModel.languages.filter({ $0 != "All" }).isEmpty {
                    LanguageScroller(selectedLanguage: $viewModel.selectedLanguage)
                }

                if viewModel.isLoading && viewModel.books.isEmpty {
                    ProgressView("Loading books...")
                        .tint(.white)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 80)
                } else if viewModel.visibleBooks.isEmpty {
                    EmptyBooksView()
                } else if isGridMode {
                    BookGrid(books: viewModel.visibleBooks, onBookTap: onBookTap, onReserve: onReserve)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.visibleBooks) { book in
                            BookListCard(book: book) { onBookTap(book) } onReserve: { onReserve(book) }
                        }
                    }
                    .padding(.horizontal, 16)
                }

                if viewModel.booksPage < viewModel.booksTotalPages {
                    Button {
                        Task { await viewModel.loadMoreBooks() }
                    } label: {
                        HStack {
                            if viewModel.isLoadingMore { ProgressView().tint(.white) }
                            Text("Load more").font(.headline.weight(.bold))
                            Image(systemName: "arrow.right")
                        }
                        .frame(maxWidth: .infinity).frame(height: 48)
                        .foregroundStyle(.white)
                        .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.top, 32)
            .padding(.bottom, ResponsiveLayout.bottomContentPadding)
        }
        .refreshable { await viewModel.loadBooks() }
    }
}

// MARK: - Reservations Screen

private struct ReservationsScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var statusFilter = "All"

    private var filteredReservations: [ReservationDTO] {
        if statusFilter == "All" { return viewModel.reservations }
        return viewModel.reservations.filter { $0.status.localizedCaseInsensitiveContains(statusFilter) }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                PageTitle(title: "Reservations", subtitle: viewModel.isAdmin ? "Manage all requests" : "Track your book requests")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(["All", "Pending", "Active", "Returned", "Cancelled"], id: \.self) { status in
                            CategoryChip(title: status, selected: statusFilter == status, icon: statusIcon(status)) {
                                statusFilter = status
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }

                if filteredReservations.isEmpty {
                    EmptyInlineMessage(text: "No reservations found.")
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredReservations) { reservation in
                            ReservationCard(reservation: reservation)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.top, 32)
            .padding(.bottom, ResponsiveLayout.bottomContentPadding)
        }
        .refreshable { await viewModel.loadReservations() }
    }
}

// MARK: - Admin Dashboard

private struct AdminDashboardScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let onNewBook: () -> Void
    let onViewBooks: () -> Void

    private var activeReservationsCount: Int {
        viewModel.reservations.filter { reservation in
            let status = reservation.status.lowercased()
            return status == "pending" || status == "active"
        }.count
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                PageTitle(title: "Dashboard", subtitle: "Monitor the state of your library at a glance.")

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    DashboardStatCard(label: "Total Books", value: "\(viewModel.books.count)", delta: "+8 this month", icon: "books.vertical.fill")
                    DashboardStatCard(label: "Available Books", value: "\(viewModel.books.filter { $0.availability.localizedCaseInsensitiveContains("available") }.count)", delta: "+12%", icon: "checkmark.circle.fill")
                    DashboardStatCard(label: "Reserved Books", value: "\(activeReservationsCount)", delta: "+3 today", icon: "cart.fill")
                    DashboardStatCard(label: "Total Users", value: "248", delta: "+19", icon: "person.fill")
                }
                .padding(.horizontal, 16)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        dashboardPrimaryActions
                    }

                    VStack(spacing: 10) {
                        dashboardPrimaryActions
                    }
                }
                .padding(.horizontal, 16)

                SectionHeader(title: "Recent reservations", action: "Review all")

                if viewModel.reservations.isEmpty {
                    EmptyInlineMessage(text: "No reservations found.")
                        .padding(.horizontal, 16)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.reservations.prefix(3)) { reservation in
                            ReservationCard(reservation: reservation)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.top, 32)
            .padding(.bottom, ResponsiveLayout.bottomContentPadding)
        }
        .refreshable {
            await viewModel.loadBooks()
            await viewModel.loadReservations()
        }
    }

    @ViewBuilder
    private var dashboardPrimaryActions: some View {
        Button(action: onNewBook) {
            Label("Add book", systemImage: "plus")
                .font(.headline.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .foregroundStyle(.white)
                .background(LinearGradient(colors: [Brand.sky, Brand.purple], startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }

        Button(action: onViewBooks) {
            Label("Manage", systemImage: "books.vertical.fill")
                .font(.headline.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .foregroundStyle(.white)
                .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.24)))
        }
    }
}

private struct AdminBooksScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let onAddBook: () -> Void
    let onEditBook: (BookDTO) -> Void
    let onDeleteBook: (BookDTO) -> Void
    @State private var selectedCategory = "All"

    private var filteredBooks: [BookDTO] {
        guard selectedCategory != "All" else { return viewModel.books }
        return viewModel.books.filter { $0.category == selectedCategory }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                PageTitle(title: "Book management", subtitle: "Add, edit, or remove inventory items with confidence.")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(viewModel.categories, id: \.self) { category in
                            CategoryChip(title: category, selected: selectedCategory == category, icon: "checkmark.circle") {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }

                Button(action: onAddBook) {
                    Label("Add new book", systemImage: "plus")
                        .font(.headline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .foregroundStyle(.white)
                        .background(LinearGradient(colors: [Brand.sky, Brand.purple], startPoint: .leading, endPoint: .trailing))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }
                .padding(.horizontal, 16)

                if filteredBooks.isEmpty {
                    EmptyInlineMessage(text: "No books in this category.")
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredBooks) { book in
                            AdminBookCard(book: book, onEdit: { onEditBook(book) }, onDelete: { onDeleteBook(book) })
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.top, 32)
            .padding(.bottom, ResponsiveLayout.bottomContentPadding)
        }
        .refreshable { await viewModel.loadBooks() }
    }
}

private struct AdminReservationsScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var statusFilter = "All"

    private var filteredReservations: [ReservationDTO] {
        if statusFilter == "All" { return viewModel.reservations }
        return viewModel.reservations.filter { $0.status.localizedCaseInsensitiveCompare(statusFilter) == .orderedSame }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                PageTitle(title: "Reservations", subtitle: "Filter and manage every request from one control panel.")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(["All", "Pending", "Active", "Returned", "Cancelled"], id: \.self) { status in
                            CategoryChip(title: status, selected: statusFilter == status, icon: statusIcon(status)) {
                                statusFilter = status
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }

                if filteredReservations.isEmpty {
                    EmptyInlineMessage(text: "No reservations found.")
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredReservations) { reservation in
                            AdminReservationCard(reservation: reservation)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.top, 32)
            .padding(.bottom, ResponsiveLayout.bottomContentPadding)
        }
        .refreshable { await viewModel.loadReservations() }
    }
}

// MARK: - Profile Screen

private struct ProfileScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                PageTitle(title: "Profile", subtitle: viewModel.isAdmin ? "Admin Center" : "Reader account")

                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 14) {
                        Image(systemName: "person.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                            .frame(width: 64, height: 64)
                            .background(.white.opacity(0.16), in: Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text(viewModel.user?.name ?? "User")
                                .font(.title2.bold())
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                            Text(viewModel.user?.email ?? "")
                                .foregroundStyle(.white.opacity(0.68))
                                .lineLimit(1)
                                .minimumScaleFactor(0.68)
                            Text(viewModel.user?.role ?? "User")
                                .font(.caption.bold())
                                .lineLimit(1)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Brand.sky.opacity(0.24), in: Capsule())
                        }
                        .layoutPriority(1)
                        Spacer(minLength: 0)
                    }

                    HStack(spacing: 12) {
                        StatPill(value: "\(viewModel.books.count)", label: "Books")
                        StatPill(value: "\(viewModel.reservations.count)", label: "Requests")
                    }

                    Button(role: .destructive) {
                        viewModel.logout()
                    } label: {
                        Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
                            .font(.headline.weight(.bold))
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 18))
                    }
                }
                .padding(18)
                .foregroundStyle(.white)
                .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 28))
                .overlay(RoundedRectangle(cornerRadius: 28).stroke(.white.opacity(0.14)))
                .padding(.horizontal, 16)
            }
            .padding(.top, 32)
            .padding(.bottom, ResponsiveLayout.bottomContentPadding)
        }
    }
}

// MARK: - Notifications Sheet

private struct NotificationsSheet: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        PageTitle(title: "Notifications", subtitle: "\(viewModel.unreadNotificationCount) unread")
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.headline.bold())
                                .foregroundStyle(.white)
                                .frame(width: 42, height: 42)
                                .background(.white.opacity(0.12), in: Circle())
                        }
                    }
                    .padding(.trailing, 20)

                    if !viewModel.notifications.isEmpty {
                        Button {
                            Task { await viewModel.markAllNotificationsRead() }
                        } label: {
                            Text("Mark all as read")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(Brand.sky)
                                .padding(.horizontal, 16)
                        }
                    }

                    if viewModel.notifications.isEmpty {
                        EmptyInlineMessage(text: "No notifications yet.")
                            .padding(.horizontal, 16)
                            .padding(.top, 24)
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(viewModel.notifications) { notification in
                                NotificationCard(notification: notification)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .task { await viewModel.loadNotifications() }
    }
}

private struct NotificationCard: View {
    let notification: AppNotification

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: notification.read ? "bell" : "bell.badge.fill")
                .font(.title2)
                .foregroundStyle(notification.read ? .white.opacity(0.5) : Brand.sky)
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(.white)
                Text(notification.message)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.68))
                    .lineLimit(2)
                if let date = notification.createdAt?.prefix(10) {
                    Text(String(date))
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.4))
                }
            }
            Spacer()
            if !notification.read {
                Circle()
                    .fill(Brand.sky)
                    .frame(width: 10, height: 10)
            }
        }
        .padding(12)
        .background(.white.opacity(notification.read ? 0.06 : 0.12), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.1)))
    }
}

// MARK: - Admin Book Editor

private struct AdminBookEditorView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    let book: BookDTO?

    @State private var title = ""
    @State private var author = ""
    @State private var category = ""
    @State private var bookDescription = ""
    @State private var availability = "Available"
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var imageName = "book-cover.jpg"
    @State private var imageMimeType = "image/jpeg"

    private var isEditing: Bool { book != nil }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        PageTitle(title: isEditing ? "Edit book" : "Add book", subtitle: isEditing ? "Update inventory item" : "Create inventory item")
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.headline.bold())
                                .foregroundStyle(.white)
                                .frame(width: 42, height: 42)
                                .background(.white.opacity(0.12), in: Circle())
                        }
                    }

                    VStack(spacing: 14) {
                        CoverUploadPreview(imageData: imageData)
                        GlassTextField(title: "Title", text: $title, systemImage: "book.fill")
                        GlassTextField(title: "Author", text: $author, systemImage: "person.fill")

                        HStack(spacing: 12) {
                            Text("Category")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.white.opacity(0.7))
                            Spacer()
                            Picker("Category", selection: $category) {
                                ForEach(["General", "Design", "Technology", "Business", "Science", "Literature", "History"], id: \.self) { item in
                                    Text(item).tag(item)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.white)
                        }
                        .padding()
                        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))

                        if isEditing {
                            HStack(spacing: 12) {
                                Text("Availability")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(.white.opacity(0.7))
                                Spacer()
                                Picker("Availability", selection: $availability) {
                                    Text("Available").tag("Available")
                                    Text("Reserved").tag("Reserved")
                                }
                                .pickerStyle(.menu)
                                .tint(.white)
                            }
                            .padding()
                            .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
                        }

                        TextEditor(text: $bookDescription)
                            .frame(minHeight: 120)
                            .scrollContentBackground(.hidden)
                            .padding(12)
                            .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
                            .foregroundStyle(.white)
                            .overlay(alignment: .topLeading) {
                                if bookDescription.isEmpty {
                                    Text("Description")
                                        .foregroundStyle(.white.opacity(0.45))
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 20)
                                }
                            }

                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            Label(imageData == nil ? "Upload image" : "Image selected", systemImage: imageData == nil ? "photo.badge.plus" : "checkmark.circle.fill")
                                .font(.headline.weight(.bold))
                                .frame(maxWidth: .infinity).frame(height: 54)
                                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
                                .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.18)))
                        }
                        .foregroundStyle(.white)
                        .onChange(of: selectedPhoto) { _, item in
                            Task {
                                imageData = try? await item?.loadTransferable(type: Data.self)
                                imageName = "book-cover-\(Int(Date().timeIntervalSince1970)).jpg"
                                imageMimeType = "image/jpeg"
                            }
                        }

                        Button {
                            Task {
                                if isEditing, let book {
                                    await viewModel.updateBook(
                                        bookId: book.id,
                                        title: title, author: author,
                                        category: category, description: bookDescription,
                                        availability: availability,
                                        imageData: imageData,
                                        imageFileName: imageName,
                                        imageMimeType: imageMimeType,
                                        existingCoverImage: book.coverImage
                                    )
                                } else {
                                    await viewModel.createBook(
                                        title: title, author: author,
                                        category: category, description: bookDescription,
                                        availability: "Available",
                                        imageData: imageData,
                                        imageFileName: imageName,
                                        imageMimeType: imageMimeType
                                    )
                                }
                                if viewModel.errorMessage == nil { dismiss() }
                            }
                        } label: {
                            HStack {
                                if viewModel.isLoading { ProgressView().tint(.white) }
                                Text(isEditing ? "Update book" : "Save book").fontWeight(.heavy)
                            }
                            .frame(maxWidth: .infinity).frame(height: 58)
                            .background(LinearGradient(colors: [Brand.sky, Brand.purple], startPoint: .leading, endPoint: .trailing))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                        }
                        .disabled(viewModel.isLoading || title.isEmpty || author.isEmpty)
                    }
                    .padding(18)
                    .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 28))
                    .overlay(RoundedRectangle(cornerRadius: 28).stroke(.white.opacity(0.14)))
                }
                .padding(20)
            }
        }
        .onAppear {
            if let book {
                title = book.title
                author = book.author
                category = book.category
                bookDescription = book.description
                availability = book.availability
            } else {
                category = "General"
            }
        }
    }
}

// MARK: - Admin Book Card

private struct AdminBookCard: View {
    let book: BookDTO
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            BookCover(book: book)
                .frame(width: 60, height: 80)
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)
                Text(book.author)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.62))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                HStack(spacing: 8) {
                    Text(book.category)
                        .font(.caption2.weight(.bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Brand.sky.opacity(0.2), in: Capsule())
                    Text(book.availability)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(book.availability.contains("Available") ? .green : .orange)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }
            .layoutPriority(1)
            Spacer(minLength: 8)
            VStack(spacing: 8) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Brand.sky.opacity(0.3), in: RoundedRectangle(cornerRadius: 10))
                }
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.caption.bold())
                        .foregroundStyle(.red)
                        .frame(width: 32, height: 32)
                        .background(.red.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(12)
        .foregroundStyle(.white)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.12)))
    }
}

private struct DashboardStatCard: View {
    let label: String
    let value: String
    let delta: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14))

            Text(value)
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.68))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(delta)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.green)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.green.opacity(0.16), in: RoundedRectangle(cornerRadius: 8))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.14)))
    }
}

private struct AdminReservationCard: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let reservation: ReservationDTO

    private var normalizedStatus: String {
        reservation.status.lowercased()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(statusColor(reservation.status))
                    .frame(width: 4, height: 92)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(reservation.book?.title ?? "Reservation")
                                .font(.headline.weight(.heavy))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                            Text("Admin queue")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.62))
                            if let userName = reservation.user?.name {
                                Text("By: \(userName)")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.white.opacity(0.48))
                            }
                        }
                        Spacer()
                        Text(reservation.status)
                            .font(.caption.weight(.heavy))
                            .foregroundStyle(statusColor(reservation.status))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(statusColor(reservation.status).opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
                    }

                    Text(reservation.dueDate?.prefix(10).description ?? "Due date pending")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.56))

                    HStack(spacing: 8) {
                        if normalizedStatus == "pending" {
                            ActionButton(title: "Approve", icon: "checkmark.circle", color: .green) {
                                Task { await viewModel.updateReservationStatus(reservationId: reservation.id, status: .active) }
                            }
                        }
                        if normalizedStatus == "active" {
                            ActionButton(title: "Returned", icon: "checkmark.seal", color: Brand.sky) {
                                Task { await viewModel.updateReservationStatus(reservationId: reservation.id, status: .returned) }
                            }
                        }
                        if normalizedStatus == "pending" || normalizedStatus == "active" {
                            ActionButton(title: "Cancel", icon: "xmark.circle", color: .red) {
                                Task { await viewModel.cancelReservation(reservationId: reservation.id) }
                            }
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.14)))
    }
}

// MARK: - Header

private struct HeaderBand: View {
    let availableWidth: CGFloat
    let unreadCount: Int
    let onNotificationTap: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let width = min(proxy.size.width, availableWidth)
            let compact = width < 360
            let regular = width >= 430
            let logoSize: CGFloat = compact ? 42 : regular ? 52 : 48
            let titleSize: CGFloat = compact ? 25 : regular ? 30 : 27
            let horizontalPadding = ResponsiveLayout.horizontalPadding(for: width)

            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [Brand.navy.opacity(0.98), Brand.deepBlue.opacity(0.96)], startPoint: .leading, endPoint: .trailing)
                    .ignoresSafeArea(edges: .top)
                HStack(alignment: .center, spacing: compact ? 9 : 12) {
                    BookReserveLogo(size: logoSize, showShadow: false)
                        .frame(width: logoSize, height: logoSize)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("BookReserve")
                            .font(.system(size: titleSize, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.62)
                            .allowsTightening(true)
                        Text("Discover & Reserve")
                            .font(.system(size: compact ? 15 : regular ? 18 : 16, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.62))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .layoutPriority(1)
                    Spacer(minLength: compact ? 4 : 8)
                    Button(action: onNotificationTap) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: compact ? 23 : 26, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 44, height: 44)
                            if unreadCount > 0 {
                                Text("\(unreadCount)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.white)
                                    .padding(5)
                                    .background(.red, in: Circle())
                                    .offset(x: 7, y: 1)
                            }
                        }
                    }
                }
                .padding(.horizontal, horizontalPadding + (compact ? 2 : 6))
                .padding(.top, compact ? 12 : regular ? 18 : 16)
                .frame(maxWidth: ResponsiveLayout.contentMaxWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: ResponsiveLayout.headerHeight(for: availableWidth))
    }
}

// MARK: - Cards

private struct HeroSearchCard: View {
    let availableWidth: CGFloat
    let onTap: () -> Void

    var body: some View {
        let compact = availableWidth < 360
        let regular = availableWidth >= 430
        let iconSize: CGFloat = compact ? 58 : regular ? 72 : 66
        let cardPadding: CGFloat = compact ? 16 : regular ? 22 : 20
        let horizontalPadding = ResponsiveLayout.horizontalPadding(for: availableWidth)

        Button(action: onTap) {
            VStack(alignment: .leading, spacing: compact ? 14 : regular ? 18 : 16) {
                HStack(spacing: compact ? 12 : 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: compact ? 27 : regular ? 32 : 30, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: iconSize, height: iconSize)
                        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: compact ? 18 : 22))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Find your next read")
                            .font(.system(size: compact ? 20 : regular ? 24 : 22, weight: .heavy, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.68)
                            .allowsTightening(true)
                        Text("Books, authors, and genres")
                            .font(.system(size: compact ? 14 : regular ? 17 : 15, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.68))
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                    }
                    .layoutPriority(1)
                }
                HStack(spacing: compact ? 10 : 12) {
                    Image(systemName: "magnifyingglass").font(.system(size: compact ? 19 : regular ? 23 : 21, weight: .semibold))
                    Text("Title, author, category...")
                        .font(.system(size: compact ? 16 : regular ? 20 : 18, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.68)
                        .allowsTightening(true)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(.white.opacity(0.52))
                .padding(.horizontal, compact ? 14 : 18)
                .frame(height: compact ? 54 : regular ? 64 : 60)
                .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: compact ? 17 : 20))
            }
            .padding(cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(.white)
            .background(LinearGradient(colors: [Brand.navy.opacity(0.92), Brand.sky.opacity(0.92)], startPoint: .leading, endPoint: .trailing))
            .clipShape(RoundedRectangle(cornerRadius: compact ? 24 : 30))
            .shadow(color: .black.opacity(0.24), radius: 18, x: 0, y: 12)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: ResponsiveLayout.contentMaxWidth)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, horizontalPadding)
    }
}

private struct FeaturedBookCard: View {
    let book: BookDTO
    let availableWidth: CGFloat
    let onTap: () -> Void
    let onReserve: () -> Void

    private var cardWidth: CGFloat {
        ResponsiveLayout.featuredCardWidth(for: availableWidth)
    }

    private var coverWidth: CGFloat {
        if cardWidth < 250 { return 66 }
        if cardWidth < 280 { return 74 }
        return 82
    }

    private var cardHeight: CGFloat {
        cardWidth < 250 ? 140 : 148
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: cardWidth < 250 ? 10 : 12) {
                BookCover(book: book)
                    .frame(width: coverWidth, height: cardHeight - 36)
                VStack(alignment: .leading, spacing: 8) {
                    Text(book.title)
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                    Text(book.author)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.68))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    LanguageBadge(language: book.language)
                    ReserveButton(book: book, action: onReserve)
                }
                .layoutPriority(1)
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(width: cardWidth, height: cardHeight)
            .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.12)))
        }
        .buttonStyle(.plain)
    }
}

private struct BookGridCard: View {
    let book: BookDTO
    let onTap: () -> Void
    let onReserve: () -> Void

    private var isReserved: Bool {
        book.availability.localizedCaseInsensitiveContains("reserved")
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    BookCover(book: book)
                        .frame(height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    LanguageBadge(language: book.language)
                        .padding(6)
                }
                Text(book.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                Text(book.author)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                Spacer(minLength: 0)
                HStack {
                    AvailabilityBadge(availability: book.availability)
                    Spacer()
                    Button(action: onReserve) {
                        Image(systemName: "bookmark.fill")
                            .font(.caption2)
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(Brand.sky, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .disabled(isReserved)
                    .opacity(isReserved ? 0.5 : 1)
                }
            }
            .padding(10)
            .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.15)))
        }
        .buttonStyle(.plain)
    }
}

private struct BookListCard: View {
    let book: BookDTO
    let onTap: () -> Void
    let onReserve: () -> Void

    private var isReserved: Bool {
        book.availability.localizedCaseInsensitiveContains("reserved")
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack(alignment: .topTrailing) {
                    BookCover(book: book)
                        .frame(width: 92, height: 92)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    LanguageBadge(language: book.language)
                        .padding(4)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(book.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    Text(book.author)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(1)
                    HStack(spacing: 8) {
                        Text(book.category)
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(.white.opacity(0.15), in: Capsule())
                            .foregroundStyle(.white.opacity(0.9))
                        AvailabilityBadge(availability: book.availability)
                    }
                }
                Spacer(minLength: 0)
                Button(action: onReserve) {
                    Image(systemName: "bookmark.fill")
                        .font(.caption)
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Brand.sky, in: RoundedRectangle(cornerRadius: 12))
                }
                .disabled(isReserved)
                .opacity(isReserved ? 0.5 : 1)
            }
            .padding(14)
            .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.15)))
        }
        .buttonStyle(.plain)
    }
}

private struct ReservationCard: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let reservation: ReservationDTO
    @State private var showActions = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                if let book = reservation.book {
                    BookCover(book: book)
                        .frame(width: 66, height: 88)
                } else {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.white)
                        .frame(width: 66, height: 88)
                        .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(reservation.book?.title ?? "Reservation")
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    if let userName = reservation.user?.name, viewModel.isAdmin {
                        Text("By: \(userName)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    Text(reservation.status)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(statusColor(reservation.status))
                    Text(reservation.dueDate?.prefix(10).description ?? "Due date pending")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.58))
                }
                Spacer()
                Button { showActions.toggle() } label: {
                    Image(systemName: "ellipsis")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white.opacity(0.6))
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.1), in: Circle())
                }
            }
            .padding(12)

            if showActions {
                VStack(spacing: 8) {
                    if viewModel.isAdmin {
                        if reservation.status.lowercased() == "pending" {
                            ActionButton(title: "Approve", icon: "checkmark.circle", color: .green) {
                                Task { await viewModel.updateReservationStatus(reservationId: reservation.id, status: .active) }
                                showActions = false
                            }
                        }
                        if reservation.status.lowercased() == "active" {
                            ActionButton(title: "Mark Returned", icon: "arrow.uturn.backward", color: .cyan) {
                                Task { await viewModel.updateReservationStatus(reservationId: reservation.id, status: .returned) }
                                showActions = false
                            }
                        }
                    }
                    if reservation.status.lowercased() == "pending" || reservation.status.lowercased() == "active" {
                        ActionButton(title: "Cancel", icon: "xmark.circle", color: .red) {
                            Task { await viewModel.cancelReservation(reservationId: reservation.id) }
                            showActions = false
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.12)))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showActions)
    }
}

private struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity).frame(height: 40)
                .foregroundStyle(color)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

// MARK: - Animated Splash Screen

struct AnimatedSplashScreen: View {
    @State private var logoScale: CGFloat = 0.95
    @State private var logoRotation: Double = -3
    @State private var circleAngle: Double = 0
    @State private var progressAlpha: Double = 0.3
    @State private var wave1: Double = 0
    @State private var wave2: Double = 360
    @State private var orbFloat: Double = 0

    var body: some View {
        ZStack {
            animatedBackground

            decorativeCircles

            VStack(spacing: 0) {
                Spacer()

                IsometricBooksLogo(size: 180 * logoScale)
                    .rotationEffect(.degrees(logoRotation))

                Spacer().frame(height: 32)

                Text("BookReserve")
                    .font(.system(size: 42, weight: .bold, design: .default))
                    .foregroundStyle(.white)
                    .tracking(1)

                Spacer().frame(height: 12)

                Text("GÉRER • RÉSERVER • LIRE")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
                    .tracking(3)

                Spacer().frame(height: 48)

                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white.opacity(progressAlpha)))
                    .scaleEffect(1.5)

                Spacer().frame(height: 16)

                Text("Chargement...")
                    .font(.system(size: 16))
                    .foregroundStyle(.white.opacity(0.8))

                Spacer()
            }
            .padding(32)
        }
        .ignoresSafeArea()
        .onAppear { startAnimations() }
    }

    private var animatedBackground: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height

            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.067, green: 0.094, blue: 0.153),
                        Color(red: 0.122, green: 0.161, blue: 0.216),
                        Color(red: 0.192, green: 0.180, blue: 0.506),
                        Color(red: 0.263, green: 0.220, blue: 0.792)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                Canvas { context, size in
                    let cw = size.width
                    let ch = size.height

                    let x1 = cw * 0.2 + sin(wave1 * .pi / 180) * 40
                    let y1 = ch * 0.15 + cos(wave1 * .pi / 180) * 30
                    context.fill(
                        Path(ellipseIn: CGRect(x: x1 - 150, y: y1 - 150, width: 300, height: 300)),
                        with: .radialGradient(
                            Gradient(colors: [Color(red: 0.576, green: 0.773, blue: 0.992).opacity(0.12), .clear]),
                            center: CGPoint(x: x1, y: y1),
                            startRadius: 0,
                            endRadius: 150
                        )
                    )

                    let x2 = cw * 0.8 + sin(wave2 * .pi / 180) * 35
                    let y2 = ch * 0.35 + cos(wave2 * .pi / 180) * 25
                    context.fill(
                        Path(ellipseIn: CGRect(x: x2 - 125, y: y2 - 125, width: 250, height: 250)),
                        with: .radialGradient(
                            Gradient(colors: [Color(red: 0.769, green: 0.710, blue: 0.992).opacity(0.10), .clear]),
                            center: CGPoint(x: x2, y: y2),
                            startRadius: 0,
                            endRadius: 125
                        )
                    )

                    let x3 = cw * 0.5 + sin(orbFloat * .pi / 50) * 30
                    let y3 = ch * 0.7 + cos(orbFloat * .pi / 50) * 20
                    context.fill(
                        Path(ellipseIn: CGRect(x: x3 - 100, y: y3 - 100, width: 200, height: 200)),
                        with: .radialGradient(
                            Gradient(colors: [Color(red: 0.655, green: 0.953, blue: 0.816).opacity(0.08), .clear]),
                            center: CGPoint(x: x3, y: y3),
                            startRadius: 0,
                            endRadius: 100
                        )
                    )

                    for i in 0...20 {
                        let dotX = cw * CGFloat((i * 67 + 13) % 100) / 100
                        let dotY = ch * CGFloat((i * 43 + 7) % 100) / 100
                        let pulse = (sin((wave1 + Double(i) * 30) * .pi / 180) * 0.5 + 0.5) * 0.25
                        let radius: CGFloat = i % 4 == 0 ? 2.5 : 1.5
                        context.fill(
                            Path(ellipseIn: CGRect(x: dotX - radius, y: dotY - radius, width: radius * 2, height: radius * 2)),
                            with: .color(.white.opacity(pulse))
                        )
                    }
                }
            }
        }
    }

    private var decorativeCircles: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height

            context.rotate(by: .degrees(circleAngle))
            context.fill(
                Path(ellipseIn: CGRect(x: w * 0.5 - 150, y: h * 0.4 - 150, width: 300, height: 300)),
                with: .color(.white.opacity(0.05))
            )

            context.rotate(by: .degrees(-circleAngle * 1.4))
            context.fill(
                Path(ellipseIn: CGRect(x: w * 0.5 - 125, y: h * 0.6 - 125, width: 250, height: 250)),
                with: .color(Color(red: 0.259, green: 0.647, blue: 0.961).opacity(0.08))
            )
        }
    }

    private func startAnimations() {
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            logoScale = 1.05
        }
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            logoRotation = 3
        }
        withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
            circleAngle = 360
        }
        withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
            progressAlpha = 1.0
        }
        withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
            wave1 = 360
        }
        withAnimation(.linear(duration: 25).repeatForever(autoreverses: false)) {
            wave2 = 0
        }
        withAnimation(.linear(duration: 30).repeatForever(autoreverses: false)) {
            orbFloat = 100
        }
    }
}

// MARK: - Book Detail Sheet

private struct BookDetailSheet: View {
    let book: BookDTO
    let onReserve: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let compactHeight = size.height < 760
            let horizontalPadding = ResponsiveLayout.detailHorizontalPadding(for: size.width)
            let contentSpacing: CGFloat = compactHeight ? 12 : 16
            let coverHeight = ResponsiveLayout.detailCoverHeight(for: size)
            let titleSize = ResponsiveLayout.detailTitleSize(for: size)
            let buttonHeight: CGFloat = compactHeight ? 50 : 56
            let topPadding = max(proxy.safeAreaInsets.top, compactHeight ? 10 : 14)
            let bottomPadding = max(proxy.safeAreaInsets.bottom + 24, compactHeight ? 28 : 36)

            ZStack {
                AppBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: contentSpacing) {
                        BookCover(book: book)
                            .frame(maxWidth: .infinity)
                            .frame(height: coverHeight)

                        VStack(alignment: .leading, spacing: compactHeight ? 5 : 7) {
                            Text(book.title)
                                .font(.system(size: titleSize, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.78)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(book.author)
                                .font(.system(size: compactHeight ? 17 : 19, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.68))
                                .lineLimit(2)
                                .minimumScaleFactor(0.82)
                        }

                        DetailTagStack(book: book)

                        if book.isbn != nil || book.publishedDate != nil || book.pageCount != nil {
                            VStack(alignment: .leading, spacing: compactHeight ? 7 : 8) {
                                if let isbn = book.isbn {
                                    InfoRow(label: "ISBN", value: isbn)
                                }
                                if let date = book.publishedDate {
                                    InfoRow(label: "Published", value: String(date.prefix(10)))
                                }
                                if let pages = book.pageCount {
                                    InfoRow(label: "Pages", value: "\(pages)")
                                }
                            }
                            .padding(compactHeight ? 12 : 14)
                            .frame(maxWidth: .infinity)
                            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
                        }

                        Text(book.description)
                            .font(.system(size: compactHeight ? 16 : 17))
                            .foregroundStyle(.white.opacity(0.78))
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)

                        Button {
                            onReserve()
                            dismiss()
                        } label: {
                            Text(book.availability.localizedCaseInsensitiveContains("reserved") ? "Already reserved" : "Reserve this book")
                                .font(.headline.weight(.heavy))
                                .lineLimit(1)
                                .minimumScaleFactor(0.78)
                                .frame(maxWidth: .infinity)
                                .frame(height: buttonHeight)
                                .background(LinearGradient(colors: [Brand.sky, Brand.purple], startPoint: .leading, endPoint: .trailing))
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: compactHeight ? 17 : 20))
                        }
                        .disabled(book.availability.localizedCaseInsensitiveContains("reserved"))
                    }
                    .frame(maxWidth: min(ResponsiveLayout.contentMaxWidth, size.width - horizontalPadding * 2), alignment: .leading)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, topPadding)
                    .padding(.bottom, bottomPadding)
                }

                VStack {
                    HStack {
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.headline.bold())
                                .foregroundStyle(.white)
                                .frame(width: 42, height: 42)
                                .background(.black.opacity(0.28), in: Circle())
                                .overlay(Circle().stroke(.white.opacity(0.16), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, topPadding)

                    Spacer()
                }
            }
        }
    }
}

private struct DetailTagStack: View {
    let book: BookDTO

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                tags
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    DetailPill(icon: "folder", text: book.category)
                    DetailPill(icon: "star.fill", text: String(format: "%.1f", book.rating ?? 4.8))
                }
                HStack(spacing: 8) {
                    AvailabilityBadge(availability: book.availability)
                    LanguageBadge(language: book.language)
                }
            }
        }
    }

    @ViewBuilder
    private var tags: some View {
        DetailPill(icon: "folder", text: book.category)
        DetailPill(icon: "star.fill", text: String(format: "%.1f", book.rating ?? 4.8))
        AvailabilityBadge(availability: book.availability)
        LanguageBadge(language: book.language)
    }
}

// MARK: - Shared Components

private struct SectionHeader: View {
    let title: String
    let action: String

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.title2.weight(.heavy))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .layoutPriority(1)
            Spacer(minLength: 8)
            Text(action)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 15))
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}

private struct PageTitle: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.68)
                .allowsTightening(true)
            Text(subtitle)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.62))
                .lineLimit(2)
                .minimumScaleFactor(0.78)
        }
        .padding(.horizontal, 16)
    }
}

private struct CategoryScroller: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Binding var selectedCategory: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(viewModel.categories, id: \.self) { category in
                    CategoryChip(title: category, selected: selectedCategory == category, icon: "square.grid.2x2") {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

private struct LanguageScroller: View {
    @Binding var selectedLanguage: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                LanguageChip(code: "All", label: "All \u{1F30D}", selected: selectedLanguage == "All") { selectedLanguage = "All" }
                LanguageChip(code: "fr", label: "Fran\u{00E7}ais \u{1F1EB}\u{1F1F7}", selected: selectedLanguage == "fr") { selectedLanguage = "fr" }
                LanguageChip(code: "ar", label: "\u{0627}\u{0644}\u{0639}\u{0631}\u{0628}\u{064A}\u{0629} \u{1F1F8}\u{1F1E6}", selected: selectedLanguage == "ar") { selectedLanguage = "ar" }
            }
            .padding(.horizontal, 16)
        }
    }
}

private struct LanguageChip: View {
    let code: String
    let label: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if selected {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                }
                Text(label)
                    .font(.headline.weight(.heavy))
                    .lineLimit(1)
            }
            .padding(.horizontal, 16).frame(height: 44)
            .foregroundStyle(.white)
            .background(selected ? .white.opacity(0.22) : .white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(selected ? 0.64 : 0.34), lineWidth: 1.4))
        }
        .buttonStyle(.plain)
    }
}

private struct CategoryChip: View {
    let title: String
    let selected: Bool
    var icon: String = "square.grid.2x2"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if selected {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                }
                Text(title)
                    .font(.headline.weight(.heavy))
                    .lineLimit(1)
            }
            .padding(.horizontal, 16).frame(height: 44)
            .foregroundStyle(.white)
            .background(selected ? .white.opacity(0.22) : .white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(selected ? 0.64 : 0.34), lineWidth: 1.4))
        }
        .buttonStyle(.plain)
    }
}

private struct BookGrid: View {
    let books: [BookDTO]
    let onBookTap: (BookDTO) -> Void
    let onReserve: (BookDTO) -> Void

    private let columns = [
        GridItem(.adaptive(minimum: 136, maximum: 210), spacing: 14)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            ForEach(books) { book in
                BookGridCard(book: book) {
                    onBookTap(book)
                } onReserve: {
                    onReserve(book)
                }
            }
        }
        .padding(.horizontal, 16)
    }
}

private struct BookCover: View {
    let book: BookDTO

    var body: some View {
        AsyncImage(url: normalizedURL(book.coverImage)) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            default:
                ZStack {
                    LinearGradient(colors: [Brand.sky.opacity(0.75), Brand.purple.opacity(0.82)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    VStack(spacing: 8) {
                        Image(systemName: "book.closed.fill")
                            .font(.title)
                        Text(book.title)
                            .font(.caption.bold())
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                    }
                    .foregroundStyle(.white)
                    .padding(8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

private struct ReserveButton: View {
    let book: BookDTO
    let action: () -> Void

    private var isReserved: Bool {
        book.availability.localizedCaseInsensitiveContains("reserved")
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: isReserved ? "clock" : "checkmark.circle")
                    .font(.caption2.weight(.bold))
                Text(isReserved ? "Reserved" : "Available")
                    .font(.caption.weight(.heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .frame(maxWidth: .infinity).frame(height: 34)
            .background(isReserved ? .orange.opacity(0.2) : .green.opacity(0.2), in: RoundedRectangle(cornerRadius: 12))
            .foregroundStyle(isReserved ? .orange : .green)
        }
        .disabled(isReserved)
        .buttonStyle(.plain)
    }
}

private struct AvailabilityBadge: View {
    let availability: String

    private var isAvailable: Bool {
        availability.localizedCaseInsensitiveContains("available")
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: isAvailable ? "checkmark.circle" : "clock")
                .font(.caption2.weight(.bold))
            Text(isAvailable ? "Available" : "Reserved")
                .font(.caption2.weight(.heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(.horizontal, 8).padding(.vertical, 4)
        .foregroundStyle(isAvailable ? .green : .orange)
        .background((isAvailable ? Color.green : .orange).opacity(0.15), in: Capsule())
    }
}

private struct LanguageBadge: View {
    let language: String?

    var body: some View {
        if let lang = language {
            let flag: String = {
                switch lang {
                case "fr": return "\u{1F1EB}\u{1F1F7}"
                case "ar": return "\u{1F1F8}\u{1F1E6}"
                default: return ""
                }
            }()
            if !flag.isEmpty {
                Text(flag)
                    .font(.caption)
                    .padding(.horizontal, 4).padding(.vertical, 2)
                    .background(.black.opacity(0.3), in: RoundedRectangle(cornerRadius: 6))
            }
        }
    }
}

private struct DetailPill: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.caption2)
            Text(text)
                .font(.caption.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .foregroundStyle(.white.opacity(0.76))
        .background(.white.opacity(0.12), in: Capsule())
    }
}

private struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white.opacity(0.5))
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
    }
}

private struct ViewModeButton: View {
    let icon: String
    let label: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.caption.weight(.bold))
                Text(label).font(.subheadline.weight(.heavy))
            }
            .padding(.horizontal, 16).frame(height: 40)
            .foregroundStyle(.white)
            .background(selected ? .white.opacity(0.22) : .white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(selected ? 0.5 : 0.2)))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Navigation

private struct BottomNavigationContainer<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: ResponsiveLayout.navMaxWidth)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 12)
            .background(alignment: .bottom) {
                LinearGradient(
                    colors: [
                        Brand.violet.opacity(0),
                        Brand.indigo.opacity(0.92),
                        Brand.violet.opacity(0.98)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 136)
                .ignoresSafeArea(edges: .bottom)
            }
    }
}

private struct FloatingBottomNav: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        GeometryReader { proxy in
            let compact = proxy.size.width < 340
            let navHeight: CGFloat = compact ? 66 : 70
            let cornerRadius: CGFloat = compact ? 26 : 30

            HStack(spacing: 0) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    Button {
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                            selectedTab = tab
                        }
                    } label: {
                        VStack(spacing: compact ? 3 : 4) {
                            Image(systemName: tab.icon)
                                .font(.system(size: compact ? 18 : 20, weight: .heavy))
                            Text(compact ? tab.compactTitle : tab.title)
                                .font(.system(size: compact ? 9 : 10, weight: .bold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.64))
                        .frame(maxWidth: .infinity)
                        .frame(height: compact ? 58 : 62)
                        .background {
                            if selectedTab == tab {
                                RoundedRectangle(cornerRadius: 24)
                                    .fill(.white.opacity(0.20))
                                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.22), lineWidth: 1))
                                    .padding(5)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(height: navHeight)
            .background(Brand.navy.opacity(0.88), in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(.white.opacity(0.20), lineWidth: 1.2))
            .shadow(color: .black.opacity(0.28), radius: 18, x: 0, y: 10)
        }
        .frame(height: 70)
    }
}

private struct AdminFloatingBottomNav: View {
    @Binding var selectedTab: AdminTab

    var body: some View {
        GeometryReader { proxy in
            let compact = proxy.size.width < 340
            let navHeight: CGFloat = compact ? 66 : 70
            let cornerRadius: CGFloat = compact ? 26 : 30

            HStack(spacing: 0) {
                ForEach(AdminTab.allCases, id: \.self) { tab in
                    Button {
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                            selectedTab = tab
                        }
                    } label: {
                        VStack(spacing: compact ? 3 : 4) {
                            Image(systemName: tab.icon)
                                .font(.system(size: compact ? 18 : 20, weight: .heavy))
                            Text(compact ? tab.compactTitle : tab.title)
                                .font(.system(size: compact ? 9 : 10, weight: .bold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.64))
                        .frame(maxWidth: .infinity)
                        .frame(height: compact ? 58 : 62)
                        .background {
                            if selectedTab == tab {
                                RoundedRectangle(cornerRadius: 24)
                                    .fill(.white.opacity(0.20))
                                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.22), lineWidth: 1))
                                    .padding(5)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(height: navHeight)
            .background(Brand.navy.opacity(0.88), in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(.white.opacity(0.20), lineWidth: 1.2))
            .shadow(color: .black.opacity(0.28), radius: 18, x: 0, y: 10)
        }
        .frame(height: 70)
    }
}

// MARK: - Input Components

private struct SearchInput: View {
    @Binding var text: String
    var onSubmit: () -> Void = {}

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.title3.weight(.bold))
            TextField("Search by title, author, category...", text: $text)
                .textInputAutocapitalization(.never)
                .onSubmit { onSubmit() }
            if !text.isEmpty {
                Button { text = ""; onSubmit() } label: {
                    Image(systemName: "xmark.circle.fill")
                }
            }
        }
        .foregroundStyle(.white.opacity(0.72))
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.14)))
        .padding(.horizontal, 16)
    }
}

private struct GlassTextField: View {
    let title: String
    @Binding var text: String
    let systemImage: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.title3)
                .frame(width: 28)
                .foregroundStyle(.white.opacity(0.5))
            TextField(title, text: $text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .font(.title3.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .frame(height: 62)
        .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16))
        .overlay(alignment: .topLeading) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 8)
                .background(Brand.navy.opacity(0.86))
                .offset(x: 18, y: -10)
        }
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.15), lineWidth: 1.4))
    }
}

private struct GlassSecureField: View {
    let title: String
    @Binding var text: String
    @State private var isVisible = false

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "lock.fill")
                .font(.title3)
                .frame(width: 28)
                .foregroundStyle(.white.opacity(0.62))
            Group {
                if isVisible {
                    TextField(title, text: $text)
                } else {
                    SecureField(title, text: $text)
                }
            }
            .font(.title3.weight(.semibold))
            .textInputAutocapitalization(.never)
            Button { isVisible.toggle() } label: {
                Image(systemName: isVisible ? "eye.fill" : "eye.slash.fill")
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .frame(height: 62)
        .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16))
        .overlay(alignment: .topLeading) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 8)
                .background(Brand.navy.opacity(0.86))
                .offset(x: 18, y: -10)
        }
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.15), lineWidth: 1.4))
    }
}

private struct CoverUploadPreview: View {
    let imageData: Data?

    var body: some View {
        ZStack {
            if let imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "photo")
                        .font(.largeTitle)
                    Text("Book cover preview")
                        .font(.headline.weight(.bold))
                }
                .foregroundStyle(.white.opacity(0.7))
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 180)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.14)))
    }
}

private struct StatPill: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.weight(.heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(label)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.62))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct EmptyBooksView: View {
    var body: some View {
        EmptyInlineMessage(text: "No books found. Check the backend or import books.")
            .padding(.horizontal, 16)
            .padding(.top, 40)
    }
}

private struct EmptyInlineMessage: View {
    let text: String

    var body: some View {
        VStack(spacing: 12) {
            BookReserveLogo(size: 56, showShadow: false)
            Text(text)
                .font(.headline)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.white.opacity(0.72))
        .frame(maxWidth: .infinity)
        .padding(28)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.12)))
    }
}

// MARK: - Background

private struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Brand.navy, Brand.indigo, Brand.violet],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            FloatingStars()
        }
        .ignoresSafeArea()
    }
}

private struct FloatingStars: View {
    private let points: [(CGFloat, CGFloat, CGFloat)] = [
        (0.16, 0.18, 2), (0.52, 0.09, 1.6), (0.83, 0.22, 1.4), (0.49, 0.40, 2),
        (0.15, 0.66, 1.6), (0.53, 0.70, 2.2), (0.84, 0.82, 1.8), (0.31, 0.86, 1.4),
        (0.77, 0.55, 1.4), (0.21, 0.42, 1.2), (0.50, 0.82, 1.4)
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(points.indices, id: \.self) { index in
                let point = points[index]
                Circle()
                    .fill(.white.opacity(index.isMultiple(of: 2) ? 0.22 : 0.12))
                    .frame(width: point.2, height: point.2)
                    .position(x: proxy.size.width * point.0, y: proxy.size.height * point.1)
            }
        }
    }
}

// MARK: - Brand Colors

private enum Brand {
    static let navy = Color(red: 0.05, green: 0.09, blue: 0.16)
    static let deepBlue = Color(red: 0.08, green: 0.21, blue: 0.58)
    static let indigo = Color(red: 0.15, green: 0.16, blue: 0.48)
    static let violet = Color(red: 0.25, green: 0.17, blue: 0.75)
    static let sky = Color(red: 0.24, green: 0.52, blue: 0.95)
    static let purple = Color(red: 0.55, green: 0.31, blue: 0.93)
}

// MARK: - Helpers

private func normalizedURL(_ value: String?) -> URL? {
    guard let value, !value.isEmpty else { return nil }
    let fixed = value.replacingOccurrences(of: "http://localhost:3000", with: "http://127.0.0.1:3000")
    return URL(string: fixed)
}

private func statusColor(_ status: String) -> Color {
    switch status.lowercased() {
    case "active", "approved": return .green
    case "returned": return .cyan
    case "cancelled": return .red
    default: return .orange
    }
}

private func statusIcon(_ status: String) -> String {
    switch status.lowercased() {
    case "all": return "list.bullet"
    case "pending": return "clock"
    case "active", "approved": return "checkmark.circle"
    case "returned": return "arrow.uturn.backward"
    case "cancelled": return "xmark.circle"
    default: return "questionmark.circle"
    }
}

#Preview {
    ContentView()
}
