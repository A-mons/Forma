create table public.clients (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references auth.users (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 100),
  email text not null,
  company text check (company is null or char_length(company) <= 100),
  created_at timestamptz not null default now(),
  unique (id, org_id)
);

create table public.quotes (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references auth.users (id) on delete cascade,
  client_id uuid not null,
  title text not null check (char_length(title) between 1 and 200),
  status text not null default 'draft'
    check (status in ('draft', 'sent', 'signed', 'paid')),
  blocks jsonb not null default '[]'::jsonb,
  total_amount bigint not null default 0 check (total_amount >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (client_id, org_id)
    references public.clients (id, org_id) on delete cascade
);

create index clients_org_created_at_idx
  on public.clients (org_id, created_at desc);
create index quotes_org_created_at_idx
  on public.quotes (org_id, created_at desc);

alter table public.clients enable row level security;
alter table public.quotes enable row level security;

grant select, insert, update, delete on public.clients, public.quotes to authenticated;
revoke all on public.clients, public.quotes from anon;

create policy "Users can view their own clients"
  on public.clients for select
  using (org_id = (select auth.uid()));
create policy "Users can create their own clients"
  on public.clients for insert
  with check (org_id = (select auth.uid()));
create policy "Users can update their own clients"
  on public.clients for update
  using (org_id = (select auth.uid()))
  with check (org_id = (select auth.uid()));
create policy "Users can delete their own clients"
  on public.clients for delete
  using (org_id = (select auth.uid()));

create policy "Users can view their own quotes"
  on public.quotes for select
  using (org_id = (select auth.uid()));
create policy "Users can create their own quotes"
  on public.quotes for insert
  with check (org_id = (select auth.uid()));
create policy "Users can update their own quotes"
  on public.quotes for update
  using (org_id = (select auth.uid()))
  with check (org_id = (select auth.uid()));
create policy "Users can delete their own quotes"
  on public.quotes for delete
  using (org_id = (select auth.uid()));

create function public.set_quote_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger quotes_set_updated_at
  before update on public.quotes
  for each row execute function public.set_quote_updated_at();
