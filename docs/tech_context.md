# Tech Context (Base Setup)

This doc captures the baseline technical context for PresentPro so future work (auth, Supabase, packages, build config) doesn’t accidentally break the project.

## Product / Architecture Constraints

- Privacy-first: real-time coaching stays on-device; uploads (if any) are opt-in and post-session.
- SwiftUI UI with ViewModels; services for Camera/Pose/Speech/Gestures; SwiftData for local persistence.
- Do not do heavy work on main thread; keep live coaching deterministic.

## Auth (v0)

- **Required login** before any app access.
- **Email/password only** for v0. Apple Sign-In can be added later.
- Signup fields (collected in-app):
  - `first_name`, `last_name`, `date_of_birth`, `email`, `password`, `confirm password`
- Password policy (client-side):
  - 8+ chars, at least 1 uppercase, 1 lowercase, 1 number, 1 special.

### Routing / Role gating

- Admin gating is **server-side** via `public.profiles.role` (`admin` / `user`).
- Admin promotion is done **manually** in Supabase Table Editor by setting `profiles.role = admin` for the admin email.
- Non-admin users must not access Practice yet; they see a placeholder home.

Key files:
- `PresentPro/AppState/AppSession.swift`
- `PresentPro/AppState/RootView.swift`
- `PresentPro/Views/AdminHomeView.swift`
- `PresentPro/Views/UserHomeView.swift`

## Supabase (Hosted)

### Keys

- iOS must use **publishable key** (`sb_publishable_...`) client-side.
- Never ship elevated keys (`sb_secret_...` / legacy `service_role`) in the iOS app.
- Supabase CLI uses `.env` locally (ignored by git) for things like DB password and access token.

### Database schema (minimum “base setup”)

- Supabase Auth uses `auth.users`.
- App-facing table: `public.profiles`
  - `id uuid` PK (FK → `auth.users.id`)
  - `email text`
  - `first_name text`
  - `last_name text`
  - `date_of_birth date`
  - `role text` default `'user'`
  - `created_at`, `updated_at`

### Triggers / RLS

- A trigger auto-creates `public.profiles` when a new `auth.users` row is inserted.
- RLS:
  - authenticated users can **select their own** profile row (`id = auth.uid()`).
  - updates are intentionally disabled to prevent self-promotion.

Migration source of truth:
- `supabase/migrations/20260114075958_profiles_add_fields_and_trigger.sql`

Docs:
- `docs/profiles_trigger.md`
- `docs/supabase_setup.md`
- `docs/auth_plan.md`

### Supabase CLI notes

- Apply migrations to the linked hosted project with:
  - `supabase db push`
- Most auth provider settings are typically configured in the Supabase Dashboard (not via CLI).

## iOS Configuration / Secrets

### Do not commit secrets

- `.env` is ignored by git.
- `PresentPro/Config/Secrets.xcconfig` is ignored by git.
- Do not hardcode admin passwords or Supabase secret keys in source.

### Where iOS reads Supabase config

- Runtime config is read from `PresentPro/PresentPro-Info.plist`.
- `PresentPro/PresentPro-Info.plist` contains:
  - `SUPABASE_URL = $(SUPABASE_URL)`
  - `SUPABASE_PUBLISHABLE_KEY = $(SUPABASE_PUBLISHABLE_KEY)`
  - `SUPABASE_ANON_KEY = $(SUPABASE_ANON_KEY)`

### `.xcconfig` URL gotcha (important)

Xcode `.xcconfig` treats `//` as a comment, so writing `https://...` will truncate the value.

Use the shared slash token defined in:
- `PresentPro/Config/PresentPro.xcconfig` (`PP_SLASH = /`)

In `PresentPro/Config/Secrets.xcconfig`, set:

```xcconfig
SUPABASE_URL = https:$(PP_SLASH)$(PP_SLASH)<your-project-ref>.supabase.co
SUPABASE_PUBLISHABLE_KEY = sb_publishable_...
```

## Packages (SwiftPM)

- Supabase Swift SDK is added via Swift Package Manager:
  - `https://github.com/supabase-community/supabase-swift.git` (pinned to `2.40.0` in `Package.resolved`)

Key file:
- `PresentPro.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`

## Sign-in With Apple (current status)

- Not implemented for v0; entitlement removed to avoid provisioning/profile issues.
- When adding later:
  - Re-add the Xcode capability “Sign in with Apple”.
  - Enable Apple provider in Supabase dashboard.

## Quick Debug Checklist

- Crash “Missing SUPABASE_URL”:
  - Ensure you edited `PresentPro/Config/Secrets.xcconfig` (not the `.example`).
  - Ensure `SUPABASE_URL` doesn’t contain literal `//` (use `PP_SLASH` token).
  - Ensure target uses `PresentPro/PresentPro-Info.plist`.
- User signs in but gets “couldn’t load your profile”:
  - Ensure migration is applied (`supabase db push`).
  - Confirm `public.profiles` exists and RLS policies are in place.

