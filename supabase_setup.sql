-- ============================================================================
-- KaizenQ — Software & Calidad · Control de Tiempos Muertos & OEE
-- Script de inicialización para Supabase (PostgreSQL + RLS + Realtime)
-- Instrucciones:
--   1. Abre tu proyecto en https://supabase.com
--   2. Ve a SQL Editor -> New query
--   3. Pega todo este archivo y presiona "Run"
-- ============================================================================

create extension if not exists pgcrypto;

-- 1. Tabla de Eventos de Tiempo Muerto (Bitácora de Paros)
create table if not exists public.downtime_events (
  id uuid primary key default gen_random_uuid(),
  fecha date not null,
  turno text not null check (turno in ('Matutino', 'Vespertino', 'Nocturno')),
  linea text not null,
  lote text not null default '',
  equipo text not null,
  tipo_paro text not null default 'No programado' check (tipo_paro in ('Programado', 'No programado')),
  categoria text not null,
  motivo text not null,
  hora_inicio text not null,
  hora_fin text not null,
  duracion integer not null check (duracion > 0 and duracion <= 1440),
  accion_correctiva text not null default '',
  -- Auditoría GMP / ALCOA+
  created_by text not null default '',
  updated_by text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_downtime_fecha_turno
  on public.downtime_events (fecha desc, turno);

create index if not exists idx_downtime_lote
  on public.downtime_events (lote);

-- 2. Tabla de Productividad del Turno (Motor OEE ISO 22400)
create table if not exists public.shift_productivity (
  id uuid primary key default gen_random_uuid(),
  fecha date not null,
  turno text not null check (turno in ('Matutino', 'Vespertino', 'Nocturno')),
  hora_inicio text not null,
  hora_fin text not null,
  duracion_turno_min integer not null check (duracion_turno_min > 0 and duracion_turno_min <= 1440),
  area text not null,
  equipo text not null,
  lote text not null default '',
  ppm numeric(10, 2) not null check (ppm > 0),
  cantidad_teorica integer not null check (cantidad_teorica > 0),
  cantidad_real integer not null check (cantidad_real >= 0),
  piezas_rechazadas integer not null default 0 check (piezas_rechazadas >= 0),
  observaciones text not null default '',
  -- Auditoría GMP / ALCOA+
  created_by text not null default '',
  updated_by text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_productivity_fecha_turno
  on public.shift_productivity (fecha desc, turno);

create index if not exists idx_productivity_area
  on public.shift_productivity (area);

-- 3. Trigger automático para updated_at
create or replace function public.kaizenq_set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_downtime_updated_at on public.downtime_events;
create trigger trg_downtime_updated_at
  before update on public.downtime_events
  for each row execute function public.kaizenq_set_updated_at();

drop trigger if exists trg_productivity_updated_at on public.shift_productivity;
create trigger trg_productivity_updated_at
  before update on public.shift_productivity
  for each row execute function public.kaizenq_set_updated_at();

-- 4. Seguridad Row Level Security (RLS) — Solo usuarios autenticados
alter table public.downtime_events enable row level security;
alter table public.shift_productivity enable row level security;

drop policy if exists "Authenticated users can select downtime_events" on public.downtime_events;
create policy "Authenticated users can select downtime_events"
  on public.downtime_events for select
  to authenticated
  using (true);

drop policy if exists "Authenticated users can insert downtime_events" on public.downtime_events;
create policy "Authenticated users can insert downtime_events"
  on public.downtime_events for insert
  to authenticated
  with check (true);

drop policy if exists "Authenticated users can update downtime_events" on public.downtime_events;
create policy "Authenticated users can update downtime_events"
  on public.downtime_events for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "Authenticated users can delete downtime_events" on public.downtime_events;
create policy "Authenticated users can delete downtime_events"
  on public.downtime_events for delete
  to authenticated
  using (true);

drop policy if exists "Authenticated users can select shift_productivity" on public.shift_productivity;
create policy "Authenticated users can select shift_productivity"
  on public.shift_productivity for select
  to authenticated
  using (true);

drop policy if exists "Authenticated users can insert shift_productivity" on public.shift_productivity;
create policy "Authenticated users can insert shift_productivity"
  on public.shift_productivity for insert
  to authenticated
  with check (true);

drop policy if exists "Authenticated users can update shift_productivity" on public.shift_productivity;
create policy "Authenticated users can update shift_productivity"
  on public.shift_productivity for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "Authenticated users can delete shift_productivity" on public.shift_productivity;
create policy "Authenticated users can delete shift_productivity"
  on public.shift_productivity for delete
  to authenticated
  using (true);

-- 5. Habilitar sincronización en Tiempo Real (Supabase Realtime)
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'downtime_events'
  ) then
    alter publication supabase_realtime add table public.downtime_events;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'shift_productivity'
  ) then
    alter publication supabase_realtime add table public.shift_productivity;
  end if;
end;
$$;
