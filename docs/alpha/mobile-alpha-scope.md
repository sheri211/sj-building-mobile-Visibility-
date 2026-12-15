# SJ Building Mobile Alpha

## Included
- Flutter Android application shell.
- Persian right-to-left interface and dark neutral theme.
- Dashboard, services, finance and account sections.
- Local navigation and informational states.
- GitHub Actions workflow for analysis, widget tests and a debug APK artifact.

## Not connected
- Authentication, OTP or MFA.
- Building/tenant API and production database.
- Real resident, unit or financial records.
- Payments, SMS, push notifications or email delivery.
- Offline synchronization and conflict resolution.
- Production signing, store distribution and backend deployment.

## Validation
The Android workflow runs flutter analyze, flutter test and flutter build apk --debug. A successful workflow run is required before distributing the APK.

This Alpha is for interface evaluation only. Do not enter real resident data or use it for financial operations.
