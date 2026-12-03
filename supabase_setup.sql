-- Sổ Kho Xuất Hàng — thiết lập Supabase. Dán toàn bộ vào SQL Editor rồi bấm Run.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'user' check (role in ('admin','user'))
);

create table if not exists public.app_state (
  id int primary key check (id = 1),
  data jsonb not null default '{}'::jsonb,
  version int not null default 0,
  updated_by uuid,
  updated_at timestamptz not null default now()
);
insert into public.app_state(id) values (1) on conflict do nothing;

alter table public.profiles enable row level security;
alter table public.app_state enable row level security;

create or replace function public.is_admin()
returns boolean language sql security definer set search_path = public stable as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

drop policy if exists profiles_select on public.profiles;
create policy profiles_select on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());
drop policy if exists profiles_update on public.profiles;
create policy profiles_update on public.profiles for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists state_select on public.app_state;
create policy state_select on public.app_state for select to authenticated using (true);
drop policy if exists state_insert on public.app_state;
create policy state_insert on public.app_state for insert to authenticated with check (public.is_admin());
drop policy if exists state_update on public.app_state;
create policy state_update on public.app_state for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Tài khoản đầu tiên đăng ký = Admin, các tài khoản sau = User
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles(id, email, role)
  values (new.id, new.email,
    case when exists (select 1 from public.profiles) then 'user' else 'admin' end);
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Không cho gỡ Admin cuối cùng
create or replace function public.keep_one_admin()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if old.role = 'admin' and new.role <> 'admin'
     and not exists (select 1 from public.profiles where role = 'admin' and id <> old.id) then
    raise exception 'Phải còn ít nhất một Admin';
  end if;
  return new;
end $$;
drop trigger if exists keep_one_admin_trg on public.profiles;
create trigger keep_one_admin_trg before update on public.profiles
  for each row execute function public.keep_one_admin();

-- Nếu bạn đã có tài khoản trước khi chạy file này, chạy thêm 2 dòng sau (thay email của bạn):
-- insert into public.profiles(id,email,role) select id,email,'user' from auth.users on conflict do nothing;
-- update public.profiles set role='admin' where email='email-cua-ban@gmail.com';
