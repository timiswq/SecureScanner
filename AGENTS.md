# AGENTS.md

## Project purpose

SecureScanner is an early-stage, privacy-conscious, local-first iPhone document scanner. Preserve the native scanning experience and make privacy boundaries more explicit; do not describe the app as an encrypted vault or audited security product.

## Tech stack

- Swift and SwiftUI
- SwiftData for local models and page persistence
- VisionKit for the system document camera
- Vision and NaturalLanguage for first-page title recognition
- LocalAuthentication for the locked-document UI gate
- Photos and PDFKit for user-initiated exports
- XCTest for simulator-safe model and pure-logic tests
- No third-party Swift package dependencies; shared UI primitives are app-local

The deployment target is iOS 26.0. The repository contains one iPhone application target named `SecureScanner` and one XCTest target named `SecureScannerTests`.

## Important paths

- `SecureScanner/SecureScannerApp.swift`: app entry and SwiftData container
- `SecureScanner/Model/`: `Document` and `DocumentPage` persistence models
- `SecureScanner/View/Home.swift`: document list, scanner launch, OCR orchestration, and persistence
- `SecureScanner/View/ScannerView.swift`: VisionKit bridge
- `SecureScanner/View/DocumentDetial.swift`: document viewer, lock UI, deletion, and exports
- `SecureScanner/Services/Services+ImageAI.swift`: local title recognition
- `SecureScanner/Helper/TemporaryPDFExport.swift`: unique protected PDF creation and best-effort temporary-file cleanup
- `SecureScanner/Helper/` and `SecureScanner/View/Toast/`: reusable UI helpers
- `SecureScanner/InfoPlist.xcstrings` and `SecureScanner/Localizable.xcstrings`: permission and UI localization
- `SecureScannerTests/`: synthetic SwiftData model tests and simulator-safe pure-logic tests
- `SecureScanner.xcodeproj/xcshareddata/xcschemes/SecureScanner.xcscheme`: shared build and test scheme
- `SecureScanner.xcodeproj/project.pbxproj`: target, permission, signing, platform, and dependency settings
- `.github/workflows/build.yml`: metadata validation, repository-hygiene checks, package resolution, signing-free simulator build, and XCTest execution
- `docs/THREAT_MODEL.md`: repository assets, trust boundaries, threats, mitigations, and known gaps

## Build

Use Xcode 26 or later. No private package credentials are required. Resolve packages, then run:

```bash
xcodebuild \
  -project SecureScanner.xcodeproj \
  -scheme SecureScanner \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

Device runs require a camera-capable iPhone and the developer's own signing team.

## Tests

Tests must use synthetic data and remain independent of Camera, Photos, LocalAuthentication, network access, and real devices. Temporary-export tests may create only XCTest-owned files containing synthetic byte arrays and must remove them in teardown. Run the full XCTest suite on an available iPhone Simulator:

```bash
xcodebuild \
  -project SecureScanner.xcodeproj \
  -scheme SecureScanner \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO \
  test
```

If that simulator name is unavailable, select another iPhone listed by `xcrun simctl list devices available`. Always run both the generic simulator build and the full test command before completion.

## Coding conventions

- Follow existing SwiftUI structure and Swift naming conventions.
- Prefer focused types and Apple-native frameworks.
- Preserve actor isolation and avoid blocking the main actor.
- Do not silently ignore new persistence, OCR, export, or authorization failures.
- Keep user-facing strings in the string catalogs and update English and Simplified Chinese together.
- Keep comments, README architecture notes, and security claims aligned with behavior.

## Privacy constraints

- Maintain the local-first scanning path and avoid unnecessary remote services.
- Never commit secrets, credentials, certificates, provisioning profiles, or personal configuration.
- Never use real user documents or realistic personal data as fixtures, screenshots, or examples.
- Never log OCR text, document names, images, file paths, biometric results, tokens, or other sensitive values.
- Treat camera, Photos, biometrics, storage, sharing, OCR, and dependencies as privacy-sensitive boundaries.
- Request only permissions exercised by current code and explain each purpose accurately.
- Do not call the current biometric overlay encryption; SwiftData page data is not encrypted by application code.
- Treat temporary-export cleanup as best effort: use unique opaque paths, clean after share completion or cancellation, and never describe deletion as secure or guaranteed after process termination.
- Any network or cloud AI feature must be optional, explicit, documented, and unnecessary for core scanning.

## Completion checklist

- Inspect `git diff` and exclude unrelated user changes.
- Run the available build and tests.
- Check for secrets and sensitive fixtures.
- Verify permission descriptions and localized copy when data flow changes.
- Update README, SECURITY, ROADMAP, and architecture documentation when behavior or boundaries change.
