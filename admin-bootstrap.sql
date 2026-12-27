-- نفّذ هذا الأمر مرة واحدة فقط بعد إنشاء حساب المسؤول من واجهة الموقع.
-- استبدل البريد بالبريد الذي سجّلت به حساب المسؤول.
-- لا تستخدم بيانات مستخدم آخر ولا تمنح صلاحية الإدارة لحساب عام.
update auth.users
set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
where lower(email) = lower('PUT-ADMIN-EMAIL-HERE');

insert into public.profiles (id, full_name, role)
select id, coalesce(raw_user_meta_data->>'full_name', 'مدير المنصة'), 'admin'
from auth.users
where lower(email) = lower('PUT-ADMIN-EMAIL-HERE')
on conflict (id) do update set role = 'admin';

-- سجّل الخروج ثم الدخول من جديد حتى يحمل الحساب مطالبة app_metadata الجديدة.
