# Issue Backlog Drafts

These are maintainer-reviewed drafts, not automatically created GitHub issues. Each proposal reflects the current repository rather than an implemented capability.

## 1. Add application test targets with synthetic fixtures

**Problem**

The project has no unit or UI test target, so document metadata, page ordering, OCR title selection, and persistence behavior cannot be validated automatically.

**Proposed work**

Add a unit test target and small synthetic image fixtures containing clearly fictional content. Extract deterministic logic from SwiftUI views only where needed for testing.

**Acceptance criteria**

- Tests cover document defaults, page ordering, and title-selection edge cases.
- Fixtures contain no real personal or business documents.
- A documented `xcodebuild test` command runs locally and in CI.

## 2. Create a threat model for the document lifecycle

**Problem**

Capture, OCR, persistence, thumbnails, biometrics, photo export, PDF export, logs, backups, and dependencies cross several sensitive boundaries without one shared threat model.

**Proposed work**

Map assets, trust boundaries, attackers, entry points, retention, and mitigations from scan capture through deletion and export.

**Acceptance criteria**

- The model distinguishes the biometric UI gate from data encryption.
- It covers SwiftData external storage, temporary PDFs, backups, logs, and dependency code.
- Risks are prioritized with owners or follow-up issues.

## 3. Audit SwiftData storage and locked-document protection

**Problem**

Scanned JPEG data uses SwiftData external storage, while `isLocked` only controls a view overlay. File protection, backup behavior, deletion guarantees, and application-level encryption are unverified.

**Proposed work**

Document actual store locations and protection classes, test lifecycle behavior, and evaluate a Keychain-backed encryption design without implying that biometric authentication alone encrypts data.

**Acceptance criteria**

- Current at-rest and backup behavior is demonstrated on a test device.
- Security guarantees and non-guarantees are documented.
- Any encryption proposal includes migration, recovery, key loss, and deletion behavior before implementation.

## 4. Minimize and pin the package dependency graph

**Problem**

The app needs a small part of `MKCommonUI`, but the resolved graph includes service, data, keychain, and network-client packages, several requirements follow `main` branches, and the `timiswq/MK*` repositories currently require authenticated access. An anonymous public CI runner therefore cannot reproduce the build.

**Proposed work**

Identify symbols actually used by SecureScanner, remove unnecessary transitive dependencies or replace them with focused local code, publish the remaining required packages for anonymous read access, and adopt reviewed version tags where possible.

**Acceptance criteria**

- The before-and-after target dependency graph is recorded.
- Unused network-capable code is removed from the app build when feasible.
- Every remaining dependency has a documented purpose and reproducible pin.
- A clean anonymous clone can resolve packages and complete the signing-free simulator build in public CI.

## 5. Define secure temporary PDF export cleanup

**Problem**

Multi-page exports are written to a predictable file in the temporary directory and are not explicitly removed after sharing.

**Proposed work**

Define unique naming, file protection, share completion, cancellation, failure, relaunch, and stale-file cleanup behavior.

**Acceptance criteria**

- Exports use collision-resistant temporary URLs.
- Files are protected and removed after the defined lifecycle.
- Success, cancellation, and failure paths have automated coverage.
- No document name or path is logged.

## 6. Complete an accessibility review

**Problem**

The scanner, document cards, icon-only controls, lock overlay, dialogs, page navigation, and toast UI have not been documented or tested for accessibility.

**Proposed work**

Audit VoiceOver labels and order, Dynamic Type, contrast, reduced motion, touch targets, and destructive-action confirmation.

**Acceptance criteria**

- Icon-only actions have meaningful labels and hints.
- Core scan, unlock, view, export, and delete flows are usable with VoiceOver.
- Large text does not hide required actions.
- Findings and supported settings are documented with synthetic screenshots where useful.

## 7. Complete Simplified Chinese and English localization

**Problem**

The project uses a Simplified Chinese source language and English string catalogs, but current coverage and privacy wording are incomplete.

**Proposed work**

Inventory user-facing strings, remove stale entries, translate missing copy, review permission descriptions, and test layout in both languages.

**Acceptance criteria**

- All active user-facing strings have reviewed Simplified Chinese and English values.
- Permission and biometric wording describes current behavior without claiming encryption.
- Automated or documented checks detect untranslated active strings.

## 8. Review privacy manifests and permission drift

**Problem**

The app has no privacy manifest, and dependency privacy declarations have not been reviewed as a single distribution artifact.

**Proposed work**

Inventory required-reason APIs and data practices for the app and resolved packages, determine which manifest entries are required, and add a repeatable permission-diff review.

**Acceptance criteria**

- Required-reason API usage is documented with source evidence.
- Any required app privacy manifest is added and validated with current Apple tooling.
- CI or review guidance flags new `Info.plist` privacy keys and dependency manifest changes.
