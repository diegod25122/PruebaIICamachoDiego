-- ═══════════════════════════════════════════════════════════════════
-- Prueba II · Traslado de vehículos
-- Ejecutar en Supabase → SQL Editor → New query → Run (una sola vez)
-- ═══════════════════════════════════════════════════════════════════

create extension if not exists pgcrypto;

-- Posiciones enviadas por el teléfono del conductor (cada 15 s)
create table if not exists public.vehicle_positions (
  id          uuid primary key default gen_random_uuid(),
  vehicle_id  text not null default 'AUTO-001',
  latitude    double precision not null check (latitude between -90 and 90),
  longitude   double precision not null check (longitude between -180 and 180),
  accuracy    double precision,
  speed       double precision,
  recorded_at timestamptz not null default now(),
  created_at  timestamptz not null default now()
);
create index if not exists vehicle_positions_latest_idx
  on public.vehicle_positions (vehicle_id, recorded_at desc);

-- Frenazos detectados (aislados y de conducción peligrosa)
create table if not exists public.brake_events (
  id           uuid primary key default gen_random_uuid(),
  vehicle_id   text not null default 'AUTO-001',
  detected_at  timestamptz not null,
  magnitude    double precision not null,
  source       text not null check (source in ('real', 'simulado')),
  is_dangerous boolean not null default false,
  latitude     double precision,
  longitude    double precision,
  created_at   timestamptz not null default now()
);
create index if not exists brake_events_latest_idx
  on public.brake_events (vehicle_id, detected_at desc);

-- Mensajes del chat (personas y sistema)
create table if not exists public.chat_messages (
  id         uuid primary key default gen_random_uuid(),
  vehicle_id text not null default 'AUTO-001',
  sender     text not null check (sender in ('conductor', 'supervisor', 'sistema')),
  content    text not null check (char_length(content) between 1 and 1000),
  created_at timestamptz not null default now()
);
create index if not exists chat_messages_order_idx
  on public.chat_messages (vehicle_id, created_at);

-- ───────────────────────────────────────────────────────────────────
-- Seguridad (RLS). No se usa Supabase Auth: la app entra con el rol anon.
-- Solo se permite leer e insertar (nadie puede editar ni borrar registros).
-- ───────────────────────────────────────────────────────────────────
alter table public.vehicle_positions enable row level security;
alter table public.brake_events      enable row level security;
alter table public.chat_messages     enable row level security;

drop policy if exists "anon_select_positions" on public.vehicle_positions;
create policy "anon_select_positions" on public.vehicle_positions
  for select to anon using (true);
drop policy if exists "anon_insert_positions" on public.vehicle_positions;
create policy "anon_insert_positions" on public.vehicle_positions
  for insert to anon with check (true);

drop policy if exists "anon_select_brakes" on public.brake_events;
create policy "anon_select_brakes" on public.brake_events
  for select to anon using (true);
drop policy if exists "anon_insert_brakes" on public.brake_events;
create policy "anon_insert_brakes" on public.brake_events
  for insert to anon with check (true);

drop policy if exists "anon_select_messages" on public.chat_messages;
create policy "anon_select_messages" on public.chat_messages
  for select to anon using (true);
drop policy if exists "anon_insert_messages" on public.chat_messages;
create policy "anon_insert_messages" on public.chat_messages
  for insert to anon with check (true);

grant select, insert on public.vehicle_positions to anon;
grant select, insert on public.brake_events      to anon;
grant select, insert on public.chat_messages     to anon;

-- ───────────────────────────────────────────────────────────────────
-- Realtime: el mapa, el aviso y el chat se actualizan sin recargar.
-- ───────────────────────────────────────────────────────────────────
do $$
begin
  begin
    alter publication supabase_realtime add table public.vehicle_positions;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.brake_events;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.chat_messages;
  exception when duplicate_object then null;
  end;
end $$;
