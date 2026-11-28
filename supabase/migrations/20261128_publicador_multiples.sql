-- Varias publicaciones (pestañas): cada una con su id, titulo, texto y fotos. Los grupos son comunes.
alter table public.publicador_contenido add column if not exists publicaciones jsonb not null default '[]'::jsonb;
update public.publicador_contenido
set publicaciones = jsonb_build_array(
  jsonb_build_object('id','p1','titulo','Publicación 1','texto',texto,'fotos',fotos),
  jsonb_build_object('id','p2','titulo','Publicación 2','texto','','fotos','[]'::jsonb),
  jsonb_build_object('id','p3','titulo','Publicación 3','texto','','fotos','[]'::jsonb),
  jsonb_build_object('id','p4','titulo','Publicación 4','texto','','fotos','[]'::jsonb),
  jsonb_build_object('id','p5','titulo','Publicación 5','texto','','fotos','[]'::jsonb)
)
where id = 1 and jsonb_array_length(publicaciones) = 0;
alter table public.publicador_reportes add column if not exists publicacion_id text check (length(publicacion_id) <= 40);
