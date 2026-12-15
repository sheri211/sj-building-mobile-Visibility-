# SJ Building — Advanced Product Capabilities

This document defines the advanced capability catalogue and delivery boundaries for the commercial SJ Building product. A catalogue entry in the mobile app is not evidence that the underlying service is operational.

## Product principles
- Role- and tenant-scoped access: residents only see their own permitted unit/building data; staff access is limited to assigned buildings and duties.
- Server-authoritative financial records: offline actions may create drafts, but cannot settle payments or alter posted ledger entries.
- Explicit consent and auditability for access control, sensors, AI processing, exports, and sensitive administrative actions.
- Hardware integrations must use documented vendor protocols, authenticated device identity, encrypted transport where supported, health monitoring, and a manual fallback.
- AI may summarize and recommend; a human must approve financial postings, access decisions, contract changes, and safety-critical actions.
- Every feature must have acceptance tests, tenant-isolation tests, failure handling, and operational monitoring before being marked active.

## Capability catalogue

### Smart building and energy
1. IoT device registry and gateway management.
2. Water-leak, smoke, gas, temperature, humidity, power-failure and equipment-state alerts.
3. Electricity, water and gas meter readings, consumption trends and anomaly flags.
4. Escalation policies, acknowledgement tracking and emergency contact routing.
5. Device connectivity history, firmware inventory and maintenance windows.

### Facilities and asset lifecycle
1. Asset register for elevators, pumps, boilers, generators, fire systems, CCTV and access systems.
2. Preventive maintenance plans based on calendar, runtime or meter readings.
3. Work orders with priority, SLA, assignment, evidence, parts and cost.
4. Warranty, insurance, inspection certificates and contractor records.
5. Failure history, recurring-fault detection and maintenance-cost analytics.

### Advanced finance and procurement
1. Configurable charge rules: area, headcount, fixed share, equal share and approved combinations.
2. Budget planning, cost centres, petty cash, bank reconciliation and receivable ageing.
3. Multi-step approvals, purchase requests, quotations and purchase orders.
4. Immutable posted ledger with reversal/adjustment documents rather than destructive edits.
5. Payment-provider adapter layer; provider settlement and webhook signature verification.
6. Financial exports with filters, access control and audit logs.

### Access, residents and shared services
1. Time-bound, revocable guest QR credentials with replay protection.
2. Visitor, delivery and parcel handover register.
3. Amenity booking with capacity, rules, cancellation and conflict prevention.
4. Resident announcements, targeted messaging, surveys, voting and meeting minutes.
5. Document vault with versioning, retention rules and granular permissions.

### Multi-building management and SJ SaaS operations
1. Portfolio dashboard for property-management companies.
2. Building comparisons for collection rate, expenses, maintenance SLA and energy use.
3. Tenant onboarding, subscription plans, renewals, invoices and suspension workflow.
4. SJ super-admin with scoped support access, break-glass approval and immutable audit trail.
5. Support tickets, incident management, service status and customer communications.

### AI and analytics
1. Natural-language assistant restricted to the caller's authorized tenant data.
2. Invoice OCR with confidence score and human review before posting.
3. Budget variance explanations and cash-flow scenarios with traceable source figures.
4. Maintenance recommendations based on actual history and sensor data.
5. No autonomous money movement, access grants, emergency-system control or deletion of records.

### Offline and resilience
1. Encrypted local cache for explicitly permitted data.
2. Offline drafts with unique operation IDs, idempotent replay and conflict resolution.
3. Server-authoritative settlement for payments and accounting.
4. Encrypted backups, point-in-time recovery, restore drills and disaster-recovery runbooks.
5. Clear sync state, retry queue, conflict review and data freshness indicators.

## Delivery sequence

### Release 1 — Reliable building operations
Authentication, tenant isolation, buildings/units/residents, service requests, documents, notifications, charge calculation, ledger, receipts and basic reports.

### Release 2 — Professional management
Multi-building portfolio, approvals, procurement, contractor contracts, asset register, preventive maintenance, amenity booking, visitor and parcel workflows.

### Release 3 — Smart building
IoT gateway/device registry, sensor alerts, meter ingestion, energy analytics and verified hardware integrations.

### Release 4 — Intelligence and scale
AI assistant, invoice OCR, predictive maintenance, advanced analytics, offline sync hardening, enterprise SSO options and disaster-recovery automation.

## Activation gates
A capability may be labelled **Active** only after:
- backend endpoint and authorization policy exist;
- tenant-isolation and role-permission tests pass;
- database migrations and rollback strategy are reviewed;
- audit events and privacy/retention rules are defined;
- integration tests cover timeouts, retries, duplicate events and partial failures;
- operational monitoring and support procedures exist;
- security review is complete for the risk level.

The mobile Advanced page currently presents this catalogue as roadmap information only. It must not be interpreted as a claim that sensors, payments, QR access, AI or offline synchronization are already connected.
