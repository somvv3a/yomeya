-- «يومية» — schema, row level security and example seed data.
-- Run in the Supabase SQL editor (or psql) once per project.

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------- profiles
create table if not exists public.profiles (
  id uuid primary key,
  full_name text not null default '',
  phone text,
  governorate text,
  area text,
  rating_sum int not null default 0,
  rating_count int not null default 0,
  jobs_done int not null default 0,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists profiles_read on public.profiles;
create policy profiles_read on public.profiles
  for select to authenticated using (true);

drop policy if exists profiles_insert on public.profiles;
create policy profiles_insert on public.profiles
  for insert to authenticated with check (id = auth.uid());

drop policy if exists profiles_update on public.profiles;
create policy profiles_update on public.profiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- --------------------------------------------------------------------- jobs
create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  employer_id uuid not null references public.profiles(id) on delete cascade,
  trade text not null,
  title text,
  description text,
  governorate text not null,
  area text not null,
  lat double precision,
  lng double precision,
  work_date date not null,
  pay_amount int not null check (pay_amount > 0),
  pay_unit text not null default 'day',
  workers_needed int not null default 1 check (workers_needed between 1 and 50),
  contact_phone text,
  status text not null default 'open',
  is_example boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists jobs_work_date_idx on public.jobs (work_date desc);
create index if not exists jobs_employer_idx on public.jobs (employer_id);

alter table public.jobs enable row level security;

drop policy if exists jobs_read on public.jobs;
create policy jobs_read on public.jobs
  for select to authenticated using (status <> 'hidden');

drop policy if exists jobs_insert on public.jobs;
create policy jobs_insert on public.jobs
  for insert to authenticated with check (employer_id = auth.uid());

drop policy if exists jobs_update on public.jobs;
create policy jobs_update on public.jobs
  for update to authenticated using (employer_id = auth.uid()) with check (employer_id = auth.uid());

-- ------------------------------------------------------------- applications
create table if not exists public.applications (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete cascade,
  worker_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'ready',
  created_at timestamptz not null default now(),
  unique (job_id, worker_id)
);

create index if not exists applications_job_idx on public.applications (job_id);

alter table public.applications enable row level security;

drop policy if exists applications_read on public.applications;
create policy applications_read on public.applications
  for select to authenticated using (
    worker_id = auth.uid()
    or exists (select 1 from public.jobs j where j.id = job_id and j.employer_id = auth.uid())
  );

drop policy if exists applications_insert on public.applications;
create policy applications_insert on public.applications
  for insert to authenticated with check (worker_id = auth.uid());

drop policy if exists applications_update on public.applications;
create policy applications_update on public.applications
  for update to authenticated using (
    worker_id = auth.uid()
    or exists (select 1 from public.jobs j where j.id = job_id and j.employer_id = auth.uid())
  );

-- ------------------------------------------------------------------ ratings
create table if not exists public.ratings (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete cascade,
  rater_id uuid not null references public.profiles(id) on delete cascade,
  ratee_id uuid not null references public.profiles(id) on delete cascade,
  stars int not null check (stars between 1 and 5),
  comment text,
  created_at timestamptz not null default now(),
  unique (job_id, rater_id, ratee_id)
);

create index if not exists ratings_ratee_idx on public.ratings (ratee_id);

alter table public.ratings enable row level security;

drop policy if exists ratings_read on public.ratings;
create policy ratings_read on public.ratings
  for select to authenticated using (true);

drop policy if exists ratings_insert on public.ratings;
create policy ratings_insert on public.ratings
  for insert to authenticated with check (rater_id = auth.uid() and rater_id <> ratee_id);

-- ------------------------------------------------------------------ reports
create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete cascade,
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  reason text not null,
  created_at timestamptz not null default now()
);

alter table public.reports enable row level security;

drop policy if exists reports_insert on public.reports;
create policy reports_insert on public.reports
  for insert to authenticated with check (reporter_id = auth.uid());

drop policy if exists reports_read on public.reports;
create policy reports_read on public.reports
  for select to authenticated using (reporter_id = auth.uid());

-- ------------------------------------------------------- profile on sign-up
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, phone, governorate, area)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    new.raw_user_meta_data->>'phone',
    new.raw_user_meta_data->>'governorate',
    new.raw_user_meta_data->>'area'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ------------------------------------------------------- rating aggregation
create or replace function public.on_rating_insert()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.profiles
     set rating_sum = rating_sum + new.stars,
         rating_count = rating_count + 1
   where id = new.ratee_id;
  return new;
end;
$$;

drop trigger if exists on_rating_created on public.ratings;
create trigger on_rating_created
  after insert on public.ratings
  for each row execute function public.on_rating_insert();

