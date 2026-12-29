# SJ Building Agent Instructions

Inspect the existing Flutter app, backend, architecture, security and product scope before changes. Preserve existing work and do not convert roadmap catalogue entries into claims of implemented functionality.

## Mandatory UI quality skills
For any UI/UX, Flutter, responsive, localization or visual change:
1. Read `.agents/skills/cross-platform-ui-quality/SKILL.md` and `docs/quality/UI-QUALITY-STANDARD.md`.
2. Apply Taste Skill's critique-first visual direction, current Web Design Guidelines where relevant, and TypeUI/Awesome Design Skills as references adapted to the SJ product. Do not copy a reference theme's brand colors blindly.
3. Reuse the SJ engineering practices: frontend-art-direction, visual-ui-ux-engineering, design-system-governance, responsive-rtl-engineering, accessibility-wcag-engineering and cross-platform-ui-quality, visual-regression-qa from the SJ AI Engineering Library when available.
4. Use Flutter-native semantics, widget/integration tests and screenshots for native Flutter surfaces. Playwright CLI is required only for an actual Flutter Web surface that is built and served.
5. Verify Persian RTL, long labels, text scaling, small/large layouts, keyboard/focus where supported, and empty/error/loading states.

## Product and data integrity
- Tenant isolation, financial ledger integrity and access-control checks are mandatory.
- Never claim payment, QR access, offline sync, IoT, AI or cloud functionality is operational until its real integration and tests prove it.
- Do not use real resident or financial personal data in tests.
- Report exact commands, test outcomes, build state and remaining blockers.
