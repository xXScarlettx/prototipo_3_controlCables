-- Tamaño de la base de datos para la sección Espacio (solo encargados)
create or replace function public.espacio_db()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.es_encargado() then
    raise exception 'Solo encargados';
  end if;
  return jsonb_build_object(
    'total', pg_database_size(current_database()),
    'datos', (
      select coalesce(sum(pg_total_relation_size(c.oid)), 0)
      from pg_class c
      join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public' and c.relkind = 'r'
    )
  );
end;
$$;

revoke all on function public.espacio_db() from public, anon;
grant execute on function public.espacio_db() to authenticated;
