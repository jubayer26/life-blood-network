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
-- Profile fields are not directly writable by members; trusted functions handle verification.
create policy "donor read own" on public.donor_profiles for select to authenticated using (auth.uid() = user_id);
create policy "donor manage own" on public.donor_profiles for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "request read own" on public.blood_requests for select to authenticated using (auth.uid() = requester_id);
create policy "request create" on public.blood_requests for insert to authenticated with check (auth.uid() = requester_id);
create policy "request update own while open" on public.blood_requests for update to authenticated using (auth.uid() = requester_id and status = 'open') with check (auth.uid() = requester_id and status = 'open');
create policy "donation read own" on public.donation_records for select to authenticated using (auth.uid() = donor_id);
create policy "branches public read" on public.branches for select to anon, authenticated using (is_active = true);

-- No public SELECT policy is created for donor contact details or blood-request
-- contact_phone. Public listing should later be exposed through a reviewed
-- SECURITY INVOKER view that excludes phone numbers and exact addresses.
-- Admin/moderator workflows require a separately reviewed role policy/RPC.


-- Create a profile automatically after Supabase Auth signup. The role is
-- always forced to 'member'; public signup cannot assign admin privileges.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name, phone, district, upazila)
  values (new.id, coalesce(nullif(new.raw_user_meta_data ->> 'full_name', ''), 'New member'), nullif(new.raw_user_meta_data ->> 'phone', ''), nullif(new.raw_user_meta_data ->> 'district', ''), nullif(new.raw_user_meta_data ->> 'upazila', ''));
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

-- Public lookup exposes only consented, verified donors' display name and general area.
create or replace function public.find_available_donors(p_blood_group text,p_district text,p_upazila text default null)
returns table (display_name text,blood_group text,district text,upazila text)
language sql stable security definer set search_path = '' as $$
  select p.full_name,d.blood_group,p.district,p.upazila
  from public.donor_profiles d join public.profiles p on p.id=d.user_id
  where d.blood_group=p_blood_group and p.district=p_district
    and (p_upazila is null or p.upazila=p_upazila)
    and d.is_available=true and d.consent_public_listing=true and p.is_verified=true
  order by p.full_name limit 50;
$$;
grant execute on function public.find_available_donors(text,text,text) to anon,authenticated;

-- Staff role must be assigned manually by a trusted operator.
create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists(select 1 from public.profiles p where p.id=auth.uid() and p.role in ('moderator','admin'));
$$;
create policy "staff read profiles" on public.profiles for select to authenticated using (public.is_staff());
create policy "staff read requests" on public.blood_requests for select to authenticated using (public.is_staff());
create policy "staff update requests" on public.blood_requests for update to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "staff read donations" on public.donation_records for select to authenticated using (public.is_staff());
create policy "staff verify donations" on public.donation_records for insert to authenticated with check (public.is_staff());


-- Public request board omits contact_phone and requester identity.
create or replace function public.list_public_blood_requests()
returns table (id uuid,blood_group text,units smallint,district text,upazila text,hospital_name text,needed_at timestamptz,status public.request_status,created_at timestamptz)
language sql stable security definer set search_path = '' as $$
 select r.id,r.blood_group,r.units,r.district,r.upazila,r.hospital_name,r.needed_at,r.status,r.created_at
 from public.blood_requests r where r.status in ('open','accepted','in_progress') and r.verified_at is not null and r.needed_at >= now() - interval '2 days'
 order by r.needed_at asc limit 100;
$$;
grant execute on function public.list_public_blood_requests() to anon,authenticated;

-- Aggregate ranking avoids publishing personal donor identities.
create or replace function public.get_public_ranking()
returns table (district text,verified_donations bigint)
language sql stable security definer set search_path = '' as $$
 select p.district,count(*)::bigint
 from public.donation_records d join public.profiles p on p.id=d.donor_id
 where d.verified_at is not null and p.district is not null
 group by p.district order by count(*) desc limit 64;
$$;
grant execute on function public.get_public_ranking() to anon,authenticated;


-- Admin-only member review. Phone numbers are intentionally excluded.
create or replace function public.list_admin_members()
returns table (user_id uuid,full_name text,district text,upazila text,is_verified boolean,blood_group text)
language sql stable security definer set search_path = '' as $$
  select p.id,p.full_name,p.district,p.upazila,p.is_verified,d.blood_group
  from public.profiles p left join public.donor_profiles d on d.user_id=p.id
  where public.is_staff()
  order by p.created_at desc limit 200;
$$;
grant execute on function public.list_admin_members() to authenticated;

create or replace function public.set_member_verification(p_user_id uuid,p_verified boolean)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_staff() then
    raise exception 'Staff permission required to verify members';
  end if;
  update public.profiles set is_verified=p_verified,updated_at=now() where id=p_user_id;
  return found;
end;
$$;
grant execute on function public.set_member_verification(uuid,boolean) to authenticated;

