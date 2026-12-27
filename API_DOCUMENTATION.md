# Library App API Documentation

**Base URL:** `/api`

Example origin: `http://localhost`

This document describes every route currently registered in `BackEnd/routes/api.php`.

## Table of Contents

- [Global API Rules](#global-api-rules)
- [Authentication](#authentication)
  - [Register](#register)
  - [Login as a User](#login-as-a-user)
  - [Login as an Admin](#login-as-an-admin)
  - [Forgot Password](#forgot-password)// to send otp to the phone whoes write it  
  - [Resend Password Reset OTP](#resend-password-reset-otp)// when he in the forgot password 
  - [Reset Password](#reset-password)// send otp to verfy it with password 
  - [Verify Phone](#verify-phone)// for verfy on regster and login for phone number 
  - [Resend Registration OTP](#resend-registration-otp)// for resend otp on regster 
  - [Change Password](#change-password)// for when he loged in with token and with new password and new password 
  - [Logout](#logout)
  - [Get the Current User](#get-the-current-user)
- [Device Tokens](#device-tokens)
  - [Register a Device Token](#register-a-device-token)
- [Notifications](#notifications)
  - [List Notifications](#list-notifications)
  - [Get Unread Notification Count](#get-unread-notification-count)
  - [Mark a Notification as Read](#mark-a-notification-as-read)
  - [Mark All Notifications as Read](#mark-all-notifications-as-read)
- [Favorites](#favorites)
  - [List Favorite Books](#list-favorite-books)
  - [Add a Book to Favorites](#add-a-book-to-favorites)
  - [Remove a Book from Favorites](#remove-a-book-from-favorites)
- [Books](#books)
  - [List Books](#list-books)
  - [Get a Book](#get-a-book)
  - [Create a Book](#create-a-book)
  - [Update a Book](#update-a-book)
  - [Delete a Book](#delete-a-book)
- [Categories](#categories)
  - [List Categories](#list-categories)
  - [Search Categories](#search-categories)
  - [List Categories with Books](#list-categories-with-books)
  - [List Books in a Category](#list-books-in-a-category)
- [Orders](#orders)
  - [Create an Order](#create-an-order)
  - [List My Orders](#list-my-orders)
  - [List a User's Orders](#list-a-users-orders)
  - [Get an Order](#get-an-order)
  - [Cancel an Order](#cancel-an-order)
  - [List All Orders](#list-all-orders)
  - [Send an Order](#send-an-order)
  - [Mark an Order as Received](#mark-an-order-as-received)
  - [Return an Order](#return-an-order)
- [Users and Wallets](#users-and-wallets)
  - [List Users](#list-users)
  - [Get a User](#get-a-user)
  - [Add Funds to a User Wallet](#add-funds-to-a-user-wallet)
- [Dashboard](#dashboard)
  - [Get Dashboard Statistics](#get-dashboard-statistics)
- [Shared Response Formats](#shared-response-formats)
- [Implementation Issues](#implementation-issues)

## Global API Rules

- The complete path prefix is `/api`.
- Protected routes require `Authorization: Bearer <token>`.
- **Every route inside the `EnsurePhoneIsVerified` middleware group requires a verified phone for regular users.** This currently includes `/me`, books, categories, device tokens, notifications, order routes, all admin routes, and all borrower routes below except `/otp/verify` and `/phone/resend-otp`.
- The verified-phone requirement is in addition to `auth:sanctum` and any role or policy middleware.
- `/logout` requires authentication but is not inside the verified-phone middleware group.
- `/otp/verify` and `/phone/resend-otp` are accessible to authenticated, unverified regular users.
- Admin accounts bypass phone verification.
- Public authentication, forgot-password, and OTP resend routes are throttled at 5 requests per minute.
- OTP codes expire after 5 minutes and support at most 5 verification attempts.
- Recommended request headers:
  - `Accept: application/json`
  - `Content-Type: application/json` for JSON requests.
- File uploads use `multipart/form-data`; let the HTTP client generate the multipart boundary.
- Sanctum user tokens are issued with the name `library-app`.
- Login and admin-login delete all existing tokens and the account's registered device token before creating a new token.
- Logout deletes the current token and the user's registered device token.
- Request validation failures return HTTP `422` with a Laravel `message` and `errors` object.
- Missing route models generally return HTTP `404`.
- Admin middleware returns HTTP `403` with `{"message":"Unauthorized. Admin access required."}`.
- Borrower middleware returns HTTP `403` with `{"message":"Unauthorized. Borrower access required."}`.
- Policy authorization failures normally return HTTP `403` with `{"message":"This action is unauthorized."}`.
- Missing or invalid tokens return HTTP `401` with `{"message":"Unauthenticated."}`.

### Roles

| Role | Stored value |
|---|---|
| Guest | No authentication |
| User | `user` |
| Admin | `admin` |

### Order Statuses

| Status | Meaning |
|---|---|
| `preparing` | Order was created and is waiting to be sent. |
| `sent` | Admin sent the order; wallet and available-copy deductions have occurred. |
| `received` | User confirmed receipt. |
| `returned` | User returned the order; available copies have been restored. |
| `canceled` | Order was canceled while still `preparing`. |

Order responses also include payment tracking fields:

| Field | Meaning |
|---|---|
| `paid_amount` | Amount recorded as paid toward the order. |
| `remaining_amount` | `total_price - paid_amount`, never below zero. |
| `payment_status` | `unpaid`, `partially_paid`, or `paid`. |

### Validation Conventions

- `EnglishText` requires at least one English letter and allows English letters, digits, whitespace, and punctuation accepted by its regular expression.
- `ArabicText` requires at least one Arabic letter and allows Arabic letters/marks, digits, whitespace, and punctuation accepted by its regular expression.
- `Nullable` means `null` is accepted and, where rules allow, the field may be omitted.
- `Optional` means omission is accepted unless a conditional rule makes the field required.
- No field should be invented or added beyond the request rules shown in this document.

---

# Authentication

## Register

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/register`
- **Purpose:** Create a regular user account and issue a Sanctum token.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Guest/Public
- **Authentication:** Not required
- **Middleware:** API middleware, `throttle:5,1`
- **Ownership:** Not applicable

### Request Headers

- `Content-Type: application/json`
- `Accept: application/json` — Recommended
- `Authorization` — Not required

### URL Parameters

None.

### Query Parameters

None.

### Request Body

**`name`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `max:255`, `EnglishText`
- Purpose: Display name.

**`username`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `min:3`, `max:30`, lowercase English letters/digits/underscore only, unique in `users.username`
- Purpose: Login name.

**`phone`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `regex:/^\+9639[0-9]{8}$/`, unique in `users.phone`
- Purpose: Login and contact phone number.

**`password`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `min:8`, must be confirmed
- Purpose: Account password.

**`password_confirmation`**

- Type: `string`
- Required: Yes in practice
- Rules: Must exactly equal `password`
- Purpose: Confirm the password; Laravel's `confirmed` rule requires this field.

### JSON Request Example

```json
{
  "name": "Jane Smith",
  "username": "jane_smith",
  "phone": "+963991234567",
  "password": "SecurePass123",
  "password_confirmation": "SecurePass123"
}
```

### Successful Response

- **Status:** `200 OK`

The `user` value is a `UserResource`. It does not include role or timestamps.

```json
{
  "message": "Registration successful.",
  "user": {
    "id": 7,
    "name": "Jane Smith",
    "username": "jane_smith",
    "phone": "+963991234567",
    "address": null,
    "phone_verified_at": null
  },
  "token": "7|issued-token",
  "token_type": "Bearer"
}
```

Response fields:

- `message`: `string`
- `user`: object
- `user.id`: `integer`
- `user.name`: `string`
- `user.username`: `string`
- `user.phone`: `string`
- `user.address`: `string|null`
- `user.phone_verified_at`: date-time string or `null`
- `token`: `string`
- `token_type`: `string`, always `Bearer`

### Error Responses

- `422 Unprocessable Content`
  - Missing or invalid field.
  - Duplicate username or phone.
  - Password confirmation mismatch.
- `500 Internal Server Error`
  - Unexpected database or server failure.

### Business Logic / Notes

- Public registration always creates a `user`, never an admin.
- The password is hashed.
- A non-admin user automatically gets a wallet with balance `0` from the User model's `created` event.
- The wallet is not included in this registration response.

## Login as a User

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/login`
- **Purpose:** Authenticate a regular user using username or phone.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Guest/Public
- **Authentication:** Not required
- **Middleware:** API middleware, `throttle:5,1`
- **Ownership:** Not applicable

### Request Headers

- `Content-Type: application/json`
- `Accept: application/json` — Recommended
- `Authorization` — Not required

### URL Parameters

None.

### Query Parameters

None.

### Request Body

**`login`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`
- Allowed values: An existing user's username or phone
- Purpose: Identifies the account.

**`password`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`
- Purpose: Account password.

### JSON Request Example

```json
{
  "login": "jane_smith",
  "password": "SecurePass123"
}
```

Alternatively, `"login": "+963991234567"`.

### Successful Response

- **Status:** `200 OK`

```json
{
  "message": "Login successful.",
  "user": {
    "id": 7,
    "name": "Jane Smith",
    "username": "jane_smith",
    "phone": "+963991234567",
    "address": null,
    "phone_verified_at": null
  },
  "token": "7|issued-token",
  "token_type": "Bearer"
}
```

Response fields are the same as Register:

- `message`: `string`
- `user`: serialized User object
- `token`: `string`
- `token_type`: `string`, always `Bearer`

### Error Responses

- `422 Unprocessable Content`
  - Missing `login` or `password`.
  - Unknown account, wrong password, or account is an admin.
  - Invalid credentials are returned under the `login` error key.

### Business Logic / Notes

- Admin accounts are rejected by this endpoint.
- All existing personal access tokens for the user are deleted before a new token is issued.
- The login lookup checks phone first in an OR query followed by username.
- If the phone is not verified, login succeeds with `message: "Your phone number is not verified. Please verify it."`.

## Login as an Admin

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/admin`
- **Purpose:** Authenticate an admin using username or phone.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Guest/Public
- **Authentication:** Not required
- **Middleware:** API middleware, `throttle:5,1`
- **Ownership:** Not applicable

### Request Headers

- `Content-Type: application/json`
- `Accept: application/json` — Recommended
- `Authorization` — Not required

### URL Parameters

None.

### Query Parameters

None.

### Request Body

**`login`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`
- Purpose: Existing admin username or phone.

**`password`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`
- Purpose: Admin password.

### JSON Request Example

```json
{
  "login": "library_admin",
  "password": "AdminPass123"
}
```

### Successful Response

- **Status:** `200 OK`

```json
{
  "message": "Login successful.",
  "user": {
    "id": 2,
    "name": "Library Admin",
    "username": "library_admin",
    "phone": "+963997654321",
    "address": null,
    "role": "admin",
    "language": "en",
    "phone_verified_at": "2026-12-06T00:00:00.000000Z",
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  },
  "token": "2|issued-token",
  "token_type": "Bearer"
}
```

### Error Responses

- `422 Unprocessable Content`
  - Missing required field.
  - Unknown account.
  - Wrong password.
  - Account exists but is not an admin.
  - Invalid credentials are returned under the `login` error key.

### Business Logic / Notes

- The account role must be exactly `admin`.
- All existing personal access tokens are deleted before issuing the new token.

## Logout

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/logout`
- **Purpose:** Revoke the current Bearer token.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`
- **Ownership:** Deletes only the current token

### Request Headers

- `Authorization: Bearer <token>`
- `Accept: application/json`
- `Content-Type` — Not required

### URL Parameters

None.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

```json
{
  "message": "Logout successful."
}
```

### Error Responses

- `401 Unauthenticated`
  - Missing, invalid, or revoked token.

### Business Logic / Notes

- The current Sanctum token is revoked.
- The user's registered device token is deleted.

## Get the Current User

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/me`
- **Purpose:** Return the authenticated user and their wallet balance.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`
- **Ownership:** Returns only the authenticated account

### Request Headers

- `Authorization: Bearer <token>`
- `Accept: application/json`

### URL Parameters

None.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

The response uses `UserResource` as a nested resource.

```json
{
  "user": {
    "id": 7,
    "name": "Jane Smith",
    "username": "jane_smith",
    "phone": "+963991234567",
    "address": "Damascus, Syria",
    "phone_verified_at": "2026-12-06T00:00:00.000000Z",
    "balance": "125.50"
  }
}
```

Response fields:

- `user.id`: `integer`
- `user.name`: `string`
- `user.username`: `string`
- `user.phone`: `string`
- `user.address`: `string|null`
- `user.phone_verified_at`: date-time string or `null`
- `user.balance`: wallet decimal value or `null`

`balance` may be serialized as a decimal string or number depending on the database/Eloquent serialization.

### Error Responses

- `401 Unauthenticated`
  - Missing, invalid, or revoked token.

### Business Logic / Notes

- The service loads the `wallet` relationship.
- Admin accounts do not receive a wallet in the model's `created` event, so `balance` may be `null` for an admin.
- The response does not include role, language, password, or timestamps.

---

## Forgot Password

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/forgot-password`
- **Purpose:** Send a password-reset OTP to an existing regular user's phone.
- **Success status:** `200 OK`
- **Middleware:** `throttle:5,1`

### Request Body

**`phone`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `regex:/^\+9639[0-9]{8}$/`

```json
{
  "phone": "+963991234567"
}
```

### Successful Response

```json
{
  "message": "If the account exists, a verification code will be sent."
}
```

The same response is returned whether or not a matching regular user exists, preventing account enumeration.

### Error Responses

- `422` for an invalid or missing phone.
- `429` when the route or OTP resend limits are reached.

## Resend Password Reset OTP

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/forgot-password/resend-otp`
- **Purpose:** Resend a password-reset OTP.
- **Success status:** `200 OK`
- **Middleware:** `throttle:5,1`

### Request Body

```json
{
  "phone": "+963991234567"
}
```

`phone` uses the same required Syrian format as forgot-password.

### Successful Response

```json
{
  "message": "If the account exists, a verification code will be sent."
}
```

Password-reset resend is limited to 3 sends per hour and requires a 60-second cooldown.

## Reset Password

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/reset-password`
- **Purpose:** Verify the password-reset OTP and set a new password.
- **Success status:** `200 OK`
- **Middleware:** `throttle:5,1`

### Request Body

**`phone`**

- Required; Syrian phone format `+9639xxxxxxxx`.

**`otp`**

- Required; exactly 6 digits.

**`password`**

- Required; string; minimum 8 characters; must be confirmed.

**`password_confirmation`**

- Required; must equal `password`.

```json
{
  "phone": "+963991234567",
  "otp": "123456",
  "password": "NewSecure123",
  "password_confirmation": "NewSecure123"
}
```

### Successful Response

```json
{
  "message": "Password reset successfully."
}
```

### Error Responses

- `422`
  - Invalid or expired OTP.
  - Unknown regular user.
  - Invalid password or confirmation.
  - OTP has reached 5 failed attempts.

## Verify Phone

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/otp/verify`
- **Purpose:** Verify the authenticated regular user's registration phone number.
- **Success status:** `200 OK`
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsureUserIsBorrower`

### Request Headers

- `Authorization: Bearer <user-token>`
- `Accept: application/json`
- `Content-Type: application/json`

### Request Body

```json
{
  "otp": "123456"
}
```

`otp` is required and must contain exactly 6 digits.

### Successful Response

```json
{
  "message": "Phone number verified successfully."
}
```

### Error Responses

- `422`
  - Invalid or expired OTP.
  - OTP verification attempts reached 5.
- `403`
  - The account is an admin.
- `401`
  - Missing or invalid Sanctum token.

## Resend Registration OTP

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/phone/resend-otp`
- **Purpose:** Send a new registration OTP to the authenticated regular user.
- **Success status:** `200 OK`
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsureUserIsBorrower`

### Request Headers

- `Authorization: Bearer <user-token>`
- `Accept: application/json`
- `Content-Type` — Not required

### Request Body

None.

### Successful Response

```json
{
  "message": "OTP sent successfully."
}
```

### Error Responses

- `422`
  - Phone is already verified.
  - OTP has been sent too recently.
  - Maximum resend limit reached.
- `403`
  - The account is an admin.

## Change Password

### Endpoint Overview

- **Method:** `PATCH`
- **Full path:** `/api/change-password`
- **Purpose:** Change the password of the authenticated regular user.
- **Success status:** `200 OK`
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsBorrower`

### Request Headers

- `Authorization: Bearer <user-token>`
- `Accept: application/json`
- `Content-Type: application/json`

### Request Body

**`current_password`**

- Required; string; minimum 8 characters.

**`new_password`**

- Required; string; minimum 8 characters; must be confirmed.

**`new_password_confirmation`**

- Required; must equal `new_password`.

```json
{
  "current_password": "SecurePass123",
  "new_password": "NewSecure123",
  "new_password_confirmation": "NewSecure123"
}
```

### Successful Response

```json
{
  "message": "Password changed successfully."
}
```

### Error Responses

- `422`
  - Missing or invalid field.
  - Current password is incorrect.
- `403`
  - Phone number is not verified or account is not a borrower.
- `401`
  - Missing or invalid Sanctum token.

## Device Tokens

### Register a Device Token

#### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/device-tokens`
- **Purpose:** Register or update the authenticated user's push-notification device token.
- **Success status:** `200 OK`

#### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`

#### Request Headers

- `Authorization: Bearer <token>`
- `Accept: application/json`
- `Content-Type: application/json`

#### Request Body

**`token`**

- Type: `string`
- Required: Yes
- Maximum length: `512`

**`platform`**

- Type: `string`
- Required: Yes
- Allowed values: `android`, `ios`, `web`

#### JSON Request Example

```json
{
  "token": "firebase-device-token",
  "platform": "android"
}
```

#### Successful Response

```json
{
  "message": "Device token registered successfully."
}
```

#### Error Responses

- `401 Unauthenticated`
- `422 Unprocessable Content` for missing, invalid, or oversized fields.

#### Business Logic / Notes

- Each user has one registered device token; registering another updates their existing record.
- A token already associated with another user is reassigned to the authenticated user.

## Notifications

### List Notifications

#### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/notifications`
- **Purpose:** List the authenticated user's notifications, newest first.
- **Success status:** `200 OK`

#### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`

#### Request Headers

- `Authorization: Bearer <token>`
- `Accept: application/json`

#### Query Parameters

**`page`**

- Type: `integer`
- Required: No
- Default: `1`

Fixed page size: `10`.

#### Successful Response

The endpoint returns a raw Laravel paginator. Each notification contains `id`, `user_id`, `title`, `body`, `data`, `read_at`, `created_at`, and `updated_at`.

```json
{
  "current_page": 1,
  "data": [
    {
      "id": 1,
      "user_id": 7,
      "title": "Order sent",
      "body": "Your borrowing order has been sent.",
      "data": {
        "type": "order_sent",
        "order_id": "21"
      },
      "read_at": null,
      "created_at": "2026-12-06T00:00:00.000000Z",
      "updated_at": "2026-12-06T00:00:00.000000Z"
    }
  ],
  "first_page_url": "http://localhost/api/notifications?page=1",
  "from": 1,
  "last_page": 1,
  "last_page_url": "http://localhost/api/notifications?page=1",
  "links": [],
  "next_page_url": null,
  "path": "http://localhost/api/notifications",
  "per_page": 10,
  "prev_page_url": null,
  "to": 1,
  "total": 1
}
```

#### Error Responses

- `401 Unauthenticated`

#### Business Logic / Notes

- Results are scoped to the authenticated user.
- `data` is a JSON object or `null`; `read_at` is a timestamp or `null`.

### Get Unread Notification Count

#### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/notifications/unread-count`
- **Purpose:** Return the authenticated user's number of unread notifications.
- **Success status:** `200 OK`

#### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`

#### Request Headers

- `Authorization: Bearer <token>`
- `Accept: application/json`

#### Successful Response

```json
{
  "unread_count": 3
}
```

#### Error Responses

- `401 Unauthenticated`

### Mark a Notification as Read

#### Endpoint Overview

- **Method:** `PATCH`
- **Full path:** `/api/notifications/{id}/read`
- **Purpose:** Mark one of the authenticated user's notifications as read.
- **Success status:** `200 OK`

#### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`

#### URL Parameters

**`id`** — Required notification ID.

#### Successful Response

```json
{
  "message": "Notification marked as read."
}
```

#### Error Responses

- `401 Unauthenticated`
- `404 Not Found` when the notification does not belong to the authenticated user or does not exist.

### Mark All Notifications as Read

#### Endpoint Overview

- **Method:** `PATCH`
- **Full path:** `/api/notifications/read-all`
- **Purpose:** Mark all of the authenticated user's unread notifications as read.
- **Success status:** `200 OK`

#### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`

#### Successful Response

```json
{
  "message": "All notifications marked as read."
}
```

#### Error Responses

- `401 Unauthenticated`

#### Business Logic / Notes

- Notifications are changed only for the authenticated user.
- Repeating either read action is safe; already-read notifications remain read.

# Favorites

The favorites routes are available only to authenticated borrowers under `auth:sanctum` and `EnsureUserIsBorrower`.

## List Favorite Books

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/favorites`
- **Purpose:** Return the authenticated user's favorite books.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsBorrower`

### Request Headers

- `Authorization: Bearer <user-token>`
- `Accept: application/json`

### URL Parameters

None.

### Query Parameters

None.

### Request Body

None.

### Successful Response

```json
{
  "data": [
    {
      "id": 1,
      "title_en": "A Sample Book",
      "title_ar": "كتاب تجريبي",
      "author": "Alex Author",
      "description_en": "A sample English description.",
      "description_ar": "هذا وصف تجريبي باللغة العربية.",
      "total_copies": 5,
      "rent_price": "12.50",
      "categories": [],
      "image_url": "http://localhost/storage/books/sample.jpg",
      "available_copies": 4,
      "is_favorited": true,
      "created_at": "2026-12-06T00:00:00.000000Z",
      "updated_at": "2026-12-06T00:00:00.000000Z"
    }
  ]
}
```

The response is a Laravel API resource collection. Each book uses `BookResource`.

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - The authenticated account is not a borrower.

## Add a Book to Favorites

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/books/{book}/favorite`
- **Purpose:** Add one book to the authenticated user's favorites.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsBorrower`
- **Ownership:** The favorite is added to the authenticated user.

### Request Headers

- `Authorization: Bearer <user-token>`
- `Accept: application/json`
- `Content-Type` — Not required

### URL Parameters

**`book`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing book ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

```json
{
  "message": "Book added to favorites successfully."
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - The authenticated account is not a borrower.
- `404 Not Found`
  - No book matches `{book}`.

### Business Logic / Notes

- The action is idempotent; adding an already-favorite book does not create a duplicate.

## Remove a Book from Favorites

### Endpoint Overview

- **Method:** `DELETE`
- **Full path:** `/api/books/{book}/favorite`
- **Purpose:** Remove one book from the authenticated user's favorites.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsBorrower`
- **Ownership:** The favorite is removed from the authenticated user.

### Request Headers

- `Authorization: Bearer <user-token>`
- `Accept: application/json`
- `Content-Type` — Not required

### URL Parameters

**`book`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing book ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

```json
{
  "message": "Book removed from favorites successfully."
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - The authenticated account is not a borrower.
- `404 Not Found`
  - No book matches `{book}`.

### Business Logic / Notes

- The action is idempotent; removing a book that is not currently a favorite does not return an error.

# Books

## List Books

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/books`
- **Purpose:** List books in pages of 10.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`
- **Ownership:** Not applicable

### Request Headers

- `Accept: application/json`
- `Authorization: Bearer <token>`

### URL Parameters

None.

### Query Parameters

**`page`**

- Type: `integer`
- Required: No
- Default: `1`
- Purpose: Selects the paginator page.
- Validation: No explicit Form Request validation.

**`search`**

- Type: `string`
- Required: No
- Purpose: Search titles by English or Arabic substring; English matching is case-insensitive.
- Behavior: When a non-empty search is supplied, the endpoint returns an unpaginated ordered array instead of the standard paginator.

No category filtering or `per_page` parameter is implemented. The `page` parameter only affects the paginated, non-search response.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

The response is a paginated `BookCollectionResource`.

```json
{
  "data": [
    {
      "id": 1,
      "title_ar": "كتاب تجريبي",
      "title_en": "A Sample Book",
      "author": "Alex Author",
      "description_en": "A sample English description.",
      "description_ar": "هذا وصف تجريبي باللغة العربية.",
      "rent_price": "12.50",
      "available_copies": 4,
      "image_url": "http://localhost/storage/books/sample.jpg",
      "is_favorited": true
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
    "links": [],
    "path": "http://localhost/api/books",
    "per_page": 10,
    "to": 1,
    "total": 1
  }
}
```

Each item field:

- `id`: `integer`
- `title_ar`: `string`
- `title_en`: `string`
- `author`: `string`
- `description_en`: `string`
- `description_ar`: `string`
- `rent_price`: decimal value
- `image_url`: public URL string or `null`
- `available_copies`: `integer`
- `is_favorited`: `boolean|null`

Pagination fields:

- `links.first`, `links.last`: URL string or `null`
- `links.prev`, `links.next`: URL string or `null`
- `meta.current_page`: `integer`
- `meta.from`: `integer|null`
- `meta.last_page`: `integer`
- `meta.links`: array
- `meta.path`: `string`
- `meta.per_page`: `integer`
- `meta.to`: `integer|null`
- `meta.total`: `integer`

### Error Responses

- `500 Internal Server Error`
  - Unexpected database or server failure.

### Business Logic / Notes

- The default query is `Book::paginate(10)` and is ordered by ascending `id`.
- A non-empty `search` query returns `Book::get()` results as an ordered array; it bypasses pagination.
- Each item includes descriptions and `available_copies`; `is_favorited` is a boolean for regular users and `null` for admins.

## Get a Book

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/books/{book}`
- **Purpose:** Return the detailed information for one book.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`
- **Ownership:** Not applicable

### Request Headers

- `Accept: application/json`
- `Authorization: Bearer <token>`

### URL Parameters

**`book`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing book ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

```json
{
  "id": 1,
  "title_en": "A Sample Book",
  "title_ar": "كتاب تجريبي",
  "author": "Alex Author",
  "description_en": "A sample English description.",
  "description_ar": "هذا وصف تجريبي باللغة العربية.",
  "total_copies": 5,
  "rent_price": "12.50",
  "image_url": "http://localhost/storage/books/sample.jpg",
  "available_copies": 4,
  "is_favorited": true,
  "categories": [],
  "created_at": "2026-12-06T00:00:00.000000Z",
  "updated_at": "2026-12-06T00:00:00.000000Z"
}
```

Response fields:

- `id`: `integer`
- `title_en`: `string`
- `title_ar`: `string`
- `author`: `string`
- `description_en`: `string`
- `description_ar`: `string`
- `total_copies`: `integer`
- `rent_price`: decimal value
- `image_url`: public URL string or `null`
- `available_copies`: `integer`
- `is_favorited`: `boolean|null`
- `categories`: category array when the relation is loaded
- `created_at`: date-time string
- `updated_at`: date-time string

### Error Responses

- `404 Not Found`
  - No book matches `{book}`.

### Business Logic / Notes

- `image_url` is converted from the stored disk path to a public URL.
- The detailed book response includes `categories` when loaded.

## Create a Book

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/admin/books`
- **Purpose:** Create a book.
- **Success status:** `201 Created`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Not applicable

### Request Headers

For JSON:

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`
- `Content-Type: application/json`

For file upload:

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`
- `Content-Type: multipart/form-data`
- Let the client insert the multipart boundary.

### URL Parameters

None.

### Query Parameters

None.

### Request Body

**`title_en`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `max:255`, `EnglishText`, unique in `books.title_en`

**`title_ar`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `max:255`, `ArabicText`, unique in `books.title_ar`

**`description_en`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `EnglishText`
- Maximum length: No explicit limit

**`description_ar`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `ArabicText`
- Maximum length: No explicit limit

**`author`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `max:255`

**`image`**

- Type: `file`
- Required: No
- Nullable: Yes
- Rules: Valid image, MIME types associated with `jpeg/png/jpg/webp`, maximum 2048 KB
- Purpose: Uploaded cover image.

**`total_copies`**

- Type: `integer`
- Required: Yes
- Rules: `required`, `integer`, `min:1`
- Purpose: Initial total and available copy count.

**`rent_price`**

- Type: `number`
- Required: Yes
- Rules: `required`, `numeric`, `min:0`
- Purpose: Price per borrowed quantity.

**`category_ids`**

- Type: `array`
- Required: Yes
- Rules: `required`, `array`, `min:1`, `max:3`
- Purpose: Categories assigned to the book.

**`category_ids.*`**

- Type: `integer`
- Required: Yes
- Rules: `required`, `integer`, `distinct`, `exists:categories,id`
- Purpose: One existing category ID.

### JSON Request Example

Use this form when not uploading an image.

```json
{
  "title_en": "A Sample Book",
  "title_ar": "كتاب تجريبي",
  "description_en": "A sample English description.",
  "description_ar": "هذا وصف تجريبي باللغة العربية.",
  "author": "Alex Author",
  "total_copies": 5,
  "rent_price": 12.5,
  "category_ids": [1, 2]
}
```

### Multipart Example

Send these text fields as normal multipart form fields:

```http
title_en=A Sample Book
title_ar=كتاب تجريبي
description_en=A sample English description.
description_ar=هذا وصف تجريبي باللغة العربية.
author=Alex Author
total_copies=5
rent_price=12.5
image=<cover.jpg>
```

### Successful Response

- **Status:** `201 Created`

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
    "rent_price": "12.50",
    "image_url": null,
    "available_copies": 5,
    "categories": [
      {
        "id": 1,
        "name_ar": "برمجة",
        "name_en": "Programming"
      }
    ],
    "is_favorited": null,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  }
}
```

With an uploaded image, `image_url` is the public URL.

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - Authenticated account is not an admin.
- `422 Unprocessable Content`
  - Invalid title, description, author, image, copy count, or price.
  - Duplicate title.

### Business Logic / Notes

- `available_copies` is initialized equal to `total_copies`.
- The image is stored on the `public` disk at `books/...`.

## Update a Book

### Endpoint Overview

- **Method:** `PUT`
- **Full path:** `/api/admin/books/{book}`
- **Purpose:** Update book fields and change copy counts.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Not applicable

### Request Headers

JSON:

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`
- `Content-Type: application/json`

Multipart:

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`
- `Content-Type: multipart/form-data`

### URL Parameters

**`book`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing book ID.

### Query Parameters

None.

### Request Body

All text, author, copy-change, and price fields are required.

**`title_en`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `max:255`, `EnglishText`, unique except for this book

**`title_ar`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `max:255`, `ArabicText`, unique except for this book

**`author`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `max:255`

**`description_en`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `EnglishText`

**`description_ar`**

- Type: `string`
- Required: Yes
- Rules: `required`, `string`, `ArabicText`

**`copies_change`**

- Type: `integer`
- Required: Yes
- Rules: `required`, `integer`
- Purpose: Signed change applied to both `total_copies` and `available_copies`.

**`rent_price`**

- Type: `number`
- Required: Yes
- Rules: `required`, `numeric`, `min:0`

**`category_ids`**

- Type: `array`
- Required: Yes
- Rules: `required`, `array`, `min:1`, `max:3`
- Purpose: Replaces the book's complete category assignment.

**`category_ids.*`**

- Type: `integer`
- Required: Yes
- Rules: `required`, `integer`, `distinct`, `exists:categories,id`

**`image`**

- Type: `file`
- Required: No
- Nullable: Yes
- Rules: Valid image, `jpeg/png/jpg/webp`, maximum 2048 KB
- Purpose: Optional replacement cover.

### JSON Request Example

```json
{
  "title_en": "A Revised Sample Book",
  "title_ar": "كتاب تجريبي محدث",
  "author": "Alex Author",
  "description_en": "An updated English description.",
  "description_ar": "هذا وصف محدث باللغة العربية.",
  "copies_change": 2,
  "rent_price": 14,
  "category_ids": [1, 3]
}
```

To replace the image, send all fields as multipart form fields and add `image=<file>`.

### Successful Response

- **Status:** `200 OK`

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
    "rent_price": "14.00",
    "image_url": null,
    "available_copies": 6,
    "categories": [
      {
        "id": 1,
        "name_ar": "برمجة",
        "name_en": "Programming"
      }
    ],
    "is_favorited": null,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T00:00:00.000000Z"
  }
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
- `404 Not Found`
  - The book does not exist.
- `409 Conflict`
  - Negative `copies_change` would make `available_copies` negative.
- `422 Unprocessable Content`
  - Missing or invalid field, duplicate title, or invalid image.

### Business Logic / Notes

- `copies_change` is added to both total and available copies.
- Negative changes are rejected if available copies would become negative.
- Replacing an image stores the new file and deletes the previous public-disk file.

## Delete a Book

### Endpoint Overview

- **Method:** `DELETE`
- **Full path:** `/api/admin/books/{book}`
- **Purpose:** Zero the copy counts of a book that is not currently borrowed.
- **Success status:** `204 No Content`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Not applicable

### Request Headers

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`
- `Content-Type` — Not required

### URL Parameters

**`book`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing book ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `204 No Content`
- **Body:** Empty

The controller's `"message": "Book deleted successfully."` is not returned as a body for HTTP 204.

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
- `404 Not Found`
- `409 Conflict`
  - `available_copies < total_copies`, meaning at least one copy is currently borrowed.

### Business Logic / Notes

- This endpoint does not delete the database record or image.
- It subtracts `total_copies` from both copy counters, leaving both at zero.
- The book remains in list and detail responses.

---

# Categories

## List Categories

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/categories`
- **Purpose:** Return categories, optionally filtering by category name and assigned book title.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`
- **Ownership:** Not applicable

### Request Headers

- `Accept: application/json`
- `Authorization: Bearer <token>`

### URL Parameters

None.

### Query Parameters

**`category`**

- Type: `string`
- Required: No
- Purpose: Filter categories by an English or Arabic category-name substring.
- English names are matched case-insensitively.
- Arabic names are matched using the submitted substring.
- Leading and trailing whitespace is trimmed.

**`bookname`**

- Type: `string`
- Required: No
- Purpose: Filter the books returned inside matching categories by an English or Arabic book-title substring.
- English titles are matched case-insensitively.
- Arabic titles are matched using the submitted substring.
- `bookname` is applied only when `category` is also provided.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

```json
{
  "data": [
    {
      "id": 1,
      "name_ar": "برمجة",
      "name_en": "Programming"
    }
  ]
}
```

Each category field:

- `id`: `integer`
- `name_ar`: `string`
- `name_en`: `string`
- `books`: array of collection-book resources when `category` is non-empty

### Error Responses

- `500 Internal Server Error`
  - Unexpected database or server failure.

### Business Logic / Notes

- Categories are ordered by ascending `id`.
- An empty or omitted `category` and `bookname` returns category resources without books.
- A non-empty `category` returns matching categories with their assigned books.
- When both `category` and `bookname` are provided, only matching book titles are included in the matching categories.
- If `category` matches but no book title matches, the category is returned with an empty `books` array.
- Books included with search results are ordered by ascending book `id`.

## Search Categories

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/categories`
- **Purpose:** Search categories by English or Arabic category name and optionally filter their books by title.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`
- **Ownership:** Not applicable

### Request Headers

- `Accept: application/json`
- `Authorization: Bearer <token>`

### URL Parameters

None.

### Query Parameters

The optional `category` and `bookname` query parameters are described above.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

The response is a category resource collection. Matching categories include their books:

```json
{
  "data": [
    {
      "id": 1,
      "name_ar": "برمجة",
      "name_en": "Programming",
      "books": []
    }
  ]
}
```

An empty match set returns `{"data":[]}`.

### Error Responses

- `500 Internal Server Error`
  - Unexpected database or server failure.

### Business Logic / Notes

- Leading and trailing whitespace is trimmed from both parameters.
- English category names and English book titles are matched case-insensitively.
- Arabic category names and Arabic book titles use the submitted text as a substring.
- Matching categories are ordered by ascending `id`.
- Without `bookname`, all books assigned to matching categories are included.
- With `bookname`, only matching book titles are included, ordered by ascending book `id`.

## List Categories with Books

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/categories/books`
- **Purpose:** Return up to 30 categories and all books assigned to each.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`
- **Ownership:** Not applicable

### Request Headers

- `Accept: application/json`
- `Authorization: Bearer <token>`

### URL Parameters

None.

### Query Parameters

**`page`**

- Type: `integer`
- Required: No
- Default: `1`
- Purpose: Select a page of up to 30 categories. The response does not include paginator metadata.

### Request Body

None.

### Successful Response

```json
{
  "categories": [
    {
      "id": 1,
      "name_ar": "برمجة",
      "name_en": "Programming",
      "books": [
        {
          "id": 1,
          "title_ar": "كتاب تجريبي",
          "title_en": "A Sample Book",
          "author": "Alex Author",
          "rent_price": "12.50",
          "image_url": "http://localhost/storage/books/sample.jpg"
        }
      ]
    }
  ]
}
```

### Error Responses

- `500 Internal Server Error`
  - Unexpected database or server failure.

### Business Logic / Notes

- Categories and their books are ordered by ascending ID; `page` selects a batch of 30 categories.
- This endpoint returns a `categories` array without paginator metadata.

## List Books in a Category

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/categories/{category}/books`
- **Purpose:** Return a paginated list of books assigned to one category.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`
- **Ownership:** Not applicable

### Request Headers

- `Accept: application/json`
- `Authorization: Bearer <token>`

### URL Parameters

**`category`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing category ID.

### Query Parameters

**`page`**

- Type: `integer`
- Required: No
- Default: `1`

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

The response is a paginated `BookCollectionResource`.

```json
{
  "data": [
    {
      "id": 1,
      "title_ar": "كتاب تجريبي",
      "title_en": "A Sample Book",
      "author": "Alex Author",
      "rent_price": "12.50",
      "image_url": "http://localhost/storage/books/sample.jpg"
    }
  ],
  "links": {
    "first": "http://localhost/api/categories/1/books?page=1",
    "last": "http://localhost/api/categories/1/books?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [],
    "path": "http://localhost/api/categories/1/books",
    "per_page": 30,
    "to": 1,
    "total": 1
  }
}
```

### Error Responses

- `404 Not Found`
  - No category matches `{category}`.

### Business Logic / Notes

- Books are ordered by ascending book `id`.
- The endpoint uses a fixed page size of 30. Other query parameters, including `per_page`, are ignored.
- Each item uses `BookCollectionResource`.

---

# Orders

## Create an Order

### Endpoint Overview

- **Method:** `POST`
- **Full path:** `/api/orders`
- **Purpose:** Create a borrowing order for the authenticated user.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsBorrower`
- **Ownership:** The order is always assigned to the authenticated user.

### Request Headers

- `Authorization: Bearer <user-token>`
- `Accept: application/json`
- `Content-Type: application/json`

### URL Parameters

None.

### Query Parameters

None.

### Request Body

**`items`**

- Type: `array`
- Required: Yes
- Rules: `array`, minimum 1 item
- Purpose: Books and quantities to borrow.

**`items[].book_id`**

- Type: `integer`
- Required: Yes for every item
- Rules: `required`, `integer`, existing `books.id`, distinct across all items
- Purpose: Identifies the book.

**`items[].quantity`**

- Type: `integer`
- Required: Yes for every item
- Rules: `required`, `integer`, `min:1`
- Purpose: Number of copies of this book.

**`borrow_days`**

- Type: `integer`
- Required: Yes
- Rules: `required`, `integer`, `min:1`, `max:30`
- Purpose: Requested borrowing duration.

**`address_type`**

- Type: `string`
- Required: Yes
- Allowed values: `saved`, `custom`
- Purpose: Selects a saved profile address or a submitted address.

**`delivery_address`**

- Type: `string` or `null`
- Required: Yes when `address_type` is `custom`
- Rules: `nullable`, `string`, `max:255`
- Purpose: Delivery address used for a custom-address order.

**`save_address`**

- Type: `boolean`
- Required: Yes when `address_type` is `custom`
- Rules: `required_if:address_type,custom`, `boolean`
- Purpose: Whether to copy the custom address into the user's profile.

### JSON Request Example — Saved Address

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

### JSON Request Example — Custom Address, Do Not Save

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

### JSON Request Example — Custom Address, Save

```json
{
  "items": [
    {
      "book_id": 1,
      "quantity": 1
    }
  ],
  "borrow_days": 7,
  "address_type": "custom",
  "delivery_address": "Damascus, Syria",
  "save_address": true
}
```

### Successful Response

- **Status:** `200 OK`

The response is an `OrderResource` under `data`. It includes payment fields and the loaded `items` relation.

```json
{
  "data": {
    "id": 21,
    "user_id": 7,
    "due_date": null,
    "borrow_days": 14,
    "approved_at": null,
    "returned_at": null,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "delivery_address": "Damascus, Syria",
    "status": "preparing",
    "total_price": "27.50",
    "paid_amount": "0.00",
    "remaining_amount": "27.50",
    "payment_status": "unpaid",
    "items": [
      {
        "id": 31,
        "book_id": 1,
        "quantity": 2,
        "item_price": "12.50",
        "book": {
          "id": 1,
          "title_en": "A Sample Book",
          "title_ar": "كتاب تجريبي",
          "author": "Alex Author",
          "image_url": "books/sample.jpg"
        }
      }
    ]
  }
}
```

Response fields:

- `data.id`: `integer`
- `data.status`: `string`, initially `preparing`
- `data.total_price`: decimal value
- `data.paid_amount`: decimal value
- `data.remaining_amount`: decimal string
- `data.payment_status`: `unpaid`, `partially_paid`, or `paid`
- `data.items`: array of `OrderItemResource`; each item includes `id`, `book_id`, `quantity`, `item_price`, and loaded `book`

The resource includes due date, duration, approval/return timestamps, creation timestamp, and delivery address. It does not include user, update timestamp, or reminder timestamp.

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - The authenticated account is not a borrower.
- `422 Unprocessable Content`
  - Invalid items or duration.
  - `address_type` is `saved` but the user has no saved address.
  - Available copies are insufficient.
  - Wallet is missing or has insufficient balance.

Possible error keys:

- `items`
- `address_type`
- `wallet`
- Standard Laravel field keys for validation failures

### Business Logic / Notes

- The order is created in `preparing` status.
- `due_date` is persisted as `null` at creation.
- `total_price` is the sum of `rent_price * quantity`; borrow days do not change the price.
- The line item's `item_price` stores the book's current rent price.
- Available copies are checked but are not decremented at creation.
- The user's wallet balance must cover the total at creation, but no amount is deducted until the admin `send` action.
- The wallet is deducted and copies are decremented later by the admin `send` action.
- At send time, `paid_amount` is set to the lesser of the wallet's available balance before deduction and the order total. The entire order total is still deducted; the service does not recheck that the balance covers it at send time.
- Saving a custom address updates the user's `address` immediately inside the transaction.
- After creation, a notification is stored for each admin; Firebase push delivery is attempted for admins with a registered device token. Push failures are logged without failing the order request.

## List My Orders

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/my-orders`
- **Purpose:** List the authenticated user's orders newest first.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsBorrower`
- **Ownership:** Scoped implicitly to the authenticated user

### Request Headers

- `Authorization: Bearer <user-token>`
- `Accept: application/json`

### URL Parameters

None.

### Query Parameters

**`page`**

- Type: `integer`
- Required: No
- Default: `1`
- Purpose: Page number.

**`from`**

- Type: `date` (`Y-m-d`)
- Required: No
- Purpose: Include orders created on or after this date.

**`to`**

- Type: `date` (`Y-m-d`)
- Required: No
- Purpose: Include orders created on or before this date; must be on or after `from` when both are supplied.

**`status`**

- Type: `string`
- Required: No
- Allowed values: `preparing`, `sent`, `received`, `returned`, `canceled`
- Purpose: Filter by order status.

Fixed page size:

- `per_page`: `10`

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

Paginated `OrderResource` collection. Pagination metadata is nested under `links` and `meta`; each order uses the shared `OrderResource` shape.

```json
{
  "data": [
    {
      "id": 21,
      "user_id": 7,
      "due_date": "2026-12-20T00:00:00.000000Z",
      "borrow_days": 14,
      "approved_at": "2026-12-06T01:00:00.000000Z",
      "returned_at": null,
      "created_at": "2026-12-06T00:00:00.000000Z",
      "delivery_address": "Damascus, Syria",
      "status": "sent",
      "total_price": "27.50",
      "paid_amount": "20.00",
      "remaining_amount": "7.50",
      "payment_status": "partially_paid",
      "items": [
        {
          "id": 31,
          "book_id": 1,
          "quantity": 2,
          "item_price": "12.50",
          "book": {
            "id": 1,
            "title_en": "A Sample Book",
            "image_url": "books/sample.jpg"
          }
        }
      ]
    }
  ],
  "links": {
    "first": "http://localhost/api/my-orders?page=1",
    "last": "http://localhost/api/my-orders?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [],
    "path": "http://localhost/api/my-orders",
    "per_page": 10,
    "to": 1,
    "total": 1
  }
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - Authenticated account is not a user.

### Business Logic / Notes

- Results are scoped with `$user->orders()`.
- Optional date filters apply to `created_at`; results are sorted by `latest()`.
- The optional `status` filter uses the order status enum.
- `book.image_url` is the raw storage path, not a generated public URL.
- The `user` relation is not loaded.

## List a User's Orders

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/users/{user}/orders`
- **Purpose:** Return another view of a selected user's orders.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `UserPolicy::viewUserOrders`
- **Ownership:** Admin or the target user.

### Request Headers

- `Authorization: Bearer <token>`
- `Accept: application/json`

### URL Parameters

**`user`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: User whose orders should be listed.

### Query Parameters

**`page`**

- Type: `integer`
- Required: No
- Default: `1`

Fixed page size:

- `per_page`: `30`

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

Returns a paginated `OrderResource` collection with `data`, `links`, and `meta`. The `user` relation is not included.

```json
{
  "data": [],
  "links": {
    "first": "http://localhost/api/users/7/orders?page=1",
    "last": "http://localhost/api/users/7/orders?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": null,
    "last_page": 1,
    "links": [],
    "path": "http://localhost/api/users/7/orders",
    "per_page": 30,
    "to": null,
    "total": 0
  }
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - Policy denies access because caller is neither admin nor the target user.
- `404 Not Found`
  - Target user does not exist.

### Business Logic / Notes

- The route now has no `EnsureUserIsBorrower` middleware.
- Both admins and regular users can pass this route.
- Results are newest first, use a fixed page size of 30, and include each order's loaded `items` with nested raw book data.

## Get an Order

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/orders/{order}`
- **Purpose:** Get one order and its nested data.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `OrderPolicy::view`
- **Ownership:** Admin or order owner.

### Request Headers

- `Authorization: Bearer <token>`
- `Accept: application/json`

### URL Parameters

**`order`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing order ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

Returns an `OrderResource` wrapped under `data`. Although the controller loads the user, the resource does not expose it.

```json
{
  "data": {
    "id": 21,
    "user_id": 7,
    "due_date": "2026-12-20T00:00:00.000000Z",
    "borrow_days": 14,
    "approved_at": "2026-12-06T01:00:00.000000Z",
    "returned_at": null,
    "created_at": "2026-12-06T00:00:00.000000Z",
    "delivery_address": "Damascus, Syria",
    "status": "sent",
    "total_price": "27.50",
    "paid_amount": "20.00",
    "remaining_amount": "7.50",
    "payment_status": "partially_paid",
    "items": [
      {
        "id": 31,
        "book_id": 1,
        "quantity": 2,
        "item_price": "12.50",
        "book": {
          "id": 1,
          "title_en": "A Sample Book",
          "title_ar": "كتاب تجريبي",
          "image_url": "books/sample.jpg"
        }
      }
    ]
  }
}
```

The order fields are described in [OrderResource Shape](#orderresource-shape).

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - Caller is neither the order owner nor an admin.
- `404 Not Found`
  - Order does not exist.

### Business Logic / Notes

- The route loads `user` and `orderItems.book`; only the order items and books are exposed by `OrderResource`.
- Decimal and timestamp serialization may vary by database configuration.

## Cancel an Order

### Endpoint Overview

- **Method:** `PATCH`
- **Full path:** `/api/orders/{order}/cancel`
- **Purpose:** Cancel an order that is still preparing.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** User or Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `OrderPolicy::cancel`
- **Ownership:** Admin or order owner.

### Request Headers

- `Authorization: Bearer <token>`
- `Accept: application/json`
- `Content-Type` — Not required

### URL Parameters

**`order`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing order ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

The controller returns `OrderResource`; it is wrapped under `data`.

```json
{
  "data": {
    "id": 21,
    "status": "canceled",
    "total_price": "27.50"
  }
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - Caller is neither the order owner nor an admin.
- `404 Not Found`
- `422 Unprocessable Content`
  - Status key:

```json
{
  "message": "The given data was invalid.",
  "errors": {
    "status": [
      "Only preparing orders can be canceled."
    ]
  }
}
```

### Business Logic / Notes

- Cancellation is allowed only from `preparing`.
- No wallet refund is required because funds were not deducted at order creation.
- No available copies were decremented at order creation, so none are restored on cancellation.

## List All Orders

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/admin/orders`
- **Purpose:** List orders newest first, optionally filtered by approval date and status.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Global; no owner restriction

### Request Headers

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`

### URL Parameters

None.

### Query Parameters

**`page`**

- Type: `integer`
- Required: No
- Default: `1`

**`from`**

- Type: `date` (`Y-m-d`)
- Required: No
- Purpose: Include orders approved on or after this date.

**`to`**

- Type: `date` (`Y-m-d`)
- Required: No
- Purpose: Include orders approved on or before this date; must be on or after `from` when both are supplied.

**`status`**

- Type: `string`
- Required: No
- Allowed values: `preparing`, `sent`, `received`, `returned`, `canceled`
- Purpose: Filter by order status.

Fixed page size:

- `per_page`: `10`

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

Paginated `OrderResource` collection. Each item in `data` uses the shared order shape; the user relation is not exposed.

```json
{
  "data": [],
  "links": {
    "first": "http://localhost/api/admin/orders?page=1",
    "last": "http://localhost/api/admin/orders?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": null,
    "last_page": 1,
    "links": [],
    "path": "http://localhost/api/admin/orders",
    "per_page": 10,
    "to": null,
    "total": 0
  }
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
  - Authenticated account is not an admin.

### Business Logic / Notes

- Query uses `latest()` and loads `user` plus `orderItems.book`; the resource exposes only `items` and nested book data.
- Optional `from` and `to` filters apply to `approved_at`.
- Optional `status` filters by the order status enum.

## Send an Order

### Endpoint Overview

- **Method:** `PATCH`
- **Full path:** `/api/admin/orders/{order}/send`
- **Purpose:** Approve and send a preparing order.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Not applicable

### Request Headers

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`
- `Content-Type` — Not required

### URL Parameters

**`order`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing order ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

```json
{
  "data": {
    "id": 21,
    "status": "sent",
    "total_price": "27.50"
  }
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
- `404 Not Found`
- `422 Unprocessable Content`
  - Status is not `preparing`.
  - User wallet does not exist.
  - Wallet has insufficient balance.
  - A book does not have enough available copies.

Possible error keys:

- `status`
- `wallet`
- `items`

Example status error:

```json
{
  "message": "The given data was invalid.",
  "errors": {
    "status": [
      "Only preparing orders can be sent."
    ]
  }
}
```

### Business Logic / Notes

- The order is locked and processed in a database transaction.
- Only `preparing` orders can be sent.
- The user's wallet is locked and must exist.
- The wallet is decremented by `order.total_price`.
- `paid_amount` is set to the lesser of the wallet's available balance before deduction and the order total. The full order total is still deducted.
- Each line item's quantity is decremented from the corresponding book's `available_copies`.
- `approved_at` is set to the current time.
- `due_date` is set to the current time plus `borrow_days`.
- Status changes to `sent`.
- If any check or update fails, the transaction is rolled back.

## Mark an Order as Received

### Endpoint Overview

- **Method:** `PATCH`
- **Full path:** `/api/admin/orders/{order}/receive`
- **Purpose:** Mark a sent order as received.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Not applicable

### Request Headers

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`
- `Content-Type` — Not required

### URL Parameters

**`order`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing order ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

```json
{
  "data": {
    "id": 21,
    "status": "received",
    "total_price": "27.50"
  }
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
- `404 Not Found`
- `422 Unprocessable Content`
  - Status is not `sent`.

Example:

```json
{
  "message": "The given data was invalid.",
  "errors": {
    "status": [
      "Only sent orders can be marked as received."
    ]
  }
}
```

### Business Logic / Notes

- The order must already be `sent`.
- Status changes to `received`.
- This action does not change wallet balance or available copies.

## Return an Order

### Endpoint Overview

- **Method:** `PATCH`
- **Full path:** `/api/admin/orders/{order}/return`
- **Purpose:** Mark a received order as returned and restore available copies.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Not applicable

### Request Headers

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`
- `Content-Type` — Not required

### URL Parameters

**`order`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing order ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

```json
{
  "data": {
    "id": 21,
    "status": "returned",
    "total_price": "27.50"
  }
}
```

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
- `404 Not Found`
- `422 Unprocessable Content`
  - Status is not `received`.
  - The order has no items.

Example status error:

```json
{
  "message": "The given data was invalid.",
  "errors": {
    "status": [
      "Only received orders can be returned."
    ]
  }
}
```

### Business Logic / Notes

- The order must be `received`.
- Each order item's quantity is incremented back into the matching book's `available_copies`.
- `returned_at` is set to the current time.
- Status changes to `returned`.
- No wallet refund is implemented.

---

# Users and Wallets

## List Users

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/admin/users`
- **Purpose:** List regular users and their wallet balances.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Global list

### Request Headers

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`

### URL Parameters

None.

### Query Parameters

**`page`**

- Type: `integer`
- Required: No
- Default: `1`

**`search`**

- Type: `string`
- Required: No
- Purpose: Match a substring of the user's name.

Fixed page size:

- `per_page`: `10`

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

```json
{
  "data": [
    {
      "id": 7,
      "name": "Jane Smith",
      "username": "jane_smith",
      "phone": "+963991234567",
      "address": "Damascus, Syria",
      "phone_verified_at": "2026-12-06T00:00:00.000000Z",
      "balance": "125.50"
    }
  ],
  "links": {
    "first": "http://localhost/api/admin/users?page=1",
    "last": "http://localhost/api/admin/users?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [],
    "path": "http://localhost/api/admin/users",
    "per_page": 10,
    "to": 1,
    "total": 1
  }
}
```

Each user field:

- `id`: `integer`
- `name`: `string`
- `username`: `string`
- `phone`: `string`
- `address`: `string|null`
- `phone_verified_at`: date-time string or `null`
- `balance`: decimal value or `null`

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`

### Business Logic / Notes

- Only records whose role is `user` are included.
- Admin users are excluded.
- Users are sorted newest first.
- The query loads each user's wallet.

## Get a User

### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/admin/users/{user}`
- **Purpose:** Return one user and their wallet balance.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Not applicable

### Request Headers

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`

### URL Parameters

**`user`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing user ID.

### Query Parameters

None.

### Request Body

None.

### Successful Response

- **Status:** `200 OK`

The route returns `new UserResource`, which is wrapped under `data`.

```json
{
  "data": {
    "id": 7,
    "name": "Jane Smith",
    "username": "jane_smith",
    "phone": "+963991234567",
    "address": "Damascus, Syria",
    "phone_verified_at": "2026-12-06T00:00:00.000000Z",
    "balance": "125.50"
  }
}
```

Response fields are:

- `data.id`: `integer`
- `data.name`: `string`
- `data.username`: `string`
- `data.phone`: `string`
- `data.address`: `string|null`
- `data.phone_verified_at`: date-time string or `null`
- `data.balance`: decimal value or `null`

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
- `404 Not Found`

### Business Logic / Notes

- The route loads the wallet relationship.
- It is not restricted to regular users in the controller, despite the route being under the admin prefix.
- It can route-bind an admin, in which case `balance` should be `null` because admins are not given wallets.

## Add Funds to a User Wallet

### Endpoint Overview

- **Method:** `PATCH`
- **Full path:** `/api/admin/users/{user}/wallet`
- **Purpose:** Add a positive amount to a user's wallet balance.
- **Success status:** `200 OK`

### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`
- **Ownership:** Not applicable

### Request Headers

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`
- `Content-Type: application/json`

### URL Parameters

**`user`**

- Type: `integer`
- Required: Yes
- Source: Route model binding
- Purpose: Existing user ID.

### Query Parameters

None.

### Request Body

**`amount`**

- Type: `number`
- Required: Yes
- Rules: `required`, `numeric`, `gt:0`, maximum two decimal places, `max:99999999.99`
- Purpose: Positive wallet credit.

The application also rejects a final balance greater than `99,999,999.99`.

### JSON Request Example

```json
{
  "amount": 150.75
}
```

### Successful Response

- **Status:** `200 OK`

```json
{
  "message": "Wallet funded successfully.",
  "wallet": {
    "id": 3,
    "user_id": 7,
    "balance": "276.25",
    "created_at": "2026-12-06T00:00:00.000000Z",
    "updated_at": "2026-12-06T02:00:00.000000Z"
  }
}
```

Response fields:

- `message`: `string`
- `wallet.id`: `integer`
- `wallet.user_id`: `integer`
- `wallet.balance`: decimal value
- `wallet.created_at`: date-time string
- `wallet.updated_at`: date-time string

### Error Responses

- `401 Unauthenticated`
- `403 Forbidden`
- `404 Not Found`
  - The target user does not exist or does not have a wallet.
- `422 Unprocessable Content`
  - Missing amount.
  - Amount is not numeric.
  - Amount is zero or negative.
  - Amount has more than two decimal places.
  - Amount exceeds the allowed maximum.
  - Final balance would exceed `99,999,999.99`.

Example balance-limit error:

```json
{
  "message": "The given data was invalid.",
  "errors": {
    "amount": [
      "The wallet balance cannot exceed 99,999,999.99."
    ]
  }
}
```

### Business Logic / Notes

- The wallet is locked and updated inside a database transaction.
- The amount is incremented only after the maximum-balance check passes.
- After crediting the wallet, the credited amount is applied to the user's oldest unpaid orders in `sent`, `received`, or `returned` status, ordered by approval time and then ID. Each order's `paid_amount` is increased up to its remaining amount.
- This updates order payment tracking without deducting the allocation from the wallet again; the credited amount remains in the wallet balance.
- If the credit exceeds the outstanding amounts on eligible orders, the excess remains in the wallet.
- No endpoint or wallet-service implementation refunds a wallet on cancellation or return.

---

## Dashboard

### Get Dashboard Statistics

#### Endpoint Overview

- **Method:** `GET`
- **Full path:** `/api/admin/dashboard`
- **Purpose:** Return library usage and borrowing statistics.
- **Success status:** `200 OK`

#### Access Permissions

- **Role:** Admin
- **Authentication:** Required
- **Middleware:** `auth:sanctum`, `EnsurePhoneIsVerified`, `EnsureUserIsAdmin`

#### Request Headers

- `Authorization: Bearer <admin-token>`
- `Accept: application/json`

#### Request Parameters

None.

#### Successful Response

```json
{
  "total_users": 12,
  "total_books": 40,
  "currently_borrowed_books": 8,
  "borrowed_books": {
    "this_month": 15,
    "last_month": 11
  },
  "top_borrowed_books_this_month": [
    {
      "id": 3,
      "title_en": "A Sample Book",
      "title_ar": "كتاب تجريبي",
      "total_borrowed": 5
    }
  ],
  "top_borrowers_this_month": [
    {
      "id": 7,
      "name": "Jane Smith",
      "total_borrowed": 4
    }
  ]
}
```

#### Business Logic / Notes

- `total_users` counts regular users; `total_books` counts all book records.
- `currently_borrowed_books` counts copies on `sent` and `received` orders.
- Monthly borrowed counts and rankings include `sent`, `received`, and `returned` orders, grouped by the order's `approved_at` date.
- The response includes up to three top books and two top borrowers for the current month.

#### Error Responses

- `401 Unauthenticated`
- `403 Forbidden` when the authenticated account is not an admin.

# Shared Response Formats

## Validation Error

HTTP `422`.

```json
{
  "message": "The given data was invalid.",
  "errors": {
    "field_name": [
      "Validation message."
    ]
  }
}
```

Nested item validation uses keys such as:

- `items`
- `items.0.book_id`
- `items.0.quantity`

## Authentication Error

HTTP `401`.

```json
{
  "message": "Unauthenticated."
}
```

## Admin Middleware Error

HTTP `403`.

```json
{
  "message": "Unauthorized. Admin access required."
}
```

## Borrower Middleware Error

HTTP `403`.

```json
{
  "message": "Unauthorized. Borrower access required."
}
```

## Policy Error

HTTP `403`.

```json
{
  "message": "This action is unauthorized."
}
```

## Conflict Error

HTTP `409`.

```json
{
  "message": "Conflict description."
}
```

## Not Found Error

HTTP `404`.

The exact JSON response is framework/database dependent.

## Raw Paginator Shape

Endpoints that return raw Laravel paginators use:

- `current_page`: `integer`
- `data`: `array`
- `first_page_url`: `string|null`
- `from`: `integer|null`
- `last_page`: `integer`
- `last_page_url`: `string|null`
- `links`: `array`
- `next_page_url`: `string|null`
- `path`: `string`
- `per_page`: `integer`
- `prev_page_url`: `string|null`
- `to`: `integer|null`
- `total`: `integer`

Paginated API resource collections instead return `data`, `links`, and `meta`; the resource fields are described in the corresponding endpoint section.

## Category Shape

Category resources use:

- `id`: `integer`
- `name_ar`: `string`
- `name_en`: `string`
- `books`: array when the category resource includes a loaded `books` relation

## OrderResource Shape

Single-order endpoints wrap this resource in `data`. Order list endpoints return an array of these resources under `data`, with pagination in `links` and `meta`.

- `id`: `integer`
- `user_id`: `integer`
- `due_date`: date-time string or `null`
- `borrow_days`: `integer`
- `approved_at`: date-time string or `null`
- `returned_at`: date-time string or `null`
- `created_at`: date-time string
- `delivery_address`: `string`
- `status`: `preparing`, `sent`, `received`, `returned`, or `canceled`
- `total_price`: decimal value
- `paid_amount`: decimal value
- `remaining_amount`: decimal string with two decimal places; never below zero
- `payment_status`: `unpaid`, `partially_paid`, or `paid`
- `items`: `OrderItemResource` array when the order items are loaded

The resource does not return `updated_at`, `reminder_sent_at`, or `user`, even when the user relation is loaded.

## OrderItemResource Shape

- `id`: `integer`
- `book_id`: `integer`
- `quantity`: `integer`
- `item_price`: decimal value
- `book`: raw Book object when loaded

Order action response snippets show only selected fields for brevity; the full response contains the fields above, including `items` when loaded.

## Raw User Shape

- `id`: `integer`
- `name`: `string`
- `username`: `string`
- `phone`: `string`
- `role`: `user` or `admin`
- `address`: `string|null`
- `language`: `string`
- `phone_verified_at`: date-time string or `null`
- `created_at`: date-time string
- `updated_at`: date-time string

`password` and `remember_token` are hidden.

---

# Implementation Issues

1. **Order cancellation has no financial or copy side effects.** A preparing order has not yet deducted wallet funds or available copies, so canceling it only changes status.
2. **Receive does not validate copies or wallet state.** It only requires status `sent`.
3. **Return does not refund the wallet or enforce return timing.** It restores available copies and sets `returned_at`, but it does not check `due_date`.
4. **No end-user endpoint is implemented to mark an order as received.** The receive route is admin-only.
5. **Admin login returns a raw User model, while public registration and regular-user login return `UserResource`.** `/api/me` and user-list/detail endpoints also use `UserResource`.
6. **Decimal fields are not universally cast.** Number-versus-string output is database-driver dependent.
7. **Delete does not delete a book.** It leaves the row and image, zeroes the copy counters, and the record remains publicly visible.
8. **The update copy count can increase available copies past `total_copies` consistency rules.** Negative changes cannot go below zero, but positive changes add equally to both counters.
9. **Wallet maximum balance is duplicated.** Validation allows `99999999.99`, and the service independently rejects balances above `99999999.99`.
10. **The wallet service amount parameter is `float`.** Extremely precise decimal input may be affected by floating-point or decimal serialization behavior.
11. **Admin user detail is not restricted to regular users.** `/api/admin/users/{user}` can route-bind an admin even though the user list excludes admins.
12. **Unused imports are present.** `StoreBookRequest` imports `TextInLanguage`, and `UserPolicy` imports a nonexistent `BorrowingOrder` model. They do not affect the inspected routes.
