## PRD: Auth Polish + User Dashboard + Navigation + Profile (v0)

### Status
- Owner: PresentPro (iOS)
- Stage: Draft (ready for implementation planning)
- Target: iOS 17+

---

## 1) Summary

Ship a user-facing post-login experience with a polished dark theme, a dashboard home, a top-bar hamburger sidebar navigation, basic stub screens for upcoming practice modes, and a read-only profile screen that displays account info. Also add password visibility toggles with a constraint that only one of the two password fields on sign-up can be visible at a time.

This PRD is intentionally scoped to keep the app shippable and real-time friendly; deeper coaching analytics (transcript summary, scenario scoring) are placeholders for later phases.

---

## 2) Goals / Non-goals

### Goals
- Reduce friction in auth forms (password visibility toggle).
- Establish a coherent “user” app shell: Home + navigation + profile.
- Provide a clear entry point to future coaching features via 4 primary tiles.
- Apply a consistent dark theme using the approved palette.
- Keep UI responsive; avoid heavy work on the main thread.

### Non-goals (for this phase)
- Implement transcript-based end-of-session feedback (placeholder only).
- Implement scenario scoring, timer logic, or feedback engine (placeholder only).
- Implement avatar upload / profile picture (placeholder only).
- Implement gamification (placeholder only).
- Implement profile editing / Supabase write-backs (deferred).
- Change admin gating logic; do not remove existing server-side role gating.

---

## 3) Users & Use cases

### Primary user
- Non-admin (“user” role) who wants to practice presentations and track progress.

### Core use cases
1. User logs in and lands on a visually polished home dashboard.
2. User taps into Real-time Practice (user-facing) to start practicing.
3. User explores “Self Practice”, “Scenario Practice”, and “Improve” pages (v0 stubs).
4. User opens hamburger sidebar to navigate between pages.
5. User edits date of birth in Profile and saves to Supabase.

---

## 4) Information architecture

### Top-level destinations
- Home
- Real-time Practice (user-facing)
- Self Practice (stub)
- Scenario Practice (stub)
- Improve (stub + time practiced + general tips)
- Profile (separated at bottom of sidebar)

### Entry
- Post-login for role == `user` should route to the new user shell (Home + sidebar).
- Admin flow remains as-is.

---

## 5) UX requirements

### Theme (dark palette)
Use these colors consistently across the new shell and auth:
- Accent: `#028A3D`
- Text primary: `#F2F2F2`
- Text secondary: `#BFBFBF`
- Surface/neutral: `#666666` (use sparingly for separators / disabled states)
- Background: `#0D0D0D`

Tokens should live in a centralized theme type (existing `PresentProTheme` can be updated/extended).

### Home (dashboard)
- Shows a top bar with a left hamburger button and a centered title (or title aligned to platform conventions).
- Shows “Welcome, {first name}” under the bar.
- Shows 4 primary tiles in a 2×2 grid (“cube”), clearly labeled:
  - Real-time Practice
  - Self Practice
  - Scenario Practice
  - Improve
- Shows a “Stats” strip beneath tiles:
  - v0: “Time practiced” (derived from local session data if available; otherwise placeholder copy).
  - Reserve layout for future “improving” and gamification.

### Sidebar (hamburger menu)
- Opens from the top bar button.
- Lists the 5 main destinations (Home + 4 feature pages).
- Shows Profile as a distinct bottom item.
- Displays a circular avatar placeholder + user name/email in the sidebar header.
- Remains performant (avoid heavy blur/animation).

### Password visibility toggle
- Sign-in: allow toggling password field visibility.
- Sign-up: allow toggling visibility, but only one of {Password, Confirm password} can be visible at a time.
- Preserve password requirements UI and avoid keyboard jank.

### Real-time Practice (user-facing)
- Must “copy existing functionality” (camera + real-time detection/feedback) but use a redesigned, user-facing layout.
- The first version can be visually simplified but must be stable and privacy-first (on-device).

