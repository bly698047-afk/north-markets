-- إعدادات أسواق الشمال - مشروع Supabase الحالي
-- نفّذ هذا الملف مرة واحدة في SQL Editor عند إعداد مشروع جديد فقط.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-media','product-media',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true, file_size_limit=5242880, allowed_mime_types=array['image/jpeg','image/png','image/webp'];

drop policy if exists "product_media_public_read" on storage.objects;
create policy "product_media_public_read" on storage.objects for select to anon, authenticated using (bucket_id = 'product-media');

drop policy if exists "product_media_owner_upload" on storage.objects;
create policy "product_media_owner_upload" on storage.objects for insert to authenticated
with check (bucket_id = 'product-media' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "product_media_owner_update" on storage.objects;
create policy "product_media_owner_update" on storage.objects for update to authenticated
using (bucket_id = 'product-media' and (storage.foldername(name))[1] = (select auth.uid())::text)
with check (bucket_id = 'product-media' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "product_media_owner_delete" on storage.objects;
create policy "product_media_owner_delete" on storage.objects for delete to authenticated
using (bucket_id = 'product-media' and ((storage.foldername(name))[1] = (select auth.uid())::text or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin'));

-- صلاحيات الإدارة تُمنح فقط من app_metadata؛ لا تستخدم user_metadata لهذه الصلاحية.
drop policy if exists "admin_manage_profiles" on public.profiles;
create policy "admin_manage_profiles" on public.profiles for all to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "admin_manage_regions" on public.regions;
create policy "admin_manage_regions" on public.regions for all to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "admin_manage_categories" on public.categories;
create policy "admin_manage_categories" on public.categories for all to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "admin_manage_stores" on public.stores;
create policy "admin_manage_stores" on public.stores for all to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "admin_manage_products" on public.products;
create policy "admin_manage_products" on public.products for all to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "admin_manage_product_images" on public.product_images;
create policy "admin_manage_product_images" on public.product_images for all to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "admin_manage_offers" on public.offers;
create policy "admin_manage_offers" on public.offers for all to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create index if not exists offers_product_id_idx on public.offers(product_id);
create index if not exists stores_category_id_idx on public.stores(category_id);

-- أوقفنا تحديثات المالك المباشرة للحالة حتى لا يستطيع المتجر نشر نفسه دون مراجعة الإدارة.
drop policy if exists "stores_owner_update" on public.stores;
drop policy if exists "products_owner_update" on public.products;
drop policy if exists "offers_owner_update" on public.offers;