create or replace function public.record_verified_donation(p_donor_id uuid,p_donated_at date,p_request_id uuid default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare new_record_id uuid;
begin
  if not public.is_staff() then raise exception 'Staff permission required'; end if;
  insert into public.donation_records(donor_id,request_id,donated_at,verified_by,verified_at)
  values(p_donor_id,p_request_id,p_donated_at,auth.uid(),now())
  returning id into new_record_id;
  update public.donor_profiles set last_donation_date=p_donated_at,updated_at=now() where user_id=p_donor_id;
  return new_record_id;
end;
$$;
grant execute on function public.record_verified_donation(uuid,date,uuid) to authenticated;


-- Hierarchical branch administration: only super_admin can create/delete branches
-- or assign district/upazila administrators.
alter type public.member_role add value if not exists 'super_admin';
alter type public.member_role add value if not exists 'district_admin';
alter type public.member_role add value if not exists 'upazila_admin';

alter table public.profiles
  add column if not exists managed_branch_id uuid references public.branches(id) on delete set null;

create unique index if not exists branches_location_unique_idx
  on public.branches (district, coalesce(upazila, ''));

create or replace function public.is_super_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='super_admin');
$$;

create or replace function public.list_managed_branches()
returns table(id uuid,division text,district text,upazila text,branch_name text,is_active boolean)
language sql stable security definer set search_path = '' as $$
  select b.id,b.division,b.district,b.upazila,b.branch_name,b.is_active
  from public.branches b
  where public.is_super_admin()
  order by b.division,b.district,b.upazila nulls first;
$$;

create or replace function public.create_managed_branch(
  p_division text,p_district text,p_upazila text,p_branch_name text
) returns uuid language plpgsql security definer set search_path = '' as $$
declare v_id uuid;
begin
  if not public.is_super_admin() then raise exception 'Super admin permission required'; end if;
  if nullif(trim(p_division),'') is null or nullif(trim(p_district),'') is null or nullif(trim(p_branch_name),'') is null then
    raise exception 'Division, district and branch name are required';
  end if;
  insert into public.branches(division,district,upazila,branch_name,is_active)
  values(trim(p_division),trim(p_district),nullif(trim(coalesce(p_upazila,'')),''),trim(p_branch_name),true)
  returning id into v_id;
  return v_id;
end;
$$;