### Self Practice (stub)
- v0: placeholder that opens the camera experience (or a stub screen that clearly indicates “coming soon” if camera integration is not yet ready to reuse).
- Do not implement transcript summary yet.

### Scenario Practice (stub)
- v0: list of hardcoded scenarios grouped by category (can be a simple list UI).
- Include UI placeholders for timer and scoring/feedback.
- Detailed scoring/timer logic deferred.

### Improve (stub)
- Show time practiced prominently.
- Show general tips (static list).
- Include a prominent “Personalized plan” button/CTA that navigates to a placeholder page (non-functional plan content for now).

### Profile (DOB editable)
Display first name, last name, email, date of birth, and role as read-only. Profile editing and Supabase write-backs are deferred to a later phase.

---

## 6) Data & backend requirements (Supabase)

Deferred for this phase. Profile editing and Supabase write-backs will be tackled later with a safe, RLS-friendly approach (e.g., RPC for DOB-only updates or trigger-enforced column restrictions).

---

## 7) iOS architecture & implementation notes

### App structure
- SwiftUI views with ViewModels.
- Services remain protocol-driven for testability (Supabase service already abstracted via `SupabaseServicing`).
- Avoid heavy/continuous animation behind keyboard and scrolling views.

### Suggested modules (high-level)
- `Features/Auth`: update `AuthField` / new `PasswordField` component for visibility toggles and shared visibility state.
- `Features/Home`: new user dashboard view + view model.
- `Features/Navigation`: sidebar menu and destination routing.
- `Features/Profile`: profile display/edit flow + view model.
- `Features/PracticeUserFacing`: new user-facing practice view that reuses underlying camera/pose pipeline.

### Performance constraints
- No heavy work on main thread during keyboard presentation or navigation transitions.
- Any camera/vision pipeline work stays off the main thread; process every Nth frame if needed.

---

## 8) Metrics / success criteria

### Product success (v0)
- Users can reach all top-level pages via dashboard tiles and sidebar navigation.
- DOB updates succeed and persist to Supabase.
- Password visibility toggles work with correct “only one visible” behavior on sign-up.

### UX/quality bars
- Keyboard appears without noticeable stutter on auth forms.
- Navigation transitions are smooth on a mid-tier device (e.g., iPhone 12-class).

---

## 9) Acceptance criteria (per feature)

### Auth: password visibility
- Sign-in password field supports show/hide.
- Sign-up password + confirm fields support show/hide.
- On sign-up, enabling visibility for one field forces the other to hidden.
- No regression to password requirements validation UI.

### Theme refresh
- New palette applied to: auth screens, home, sidebar, profile, and stub pages.
- Text remains readable (Dynamic Type compatible) and contrast acceptable.

### Home dashboard
- Displays welcome line using user profile.
- 4 tiles navigate to the correct destinations.
- Stats section shows at least “time practiced” or a placeholder.

### Sidebar navigation
- Hamburger opens/closes sidebar.
- Sidebar lists all destinations and navigates correctly.
- Profile is separated at bottom.

### Profile DOB edit
Profile displays user info read-only (name/email/DOB/role).

### Stub pages
- Self Practice: navigable; shows a camera placeholder or camera experience.
- Scenario Practice: navigable; shows hardcoded categories/scenarios with timer/scoring placeholders.
- Improve: navigable; shows time practiced, general tips, and “Personalized plan” placeholder navigation.

---

## 10) Risks & mitigations
- **RLS/security risk** (profile updates): use RPC or trigger-based enforcement so only DOB can be changed.
- **Performance risk** (theme effects): avoid heavy blur/complex blend modes in scrolling/keyboard contexts.
- **Scope creep** (practice/scenarios): keep these as stubs until rules/metrics are finalized in Engine/.

---

## 11) Open questions (deferred but tracked)
- What is the canonical definition of “time practiced” (live session duration vs. active speaking time)?
- Where should hardcoded scenarios live (Swift file vs JSON in bundle) to enable future content updates cleanly?
- What is the desired visual style for the user-facing real-time practice redesign (overlay density, feedback placement)?
