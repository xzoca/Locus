# Drift

Free and open-source iPhone location teleport. Tap the map, search a place, or ride a route — Drift injects coordinates through Apple's **developer location service** into `locationd`, so Maps (and Snap Map) see the spoofed GPS, not just a Wi-Fi lookup outdoor GPS will overwrite.

Based on [Locus](https://github.com/ChrisMack32/Locus) by ChrisMack32 (MIT).

## Features

- One-tap teleport (map pin or place search)
- Live joystick with per-mode speed
- Walk / Run / Cycle / Drive / **Train / Plane** modes
- **Speed dial** — 0.5×–3× multiplier or an exact mph / km/h value, with reset-to-default
- **Ban guard** — warns when a speed is implausible for the mode
- **End Session** — one big button restores your real GPS (no app-killing)
- Walk/Drive routing on real roads (MapKit); Planes fly a direct line
- GPX import / export, draw-your-own path, favorites & recents
- Background keep-alive + live status bar
- Fully on-device — no analytics, nothing uploaded

## Tunnel (Clash Mi)

Drift needs a loopback tunnel that routes `10.7.0.1` back into the iPhone itself. Clash Mi (free, App Store) does it with the community loopback profile:

```
https://raw.githubusercontent.com/tom-snow/Sidestore-ClashMi/master/profile_full.yaml
```

Copy the link → Clash Mi → **Import from clipboard** → switch on, keep mode on **Rule**. Full steps in [SETUP.md](SETUP.md).

## How it works

Drift uses the MIT-licensed [idevice](https://github.com/jkcoxson/idevice) FFI to talk to Apple's DVT location simulation over an on-device developer tunnel (the same class of mechanism Xcode uses).

**iOS 18–26:** import an **RPPairing** file once from [idevice_pair](https://github.com/jkcoxson/idevice_pair/releases), then connect Clash Mi.

**iOS 27:** Settings → **Pair on this iPhone** — no computer needed for pairing.

Start a teleport on Wi-Fi first; the session can keep working on cellular afterward.

### Pokémon GO & similar games

Drift spoofs location the same way Xcode's developer tools do. Apps that trust the system location (Apple Maps, Snap Map) follow it. **Pokémon GO runs its own checks and usually rejects simulated GPS** — that's expected, not a bug, and there is no supported fix in this app.

## Build

Building from source needs an Apple Developer account (free or paid) for code signing.

1. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen) if needed: `brew install xcodegen`
2. Generate and open:

```bash
xcodegen generate
open Drift.xcodeproj
```

3. Pick your team under Xcode → Drift target → Signing & Capabilities.

Bundle ID: `com.mark.drift`

## License

MIT. `Vendor/idevice` contains the idevice FFI (MIT). Drift is based on Locus by ChrisMack32 and is an independent open-source project.
