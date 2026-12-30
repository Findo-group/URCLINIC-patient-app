# URCLINIC Flutter API handoff

Import the relevant OpenAPI file into Postman. Business dates and appointment times use Kuwait time.

| Flutter app | Contract | Production base URL | Local base URL |
| --- | --- | --- | --- |
| Patient | [patient-v1.yaml](patient-v1.yaml) | https://api.urclinicapp.com/v1 | http://clinic.localhost:8000/v1 |
| Clinic | [clinic-v1.yaml](clinic-v1.yaml) | https://api.urclinicapp.com/v1/clinic | http://clinic.localhost:8000/v1/clinic |

Since 2026-12-28 the API has its own address, `api.urclinicapp.com`. The previous one, `clinics.findosystem.com/v1`, keeps working for builds already installed; new builds must use the new one. Locally the API shares the clinic website's host under `/v1`; the website itself uses `/api`. They do not share sign-in: the apps send a bearer token, the website uses its session cookie.

Both APIs return JSON. Send `Accept: application/json` and optionally `X-Locale: ar` or `en`. The sign-in response provides the token for `Authorization: Bearer <token>`. Keep the token in secure device storage. Clinic and patient tokens are scoped to their respective APIs.

## Patient flow

1. Call `POST /register`. The response `channel` says where the 4-digit code went: `sms`, or `email` while the server has no SMS provider yet. Send the code to `POST /register/verify`. On local development the code is in the Laravel log. A resend is available after 30 seconds and returns a replacement challenge. `civilCountry` (`KW` by default, `SA`, `AE`, `QA`, `BH`, `OM`) decides the length of `civilId`.
2. Use `GET /branches` for the directory, featured adverts and offers. `GET /map` returns published branches and coordinates when present in the saved Maps link. Use the branch and doctor IDs with `GET /branches/{id}/doctors/{doctorId}/times?day=YYYY-MM-DD`.
3. `GET /insurance-companies` names the ids in `Branch.insuranceIds`; filter branches with `GET /branches?insuranceId=`. Patient API image links (`logo`, `photo`, `insidePhotos[].url`, doctor `photo`, advert `image`) are absolute URLs. Send a UUID in `Idempotency-Key` with `POST /appointments`; the optional `note` (up to 250 characters) carries the «أضف التاريخ الطبي» text, and the optional `reportIds` attaches reports already uploaded with `POST /medical-reports` for the same person. Retry a timed-out request with the original UUID and payload. For `409 slot_taken`, refresh availability and ask the patient to pick another time.
   Offers, search and filters: `GET /offers` (live offers of every branch, `branchId[]`/`specialityId[]`/`serviceId[]`, `sort`), `GET /offers/filters`, `GET /search` (typed results: doctor, clinic, speciality, service, with `counts`), `GET /search/filters`. `GET /branches` also takes `emergency`, `hasOffers`, `hasInsurance`, several `insuranceId` and `sort` (`nearest` needs `lat` and `lng`, and adds `distance` in km). `/offers` and `/search` take `clinicId[]` for a whole clinic; every branch and filter entry has its `clinicId`. Departments and services belong to one branch each, so filter lists merge same-name entries into `ids`: send all of them back.
   `GET /appointments` items carry `group` (`upcoming`, `completed`, `cancelled`), the tab they belong to now; use it instead of `status`. An emergency request still `new` after 12 hours counts as `completed`. Filter with `patient` (`me` or a dependant id), `doctorId` and `branchId`; the choices are in `GET /appointments/filters`.
   `GET /appointments` lists emergency requests too (`type: emergency`, statuses `new`, `arrived`, `not_arrived`); read one with `GET /appointments/{id}?type=emergency`. Error codes and what to show for each are in [errors.md](errors.md).
4. For email verification, request the link from `POST /me/email/verification`. After the patient opens the link, reload `GET /me`. For password recovery, accept the emailed token and send it with the new password to `POST /password/reset`.
5. When login returns `409 deletion_pending`, use the returned deadline for the countdown. `POST /account/restore` accepts the same credentials and returns a new token. Previously cancelled bookings stay cancelled. The grace period is 60 days.
4a. **Changing the email or phone** is confirmed with a code on the other registered channel, with no password, for every kind of account. A new phone: `POST /me/phone/challenge` (code by email), then `POST /me/phone/verify`. A new email: `POST /me/email/challenge` (code by SMS to the registered phone), then `PUT /me/email` with the same email, `challenge` and `code`. The email change answers `503 sms_unavailable` until the server has an SMS provider.
4b. **Dependants** need a first name, birth date, gender and relationship. `civilId` can be null. `phone` is the account holder's when the dependant has none.
5a. **Sign in with Google / Apple.** Show both buttons on the log-in and sign-up screens. On iOS, Apple's App Store rule 4.8 requires Sign in with Apple once Google is offered. Sign in with the platform SDK (`google_sign_in`, `sign_in_with_apple`) and send `POST /auth/social` with `provider` and `idToken`. For Apple also send `authorizationCode` and a `nonce`; the token must carry the raw nonce or its SHA-256 hex.
   - `200`: signed in. The body is the same as login.
   - `202 profile_required`: no account yet. Open the sign-up form with the returned email (read-only) and names. Hide the password fields. Send the same person fields as `POST /register` with `signup` to `POST /auth/social/register`. Then verify the phone exactly like a normal sign-up (`/register/verify`, `/register/resend`). The account is created and linked on verify.
   - `409 deletion_pending`: show the restore screen. Restore by sending the same call again with `restore: true`.
   - `409 account_exists`: ask the patient to log in with their email and password.

   Apple gives the name only on the first sign-in, so keep it in the app until sign-up is done. An existing account whose email Google or Apple has verified is linked automatically on its first social sign-in.

   `GET /me` returns `hasPassword` and `signInProviders`. When `hasPassword` is false, setting a password (`PUT /me/password`) and deleting the account (`DELETE /me`) take `provider` + a fresh `idToken` instead of the password. Deleting the account also revokes the Apple grant. The patient can also add a password through "Forgot password?".
