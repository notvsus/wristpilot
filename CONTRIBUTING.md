# Contributing to WristPilot

Thanks for helping improve WristPilot. Small, focused changes are easiest to review.

## Development setup

You need macOS with Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen) for local builds. Linux contributors can still edit Swift and rely on the public GitHub Actions macOS build.

```sh
git clone https://github.com/notvsus/wristpilot.git
cd wristpilot
brew install xcodegen
bash scripts/ci-build.sh
```

The output is `build/WristPilot.ipa`. Do not commit `build/`, `dist/`, generated Xcode projects, or generated Info.plists.

## Making changes

1. Open an issue for a bug, UX problem, or proposed feature when useful.
2. Create a focused branch.
3. Keep the existing structure: shared API/config code in `Shared/`, iPhone-only code in `HostApp/`, Watch-only code in `WatchApp/`.
4. Build with `bash scripts/ci-build.sh` or the GitHub Actions workflow.
5. Test against an OpenCode V2 server when possible. Do not put real server URLs, passwords, session content, or device identifiers in commits, issues, screenshots, or logs.
6. Update the README or docs if behavior changes.
7. Add a short entry under Unreleased in `CHANGELOG.md` for notable changes.

## Pull requests

- Explain the user-visible change and how you verified it.
- Include screenshots for visual changes when you can.
- Keep unrelated refactors and dependency updates in separate PRs.
- Make sure the Build IPA workflow passes.

## Releasing

Maintainers can push a semver tag such as `v0.2.0`. The workflow builds the IPA and creates a tagged GitHub release automatically.

## Conduct and security

Participation is covered by the [Code of Conduct](CODE_OF_CONDUCT.md). Report vulnerabilities privately as described in [SECURITY.md](SECURITY.md), not in public issues.