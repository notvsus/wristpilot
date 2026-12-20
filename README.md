<div align="center">
  <img src="docs/assets/banner.png" alt="WristPilot — your OpenCode agent, on your wrist" width="100%" />

  **Native Apple Watch control for OpenCode.**

  [![Build IPA](https://github.com/notvsus/wristpilot/actions/workflows/build.yml/badge.svg)](https://github.com/notvsus/wristpilot/actions/workflows/build.yml)
  [![Latest release](https://img.shields.io/github/v/release/notvsus/wristpilot?display_name=tag)](https://github.com/notvsus/wristpilot/releases/latest)
  [![Downloads](https://img.shields.io/github/downloads/notvsus/wristpilot/total)](https://github.com/notvsus/wristpilot/releases)
  [![License](https://img.shields.io/github/license/notvsus/wristpilot)](LICENSE)
  ![watchOS 9+](https://img.shields.io/badge/watchOS-9%2B-111827)
  ![iOS 16+](https://img.shields.io/badge/iOS-16%2B-111827)
  ![SwiftUI](https://img.shields.io/badge/SwiftUI-native-F05138)

  **[Download the IPA](https://github.com/notvsus/wristpilot/releases/latest) · [Install guide](docs/INSTALL.md) · [Architecture](docs/ARCHITECTURE.md) · [Contributing](CONTRIBUTING.md)**
</div>

## What it does

The official OpenCode iPhone app does not include a watchOS app. WristPilot is a native SwiftUI client for OpenCode V2 that lets you review sessions, answer permission requests, and send prompts from an Apple Watch. It works with OpenCode running on your own Linux machine, Mac, or server.

| Feature | Details |
|---|---|
| **Approvals** | Review the session, action, and resources, then choose **Allow once**, **Always allow**, or **Deny**. |
| **Sessions** | See recent sessions, running/idle status, and pending approval counts. |
| **Prompts** | Dictate or type a message into a session from the Watch. |
| **Credential sync** | Store the server URL and password in Keychain and sync them to the Watch over WatchConnectivity. |
| **Refresh** | Poll every 8 seconds while open, or pull to refresh. |
| **Sideloading** | Download an unsigned IPA built on public GitHub Actions and install it with WatchBridge. No Mac is required. |

<div align="center">
  <img src="docs/assets/ui-preview.png" alt="Illustrative WristPilot UI: sessions, approval, and prompt screens" width="100%" />
</div>

## Quick start

1. **Download** [`WristPilot.ipa`](https://github.com/notvsus/wristpilot/releases/latest).
2. **Install with WatchBridge** on Linux, macOS, or Windows. The IPA contains both the iPhone host and `Watch/WristPilot.app`.
3. **Open WristPilot on the iPhone**, enter your OpenCode server URL and Basic-auth password, then tap **Test & Save**.
4. **Open WristPilot on the Watch.** Pending approvals and recent sessions should appear.

**Requirements:** iOS 16+, watchOS 9+, OpenCode V2, and an Apple ID for sideloading. Fedora dependencies and troubleshooting are in the [installation guide](docs/INSTALL.md).

> **LiveContainer note:** LiveContainer does not support app extensions or Watch companions. Install this IPA natively with WatchBridge instead. A free Apple ID profile expires after 7 days; WatchBridge can renew it.

## How it connects

```mermaid
flowchart LR
    Phone[iPhone host app]
    Watch[Apple Watch app]
    Server[OpenCode V2 server]
    Agent[Your coding sessions]

    Phone -->|WatchConnectivity: server settings| Watch
    Watch -->|HTTPS / HTTP Basic auth| Server
    Server --> Agent
```

The Watch talks directly to your OpenCode server. The iPhone app only syncs settings. Use an HTTPS OpenTunnel URL or a trusted Tailscale/local address. WristPilot has no account, analytics, tracking, or third-party relay.

See [Architecture](docs/ARCHITECTURE.md) for the API surface and data flow, and [Security](SECURITY.md) for credential handling and reporting.

## Build it yourself

**GitHub Actions:** push a tag. The workflow builds the unsigned IPA, uploads it as an artifact, and creates a tagged release. Standard `macos-latest` runners are free for this public repository.

**Locally on macOS:** install Xcode and XcodeGen, then:

```sh
git clone https://github.com/notvsus/wristpilot.git
cd wristpilot
bash scripts/ci-build.sh
```

The script generates the project, archives the app, verifies the embedded Watch bundle, and writes `build/WristPilot.ipa`.

## Repository map

| Path | Purpose |
|---|---|
| `Shared/` | Keychain config store, server models, OpenCode HTTP client |
| `HostApp/` | iPhone setup and WatchConnectivity companion |
| `WatchApp/` | Native watchOS sessions, approvals, and prompt UI |
| `project.yml` | XcodeGen project definition |
| `scripts/ci-build.sh` | Archive and IPA packaging |
| `scripts/generate_assets.py` | Source for the README artwork |
| `docs/` | Install guide, architecture, artwork |
| `.github/` | CI, issue forms, PR template, Dependabot |

## Roadmap

- [x] Recent sessions and live status
- [x] Permission approvals from the Watch
- [x] Dictated/text prompts
- [x] Keychain configuration sync
- [ ] Watch face complications
- [ ] OpenCode form/question answers
- [ ] Diffs and recent assistant messages
- [ ] Background refresh and richer status timelines

## Community

- **Bug or feature request:** use the [issue forms](https://github.com/notvsus/wristpilot/issues/new/choose).
- **Development setup and PR guidelines:** [CONTRIBUTING.md](CONTRIBUTING.md).
- **Security reports:** [SECURITY.md](SECURITY.md).
- **Release history:** [CHANGELOG.md](CHANGELOG.md).

## Acknowledgements

- [OpenCode](https://opencode.ai) for the agent and HTTP API.
- [WatchBridge](https://github.com/AdminZachary/WatchBridge) for the no-Xcode Watch companion sideloading path.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) for reproducible project generation.

WristPilot is an independent community project and is not affiliated with the OpenCode project or Apple.

## License

[MIT](LICENSE) © 2026 vsus