-- Execute no projeto dedicado ao Lista Fácil.
-- Cada link contém um identificador aleatório de acesso (UUID v4).
create table public.shopping_items (
 id uuid primary key,
 list_id uuid not null,
 name text not null check (char_length(btrim(name)) between 1 and 120),
 quantity text not null default '1' check (char_length(quantity) between 1 and 40),
 category text not null default '' check (char_length(category) <= 80),
 done boolean not null default false,
 created_at timestamptz not null default now(),
 check (list_id::text ~ '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')
);
create index shopping_items_list_idx on public.shopping_items(list_id, created_at);
alter table public.shopping_items enable row level security;
revoke all on public.shopping_items from public, anon, authenticated;
grant select, insert, delete on public.shopping_items to anon;
grant update(name,quantity,category,done) on public.shopping_items to anon;
create policy list_link_access on public.shopping_items for all to anon
using ((select coalesce(nullif(current_setting('request.headers',true),'')::jsonb ->> 'x-client-info','')) = 'lista-facil/' || list_id::text)
with check ((select coalesce(nullif(current_setting('request.headers',true),'')::jsonb ->> 'x-client-info','')) = 'lista-facil/' || list_id::text);
