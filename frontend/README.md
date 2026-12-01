# Food Receiving and Inventory Management

Flutter client for Android, iOS, Windows, macOS, and Linux. Authentication,
ADMIN user management, product and supplier management, goods receiving,
item-level quality inspection, attachments, and reporting screens are
implemented.

The app is branded **SOL & SMOKER**. First-time signed-out users see a welcome
page with a full-screen, muted, looping grill video before sign-in. The video
is streamed from [Pexels](https://www.pexels.com/video/sizzling-steak-grilling-with-perfect-flames-33461237/)
and requires an internet connection; a local poster is shown while it loads or
if playback is unavailable. Pexels videos can be used in apps under the
[Pexels license](https://www.pexels.com/license/).

## Run

Install Flutter 3.41 or later. Android builds additionally require Android
Studio with the Android SDK and accepted SDK licenses. Windows builds require
Visual Studio 2022 with the **Desktop development with C++** workload. From
this directory:

```powershell
flutter pub get
flutter run -d windows
```

For API-backed screens, start PostgreSQL and the backend from the repository
root in a separate terminal:

```powershell
.\mvnw.cmd spring-boot:run
```

The default API base URL is centralized in `lib/core/config/app_config.dart`.
Override it at build/run time with `--dart-define=API_BASE_URL=...` when the
client is not running on the same computer as the backend.

For an Android emulator, use the emulator's host-machine loopback address:

```powershell
flutter run -d <android-device> --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1/
```

For a physical Android phone, connect the phone and computer to the same
non-guest Wi-Fi network, enable USB debugging, and run:

```powershell
flutter devices
.\run-android.ps1 -DeviceId <phone-device-id>
```

The helper discovers the computer's current Wi-Fi IPv4 address, checks
`/actuator/health` through that address, verifies the phone can reach TCP port
8080 on the computer, and passes the resulting
`http://<computer-ip>:8080/api/v1/` URL to Flutter. Start the backend first.
The host health check alone does not prove the phone can connect; if the phone
check fails, inspect Windows and third-party firewall rules for a Private
network TCP 8080 allow rule limited to the local subnet. Do not use
`localhost` or `10.0.2.2` as the API host on a physical phone.

If PowerShell blocks the local helper script, run it without changing the
machine's execution policy:

```powershell
powershell -ExecutionPolicy Bypass -File .\run-android.ps1 -DeviceId <phone-device-id>
```

The Android debug manifest permits cleartext HTTP for local development only;
release builds do not enable this setting. Set `API_BASE_URL` to the HTTPS API
endpoint for deployed environments. The API URL is configuration, not a secret.

## Implemented structure

- `lib/app`: app setup, GoRouter route protection, and responsive shell.
- `lib/core/config`: compile-time API configuration.
- `lib/core/network`: Dio client, rotating-token refresh, expiry handling, and
  secure token storage.
- `lib/core/errors`: API/network exception mapping.
- `lib/core/theme`: shared light/dark Material theme and Riverpod theme state.
- `lib/core/widgets`: reusable async states and responsive form/collection
  building blocks.
- `lib/features/auth`: login, session restore, current user, logout, and refresh.
- `lib/features/users`: ADMIN-only list, create, edit, role assignment, and
  activation/deactivation.
- `lib/features/products`: searchable, paginated catalog, product details,
  create/edit forms, active filter, and ADMIN-only status changes.
- `lib/features/suppliers`: searchable, paginated catalog, supplier details,
  create/edit forms, active filter, and ADMIN-only status changes.
- `lib/features/receipts`: searchable, filterable, paginated receipt history;
  responsive multi-item draft creation and submission; receipt details,
  attachment viewing, and ADMIN-only audit history.
- `lib/features/quality`: paginated pending item-inspection queue, receipt
  progress, evidence-photo viewing, item-level quantity/quality decisions,
  inspection history, and result submission for ADMIN/QUALITY_INSPECTOR roles.
- `lib/features/reports`: backend-driven dashboard metrics and trends, monthly
  product/quality reports, and paginated receipt history with year, month,
  product, supplier, employee, and status filters.
- `lib/features/receipts/presentation/attachment_gallery.dart`: camera capture
  and multi-image selection on mobile, desktop image-file selection, previews,
  compression where supported, multipart upload progress/retry, secure gallery
  viewing, and authorized deletion.

Secure tokens are stored with `flutter_secure_storage` using each platform's
native secure-storage implementation. Linux builds require Secret Service
(`libsecret`) support. Do not persist tokens in preferences or source code.

The client calls `POST /api/v1/auth/login`, `POST /api/v1/auth/refresh`,
`POST /api/v1/auth/logout`, and `GET /api/v1/auth/me`. Access-token 401
responses trigger a single-flight refresh and retry; invalid refresh tokens
clear local credentials and return to sign-in. ADMIN routes are gated by the
authenticated user's roles, while the backend remains authoritative.

User management uses `GET/POST /api/v1/users`, `GET/PUT /api/v1/users/{id}`,
and `PATCH /api/v1/users/{id}/activation`. Editing updates display name and
roles; usernames remain immutable. The backend's PUT operation is ADMIN-only
and audits display-name and role changes.

Products and suppliers use the existing paginated API responses and only
expose create/edit/status actions to ADMIN users. Other roles can search and
view catalog records as permitted by the backend. Product name and code filters
are separate to match the server's AND semantics; supplier search is handled
server-side across name, phone, and email.

Receipt list and detail screens use the existing `/api/v1/receipts` API.
Receipt numbers, acting user, workflow status, and business validation remain
server-controlled. The client creates receipts as drafts and submits them in a
separate request. Item weights are validated before sending; photographs are
downloaded through the authenticated attachment endpoint and are not exposed
through public storage URLs. Receipt audit history is requested only for ADMIN
users.

Quality inspection uses `GET /api/v1/inspections/pending`,
`GET /api/v1/receipt-items/{id}/inspections`, and
`POST /api/v1/receipt-items/{id}/inspections`. The inspector records quantity
and quality verification independently; the backend derives PASSED, FAILED,
or CONDITIONAL. Both the route guard and backend enforce inspector access.

Receipt-item photographs are uploaded as multipart `file` parts to the
existing attachment API. Camera capture is enabled on Android/iOS; gallery
selection uses the native image picker on mobile, and desktop file selection
uses the platform file picker. JPEG images are resized/compressed where the
platform supports it. The client enforces the backend's 10 MB limit and
JPEG/PNG formats, while the backend validates content and authorization.
Image bytes remain transient in memory for preview/upload and are not written
to application preferences. iOS camera/photo-library usage descriptions and
the Android camera permission are declared in platform manifests.

Dashboard and report values come from authenticated `/api/v1/reports` APIs.
Backend aggregates group weights by compatible unit; the client does not combine
unlike units or calculate totals from incomplete receipt pages. Approved receipt
and rejected item dashboard metrics are scoped to the current month; pending
inspection items are counted across dates.

## Checks

```powershell
flutter analyze
flutter test
flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1/
flutter build windows --debug
```
