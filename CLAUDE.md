# CLAUDE.md — Aryan Landmark Flutter Application

## Project Overview

This repository contains the production Flutter mobile application for
Aryan Landmark Solutions.

The application communicates with an already-developed NestJS backend
through REST APIs.

This is a GREENFIELD Flutter application.

Do NOT refer to or reuse implementation code from any previous Flutter
application.

The backend is already implemented and its API contract is considered
authoritative.

---

# 1. AUTHORITATIVE BACKEND CONTRACT

The backend API contract is available at:

docs/backend-api-reference/openapi.yaml

Backend API conventions are available at:

docs/backend-api-reference/api-conventions.md

These documents are the primary source of truth for backend integration.

IMPORTANT:

- Do not invent API endpoints.
- Do not invent request fields.
- Do not invent response fields.
- Do not invent enum values.
- Do not change HTTP methods.
- Do not assume undocumented backend behavior.
- Do not modify the backend from this repository.
- If the Flutter requirement conflicts with OpenAPI, STOP and report the
  conflict instead of guessing.

The backend repository is maintained separately.

---

# 2. BACKEND ARCHITECTURE SUMMARY

The backend is a NestJS + PostgreSQL application.

It uses:

- PostgreSQL
- Prisma
- JWT authentication
- bcrypt password hashing
- Cloudflare R2 for file storage
- REST APIs
- OpenAPI documentation

The database currently contains exactly six application tables:

1. users
2. properties
3. attachments
4. inquiries
5. inquiry_assignments
6. audit_logs

Do NOT create Flutter-side assumptions that require additional backend
tables.

---

# 3. USER TYPES

The backend supports these user concepts:

### APPLICATION_USER

Application users are employees/admins.

Application roles include:

- ADMIN
- EMPLOYEE

### CUSTOMER

Customers are business/customer records.

Customers are NOT application administrators/employees.

A customer may be created by an employee when the required customer does
not already exist.

### MASTER

MASTER is a special backend-level user used for master administration and
provisioning application users.

MASTER authentication is separate from normal application-user
authentication.

The Flutter application should NOT expose MASTER functionality unless
explicitly required by a future Flutter requirement.

---

# 4. APPLICATION ROLES

## ADMIN

ADMIN has broader application-management capabilities.

The exact permissions must follow the backend API behavior and approved
business requirements.

Do not invent additional permissions.

## EMPLOYEE

EMPLOYEE handles normal operational workflows.

Employees can:

- create customers
- create inquiries
- handle inquiries
- assign inquiries
- work with properties according to backend permissions

The exact available operations must follow OpenAPI and backend behavior.

---

# 5. AUTHENTICATION

The normal application authentication flow uses JWT access tokens.

The Flutter application must:

- securely store authentication tokens
- attach the access token to protected API requests
- handle HTTP 401 responses
- clear authentication state when authentication is no longer valid
- never log access tokens
- never display access tokens
- never store passwords in plaintext

Do NOT implement refresh tokens unless explicitly requested later.

Do NOT implement token revocation.

The current backend intentionally uses a simple JWT-based authentication
architecture.

---

# 6. SECURE STORAGE

Authentication credentials/tokens must use secure platform storage.

Do NOT store access tokens in:

- SharedPreferences
- plain JSON files
- application logs
- SQLite without appropriate encryption
- arbitrary local files

Use the approved secure-storage solution selected during Flutter Phase 1.

Do not add multiple competing storage libraries.

---

# 7. API CLIENT

All backend communication must go through a centralized API/network layer.

Do NOT make raw HTTP calls directly from widgets.

Preferred architecture:

UI
↓
State management
↓
Repository
↓
API client
↓
HTTP
↓
NestJS backend

The API client must centrally handle:

- base URL
- headers
- authorization
- JSON serialization/deserialization
- HTTP errors
- timeout handling
- request IDs where applicable
- 401 handling

Do not duplicate networking logic across features.

---

# 8. ENVIRONMENT CONFIGURATION

The Flutter application must support environment-specific API configuration.

At minimum support:

- development
- production

Do NOT hard-code production API URLs throughout the source code.

Do NOT hard-code secrets into the Flutter application.

Remember:

Flutter applications are client applications.

Anything embedded into a mobile application should be treated as
potentially discoverable by the user.

---

# 9. ARCHITECTURE PRINCIPLES

Use a maintainable feature-oriented architecture.

Recommended high-level structure:

lib/
├── core/
│   ├── config/
│   ├── network/
│   ├── routing/
│   ├── storage/
│   ├── errors/
│   ├── theme/
│   └── utils/
│
├── features/
│   ├── auth/
│   ├── dashboard/
│   ├── customers/
│   ├── properties/
│   ├── inquiries/
│   └── attachments/
│
├── shared/
│   ├── widgets/
│   ├── models/
│   └── extensions/
│
└── main.dart

This is a recommended starting structure.

Do not create folders for features that do not exist.

Keep feature-specific code inside the corresponding feature.

Avoid a giant shared utility folder containing unrelated business logic.

---

# 10. STATE MANAGEMENT

Choose ONE state-management approach during Phase 1.

Do not mix:

- Provider
- Riverpod
- Bloc
- GetX
- MobX

unless there is a clearly documented architectural reason.

The selected solution must support:

- authentication state
- loading states
- error states
- form state
- list/detail state
- mutation state
- cache/invalidation where required

Do not introduce unnecessary complexity.

---

