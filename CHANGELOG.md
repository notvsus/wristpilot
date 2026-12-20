# Changelog

All notable changes to WristPilot are documented here. The project follows semantic versioning.

## Unreleased

- Simplified the banner to the logo, title, and tagline.
- Clarified the README and documentation wording.

## 0.2.0 — 2026-12-21

- Renamed the project and app to **WristPilot**.
- Added project banner and illustrative UI preview.
- Reworked the README with badges, quick start, architecture diagram, roadmap, and community links.
- Added installation, architecture, contributing, security, and code-of-conduct documentation.
- Added issue forms, a pull-request template, CODEOWNERS, and Dependabot for GitHub Actions.
- Added automatic IPA releases for semver tags.
- Bundle IDs are now `com.notvsus.wristpilot` and `com.notvsus.wristpilot.watchkitapp`.

## 0.1.0 — 2026-12-20

- First public build as OpenCode Watch.
- Native watchOS session list with status and pending approval counts.
- Permission decisions from the Watch: allow once, always allow, deny.
- Text/dictation prompts into OpenCode sessions.
- iPhone setup app with Keychain storage and WatchConnectivity sync.
- Unsigned IPA built on GitHub-hosted macOS runners for WatchBridge sideloading.