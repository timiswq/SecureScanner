# SecureScanner Threat Model

## Overview

SecureScanner is a local-first iPhone document scanner built with Apple frameworks. It captures paper documents, derives a title with on-device OCR, stores document data locally, gates selected views with LocalAuthentication, and exports content only after a user action. It is not an encrypted vault and has not undergone an independent security audit.

This model describes the repository as it exists today. It treats document content and derived metadata as sensitive even when the user has not marked a document as locked.

## Assets

- Scanned document images.
- OCR-derived titles and other document metadata.
- SwiftData metadata, including lock state and page relationships.
- JPEG page bytes stored through SwiftData's external-storage mechanism.
- Temporary PDF exports and in-memory image share payloads before another app or Photos receives them.
- Biometric access state used by the in-app locked-document view.
- Camera, Face ID, and add-only Photos permissions.

## Threat model, trust boundaries, and assumptions

```mermaid
flowchart LR
    User["User"]
    Apps["User-selected external apps"]

    subgraph OS["iOS device / OS security boundary"]
        UI["SecureScanner UI"]
        Camera["VisionKit document camera"] --> UI
        UI --> OCR["Vision OCR"]
        UI <--> Auth["LocalAuthentication"]
        UI <--> Store["SwiftData metadata"]
        Store <--> Pages["External page-byte storage"]
        UI --> Photos["Photos (add-only)"]
        UI --> Temp["App temporary directory"]
        Temp --> Share["System Share Sheet"]
    end

    User <--> UI
    Share --> Apps
```

The important trust boundaries are:

- **User ↔ SecureScanner UI:** the user initiates scanning, unlocking, deletion, Photos writes, and sharing. UI state must not be confused with storage encryption.
- **VisionKit document camera ↔ app:** VisionKit supplies page images after a user-controlled camera session. Real camera behavior is an OS and physical-device boundary.
- **Vision OCR ↔ app:** the app sends the first page to Apple Vision and receives recognized text locally; OCR output is untrusted input for metadata and filenames.
- **SwiftData ↔ external storage:** metadata and page bytes cross from app objects into OS-managed persistent files. The repository does not independently encrypt those files.
- **LocalAuthentication ↔ app:** iOS returns an authentication result used to reveal or hide a view. It does not release a document encryption key.
- **Photos ↔ app:** a page crosses into the user's photo library only after add-only authorization and an explicit save action.
- **Temporary directory ↔ Share Sheet ↔ external apps:** a generated PDF exists in the app container long enough for the system share flow to read it. A selected external app controls any copy it receives.
- **iOS device / OS boundary:** SecureScanner relies on the sandbox, Data Protection, permission prompts, temporary-directory management, and system frameworks. A compromised or already-unlocked device weakens these assumptions.

Attacker-controlled inputs include scanned page contents and OCR-derived strings. User-controlled inputs include document names and export choices. Developer-controlled inputs include source changes, test fixtures, dependencies, build workflows, and any future network configuration.

## Threats and attacker stories

| Threat | Current security posture |
| --- | --- |
| Unauthorized local access | The iOS sandbox and device security are the primary boundary. App data may be exposed to an attacker who can access the app container, device backup, or a compromised/unlocked device. |
| Biometric-gate bypass assumptions | `isLocked` and LocalAuthentication control an in-app overlay. They do not encrypt stored metadata or page bytes, and must not be represented as protection from container-level access. |
| Unencrypted app-level document storage | SwiftData metadata and external page bytes have no application-managed encryption layer or key lifecycle. |
| Temporary export leakage | A PDF must exist temporarily for sharing. Unique opaque files, complete file protection, completion cleanup, and stale cleanup reduce retention, but process termination and OS/share-sheet lifecycle mean immediate deletion is not guaranteed. External apps may retain their own copies. |
| Sensitive logging | OCR text, document names, images, paths, biometric results, and tokens could leak through console, analytics, or crash metadata if future code logs them. Current code does not intentionally log document content. |
| Excessive permissions | Broader Camera, Photos, location, or background access would expand the data boundary. The current Photos access is add-only and the app requests no location permission. |
| Malicious or compromised dependencies | A dependency could read documents or add network behavior inside the app process. The current project has no third-party package dependency. |
| Real-document test fixtures | Committing real scans or personal metadata would expose sensitive data through Git history, CI artifacts, and forks. Tests currently use synthetic strings and bytes. |
| Backup or device compromise | The repository does not verify the complete backup policy or all persistent file-protection classes. OS-level compromise is outside the protection promised by the app. |
| Future cloud or AI exfiltration | A future network or cloud-AI feature could upload document images or OCR metadata. No such path exists today; any future path must be explicit, opt-in, and unnecessary for core scanning. |

## Current mitigations

- VisionKit scanning and Vision OCR use local Apple frameworks.
- LocalAuthentication gates the locked-document UI and the view locks again when the scene becomes inactive.
- The Xcode project has no third-party package dependencies.
- Application source contains no explicit external API call.
- Photos access is add-only and occurs after a user action.
- The app requests no location permission.
- Repository guidance and `.gitignore` exclude common secret, signing, and local-build artifacts; CI rejects tracked local artifacts.
- XCTest fixtures use synthetic metadata and byte arrays rather than real documents.
- GitHub Actions resolves packages, performs a signing-free simulator build, and runs the complete XCTest suite.
- Temporary PDF exports use unique opaque paths, complete file protection, backup exclusion, share-completion cleanup, and age-limited cleanup of helper-owned stale files.

## Known gaps

- There is no application-level document encryption.
- There is no formal secure deletion for persistent data or temporary exports.
- The project has not received an independent security audit.
- Persistent SwiftData/external-storage file protection and backup policy still require review and device-level verification.
- The real VisionKit camera path and OS share behavior require physical-device validation.
- A process can terminate before `UIActivityViewController` invokes its completion handler; a temporary export may remain until later age-limited cleanup or iOS purges the temporary directory.

## Security principles for future changes

- Keep capture, OCR, storage, and organization local-first by default.
- Minimize permissions and justify every added capability.
- Make every network boundary explicit in code, documentation, and review.
- Require cloud or AI processing to be opt-in and keep it unnecessary for core scanning.
- Never log OCR text, document names, images, file paths, biometric results, or other document content.
- Use synthetic fixtures only; never commit real user documents or realistic personal data.
- Review export retention, recipient behavior, cleanup, file protection, and backup impact whenever export code changes.
- Prefer Apple-native capabilities and the smallest practical dependency graph.

## Severity calibration

- **Critical:** code or a compromised dependency silently uploads many users' stored documents or introduces a broadly reachable remote compromise.
- **High:** a reachable app path reveals document content across a promised authorization boundary, or routinely leaves readable exports available to another local actor.
- **Medium:** a permission, logging, backup, or retention flaw exposes limited sensitive metadata or requires substantial local access.
- **Low:** defense-in-depth or repository-hygiene weaknesses that do not expose document content or cross a stated boundary by themselves.