# 11. ROUTING

Use centralized application routing.

Routes must be protected according to authentication state.

At minimum the application will eventually contain:

- login
- dashboard
- customers
- properties
- inquiries
- profile/settings where required

Do not implement all screens during Phase 1.

Do not duplicate navigation logic inside individual widgets.

---

# 12. ADMIN VS EMPLOYEE UI

The Flutter application must support different UI experiences for:

ADMIN
EMPLOYEE

The backend remains the final authority for authorization.

IMPORTANT:

Hiding a button in Flutter is NOT authorization.

The backend must still enforce permissions.

Flutter should use the authenticated user's role to provide the appropriate
UX, but never rely on that role for security.

---

# 13. FORMS

Use reusable form components where appropriate.

Forms must provide:

- validation
- loading state
- disabled submit state while submitting
- server-side error display
- success feedback
- cancellation behavior

Do not duplicate validation logic unnecessarily.

Client-side validation improves UX.

Backend validation remains authoritative.

---

# 14. API ERROR HANDLING

The Flutter application must convert backend errors into user-friendly
messages.

Do NOT display raw:

- stack traces
- Prisma errors
- SQL errors
- server internals
- exception class names

The backend's documented error response format is defined in:

docs/backend-api-reference/openapi.yaml

Build a centralized error mapping strategy.

---

# 15. LOADING / EMPTY / ERROR STATES

Every production list/detail screen should account for:

### Loading

Show an appropriate loading state.

### Success

Display the data.

### Empty

Display a useful empty-state message.

### Error

Display a user-friendly retry/action state.

Do not leave screens blank when an API request fails.

---

# 16. ATTACHMENTS

The backend uses Cloudflare R2.

Flutter must NOT directly contain:

- Cloudflare R2 secret keys
- Cloudflare account credentials
- database credentials

Attachment uploads must follow the backend's documented upload flow.

The expected architecture is:

Flutter
↓
Backend requests upload authorization
↓
Backend returns appropriate upload information
↓
Flutter uploads according to the API contract
↓
Flutter finalizes attachment through backend
↓
Backend persists attachment metadata

Do not invent an upload flow.

Follow OpenAPI exactly.

---

# 17. SECURITY

Never log:

- password
- password confirmation
- JWT
- refresh token
- API secret
- database URL
- Cloudflare credentials

Avoid logging sensitive customer information unnecessarily.

Do not put secrets in:

- source code
- Git
- screenshots
- analytics events
- crash reports

---

# 18. UI / UX PRINCIPLES

The application should be:

- professional
- clean
- responsive
- simple for employees
- efficient for data entry
- suitable for real-estate operations

Prioritize usability over decorative animations.

Avoid excessive animations.

Avoid unnecessary gradients and visual complexity.

Use a consistent design system.

---

# 19. PERFORMANCE

Avoid:

- unnecessary rebuilds
- duplicate API calls
- loading entire datasets unnecessarily
- large image downloads when thumbnails are sufficient
- blocking the UI thread
- unnecessary local persistence

Use pagination where the backend API supports it.

Do not invent pagination parameters not documented by OpenAPI.

---

# 20. OFFLINE BEHAVIOR

Do not implement full offline synchronization in the initial MVP.

If the network is unavailable:

- show a clear error
- allow retry
- preserve appropriate unsaved form state where practical

Do not create an offline database architecture unless explicitly requested.

---

# 21. TESTING

Testing is required, but Claude Code token usage is limited.

Prioritize:

1. critical business logic
2. authentication
3. navigation guards
4. API parsing
5. important form validation

Do NOT attempt massive test coverage during every phase.

Avoid writing tests merely to increase test counts.

---

# 22. CODE QUALITY

Use:

- null safety
- strong typing
- const constructors where appropriate
- immutable models where appropriate
- small focused widgets
- meaningful names
- reusable components

Avoid:

- `dynamic` unless genuinely required
- giant widgets
- giant service classes
- duplicated API code
- duplicated validation
- magic strings
- hard-coded URLs
- hard-coded credentials

---

# 23. GIT DISCIPLINE

Do not commit:

- `.env`
- secrets
- generated credentials
- build artifacts
- IDE-specific private configuration

Before every commit:

git status
git diff

Review changes before committing.

Do not commit automatically unless explicitly instructed.

Do not push automatically unless explicitly instructed.

---

# 24. PHASE DISCIPLINE

Flutter development will happen in controlled phases.

Do not implement future phases unless instructed.

When a phase is complete:

1. run required verification
2. report files changed
3. report implementation
4. report tests
5. report issues
6. STOP

Do not automatically continue to the next phase.

---

# 25. IMPORTANT AI DEVELOPMENT RULE

You are acting as a senior Flutter engineer.

Do not guess when requirements are ambiguous.

If you discover:

- API mismatch
- missing API
- unclear permission
- missing field
- conflicting requirement
- undocumented backend behavior

STOP and report it.

Do not silently modify the backend contract.

Do not invent endpoints.

Do not invent database fields.

Do not invent business rules.

---

# 26. CURRENT DEVELOPMENT STATE

Backend:

PRODUCTION-READY MVP

Backend stack:

NestJS
PostgreSQL
Prisma
Cloudflare R2
JWT

Flutter:

GREENFIELD — DEVELOPMENT NOT STARTED

Current task:

Flutter Phase 1 — Project Foundation and Architecture.

Do not implement business features until Phase 1 architecture is approved.