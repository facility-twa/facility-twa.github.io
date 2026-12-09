-- FAC Daily Check TWA : ตารางเก็บผลการตรวจแต่ละรอบ (1 แถว = 1 รอบ)
create table if not exists public.daily_checks (
  id              uuid primary key default gen_random_uuid(),
  client_id       uuid not null unique,          -- กันส่งซ้ำตอนเน็ตหลุดแล้วส่งใหม่
  created_at      timestamptz not null default now(),
  check_date      date not null,
  shift           text not null check (shift in ('Shift A','Shift B')),
  check_time      text,
  inspector       text not null,
  abnormal_count  int  not null default 0,
  warning_count   int  not null default 0,
  pue_calc        numeric,
  pue_bas         numeric,
  remark          text,
  data            jsonb not null,                -- ค่าทุกช่อง เช่น {"emdb1.v.0":"390", ...}
  issues          jsonb not null default '[]'::jsonb
);

create index if not exists daily_checks_date_idx on public.daily_checks (check_date desc, shift);

alter table public.daily_checks enable row level security;

-- หน้าฟอร์มส่งข้อมูลเข้าได้อย่างเดียว (ใช้ anon key) อ่าน/แก้/ลบไม่ได้
drop policy if exists "form can insert" on public.daily_checks;
create policy "form can insert" on public.daily_checks
  for insert to anon, authenticated with check (true);

-- อ่านได้เฉพาะผู้ใช้ที่ login ใน Supabase (เช่น หัวหน้างาน / dashboard)
drop policy if exists "signed-in can read" on public.daily_checks;
create policy "signed-in can read" on public.daily_checks
  for select to authenticated using (true);

-- สิทธิ์ของ role (โปรเจกต์ Supabase รุ่นใหม่ไม่ให้สิทธิ์อัตโนมัติ)
grant insert on public.daily_checks to anon, authenticated;
grant select on public.daily_checks to authenticated;

-- ===== ประวัติมิเตอร์น้ำ (บันทึกอัตโนมัติจากรายงาน) =====
create table if not exists public.water_readings (
  id uuid primary key default gen_random_uuid(),
  daily_check_id uuid references public.daily_checks(id) on delete cascade,
  read_date date not null, read_time text, meter numeric not null, shift text,
  created_at timestamptz not null default now());
create index if not exists water_readings_order_idx on public.water_readings (read_date desc, read_time desc);
alter table public.water_readings enable row level security;
drop policy if exists "anyone can read water" on public.water_readings;
create policy "anyone can read water" on public.water_readings for select to anon, authenticated using (true);
grant select on public.water_readings to anon, authenticated;
create or replace function public.copy_water_reading() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if coalesce(new.data->>'water.m','') ~ '^[0-9]+(\.[0-9]+)?$' then
    insert into public.water_readings (daily_check_id, read_date, read_time, meter, shift)
    values (new.id, new.check_date, nullif(new.data->>'water.time',''), (new.data->>'water.m')::numeric, new.shift);
  end if;
  return new;
end $$;
revoke execute on function public.copy_water_reading() from public, anon, authenticated;
drop trigger if exists daily_checks_water on public.daily_checks;
create trigger daily_checks_water after insert on public.daily_checks for each row execute function public.copy_water_reading();


-- ===== Dashboard: เฉพาะอีเมลที่อยู่ในรายชื่อเท่านั้นที่อ่านรายงานได้ =====
create table if not exists public.dashboard_viewers (email text primary key, added_at timestamptz not null default now());
alter table public.dashboard_viewers enable row level security;
drop policy if exists "see own viewer row" on public.dashboard_viewers;
create policy "see own viewer row" on public.dashboard_viewers for select to authenticated
  using (lower(email) = lower(coalesce((select auth.jwt()->>'email'),'')));
grant select on public.dashboard_viewers to authenticated;
drop policy if exists "signed-in can read" on public.daily_checks;
drop policy if exists "viewers can read" on public.daily_checks;
create policy "viewers can read" on public.daily_checks for select to authenticated
  using (exists (select 1 from public.dashboard_viewers v where lower(v.email) = lower(coalesce((select auth.jwt()->>'email'),''))));
create or replace function public.is_dashboard_viewer() returns boolean
language sql stable security invoker set search_path = '' as $$
  select exists (select 1 from public.dashboard_viewers v where lower(v.email) = lower(coalesce((select auth.jwt()->>'email'),'')));
$$;
revoke execute on function public.is_dashboard_viewer() from public, anon;
grant execute on function public.is_dashboard_viewer() to authenticated;
-- เพิ่มผู้มีสิทธิ์: insert into public.dashboard_viewers (email) values ('name@company.com');
