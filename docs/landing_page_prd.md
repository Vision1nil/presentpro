# PresentPro Landing Page + Waitlist PRD

## Summary
Build a high-conversion, privacy-first landing page for **PresentPro**, an iOS app that coaches presentation delivery using **on-device computer vision** (pose + hand tracking) and **speech analysis**, plus **optional post-session LLM coach notes** derived from the transcript. The site’s primary goal is to capture a **waitlist signup** stored in **Supabase**.

This PRD is for a single marketing landing page (plus Privacy/Terms), not the app itself.

---

## Goals
- Convert visitors into waitlist signups with clear, fast messaging.
- Establish trust via explicit privacy guarantees (on-device by default; LLM is opt-in and post-session).
- Capture enough context (use case + coaching focus) to prioritize beta invites.
- Keep the page fast, accessible, and mobile-first.

## Non-goals
- Payments/subscriptions.
- Web-based practice recording or uploading.
- User accounts / login on the website.
- Long-form docs/blog.
- Overpromising roadmap features.

---

## Product positioning (what must be understood within one scroll)
- **Real-time coaching while practicing** (not just recording).
- **Multimodal**: body language + gesture habits + speech habits.
- **Privacy-first**: coaching runs on-device by default; no video/audio upload.
- **Optional LLM coach notes**: transcript is sent to an LLM to generate more specific feedback; **PresentPro does not store the transcript on servers**.
- **Personalized improvement plan**: clear “what to fix next” and drills based on your sessions.

---

## Primary CTA
- “Join the waitlist”

## Secondary CTA (optional)
- “See how it works” (scroll to How it works)
- “Watch demo” (if a lightweight video is available)

---

## Target users
- Students (class presentations, college interviews)
- Competitors (DECA, debate, Model UN)
- Job seekers (interviews, pitches)
- Professionals (meetings, sales, demos)

---

## Information architecture (single page with anchored sections)
1. Sticky header (logo + anchors + CTA)
2. Hero (value prop, bullets, CTA, iPhone visual)
3. Credibility strip (trust badges, no fake logos)
4. Features (4-card grid)
5. How it works (3 steps)
6. Personalized improvement plan (what it includes)
7. Privacy-first + LLM transparency (must be explicit)
8. Who it’s for (persona tiles)
9. FAQ (accordion)
10. Waitlist (form)
11. Footer (contact + privacy/terms + trademark disclaimer)

### Additional pages
- `/privacy` Privacy Policy (simple, accurate)
- `/terms` Terms (simple)

---

## Content requirements (copy guidance)

### Hero headline options
- “Your private, real-time presentation coach.”
- “Practice presentations with instant feedback—on your iPhone.”

### Suggested subhead
“PresentPro uses on-device computer vision and speech recognition to spot delivery habits—body language, gestures, filler words, pace—and give you actionable coaching while you practice.”

### Hero bullets (3–5 max)
- “On-device computer vision + speech coaching”
- “Detects habits: crossed arms, hands in pockets, fidgeting, frozen stance”
- “Speech coaching: filler words, pace, and pauses”
- “Post-session timeline + a personalized improvement plan”
- “Privacy-first: no video/audio upload by default”

---

## LLM coach notes (requirements)
- LLM feedback is **optional**, **opt-in**, and **post-session**.
- Transcript is **sent to the LLM only to generate feedback**.
- Transcript is **not stored on PresentPro servers**.
- UI copy must say: “You can review what’s sent before submitting.”
- Avoid medical/therapy claims; keep language as coaching/communication practice.

Suggested wording block:
“Want deeper feedback? You can opt in to LLM coach notes after a session. We send your transcript (and a small metrics summary) to generate more specific, useful suggestions. PresentPro doesn’t store your transcript on our servers.”

---

## Personalized improvement plan (requirements)
A dedicated section describing the plan the app provides:
- “What to fix next” (ranked top 1–3 focus areas)
- “Drills” (specific exercises for the next practice)
- “Targets” (e.g., reduce filler rate, slower pace band, more open posture time)
- “Progress over time” (trend + streak/time practiced)
- “Session-to-session carryover” (plan updates based on recent sessions)

