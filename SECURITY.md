# Security Policy

SecureScanner handles captured document images and should be treated as privacy-sensitive software. It is an early-stage open-source project, not a production-grade secure vault, and it has not completed an independent security audit.

## Supported versions

Security fixes are developed on the latest `main` branch. The repository does not currently publish a maintained release series with separate security-support windows.

## Reporting a vulnerability

Do **not** disclose an unpatched vulnerability, exploit, private document, credential, or other sensitive evidence in a public GitHub issue, discussion, or pull request.

Use GitHub's private vulnerability reporting or a private repository security advisory when that option is available under the repository's **Security** tab. If it is unavailable, contact maintainer Qing Wang through a non-public channel listed on the [maintainer's GitHub profile](https://github.com/timiswq) before sending technical details. Share only the minimum synthetic proof needed to reproduce the issue.

A useful report includes:

- affected commit or version;
- device, iOS, and Xcode versions;
- prerequisites and reproducible steps;
- actual and expected security boundaries;
- impact and data that may be exposed;
- a synthetic proof of concept; and
- any known mitigations.

The maintainer will coordinate disclosure after the issue and a remediation path are understood. No fixed response or remediation timeline is promised.

## Security scope and current boundaries

### Sensitive document storage

`Document` metadata is stored with SwiftData. `DocumentPage.pageData` is JPEG data marked with SwiftData's `.externalStorage` attribute. The project does not currently configure or verify a separate application-level encryption layer, file-protection class, backup exclusion policy, secure deletion behavior, or migration strategy for this data.

The `isLocked` property controls an in-app overlay. LocalAuthentication must succeed before the view reveals a locked document, and the view locks again when the scene becomes inactive. This protects the UI path only. It does **not** encrypt the SwiftData store or page files, bind stored data to biometric keys, or establish protection against a compromised or unlocked device.

### Camera and scanning

Scanning uses `VNDocumentCameraViewController` from VisionKit. The app requests camera access for this user-initiated workflow. No custom camera recording or background capture path is implemented in this repository.

### Photos

The app can add a displayed scanned page to Photos after an explicit user action. It requests add-only authorization and does not implement photo-library import. Future import support would require a separate data-flow and permission review.

### Location

The app does not implement location indexing and does not request location permission. Any future location feature must be opt-in, justify retention and precision, and work without location for the core scan flow.

### OCR and logs

Title suggestion uses Apple Vision on the first page and does not call a cloud OCR service. Recognized content and document names must never be written to console, analytics, crash metadata, or telemetry. Contributors should treat logs and test fixtures as part of the sensitive-data boundary.

### Exports and temporary files

Image and PDF sharing is user initiated. Multi-page PDFs are written to the app's temporary directory before the system share sheet opens. The current implementation does not explicitly remove the temporary file after sharing; cleanup, collision handling, and file protection require further work.

### Network and third-party dependencies

SecureScanner's application source does not invoke an external API. Its direct `MKCommonUI` dependency currently brings `MKServiceKit`, `MKCoreTypes`, `MKDataKit`, `MKAPIClientKit`, and `KeychainAccess` into the resolved graph. `MKAPIClientKit` contains network-capable code even though the app does not call it. The `timiswq/MK*` repositories also currently require authenticated access, so public CI cannot independently resolve and inspect the full graph. These constraints prevent a categorical claim that the built application cannot network and make dependency minimization and public build reproducibility security priorities.

Review `Package.resolved` in every dependency-changing pull request. Prefer versioned, minimal dependencies; inspect new code for secrets, remote endpoints, telemetry, transitive packages, and privacy manifests. Dependabot or equivalent automated review may be added later, but automation is not a substitute for human review.

## Secrets

The repository should not contain production credentials. Keep API keys, signing identities, provisioning profiles, private certificates, and environment-specific secrets out of Git. If a secret is committed, revoke or rotate it first; removing it from the latest commit is not sufficient.

## Out of scope for public reports

Feature requests, general hardening suggestions without a concrete vulnerability, and issues that require a fully compromised device without crossing an additional promised security boundary may be discussed publicly after removing sensitive details. When uncertain, report privately first.
