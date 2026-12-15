# GitHub research shortlist for SJ Building

Review date: 2026-12-15

This is a technical and licensing triage, not a security certification. Repository activity, stars, and popularity are discovery signals only. Every dependency must still be version-pinned, vulnerability-scanned, tested in this product, and reviewed before production.

## Candidates reviewed

| Project | Observed repository state | License / constraint | Decision |
|---|---|---|---|
| [Flutter Shadcn UI](https://github.com/nank1ro/flutter-shadcn-ui) | Active; README advertises a broad component set; repository metadata showed 2,868 stars and a recent push on 2026-12-08 | MIT. Its current pubspec requires Dart >=3.11.0 and Flutter >=3.47.0 | Approved as a candidate UI component source after the CI Flutter version is confirmed. Do not add blindly: verify SDK compatibility, transitive dependencies, accessibility, RTL, and app size first. Preserve MIT copyright/license notices when redistributing copied substantial portions. |
| [Flutter Responsive Admin Panel](https://github.com/abuanwar072/Flutter-Responsive-Admin-Panel-or-Dashboard) | Public, non-archived; metadata showed 7,124 stars; last push reported 2026-07-28 | MIT | Use as a visual/layout reference for responsive dashboards, cards, charts and tables. Do not transplant its whole app architecture. Preserve notices if code is reused. |
| [Finbuckle.MultiTenant](https://github.com/Finbuckle/Finbuckle.MultiTenant) | Active; metadata showed 1,637 stars and a push on 2026-12-11 | LICENSE file says Apache-2.0, but its README announces an Open Source Maintenance Fee effective 2026-11-10 for revenue-generating use of official releases | **Do not adopt for SJ Property Management without written legal/commercial clearance and fee review.** An Apache-2.0 LICENSE alone does not resolve the additional published commercial terms. Implement tenant isolation with reviewed first-party ASP.NET Core/EF Core/PostgreSQL patterns initially, or select a commercially cleared alternative. |
| [ABP Framework](https://github.com/abpframework/abp) | Very active; metadata showed 14,478 stars and a push on 2026-12-15 | LGPL-3.0 | Do not copy framework code into the proprietary product without a license compatibility review. It is a useful architecture reference, but it is a large framework and may impose unnecessary complexity. |
| [OWASP ASVS](https://github.com/OWASP/ASVS) | Active standard repository; README identifies stable v5.0.0 | CC BY-SA 4.0 for the standard text | Adopt ASVS 5.0.0 as a security verification checklist and cite it. It is a requirements standard, not a guarantee that an implementation is secure. |

## Selected direction

### Mobile UI
- Build an original SJ design system: dark neutral surfaces, restrained silver accents, clear typography, high contrast, Persian RTL, responsive layout and accessible touch targets.
- Use the Flutter Shadcn UI project as a candidate source for individual components only after SDK compatibility and dependency review.
- Use the responsive dashboard repository as inspiration for information hierarchy, not as a copied full application.
- Never copy proprietary assets, screenshots, logos, fonts, or code without checking their individual licenses.

### Backend
- Continue with ASP.NET Core on .NET 10 LTS and PostgreSQL.
- Prefer built-in ASP.NET Core authentication/authorization primitives and explicit policy-based access control.
- Design tenant isolation as a mandatory server-side boundary. Never trust a tenant ID supplied by the mobile client.
- Use database constraints and PostgreSQL Row-Level Security as defense in depth, with integration tests proving cross-tenant access is rejected.
- Keep accounting entries append-only and use compensating records instead of editing/deleting posted financial history.
- Do not adopt Finbuckle or ABP until licensing and operational fit are explicitly cleared.

## Acceptance gates for every imported library or code sample

1. Confirm repository and exact version/tag/commit.
2. Confirm license at the exact source path and any additional commercial terms.
3. Check release activity, maintainer response, open security advisories and dependency tree.
4. Pin versions and enable Dependabot.
5. Run static analysis, unit/integration tests and vulnerability scans.
6. Review code for tenant leakage, unsafe defaults, secret exposure and untrusted input.
7. Record source attribution and local modifications.
8. Do not describe code as audited or certified unless an independent audit report actually exists.
