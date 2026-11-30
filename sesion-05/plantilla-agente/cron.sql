-- El reloj de tu agente (sesión 5): pg_cron llama a tu función con pg_net.
--
-- Se pega en el SQL Editor de Supabase UN BLOQUE CADA VEZ: selecciona el bloque y pulsa Run.
-- Lo que va entre < > lo cambias tú, sin los < >. Si se te queda el <cron>, el bloque da error
-- y no programa nada: es a propósito.
--
-- Antes de empezar (partes 1 a 4 de la guía):
--   - pg_cron y pg_net activadas (Database, Extensions).
--   - Tu función publicada, sin verificación de JWT, que responde 401 sin token.
--   - Tu AGENTE_TOKEN guardado en Vault con el nombre agente_token. Así el token no va escrito
--     en este SQL ni en el historial del SQL Editor.
--
-- LA HORA: el reloj de Supabase vive en UTC, no en Madrid.
--   Madrid es UTC+1 en invierno (desde el último domingo de octubre)
--   y UTC+2 en verano (desde el último domingo de marzo).
--   Las 8:00 de Madrid, en invierno, son '0 7 * * *'. En verano, esa misma línea sale a las 9:00.
-- Las cinco posiciones: minuto, hora (en UTC), día del mes, mes, día de la semana (0 = domingo).
--   '0 7 * * *'      todos los días a las 7:00 UTC (8:00 en Madrid en invierno)
--   '0 7 * * 1-5'    lo mismo, de lunes a viernes
--   '*/30 * * * *'   cada 30 minutos
--   '40 19 * * *'    todos los días a las 19:40 UTC: las 20:40 de Madrid de la clase del lunes 30/11


-- ===== 0. Comprueba que está todo (no cambia nada) =====
select extname, extversion from pg_extension where extname in ('pg_cron', 'pg_net'); -- dos filas
select name, created_at from vault.secrets where name = 'agente_token'; -- una fila; el valor no se ve
select length(decrypted_secret) as largo from vault.decrypted_secrets where name = 'agente_token'; -- 43 si lo generaste con token_urlsafe(32)


-- ===== 1. La hora en cron (no cambia nada) =====
-- 1a. ¿Qué escribo para "dentro de tres minutos"? Para la primera prueba.
select
  to_char(now() at time zone 'UTC' + interval '3 minutes', 'FMMI FMHH24') || ' * * *' as cron_en_utc,
  to_char(now() at time zone 'Europe/Madrid' + interval '3 minutes', 'HH24:MI') as sale_en_madrid;

-- 1b. ¿Qué escribo para una hora de Madrid? Cambia '08:00' por la de tu decisiones.md.
--     Vale para la estación de hoy: cuando cambie la hora (28/03/2027), sale una hora más tarde.
select to_char(((current_date + time '08:00') at time zone 'Europe/Madrid') at time zone 'UTC', 'FMMI FMHH24')
  || ' * * *' as cron_en_utc;


-- ===== 2. Programa tu aviso =====
-- Cambia <ref> (la de tu proyecto: lo que va antes de .supabase.co), aviso-diario si tu
-- función se llama de otra forma, y <cron> por lo que te dio el bloque 1 (por ejemplo '43 15 * * *').
-- El trabajo se llama aviso-diario. Si ejecutas esto otra vez con el mismo nombre, se
-- sustituye el trabajo: no se duplica.
select cron.schedule(
  'aviso-diario',
  '<cron>',
  $$
  select net.http_post(
    url := 'https://<ref>.supabase.co/functions/v1/aviso-diario',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'agente_token')
    ),
    body := '{"segundo_plano": true}'::jsonb, -- la función contesta 202 al momento y trabaja después
    timeout_milliseconds := 10000
  );
  $$
);


-- ===== 3. ¿Qué ha pasado? (a la hora programada, y siempre que algo no llegue) =====
-- 3a. Tus trabajos: nombre, hora en UTC y si está activo.
select jobid, jobname, schedule, active from cron.job order by jobid;

-- 3b. Las últimas veces que sonó el reloj. "succeeded" solo dice que la llamada salió;
--     si tu función respondió bien, lo dice el 3c. "failed" con "invalid URL": se quedó el <ref>.
select j.jobname, d.status, d.return_message,
       d.start_time at time zone 'Europe/Madrid' as hora_madrid
from cron.job_run_details d join cron.job j using (jobid)
order by d.start_time desc limit 10;

-- 3c. Lo que respondió tu función (pg_net guarda las respuestas unas horas).
--     202: en marcha (lo demás, en los Logs de la función). 401: el token de Vault no es el de
--     la función. 404: la URL o el nombre de la función. 5xx: mira los Logs de la función.
--     status_code vacío y error_msg con texto: la URL apunta a un sitio que no existe o no
--     respondió en 10 segundos.
select id, status_code, left(content, 200) as respuesta, error_msg,
       created at time zone 'Europe/Madrid' as hora_madrid
from net._http_response order by created desc limit 5;


-- ===== 4. Cambia la hora, o páusalo, sin crear otro trabajo =====
-- 4a. Otra hora: el mismo trabajo, con el cron nuevo (en UTC; usa el bloque 1b).
select cron.alter_job(
  job_id := (select jobid from cron.job where jobname = 'aviso-diario'),
  schedule := '<cron>'
);

-- 4b. Pausarlo (deja de sonar, pero no se pierde) y volver a activarlo.
select cron.alter_job(job_id := (select jobid from cron.job where jobname = 'aviso-diario'), active := false);
select cron.alter_job(job_id := (select jobid from cron.job where jobname = 'aviso-diario'), active := true);

-- La prueba de la clase del lunes 30/11: a las 20:30 cambias la hora a '40 19 * * *' (20:40 en
-- Madrid) con el 4a. Cuando te llegue, otra vez el 4a con la hora de tu decisiones.md.
--
-- Borrarlo del todo es cron.unschedule('aviso-diario'). Mejor pausarlo (4b): así no hay que
-- volver a escribir el bloque 2.
