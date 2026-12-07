# Library App API Documentation

This document describes the Laravel API currently registered by `BackEnd/routes/api.php`. The API prefix is `/api`; replace the example origin `http://localhost` with the origin where the backend is deployed.

## Table of Contents

- [API conventions](#api-conventions)
- [Authentication](#authentication)
  - [Register](#1-register)
  - [User login](#2-user-login)
  - [Admin login](#3-admin-login)
  - [Logout](#4-logout)
  - [Current user](#5-current-user)
- [Books](#books)
  - [List books](#1-list-books)
  - [Get a book](#2-get-a-book)
  - [Create a book](#3-create-a-book-admin)
  - [Update a book](#4-update-a-book-admin)
  - [Delete a book](#5-delete-a-book-admin)
- [Borrowing orders](#borrowing-orders)
  - [Create an order](#1-create-an-order)
  - [List my orders](#2-list-my-orders)
  - [List orders for a user](#3-list-orders-for-a-user)
  - [Get an order](#4-get-an-order)
  - [List all orders](#5-list-all-orders-admin)
  - [List a user's orders](#6-list-a-users-orders-admin)
  - [Get any order](#7-get-any-order-admin)
- [Shared response and error formats](#shared-response-and-error-formats)
- [Implementation Issues](#implementation-issues)

## API conventions

| Item | Behavior |
|---|---|
| Base path | `/api` |
| JSON request header | `Accept: application/json` is recommended. For JSON bodies, send `Content-Type: application/json`. API routes are configured to render exceptions as JSON even without an `Accept` header. |
| Authentication | Protected routes use Laravel Sanctum. Send `Authorization: Bearer <token>` using the token returned by login or registration. |
| Token behavior | Login deletes all of that user's existing personal access tokens before issuing a new `library-app` token. Logout deletes only the token used for the current request. Sanctum token expiration is not configured in the application config. |
| Roles | The persisted role values are `user` and `admin`. Public registration always creates a `user`. |
| File storage | Book images are stored on the `public` disk. Resource responses generate their URL using the configured public-disk URL. |
| Route parameters | `{book}`, `{order}`, and `{user}` are resolved by Laravel model route binding. A missing model results in a 404 response. |
| JSON errors | The application configures `/api/*` requests to render exceptions as JSON. Validation, authentication, authorization, and HTTP-conflict errors are described below. |

Authentication endpoints and the public book endpoints do not require a token. User and admin routes require a valid Bearer token as specified per endpoint. There is no API endpoint for wallet funding, book/order status transitions, or address management independent of order creation.

### Input validation conventions

- Form Request validation failures return HTTP `422` with Laravel's JSON validation structure: `message` and an `errors` object whose keys are field paths and whose values are arrays of messages.
- Several validation and authentication messages are defined in Arabic. The prose and examples in this document are English; message text is not a stable English API contract.
- `EnglishText` requires at least one English letter and permits English letters, digits, whitespace, and the punctuation encoded in its validation expression. `ArabicText` requires at least one Arabic letter and permits Arabic letters/marks, digits, whitespace, and the encoded punctuation.
- Fields described as nullable may be omitted where their other rules permit it, or sent as `null`. This is distinct from a required field.
- Unless a request table says otherwise, no application-level default is applied to an omitted request field.

### Serialized User object

The raw User model appears in registration/login/current-user responses and in the admin order responses that load `user`. It excludes `password` and `remember_token`.

| Field | JSON type | Nullable | Notes |
|---|---|---:|---|
| `id` | integer | No | User ID. |
| `name`, `username`, `phone` | string | No | User profile identifiers. |
| `role` | string | No | `user` or `admin`. |
| `address` | string | Yes | Saved delivery address. |
| `language` | string | No | Database values are `ar` or `en`; default is `en`. |
| `phone_verified_at` | date-time string | Yes | Phone verification timestamp. |
| `created_at`, `updated_at` | date-time string | Yes at schema level | Normally set by Eloquent on create/update. |

## Authentication

All success examples show the current response shape. Auth controller success-message values are Arabic in the running implementation; the English text in those examples is a description, not a literal API message.

### 1. Register

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `POST` | `/api/register` | Create a borrower account and issue a Sanctum token. | `201 Created` |

**Access Permissions**

- Access: Public / guest; no role or existing token is required.
- Middleware / policy: API middleware only. The registration request authorizes itself.
- Ownership: Not applicable.

**Request Headers**

`Content-Type: application/json`; `Accept: application/json` is recommended. No authorization header.

**URL / Query Parameters**

None.

**Request Body**

| Field | Type | Required | Validation and purpose |
|---|---|---:|---|
| `name` | string | Yes | Maximum 255 characters; must satisfy `EnglishText`. Display name. |
| `username` | string | Yes | 3–30 characters; lowercase letters, digits, and `_` only; must be unique in `users`. |
| `phone` | string | Yes | Exactly 10 digits; must be unique in `users`. |
| `password` | string | Yes | At least 8 characters and must match `password_confirmation`. No additional password complexity rule is implemented. |
| `password_confirmation` | string | Yes in practice | Required for the `confirmed` rule to pass and must exactly match `password`. There is no separate explicit rule for this field. |

**JSON Request Example**

```json
{
  "name": "Jane Smith",
  "username": "jane_smith",
  "phone": "0991234567",
  "password": "SecurePass123",
  "password_confirmation": "SecurePass123"
}
```

**Successful Response**

HTTP `201`. `user` is the serialized User model, excluding `password` and `remember_token`. Registration assigns role `user`, creates a wallet with balance `0`, and leaves address and phone verification unset unless database behavior changes.

```json
{
  "message": "Account created successfully.",
  "user": {
    "id": 7,
    "name": "Jane Smith",
    "username": "jane_smith",
    "phone": "0991234567",
    "role": "user",
    "address": null,
    "language": "en",
    "phone_verified_at": null,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  },
  "token": "7|replace-with-issued-token",
  "token_type": "Bearer"
}
```

`message`, token, ID, and timestamps are dynamic. The actual success message is Arabic.

**Error Responses**

| Status | When |
|---|---|
| `422` | Missing/invalid fields, duplicate username or phone, or password confirmation mismatch. Standard validation JSON; field messages may be Arabic. |

**Business Logic / Notes**

- The password is hashed before persistence; it is never included in the serialized user.
- The new account is always a regular `user`; this endpoint cannot register an administrator.
- A new non-admin user gets a wallet with a zero balance, which is not included in this response.

### 2. User login

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `POST` | `/api/login` | Authenticate a non-admin account by username or phone and issue a token. | `200 OK` |

**Access Permissions**

- Access: Public / guest; no existing token is required.
- Middleware / policy: API middleware only; the login Form Request authorizes the request.
- Ownership: Not applicable.

**Request Headers**

`Content-Type: application/json`; `Accept: application/json` is recommended. No authorization header.

**URL / Query Parameters**

None.

**Request Body**

| Field | Type | Required | Validation and purpose |
|---|---|---:|---|
| `login` | string | Yes | Username or phone value. No format or length rule is applied. |
| `password` | string | Yes | Password to verify. |

**JSON Request Example**

```json
{
  "login": "jane_smith",
  "password": "SecurePass123"
}
```

Use the phone instead of the username in `login` when appropriate.

**Successful Response**

HTTP `200`. The `user` object has the same serialized fields as in [Register](#1-register); its `role` is `user`.

```json
{
  "message": "Login successful.",
  "user": {
    "id": 7,
    "name": "Jane Smith",
    "username": "jane_smith",
    "phone": "0991234567",
    "role": "user",
    "address": null,
    "language": "en",
    "phone_verified_at": null,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  },
  "token": "7|replace-with-issued-token",
  "token_type": "Bearer"
}
```

The actual success message is Arabic.

**Error Responses**

| Status | When |
|---|---|
| `422` | Missing required input or credentials do not match a non-admin user. Invalid credentials are reported under the `phone` error key, even though the submitted field is `login`. |

**Business Logic / Notes**

- A matching admin account is deliberately rejected by this route; use [Admin login](#3-admin-login).
- Before issuing a new token, the service deletes all existing tokens for the account. Previously issued tokens therefore stop working.

### 3. Admin login

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `POST` | `/api/admin` | Authenticate an admin account by username or phone and issue a token. | `200 OK` |

**Access Permissions**

- Access: Public / guest; no existing token is required.
- Middleware / policy: API middleware only; the login Form Request authorizes the request. The service requires the account role to be `admin`.
- Ownership: Not applicable.

**Request Headers**

`Content-Type: application/json`; `Accept: application/json` is recommended. No authorization header.

**URL / Query Parameters**

None.

**Request Body**

The fields and validation are identical to [User login](#2-user-login).

**JSON Request Example**

```json
{
  "login": "library_admin",
  "password": "AdminPass123"
}
```

**Successful Response**

HTTP `200`. The `user` object has the User fields described for [Register](#1-register), with `role` equal to `admin`; the response also includes the issued token and `token_type: "Bearer"`.

```json
{
  "message": "Login successful.",
  "user": {
    "id": 2,
    "name": "Library Admin",
    "username": "library_admin",
    "phone": "0997654321",
    "role": "admin",
    "address": null,
    "language": "en",
    "phone_verified_at": "2026-12-06T00:00:00.000000Z",
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  },
  "token": "2|replace-with-issued-token",
  "token_type": "Bearer"
}
```

The actual success message is Arabic.

**Error Responses**

| Status | When |
|---|---|
| `422` | Missing required input, invalid credentials, or the account is not an admin. Invalid credentials are reported under the `login` error key. |

**Business Logic / Notes**

As with user login, all existing personal access tokens for the account are deleted before the new token is created.

### 4. Logout

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `POST` | `/api/logout` | Revoke the personal access token used for this request. | `200 OK` |

**Access Permissions**

- Access: Authenticated user or admin.
- Middleware / policy: `auth:sanctum`.
- Ownership: The current token is revoked; no resource ownership check.

**Request Headers**

`Accept: application/json` and `Authorization: Bearer <token>`. No request body or `Content-Type` is required.

**URL / Query Parameters**

None.

**Request Body**

None.

**Successful Response**

HTTP `200`.

```json
{
  "message": "Logged out successfully."
}
```

The actual message is Arabic.

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing, invalid, or revoked token. |

**Business Logic / Notes**

Only the current access token is deleted. Other tokens are not revoked by logout (although a later login deletes all tokens).

### 5. Current user

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `GET` | `/api/me` | Return the authenticated User model. | `200 OK` |

**Access Permissions**

- Access: Authenticated user or admin.
- Middleware / policy: `auth:sanctum`.
- Ownership: Returns only the authenticated principal.

**Request Headers**

`Accept: application/json` and `Authorization: Bearer <token>`.

**URL / Query Parameters**

None.

**Request Body**

None.

**Successful Response**

HTTP `200`. The user fields and nullability match the `user` object in [Register](#1-register). The model hides `password` and `remember_token`.

```json
{
  "user": {
    "id": 7,
    "name": "Jane Smith",
    "username": "jane_smith",
    "phone": "0991234567",
    "role": "user",
    "address": null,
    "language": "en",
    "phone_verified_at": null,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  }
}
```

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing, invalid, or revoked token. |

**Business Logic / Notes**

This is the raw serialized User model under a `user` key. The wallet and orders are not loaded or returned.

## Books

### 1. List books

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `GET` | `/api/books` | Return a page of books using the compact book collection resource. | `200 OK` |

**Access Permissions**

- Access: Public.
- Middleware / policy: No authentication middleware or policy.
- Ownership: Not applicable.

**Request Headers**

`Accept: application/json`. No token.

**URL / Query Parameters**

| Parameter | Type | Required | Behavior |
|---|---|---:|---|
| `page` | integer-like query value | No | Laravel paginator page number. Page size is fixed at 10; there are no implemented search, sort, filter, or `per_page` parameters. No explicit Form Request validation is applied. |

**Request Body**

None.

**Successful Response**

HTTP `200`. This is a paginated Resource Collection: the top-level keys are `data`, `links`, and `meta`. Each `data` item contains only the fields listed below; it does not include descriptions, copy counts, or timestamps.

| Field | Type | Nullable | Meaning |
|---|---|---:|---|
| `id` | integer | No | Book ID. |
| `title_ar` | string | No | Arabic title. |
| `title_en` | string | No | English title. |
| `author` | string | No | Author. |
| `rent_price` | decimal value | No | Per-item rent price. Database decimal serialization is not explicitly cast and can vary by database driver. |
| `image_url` | string | Yes | Public-disk URL generated from the stored image path; `null` when the book has no image. |

Pagination includes `links.first`, `links.last`, `links.prev`, `links.next`, and `meta` with `current_page`, `from`, `last_page`, `links`, `path`, `per_page`, `to`, and `total`.

```json
{
  "data": [
    {
      "id": 1,
      "title_ar": "كتاب تجريبي",
      "title_en": "A Sample Book",
      "author": "Alex Author",
      "rent_price": 12.5,
      "image_url": "http://localhost/storage/books/sample.jpg"
    }
  ],
  "links": {
    "first": "http://localhost/api/books?page=1",
    "last": "http://localhost/api/books?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [
      {
        "url": null,
        "label": "&laquo; Previous",
        "page": null,
        "active": false
      },
      {
        "url": "http://localhost/api/books?page=1",
        "label": "1",
        "page": 1,
        "active": true
      },
      {
        "url": null,
        "label": "Next &raquo;",
        "page": null,
        "active": false
      }
    ],
    "path": "http://localhost/api/books",
    "per_page": 10,
    "to": 1,
    "total": 1
  }
}
```

URLs, counts, and values depend on the request and database.

**Error Responses**

No endpoint-specific validation or authorization error is implemented. An unexpected server error may return `500`.

**Business Logic / Notes**

The service calls `Book::paginate(10)` without applying filters or ordering. This response uses `BookCollectionResource`, not the more detailed `BookResource`.

### 2. Get a book

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `GET` | `/api/books/{book}` | Return one book using the detailed book resource. | `200 OK` |

**Access Permissions**

- Access: Public.
- Middleware / policy: No authentication middleware or policy.
- Ownership: Not applicable.

**Request Headers**

`Accept: application/json`. No token.

**URL / Query Parameters**

| Parameter | Type | Required | Behavior |
|---|---|---:|---|
| `book` | route model identifier | Yes | Resolves a `Book` by route-model binding. A missing book returns `404`. |

**Request Body**

None.

**Successful Response**

HTTP `200`. The resource is returned without a `data` wrapper.

| Field | Type | Nullable | Meaning |
|---|---|---:|---|
| `id` | integer | No | Book ID. |
| `title_en`, `title_ar` | string | No | English and Arabic titles. |
| `author` | string | No | Author. |
| `description_en`, `description_ar` | string | No | English and Arabic descriptions. |
| `total_copies`, `available_copies` | integer | No | Recorded total and currently available copies. |
| `rent_price` | decimal value | No | Rent price. Database decimal serialization is not explicitly cast. |
| `image_url` | string | Yes | Public-disk URL, or `null` if no image is stored. |
| `created_at`, `updated_at` | date-time string | Nullable at schema level | Model timestamps; normally set by Eloquent. |

```json
{
  "id": 1,
  "title_en": "A Sample Book",
  "title_ar": "كتاب تجريبي",
  "author": "Alex Author",
  "description_en": "A sample English description.",
  "description_ar": "هذا وصف تجريبي باللغة العربية.",
  "total_copies": 5,
  "rent_price": 12.5,
  "image_url": "http://localhost/storage/books/sample.jpg",
  "available_copies": 4,
  "created_at": "2026-12-06T00:00:00.000000Z",
  "updated_at": "2026-12-06T00:00:00.000000Z"
}
```

**Error Responses**

| Status | When |
|---|---|
| `404` | No book matches `{book}`. |

**Business Logic / Notes**

`image_url` is transformed by the resource; unlike order responses, it is not the raw stored path.

### 3. Create a book (admin)

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `POST` | `/api/admin/books` | Create a book. | `201 Created` |

**Access Permissions**

- Access: Admin only.
- Middleware / policy: `auth:sanctum`, then `EnsureUserIsAdmin`. No book policy.
- Ownership: Not applicable.

**Request Headers**

For JSON without an image: `Content-Type: application/json`, `Authorization: Bearer <admin-token>`, and (recommended) `Accept: application/json`.

For an image: use `multipart/form-data` with the same `Accept` and authorization headers. Let the client set the multipart `Content-Type` boundary.

**URL / Query Parameters**

None.

**Request Body**

| Field | Type | Required | Validation and purpose |
|---|---|---:|---|
| `title_en` | string | Yes | Maximum 255; `EnglishText`; unique among books. |
| `title_ar` | string | Yes | Maximum 255; `ArabicText`; unique among books. |
| `description_en` | string | Yes | Must satisfy `EnglishText`; no maximum length rule. |
| `description_ar` | string | Yes | Must satisfy `ArabicText`; no maximum length rule. |
| `author` | string | Yes | Maximum 255 characters. |
| `total_copies` | integer | Yes | Minimum 1. Initial available count is set to this value. |
| `rent_price` | number | Yes | Numeric and at least 0. |
| `image` | file | No; nullable | Must be an image with extension `jpeg`, `png`, `jpg`, or `webp`; maximum 2048 KB (2 MB). Stored on the public disk. |

**JSON Request Example**

Use this JSON form when no image is being uploaded:

```json
{
  "title_en": "A Sample Book",
  "title_ar": "كتاب تجريبي",
  "description_en": "A sample English description.",
  "description_ar": "هذا وصف تجريبي باللغة العربية.",
  "author": "Alex Author",
  "total_copies": 5,
  "rent_price": 12.5
}
```

For an image, send the same text and numeric fields as multipart form fields and include `image` as a file part. Do not send a JSON body for the upload.

**Successful Response**

HTTP `201`. The response contains an English message and the detailed `BookResource` under `book`.

```json
{
  "message": "Book created successfully.",
  "book": {
    "id": 1,
    "title_en": "A Sample Book",
    "title_ar": "كتاب تجريبي",
    "author": "Alex Author",
    "description_en": "A sample English description.",
    "description_ar": "هذا وصف تجريبي باللغة العربية.",
    "total_copies": 5,
    "rent_price": 12.5,
    "image_url": null,
    "available_copies": 5,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  }
}
```

With an image, `image_url` is the public-disk URL rather than `null`.

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | Authenticated account is not an admin. |
| `422` | Form Request validation fails, including uniqueness, language, image, copy-count, or price rules. |

**Business Logic / Notes**

The service sets `available_copies` equal to `total_copies`. The request does not accept a separate available-copy value.

### 4. Update a book (admin)

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `PUT` | `/api/admin/books/{book}` | Update book fields and change copy counts. | `200 OK` |

**Access Permissions**

- Access: Admin only.
- Middleware / policy: `auth:sanctum`, then `EnsureUserIsAdmin`. No book policy.
- Ownership: Any existing book can be updated by an admin.

**Request Headers**

For a request without a new image, send `Content-Type: application/json`, `Authorization: Bearer <admin-token>`, and (recommended) `Accept: application/json`.

For an image, use `multipart/form-data` with the same `Accept` and authorization headers; let the client set the boundary. The route method is `PUT`. If the client/runtime cannot transmit multipart files with `PUT`, method-override behavior is not confirmed by the application implementation.

**URL / Query Parameters**

| Parameter | Type | Required | Behavior |
|---|---|---:|---|
| `book` | route model identifier | Yes | The existing book to update; a missing book returns `404`. |

**Request Body**

All non-image fields are required even though this is an update route.

| Field | Type | Required | Validation and purpose |
|---|---|---:|---|
| `title_en` | string | Yes | Maximum 255; `EnglishText`; unique except for this book. |
| `title_ar` | string | Yes | Maximum 255; `ArabicText`; unique except for this book. |
| `description_en` | string | Yes | Must satisfy `EnglishText`; no maximum length rule. |
| `description_ar` | string | Yes | Must satisfy `ArabicText`; no maximum length rule. |
| `author` | string | Yes | Maximum 255 characters. |
| `copies_change` | integer | Yes | Signed change applied to both total and available copies. No explicit minimum/maximum. Negative changes are rejected by business logic if they would make available copies negative. |
| `rent_price` | number | Yes | Numeric and at least 0. |
| `image` | file | No; nullable | Optional replacement image; image type `jpeg`, `png`, `jpg`, or `webp`, maximum 2048 KB. |

**JSON Request Example**

```json
{
  "title_en": "A Revised Sample Book",
  "title_ar": "كتاب تجريبي محدث",
  "description_en": "An updated English description.",
  "description_ar": "هذا وصف محدث باللغة العربية.",
  "author": "Alex Author",
  "copies_change": 2,
  "rent_price": 14
}
```

Omit `image` when using JSON. To replace the image, submit the listed fields as multipart form fields plus the `image` file part.

**Successful Response**

HTTP `200`, with the same resource fields as [Get a book](#2-get-a-book), nested under `book`.

```json
{
  "message": "Book edited successfully.",
  "book": {
    "id": 1,
    "title_en": "A Revised Sample Book",
    "title_ar": "كتاب تجريبي محدث",
    "author": "Alex Author",
    "description_en": "An updated English description.",
    "description_ar": "هذا وصف محدث باللغة العربية.",
    "total_copies": 7,
    "rent_price": 14,
    "image_url": null,
    "available_copies": 6,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  }
}
```

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | Authenticated account is not an admin. |
| `404` | Book does not exist. |
| `409` | A negative `copies_change` would reduce available copies below zero. |
| `422` | A required field fails validation, including a duplicate title, invalid image, or invalid text. |

**Business Logic / Notes**

- The signed `copies_change` is added to both `total_copies` and `available_copies`. It preserves the number of copies currently borrowed by preventing the available count from becoming negative.
- If an image is supplied, the new image is stored and the previous stored file is deleted when present.
- The response is refreshed from the database after the update.

### 5. Delete a book (admin)

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `DELETE` | `/api/admin/books/{book}` | Set a book's copy counts to zero when it is not currently borrowed. | `204 No Content` |

**Access Permissions**

- Access: Admin only.
- Middleware / policy: `auth:sanctum`, then `EnsureUserIsAdmin`. No book policy.
- Ownership: Any existing book can be targeted by an admin.

**Request Headers**

`Accept: application/json` and `Authorization: Bearer <admin-token>`.

**URL / Query Parameters**

| Parameter | Type | Required | Behavior |
|---|---|---:|---|
| `book` | route model identifier | Yes | Book to process; a missing book returns `404`. |

**Request Body**

None.

**Successful Response**

HTTP `204`. The HTTP response body is empty. The controller constructs a JSON message, but an HTTP 204 response has no content.

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | Authenticated account is not an admin. |
| `404` | Book does not exist. |
| `409` | The book has borrowed copies (`available_copies < total_copies`). |

**Business Logic / Notes**

The service does not delete the database row or its image. If no copies are borrowed, it subtracts all total copies from both copy counters, leaving the book in the database with zero copies. It remains visible in the public book listing.

## Borrowing orders

Order status enum values are `preparing`, `sent`, `received`, `returned`, and `canceled`. Order creation sets `preparing`. No exposed route in this API changes an existing order's status.

### 1. Create an order

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `POST` | `/api/orders` | Create a borrow order for the authenticated borrower. | `201 Created` |

**Access Permissions**

- Access: Authenticated `user` role only.
- Middleware / policy: `auth:sanctum`, then `EnsureUserIsBorrower`. The Form Request authorizes the request; there is no separate order policy on creation.
- Ownership: The order is created for the authenticated user; the request cannot select another `user_id`.

**Request Headers**

`Accept: application/json`, `Content-Type: application/json`, and `Authorization: Bearer <user-token>`.

**URL / Query Parameters**

None.

**Request Body**

| Field | Type | Required | Validation and purpose |
|---|---|---:|---|
| `items` | array | Yes | Must contain at least one item. |
| `items[*]` | object | Yes, for each entry | Only `book_id` and `quantity` are allowed in each item object. |
| `items[*].book_id` | integer | Yes | Must identify an existing book; must be distinct across the submitted items. |
| `items[*].quantity` | integer | Yes | Minimum 1. Business logic also requires enough available copies. |
| `borrow_days` | integer | Yes | Between 1 and 30 inclusive. |
| `address_type` | string | Yes | Exactly `saved` or `custom`. |
| `delivery_address` | string or null | Required for `custom`;
 otherwise optional | For custom addresses, maximum 255 characters. The service requires a non-empty saved address when `address_type` is `saved`. |
| `save_address` | boolean | Required for `custom`;
 otherwise optional | For custom addresses, controls whether the address is copied to the user's profile. No default is applied. |

**JSON Request Examples**

Use a saved profile address:

```json
{
  "items": [
    {
      "book_id": 1,
      "quantity": 2
    },
    {
      "book_id": 3,
      "quantity": 1
    }
  ],
  "borrow_days": 14,
  "address_type": "saved"
}
```

Use a custom address and do not save it:

```json
{
  "items": [
    {
      "book_id": 1,
      "quantity": 2
    },
    {
      "book_id": 3,
      "quantity": 1
    }
  ],
  "borrow_days": 14,
  "address_type": "custom",
  "delivery_address": "Damascus, Syria",
  "save_address": false
}
```

To save a custom address to the user's profile, send the same custom-address body with `"save_address": true`. Replace the example book IDs with existing books that have enough available copies.

**Successful Response**

HTTP `201`. Laravel's JsonResource response uses a `data` wrapper. `OrderResource` returns only `id`, `status`, and `total_price`; it does not return the order items, address, duration, or due date.

| Field | Type | Nullable | Meaning |
|---|---|---:|---|
| `data.id` | integer | No | Created order ID. |
| `data.status` | string | No | Initially `preparing`. |
| `data.total_price` | decimal value | No | Sum of each book's `rent_price × quantity`; database decimal serialization is not explicitly cast. |

```json
{
  "data": {
    "id": 21,
    "status": "preparing",
    "total_price": 27.5
  }
}
```

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | Authenticated account is not a borrower (`user`) role. |
| `422` | Invalid request fields; saved address is empty; requested copies are unavailable; or wallet is missing/has insufficient balance. |


Business failures use Laravel validation JSON (`message` plus `errors`). The corresponding error keys are `address_type`, `items`, or `wallet`.

**Business Logic / Notes**

- The order and its line items are created inside a database transaction. A thrown validation exception rolls back database changes.
- For `address_type: "saved"`, the current user's `address` is used. If it is empty, the order is rejected.
- For `address_type: "custom"`, the submitted address is stored on the order. The user's profile address is updated only when `save_address` is `true`.
- Each line item stores the book ID, quantity, and the book's current rent price as `item_price`. `total_price` is the sum of `item_price × quantity`; `borrow_days` is not multiplied into the price.
- The service checks available copies and wallet balance but does not decrement available copies or deduct the wallet balance.
- New borrower accounts receive a zero-balance wallet. No wallet-funding route is implemented, so an account needs its balance credited outside this API before it can create an order.
- `due_date` is explicitly stored as `null`; no due-date calculation is implemented.
- `approved_at` and `returned_at` are not set at creation.

### 2. List my orders

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `GET` | `/api/my-orders` | Return the authenticated borrower's orders, newest first. | `200 OK` |

**Access Permissions**

- Access: Authenticated `user` role only.
- Middleware / policy: `auth:sanctum`, then `EnsureUserIsBorrower`.
- Ownership: Implicitly scoped to the current user through `$user->orders()`.

**Request Headers**

`Accept: application/json` and `Authorization: Bearer <user-token>`.

**URL / Query Parameters**

Optional `page` query parameter; page size is fixed at 10. There are no filters or sort parameters.

**Request Body**

None.

**Successful Response**

HTTP `200`. This is a raw Laravel paginator, not an API Resource. Its top-level keys are `current_page`, `data`, `first_page_url`, `from`, `last_page`, `last_page_url`, `links`, `next_page_url`, `path`, `per_page`, `prev_page_url`, `to`, and `total`. `per_page` is 10. Each `data` entry is a raw Order model with `order_items`; each item includes its raw `book` model. A `user` relation is not loaded on this endpoint.

See [Raw order and nested model shape](#raw-order-and-nested-model-shape) for every field in each order, item, and book.

```json
{
  "current_page": 1,
  "data": [
    {
      "id": 21,
      "user_id": 7,
      "status": "preparing",
      "total_price": "27.50",
      "due_date": null,
      "borrow_days": 14,
      "approved_at": null,
      "returned_at": null,
      "delivery_address": "Damascus, Syria",
      "created_at": "2026-12-06T00:00:00.000000Z",
      "updated_at": "2026-12-06T00:00:00.000000Z",
      "order_items": [
        {
          "id": 31,
          "order_id": 21,
          "book_id": 1,
          "quantity": 2,
          "item_price": "12.50",
          "created_at": "2026-12-06T00:00:00.000000Z",
          "updated_at": "2026-12-06T00:00:00.000000Z",
          "book": {
            "id": 1,
            "title_en": "A Sample Book",
            "title_ar": "كتاب تجريبي",
            "author": "Alex Author",
            "description_en": "A sample English description.",
            "description_ar": "هذا وصف تجريبي باللغة العربية.",
            "image_url": "books/sample.jpg",
            "total_copies": 5,
            "available_copies": 4,
            "rent_price": "12.50",
            "created_at": "2026-12-06T00:00:00.000000Z",
            "updated_at": "2026-12-06T00:00:00.000000Z"
          }
        }
      ]
    }
  ],
  "first_page_url": "http://localhost/api/my-orders?page=1",
  "from": 1,
  "last_page": 1,
  "last_page_url": "http://localhost/api/my-orders?page=1",
  "links": [
    {
      "url": null,
      "label": "&laquo; Previous",
      "page": null,
      "active": false
    },
    {
      "url": "http://localhost/api/my-orders?page=1",
      "label": "1",
      "page": 1,
      "active": true
    },
    {
      "url": null,
      "label": "Next &raquo;",
      "page": null,
      "active": false
    }
  ],
  "next_page_url": null,
  "path": "http://localhost/api/my-orders",
  "per_page": 10,
  "prev_page_url": null,
  "to": 1,
  "total": 1
}
```

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | Authenticated account is not a borrower role. |

**Business Logic / Notes**

Orders are scoped to the authenticated user and sorted newest first. `book.image_url` is the raw stored path here, not the public URL produced by `BookResource`.

### 3. List orders for a user

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `GET` | `/api/users/{user}/orders` | Return a user's orders, newest first. | `200 OK` |

**Access Permissions**

- Access: Authenticated `user` role only.
- Middleware / policy: `auth:sanctum`, `EnsureUserIsBorrower`, and `UserPolicy::viewUserOrders`.
- Ownership: The policy permits an admin or the target user, but the route's borrower middleware blocks admins. In practice, the authenticated borrower must be the same user as `{user}`.

**Request Headers**

`Accept: application/json` and `Authorization: Bearer <user-token>`.

**URL / Query Parameters**

| Parameter | Type | Required | Behavior |
|---|---|---:|---|
| `user` | route model identifier | Yes | User whose orders are requested. |
| `page` | integer-like query value | No | Laravel paginator page; fixed page size 10. |

**Request Body**

None.

**Successful Response**

HTTP `200`. Raw Laravel paginator with the same keys and order/item/book fields as [List my orders](#2-list-my-orders). No `user` relation is loaded.

```json
{
  "current_page": 1,
  "data": [
    {
      "id": 21,
      "user_id": 7,
      "status": "preparing",
      "total_price": "27.50",
      "due_date": null,
      "borrow_days": 14,
      "approved_at": null,
      "returned_at": null,
      "delivery_address": "Damascus, Syria",
      "created_at": "2026-12-06T00:00:00.000000Z",
      "updated_at": "2026-12-06T00:00:00.000000Z",
      "order_items": [
        {
          "id": 31,
          "order_id": 21,
          "book_id": 1,
          "quantity": 2,
          "item_price": "12.50",
          "created_at": "2026-12-06T00:00:00.000000Z",
          "updated_at": "2026-12-06T00:00:00.000000Z",
          "book": {
            "id": 1,
            "title_en": "A Sample Book",
            "title_ar": "كتاب تجريبي",
            "author": "Alex Author",
            "description_en": "A sample English description.",
            "description_ar": "هذا وصف تجريبي باللغة العربية.",
            "image_url": "books/sample.jpg",
            "total_copies": 5,
            "available_copies": 4,
            "rent_price": "12.50",
            "created_at": "2026-12-06T00:00:00.000000Z",
            "updated_at": "2026-12-06T00:00:00.000000Z"
          }
        }
      ]
    }
  ],
  "first_page_url": "http://localhost/api/users/7/orders?page=1",
  "from": 1,
  "last_page": 1,
  "last_page_url": "http://localhost/api/users/7/orders?page=1",
  "links": [
    {
      "url": null,
      "label": "&laquo; Previous",
      "page": null,
      "active": false
    },
    {
      "url": "http://localhost/api/users/7/orders?page=1",
      "label": "1",
      "page": 1,
      "active": true
    },
    {
      "url": null,
      "label": "Next &raquo;",
      "page": null,
      "active": false
    }
  ],
  "next_page_url": null,
  "path": "http://localhost/api/users/7/orders",
  "per_page": 10,
  "prev_page_url": null,
  "to": 1,
  "total": 1
}
```

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | The authenticated user is not a borrower, or the policy rejects access to the target user's orders. |
| `404` | `{user}` does not resolve to a user. |

**Business Logic / Notes**

The controller queries only the target user's orders. The policy's admin allowance does not make this URL available to admins because `EnsureUserIsBorrower` runs first. Admins have a separate route at `/api/admin/users/{user}/orders`.

### 4. Get an order

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `GET` | `/api/orders/{order}` | Return one order and its items/books to the owning borrower. | `200 OK` |

**Access Permissions**

- Access: Authenticated `user` role only.
- Middleware / policy: `auth:sanctum`, `EnsureUserIsBorrower`, and `OrderPolicy::view`.
- Ownership: The policy permits the order owner or an admin; route middleware restricts this URL to borrower role, so a borrower must own the order.

**Request Headers**

`Accept: application/json` and `Authorization: Bearer <user-token>`.

**URL / Query Parameters**

| Parameter | Type | Required | Behavior |
|---|---|---:|---|
| `order` | route model identifier | Yes | Order to retrieve. |

**Request Body**

None.

**Successful Response**

HTTP `200`. The raw Order model is returned, without a `data` wrapper. It includes `order_items` and each item's raw `book`; it does not load a `user` relation. The order/item/book fields match the objects in [List my orders](#2-list-my-orders).

```json
{
  "id": 21,
  "user_id": 7,
  "status": "preparing",
  "total_price": "27.50",
  "due_date": null,
  "borrow_days": 14,
  "approved_at": null,
  "returned_at": null,
  "delivery_address": "Damascus, Syria",
  "created_at": "2026-12-06T00:00:00.000000Z",
  "updated_at": "2026-12-06T00:00:00.000000Z",
  "order_items": [
    {
      "id": 31,
      "order_id": 21,
      "book_id": 1,
      "quantity": 2,
      "item_price": "12.50",
      "created_at": "2026-12-06T00:00:00.000000Z",
      "updated_at": "2026-12-06T00:00:00.000000Z",
      "book": {
        "id": 1,
        "title_en": "A Sample Book",
        "title_ar": "كتاب تجريبي",
        "author": "Alex Author",
        "description_en": "A sample English description.",
        "description_ar": "هذا وصف تجريبي باللغة العربية.",
        "image_url": "books/sample.jpg",
        "total_copies": 5,
        "available_copies": 4,
        "rent_price": "12.50",
        "created_at": "2026-12-06T00:00:00.000000Z",
        "updated_at": "2026-12-06T00:00:00.000000Z"
      }
    }
  ]
}
```

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | Not a borrower role or not authorized for this order. |
| `404` | Order does not exist. |

**Business Logic / Notes**

The policy permits admins, but this non-admin-prefixed route's borrower middleware prevents admin access. Admins use `/api/admin/orders/{order}`.

### 5. List all orders (admin)

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `GET` | `/api/admin/orders` | Return all orders, newest first, with users and book details. | `200 OK` |

**Access Permissions**

- Access: Admin only.
- Middleware / policy: `auth:sanctum`, then `EnsureUserIsAdmin`. No policy is applied.
- Ownership: No ownership restriction; the endpoint returns the global order collection.

**Request Headers**

`Accept: application/json` and `Authorization: Bearer <admin-token>`.

**URL / Query Parameters**

Optional `page` query parameter; fixed page size is 10. No filters or sort parameters are implemented.

**Request Body**

None.

**Successful Response**

HTTP `200`. Raw Laravel paginator using the paginator keys shown in [List my orders](#2-list-my-orders). Each Order additionally includes `user` as well as `order_items` and each item's raw `book`. User fields match [Raw order and nested model shape](#raw-order-and-nested-model-shape).

```json
{
  "current_page": 1,
  "data": [
    {
      "id": 21,
      "user_id": 7,
      "status": "preparing",
      "total_price": "27.50",
      "due_date": null,
      "borrow_days": 14,
      "approved_at": null,
      "returned_at": null,
      "delivery_address": "Damascus, Syria",
      "created_at": "2026-12-06T00:00:00.000000Z",
      "updated_at": "2026-12-06T00:00:00.000000Z",
      "user": {
        "id": 7,
        "name": "Jane Smith",
        "username": "jane_smith",
        "phone": "0991234567",
        "role": "user",
        "address": "Damascus, Syria",
        "language": "en",
        "phone_verified_at": null,
        "created_at": "2026-12-06T00:00:00.000000Z",
        "updated_at": "2026-12-06T00:00:00.000000Z"
      },
      "order_items": [
        {
          "id": 31,
          "order_id": 21,
          "book_id": 1,
          "quantity": 2,
          "item_price": "12.50",
          "created_at": "2026-12-06T00:00:00.000000Z",
          "updated_at": "2026-12-06T00:00:00.000000Z",
          "book": {
            "id": 1,
            "title_en": "A Sample Book",
            "title_ar": "كتاب تجريبي",
            "author": "Alex Author",
            "description_en": "A sample English description.",
            "description_ar": "هذا وصف تجريبي باللغة العربية.",
            "image_url": "books/sample.jpg",
            "total_copies": 5,
            "available_copies": 4,
            "rent_price": "12.50",
            "created_at": "2026-12-06T00:00:00.000000Z",
            "updated_at": "2026-12-06T00:00:00.000000Z"
          }
        }
      ]
    }
  ],
  "first_page_url": "http://localhost/api/admin/orders?page=1",
  "from": 1,
  "last_page": 1,
  "last_page_url": "http://localhost/api/admin/orders?page=1",
  "links": [
    {
      "url": null,
      "label": "&laquo; Previous",
      "page": null,
      "active": false
    },
    {
      "url": "http://localhost/api/admin/orders?page=1",
      "label": "1",
      "page": 1,
      "active": true
    },
    {
      "url": null,
      "label": "Next &raquo;",
      "page": null,
      "active": false
    }
  ],
  "next_page_url": null,
  "path": "http://localhost/api/admin/orders",
  "per_page": 10,
  "prev_page_url": null,
  "to": 1,
  "total": 1
}
```

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | Authenticated account is not an admin. |

**Business Logic / Notes**

Results are sorted newest first; no additional filtering or state change occurs.

### 6. List a user's orders (admin)

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `GET` | `/api/admin/users/{user}/orders` | Return orders for a selected user. | `200 OK` |

**Access Permissions**

- Access: Admin only.
- Middleware / policy: `auth:sanctum`, `EnsureUserIsAdmin`, and `UserPolicy::viewUserOrders`.
- Ownership: The policy permits the target user or an admin, but admin middleware means this route is effectively admin-only and admins may select any user.

**Request Headers**

`Accept: application/json` and `Authorization: Bearer <admin-token>`.

**URL / Query Parameters**

| Parameter | Type | Required | Behavior |
|---|---|---:|---|
| `user` | route model identifier | Yes | User whose orders are requested. |
| `page` | integer-like query value | No | Laravel paginator page; fixed page size 10. |

**Request Body**

None.

**Successful Response**

HTTP `200`. Raw Laravel paginator with the same fields and pagination keys as [List my orders](#2-list-my-orders). Each order includes `order_items` and each item's raw `book`; the target `user` is not included as a relation.

```json
{
  "current_page": 1,
  "data": [
    {
      "id": 21,
      "user_id": 7,
      "status": "preparing",
      "total_price": "27.50",
      "due_date": null,
      "borrow_days": 14,
      "approved_at": null,
      "returned_at": null,
      "delivery_address": "Damascus, Syria",
      "created_at": "2026-12-06T00:00:00.000000Z",
      "updated_at": "2026-12-06T00:00:00.000000Z",
      "order_items": [
        {
          "id": 31,
          "order_id": 21,
          "book_id": 1,
          "quantity": 2,
          "item_price": "12.50",
          "created_at": "2026-12-06T00:00:00.000000Z",
          "updated_at": "2026-12-06T00:00:00.000000Z",
          "book": {
            "id": 1,
            "title_en": "A Sample Book",
            "title_ar": "كتاب تجريبي",
            "author": "Alex Author",
            "description_en": "A sample English description.",
            "description_ar": "هذا وصف تجريبي باللغة العربية.",
            "image_url": "books/sample.jpg",
            "total_copies": 5,
            "available_copies": 4,
            "rent_price": "12.50",
            "created_at": "2026-12-06T00:00:00.000000Z",
            "updated_at": "2026-12-06T00:00:00.000000Z"
          }
        }
      ]
    }
  ],
  "first_page_url": "http://localhost/api/admin/users/7/orders?page=1",
  "from": 1,
  "last_page": 1,
  "last_page_url": "http://localhost/api/admin/users/7/orders?page=1",
  "links": [
    {
      "url": null,
      "label": "&laquo; Previous",
      "page": null,
      "active": false
    },
    {
      "url": "http://localhost/api/admin/users/7/orders?page=1",
      "label": "1",
      "page": 1,
      "active": true
    },
    {
      "url": null,
      "label": "Next &raquo;",
      "page": null,
      "active": false
    }
  ],
  "next_page_url": null,
  "path": "http://localhost/api/admin/users/7/orders",
  "per_page": 10,
  "prev_page_url": null,
  "to": 1,
  "total": 1
}
```

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | Authenticated account is not an admin or the policy denies access. |
| `404` | `{user}` does not resolve to a user. |

**Business Logic / Notes**

Results are restricted to the selected user's orders and sorted newest first.

### 7. Get any order (admin)

**Endpoint Overview**

| Method | Path | Purpose | Success |
|---|---|---|---|
| `GET` | `/api/admin/orders/{order}` | Return one order, its user, items, and books. | `200 OK` |

**Access Permissions**

- Access: Admin only.
- Middleware / policy: `auth:sanctum`, `EnsureUserIsAdmin`, and `OrderPolicy::view`.
- Ownership: The policy permits the order owner or an admin, but this route requires admin role; an admin can view any order.

**Request Headers**

`Accept: application/json` and `Authorization: Bearer <admin-token>`.

**URL / Query Parameters**

| Parameter | Type | Required | Behavior |
|---|---|---:|---|
| `order` | route model identifier | Yes | Order to retrieve. |

**Request Body**

None.

**Successful Response**

HTTP `200`. The raw Order model is returned without a `data` wrapper. It includes a `user` relation and `order_items` with nested raw `book` models. See the complete object fields in [List all orders (admin)](#5-list-all-orders-admin).

```json
{
  "id": 21,
  "user_id": 7,
  "status": "preparing",
  "total_price": "27.50",
  "due_date": null,
  "borrow_days": 14,
  "approved_at": null,
  "returned_at": null,
  "delivery_address": "Damascus, Syria",
  "created_at": "2026-12-06T00:00:00.000000Z",
  "updated_at": "2026-12-06T00:00:00.000000Z",
  "user": {
    "id": 7,
    "name": "Jane Smith",
    "username": "jane_smith",
    "phone": "0991234567",
    "role": "user",
    "address": "Damascus, Syria",
    "language": "en",
    "phone_verified_at": null,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  },
  "order_items": [
    {
      "id": 31,
      "order_id": 21,
      "book_id": 1,
      "quantity": 2,
      "item_price": "12.50",
      "created_at": "2026-12-06T00:00:00.000000Z",
      "updated_at": "2026-12-06T00:00:00.000000Z",
      "book": {
        "id": 1,
        "title_en": "A Sample Book",
        "title_ar": "كتاب تجريبي",
        "author": "Alex Author",
        "description_en": "A sample English description.",
        "description_ar": "هذا وصف تجريبي باللغة العربية.",
        "image_url": "books/sample.jpg",
        "total_copies": 5,
        "available_copies": 4,
        "rent_price": "12.50",
        "created_at": "2026-12-06T00:00:00.000000Z",
        "updated_at": "2026-12-06T00:00:00.000000Z"
      }
    }
  ]
}
```

**Error Responses**

| Status | When |
|---|---|
| `401` | Missing or invalid token. |
| `403` | Authenticated account is not an admin or the policy denies access. |
| `404` | Order does not exist. |

**Business Logic / Notes**

The controller eager-loads `user` and `orderItems.book`; it does not change order state.

### Raw order and nested model shape

The order listing and detail endpoints above return Eloquent models rather than resources. Their JSON fields are:

- **Order:** `id` and `user_id` (integers), `status` (enum serialized as string), `total_price` (database decimal), `due_date` (nullable date string), `borrow_days` (integer), `approved_at` and `returned_at` (nullable date-time values), `delivery_address` (string), and nullable-at-schema-level `created_at` / `updated_at` date-time strings.
- **Order item:** `id`, `order_id`, `book_id`, and `quantity` (integers); `item_price` (database decimal); and nullable-at-schema-level `created_at` / `updated_at` date-time strings. The relationship is serialized as `order_items`.
- **Nested raw book:** `id`, `total_copies`, and `available_copies` (integers); titles, author, descriptions, and `image_url` (strings, with `image_url` nullable in storage); `rent_price` (database decimal); and nullable-at-schema-level `created_at` / `updated_at` date-time strings. Here `image_url` is the stored path, not a generated public URL.
- **Loaded raw user (admin all-orders and admin order detail only):** fields and nullability match [Serialized User object](#serialized-user-object). `password` and `remember_token` are hidden.

The Order, OrderItem, and Book models do not explicitly cast their decimal columns. The examples represent common database output; the JSON primitive type for `DECIMAL(10,2)` can vary by configured database driver. Timestamp formatting also follows the database/model serialization behavior.

## Shared response and error formats

### Pagination metadata

All paginator endpoints use a page size of 10 and support the `page` query parameter. There is no implemented `per_page` parameter.

- Raw paginator responses (`/api/my-orders`, `/api/users/{user}/orders`, `/api/admin/orders`, and `/api/admin/users/{user}/orders`) include `current_page` and `last_page` (integers), `from` and `to` (integer or `null` for an empty page), `per_page` and `total` (integers), `path` (string), `first_page_url`, `last_page_url`, `next_page_url`, and `prev_page_url` (URL string or `null`), `data` (array), and `links` (array).
- Paginated resource responses (`/api/books`) include `data` (array), `links` with `first`/`last` URLs (strings) and `prev`/`next` URLs (strings or `null`), and `meta`. `meta` contains the same page/count values, `path`, and the framework page-link array. Each entry in a page-link array has `url` (string or `null`), `label` (string), `page` (integer or `null`), and `active` (boolean).

### Authentication and authorization errors

| Status | Typical JSON response | Meaning |
|---|---|---|
| `401` | `{"message":"Unauthenticated."}` | A Sanctum-protected route was called without a valid token. |
| `403` | `{"message":"Unauthorized. Admin access required."}` | Authenticated principal failed admin middleware. |
| `403` | `{"message":"Unauthorized. Borrower access required."}` | Authenticated principal failed borrower middleware. |
| `403` | `{"message":"This action is unauthorized."}` | A route policy rejected access. |

Middleware-generated role messages above are literal English strings. Laravel policy/authentication JSON is framework-generated.

### Validation and business errors

Validation errors return HTTP `422` and a JSON object with a `message` and `errors` map. For example, the shape is:

```json
{
  "message": "The given data was invalid.",
  "errors": {
    "field_name": [
      "Rule-specific validation message."
    ]
  }
}
```

The specific message text varies by rule and some configured messages are Arabic. Service-level order errors use the same validation-error mechanism. Book-copy conflicts are HTTP `409` with a `message` string. Missing route-bound models return `404`. Unexpected exceptions may return `500`; exact content depends on runtime/debug configuration.

## Implementation Issues

These are observed implementation behaviors or inconsistencies, not changes made by this documentation task:

1. **Order creation does not reserve copies or charge the wallet.** It checks available copies and wallet balance, but does not decrement either value. Concurrent requests can therefore pass the same checks, and later orders can reuse copies or balance.
2. **Order creation does not calculate the due date.** `due_date` is persisted as `null` even though `borrow_days` is stored. No endpoint changes order status or fills approval/return timestamps.
3. **Book deletion is not a database deletion.** It zeros total and available copy counts only, leaves the record and image in place, and the book remains visible in the public listing. The endpoint nevertheless reports a delete operation and declares `204`; its constructed JSON message is not present in the actual 204 response body.
4. **Order authorization differs by route.** The policy allows an owner or admin to view an order and allows admins in `viewUserOrders`, but `/api/orders/{order}` and `/api/users/{user}/orders` are additionally guarded by borrower-only middleware. Admins must use the `/api/admin/...` equivalents.
5. **Auth errors use an inconsistent validation key.** Invalid user-login credentials are reported under `phone`, while the submitted field is named `login`; admin-login errors use `login`.
6. **Decimal JSON primitive types are not pinned.** Prices are database `DECIMAL(10,2)` columns but the relevant models/resources do not cast them, so the exact JSON number-versus-string representation is database-driver-dependent.
7. **Book update is a full-field update, not a partial update.** `PUT /api/admin/books/{book}` requires all text, author, copy-change, and price fields; only image is nullable/optional.
8. **Image upload on the update route uses `PUT`.** The application does not document or implement an explicit method-override upload strategy; multipart file parsing for literal `PUT` depends on the client/runtime.
9. **Some validation messages are Arabic.** Auth and several Form Request/custom-rule messages are Arabic despite English field names and other English responses. Frontends should not assume all API messages are English.
10. **Unused imports refer to missing classes.** `StoreBookRequest` imports `App\Rules\TextInLanguage`, and `UserPolicy` imports `App\Models\BorrowingOrder`; neither class is present in the inspected application tree, and neither import is used by those files.