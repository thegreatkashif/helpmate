# Changelog

Following [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and semantic versioning.

## [Unreleased]

- Add offline Text studio find and replace with literal matching, a live match count, size-limit protection and one-step undo in English and Hindi.

## [2.0.1] - 2026-12-24

- Return directly to the home screen in your preferred language after initial setup.
- Make documents, speech, letters and Text studio easier to find with adaptive cards and clearer editor controls.
- Keep Android unsigned and ship Windows setup and portable packages.

## [2.0.0] - 2026-12-23

- Add Text studio with spacing cleanup, undo, word count, speech and free PDF export.
- Create a per-user Windows x64 installer alongside the ZIP, with CI install and uninstall checks.
- Introduce Helpmate launcher icons, store graphics and release checksums.
- Publish an optional one-time support link on the website. Android 2.0 ships unsigned.

## [1.0.0] - 2026-12-20

- First stable offline release for Android and Windows. Includes local document reading, speech controls and English and Hindi letter drafting.

- Add device recovery, a public deletion page, staging isolation and consent checks.
- Add internal Play license testing with server verification and Word export. Public checkout stays off.
- Improve letter greetings and add backend tests, monitoring and dependency checks.

## [0.5.0] - 2026-12-20

- Draft a leave, request, complaint, or custom letter in English or Hindi without a model or network.
- Review and edit the draft before copying it or saving it as a UTF-8 text file.

## [0.4.0] - 2026-12-20

- Listen to text and dictate using supported local speech engines.
- Extract embedded PDF text and retry weak Android scans with sparse layout detection.
- Add optional device accounts with separate activity consent and deletion.

## [0.3.0] - 2026-12-20

### Added
- Offline document reader with image and PDF OCR, editable text, page navigation and copyable highlights in the English and Hindi interface.
- Optional CPU inference to select a key sentence using the installed GGUF model. Controlled phrase replacements and basic explanations also work without AI.

### Fixed
- Fixed Android image sampling for PNG and JPEG input. Build 5 replaces build 4.
- Serialized overlapping local model operations and stopped cancelled imports before opening the stream.

## [0.2.1] - 2026-12-18

### Added
- English and Hindi Plans preview with local pricing estimates, feature access checks and informational upgrade messages for paid features only.

### Changed
- Redesigned onboarding, Hardware Doctor, home and model management with adaptive layouts for small phones, landscape, large text and wide windows.

## [0.2.0] - 2026-12-18

### Added
- Local GGUF installation for Android and Windows with optional SHA-256 comparison, cancellation and removal.
- Optional 105.5 MB SmolLM2 download with a pinned revision and mandatory checksum verification.

## [0.1.0] - 2026-12-18

### Added
- Android and Windows foundation with English and Hindi onboarding.
- Local hardware estimates from a configurable quantized model catalog.
- Free entitlements and previews of document, voice and writing tools.
- Automated tests, desktop packaging and Android bundle workflow.
