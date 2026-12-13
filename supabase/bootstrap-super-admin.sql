-- Run after creating the Supabase Auth user with this email and a strong password.
-- Keep this bootstrap private; never grant this role through public signup.
update public.profiles p
set role = 'super_admin',
    managed_branch_id = null,
    updated_at = now()
from auth.users u
where p.id = u.id
  and lower(u.email) = lower('cyberhexo426@gmail.com');

-- Verify the account has the expected role:
select u.id, u.email, p.role
from auth.users u
join public.profiles p on p.id = u.id
where lower(u.email) = lower('cyberhexo426@gmail.com');
