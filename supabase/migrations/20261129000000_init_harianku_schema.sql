-- Harianku schema. All financial rows are private to the authenticated owner.

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null,
  updated_at timestamptz not null default now()
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  title text not null,
  amount bigint not null check (amount > 0),
  type text not null check (type in ('income', 'expense')),
  category text not null,
  note text,
  input_source text not null default 'manual'
    check (input_source in ('manual', 'regex', 'ai')),
  transaction_date timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index idx_transactions_user_date
  on public.transactions (user_id, transaction_date desc);

-- Monthly total required by the PRD.
create table public.budgets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  month integer not null check (month between 1 and 12),
  year integer not null check (year >= 2024),
  total_limit bigint not null default 0 check (total_limit >= 0),
  updated_at timestamptz not null default now(),
  unique (user_id, month, year)
);

-- The current Flutter budget screen sets limits by category. Keep those
-- allocations while maintaining the PRD's monthly total in public.budgets.
create table public.budget_categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  month integer not null check (month between 1 and 12),
  year integer not null check (year >= 2024),
  category text not null,
  limit_amount bigint not null check (limit_amount >= 0),
  updated_at timestamptz not null default now(),
  unique (user_id, month, year, category)
);

create index idx_budget_categories_user_period
  on public.budget_categories (user_id, year, month);

-- Keep the PRD total_limit in sync with the per-category allocations.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create or replace function private.recalculate_monthly_budget_total(
  p_user_id uuid,
  p_month integer,
  p_year integer
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_total bigint;
begin
  select coalesce(sum(bc.limit_amount), 0)::bigint
    into v_total
    from public.budget_categories as bc
   where bc.user_id = p_user_id
     and bc.month = p_month
     and bc.year = p_year;

  if exists (
    select 1
      from public.budget_categories as bc
     where bc.user_id = p_user_id
       and bc.month = p_month
       and bc.year = p_year
  ) then
    insert into public.budgets (user_id, month, year, total_limit, updated_at)
    values (p_user_id, p_month, p_year, v_total, now())
    on conflict (user_id, month, year) do update
      set total_limit = excluded.total_limit,
          updated_at = excluded.updated_at;
  else
    delete from public.budgets as b
     where b.user_id = p_user_id
       and b.month = p_month
       and b.year = p_year;
  end if;
end;
$$;

revoke all on function private.recalculate_monthly_budget_total(uuid, integer, integer)
  from public, anon, authenticated;

create or replace function public.sync_monthly_budget_total()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op in ('UPDATE', 'DELETE') then
    perform private.recalculate_monthly_budget_total(
      old.user_id, old.month, old.year
    );
  end if;

  if tg_op in ('INSERT', 'UPDATE') then
    perform private.recalculate_monthly_budget_total(
      new.user_id, new.month, new.year
    );
  end if;

  return null;
end;
$$;

revoke all on function public.sync_monthly_budget_total()
  from public, anon, authenticated;

create trigger budget_categories_sync_total
  after insert or update or delete on public.budget_categories
  for each row execute function public.sync_monthly_budget_total();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text;
begin
  v_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
    nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
    'Pengguna'
  );

  insert into public.profiles (id, full_name)
  values (new.id, v_name);

  return new;
end;
$$;

revoke all on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

insert into public.profiles (id, full_name)
select
  u.id,
  coalesce(
    nullif(trim(u.raw_user_meta_data ->> 'full_name'), ''),
    nullif(split_part(coalesce(u.email, ''), '@', 1), ''),
    'Pengguna'
  )
from auth.users as u
on conflict (id) do nothing;

alter table public.profiles enable row level security;
alter table public.transactions enable row level security;
alter table public.budgets enable row level security;
alter table public.budget_categories enable row level security;

revoke all on public.profiles, public.transactions, public.budgets,
  public.budget_categories from anon, public;
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.profiles,
  public.transactions, public.budget_categories to authenticated;
grant select on public.budgets to authenticated;

create policy "Users manage their own profile"
  on public.profiles for all to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

create policy "Users manage their own transactions"
  on public.transactions for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Users read their own monthly budgets"
  on public.budgets for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users manage their own category budgets"
  on public.budget_categories for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
