# WristPilot architecture

WristPilot has two native SwiftUI targets and a small shared Swift layer.

```text
Shared/
  KeychainStore.swift   Generic-password Keychain wrapper
  ServerConfig.swift    Codable server settings and persistence
  OpenCodeClient.swift  Typed OpenCode HTTP API client
HostApp/
  HostModel.swift       iPhone state, connection test, WatchConnectivity
  SetupView.swift       Server setup and status
WatchApp/
  WatchLink.swift       Receives server settings from the iPhone
  WatchStore.swift      Session/permission state and actions
  WatchRootView.swift   Sessions and pending approvals
  PermissionDetailView.swift
  SessionDetailView.swift
  WatchSetupView.swift  Manual Watch configuration fallback
```

## Configuration flow

1. The user enters the OpenCode base URL and password in the iPhone host.
2. The host validates them with `GET /api/info` and saves a `ServerConfig` JSON blob in Keychain.
3. It sends the same config through `WCSession.updateApplicationContext`.
4. The Watch receives it and persists its own copy in Watch Keychain.
5. If the Watch has no config, it requests one over WatchConnectivity; manual entry is also available.

There is no App Group, server-side account, analytics SDK, or third-party configuration service.

## OpenCode API surface

| Operation | Endpoint |
|---|---|
| Server check | `GET /api/info` |
| Recent root sessions | `GET /api/session?limit=25&order=desc&parentID=null&archived=false` |
| Pending permissions for a session | `GET /api/session/{sessionID}/permission` |
| Answer a permission | `POST /api/session/{sessionID}/permission/{requestID}/reply` with `{"decision":"once" \| "always" \| "reject"}` |
| Queue a prompt | `POST /api/session/{sessionID}/prompt` with `{"text":"..."}` |

All calls use HTTP Basic auth with username `opencode` and the configured server password.

## Refresh and concurrency

`WatchStore` is a `@MainActor` observable object. It fetches the recent session list, then fetches pending permissions concurrently with a task group. A single refresh guard prevents overlapping polls. The root view refreshes every eight seconds while active and on pull-to-refresh.

The Watch app does not maintain a background socket and does not receive APNs. Background alerts remain the responsibility of the official OpenCode iPhone app mirrored to the Watch.

## Network and transport security

- HTTPS OpenTunnel is the recommended remote path.
- Tailscale/local HTTP is supported for trusted networks, so both targets currently allow arbitrary App Transport Security loads.
- Credentials are only used for the configured OpenCode server and are stored on-device in Keychain.
- No session content, server URL, or credentials are included in the repository or CI artifacts.

## Build layout

XcodeGen creates an iOS host target and a watchOS application target. The host embeds the Watch product at:

```text
Payload/WristPilotHost.app/Watch/WristPilot.app
```

CI archives without code signing, verifies both bundles, and packages an unsigned IPA suitable for WatchBridge to provision and sign.