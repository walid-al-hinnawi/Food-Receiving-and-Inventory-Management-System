# Food Receiving and Inventory Management System

## System architecture

Use a modular, layered client/server architecture:

- **Flutter clients** for Android, iOS, Windows, macOS, and Linux where supported. The client handles workflows and presentation; it is not an authority for permissions, inspection decisions, or stock changes.
- **Spring Boot REST API** as the single source of business rules and authorization. Keep controllers, application services, persistence, and integrations separated.
- **PostgreSQL** for users, catalog, receipts, inspections, and inventory ledger data. Use Flyway for all schema changes.
- **S3-compatible object storage** (MinIO locally/development; S3 or compatible service in production) for inspection images. Store image metadata and object keys—not image bytes—in PostgreSQL.
- Deploy the API, database, and object storage as separate services. Keep credentials and signing keys in environment-specific secret management, never in source control.

The backend foundation uses Spring Boot 3.5.6 and Java 21, with the root package `com.foodinventory`. The Flutter application foundation, authentication, user management, product and supplier catalog, and goods receiving UI have been implemented in `frontend/`.

## Database entities and relationships

All primary keys are UUIDs. Use foreign keys, appropriate unique constraints, audit timestamps, and `BigDecimal`/PostgreSQL `NUMERIC` for measured quantities.

- **User**: login identity, password hash, active state; assigned one or more roles.
- **Role / Permission**: role-to-permission mapping for backend authorization.
- **Supplier**: supplier identity and contact/business details.
- **Product**: product name/code, description, and active state.
- **UnitOfMeasure**: supported units and, where applicable, conversion metadata. Do not convert unlike units implicitly.
- **Receipt**: receipt reference, supplier, receiving employee, receipt date/time, and workflow status. One receipt has many receipt items.
- **ReceiptItem**: receipt, product, measured quantity and unit, and item-level inspection outcome. Each item is inspected and photographed independently.
- **Inspection**: receipt item, inspector, inspection time, quantity inspected/accepted/rejected where applicable, quality result, and notes. Keep the decision and its actor on the server.
- **ReceiptItemImage**: receipt item, object key, original filename, content type, size, checksum, uploader, and upload time. One item can have multiple images.
- **InventoryTransaction**: immutable stock movement linked to the source receipt item, quantity/unit, movement type, and creation time. Record corrections as compensating transactions rather than rewriting history.
- **InventoryBalance** (optional derived/cache table): product and unit balance, maintained transactionally with ledger entries if introduced; the ledger remains the source of truth.

Relationships: a supplier has many receipts; a user can receive many receipts and perform many inspections; a receipt owns many receipt items; each receipt item refers to one product and unit and owns its inspections, images, and inventory transactions. A user has roles through a join table; roles have permissions through a join table.

## Backend package structure

Use the lower-case Java root package `com.foodinventory` and feature-oriented packages with clear layers:

```text
<root>/
  config/                 # security, persistence, storage, OpenAPI
  common/                 # API errors, shared validation, pagination
  auth/                   # controller, service, DTOs
  user/                   # controller, service, repository, entity, DTO, mapper
  supplier/
  product/
  receiving/              # receipt, receipt item, inspection, image metadata
  inventory/              # ledger and balance queries
  reporting/
```

Keep entities and repositories internal to the backend. Controllers accept validated request DTOs and return response DTOs; services enforce business rules and transactions; mappers translate between DTOs and entities. Avoid a generic abstraction layer where a feature package is sufficient.

## Flutter folder structure

Organize by feature; keep shared UI and infrastructure separate:

```text
frontend/
  lib/
    app/                   # app setup, theme, router
    core/                  # API client, auth/session, shared errors, utilities
      config/
      errors/
      network/
      theme/
      widgets/
    features/
      auth/
        application/
        data/
        presentation/
      dashboard/
      products/
      suppliers/
      receipts/             # receipt entry and item workflows
      quality/
      attachments/
      reports/
      users/                # ADMIN-only user administration
```

Within a feature, separate presentation, Riverpod providers/state, and data/repository code as the feature grows. Use Dio for REST and GoRouter for navigation. Keep tokens in platform-appropriate secure storage; do not put secrets in the app bundle. The Flutter project lives in `frontend/`, separate from the Maven backend.

## API conventions

- Prefix endpoints with `/api/v1`; use resource-oriented paths and HTTP methods.
- Use UUIDs in paths, JSON request/response DTOs, ISO-8601 timestamps with timezone, and explicit decimal quantities with units.
- Validate all input at the API boundary and enforce domain invariants in services. Never serialize JPA entities.
- Return consistent RFC 9457 Problem Details errors, with field validation details where relevant. Do not expose stack traces or internal details.
- Use pagination and stable sorting for collection endpoints; apply explicit date ranges and filters for reports.
- Use idempotency protection for operations where client retries could create duplicate receipts or stock movements.
- Upload and download images through authenticated, item-scoped API routes; use server-generated object keys and private storage rather than exposing permanent public URLs.

