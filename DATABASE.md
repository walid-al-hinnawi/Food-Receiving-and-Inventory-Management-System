# Database setup

## Requirements

- Java 21
- Maven (or the included Maven Wrapper)
- PostgreSQL 15 or later

## Local PostgreSQL

The local PostgreSQL server uses the `ism` database and the dedicated `food_inventory_app` login role. Provide connection settings through environment variables when they differ from these settings. Do not put database passwords in tracked source files.

For machine-specific credentials, create an untracked `application-local.properties` in the project root. It is imported automatically when present and is excluded from Git:

```properties
spring.datasource.username=food_inventory_app
spring.datasource.password=<your-local-password>
```

For local development, this file can also hold a persistent, Base64-encoded `app.security.jwt.secret` (at least 32 random bytes), plus `app.storage.provider=filesystem` and `app.storage.filesystem.root=${user.home}/.food-inventory/objects` when MinIO is not configured. Keep this file private and do not commit it; the JWT key must remain stable between restarts so existing tokens remain valid.

PowerShell example:

```powershell
$env:DB_URL = "jdbc:postgresql://localhost:5432/ism"
$env:DB_USERNAME = "food_inventory_app"
$env:DB_PASSWORD = "<your-local-password>"
$env:JWT_SECRET = "<base64-encoded-random-key-at-least-32-bytes>"
$env:MINIO_ENDPOINT = "http://localhost:9000"
$env:MINIO_ACCESS_KEY = "<your-minio-access-key>"
$env:MINIO_SECRET_KEY = "<your-minio-secret-key>"
$env:MINIO_BUCKET = "food-receipt-images"
$env:INITIAL_ADMIN_USERNAME = "admin@example.com"
$env:INITIAL_ADMIN_PASSWORD = "<unique-password-of-at-least-12-characters>"
.\mvnw.cmd spring-boot:run
```

Generate `JWT_SECRET` with a cryptographically secure random-number generator and Base64-encode it; the application rejects keys that are malformed or decode to fewer than 32 bytes. Do not commit any environment values. On an empty database, setting both `INITIAL_ADMIN_USERNAME` and `INITIAL_ADMIN_PASSWORD` provisions the first ADMIN account with a BCrypt password hash. Remove those bootstrap variables after the initial startup; a configured bootstrap is ignored when any users already exist. Existing user rows from before the authentication migration have no password hash and cannot log in until provisioned through a trusted administrative process.

## Optional demo data

Demo data is disabled by default and is only initialized when the `demo` Spring profile is active and `app.demo-data.enabled=true`. The demo profile sets that property for local/demo use; production should not activate the profile. The seeder creates fictional products, suppliers, receipts, and inspections through the existing services. It never creates or changes user accounts or passwords.

The seed runs in one transaction only when the products, suppliers, and receipts tables contain no business records. It skips initialization when those tables already contain data or when no active user is available, and it recognizes its sentinel product on later starts to avoid duplicates. Receipt attribution uses existing active users; with multiple active users, receipts are distributed among them.

After configuring a local database and creating an initial administrator as described above, opt in for a startup with:

```powershell
$env:SPRING_PROFILES_ACTIVE = "demo"
.\mvnw.cmd spring-boot:run
Remove-Item Env:SPRING_PROFILES_ACTIVE
```

Do not enable demo initialization against a database containing real business records. The initializer does not delete or overwrite existing data.

For local account recovery when no ADMIN can sign in, set `LOCAL_ADMIN_PASSWORD_RESET_ENABLED=true`, `LOCAL_ADMIN_PASSWORD_RESET_USERNAME` to the existing ADMIN email, and `LOCAL_ADMIN_PASSWORD_RESET_PASSWORD` to a new password (12-72 UTF-8 bytes), then start the application once. The reset only changes the password of the named account if it already has the ADMIN role, and writes an audit event without recording the password. After the reset succeeds, stop the application, remove all three reset environment variables, and restart normally. Never enable this option in a deployed environment.

