import SwiftUI
import NetworkExtension

struct RootView: View {
    @EnvironmentObject private var session: SpoofSession
    @EnvironmentObject private var pairing: PairingStore
    @State private var showSettings = false
    @State private var showPlaces = false

    var body: some View {
        // Bottom chrome is a sibling overlay aligned to the bottom — no full-screen
        // Spacer layer that can steal / pass map taps through the tray.
        ZStack(alignment: .bottom) {
            MapHomeView()

            BottomControlsView(
                showSettings: $showSettings,
                showPlaces: $showPlaces
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showPlaces) {
            PlacesView()
        }
        .alert("Drift", isPresented: Binding(
            get: { session.lastError != nil },
            set: { if !$0 { session.lastError = nil } }
        )) {
            Button("OK", role: .cancel) { session.lastError = nil }
        } message: {
            Text(session.lastError ?? "")
        }
    }
}

struct StatusBarView: View {
    @EnvironmentObject private var session: SpoofSession
    @Environment(\.scenePhase) private var scenePhase

    @State private var tunnelConnected = TunnelStatus.isConnected
    @State private var restoredFlash = false

    private enum Display {
        case notSpoofing
        case connectTunnel
        case status(String)
    }

    private var display: Display {
        if restoredFlash {
            return .status("Location restored")
        }
        switch session.status {
        case .idle:
            return tunnelConnected ? .notSpoofing : .connectTunnel
        case .connecting:
            return .status("Connecting…")
        case .active:
            return .status("Spoofing")
        case .reconnecting:
            return .status("Reconnecting…")
        case .dropped(let reason):
            return .status(reason.isEmpty ? "Disconnected" : "Disconnected — \(reason)")
        }
    }

    private var color: Color {
        switch display {
        case .notSpoofing:
            return Color.primary.opacity(0.55)
        case .connectTunnel:
            return DriftTheme.accent
        case .status:
            switch session.status {
            case .active: return DriftTheme.statusGood
            case .connecting, .reconnecting: return DriftTheme.statusWarn
            case .dropped: return DriftTheme.statusBad
            case .idle: return restoredFlash ? DriftTheme.statusGood : Color.primary.opacity(0.55)
            }
        }
    }

    private var title: String {
        switch display {
        case .notSpoofing: return "Not Spoofing"
        case .connectTunnel: return "Enable Clash Mi"
        case .status(let text): return text
        }
    }

