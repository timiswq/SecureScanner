# OpenAI Codex for Open Source Application Notes

This document is maintainer reference material, not a public claim of acceptance, adoption, or security certification.

## Project summary

SecureScanner is an early-stage, open-source SwiftUI document scanner for iPhone. It uses Apple frameworks for multi-page capture, on-device OCR title suggestions, local SwiftData persistence, biometric view gating, and user-initiated exports. The project makes privacy-sensitive document workflows inspectable and open to improvement.

## Why this project is a good fit

SecureScanner is an Apple-platform project designed for ongoing open-source development, with a compact but cross-cutting privacy surface. Codex can help contributors improve architecture, tests, accessibility, documentation, dependency hygiene, and security review while preserving a local-first core and avoiding unsupported claims about adoption or maturity.

## Codex Security justification

The code handles captured document images, OCR-derived titles, local persistence, biometric access checks, camera and Photos permissions, and temporary exports. These boundaries can expose sensitive content if logging, storage protection, authorization, cleanup, or dependencies are wrong. Codex Security could help build a threat model, review SwiftData and file-protection assumptions, examine the LocalAuthentication boundary, detect permission drift and sensitive logs, and reduce the transitive network-capable dependency surface.

The current biometric control is an in-app view gate, not application-level encryption. Location access and photo import are not implemented. These limitations make evidence-based security work more useful than a claim that the project is already secure.

## Potential API credit use

If API credits are available, the project could use them for open-source developer tooling, repository maintenance, test generation, security and documentation experiments, and optional prototypes for document metadata extraction. Any AI-assisted document feature should be opt-in, disclose what leaves the device, avoid real private documents in development, and keep the core scanning flow usable without cloud processing.

API credits would primarily support project development, contributor workflows, and open-source experimentation rather than mandatory end-user cloud processing.
