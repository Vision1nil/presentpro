# Auth + User Features Plan (Phase 0)

## Goals (v0)

- Require login before accessing the app.
- Support **email/password** (Apple sign-in later).
- Route **admin** users to the current internal tooling (Practice + Data Collection).
- Route **non-admin** users to a placeholder home for now (no Practice access yet).
- Keep real-time coaching deterministic and on-device; any uploads happen post-session.

## Current Status (implemented)

- App router + session state: `PresentPro/AppState/AppSession.swift`, `PresentPro/AppState/RootView.swift`.
- Auth UI (email/password): `PresentPro/Features/Auth/` (`SignInView`, `SignUpView`) with password policy + DOB/name fields.
- Supabase integration: `PresentPro/Services/SupabaseService.swift` using `SUPABASE_PUBLISHABLE_KEY` (fallback `SUPABASE_ANON_KEY`).
- Admin gating: `public.profiles.role` (`admin`/`user`).
- Non-admin home placeholder: `PresentPro/Views/UserHomeView.swift`.

## Backend (minimal “base setup”)

- Supabase Auth handles credentials.
- `public.profiles` stores app-facing profile fields and `role`.
- `public.handle_new_user` trigger auto-creates a `profiles` row at signup.
- RLS allows users to **read their own** `profiles` row; updates are disabled to prevent role escalation.

Implementation: `supabase/migrations/20260114075958_profiles_add_fields_and_trigger.sql` (also documented in `docs/profiles_trigger.md`).

## Secrets / Configuration (dev)

- iOS reads config from `PresentPro/Config/PresentPro.xcconfig` (committed), which optionally includes `PresentPro/Config/Secrets.xcconfig` (gitignored), via build settings → Info.plist keys.
- CLI tooling uses `.env` (gitignored) for `supabase db push` and other local scripts.

## Next Steps

1) Create accounts (email/password), then set the admin role in Supabase:
   - Supabase Dashboard → Table Editor → `profiles` → set `role = admin` for `harshit.agrawal2009@outlook.com`.
2) Add Apple Sign-In (native) once v0 email/password is stable.
3) Add local session history + summary stats UI (SwiftData), then consider cloud sync.
   - Transcript storage needs an explicit retention/deletion + encryption plan (see `docs/todo.md`).
4) Add paywall gating later (StoreKit 2).
