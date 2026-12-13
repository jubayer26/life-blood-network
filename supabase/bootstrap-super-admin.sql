-- Run only after creating the Auth user in Supabase Dashboard.
-- Create the user with phone +8801321936426, set a strong password there,
-- and mark the phone as confirmed. Never grant this role from public signup.
update public.profiles p
set role = 'super_admin',
    phone = u.phone,
    managed_branch_id = null,
    updated_at = now()
from auth.users u
where p.id = u.id
  and u.phone = '+8801321936426';

-- Verify exactly one account is Super Admin:
select id, phone, role
from public.profiles
where role = 'super_admin';
