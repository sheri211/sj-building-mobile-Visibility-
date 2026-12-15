# SJ Building

SJ Building is the property-management product of SJ Property Management, initially targeting the Iranian market.

## Targets
- Android first, with an installable APK for device testing.
- Flutter client for Android, iOS, Windows, and macOS.
- ASP.NET Core (.NET 10) backend and PostgreSQL database.

## Product requirements
- Persian-first interface; English and German localization planned.
- Multi-tenant organizations and buildings.
- Role-based access enforced by the backend.
- Auditable financial records and verified payment states.
- Explicit offline synchronization and conflict handling.
- No fake APIs, simulated integrations, or claims of production readiness without verification.

## Core modules
Buildings and units; residents and memberships; recurring charges and accounting; payments and receipts; maintenance and equipment history; contractors; cleaning tasks; visitors; reservations; board decisions; documents; notifications; imports and reports; SJ platform administration.

## Delivery gates
A reproducible Android CI build is the first milestone. Production release additionally requires automated tests, tenant-isolation checks, migration validation, security review, backup/restore drills, verified integrations, and deployment validation.

## Repository policy
Never commit credentials, private keys, production secrets, or real resident financial/personal data.

## Mobile Alpha

The repository now contains the first Flutter Android application shell. It provides a Persian RTL dashboard and navigation for services, finance, and account areas. These screens are interface scaffolding only; authentication, tenant data, payments, notifications, and backend integrations are not connected.

### Build an Android test APK

1. Open the **Actions** tab in this repository.
2. Select **Android APK**.
3. Choose **Run workflow** on the main branch.
4. Wait for the workflow to complete successfully.
5. Open the completed run and download the artifact named **sj-building-android-debug**.
6. Extract the artifact ZIP on the Android phone and install the APK. Android may ask permission to install from that file source.

The workflow generates Android platform files, runs Flutter analysis and widget tests, builds a debug APK, and uploads it as a 14-day artifact. A debug APK is for testing, not public distribution.


## Security and backend foundation

A first .NET 10 ASP.NET Core API foundation now lives under `backend/SJ.Building.Api`. It currently includes generic problem responses, baseline security headers, HTTPS/HSTS behavior, an IP rate-limit policy and a liveness endpoint. It does **not** yet implement identity, tenant isolation, database access or business operations; it is not production-ready.

Security engineering notes:
- `SECURITY.md`: vulnerability reporting policy.
- `docs/security/security-baseline.md`: OWASP-aligned requirements and production verification gates.
- `docs/research/github-shortlist.md`: reviewed open-source candidates and license decisions.
- `.github/dependabot.yml`: weekly dependency update proposals.
- `.github/workflows/quality-security.yml`: Flutter analysis/tests, .NET build, secret scan and PR dependency review.

A successful CI run is required before considering the code build-validated. CI checks are not a penetration test or security certification.


## Advanced capabilities catalogue

The mobile app includes an **Advanced** tab with a clearly labelled roadmap catalogue covering IoT and energy monitoring, asset lifecycle and preventive maintenance, multi-building portfolio management, approvals and procurement, QR visitor access, parcel handling, AI-assisted reporting, offline drafts and SJ platform administration. These entries are roadmap descriptions, not active integrations. See [the full capability catalogue and release gates](docs/product/advanced-capabilities.md).
