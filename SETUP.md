# Drift — install, build & first drift

## 1. Build & run (from your Mac)

1. Open Terminal in the Drift folder.
2. If you don't have XcodeGen yet: `brew install xcodegen`
3. Generate the project: `xcodegen generate`
4. Open **Drift.xcodeproj** (the new one — if an old `Locus.xcodeproj` folder is still in Finder, drag it to the trash).
5. Select the **Drift** target → **Signing & Capabilities** → pick your Apple ID team (same one you used for Locus).
6. Connect your iPhone → choose it in the device menu → **Run**.
   - First run: iOS may ask you to trust the developer — Settings › General › VPN & Device Management.

> If Xcode throws weird errors after a pull: **Product → Clean Build Folder**, then Run again.

## 2. Pairing (one time)

### On iOS 18–26 (your case)

1. On the Mac, download [idevice_pair](https://github.com/jkcoxson/idevice_pair/releases).
2. Plug in the iPhone, unlock, tap Trust.
3. Generate an **RPPairing** file (not the SideStore lockdown `.mobiledevicepairing`).
4. AirDrop / Share → open in **Drift**, or copy the plist text and use **Paste from clipboard**.

> Drift is a brand-new app with fresh storage — re-import the pairing file even if you already did it in Locus. It takes 10 seconds and you only have the file already.

### On iOS 27 (future)

Settings → **Pair on this iPhone** → confirm the 6-digit code under Developer Mode.

## 3. Tunnel (Clash Mi)

1. Install **Clash Mi** from the App Store (free).
2. Copy this profile link:

   ```
   https://raw.githubusercontent.com/tom-snow/Sidestore-ClashMi/master/profile_full.yaml
   ```

3. Open Clash Mi → **Import from clipboard** → continue.
4. Keep the mode switch on **Rule** and flip the connect switch on (approve the VPN prompt).

Drift detects the tunnel automatically — the status pill at the top flips from "Enable Clash Mi" to "Not Spoofing" when the tunnel is live.

## 4. First drift

1. On Wi-Fi: tap the map to drop a pin → **Teleport**.
2. Check Snap Map — you're there.
3. **End Session** restores your real GPS in one tap. Then just switch Clash Mi off manually (iOS doesn't let one app control another app's VPN).
4. Routes: pick a mode (Drive / Train / Plane), set speed on the speedometer chip, tap the route icon → set start/end → **Follow route**.

## 5. Speed control

- Speedometer chip in the tray → **Speed** sheet.
- Multiplier chips (0.5×–3×) scale the mode's base speed; **Exact speed** overrides with a fixed mph/kmh value; **Reset to default** puts everything back.
- Changes apply live — mid-route too.
- Ban guard: if a speed is implausible for the mode, the sheet shows a warning. Keep Drive under ~65 mph so Snap shows the car bitmoji.

## 6. App icon (optional, 5 minutes)

1. Download [Icon Composer](https://developer.apple.com/icon-composer/) (free, from Apple).
2. Open it → File → New Icon.
3. Import `DriftIcon1024.png` as the single layer (or rebuild layers if you're feeling fancy).
4. File → Export → save as **AppIcon.icon** (a folder-like package).
5. In Finder: replace the existing `AppIcon.icon` in the Drift folder with the new one (same name).
6. `xcodegen generate` again → Run. New icon on the home screen.

## 7. Donations link (optional, 1 minute)

Open `Locus/Features/Settings/SettingsView.swift` and edit one line:

```swift
static let donationURL = URL(string: "https://github.com/xzoca/Locus")!
```

Swap in your own Ko-fi / GitHub Sponsors / Revolut.me link. It shows under Settings → Support with a Copy button.

## Troubleshooting

- **"Could not open the developer tunnel"** → Clash Mi isn't connected, or its mode isn't Rule. First drift must be on Wi-Fi.
- **Status pill stuck on "Enable Clash Mi"** → the tunnel isn't routing 10.7.0.1 yet; reconnect Clash Mi.
- **Old Locus app still on the phone** → it's a separate app (different bundle ID). Delete it whenever you like.
- **Pokémon GO "Failed to detect location"** → expected; see the README.
