Features to implement:
- visibility button for password input
- create a basic dashboard screen with proper ui configs  - a home screen with a navbar on the top (proper colors) 
- Home screen:
    - welcome name right below nav bar
    - 4 buttons in a sort of a cube with it taking to 4 different features - one practice with real time feedback (so this only takes to the camera with detection and nothing else); another button being for practice with realtime feedback AND transcript based end of practice feedback (so this is both of the features); another button taking you to a place where they can practice with different scenarios that we give them (for now its gonna be deca based); another button taking them to learn how to improve (both user data on how they do in general and general improvements)
    - below this there should be some general  statistic buttons and other things you think should be in here
- Nav bar: 
    - should look good and have a breadcrumb on the left that opens up and you can access all the pages through that too (like the four button content) with these pages (home, realtime prac, self prac, scenarios prac, and improvement tips) should be at the top and then there should be a profile button at the buttom where they can edit their data
- Profile: 
    - pretty self explanatory should be able to edit thier profile. in the menu have a sort of circle icon thing that is like thier pfp which is just a later to add feature but in general profiel should be easily editable etc

- change coloring theme to be with these colors: #028A3D #F2F2F2 #BFBFBF #666666 #0D0D0D - overall should be dark themed
-

---

## Rewritten (clarified draft)

### 1) Auth polish
- Add a password visibility toggle (eye icon) for password inputs on both sign-in and sign-up.
- On sign-up, only allow one of {Password, Confirm password} to be visible at a time (toggling one hides the other).
- Maintain current password requirements UI; keep the keyboard experience smooth.

### 2) Visual theme refresh (dark)
Update the app theme to a dark palette:
- Primary accent: `#028A3D`
- Text (primary): `#F2F2F2`
- Text (secondary): `#BFBFBF`
- Neutral/surface: `#666666`
- Background: `#0D0D0D`

Apply consistently across:
- Navigation chrome (top bar / menu)
- Cards, buttons, form fields
- Icons and text hierarchy

### 3) Home / Dashboard screen (post-login)
Create a home dashboard that includes:
- A top navigation bar.
- A personalized greeting (“Welcome, {first name}”) directly under the nav bar.
- A 2×2 “feature grid” (4 primary tiles) that navigates to:
  1. **Real-time Practice**: user-facing redesign that *copies the existing real-time practice functionality* (camera + real-time detection/feedback only).
  2. **Self Practice (Real-time + Summary)**: for v0, a basic placeholder screen that opens the camera experience; richer transcript-based summaries will be built later.
  3. **Scenario Practice**: for v0, a basic placeholder flow; scenarios are hardcoded. Full scenario system later includes categories, timers, and scoring/feedback.
  4. **Improve**: for v0, show time practiced and a structured “Improve” layout with general tips + a non-functional “Personalized plan” CTA stub.
- Below the grid: a compact “stats” area (v0: time practiced; “improvement”/gamification hooks as placeholders for later).

### 4) Navigation (top bar + menu)
Implement a navigation bar that:
- Looks polished and matches the new theme.
- Has a left control that opens a hamburger sidebar menu from the top bar.
- Menu provides navigation to:
  - Home
  - Real-time Practice
  - Self Practice
  - Scenario Practice
  - Improvement Tips / Improve
  - Profile (as a bottom item, separated from main pages)

### 5) Profile
Provide a profile screen where a user can edit their profile info.
- Include a circular avatar placeholder in the menu/profile header (image upload can be “later”).
- For v0, Profile is read-only (displays account info). Profile editing + Supabase write-backs are deferred.

### Confirmed decisions (from Q&A)
- Password visibility: enabled on sign-in + sign-up; on sign-up, only one password field can be visible at a time.
- Practice access: do not remove existing non-admin gating; instead, create new user-facing practice screens that replicate the underlying functionality with a redesigned UI.
- Navigation: hamburger sidebar opened from the top bar.
- Home stats: start with time practiced; leave room for “improving” and gamification later.
- Self practice + summary: placeholder screen for v0 (camera experience now; summaries later).
- Scenarios: hardcoded scenarios for v0; later add categories, timer, scoring/feedback.
- Improve: show time practiced + general tips; include a non-functional “personalized plan” entry point for now.
- Profile: read-only for v0; editing later (will require safe Supabase/RLS updates).
