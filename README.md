# OpenCode Watch

[![Build IPA](https://github.com/notvsus/opencode-watch/actions/workflows/build.yml/badge.svg)](https://github.com/notvsus/opencode-watch/actions/workflows/build.yml)

[Download the IPA from GitHub Releases](https://github.com/notvsus/opencode-watch/releases/latest)

A native Apple Watch client for [OpenCode](https://opencode.ai) sessions running on your own computer or server. Built for sideloading: it ships as an unsigned iPhone host + Watch app IPA that [WatchBridge](https://github.com/AdminZachary/WatchBridge) can sign and install from Linux without Xcode.

## What it does

- Lists recent OpenCode sessions with running/idle status and pending-request counts.
- Shows pending permission requests across sessions: session title, action, and resources.
- Approve or deny from the Watch: **Allow once**, **Always allow**, **Deny**.
- Send a dictated/text prompt into a session.
- Polls every 8 seconds while open and supports pull to refresh.
- iPhone companion app stores the server URL and password in Keychain and syncs them to the Watch over WatchConnectivity.

## Requirements

- iPhone on iOS 16 or later, Apple Watch on watchOS 9 or later.
- OpenCode V2 server reachable over HTTPS (for example the OpenTunnel URL from `opencode api GET /api/info`) or local/tailnet HTTP.
- A free or paid Apple ID for sideloading.
- A Linux machine with `usbmuxd`, WebKitGTK 4.1, Secret Service keyring and xdg-desktop-portal for WatchBridge.
- Watch Developer Mode enabled (WatchBridge can request the switch; you confirm on the Watch).

## Install (Linux, no Xcode)

LiveContainer cannot host a Watch extension, so install this IPA natively with WatchBridge instead. It takes one sideload slot, and WatchBridge can renew it before the 7-day free-profile expiry.

1. Download the latest `OpenCodeWatch.ipa` from [GitHub Releases](https://github.com/notvsus/opencode-watch/releases/latest).
2. Install WatchBridge for Fedora:

   ```sh
   sudo dnf install ./WatchBridge-0.1.8-1.x86_64.rpm
   sudo systemctl enable --now usbmuxd
   watchbridge
   ```

3. Connect the paired iPhone by USB, trust the computer, and follow WatchBridge:
   - Prepare the Watch for Developer Mode, enable it on the Watch, restart, confirm.
   - Sign in with your Apple ID.
   - Select `OpenCodeWatch.ipa`. WatchBridge verifies the iPhone host and embedded `Watch/OpenCodeWatch.app`, signs both, installs the phone app and pushes the Watch app.
4. Open **OpenCode Watch** on the iPhone and enter:
   - **Server URL**: the HTTPS OpenTunnel URL from `opencode api GET /api/info` (or `http://<tailnet-name>:<port>` if reachable). On this machine the password is in `~/.config/opencode/service.json` under `password`.
   - **Server password**: your OpenCode Basic-auth password.
   - Tap **Test & Save**. The settings are stored in Keychain and sent to the Watch.
5. Open **OpenCode** on the Watch. You should see waiting approvals and recent sessions.

## Security notes

- The Watch app talks directly to your OpenCode server using HTTP Basic auth. Credentials live in the Watch/iPhone Keychain.
- The IPA allows arbitrary HTTP loads so tailnet/local HTTP addresses work; prefer the HTTPS OpenTunnel URL or a trusted Tailscale path.
- The Watch app is a foreground remote: it polls while open. Background notifications still come from the official OpenCode iPhone app mirrored to your Watch.

## Build

Requires macOS with Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen), or use GitHub Actions `macos-latest` through the included cloud build spec:

```sh
cloudbuild run --runner macos-latest --timeout 30 \
  --command 'bash scripts/ci-build.sh' \
  --artifact 'build/OpenCodeWatch.ipa' --out ./dist
```

The script generates the Xcode project, archives an unsigned build, verifies the embedded `Watch/*.app`, and packages `build/OpenCodeWatch.ipa`.

## Project layout

- `Shared/` — Keychain config store and OpenCode HTTP API client.
- `HostApp/` — iPhone setup/companion app.
- `WatchApp/` — watchOS SwiftUI app.
- `project.yml` — XcodeGen project definition.
- `scripts/ci-build.sh` — archive + IPA packaging.

## License

MIT