The local `ism` database is initially empty. The application runs Flyway migrations automatically on startup. Migration V2 adds nullable password-hash storage, seeds the four supported role records, and adds a refresh-token table. Hibernate is configured with `ddl-auto=validate`; it checks entity mappings against the migrated schema and does not create or update tables. No source database or application data was present on this new PostgreSQL server, so no data was copied and no existing databases were deleted.

Authentication endpoints:

- `POST /api/v1/auth/login` with `{ "username": "admin@example.com", "password": "..." }`
- `POST /api/v1/auth/refresh` and `POST /api/v1/auth/logout` with `{ "refreshToken": "..." }`
- `GET /api/v1/auth/me` with `Authorization: Bearer <access-token>`
- `/api/v1/users` is ADMIN-only: `GET` lists users, `GET /{id}` looks up a user,
  `POST` creates a user, `PUT /{id}` updates display name and roles, and
  `PATCH /{id}/activation` activates or deactivates an account. Username is
  immutable after creation. User and role changes are audited; role changes are
  accepted only from an authenticated ADMIN request.

Refresh tokens are random opaque values; only their SHA-256 hashes are persisted. Refresh rotates tokens, and logout invalidates the submitted refresh token. Access tokens expire after the configured short lifetime (15 minutes by default). Deactivation blocks current access tokens on the next request and revokes refresh tokens. Configure `CORS_ALLOWED_ORIGINS` as a comma-separated origin-pattern allowlist; the development defaults allow any port on `localhost` and `127.0.0.1` for browser development servers that select a dynamic port.

The security filter chain grants ADMIN-only access to user administration, products/suppliers mutations, settings, and receipt deletion; receipt reads to all four roles and receipt creation/item updates to ADMIN and RECEIVER; inspection reads/writes and receipt approval to ADMIN and QUALITY_INSPECTOR; and reports reads to ADMIN and VIEWER. Unknown `/api/v1/**` routes are denied by default until an explicit role policy is added.

Product and supplier catalog routes are ADMIN-write, multi-role read:

- Products: `POST/GET /api/v1/products`, `GET/PUT /api/v1/products/{id}`, `PATCH /api/v1/products/{id}/status`.
- Suppliers: `POST/GET /api/v1/suppliers`, `GET/PUT /api/v1/suppliers/{id}`, `PATCH /api/v1/suppliers/{id}/status`.
- Collection filters support `page`, `size` (maximum 100), `sort=field,asc|desc`, and product `name`, `code`, `active` or supplier `search`, `active`.
- Supplier requests and responses support the optional `contactName` field.
- `DELETE /api/v1/products/{id}` and `DELETE /api/v1/suppliers/{id}` return 409 when receipt history references the record; otherwise they return 204.

Product codes are normalized to uppercase and unique; allowed default units are `KG`, `TON`, `GRAM`, `PIECE`, and `LITER`. Supplier name, phone, and address are required for API writes. Migration V3 retains existing tables and relationships, adds the catalog fields, and fills blank legacy supplier phone/address values where the prior schema had no address.

## Goods receiving

Migration V4 adds receipt/item notes and inspection status, makes supplier optional for historical/receiving cases where it is unknown, and creates a database-backed receipt-number counter. Receipt numbers use `GR-YYYY-NNNNNN`; all instances lock the counter row while allocating a number inside the receipt transaction.

- `POST /api/v1/receipts`: creates a `DRAFT` receipt; the server sets the employee and receipt number. Request fields: `receivingDate` (`YYYY-MM-DD`), optional `supplierId`, optional `notes`, and non-empty `items` containing `productId`, positive `weight` (up to 3 decimal places), `measurementUnit`, and optional item `notes`.
- `GET /api/v1/receipts` supports `receiptNumber`, `from`, `to`, `month` (`YYYY-MM`), `productId`, `supplierId`, `employeeId`, `status`, plus `page`, `size` (maximum 100), and supported sort fields.
- `GET /api/v1/receipts/{id}` returns receipt details and item-level inspection statuses.
- `PUT /api/v1/receipts/{id}` replaces a draft's editable fields/items; only the creating receiver or ADMIN can modify it.
- `POST /api/v1/receipts/{id}/submit` moves a draft to `PENDING_INSPECTION`.
- `POST /api/v1/receipts/{id}/approve` moves a pending receipt to `APPROVED` and is limited to ADMIN/QUALITY_INSPECTOR. Approval is an explicit action; receipt creation/submission never auto-approves.
- `POST /api/v1/receipts/{id}/cancel` cancels a draft or pending receipt by its creator or ADMIN.

