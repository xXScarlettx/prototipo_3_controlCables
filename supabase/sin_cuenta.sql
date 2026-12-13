-- Control de cables · Prototipo 3: modo bodeguero SIN cuenta (temporal, prototipo).
-- Quien abre "Info" o "Escanear" sin iniciar sesión trabaja como bodeguero.
-- Puede ver, crear y modificar equipos y préstamos, y subir fotos.
-- NO puede borrar filas ni fotos: "eliminar" en la plataforma solo marca el equipo.
-- Para quitar este modo más adelante, ejecuta el bloque del final ("deshacer").

drop policy if exists "sin cuenta ve maquinas" on public.maquinas;
create policy "sin cuenta ve maquinas" on public.maquinas for select to anon using (true);
drop policy if exists "sin cuenta crea maquinas" on public.maquinas;
create policy "sin cuenta crea maquinas" on public.maquinas for insert to anon with check (true);
drop policy if exists "sin cuenta edita maquinas" on public.maquinas;
create policy "sin cuenta edita maquinas" on public.maquinas for update to anon using (true) with check (true);

drop policy if exists "sin cuenta ve prestamos" on public.prestamos;
create policy "sin cuenta ve prestamos" on public.prestamos for select to anon using (true);
drop policy if exists "sin cuenta crea prestamos" on public.prestamos;
create policy "sin cuenta crea prestamos" on public.prestamos for insert to anon with check (true);
drop policy if exists "sin cuenta edita prestamos" on public.prestamos;
create policy "sin cuenta edita prestamos" on public.prestamos for update to anon using (true) with check (true);

drop policy if exists "sin cuenta lee config" on public.config;
create policy "sin cuenta lee config" on public.config for select to anon using (true);

drop policy if exists "sin cuenta ve fotos" on storage.objects;
create policy "sin cuenta ve fotos" on storage.objects for select to anon using (bucket_id = 'fotos');
drop policy if exists "sin cuenta sube fotos" on storage.objects;
create policy "sin cuenta sube fotos" on storage.objects for insert to anon with check (bucket_id = 'fotos');

grant select, insert, update on public.maquinas, public.prestamos to anon;
grant select on public.config to anon;

-- ── Deshacer (cuando se agregue seguridad) ──────────────────────────────
-- drop policy "sin cuenta ve maquinas" on public.maquinas;
-- drop policy "sin cuenta crea maquinas" on public.maquinas;
-- drop policy "sin cuenta edita maquinas" on public.maquinas;
-- drop policy "sin cuenta ve prestamos" on public.prestamos;
-- drop policy "sin cuenta crea prestamos" on public.prestamos;
-- drop policy "sin cuenta edita prestamos" on public.prestamos;
-- drop policy "sin cuenta lee config" on public.config;
-- drop policy "sin cuenta ve fotos" on storage.objects;
-- drop policy "sin cuenta sube fotos" on storage.objects;
-- revoke select, insert, update on public.maquinas, public.prestamos from anon;
-- revoke select on public.config from anon;
