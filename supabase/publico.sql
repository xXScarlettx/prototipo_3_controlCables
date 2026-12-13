-- Control de cables · Prototipo 3: vista pública (botones Info y Escanear sin cuenta).
-- Entrega solo equipos, su estado y fechas. NO entrega nombres de clientes,
-- correos, teléfonos, códigos de préstamo ni el registro.

create or replace function public.vista_publica() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'maq', coalesce((
      select jsonb_agg(jsonb_build_object(
        'code', m.code, 'n', m.n, 'nombre', m.nombre, 'cables', m.cables,
        'ref', m.ref, 'foto', m.foto, 'baja', m.baja, 'ejemplo', m.ejemplo, 'creada', m.creada,
        'datos', jsonb_build_object('eliminado', coalesce(m.datos->'eliminado', 'false'::jsonb))))
      from public.maquinas m), '[]'::jsonb),
    'pre', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', p.id, 'maquina', p.maquina, 'estado', p.estado,
        'entrega', p.entrega, 'devolucion', p.devolucion))
      from public.prestamos p
      where p.estado <> 'cerrado'), '[]'::jsonb)
  );
$$;
revoke all on function public.vista_publica() from public;
grant execute on function public.vista_publica() to anon, authenticated;

-- Fotos: cualquiera puede ver SOLO las fotos de registro de los equipos
-- (carpeta equipos/). Las fotos de devoluciones siguen privadas.
drop policy if exists "publico ve fotos de equipos" on storage.objects;
create policy "publico ve fotos de equipos" on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'fotos' and name like 'equipos/%');
