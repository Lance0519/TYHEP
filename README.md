# NetOps Field Manual

An **offline-first Android study and quick-reference app** for **IT Support / Helpdesk & Computer Networking internships**, aligned with CompTIA A+ and Network+ (N10-009).

- **100% Offline:** All lessons, quiz banks, worked troubleshooting scenarios, and CLI references are bundled locally in `assets/data/curriculum.json`. No login, backend, telemetry, or internet access required.
- **Native Android Performance:** Built with **Flutter 3.50.1 + Dart 3.14**, AOT-compiled native ARM64 machine code with Impeller rendering, dark launch splash (`#0D1117` incl. Android 12+ SplashScreen API), R8 code/resource shrinking, split-per-ABI APKs, and local SQLite persistence (`sqflite`).
- **Field-Manual Design:** Flat 1px bordered high-contrast OLED dark-first UI (`#0D1117` canvas) with light mode toggle, monospace CLI reference blocks, 1-tap Copy & Bookmark, and `>=44dp` touch targets.

## Curriculum Coverage (16 Lessons · 80 Quiz Questions · 42 CLI Commands)

| Track | Lessons |
| --- | --- |
| **OS & Hardware** | 1. Operating Systems Basics · 2. Workstation Hardware, UEFI & Boot Process · 3. File Systems, Storage & Permissions · 4. Processes, Services & System Logs |
| **Computer Networking** | 1. OSI Model, TCP/IP & Common Ports · 2. IPv4 Addressing, Subnetting & NAT · 3. Core Network Services: DHCP, DNS & NTP · 4. Switching, VLANs, Routing & Wi-Fi |
| **CLI & Diagnostics** | 1. Windows CMD & PowerShell Essentials · 2. Linux Shell & Server Administration · 3. Network Diagnostic CLI Toolkit · 4. Remote Access, File Transfer & Firewalls |
| **IT Helpdesk & Security** | 1. Troubleshooting Methodology & Ticketing · 2. Active Directory, Entra ID & Access Support · 3. Endpoints, Printers & Remote Work Support · 4. Security Hygiene, Malware Response & Backups |

## Local Development & Verification

```bash
flutter pub get
flutter analyze
flutter test
flutter test   # Runs widget & SQLite tests using sqflite_common_ffi (dev dependency)
flutter build apk --release --split-per-abi
```

## Automated GitHub APK Releases

This repo includes two GitHub Actions workflows:
- `.github/workflows/ci.yml`: Runs `flutter analyze` and `flutter test` on every push/PR to `main`.
- `.github/workflows/release-apk.yml`: Triggers on tag pushes (`v*`) or manual dispatch. Builds `arm64-v8a`, `armeabi-v7a`, and `universal` release APKs, generates `SHA256SUMS.txt`, and publishes them to **GitHub Releases**.

### Publish Your First Release

```bash
git remote add origin https://github.com/Lance0519/TYHEP.git
git push -u origin main
git tag v1.0.0
git push origin v1.0.0
```

> **Optional Signed Release Builds:** Add `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD` as repository secrets in GitHub Settings → Secrets and variables → Actions. If unset, the workflow falls back to debug signing so initial test releases still build and install cleanly.