    var body: some View {
        statusContent
            .onAppear { refreshTunnel() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { refreshTunnel() }
            }
            .onChange(of: session.status) { _, _ in
                refreshTunnel()
            }
            .onChange(of: session.lastRestoredAt) { _, newValue in
                guard newValue != nil else { return }
                restoredFlash = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                    restoredFlash = false
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .NEVPNStatusDidChange)) { _ in
                // Clash Mi connection changes show up here even though we don't own the VPN.
                refreshTunnel()
            }
            .task(id: scenePhase) {
                guard scenePhase == .active else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                    refreshTunnel()
                }
            }
    }

    private var statusContent: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .shadow(color: color.opacity(0.7), radius: 4)

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)

            Spacer(minLength: 8)

            if case .connectTunnel = display {
                Image(systemName: "lock.shield.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DriftTheme.accent)
            } else if case .active = session.status, let sim = session.simulated {
                Text(String(format: "%.4f, %.4f", sim.latitude, sim.longitude))
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .driftGlass(.clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func refreshTunnel() {
        tunnelConnected = TunnelStatus.isConnected
    }
}

struct BottomControlsView: View {
    @EnvironmentObject private var session: SpoofSession
    @EnvironmentObject private var pairing: PairingStore
    @Binding var showSettings: Bool
    @Binding var showPlaces: Bool

    @State private var showSpeedSheet = false

    private let trayShape = RoundedRectangle(cornerRadius: 28, style: .continuous)

    var body: some View {
        VStack(spacing: 12) {
            if session.joystickActive {
                JoystickPad { vector in
                    session.updateJoystick(vector: vector)
                }
                .frame(width: 148, height: 148)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }

            // Modes + speed dial
            HStack(spacing: 5) {
                ForEach(TravelMode.allCases) { mode in
                    modeChip(mode)
                }
                Spacer(minLength: 0)
                speedChip
            }

            HStack(spacing: 8) {
                trayIcon("gearshape.fill") {
                    Haptics.tap(.light)
                    showSettings = true
                }
                trayIcon("star.fill") {
                    Haptics.tap(.light)
                    showPlaces = true
                }

                Button {
                    Haptics.tap(.light)
                    if session.joystickActive {
                        session.stopJoystick()
                    } else {
                        session.startJoystick(pairing: pairing)
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "dot.circle.and.hand.point.up.left.fill")
                        Text(session.joystickActive ? "On" : "Joy")
                            .lineLimit(1)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(session.joystickActive ? .black : .primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        Capsule().fill(session.joystickActive ? DriftTheme.accent : Color.primary.opacity(0.08))
                    )
                    .contentShape(Capsule())
                }
                .buttonStyle(PressableButtonStyle())

                Spacer(minLength: 0)
            }

            primaryRow
        }
        .padding(14)
        .driftGlass(.regular, in: trayShape)
        // Whole tray absorbs taps so near-misses don't fall through to the map.
        .contentShape(trayShape)
        .sheet(isPresented: $showSpeedSheet) {
            SpeedSheet()
                .presentationDetents([.medium, .large])
        }
    }

    private var primaryRow: some View {
        HStack(spacing: 10) {
            if session.isSpoofing {
                Button {
                    Haptics.tap(.medium)
                    teleport()
                } label: {
                    Label("Teleport", systemImage: "paperplane.fill")
                        .font(.body.weight(.bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Capsule().fill(DriftTheme.accent))
                        .contentShape(Capsule())
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(session.isBusy)

                Button {
                    Haptics.success()
                    session.stop(pairing: pairing)
                } label: {
                    Label("End Session", systemImage: "location.slash.fill")
                        .font(.body.weight(.bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Capsule().fill(DriftTheme.danger))
                        .contentShape(Capsule())
                }
                .buttonStyle(PressableButtonStyle())
            } else {
                Button {
                    Haptics.tap(.medium)
                    teleport()
                } label: {
                    Label("Teleport", systemImage: "paperplane.fill")
                        .font(.body.weight(.bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Capsule().fill(DriftTheme.accent))
                        .contentShape(Capsule())
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(session.isBusy)
            }
        }
    }

    private func teleport() {
        guard let pin = session.pin else {
            session.lastError = "Tap the map to drop a pin first."
            return
        }
        session.teleport(to: pin, pairing: pairing)
    }

    private func modeChip(_ mode: TravelMode) -> some View {
        let selected = session.travelMode == mode
        return Button {
            Haptics.tap(.light)
            session.travelMode = mode
        } label: {
            Image(systemName: mode.icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(selected ? .black : .primary)
                .frame(width: 38, height: 40)
                .background(
                    Capsule().fill(selected ? DriftTheme.accent : Color.primary.opacity(0.08))
                )
                .contentShape(Capsule())
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(mode.title)
    }

    private var speedChip: some View {
        Button {
            Haptics.tap(.light)
            showSpeedSheet = true
        } label: {
            Image(systemName: "speedometer")
                .font(.body.weight(.semibold))
                .foregroundStyle(session.customSpeed != nil || session.speedMultiplier != 1.0 ? .black : .primary)
                .frame(width: 38, height: 40)
                .background(
                    Capsule().fill(
                        session.customSpeed != nil || session.speedMultiplier != 1.0
                            ? DriftTheme.accent
                            : Color.primary.opacity(0.08)
                    )
                )
                .contentShape(Capsule())
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Speed control")
    }

    private func trayIcon(_ systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Color.primary.opacity(0.08)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

struct IconButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.body.weight(.semibold))
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .driftGlass(.interactive, in: Circle())
        .foregroundStyle(.primary)
    }
}
