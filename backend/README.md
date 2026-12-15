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
