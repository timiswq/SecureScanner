# SecureScanner Roadmap

This roadmap describes intended work, not shipped features or commitments. Priorities may change as contributors learn more about the code and its privacy boundaries.

## Foundation

- Add unit and UI test targets with synthetic fixtures.
- Separate OCR, persistence, export, and authentication behavior behind testable boundaries.
- Reduce view-level responsibilities without changing the core scanning flow.
- Document model migration and error-handling policies.
- Make the Swift package graph anonymously reproducible, then enable a full macOS 26 / Xcode 26 simulator build in public CI; maintain project-file validation until that work is complete.
- Replace branch-based package requirements with reviewed versioned releases where practical.

## Privacy and security

- Produce a threat model covering capture, OCR, SwiftData, external storage, previews, backups, exports, logs, and dependencies.
- Audit SwiftData storage paths, file-protection classes, backup behavior, migration, and deletion guarantees.
- Decide whether locked documents require application-level encryption backed by Keychain access control; keep the UI gate clearly distinguished from encryption.
- Review biometric policy, fallback behavior, state transitions, and accessibility.
- Remove or isolate unnecessary transitive network-capable dependencies.
- Define and test temporary PDF creation, collision handling, retention, and cleanup.
- Review Apple privacy-manifest and App Store privacy requirements for the app and every dependency.
- Add automated checks for secrets, sensitive logging, dependency changes, and permission drift.

## Product

- Improve scan failure handling, image quality controls, and large-document performance.
- Add local organization and search only after defining metadata and indexing privacy boundaries.
- Improve VoiceOver, Dynamic Type, keyboard behavior, contrast, and destructive-action confirmation.
- Complete and review Simplified Chinese and English localization coverage.
- Make export state, authorization failures, and persistence errors visible and recoverable.

## Intelligent document workflows

Explore optional AI-assisted document understanding only after the storage and consent boundaries are documented. Possible experiments include document classification, metadata extraction, and local or on-device models. An optional cloud model integration would require explicit consent, clear data disclosure, a no-upload default, retention controls, and a separate security review.

AI should remain optional and should not make cloud processing mandatory for the core scanning experience.