Clarify:
- Real-time feedback remains deterministic/low-latency.
- The improvement plan can be enhanced by optional LLM coach notes, but core metrics exist regardless.

---

## Animations & motion (UX requirements)
Motion should feel **calm, premium, and performance-safe**. Prefer transform/opacity-based animations and avoid heavy libraries.

### Accessibility
- Respect `prefers-reduced-motion`: disable non-essential motion and parallax.
- Maintain visible focus states for keyboard users (focus ring uses accent color).

### Required motion behaviors
- **Hero entrance:** subtle fade + 6–12px slide-up with stagger (head, subhead, bullets, CTAs).
- **Sticky header:** on scroll, slightly increase background opacity and add a subtle border/shadow.
- **Section reveals:** fade + slight upward motion when sections enter viewport (IntersectionObserver).
- **Cards:** hover lift (2–4px), border brighten, gentle accent glow; same polish for focus states.
- **FAQ accordion:** smooth expand/collapse with chevron rotation; avoid janky height transitions.
- **Waitlist form:** input focus glow; submit loading state; success panel animates in.
- **Hero visual micro-motion (optional):** a very subtle shimmer/parallax on the skeleton motif; disable for reduced motion.

---

## Waitlist form (functional requirements)

### Fields
- Email (required)
- First name (optional)
- “I’m using this for…” dropdown (optional): Student / DECA-Debate / Interview / Pitch / Meetings / Other
- “I want coaching on…” dropdown (optional): Body language / Speech / Both
- Required checkbox: “I agree to the Privacy Policy”
- Optional checkbox: “Email me about beta access + product updates”

### UX behavior
- Inline validation.
- Loading + disabled submit while sending.
- Success confirmation state (“You’re on the list.” + next steps).
- After success: optional “Copy link to share” button.

### Anti-spam
- Honeypot input (hidden).
- Rate limiting on backend (or Supabase Edge Function if needed).

---

## Supabase data model (website)
Store signups in Supabase (public insert-only).

### Table: `public.waitlist_signups`
Recommended columns:
- `id uuid primary key default gen_random_uuid()`
- `email text not null` (unique on `lower(email)`)
- `first_name text`
- `use_case text`
- `coaching_focus text`
- `consent_privacy boolean not null default false`
- `consent_marketing boolean not null default false`
- `utm_source text`, `utm_medium text`, `utm_campaign text`, `utm_content text`, `utm_term text`
- `referrer text`
- `created_at timestamptz not null default now()`

### RLS / policy
- Enable RLS.
- Allow `insert` for `anon` and `authenticated` only when `consent_privacy = true`.
- Do not allow `select`/`update`/`delete` from the client.

---

## Theme tokens (match PresentPro app palette)
App palette:
- Accent: `#028A3D`
- Background: `#0D0D0D`
- Text primary: `#F2F2F2`
- Text secondary: `#BFBFBF`
- Neutral: `#666666` (sparingly)

If the builder uses theme slots (Primary/Secondary/Accent/etc.), map as:
- Primary: `#028A3D`
- Primary Text: `#F2F2F2`
- Secondary: `#1A1A1A`
- Secondary Text: `#F2F2F2`
- Accent: `#028A3D`
- Accent Text: `#F2F2F2`
- Background: `#0D0D0D`
- Text: `#F2F2F2`
- Card: `#121212`
- Card Text: `#F2F2F2`
- Popover: `#121212`
- Popover Text: `#F2F2F2`
- Muted: `#1A1A1A`
- Muted Text: `#BFBFBF`
- Destructive: `#B42318`
- Destructive Text: `#F2F2F2`
- Border: `#2A2A2A`
- Input: `#1A1A1A`
- Focus Ring: `#028A3D`
- Chart 1: `#028A3D`
- Chart 2: `#BFBFBF`
- Chart 3: `#666666`
- Chart 4: `#34D399`
- Chart 5: `#A3A3A3`

---

## Acceptance criteria
- Visitor understands “what it is” and “why it’s different” within the hero.
- Waitlist form submits successfully and data lands in Supabase.
- Clear privacy copy: on-device by default; LLM is opt-in post-session; transcript not stored on servers.
- Accessible (keyboard, focus, labels) and fast (no heavy JS).
- Responsive on mobile/tablet/desktop.
