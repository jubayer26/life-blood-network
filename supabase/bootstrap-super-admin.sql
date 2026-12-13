-- Run this only after your own phone account has been created through /register.
-- Replace the value with your own Bangladesh number in E.164 format, e.g. +8801XXXXXXXXX.
-- Never use a public signup field to grant Super Admin.
update public.profiles
set role = 'super_admin', managed_branch_id = null, updated_at = now()
where id = (select id from auth.users where phone = '+8801XXXXXXXXX');
-- Verify: select id, full_name, role from public.profiles where role = 'super_admin';