6. Fetch `GET /app-settings` for configured contact and policy links. Display available titles and links. A null URL means the operator has yet to supply it.
7. Register or unregister a device with `PUT /device-token` or `DELETE /device-token`. Notification kinds and payloads are listed under `GET /notifications` in the yaml; a push's `reference` `patient-notice:{id}` opens `GET /notifications/{id}`, `GET /notifications/unread-count` feeds the home dot, and `POST /notifications/seen-all` clears it. On a notification, refresh the associated list or fetch appointment details. In-app notices also work while push is unconfigured.

## Clinic flow

1. A new clinic calls `POST /register` (clinic name, email, password) and sees "Your request is under review". Until the admin team approves, `POST /login` answers `403 clinic_pending`, so show that screen again. `POST /password/forgot` emails a reset link to the clinics website. The app may also send the link's email and token with the new password to `POST /password/reset`.
2. Sign in with an approved clinic account. A deleted account inside its grace period also signs in with `account.status` `deleted`. It can only use `GET /me`, `POST`/`DELETE /account/restore-request` and `POST /logout`. When any workspace call answers 403, call `GET /me` to read the current status. Settings edit the clinic name, email and password with `PUT /account/name`, `/account/email` and `/account/password`. A password change keeps this device signed in and signs out the others. Call `GET /bootstrap` for branches, doctors, schedules, appointments, notices, offers and adverts.
3. Keep the selected branch's `updatedAt` value as a string. Send it on mutations to its draft and refresh the workspace on `409 stale`.
4. Publish a complete draft or send a new branch for review. Phone bookings and attendance use the same records as the clinic portal. Register the device token after sign-in and unregister it before logout.
5. Resolve public `/storage/` image paths against the API origin. Patient medical reports download from `GET /medical-reports/{id}` with the bearer token. The id is `patient.reports[].id` (the whole file) or `reports[].id` (attached to this appointment). A patient's `civilId` has 8 to 15 digits by `civilCountry`, and is null for a dependant without one.

## Deployment and delivery

Production is live at https://api.urclinicapp.com/v1 (patient) and https://api.urclinicapp.com/v1/clinic (clinic). Use the local URLs only when running the Laravel project yourself.

The SMS adapter uses `SMS_DELIVERY_URL` and `SMS_DELIVERY_TOKEN`. The configured HTTPS endpoint receives a bearer-authenticated POST with `to`, `message`, `purpose` and `challenge`. A successful response confirms acceptance. Without an adapter, development logs the code. Production emails it when `SMS_EMAIL_FALLBACK=true` (the current setting) and otherwise replies with `503 sms_unavailable`. The email fallback never applies to the code for changing the email: without an adapter that call always answers `503` in production.

Google / Apple sign-in reads these server settings. Until a provider's IDs are set, its calls answer `503 social_unavailable`.
- `GOOGLE_SIGNIN_CLIENT_IDS`: every OAuth client ID the app's ID tokens may be issued to, comma separated (Android, iOS and the web/server client used as `serverClientId`).
- `APPLE_SIGNIN_CLIENT_IDS`: the iOS bundle ID, plus a Services ID if Android uses Apple's web flow.
- `APPLE_TEAM_ID`, `APPLE_SIGNIN_KEY_ID` and `APPLE_SIGNIN_KEY_PATH` (path to the `.p8` "Sign in with Apple" key, outside `public`): needed only to revoke the Apple grant when an account is deleted. Without them, sign-in still works, but the revoke step is skipped.

The push adapter uses `PUSH_DELIVERY_URL` and `PUSH_DELIVERY_TOKEN`. It receives an authenticated POST with the device `token`, `event`, delivery `reference` and `audience`. It must deduplicate retries using `Idempotency-Key`. Use 404 or 410 exclusively for expired or unregistered device tokens. It should direct the app to fetch its updated in-app records. Credentials and provider-specific translation stay on the delivery adapter.

Pushes can also go straight to Firebase Cloud Messaging, and this is used first when it is set: `FIREBASE_CREDENTIALS` is the path of a service account key, outside `public`, from the same Firebase project the apps register with. The title and text are ready to show (patients: their saved language; clinics: Arabic), and `data` holds `event`, `reference` and `audience` as above. A cancelled appointment is `event` `appointment_cancelled`, with the reason in the text. A phone Firebase reports as unregistered is forgotten.

Since 2026-12-27: a phone booking's `birthDate` can be null; a time can be closed with a `reason` and no patient; and a doctor's `about` can be empty in both languages. A doctor's times and leave reach patients as soon as the clinic saves them.

The email verification link opens on the API host. Set `PATIENT_RESET_URL` to an approved Flutter App Link or Universal Link for password recovery. The current email flow includes the reset token as text when that link is unconfigured. Production email delivery uses Laravel's mail transport.
