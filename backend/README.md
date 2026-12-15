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