Invalid state transitions return 409 Conflict. Missing/inactive catalog entries and invalid input return 400; receipt access outside a receiver's own records for mutations returns 403. Receipt date filtering and generated-number year use UTC. A receipt can contain repeated products as distinct weighted items; each submitted item is independently persisted and inspected.

## Quality and quantity inspection

Migration V5 expands inspection history with separate quantity and quality verification results. Item results are `PENDING`, `PASSED`, `FAILED`, or `CONDITIONAL`; each inspection records the authenticated inspector, timestamp, notes, both verification results, and a derived outcome. A failed verification takes precedence over a request for further review; otherwise, any `REQUIRES_REVIEW` yields `CONDITIONAL`, and fully acceptable checks yield `PASSED`.

- `GET /api/v1/inspections/pending` returns paginated receipt items from pending-inspection receipts whose current status is `PENDING` or `CONDITIONAL`.
- `POST /api/v1/receipt-items/{id}/inspections` accepts `quantityVerification` (`CORRECT`, `INCORRECT`, `REQUIRES_REVIEW`), `qualityVerification` (`ACCEPTABLE`, `UNACCEPTABLE`, `REQUIRES_REVIEW`), and optional `notes`. The inspector identity and inspection time are set by the server.
- `GET /api/v1/receipt-items/{id}/inspections` returns the item's inspection history in chronological order.
- `GET /api/v1/inspections/{id}` returns one inspection record.

Only active ADMIN and QUALITY_INSPECTOR accounts can read or record inspections. Re-inspections append history and update only that item's current status. A receipt can be approved only after every item has at least one completed inspection; failed items do not change unrelated item outcomes, and approval preserves each item's latest result.

## Receipt item images

Migration V6 adds `attachment_storage_operations`, a durable cleanup journal. The API defaults to a private MinIO bucket; set `MINIO_ENDPOINT`, `MINIO_ACCESS_KEY`, `MINIO_SECRET_KEY`, and optionally `MINIO_BUCKET` through the environment. Provision the bucket privately before starting the API, for example with the MinIO Client (`mc mb local/food-receipt-images`); do not enable anonymous/public access. `STORAGE_PROVIDER=filesystem` selects the local filesystem adapter for development/testing only. `MAX_IMAGE_SIZE` controls the multipart file cap (default `10MB`), `MAX_IMAGE_REQUEST_SIZE` controls the total multipart request cap (default `11MB`), and `MAX_IMAGE_PIXELS` limits decoded image dimensions.

PowerShell example after setting the MinIO environment variables:

```powershell
mc alias set local $env:MINIO_ENDPOINT $env:MINIO_ACCESS_KEY $env:MINIO_SECRET_KEY
mc mb --ignore-existing "local/$env:MINIO_BUCKET"
mc anonymous set none "local/$env:MINIO_BUCKET"
```

- `POST /api/v1/receipt-items/{id}/attachments` accepts `multipart/form-data` with a `file` part. Only PNG/JPEG files with matching MIME type, filename extension, and valid image content are accepted. Keys are generated from item and random UUIDs; original filenames are metadata only.
- `GET /api/v1/receipt-items/{id}/attachments` returns attachment metadata without storage keys or permanent URLs.
- `GET /api/v1/attachments/{id}` streams the object through the authenticated API with `Cache-Control: no-store`; no public or long-lived object URLs are exposed.
- `DELETE /api/v1/attachments/{id}` removes metadata and queues object deletion transactionally. It returns 204 when storage deletion completes immediately, or 202 when deletion is queued for retry.