create or replace function public.delete_managed_branch(p_branch_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_super_admin() then raise exception 'Super admin permission required'; end if;
  update public.profiles set role='member',managed_branch_id=null,updated_at=now()
    where managed_branch_id=p_branch_id and role in ('district_admin','upazila_admin','moderator','admin');
  delete from public.branches where id=p_branch_id;
  return found;
end;
$$;

create or replace function public.assign_branch_admin(
  p_user_id uuid,p_branch_id uuid,p_role public.member_role
) returns boolean language plpgsql security definer set search_path = '' as $$
declare v_branch public.branches%rowtype;
begin
  if not public.is_super_admin() then raise exception 'Super admin permission required'; end if;
  if p_role not in ('district_admin','upazila_admin') then raise exception 'Only district_admin or upazila_admin can be assigned here'; end if;
  select * into v_branch from public.branches where id=p_branch_id and is_active=true;
  if not found then raise exception 'Active branch not found'; end if;
  if p_role='district_admin' and v_branch.upazila is not null then raise exception 'District admin must be assigned to a district-level branch'; end if;
  if p_role='upazila_admin' and v_branch.upazila is null then raise exception 'Upazila admin must be assigned to an upazila-level branch'; end if;
  update public.profiles set role=p_role,managed_branch_id=p_branch_id,updated_at=now() where id=p_user_id;
  return found;
end;
$$;

create or replace function public.remove_branch_admin(p_user_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_super_admin() then raise exception 'Super admin permission required'; end if;
  update public.profiles set role='member',managed_branch_id=null,updated_at=now()
  where id=p_user_id and role in ('district_admin','upazila_admin');
  return found;
end;
$$;

create or replace function public.list_branch_admin_candidates()
returns table(user_id uuid,full_name text,phone text,district text,upazila text,role public.member_role,managed_branch_id uuid)
language sql stable security definer set search_path = '' as $$
  select p.id,p.full_name,p.phone,p.district,p.upazila,p.role,p.managed_branch_id
  from public.profiles p where public.is_super_admin()
  order by p.created_at desc limit 500;
$$;

grant execute on function public.is_super_admin() to authenticated;
grant execute on function public.list_managed_branches() to authenticated;
grant execute on function public.create_managed_branch(text,text,text,text) to authenticated;
grant execute on function public.delete_managed_branch(uuid) to authenticated;
grant execute on function public.assign_branch_admin(uuid,uuid,public.member_role) to authenticated;
grant execute on function public.remove_branch_admin(uuid) to authenticated;
grant execute on function public.list_branch_admin_candidates() to authenticated;

-- A member cannot promote themselves or change their own branch assignment.
-- Super-admin bootstrap is intentionally a trusted one-time database operation.


-- Remove PostgreSQL's default PUBLIC execution on exposed functions.
-- Re-grant only the reviewed RPCs to their intended caller roles.
revoke execute on all functions in schema public from public, anon;
grant execute on function public.find_available_donors(text,text,text) to anon,authenticated;
grant execute on function public.list_public_blood_requests() to anon,authenticated;
grant execute on function public.get_public_ranking() to anon,authenticated;
grant execute on function public.is_staff() to authenticated;
grant execute on function public.is_super_admin() to authenticated;
grant execute on function public.list_admin_members() to authenticated;
grant execute on function public.set_member_verification(uuid,boolean) to authenticated;
grant execute on function public.record_verified_donation(uuid,date,uuid) to authenticated;
grant execute on function public.list_managed_branches() to authenticated;
grant execute on function public.create_managed_branch(text,text,text,text) to authenticated;
grant execute on function public.delete_managed_branch(uuid) to authenticated;
grant execute on function public.assign_branch_admin(uuid,uuid,public.member_role) to authenticated;
grant execute on function public.remove_branch_admin(uuid) to authenticated;
grant execute on function public.list_branch_admin_candidates() to authenticated;


-- Scope local administrators to their assigned district or upazila.
create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists(select 1 from public.profiles p where p.id=auth.uid()
    and p.role in ('moderator','admin','super_admin','district_admin','upazila_admin'));
$$;

create or replace function public.can_manage_member(p_district text,p_upazila text)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists(
    select 1 from public.profiles p
    left join public.branches b on b.id=p.managed_branch_id
    where p.id=auth.uid() and (
      p.role in ('admin','moderator','super_admin')
      or (p.role='district_admin' and b.district=p_district and b.upazila is null)
      or (p.role='upazila_admin' and b.district=p_district and b.upazila=p_upazila)
    )
  );
$$;

drop policy if exists "staff read profiles" on public.profiles;
create policy "staff read profiles" on public.profiles for select to authenticated
  using (public.can_manage_member(district,upazila));

drop policy if exists "staff read requests" on public.blood_requests;
create policy "staff read requests" on public.blood_requests for select to authenticated
  using (public.can_manage_member(district,upazila));

drop policy if exists "staff update requests" on public.blood_requests;
create policy "staff update requests" on public.blood_requests for update to authenticated
  using (public.can_manage_member(district,upazila))
  with check (public.can_manage_member(district,upazila));

drop policy if exists "staff read donations" on public.donation_records;
create policy "staff read donations" on public.donation_records for select to authenticated
  using (exists(select 1 from public.profiles p where p.id=donor_id and public.can_manage_member(p.district,p.upazila)));

drop policy if exists "staff verify donations" on public.donation_records;
create policy "staff verify donations" on public.donation_records for insert to authenticated
  with check (exists(select 1 from public.profiles p where p.id=donor_id and public.can_manage_member(p.district,p.upazila)));

create or replace function public.list_admin_members()
returns table (user_id uuid,full_name text,district text,upazila text,is_verified boolean,blood_group text)
language sql stable security definer set search_path = '' as $$
  select p.id,p.full_name,p.district,p.upazila,p.is_verified,d.blood_group
  from public.profiles p left join public.donor_profiles d on d.user_id=p.id
  where public.can_manage_member(p.district,p.upazila)
  order by p.created_at desc limit 200;
$$;

create or replace function public.set_member_verification(p_user_id uuid,p_verified boolean)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not exists(select 1 from public.profiles p where p.id=p_user_id and public.can_manage_member(p.district,p.upazila)) then
    raise exception 'You do not manage this member location';
  end if;
  update public.profiles set is_verified=p_verified,updated_at=now() where id=p_user_id;
  return found;
end;
$$;

create or replace function public.record_verified_donation(p_donor_id uuid,p_donated_at date,p_request_id uuid default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare new_record_id uuid;
begin
  if not exists(select 1 from public.profiles p where p.id=p_donor_id and public.can_manage_member(p.district,p.upazila)) then
    raise exception 'You do not manage this donor location';
  end if;
  if not exists(select 1 from public.profiles p where p.id=p_donor_id and p.is_verified=true) then
    raise exception 'Donor must be verified before recording a donation';
  end if;
  insert into public.donation_records(donor_id,request_id,donated_at,verified_by,verified_at)
  values(p_donor_id,p_request_id,p_donated_at,auth.uid(),now())
  returning id into new_record_id;
  update public.donor_profiles set last_donation_date=p_donated_at,updated_at=now() where user_id=p_donor_id;
  return new_record_id;
end;
$$;

revoke execute on function public.can_manage_member(text,text) from public,anon;
grant execute on function public.can_manage_member(text,text) to authenticated;
revoke execute on function public.is_staff() from public,anon;
grant execute on function public.is_staff() to authenticated;
revoke execute on function public.list_admin_members() from public,anon;
grant execute on function public.list_admin_members() to authenticated;
revoke execute on function public.set_member_verification(uuid,boolean) from public,anon;
grant execute on function public.set_member_verification(uuid,boolean) to authenticated;
revoke execute on function public.record_verified_donation(uuid,date,uuid) from public,anon;
grant execute on function public.record_verified_donation(uuid,date,uuid) to authenticated;
