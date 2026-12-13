-- Control de cables · Prototipo 3: rol "bodeguero".
-- Es un cambio aditivo: los prototipos 1 y 2 siguen funcionando igual,
-- porque solo se agregan una tabla, funciones y políticas nuevas.

-- 1. Quiénes son bodegueros ------------------------------------------------
create table if not exists public.bodegueros (
  user_id  uuid primary key references auth.users(id) on delete cascade,
  agregado timestamptz not null default now()
);
alter table public.bodegueros enable row level security;
revoke all on public.bodegueros from anon;
grant select on public.bodegueros to authenticated;

drop policy if exists "ver mi fila bodeguero" on public.bodegueros;
create policy "ver mi fila bodeguero" on public.bodegueros
  for select to authenticated using (user_id = auth.uid());

create or replace function public.es_bodeguero() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.bodegueros where user_id = auth.uid());
$$;
revoke all on function public.es_bodeguero() from public, anon;
grant execute on function public.es_bodeguero() to authenticated;

-- 2. Qué puede hacer el bodeguero ------------------------------------------
-- Equipos y préstamos: todo (crear, prestar, recibir, dar OK, dar de baja).
drop policy if exists "bodeguero maquinas" on public.maquinas;
create policy "bodeguero maquinas" on public.maquinas
  for all to authenticated using (public.es_bodeguero()) with check (public.es_bodeguero());

drop policy if exists "bodeguero prestamos" on public.prestamos;
create policy "bodeguero prestamos" on public.prestamos
  for all to authenticated using (public.es_bodeguero()) with check (public.es_bodeguero());

-- Configuración: solo leer (políticas, días de "Por vencer", contraseña del OK).
drop policy if exists "bodeguero lee config" on public.config;
create policy "bodeguero lee config" on public.config
  for select to authenticated using (public.es_bodeguero());

-- Fotos: subir, ver y reemplazar fotos de equipos y devoluciones.
drop policy if exists "bodeguero fotos" on storage.objects;
create policy "bodeguero fotos" on storage.objects
  for all to authenticated
  using (bucket_id = 'fotos' and public.es_bodeguero())
  with check (bucket_id = 'fotos' and public.es_bodeguero());

-- 3. Perfiles: el encargado ve los roles y asigna bodegueros ----------------
-- Usa la misma contraseña del apartado Perfiles (tabla clave_perfiles).
create or replace function public.ver_perfiles_roles(clave text)
returns table(id uuid, correo text, ingreso timestamptz, ultimo timestamptz,
              encargado boolean, bodeguero boolean, bloqueado boolean)
language plpgsql security definer set search_path = public, extensions as $$
declare v_sal text; v_huella text;
begin
  if not public.es_encargado() then
    raise exception 'Solo el encargado puede ver los perfiles.';
  end if;
  select c.sal, c.huella into v_sal, v_huella from public.clave_perfiles c where c.id = 1;
  if v_sal is null or encode(extensions.digest(v_sal || coalesce(clave,''), 'sha256'), 'hex') <> v_huella then
    perform pg_sleep(1);
    raise exception 'Contraseña incorrecta.';
  end if;
  return query
    select u.id, u.email::text, u.created_at, u.last_sign_in_at,
           exists (select 1 from public.encargados e where e.user_id = u.id),
           exists (select 1 from public.bodegueros b where b.user_id = u.id),
           coalesce(u.banned_until > now(), false)
    from auth.users u
    order by u.created_at;
end $$;
revoke all on function public.ver_perfiles_roles(text) from public, anon;
grant execute on function public.ver_perfiles_roles(text) to authenticated;

create or replace function public.asignar_bodeguero(clave text, perfil uuid, si boolean)
returns void
language plpgsql security definer set search_path = public, extensions as $$
declare v_sal text; v_huella text;
begin
  if not public.es_encargado() then
    raise exception 'Solo el encargado puede asignar bodegueros.';
  end if;
  select c.sal, c.huella into v_sal, v_huella from public.clave_perfiles c where c.id = 1;
  if v_sal is null or encode(extensions.digest(v_sal || coalesce(clave,''), 'sha256'), 'hex') <> v_huella then
    perform pg_sleep(1);
    raise exception 'Contraseña incorrecta.';
  end if;
  if exists (select 1 from public.encargados e where e.user_id = perfil) then
    raise exception 'El encargado ya tiene todos los permisos.';
  end if;
  if si then
    insert into public.bodegueros(user_id) values (perfil) on conflict (user_id) do nothing;
  else
    delete from public.bodegueros where user_id = perfil;
  end if;
end $$;
revoke all on function public.asignar_bodeguero(text, uuid, boolean) from public, anon;
grant execute on function public.asignar_bodeguero(text, uuid, boolean) to authenticated;

grant select, insert, update, delete on public.bodegueros to service_role;
