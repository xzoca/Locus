import SwiftUI

/// Speed dial: multiplier chips, exact mph/kmh override, reset, ban-guard warning.
struct SpeedSheet: View {
    @EnvironmentObject private var session: SpoofSession
    @Environment(\.dismiss) private var dismiss

    @State private var customText = ""

    private let multipliers: [Double] = [0.5, 1.0, 1.5, 2.0, 3.0]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Mode", selection: $session.travelMode) {
                        ForEach(TravelMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: session.travelMode) { _, _ in
                        Haptics.tap(.light)
                    }
                } header: {
                    Text("Mode")
                } footer: {
                    Text("Base \(speedText(session.travelMode.baseSpeed)) · changing mode or speed mid-route applies on the next leg.")
                }

                Section {
                    HStack(spacing: 8) {
                        ForEach(multipliers, id: \.self) { m in
                            multiplierChip(m)
                        }
                    }
                    .frame(maxWidth: .infinity)
                } header: {
                    Text("Multiplier")
                } footer: {
                    Text("Scales the mode's base speed. Tapping a chip clears any exact speed.")
                }

                Section {
                    HStack(spacing: 12) {
                        TextField("Exact speed", text: $customText)
                            .keyboardType(.decimalPad)
                            .font(.body.monospaced())
                        Picker("Unit", selection: $session.speedUnit) {
                            ForEach(SpeedUnit.allCases) { unit in
                                Text(unit.label).tag(unit)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 120)
                        Button("Apply") {
                            applyCustom()
                        }
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(DriftTheme.accent)
                    }
                } header: {
                    Text("Exact speed")
                } footer: {
                    Text("Overrides the multiplier with a fixed value — useful for larping a known speed limit.")
                }

                Section {
                    HStack {
                        Text("Moving at")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(previewText)
                            .font(.title3.monospaced().weight(.semibold))
                            .foregroundStyle(.primary)
                    }
                    if let warning = session.speedWarning {
                        Label(warning, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(DriftTheme.statusBad)
                    }
                } header: {
                    Text("Preview")
                } footer: {
                    Text("Snap checks whether speeds are physically plausible. Keep it believable and the bitmoji behaves — driving under ~65 mph is what makes the car show up.")
                }

                Section {
                    Button {
                        resetToDefault()
                    } label: {
                        Label("Reset to default", systemImage: "arrow.counterclockwise")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.primary)
                    }
                }
            }
            .navigationTitle("Speed")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                if let custom = session.customSpeed {
                    customText = String(format: "%.0f", custom)
                }
            }
        }
    }

    private func multiplierChip(_ m: Double) -> some View {
        let selected = session.customSpeed == nil && abs(session.speedMultiplier - m) < 0.001
        return Button {
            Haptics.tap(.light)
            session.speedMultiplier = m
            session.customSpeed = nil
            customText = ""
        } label: {
            Text(String(format: m == m.rounded() ? "%.0f×" : "%.1f×", m))
                .font(.subheadline.weight(.bold))
                .foregroundStyle(selected ? .black : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    Capsule().fill(selected ? DriftTheme.accent : Color.primary.opacity(0.08))
                )
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func applyCustom() {
        let cleaned = customText.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(cleaned), value > 0 else {
            session.lastError = "Enter a valid speed number."
            customText = ""
            return
        }
        Haptics.tap(.light)
        session.customSpeed = value
    }

    private func resetToDefault() {
        Haptics.warning()
        session.speedMultiplier = 1.0
        session.customSpeed = nil
        session.speedUnit = .mph
        customText = ""
    }

    private var previewText: String {
        speedText(session.effectiveSpeed)
    }

    private func speedText(_ mps: Double) -> String {
        let value = session.speedUnit.fromMPS(mps)
        return String(format: "%.1f %@", value, session.speedUnit.label)
    }
}
