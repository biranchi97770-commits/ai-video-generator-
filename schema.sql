create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 email text,
 coins integer not null default 50 check (coins >= 0),
 plan text not null default 'free' check (plan in ('free','monthly','yearly')),
 subscription_expires_at timestamptz,
 created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
create policy "Users can read own profile" on public.profiles for select using (auth.uid() = id);
-- Only server-side service role should change balances or subscription status.
create table if not exists public.generations (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references public.profiles(id) on delete cascade,
 kind text not null,
 prompt text not null,
 status text not null default 'queued',
 output_url text,
 coins_charged integer not null default 0,
 created_at timestamptz not null default now()
);
alter table public.generations enable row level security;
create policy "Users can read own generations" on public.generations for select using (auth.uid() = user_id);
create table if not exists public.coin_transactions (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references public.profiles(id) on delete cascade,
 amount integer not null,
 reason text not null,
 created_at timestamptz not null default now()
);
alter table public.coin_transactions enable row level security;
create policy "Users can read own coin transactions" on public.coin_transactions for select using (auth.uid() = user_id);
