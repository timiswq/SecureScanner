# SecureScanner

Privacy-conscious, local-first document scanning and organization for iPhone.

SecureScanner is an early-stage SwiftUI reference implementation for capturing and managing sensitive paper documents with Apple frameworks. The current scanning, OCR, and persistence flow runs on the device. The project is open so developers can study the implementation, examine its privacy boundaries, and improve it without assuming that it is already a production-grade security product.

## Why this project exists

Document scanners combine camera access, private content, durable storage, biometric prompts, and export workflows. Those boundaries deserve code that can be inspected and discussed. SecureScanner provides a compact native codebase for exploring them while keeping the core experience account-free and local-first.

## Current capabilities

- Capture multi-page documents with VisionKit's system document camera.
- Run Apple Vision text recognition on the first scanned page to suggest a title.
- Store document metadata and JPEG page data locally with SwiftData.
- List, view, rename, and delete saved documents.
- Mark individual documents as locked and gate their in-app view with biometric authentication.
- Share one scanned page as an image or several pages as a generated PDF.
- Add a scanned page to the user's photo library with add-only access.
- Use Simplified Chinese source copy with partial English string-catalog coverage.

The repository does **not** currently implement photo import, location indexing, document search, categories, iCloud sync, analytics, telemetry, cloud OCR, or cloud AI features.

## Privacy and local-first philosophy

The application target does not contain an explicit remote API call, and its document capture, OCR, and persistence paths use Apple frameworks locally. Scanned content is not intentionally uploaded by code in this repository.

There are important limitations:

- A locked document is protected by an in-app biometric UI gate. Its SwiftData records and externally stored page data are **not** encrypted by application code.
- PDF sharing uses a unique opaque temporary file with complete file protection, backup exclusion, share-completion cleanup, and age-limited stale cleanup. This reduces retention but is not secure deletion and cannot guarantee immediate cleanup if the process terminates before the system callback.

The application target has no third-party package dependencies and no network-capable third-party code in its build graph. This supports the local-first boundary, but it does not turn the app into an encrypted vault or independently audited security product.

See [SECURITY.md](SECURITY.md) for reporting guidance and [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md) for the current assets, trust boundaries, mitigations, and known gaps.

## Architecture overview

| Area | Current responsibility |
| --- | --- |
| `SecureScannerApp.swift` | Creates the SwiftData `ModelContainer` and starts the SwiftUI scene. |
| `Model/` | Defines `Document` metadata and externally stored `DocumentPage.pageData`. |
| `View/Home.swift` | Queries saved documents, launches scanning, runs title recognition, and saves scans. |
| `View/ScannerView.swift` | Wraps `VNDocumentCameraViewController` for SwiftUI. |
| `Services/Services+ImageAI.swift` | Uses Vision and NaturalLanguage to derive a suggested title from the first page. Despite the historical filename, it does not call a cloud AI service. |
| `View/DocumentDetial.swift` | Displays pages, controls the biometric view gate, manages deletion, photo export, image sharing, and PDF sharing. |
| `Helper/TemporaryPDFExport.swift` | Creates unique opaque protected PDF files and implements exact and age-limited temporary-export cleanup. |
| `Helper/`, `View/SubView/`, and `View/Toast/` | Contains app-local colors, the empty-state animation, small SwiftUI helpers, and transient feedback UI. |
| `SecureScannerTests/` | Contains simulator-safe XCTest coverage for SwiftData models and app-local pure logic. |
| `Assets.xcassets` and string catalogs | Contains the app icon, colors, and localized strings. |

The main data flow is:

1. VisionKit returns a `VNDocumentCameraScan`.
2. Vision recognizes text on the first page to suggest a document name.
3. Each page is converted to JPEG data and stored through SwiftData.
4. Views query SwiftData and render page images locally.
5. Exports are handed to Apple system sharing or Photos APIs only when the user requests them.

## Project status

SecureScanner is an early-stage project intended for continued development and open-source collaboration. It has a working application target, a focused XCTest target, automated signing-free simulator build and test jobs, and a concise threat model. It does not yet have a UI test target, independent security audit, or application-level encryption. Treat it as a reference implementation, not as a guarantee of secure storage.

## Requirements

- Xcode 26 or later. The project was created with Xcode 26.0.1 and is validated with Xcode 26.6.
- iOS 26.0 or later.
- An iPhone for the document-camera workflow. The project builds for the iOS Simulator, but scanning requires camera-capable hardware.

## Getting started

1. Clone the repository:

   ```bash
   git clone https://github.com/timiswq/SecureScanner.git
   cd SecureScanner
   ```

2. Open `SecureScanner.xcodeproj` in Xcode. The project does not require private package credentials or third-party package resolution.
3. Select the `SecureScanner` scheme and an iPhone destination.
4. Choose your own development team if device signing is required, then build and run.

For an explicit package-resolution check followed by a signing-free simulator build from the command line:

```bash
xcodebuild \
  -resolvePackageDependencies \
  -project SecureScanner.xcodeproj \
  -scheme SecureScanner

xcodebuild \
  -project SecureScanner.xcodeproj \
  -scheme SecureScanner \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Tests

The `SecureScannerTests` XCTest target covers logic that is reliable on an iOS Simulator and does not require Camera, Photos, LocalAuthentication, or a real device:

- SwiftData persistence of document metadata and synthetic page bytes;
- cascade deletion from `Document` to `DocumentPage`;
- OCR title candidate selection by confidence, relative height, and area;
- PDF filename construction and path-separator replacement;
- unique temporary PDF creation, opaque storage names, collision prevention, exact cleanup, and stale cleanup;
- aspect-fit size calculations.

All test data is synthetic. Run the suite on an available iPhone Simulator; replace the device name if your Xcode installation uses a different simulator:

```bash
xcodebuild \
  -project SecureScanner.xcodeproj \
  -scheme SecureScanner \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO \
  test
```

GitHub Actions runs the package-resolution check, the signing-free generic simulator build, and the complete XCTest suite without private credentials. The workflow selects an available iPhone Simulator dynamically, then performs project metadata and repository-hygiene validation as part of the same job.

## Privacy permissions

| Permission | Why it is requested |
| --- | --- |
| Camera | VisionKit uses the camera to scan documents. |
| Face ID | LocalAuthentication verifies the user before showing a document marked as locked. This is an access gate, not data encryption. |
| Add to Photos | Photos receives a scanned page only after the user chooses **Save to Photos**. The app requests add-only access and does not import from the library. |

SecureScanner does not request location access.

## Dependencies

SecureScanner has no third-party Swift package dependencies. The application is built from source in this repository plus Apple platform frameworks, so an anonymous clean clone does not need GitHub package credentials. Because there are no package pins, the project does not commit a `Package.resolved` file.

## Contributing

Start with [CONTRIBUTING.md](CONTRIBUTING.md). Privacy-sensitive changes should explain their data flow, permission impact, storage behavior, logging behavior, and network boundary in the pull request.

## Security

Do not report an unpatched vulnerability in a public issue. Follow the private reporting guidance in [SECURITY.md](SECURITY.md), and review the documented boundaries in [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md). The project has not undergone a complete security audit.

## Roadmap

See [ROADMAP.md](ROADMAP.md) for planned foundation, privacy, security, product, and optional intelligent-document work.

## License

SecureScanner is available under the [MIT License](LICENSE).

## Maintainer

Qing Wang ([@timiswq](https://github.com/timiswq))
