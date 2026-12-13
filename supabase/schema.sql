-- LIFE BLOOD NETWORK: initial Supabase schema
-- Run in Supabase SQL Editor only after reviewing the policies.
create extension if not exists pgcrypto;

create type public.member_role as enum ('member','moderator','admin');
create type public.request_status as enum ('open','accepted','in_progress','completed','cancelled');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null check (char_length(full_name) between 2 and 100),
  phone text unique,
  district text,
  upazila text,
  role public.member_role not null default 'member',
  is_verified boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.donor_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  blood_group text not null check (blood_group in ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
  is_available boolean not null default false,
  consent_public_listing boolean not null default false,
  last_donation_date date,
  updated_at timestamptz not null default now()
);

create table public.blood_requests (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid references public.profiles(id) on delete set null,
  blood_group text not null check (blood_group in ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
  units smallint not null check (units between 1 and 10),
  district text not null,
  upazila text,
  hospital_name text not null,
  needed_at timestamptz not null,
  contact_phone text not null,
  note text,
  status public.request_status not null default 'open',
  verified_at timestamptz,
  verified_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table public.donation_records (
  id uuid primary key default gen_random_uuid(),
  donor_id uuid not null references public.profiles(id) on delete cascade,
  request_id uuid references public.blood_requests(id) on delete set null,
  donated_at date not null,
  verified_by uuid references public.profiles(id),
  verified_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.branches (
  id uuid primary key default gen_random_uuid(),
  division text not null,
  district text not null,
  upazila text,
  branch_name text not null,
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  unique (district, upazila)
);

create index blood_requests_search_idx on public.blood_requests (status, blood_group, district, needed_at);
create index donor_profiles_search_idx on public.donor_profiles (blood_group, is_available, consent_public_listing);

alter table public.profiles enable row level security;
alter table public.donor_profiles enable row level security;
alter table public.blood_requests enable row level security;
alter table public.donation_records enable row level security;
alter table public.branches enable row level security;

-- Members can read/update only their own profile. Admin role must be assigned
-- manually by a trusted operator; never accept role from a public signup form.
create policy "profile read own" on public.profiles for select to authenticated using (auth.uid() = id);
create policy "profile update own" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id and role = 'member');
create policy "donor read own" on public.donor_profiles for select to authenticated using (auth.uid() = user_id);
create policy "donor manage own" on public.donor_profiles for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "request read own" on public.blood_requests for select to authenticated using (auth.uid() = requester_id);
create policy "request create" on public.blood_requests for insert to authenticated with check (auth.uid() = requester_id);
create policy "request update own while open" on public.blood_requests for update to authenticated using (auth.uid() = requester_id and status = 'open') with check (auth.uid() = requester_id);
create policy "donation read own" on public.donation_records for select to authenticated using (auth.uid() = donor_id);
create policy "branches public read" on public.branches for select to anon, authenticated using (is_active = true);

-- No public SELECT policy is created for donor contact details or blood-request
-- contact_phone. Public listing should later be exposed through a reviewed
-- SECURITY INVOKER view that excludes phone numbers and exact addresses.
-- Admin/moderator workflows require a separately reviewed role policy/RPC.
