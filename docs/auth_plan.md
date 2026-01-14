# Auth + User Features Plan (Phase 0)

## Goals (v0)

- Require login before accessing the app.
- Support **email/password** and **Sign in with Apple**.
- Route **admin** users to the current internal tooling (Practice + Data Collection).
- Route **non-admin** users to a placeholder home for now.
- Keep real-time coaching deterministic and on-device; any uploads happen post-session.

## Key Decisions

- **Auth provider:** Supabase Auth (email/password + Apple).
- **App persistence:** SwiftData for on-device sessions/events/settings.
- **Admin gating:** start with an email allowlist (dev), move to a server-side `role` in `profiles` for production.
- **Transcript storage:** start local; plan + decide cloud storage/sync rules explicitly (see `docs/todo.md`).
- **Email verification:** off for v0.

## App Structure Changes (iOS)

1) Add an app router + auth state
- `PresentPro/AppState/AppSession.swift` (holds auth state, current user, role)
- `PresentPro/AppState/RootView.swift` (switches `AuthFlow` vs `MainFlow`)

2) Add an auth feature area
- `PresentPro/Features/Auth/` (views + view models)
  - `SignInView`, `SignUpView`, `AuthViewModel`
  - `AppleSignInButton` wrapper (AuthenticationServices)

3) Split admin vs user home
- Rename current `HomeView` to `AdminHomeView` (keep “Start Practice” + “Data Collection”).
- Add `UserHomeView` placeholder (e.g., “Start Practice”, “History (coming soon)”).

4) Navigation ownership cleanup
- Ensure **one** `NavigationStack` per flow (avoid nested stacks inside home screens).

## Backend (Minimal “Base Setup”)

Auth-only gets you login/signup, but you still want a small app-facing profile record.

**Tables**
- Supabase-managed `auth.users` (credentials, providers).
- `public.profiles`
  - `id: uuid` (PK, FK → `auth.users.id`)
  - `email: text`
  - `role: text` (`admin`/`user`)
  - `created_at`, `updated_at`

**Policies**
- RLS: users can read/update their own `profiles` row.
- Admin role should come from `profiles.role` (not from app-local secrets).

## Milestones

1) **Routing scaffold (no backend yet)**
- Implement `RootView` + `AppSession`.
- Add placeholder `AuthFlow` and wire admin vs user routing using a local allowlist.

2) **Email/password auth (Supabase)**
- Add Supabase client config via non-committed build config (see “Secrets” below).
- Implement sign up, sign in, sign out, password reset.
- Persist session tokens (Keychain).

3) **Sign in with Apple (Supabase)**
- Add Xcode capability + AuthenticationServices flow.
- Configure Apple provider in Supabase.

4) **Profiles + admin role**
- On first login, ensure `profiles` row exists.
- Fetch `profiles.role` at app start and route to `AdminHomeView` or `UserHomeView`.

5) **Local history (SwiftData)**
- Implement `PracticeSession` (and event models) + `SessionRecorder` actor.
- Scope local data by `userId` so multi-account on one device is clean.

6) **History UI**
- Sessions list + session detail (transcript and metrics, as available).

7) **Paywall (later)**
- StoreKit 2 entitlements + a small `EntitlementService`.
- Optionally mirror entitlements server-side to support cross-device restore and web.

## Secrets / Configuration (Dev)

- `.env` is useful for local scripts, but iOS apps typically use a non-committed `.xcconfig` (recommended).
- Keep Supabase keys and any allowlists out of source control.
- Admin “password” should never be embedded in the app; use it only to sign into the admin account during development.

## What I Need From You (to implement next)

1) Confirm: **Supabase** as the auth backend for v0?
2) Do you want **email verification** enforced at sign-up?
3) For Apple sign-in: do you have an Apple Developer account set up for bundle id `com.harshit.PresentPro`?
4) Admin allowlist: is it just `harshit.agrawal2009@outlook.com` or more emails?
5) Should the app work offline after the first successful login (recommended), or require network every launch?