## Authentication and authorization

Use Spring Security with short-lived HS256 access tokens and rotating/revocable refresh tokens. Passwords are hashed with BCrypt; refresh token values are opaque, randomly generated, and only their SHA-256 hashes are persisted. Keep the Base64-encoded JWT signing key outside the repository, require at least 32 decoded bytes, and configure access/refresh lifetimes with environment-backed settings. Provision the first ADMIN only from one-time environment credentials when the user table is empty.

Define roles and permissions on the server (`ADMIN`, `RECEIVER`, `QUALITY_INSPECTOR`, and `VIEWER`), and check permissions at API/service boundaries. All `/api/v1/users` endpoints are ADMIN-only; role and activation checks in Flutter are navigation/UI safeguards, not authorization. Derive the acting user from the authenticated principal, never from a client-supplied user ID. Only authorized ADMIN user-management requests can assign roles; login and ordinary client requests cannot alter claims or roles. Never accept client-supplied approval statuses or stock decisions as authoritative. User deactivation blocks access tokens on the next API request and revokes refresh tokens. Audit sensitive actions, including receipt submission, inspection decisions, user/role changes, and inventory adjustments.

## Image storage strategy

Use a private bucket with MinIO for local development and an S3-compatible provider in production. The API authorizes the user and receipt item before streaming uploads/downloads; no public storage URL is returned. Generate opaque object keys (not user-provided paths), enforce file size and allowed image formats, and persist metadata only after successful upload. A durable cleanup journal records incomplete uploads and pending deletes so storage/database failures can be retried after restart. Do not make buckets public; use lifecycle/retention policies and backups appropriate to operational requirements.

## Development phases

1. **Foundation**: align Java/Spring versions and package naming; establish configuration profiles, PostgreSQL, Flyway, error handling, validation, security foundations, and automated test conventions.
2. **Identity and catalog**: users/roles/permissions, suppliers, products, and units of measure.
3. **Receiving and inspection**: create receipts with multiple items, record item-level quantities/units, record inspection outcomes, and attach images.
4. **Inventory**: create ledger movements from eligible receipt items, expose balance/history queries, and support auditable adjustments.
5. **Reports**: date/month, product, supplier, and employee filters; monthly summaries and exports as agreed.
6. **Production readiness**: operational monitoring, backup/restore, deployment configuration, security review, performance checks, and supported-platform verification.

Implement and approve one phase at a time. Phases 1 through 15 are implemented: the Java/Maven baseline, PostgreSQL/Flyway setup, initial entities and repositories, authentication, user administration, RBAC, product/supplier catalog management, goods receipt creation/workflow, item-level quality/quantity inspection history, private item image storage via a provider abstraction, database-aggregated monthly reports and paginated receipt history, append-only business audit logging with request correlation, the Flutter application foundation, Flutter authentication with ADMIN user management, Flutter product/supplier catalog screens, Flutter goods receiving list/draft-entry/submission/details screens, the Flutter item-level quality inspection dashboard and workflow, responsive Flutter attachment capture/selection, previews, multipart uploads, progress/retry, secure viewing, authorized deletion, and responsive dashboard and reporting screens backed by the report APIs.

The reporting API includes monthly summaries, product totals, quality outcomes, and paginated receipt history. Dashboard date/month aggregates and daily/monthly receipt trends are computed by the backend. The report API also exposes employee display-name options without granting access to ADMIN-only user management. Weight totals are grouped by unit, converting only compatible mass units (GRAM, KG, TON) to KG; the Flutter client does not calculate totals from partial paginated receipt data.

## Important business rules

- A receipt can contain multiple items; quantity, unit, inspection, and images belong to each item, not just the receipt.
- Validate positive quantities and supported units. Preserve the recorded unit and precision; only convert units where a defined, valid conversion exists.
- Do not create available inventory merely because a receipt was entered. Inventory movements must follow the configured inspection/approval policy, and accepted, rejected, and quarantined quantities must not be conflated.
- A receipt item’s inspection result is recorded with the inspector and timestamp. Changes to finalized decisions require an authorized, auditable correction rather than silent overwrite.
- Only authorized employees can create, inspect, approve, adjust, or report on records. The server determines the acting user and enforces workflow transitions.
- Receipt creation and related item writes are transactional. Inventory ledger creation and any balance update occur atomically to prevent duplicate or partial stock changes.
- Preserve historical receipt and ledger records. Correct errors through explicit amendments or compensating inventory transactions.
- Store images against the specific receipt item and enforce access checks on every upload and download.
- Monthly reporting uses a documented business timezone and date-boundary convention; retain timestamps consistently and apply the reporting timezone when aggregating.
