# Security policy

## Supported versions

The latest release and `main` are supported. Install updates through WatchBridge.

## Credential handling

- WristPilot uses your OpenCode server’s HTTP Basic-auth password.
- Server settings are stored in the iPhone and Watch Keychain.
- Settings move from the iPhone to the Watch over WatchConnectivity.
- WristPilot has no analytics, tracking, account system, or third-party configuration relay.
- CI artifacts contain only the unsigned application; they contain no server URL, password, or session data.

The app allows arbitrary App Transport Security loads to support trusted local/Tailscale HTTP servers. Prefer HTTPS OpenTunnel or another TLS-protected endpoint whenever possible.

## Reporting a vulnerability

Please do not post credentials, private server addresses, session content, or exploitable details in a public issue.

Use the repository’s **Security → Advisories → Report a vulnerability** flow, or contact the maintainer privately through GitHub. Include:

- Affected version or commit
- Device and OS versions
- Reproduction steps
- Impact and any suggested mitigation

Remove real credentials and personal session content from logs and screenshots before sharing.