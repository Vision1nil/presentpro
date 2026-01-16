# Supabase Setup (v0 Auth)

This project uses Supabase for **email/password** auth (v0). Apple sign-in can be added later.

## 1) Fill local config

- Copy `.env.example` → `.env` and fill values.
- Copy `PresentPro/Config/Secrets.xcconfig.example` → `PresentPro/Config/Secrets.xcconfig` and fill values (Xcode reads this; the app does **not** read `.env` at runtime).
  - In `.xcconfig`, `//` starts a comment, so don’t write `https://...` literally. Use `https:$(PP_SLASH)$(PP_SLASH)...` as shown in the example file.

### Where to get Supabase values

In Supabase Dashboard:
- **Project ref**: found in your project URL (`https://<ref>.supabase.co`) or `Settings -> General`.
- `Settings -> API`:
  - **Project URL** → `SUPABASE_URL`
  - `API Keys` tab:
    - **Publishable key** (`sb_publishable_...`) → `SUPABASE_PUBLISHABLE_KEY` (recommended for iOS)
    - Optional: legacy `anon` JWT key → `SUPABASE_ANON_KEY` (still works)
    - Optional: secret key (`sb_secret_...`) → `SUPABASE_SECRET_KEY` (server-only)
    - Optional: legacy `service_role` JWT key → `SUPABASE_SERVICE_ROLE_KEY` (server-only)

Other values:
- `Settings -> Database` → reset/view **database password** → `SUPABASE_DB_PASSWORD` (used for CLI tooling).
- Supabase account settings (not project): create a **Personal Access Token** → `SUPABASE_ACCESS_TOKEN` (optional; you can also just run `supabase login`).

## 2) Enable email/password auth

Supabase Dashboard:
- `Authentication -> Providers -> Email`
  - Enable **Email** provider.
  - Decide on email confirmations (on/off) for v0.

## 3) Enable Sign in with Apple (later)

### Apple Developer (one-time)
- Ensure your app bundle id matches `PresentPro` (`com.example.PresentPro`).
- In Xcode, add capability: `Signing & Capabilities -> Sign In with Apple`.

Supabase Dashboard:
- `Authentication -> Providers -> Apple` → enable.

For **native iOS Sign in with Apple**, Supabase primarily needs:
- `Client IDs`: include your iOS bundle id (you already have `com.example.PresentPro`).

The **Secret Key / callback URL** section is for **web OAuth** flows (Sign in with Apple JS / web). You typically do **not** need an Apple OAuth secret key for native iOS sign-in.

Important Apple behavior:
- Apple only provides the user’s email/name on the **first** authorization. Store it in `profiles` on first login.

If you later add a **web** sign-in flow, you’ll need to configure the callback URL in Apple Developer:
- `https://<ref>.supabase.co/auth/v1/callback`

## 4) Supabase CLI (optional, for SQL + migrations)

You can apply schema changes (like `profiles` table + RLS) either:
- In Dashboard: `SQL Editor`, or
- Via CLI migrations (recommended once we start syncing server-side data)

For the `profiles` table + trigger used by this app, use `docs/profiles_trigger.md`.

Typical CLI flow:
- Install Supabase CLI (Homebrew recommended):
  - `brew install supabase/tap/supabase`
- Login: `supabase login` (or `supabase login --token $SUPABASE_ACCESS_TOKEN`)
- Link: `supabase link --project-ref $SUPABASE_PROJECT_REF`
- Create migration: `supabase migration new create_profiles`
- Add SQL, then push: `supabase db push`

## Can I enable providers / run SQL via CLI?

- **Run SQL / migrations**: yes (via migrations + `supabase db push`, or Dashboard SQL editor).
- **Enable auth providers (Apple, etc.)**: typically done in the Dashboard. Some project settings can be automated via Supabase Management APIs, but it’s not the normal Supabase CLI workflow.