ADMIN, RECEIVER, and QUALITY_INSPECTOR can upload; receivers can upload/delete only for their own draft or pending-inspection receipts, while inspectors can upload evidence only for pending-inspection receipts. ADMIN can manage attachments across receipts. All four system roles can list/download attachments. The storage layer is behind `StorageService`; MinIO is the runtime adapter and the filesystem adapter is intended for local tests only.

Uploads first persist a cleanup-journal row, then write the object, and finally commit attachment metadata while removing the journal. If the metadata transaction fails, the object is deleted immediately when possible; otherwise a scheduled/startup cleanup retries the persisted operation. Deletes commit a cleanup-journal entry and metadata removal before deleting the object, so storage outages cannot restore visibility or lose the retry record. The cleanup sweep processes old operations after the configurable grace period (`STORAGE_CLEANUP_GRACE_MS`, default one hour), and is safe to repeat after application restarts.

## Monthly reports and receipt history

Migration V7 adds indexes for date/status/supplier/employee report filters and receipt-item product/unit/inspection grouping. Report aggregates execute in the database; histories and rejected/conditional item details are paginated.

- `GET /api/v1/reports/monthly?year=2026&month=11` returns receipt and item counts for the selected UTC calendar month.
- `GET /api/v1/reports/dashboard?date=2026-11-04` returns database-backed total product, supplier, receipt, and rejected-receipt counts, plus the selected day's and month's receiving metrics.
- `GET /api/v1/reports/monthly/products?year=2026&month=11` returns receipt counts and totals by product/unit. `KG`, `TON`, and `GRAM` are converted into `KG`; `LITER` and `PIECE` remain separate totals and are never combined with mass.
- `GET /api/v1/reports/monthly/quality?year=2026&month=11` returns item outcome counts, inspection count, quantity/quality check counts, and a paginated list of `FAILED` and `CONDITIONAL` items (`page`, `size`, maximum 100).
- Each monthly report accepts optional `productId`, `supplierId`, `employeeId`, and `status` filters.
- `GET /api/v1/reports/receipts?from=2026-11-01&to=2026-11-30` returns paginated receipt history. Either date bound may be used, but at least one is required. `to` is inclusive; bounds are interpreted in UTC. Optional filters: `receiptNumber`, `productId`, `supplierId`, `employeeId`, and `status`. Pagination uses `page`, `size` (maximum 100), and supported `sort` fields (`receivedAt`, `receiptNumber`, `status`, `createdAt`, `id`).

Report access is limited to ADMIN and VIEWER. The monthly period uses a half-open UTC range from the first day of the selected month through (but excluding) the first day of the next month, including year boundaries.

## Audit log

Migration V8 extends the existing append-only audit table with previous/new JSON values, optional reason, and request correlation ID. Business audit rows are written in the same transaction as the corresponding operation where possible; upload/delete object-storage operations are audited with the metadata transaction. No password, token, secret, credential, or authorization fields are serialized, and reasons are scrubbed for common credential patterns.

- `GET /api/v1/audit-logs` returns a paginated, newest-first audit history. ADMIN may filter by `userId`, `action`, `entityType`, `entityId`, `from`, and `to`; date bounds are inclusive UTC calendar dates. `page`, `size` (maximum 100), and supported sort fields (`createdAt`, `action`, `entityType`, `entityId`) are available.
- `GET /api/v1/audit-logs/{id}` returns one audit record.

Only ADMIN can read audit history. There are no audit write/delete endpoints; audit entity fields are immutable in JPA, and repository access exposes only save/read operations. Each request receives an `X-Correlation-ID`; valid client values are echoed, otherwise a UUID is generated. The value is persisted with business audit events.

Audited actions include receipt create/update/submit/approve/reject/cancel, item weight changes, inspection decisions, attachment upload/delete, product/supplier create/update/status/delete, user create/activation/deactivation, role assignment, and initial ADMIN bootstrap. Receipt rejection is an explicit ADMIN/QUALITY_INSPECTOR action and requires completed inspections with at least one failed item; an individual failed item does not automatically reject the receipt.