-- ------------------------------------------------------------ complete job
create or replace function public.complete_job(p_job uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (
    select 1 from public.jobs where id = p_job and employer_id = auth.uid()
  ) then
    raise exception 'not_owner';
  end if;

  update public.jobs set status = 'done' where id = p_job;

  update public.profiles
     set jobs_done = jobs_done + 1
   where id in (
     select worker_id from public.applications
      where job_id = p_job and status = 'accepted'
   );
end;
$$;

-- ------------------------------------------------------------- example data
-- Clearly marked example listings so the board is never empty on first open.
insert into public.profiles (id, full_name, phone, governorate, area, rating_sum, rating_count, jobs_done)
values
  ('11111111-1111-4111-8111-111111111111', 'محمد عبد الرحمن', '01000000001', 'القليوبية', 'بنها', 24, 5, 12),
  ('22222222-2222-4222-8222-222222222222', 'ورشة الأمل للنجارة', '01000000002', 'القاهرة', 'المعادي', 18, 4, 31),
  ('33333333-3333-4333-8333-333333333333', 'حسن السيد - مقاول', '01000000003', 'القاهرة', 'مدينة نصر', 21, 5, 8),
  ('44444444-4444-4444-8444-444444444444', 'أم هدى', '01000000004', 'القليوبية', 'بنها', 15, 3, 5)
on conflict (id) do nothing;

insert into public.jobs
  (id, employer_id, trade, title, description, governorate, area, lat, lng,
   work_date, pay_amount, workers_needed, contact_phone, is_example)
values
  ('a0000001-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'سباك', 'مطلوب سباك لتركيب خلاط وسيفون',
   'شقة في الدور التالت، الأدوات موجودة، الشغل مش محتاج أكتر من ٣ ساعات.',
   'القليوبية', 'بنها', 30.4712, 31.1902, current_date, 450, 1, '01000000001', true),

  ('a0000002-0000-4000-8000-000000000002', '11111111-1111-4111-8111-111111111111',
   'كهربائي', 'كهربائي لتأسيس شقة ٣ غرف',
   'تأسيس كهرباء كامل، المواسير والعلب متوفرة، محتاج خبرة في التوزيع.',
   'القليوبية', 'بنها', 30.4550, 31.1650, current_date, 700, 2, '01000000001', true),

  ('a0000003-0000-4000-8000-000000000003', '44444444-4444-4444-8444-444444444444',
   'تحميل وتنزيل', 'عمال تحميل عفش من بنها لشبرا الخيمة',
   'عفش شقة صغيرة، العربية متوفرة، الشغل هيخلص في نفس اليوم.',
   'القليوبية', 'بنها', 30.4800, 31.2000, current_date + 1, 350, 3, '01000000004', true),

  ('a0000004-0000-4000-8000-000000000004', '44444444-4444-4444-8444-444444444444',
   'تكييف وتبريد', 'صيانة تكييف سبليت ١.٥ حصان',
   'التكييف مش مبرد، محتاج شحن فريون وتنظيف، بيت في بنها الجديدة.',
   'القليوبية', 'بنها', 30.4500, 31.2100, current_date + 1, 500, 1, '01000000004', true),

  ('a0000005-0000-4000-8000-000000000005', '22222222-2222-4222-8222-222222222222',
   'نجار', 'نجار يظبط باب شقة ويغير كالون',
   'الباب بيزنق والكالون بايظ، محتاج نجار شاطر النهاردة لو ينفع.',
   'القاهرة', 'المعادي', 29.9603, 31.2569, current_date, 600, 1, '01000000002', true),

  ('a0000006-0000-4000-8000-000000000006', '33333333-3333-4333-8333-333333333333',
   'نقاش', 'نقاش لدهان شقة ١٢٠ متر',
   'دهان بلاستيك ناعم، الحوائط جاهزة، الشغل ٣ أيام بأجر يومي.',
   'القاهرة', 'مدينة نصر', 30.0561, 31.3300, current_date, 800, 2, '01000000003', true),

  ('a0000007-0000-4000-8000-000000000007', '33333333-3333-4333-8333-333333333333',
   'عامل', 'عامل في مخزن لمدة يوم',
   'ترتيب كراتين وتحميل عربيات، من ٩ الصبح لـ٦، الأكل علينا.',
   'القاهرة', 'شبرا', 30.0900, 31.2450, current_date, 300, 1, '01000000003', true),

  ('a0000008-0000-4000-8000-000000000008', '22222222-2222-4222-8222-222222222222',
   'تنظيف', 'تنظيف شقة بعد التشطيب',
   'شقة ١٥٠ متر محتاجة تنظيف شامل، أدوات التنظيف موجودة.',
   'القاهرة', 'المعادي', 29.9660, 31.2480, current_date + 1, 400, 2, '01000000002', true)
on conflict (id) do nothing;
