# SJ Building Backend

Current state: .NET 10 ASP.NET Core API foundation only.

## Included
- Minimal ASP.NET Core API host.
- Generic problem-details exception responses with server-side trace logging.
- Basic security response headers.
- HTTPS redirection and HSTS outside Development.
- IP-partitioned rate limit policy for the currently exposed endpoints.
- Liveness endpoint at `/health/live`.

## Explicitly not implemented
- Authentication, password storage, MFA, refresh-token/session lifecycle.
- Tenant resolution, tenant authorization or PostgreSQL Row-Level Security.
- PostgreSQL connection, EF Core models or migrations.
- Building/unit/resident data APIs.
- Accounting ledger, payments, invoices or approval workflows.
- Production observability, readiness checks, deployment and backup/restore.

Do not deploy this foundation as a production service or enter real resident/financial data. Each missing item requires implementation and automated verification before production.


## Core operations API branch

This feature branch adds Identity-based user storage, JWT bearer authentication, organization membership claims, building/block/floor/unit endpoints, configurable charge rules, a charge-run endpoint with duplicate-period protection and transactional append-only debit entries, maintenance requests, asset records, in-app notifications, a device registry, and Super Admin organization endpoints.

Runtime requires PostgreSQL connection configuration and a random Authentication signing key of at least 64 UTF-8 bytes. Database migrations, PostgreSQL RLS, cross-tenant security tests, invitation onboarding, MFA, payment providers, push/SMS/email providers, authenticated IoT ingestion, bootstrap provisioning, backup/restore and production deployment are still required. Do not use real resident or financial data until those release gates are complete.


## PostgreSQL schema and tenant isolation

Apply backend/database/001_initial_schema.sql once to a new empty PostgreSQL database using a privileged migration account. The application connection must use a separate least-privilege role that is **not** a superuser, table owner, or BYPASSRLS role. The SQL enables and forces RLS on organization-owned tables. Request middleware sets tenant context on the same open connection and resets it before returning the connection to the pool. Login and invitation acceptance establish a narrow tenant session explicitly.

The UserInvitations and RegisteredDevices tables are intentionally not RLS-protected because their public one-time-token/device-authentication entry points must locate a record before a tenant is known. Access to these tables is restricted to exact high-entropy token hash or device ID + secret checks; authenticated list/read endpoints also apply explicit organization predicates. This exception needs independent security review.

### Bootstrap and invitations
- POST /api/v1/bootstrap — one-time first organization + Super Admin creation; requires X-SJ-Bootstrap-Token.
- POST /api/v1/auth/invitations — Company Admin/Super Admin creates a 24-hour invitation; returns the raw token once. No email/SMS delivery is connected.
- POST /api/v1/auth/accept-invitation — accepts the token and creates the user + organization membership.

### Smart building
- POST /api/v1/devices — creates a device and returns its random secret once.
- POST /api/v1/iot/ingest — device sends X-SJ-Device-Id and X-SJ-Device-Secret with sequence-numbered readings.
- GET /api/v1/iot/buildings/{buildingId}/devices/{deviceId}/telemetry — staff-only telemetry history.
- GET /api/v1/company/portfolio — Company Admin portfolio metrics.
- GET /api/v1/sj/overview — Super Admin platform metrics.


### Resident and unit access
- GET /api/v1/me/units — list the caller's active unit memberships.
- POST /api/v1/units/{unitId}/members — staff assigns a user who is already an active Resident/Tenant organization member.
- GET /api/v1/buildings/{buildingId}/units/{unitId}/statement — staff finance roles or a verified unit member only.