## Inventory management

Migration V9 creates warehouses, per-product warehouse balances, and append-only inventory movement history. It seeds a default `Main Warehouse` and imports each product's total from already-approved receipts as an opening-stock adjustment and balance. Each newly approved goods receipt creates one `RECEIPT` movement per item in the default warehouse in the same transaction as the approval. Receipt quantities are normalized to the product's default unit; mass units convert between `GRAM`, `KG`, and `TON`, while `PIECE` and `LITER` remain separate dimensions.

A product's default measurement unit is immutable after its first inventory movement so existing balances and movement history retain a consistent unit. Product unit updates and inventory operations serialize on the product row.

- `GET /api/v1/warehouses` lists warehouses; `POST /api/v1/warehouses` creates one with `{ "name": "..." }` (ADMIN only).
- `GET /api/v1/inventory/balances?warehouseId=...` lists current on-hand stock, optionally for one warehouse.
- `GET /api/v1/inventory/movements?warehouseId=...` returns up to 200 most recent movements for one warehouse or all warehouses.
- `POST /api/v1/inventory/issues` deducts a positive quantity.
- `POST /api/v1/inventory/adjustments` applies a positive quantity with `direction` `INCREASE` or `DECREASE` and a required reason.
- `POST /api/v1/inventory/transfers` moves a positive quantity between distinct warehouses and records both movement sides in one transaction.

All roles can read inventory. ADMIN and RECEIVER can issue, adjust, or transfer stock; only ADMIN can create warehouses. `ALLOW_NEGATIVE_STOCK` defaults to `false`; when enabled it permits operations to make a warehouse balance negative. Inventory operations lock warehouse rows before balance rows, serializing operations even when a product has no balance row yet, and transfers lock warehouse rows in a stable order to avoid transfer deadlocks. Failed operations roll back both balance changes and movement rows.

The Inventory workspace provides warehouse balances, recent movement history, and issue/adjust/transfer dialogs. The existing receiving and inspection workflow is unchanged; stock is updated only after receipt approval.

To run tests:

```powershell
.\mvnw.cmd test
```

Tests use an in-memory H2 database in PostgreSQL compatibility mode. They execute the same Flyway migration and verify startup, mapped schema, receipt-item columns, and key foreign-key relationships without requiring a local PostgreSQL server. Production and normal application runs use PostgreSQL.

## Database relationship diagram

```mermaid
erDiagram
    APP_USERS ||--o{ USER_ROLES : assigned
    ROLES ||--o{ USER_ROLES : grants
    SUPPLIERS ||--o{ GOODS_RECEIPTS : provides
    APP_USERS ||--o{ GOODS_RECEIPTS : receives
    GOODS_RECEIPTS ||--|{ GOODS_RECEIPT_ITEMS : contains
    PRODUCTS ||--o{ GOODS_RECEIPT_ITEMS : identifies
    GOODS_RECEIPT_ITEMS ||--o{ QUALITY_INSPECTIONS : inspected
    APP_USERS ||--o{ QUALITY_INSPECTIONS : performs
    GOODS_RECEIPT_ITEMS ||--o{ ATTACHMENTS : includes
    WAREHOUSES ||--o{ WAREHOUSE_BALANCES : holds
    PRODUCTS ||--o{ WAREHOUSE_BALANCES : counted
    WAREHOUSES ||--o{ INVENTORY_MOVEMENTS : records
    PRODUCTS ||--o{ INVENTORY_MOVEMENTS : moves
    GOODS_RECEIPTS o|--o{ INVENTORY_MOVEMENTS : receives
    APP_USERS ||--o{ ATTACHMENTS : uploads
    APP_USERS o|--o{ AUDIT_LOGS : acts
```

Each goods receipt item has one product, one positive measured weight, and one measurement unit. Each item can have multiple inspections and attachments. A receipt belongs to one supplier and one receiving user; suppliers can have multiple receipts.
