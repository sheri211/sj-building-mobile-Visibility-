# Architecture Overview

## System shape
Start with a modular monolith. Use Flutter for Android, iOS, Windows, and macOS clients; ASP.NET Core (.NET 10) for the backend; and PostgreSQL as the authoritative database. Add background workers, object storage, caching, and message queues only where justified by measurable requirements.

## Tenant isolation
Every tenant-owned record must have an explicit tenant scope. Derive tenant context from authenticated membership, never from an untrusted client field. Enforce authorization in backend services and use PostgreSQL row-level security where appropriate. Add automated cross-tenant access tests before real customer data is accepted.

## Identity and access
Support phone/email login, secure password hashing, verification codes, MFA, session/device management, and role permissions scoped to organization, building, and unit. Enforce all permissions on the server.

## Financial integrity
Financial records are append-only. Correct errors through reversal or adjustment entries with actor, timestamp, reason, and references. Payment success is authoritative only after server-side gateway verification or documented manual reconciliation.

## Offline operation
Queue only approved offline actions. Give each mutation a stable operation ID and make server processing idempotent. Define conflict rules per domain. Never silently resolve financial or access-control conflicts on the client.

## Core modules
Organizations and buildings; units and occupancy; people and memberships; charge rules and ledgers; payments and receipts; maintenance and assets; contractors; cleaning; visitors; reservations; board voting and minutes; documents; notifications; imports and reporting; platform administration and subscriptions.

## Operations and security
Use structured logs, metrics, tracing, encrypted transport, managed secrets, rate limits, dependency scanning, reviewed database migrations, automated backups, and tested restore procedures. Never commit secrets or real resident data.

## Release gates
1. Android CI produces a reproducible installable APK.
2. Functional alpha passes automated critical-flow tests against a controlled backend.
3. Pilot readiness requires tenant-isolation, financial-invariant, offline-sync, migration, backup/restore, observability, and security tests.
4. Production requires verified integrations, deployment validation, incident response, and support procedures.

An APK build alone does not establish backend or production readiness.