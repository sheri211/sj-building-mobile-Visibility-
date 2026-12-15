# SJ Building security baseline

Status: engineering requirements; not a certification or completed penetration test.

Primary reference: [OWASP Application Security Verification Standard (ASVS)](https://github.com/OWASP/ASVS), stable v5.0.0 as identified by the project README on 2026-12-15.

## Identity and sessions
- Use a maintained identity implementation; never design password hashing, token signing, OTP generation or cryptography from scratch.
- Passwords must be stored using a supported adaptive password hash (ASP.NET Core Identity's configured password hasher), never reversible encryption or plain text.
- Require verified identity before granting building membership.
- Support MFA for privileged roles and sensitive operations; prefer phishing-resistant passkeys/WebAuthn where feasible, with secure recovery.
- Short-lived access tokens, rotating/revocable refresh sessions, device/session inventory, server-side revocation and secure logout.
- Rate-limit login, password reset, OTP issuance and verification; use generic responses to reduce account enumeration.
- Never log passwords, access tokens, refresh tokens, OTP values, payment credentials or full personal data.

## Authorization and tenant boundaries
- Deny by default; authorize every API request on the server.
- Enforce role + tenant + building + unit scope; a UI-hidden button is not authorization.
- Resolve tenant membership from the authenticated server-side principal and verified membership records, not a client-provided tenant header/body field.
- Apply PostgreSQL RLS as defense in depth, use transaction-scoped tenant context, and ensure pooled connections cannot leak tenant state.
- Test cross-tenant reads, writes, exports, attachments, background jobs and cache keys.
- Use explicit permissions for sensitive actions and separation of duties for financial approvals.

## Data and application security
- TLS for all network traffic; managed secrets outside source control.
- Encrypt sensitive data at rest using platform/database/storage capabilities with documented key rotation and recovery.
- Validate input at boundaries; parameterized database access; output encoding; safe file upload type/size/content checks.
- Restrict CORS, security headers, upload paths, API payload sizes and request rates.
- Protect against IDOR/BOLA, CSRF where cookie authentication is used, SSRF, injection, mass assignment and unsafe deserialization.
- Use idempotency keys and concurrency controls for payments and financial commands.
- Append-only financial ledger, immutable audit events, correction/reversal entries, and controlled exports.
- Backups must be encrypted, access-controlled and regularly restored in isolated drills.

## Mobile security
- Do not embed server secrets, private signing keys, service credentials or privileged API keys in the APK.
- Store only necessary session material using Android Keystore-backed secure storage; avoid storing long-lived credentials in ordinary preferences.
- Treat screenshots, clipboard, logs, backups and app-switcher previews as potential disclosure channels for sensitive screens.
- Validate TLS normally; never disable certificate validation in production.
- Assume the client can be modified or rooted; the server remains the security authority.
- Minimize offline sensitive data, encrypt local databases where needed, and define revocation/expiry behavior.

## Build and supply-chain security
- Protect the default branch and require review for security-sensitive changes.
- Use Dependabot for NuGet, Pub and GitHub Actions updates.
- Scan for leaked secrets and vulnerable dependencies.
- Pin third-party actions and package versions; review updates before merging.
- Generate and retain build provenance/SBOM for release artifacts.
- Separate debug artifacts from signed production releases; keep signing keys outside the repository.
- Do not ship until build, tests, tenant-isolation checks and security review are green.

## Required verification before production
- Threat model covering residents, building managers, accountants, contractors, platform administrators and support staff.
- Automated tests for authentication, authorization, tenant isolation, financial concurrency and audit trails.
- Dependency and secret scans.
- SAST and DAST on deployed staging.
- Independent penetration test with remediation and retest.
- Backup restore and disaster-recovery exercise.
- Privacy/data-retention and incident-response procedures.


## Implemented controls in the core API branch (verification status is limited)
- ASP.NET Core Identity password hashing, minimum 12-character password policy, complexity requirements and five-failure lockout.
- 15-minute signed JWT access tokens with issuer, audience, signature and lifetime validation. Refresh-token rotation and immediate revocation are not yet implemented.
- Organization membership is required at login; role and organization claims are issued from the server-side membership row.
- A one-time bootstrap endpoint is protected by a high-entropy secret and becomes unusable after the first user exists. Remove the bootstrap secret immediately after first provisioning.
- One-time invitation tokens are 256-bit random values; only SHA-256 hashes are stored; tokens expire after 24 hours and are consumed once.
- Authenticated request middleware establishes tenant context on the same PostgreSQL connection, then clears it before returning the connection to the pool.
- SQL schema enables and forces RLS on organization-owned data tables. CI verifies cross-organization reads and writes are denied using a non-owner, non-superuser role.
- Residents are restricted to active unit memberships for their unit list, unit-specific maintenance requests and unit financial statements.
- Device credentials are random and returned once; only SHA-256 hashes are stored. Telemetry ingestion checks a monotonic sequence number and timestamp window.
- Gitleaks, Flutter analysis/tests, .NET build/unit tests, and PostgreSQL schema/RLS checks run in GitHub Actions.

## RLS exceptions requiring explicit review
AspNetUsers and the standard ASP.NET Identity tables remain outside tenant RLS because login and identity-store operations are global. UserInvitations is queried only by a high-entropy one-time token hash during anonymous acceptance. RegisteredDevices is queried by device ID before the organization is known, then secret-verified and tenant-scoped for telemetry writes. These exceptions are documented and must be included in an independent security review. The runtime database account must not be a superuser, table owner or BYPASSRLS role.
