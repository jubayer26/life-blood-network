# LIFE BLOOD NETWORK

বাংলাদেশভিত্তিক স্বেচ্ছায় রক্তদাতা ও রক্তের আবেদন ব্যবস্থাপনার প্ল্যাটফর্ম।

## Technology
- Next.js 15, React 19, TypeScript
- Tailwind CSS 4
- Supabase Auth + PostgreSQL + Row Level Security

## Main pages
- / — Homepage
- /about — About
- /donors — Consent-based verified donor search (Supabase RPC)
- /request-blood — Authenticated blood request form
- /request-board — Public request board without contact details
- /register — Member registration and phone OTP request
- /login — Phone OTP sign-in
- /member — Member profile and donor consent settings
- /admin — Role-checked admin request management
- /branches — Division and district directory
- /branches/[district] — District landing page
- /branches/[district]/[upazila] — Upazila landing page
- /ranking — Aggregate verified donation ranking

## Local setup
1. Install Node.js LTS.
2. Run npm install.
3. Copy .env.example to .env.local.
4. Create a Supabase project and add its URL and anon/public key to .env.local.
5. Run supabase/schema.sql once in the Supabase SQL Editor.
6. Enable Phone authentication and configure an SMS provider in Supabase Auth.
7. Run npm run dev and open http://localhost:3000.

Production build: npm run build.

## Admin setup
New signups always receive the member role. After verifying an operator, assign the role manually from the Supabase SQL Editor. Example:

UPDATE public.profiles SET role = 'admin' WHERE phone = '01XXXXXXXXX';

Do not expose the Supabase service-role key in the browser or commit it to GitHub. Only the public anon key belongs in NEXT_PUBLIC_SUPABASE_ANON_KEY.

## Current integration status
- Donor search calls a consent-filtered RPC that returns only name, blood group and general area, never phone numbers.
- Blood requests require an authenticated user and are stored through Supabase RLS.
- Public request board uses a safe RPC that omits requester identity and contact phone.
- Member dashboard reads the member's own profile and manages donor availability/consent.
- Admin dashboard checks moderator/admin role and updates request status under RLS.
- Ranking shows aggregate verified donation counts by district.
- These features work only after Supabase project configuration, SQL setup and phone OTP provider configuration. They have not been tested against your live Supabase project yet.

## Privacy and safety
- Public donor lookup requires verified profile, availability and explicit public-listing consent.
- Public views never return donor phone numbers or request contact numbers.
- NID and birth registration numbers are not collected in public forms.
- Donation completion must be verified by an authorized operator.
- Do not use real patient data until policies, admin roles, logging and privacy requirements have been reviewed.
- In medical emergencies, contact the hospital and qualified healthcare providers directly.


## Admin portal setup

- Member login: `/login`
- Admin / district / upazila login: `/admin/login`
- Root Super Admin login: `/super-admin/login`
- Only a trusted operator should promote the first Super Admin. After the owner's phone account is registered, use the one-time template in `supabase/bootstrap-super-admin.sql` in the Supabase SQL Editor, replacing the E.164 phone placeholder with the owner's number. Never grant this role from a public signup form.
- Super Admin can create/delete branches and assign district/upazila admins. District and upazila admin data access is scoped by the assigned branch location.
