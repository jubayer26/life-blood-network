# LIFE BLOOD NETWORK

বাংলাদেশভিত্তিক স্বেচ্ছায় রক্তদাতা ও রক্তের আবেদন ব্যবস্থাপনার প্ল্যাটফর্ম।

## Stack
- Next.js 15, React 19, TypeScript
- Tailwind CSS 4
- Supabase Auth + PostgreSQL integration scaffold

## UI routes
- / — Homepage
- /about — About
- /donors — Donor search form
- /request-blood — Blood request form
- /request-board — Request board
- /register — Member registration form
- /login — Sign-in preview
- /member — Member dashboard preview
- /admin — Admin dashboard preview
- /branches — Division and district directory
- /branches/[district] — District landing page
- /branches/[district]/[upazila] — Upazila landing page
- /ranking — Ranking page

## Run locally
1. Install Node.js LTS.
2. Run npm install.
3. Copy .env.example to .env.local.
4. Add Supabase project URL and anon key to .env.local.
5. Run npm run dev and open http://localhost:3000.

Production build: npm run build.

## Supabase setup
1. Create a Supabase project.
2. Open SQL Editor and run supabase/schema.sql.
3. Add project URL and anon/public key to .env.local and Vercel environment variables.
4. Enable and configure your chosen Auth provider.
5. Assign moderator/admin roles manually after verifying each operator.

## Current limitations
- Forms are front-end validation previews. They do not yet submit or persist records.
- Login is a UI preview; Auth screens and session handling still need implementation.
- Donor lookup SQL function is prepared but is not yet called by the UI.
- Request board and ranking do not yet load production records.
- Admin/member dashboards are previews and are not protected by real authorization yet.
- Do not deploy with real personal data until Auth, server-side validation, role policies, audit logging and privacy review are complete.

## Privacy and safety
- Public donor lookup returns only consented, verified donor display names and general areas; it never returns phone numbers.
- Contact details and request contact numbers are not exposed through public table policies.
- Do not store NID or birth registration numbers in public profiles or QR codes.
- Mark donations completed only after verification.
- In medical emergencies, contact the hospital and qualified healthcare providers directly.
