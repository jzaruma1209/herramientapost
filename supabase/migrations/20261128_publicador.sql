-- Publicador de grupos: contenido compartido (texto, fotos, grupos) + código de Modificar.
-- Lectura pública del contenido; solo la función publicador-guardar (service role) escribe.

create table if not exists public.publicador_contenido (
  id int primary key default 1 check (id = 1),
  texto text not null default '',
  fotos jsonb not null default '[]'::jsonb,
  grupos jsonb not null default '[]'::jsonb,
  version text not null default '',
  updated_at timestamptz not null default now()
);
alter table public.publicador_contenido enable row level security;
create policy "lectura publica" on public.publicador_contenido for select to anon, authenticated using (true);

-- El hash del código no lo puede leer nadie desde la página (RLS sin políticas).
create table if not exists public.publicador_secreto (
  id int primary key default 1 check (id = 1),
  codigo_hash text not null
);
alter table public.publicador_secreto enable row level security;

-- Fotos: bucket público solo para lectura; las subidas pasan por la función.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('publicador-fotos', 'publicador-fotos', true, 8000000, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

-- Datos iniciales (el código es el mismo que ya usabas)
insert into public.publicador_secreto (id, codigo_hash)
values (1, 'd29e376f51f342848f181805f86278c33d768051e552dd854b37ceb4268cbca6')
on conflict (id) do nothing;

insert into public.publicador_contenido (id, texto, fotos, grupos, version)
values (1, '', '[]'::jsonb, '[
 {"id":"147915589285845","url":"https://www.facebook.com/groups/147915589285845/","nombre":"Grupo 1"},
 {"id":"2100010610375439","url":"https://www.facebook.com/groups/2100010610375439/","nombre":"Grupo 2"},
 {"id":"1097893880807172","url":"https://www.facebook.com/groups/1097893880807172/","nombre":"Grupo 3"},
 {"id":"1087111979789055","url":"https://www.facebook.com/groups/1087111979789055/","nombre":"Grupo 4"},
 {"id":"801817642140681","url":"https://www.facebook.com/groups/801817642140681/","nombre":"Grupo 5"},
 {"id":"2005384513618820","url":"https://www.facebook.com/groups/2005384513618820/","nombre":"Grupo 6"},
 {"id":"243773195645690","url":"https://www.facebook.com/groups/243773195645690/","nombre":"Grupo 7"},
 {"id":"393636874306165","url":"https://www.facebook.com/groups/393636874306165/","nombre":"Grupo 8"},
 {"id":"2623557377969644","url":"https://www.facebook.com/groups/2623557377969644/","nombre":"Grupo 9"},
 {"id":"292348085095243","url":"https://www.facebook.com/groups/292348085095243/","nombre":"Grupo 10"},
 {"id":"328611014392527","url":"https://www.facebook.com/groups/328611014392527/","nombre":"Grupo 11"},
 {"id":"840065096865474","url":"https://www.facebook.com/groups/840065096865474/","nombre":"Grupo 12"},
 {"id":"3510931072264569","url":"https://www.facebook.com/groups/3510931072264569/","nombre":"Grupo 13"},
 {"id":"765635513784492","url":"https://www.facebook.com/groups/765635513784492/","nombre":"Grupo 14"},
 {"id":"2085320431752559","url":"https://www.facebook.com/groups/2085320431752559/","nombre":"Grupo 15"},
 {"id":"572832539983883","url":"https://www.facebook.com/groups/572832539983883/","nombre":"Grupo 16"},
 {"id":"165801737381199","url":"https://www.facebook.com/groups/165801737381199/","nombre":"Grupo 17"},
 {"id":"315297418802450","url":"https://www.facebook.com/groups/315297418802450/","nombre":"Grupo 18"},
 {"id":"559301451739679","url":"https://www.facebook.com/groups/559301451739679/","nombre":"Grupo 19"},
 {"id":"372622093627807","url":"https://www.facebook.com/groups/372622093627807/","nombre":"Grupo 20"}
]'::jsonb, 'inicio')
on conflict (id) do nothing;
