# PlainSign
Native iOS 18+ offline document signing utility. Swift 6, SwiftUI, SwiftData, PDFKit, VisionKit, PencilKit. No third-party runtime dependencies.

## Setup
On macOS with Xcode 16 or newer:

```sh
brew install xcodegen
xcodegen generate
open PlainSign.xcodeproj
```
Select an iPhone simulator; scanning requires a supported physical device. Set your own bundle identifier and signing team for device builds.

The bundle identifier changed from `com.example.inkstone` to `com.example.plainsign` with the rename. Existing Inkstone installations and their local documents remain separate; documents are not migrated automatically.

## Status
Initial scaffold: PDF import, camera scan, local library, PDF preview, original-file SHA-256, signature canvas primitive and signing-event schema. These are source implementations, not device-tested. Signature placement, typed/saved signatures, initials/date, finalized export, audit persistence, share extension and StoreKit remain planned. No account or network service exists.

See docs/ROADMAP.md and docs/SECURITY.md. XcodeGen is a development-only dependency. The generated Xcode project is intentionally not committed.
