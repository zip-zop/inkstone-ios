# Roadmap
1. Validate build and ingestion on simulator/device; handle oversized PDFs, encrypted PDFs, deletion and orphan recovery.
2. Editor: PDF page-space placements with rotation/crop-box handling, drag/resize, undo, multi-page navigation. Test coordinate round trips.
3. Signature library: handwritten, typed, initials and date; protected storage, explicit reuse and deletion.
4. Finalize: explicit intent, render overlays into a new PDF without altering original; preserve text and vector content where feasible. Export via share sheet. Persist signing event and verify exported bytes against trusted local digest.
5. Incoming share extension: app group inbox, coordinated file handoff, validate imports. Test extension lifecycle.
6. StoreKit 2: local entitlement cache, purchase/restore; core signing remains usable offline. Optional accounts deferred until purpose and privacy model are defined.
