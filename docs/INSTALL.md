# Installing WristPilot

WristPilot is distributed as an **unsigned** iPhone + Watch companion IPA. WatchBridge signs it with your Apple ID, installs the iPhone host, provisions the paired Watch, and pushes the Watch app.

## Requirements

- iPhone on **iOS 16 or later**, Apple Watch on **watchOS 9 or later**.
- OpenCode V2 running on a computer or server.
- A free or paid Apple ID.
- WatchBridge 0.1.8 or later.
- One free sideload slot if you use a free Apple ID. LiveContainer cannot host the Watch extension.
- A USB cable for the initial Watch preparation.

## 1. Download the IPA

Get [`WristPilot.ipa`](https://github.com/notvsus/wristpilot/releases/latest) from GitHub Releases. Keep it somewhere easy to select in WatchBridge.

## 2. Install WatchBridge on Fedora

```sh
sudo dnf install ./WatchBridge-0.1.8-1.x86_64.rpm
sudo systemctl enable --now usbmuxd
watchbridge
```

WatchBridge also needs WebKitGTK 4.1, a Secret Service keyring such as GNOME Keyring, and xdg-desktop-portal. On other platforms, use the matching package from [WatchBridge releases](https://github.com/AdminZachary/WatchBridge/releases).

## 3. Prepare the Watch

1. Connect the paired iPhone by USB and trust the computer.
2. In WatchBridge, select the device and request Watch preparation.
3. On the Watch, open **Settings → Privacy & Security → Developer Mode**, enable it, restart, and confirm.
4. Return to WatchBridge and check the device state again.

The Watch must remain paired to that iPhone. WatchBridge currently supports one paired Watch per iPhone.

## 4. Sign and install

1. Sign in with your Apple ID in WatchBridge.
2. Select `WristPilot.ipa`.
3. WatchBridge verifies the iPhone host and `Watch/WristPilot.app`, provisions both, signs them, and installs the phone and Watch apps.
4. Open **WristPilot** on the Watch once to confirm it launches.

A free Apple ID profile expires after **7 days**. WatchBridge can re-sign and renew before expiry; keep the phone available over USB or configured Wi-Fi.

## 5. Configure the server

Open **WristPilot** on the iPhone and enter:

- **Server URL:** your OpenCode HTTPS URL, typically the OpenTunnel address shown by:

  ```sh
  opencode api GET /api/info | jq -r '.urls[]'
  ```

- **Server password:** the Basic-auth password from your OpenCode service configuration. On this machine it is stored at `~/.config/opencode/service.json` under `password`.

Tap **Test & Save**. The app checks `/api/info`, stores the settings in Keychain, and sends them to the Watch over WatchConnectivity.

## Troubleshooting

| Symptom | What to check |
|---|---|
| Watch says to open the iPhone app | Open the iPhone host once, tap Test & Save again, then reopen the Watch app. |
| “Wrong password” | Re-enter the password. WristPilot uses HTTP Basic auth with username `opencode`. |
| “Can’t reach server” | Confirm the OpenTunnel URL loads `/api/info` from the phone, or use a reachable Tailscale/local address. |
| No pending approvals | WristPilot polls while open. Pull to refresh and confirm the request is still pending on the server. |
| Watch app missing after phone install | Re-run the Watch installation step in WatchBridge and check Watch Developer Mode/provisioning. |
| App stops launching after a week | Renew the free development profile with WatchBridge. |

## Updating

Install the newest IPA with WatchBridge. Your server settings normally remain in Keychain; after a bundle-ID change or clean reinstall, open the iPhone app and save them again.