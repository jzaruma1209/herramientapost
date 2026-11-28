-- Reportes de cada publicación: si quedó en revisión y si el grupo no deja anónimo en celular.
-- Cualquiera puede agregar reportes desde la página; nadie los puede leer desde la página.
create table if not exists public.publicador_reportes (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  grupo_id text not null check (length(grupo_id) <= 64),
  grupo_nombre text check (length(grupo_nombre) <= 200),
  modo text not null check (modo in ('perfil','anonimo')),
  resultado text not null check (resultado in ('directo','revision')),
  sin_anonimo_celular boolean not null default false,
  dispositivo text check (dispositivo in ('celular','computadora')),
  version text check (length(version) <= 40)
);
alter table public.publicador_reportes enable row level security;
create policy "cualquiera reporta" on public.publicador_reportes for insert to anon, authenticated with check (true);
create index if not exists publicador_reportes_grupo on public.publicador_reportes (grupo_id);
