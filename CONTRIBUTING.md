# Contributing to SecureScanner

Thank you for helping improve SecureScanner. The project handles document images and privacy-sensitive platform permissions, so changes should be small, reviewable, and explicit about data flow.

## Development workflow

1. Fork the repository and branch from `main`.
2. Use a short, descriptive branch name such as `feature/search-index`, `fix/export-cleanup`, `privacy/photo-permission`, or `docs/architecture`.
3. Keep each pull request focused on one coherent change.
4. Explain the user-visible effect, privacy impact, validation performed, and known limitations in the pull request.
5. Wait for review; do not assume a privacy-sensitive change is safe because it uses a system framework.

## Code style

- Follow existing Swift and SwiftUI conventions and Xcode formatting.
- Prefer Apple-native frameworks and clear, focused types over new dependencies.
- Preserve structured concurrency and actor-isolation guarantees.
- Avoid force unwraps and silently discarded errors in new code.
- Update nearby comments, localization, and documentation when behavior changes.

## Privacy and test data

- Never commit real identity documents, medical records, financial records, addresses, access tokens, or other private user data.
- Use synthetic images with obviously fictional content for fixtures and screenshots.
- Never commit API keys, passwords, signing certificates, provisioning profiles, or private configuration.
- Do not log recognized text, document names, page images, file paths, biometric results, or other sensitive values.
- Document every new permission, network request, storage location, export path, and retention rule.
- Changes to camera, Photos, LocalAuthentication, SwiftData, file protection, OCR, sharing, or dependencies require an explicit privacy review in the pull request.

## Validation

Before opening a pull request, run the signing-free simulator build documented in the README if you have access to the current authenticated `timiswq/MK*` dependencies. Run all available tests when a test target exists, and add tests for new non-UI behavior when practical. If a check cannot run, state the exact environment or tooling limitation.

GitHub Actions validates the Xcode project file, permission metadata, string catalogs, SwiftPM lock file, and repository hygiene without injecting private package credentials. A full public CI build remains blocked until the dependency graph is anonymously reproducible.

For UI changes:

- Verify light and dark appearance.
- Check Dynamic Type, VoiceOver labels, and touch target sizes.
- Confirm Simplified Chinese and English copy still fits.
- Include synthetic screenshots when they materially help review.

## Reporting bugs

Open a public issue for non-security bugs. Include the Xcode version, iOS version, device or simulator, reproduction steps, expected behavior, actual behavior, and a minimal log with private content removed.

Do not publish a suspected vulnerability or sensitive data in an issue. Use [SECURITY.md](SECURITY.md) instead.

## Proposing features

Open an issue before a large feature. Describe the user problem, why it belongs in a local-first document scanner, affected Apple frameworks and permissions, data flow, alternatives, and a testable acceptance condition. AI-assisted features must remain optional and must not make cloud processing mandatory for scanning.
