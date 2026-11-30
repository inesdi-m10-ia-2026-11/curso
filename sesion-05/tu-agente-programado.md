# Sesión 5: tu agente programado, paso a paso

Módulo 10 · Sesión 5 · lunes 30/11/2026

**Hecho** = el aviso te llega al móvil a la hora que programaste, sin que toques nada, y tu función responde **401** sin token.

| Parte | Qué | Dónde | Hacia las |
|---|---|---|---|
| 1 | Tu bot, tu `chat_id`, tu clave de Gemini y tu `AGENTE_TOKEN`; `pg_cron` y `pg_net` | Telegram, AI Studio, Supabase | 18:15 |
| 2 | Decides tu aviso, sin código | `decisiones.md` | 18:30, antes del descanso |
| 3 | Tu función desde la plantilla, publicada | Tu agente y el panel de Supabase | 20:00 |
| 4 | Sus secretos y la prueba a mano | Supabase y tu terminal | 20:15 |
| 5 | Prográmalo | SQL Editor | 20:30: todos a las 20:40 |
| 6 | Cierras el día | Tu cuaderno | 20:50 |

Los prompts se pegan en tu agente, abierto **en la carpeta de tu cuaderno**, como siempre. ¿Ya tienes un bot que avisa? Ve directo a "Si vas por delante".

> **Si llegas a las 19:00**
>
> 1. Si tienes modelo en Render, abre tu `https://tu-servicio.onrender.com/health` para despertarlo.
> 2. Haz la **parte 1** (15 minutos) y la **parte 2** (10 minutos). Si vas justo, elige el patrón "el caso del día": funciona siempre, también sin modelo.
> 3. A las 19:30, la parte 3 con todos.
>
> Lo mínimo de la teoría: hoy construyes un **flujo fijo**. El código decide cada paso (leer, predecir, aplicar tu regla) y el LLM solo escribe una o dos frases. Y el reloj de Supabase vive en **UTC**: las 8:00 de Madrid son las 7:00 en invierno.

## Lo que necesitas

- **Telegram en el móvil.** En el portátil, Telegram Web o de escritorio, si quieres.
- **Una cuenta de Google**, para la clave de Gemini en AI Studio.
- **Tu proyecto de Supabase** de la sesión 2, con su panel abierto.
- **Tu gestor de contraseñas.**
- **Opcional: tu modelo en Render** (sesión 3). Sin modelo, tu aviso usa una regla con tus columnas o el patrón "el caso del día".

No instalas nada: todo pasa en el navegador y en el panel de Supabase. La terminal, solo para la prueba de la parte 4 (`curl` viene con Mac y con Windows 10 y 11).

**Hoy manejas cuatro valores que no se enseñan:** el token de tu bot, tu clave de Gemini, tu `AGENTE_TOKEN` y, menos grave pero tuyo, tu `chat_id`. Van a tu gestor de contraseñas y a los secretos de Supabase. **Nunca** a un archivo, a un chat (tampoco el de tu agente), a una captura o a `decisiones.md`.

---

## Parte 1: tu bot, tus claves y el reloj de Supabase

### 1. Tu bot (5 minutos)

1. En Telegram, busca **@BotFather** (el que tiene la marca azul) y pulsa **Iniciar**.
2. Escribe `/newbot`. Te pide un nombre (el que verás en el chat, por ejemplo "Avisos de mi proyecto") y un usuario que acabe en `bot` y que no exista (por ejemplo `mi_proyecto_avisos_bot`).
3. BotFather te da el **token**: un número, dos puntos y 35 caracteres (`<tu token>`). Cópialo a tu gestor de contraseñas como "token de mi bot". Quien lo tiene, escribe como tu bot.
4. Abre tu bot con el enlace `t.me/...` que te da BotFather, pulsa **Iniciar** y escríbele "hola". Sin ese primer mensaje tuyo, tu bot no puede escribirte.

### 2. Tu `chat_id` (5 minutos)

Es el número de tu chat con el bot: a dónde manda el aviso.

- **Con el cuaderno de Colab de las 17:20** (sección "Tu bot"): si llegaste al mensaje en tu móvil, el cuaderno ya te lo ha enseñado.
- **Con el navegador** (igual en Mac y en Windows): abre esta dirección, cambiando `<TU_TOKEN>` por tu token, sin los `< >` y pegado a `bot`:

```text
https://api.telegram.org/bot<TU_TOKEN>/getUpdates
```

Busca `"chat":{"id":` y copia el número que va detrás. Si ves `"result":[]`, escribe otro mensaje a tu bot y recarga.

> **Esa dirección lleva tu token.** Ni captura, ni proyector, ni pegarla en un chat. Cuando tengas el número, cierra la pestaña.

Guarda el `chat_id` en tu gestor, junto al token.

### 3. Tu clave de Gemini (3 minutos)

1. Abre https://aistudio.google.com/apikey y entra con tu cuenta de Google.
2. **Create API key** (o "Crear clave de API"). Empieza por `AIza`.
3. A tu gestor como "clave de Gemini (AI Studio)". Mañana la vuelves a usar.

Es gratis, con un límite de peticiones. Si un día da error, tu aviso sale igual: el código lo escribe con una plantilla.

### 4. `pg_cron` y `pg_net` en tu Supabase (2 minutos)

`pg_cron` es el reloj: ejecuta algo a la hora que digas. `pg_net` hace la llamada a tu función. En el panel de tu proyecto: **Database, Extensions**. Busca `pg_cron` y actívala; después, `pg_net`. Si te pregunta el esquema, deja el que propone. Los nombres exactos de los botones, sin probar en el panel actual.

Comprueba en **SQL Editor** (tiene que dar dos filas):

```sql
select extname from pg_extension where extname in ('pg_cron', 'pg_net');
```

### 5. Tu `AGENTE_TOKEN` (2 minutos)

La llave de tu función: sin ella, nadie la dispara. Se genera, nunca es una palabra.

**Mac (zsh), Linux o Git Bash** (en Git Bash, `py` en lugar de `python3`):

```bash
python3 -c "import secrets; print(secrets.token_urlsafe(32))"
```

**Windows PowerShell:**

```powershell
py -c "import secrets; print(secrets.token_urlsafe(32))"
```

Sin Python: `import secrets; print(secrets.token_urlsafe(32))` en una celda de Colab. A tu gestor como "AGENTE_TOKEN de mi aviso".

**Hecho:** en tu gestor hay cuatro cosas (token del bot, `chat_id`, clave de Gemini y `AGENTE_TOKEN`), tu bot tiene un mensaje tuyo y la consulta de `pg_extension` da dos filas.

---

## Parte 2: decide tu aviso (sin código)

Tu agente de hoy hace cinco pasos, siempre los mismos: **lee** tus datos, **pregunta** a tu modelo, **decide** con una regla que escribes tú, **redacta** (Gemini solo escribe la entrada; las cifras las pone el código) y **avisa** por Telegram. Siempre manda algo: si hoy no hay casos, lo dice. Un agente callado no se distingue de uno roto.

Lo que eliges es el patrón:

| Patrón | Qué te avisa | Necesita | Por ejemplo |
|---|---|---|---|
| **Lo nuevo de hoy** | Las filas que llegaron en las últimas 24 horas y cumplen tu regla | Una columna con la fecha y hora de llegada | Pisos Madrid: los pisos publicados hoy que piden un 20 % menos de lo que estima el modelo |
| **Lo que cambia fuera** | Un dato en directo de una API pública (el tiempo, un festivo, un tipo de cambio) cruzado con tus datos o tu modelo | Una API sin clave, como la de tu mini MCP | Demanda: con la temperatura de ahora, qué estaciones o líneas pasan de tu umbral |
| **El caso del día** | Una fila al azar, con su predicción | Nada más; también sin modelo | Una reserva al azar y su probabilidad de cancelación |

Pega esto a tu agente:

```text
Lee AGENTS.md, brief.md, datos.md y decisiones.md. Si tienes el MCP de
Supabase, úsalo para ver mis tablas (solo lectura). Hoy construyo un agente
programado: una función que se ejecuta sola a una hora, lee mis datos,
pregunta a mi modelo, decide con una regla y me avisa por Telegram. Gemini
solo escribe una o dos frases de entrada; las cifras y la decisión salen
del código.

Antes de escribir código, proponme dos avisos para mi proyecto, cada uno con:
1. El patrón: "lo nuevo de hoy", "lo que cambia fuera" o "el caso del día".
2. Qué lee: la tabla o vista y las columnas. Si es "lo nuevo de hoy", qué
   columna dice cuándo llegó cada fila (si no la hay, dímelo).
3. La regla, con cifras: cuándo una fila merece aviso. La decide el código.
4. Cuándo: la hora de Madrid y su expresión cron en UTC, en invierno
   (UTC+1) y en verano (UTC+2).
5. A quién: solo a mí, a mi chat de Telegram.
6. Qué hace el LLM: solo la entrada del mensaje. Y qué dice el mensaje un
   día sin casos.
7. Qué NO hace: escribir en mi base de datos, borrar, escribir a otros.
8. El mensaje de un día normal, con filas de verdad de mi tabla.

No escribas código. Cuando yo elija, apúntalo en decisiones.md con la fecha
de hoy, bajo el título "Mi agente programado".
```

**Tú decides, no tu agente.** Mira sobre todo la regla: ¿te llegaría un aviso casi todos los días, o ninguno? Pídele que la pruebe con tus datos ("¿cuántas filas la habrían cumplido cada día de la última semana de mis datos?").

**¿Sin modelo en Render?** Tu regla usa tus columnas (por ejemplo, "más de 500 viajeros en la franja de las 8:00"), o eliges "el caso del día". La plantilla funciona sin modelo.

### Si eliges "lo nuevo de hoy" y tus datos no tienen fecha de llegada

Tus datos son históricos: hoy no "llega" nada. Pisos Madrid lo resuelve así: una columna `publicado_en` con fechas futuras y una vista que solo enseña lo que ya pasó (`publicado_en <= now()`). Cada mañana a las 7:00 "aparecen" 50 pisos sin ejecutar nada.

> **Ojo, fuga de datos.** Si pones en la cola filas con las que entrenaste tu modelo, sus predicciones salen demasiado buenas: ya las ha visto. Pon las filas que tu modelo **no** vio (las del examen, si en la sesión 3 separaste por fechas). Si no puedes, tu aviso es una demostración: escríbelo así en `decisiones.md`.

Pide a tu agente que adapte esta receta a tu tabla (tu MCP de Supabase es de solo lectura: el SQL lo pegas tú en **SQL Editor**):

```text
Adapta esta receta a mi tabla. No la ejecutes: dame el SQL para pegarlo en
el SQL Editor de Supabase. Antes, dime cuántas filas van a la cola, que sean
las que mi modelo no vio en el entrenamiento, y cuántas por día para que
lleguen hasta el 9 de diciembre.
```

```sql
-- 1. La columna de llegada
alter table public.<tu_tabla> add column if not exists publicado_en timestamptz;

-- 2. La cola: las filas que tu modelo NO vio, <N> al día, a las 7:00 de Madrid, desde hoy
with cola as (
  select <tu_clave>, (row_number() over (order by <columna_de_orden>) - 1) / <N> as dia
  from public.<tu_tabla>
  where <las filas que tu modelo no vio, por ejemplo fecha >= '2019-10-01'>
)
update public.<tu_tabla> t
set publicado_en = ((current_date + time '07:00') at time zone 'Europe/Madrid') + cola.dia * interval '1 day'
from cola
where t.<tu_clave> = cola.<tu_clave>;

-- 3. Todo lo demás, publicado hace tiempo
update public.<tu_tabla> set publicado_en = now() - interval '60 days' where publicado_en is null;

-- 4. La vista que lee tu agente: solo lo ya publicado (respeta la RLS de tu tabla)
create or replace view public.<tu_tabla>_publicados with (security_invoker = true) as
  select * from public.<tu_tabla> where publicado_en <= now();
grant select on public.<tu_tabla>_publicados to anon, authenticated;
```

Probada el 29/11 en local, con la imagen de Postgres de Supabase y una tabla de ventas de ejemplo: 30 filas por día a las 7:00 de Madrid, desde hoy, y la vista enseña solo las ya publicadas. En la parte 3, tu `TABLA` es esa vista y tu `COLUMNA_FECHA`, `publicado_en`.

**Hecho, antes del descanso:** en `decisiones.md`, "Mi agente programado" con los siete puntos: patrón, qué lee, regla, cuándo (Madrid y UTC), a quién, qué hace el LLM y qué no hace.

---

## Parte 3: tu función desde la plantilla

Tu agente es una **Edge Function** de Supabase: una función pequeña que Supabase ejecuta por ti, al lado de tus datos, y que no se duerme como Render. No se escribe desde cero: la plantilla está en `curso`, en [`sesion-05/plantilla-agente/`](plantilla-agente/) (`index.ts` y `cron.sql`).

`index.ts` hace los cinco pasos y trae **siete bloques "CAMBIA AQUÍ"** arriba: el patrón; qué lee; el dato de fuera; tu modelo; la regla; el mensaje; y el contexto para Gemini. Viene rellena con Pisos Madrid. Lo de debajo (la puerta con token, Telegram, Gemini, el plan B si Gemini falla) no se toca.

**Qué está probado:** el 29/11, en local, con el motor de Edge Functions de Supabase y su imagen de Postgres: los tres patrones, con y sin modelo, con Gemini fallando (sale la plantilla) y el reloj llamando a la función. Con el aviso de los pisos del 30/11 salen los mismos cinco chollos que en la demo. **Sin probar:** en un proyecto de Supabase de verdad, el panel (los pasos de abajo) y el envío real a Telegram y a Gemini.

```text
Lee AGENTS.md, datos.md y la entrada "Mi agente programado" de
decisiones.md. Vamos a escribir mi agente programado a partir de la
plantilla del curso:
https://github.com/inesdi-m10-ia-2026-11/curso/tree/main/sesion-05/plantilla-agente

1. Descarga index.ts y cron.sql de esa carpeta (las versiones raw) y léelos
   enteros.
2. Copia index.ts a apps/<mi-app>/supabase/functions/aviso-diario/index.ts.
3. Cambia SOLO los siete bloques "CAMBIA AQUÍ", con mis decisiones. En el
   bloque 4, aPeticion y leerPrediccion con los nombres exactos de mi
   /predict (míralos en mi main.py o en <mi API del modelo>/docs). Lo que
   está debajo de "NO HACE FALTA TOCAR NADA", no lo toques.
4. Compruébalo con datos de verdad: si tienes el MCP de Supabase, lee tres
   filas de TABLA con COLUMNAS; si tengo modelo, haz un POST a mi /predict
   con aPeticion de una de ellas y dime qué responde.
5. Reglas: ninguna clave, token ni chat_id en ningún archivo (la función
   los lee de sus secretos). Solo la clave publicable de Supabase, nunca la
   secreta ni service_role. Sin importar librerías.
6. Escríbeme en el chat el aviso tal como saldría hoy, con cifras reales
   que hayas leído, y qué has cambiado en cada bloque.
7. Commit en el repo de mi app. No despliegues nada.
```

### Publícala desde el panel (sin instalar nada)

1. En el panel de Supabase: **Edge Functions, Deploy a new function, Via Editor**.
2. Borra el ejemplo del editor y pega tu `index.ts` entero (ábrelo en tu editor o en GitHub, botón **Raw**, y copia todo).
3. Nombre de la función: `aviso-diario`.
4. **Deploy function**, y espera a que acabe.
5. **Apaga la verificación de JWT**: en la página de tu función, en sus ajustes, desactiva la opción de verificar el JWT y guarda. Supabase pide por defecto el login de un usuario; tu función tiene su propia puerta, el `AGENTE_TOKEN`.
6. Copia su URL: `https://<ref>.supabase.co/functions/v1/aviso-diario` (la `<ref>` es lo que va antes de `.supabase.co`). Apúntala en `urls.md`.

Los pasos 1 y 4 son los de la documentación de Supabase. **Sin probar en el panel actual:** dónde está el campo del nombre (paso 3) y cómo se llama la opción del JWT (paso 5). Si no cuadra con tu pantalla, avisa.

**Cuando cambies el código:** abre tu función en el panel, pega el nuevo y **Deploy updates**. El panel no guarda versiones: tu copia buena es la del repo.

**Con la CLI, si ya la tienes de la parte 7 de la S4** (igual en los dos sistemas; `npx supabase` si no la instalaste; `supabase init`, solo si tu repo aún no tiene la carpeta `supabase/`):

```bash
cd apps/<tu-app>
supabase login
supabase init
supabase link --project-ref <ref>
supabase functions deploy aviso-diario --no-verify-jwt --use-api
```

**Hecho:** abres la URL de tu función en el navegador y dice `{"error": "Falta el token o no es el bueno"}`. Si dice otra cosa ("Missing authorization header", "Invalid JWT"), es Supabase, no tu función: la verificación de JWT sigue encendida.

---

## Parte 4: los secretos y la prueba a mano

### 1. Los secretos de tu función

En el panel: **Edge Functions, Secrets**. Uno por uno, nombre y valor (pegado desde tu gestor, nunca a través de tu agente), y **Save**:

| Nombre | Valor | |
|---|---|---|
| `AGENTE_TOKEN` | El de la parte 1 | Obligatorio |
| `TELEGRAM_BOT_TOKEN` | El token de tu bot | Obligatorio |
| `TELEGRAM_CHAT_ID` | Tu `chat_id` | Obligatorio |
| `GEMINI_API_KEY` | Tu clave de AI Studio | Sin ella, la entrada sale de una plantilla |
| `API_MODELO` | `https://tu-servicio.onrender.com`, sin `/` al final | Sin ella, no hay predicciones |

No hace falta volver a publicar: la función los lee al momento. La URL de Supabase y la clave publicable las pone Supabase sola.

### 2. La prueba, en tres llamadas

Primero, despierta tu Render: abre tu `/health` en el navegador. La primera llamada puede tardar un minuto.

**Mac (zsh), Linux o Git Bash.** Cambia `<ref>` y pega tu token cuando te lo pida (no se verá):

```bash
FUNCION="https://<ref>.supabase.co/functions/v1/aviso-diario"
printf "AGENTE_TOKEN: "; read -s AGENTE_TOKEN; echo
curl -i -X POST "$FUNCION"
curl -s -X POST "$FUNCION" -H "Authorization: Bearer $AGENTE_TOKEN" -H "Content-Type: application/json" -d '{"sin_enviar": true}'
curl -s -X POST "$FUNCION" -H "Authorization: Bearer $AGENTE_TOKEN"
```

**Windows PowerShell.** Cambia `<ref>`; el token, cuando te lo pida:

```powershell
$funcion = "https://<ref>.supabase.co/functions/v1/aviso-diario"
$s = Read-Host "AGENTE_TOKEN" -AsSecureString
$token = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
$cabeceras = @{ Authorization = "Bearer $token" }
curl.exe -i -X POST $funcion
$r = Invoke-RestMethod -Method Post -Uri $funcion -Headers $cabeceras -ContentType "application/json" -Body '{"sin_enviar": true}' -TimeoutSec 160
$r
$r.texto
Invoke-RestMethod -Method Post -Uri $funcion -Headers $cabeceras -TimeoutSec 160
```

`curl.exe`, no `curl`: en Windows PowerShell 5.1, `curl` es otro comando. Si una llamada da error, `Invoke-RestMethod` lo pinta en rojo con el mensaje de tu función al final.

Así el token no queda en el historial de tu terminal ni en ningún archivo. Si cierras la terminal, vuelve a pegarlo.

Lo que tiene que salir, en orden:

1. **Sin token:** `401` y `{"error": "Falta el token o no es el bueno"}`.
2. **`sin_enviar`:** `"ok": true`, cuántas filas ha leído (`filas`), cuántos avisos, `redactado_con` y el `texto` del aviso. Léelo: ¿es el mensaje que decidiste? `"redactado_con": "plantilla (Gemini respondió 429)"` también vale: el aviso sale igual.
3. **De verdad:** `"enviado": true`, y el aviso en tu móvil.

El bloque de Mac está probado el 29/11 en zsh y en bash contra la plantilla, en el motor de Edge Functions de Supabase en local; el de PowerShell, **sin probar** en Windows.

**Hecho:** sin token, 401; con token, el aviso en tu móvil.

---

## Parte 5: prográmalo

El reloj es `pg_cron`: a la hora que digas, ejecuta un SQL que llama a tu función con `pg_net`. El SQL entero, con comentarios, está en [`plantilla-agente/cron.sql`](plantilla-agente/cron.sql). Aquí van los bloques que necesitas, en orden.

### 1. El token, en Vault

El SQL del reloj necesita tu `AGENTE_TOKEN`. Para no escribirlo en el SQL (el SQL Editor guarda lo que escribes), va a Vault, la caja fuerte de tu base de datos.

En el panel: **Integrations, Vault, Add new secret** (sin probar en el panel actual). Nombre: `agente_token`, así, en minúsculas y con guion bajo. Valor: tu `AGENTE_TOKEN`, el mismo que pusiste en los secretos de la función. Guarda.

Comprueba en SQL Editor (el valor no se ve; el largo tiene que ser 43):

```sql
select name, created_at from vault.secrets where name = 'agente_token';
select length(decrypted_secret) as largo from vault.decrypted_secrets where name = 'agente_token';
```

### 2. Una prueba dentro de tres minutos

En SQL Editor, **New query**. Primero, la hora:

```sql
select
  to_char(now() at time zone 'UTC' + interval '3 minutes', 'FMMI FMHH24') || ' * * *' as cron_en_utc,
  to_char(now() at time zone 'Europe/Madrid' + interval '3 minutes', 'HH24:MI') as sale_en_madrid;
```

Te da algo como `43 15 * * *` y `16:43`. Después, el trabajo: cambia `<ref>` y `<cron>` (lo de antes, entre comillas simples) y pulsa **Run**:

```sql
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
    body := '{"segundo_plano": true}'::jsonb,
    timeout_milliseconds := 10000
  );
  $$
);
```

`{"segundo_plano": true}` hace que tu función conteste al momento y trabaje después: el reloj no espera el minuto que tarda Render en despertar. Si lo ejecutas otra vez con el mismo nombre, sustituye el trabajo: no se duplica. Espera a la hora de Madrid que te dio la primera consulta y mira el móvil.

### 3. ¿Qué ha pasado?

```sql
select jobid, jobname, schedule, active from cron.job order by jobid;

select j.jobname, d.status, d.return_message, d.start_time at time zone 'Europe/Madrid' as hora_madrid
from cron.job_run_details d join cron.job j using (jobid)
order by d.start_time desc limit 10;

select id, status_code, left(content, 200) as respuesta, error_msg, created at time zone 'Europe/Madrid' as hora_madrid
from net._http_response order by created desc limit 5;
```

- `cron.job`: tu trabajo, su hora en UTC y si está activo.
- `cron.job_run_details`: cada vez que sonó el reloj. `succeeded` solo dice que la llamada salió; `failed` con "invalid URL", que se quedó el `<ref>`.
- `net._http_response`: lo que respondió tu función. **202** es lo bueno: está en marcha. 401: el token de Vault no es el de la función; 404: la URL.

Con el 202, lo que pasó después está en el panel: **Edge Functions, `aviso-diario`, Logs**, una línea por ejecución con `ok`, `avisos` o el `error` y en qué `paso`.

Todo este SQL, probado el 29/11 en local con la imagen de Postgres de Supabase (`pg_cron` 1.6.4, `pg_net` 0.20.4, Vault): el reloj sonó a su hora, la función respondió 202 y trabajó en segundo plano.

### 4. Tu hora de cada día

Para pasar de "dentro de tres minutos" a la hora de tu `decisiones.md`, sin crear otro trabajo. Primero, la hora de Madrid en cron (cambia `'08:00'`):

```sql
select to_char(((current_date + time '08:00') at time zone 'Europe/Madrid') at time zone 'UTC', 'FMMI FMHH24') || ' * * *' as cron_en_utc;
```

Después, el mismo trabajo con la hora nueva:

```sql
select cron.alter_job(
  job_id := (select jobid from cron.job where jobname = 'aviso-diario'),
  schedule := '<cron>'
);
```

Para pausarlo sin perderlo, `active := false` en lugar de `schedule := ...`; para volver, `active := true`. Ojo con el verano: el 28/03/2027 Madrid pasa a UTC+2 y tu aviso saldrá una hora más tarde.

**A las 20:30, todos:** el `alter_job` con `'40 19 * * *'` (las 20:40 de Madrid). A las 20:40, manos arriba con el móvil. Después, otra vez el `alter_job` con tu hora de cada día.

**Hecho, el hito:** a la hora programada el aviso te llega solo; `select jobname, schedule, active from cron.job` enseña `aviso-diario` con tu hora en UTC y `active` en `t`; y tu función, sin token, da 401.

---

## Parte 6: cierra el día en tu cuaderno

A las 20:50, en la misma conversación en la que has hecho tu función:

```text
Cierra el día en mi cuaderno:

1. Si no existe bitacora/2026-11-26.md (sesión 4, el MCP), escríbela primero
   con el historial de git de ese día en el cuaderno y en el repo de mi app
   (git log --since="2026-11-26 00:00" --until="2026-11-27 00:00"), con los
   cuatro apartados del punto 3. Lo que no sepas, pregúntamelo.
2. Repasa lo que hemos hecho hoy: esta conversación y el historial de git de
   hoy (git log --since=midnight) en el cuaderno y en el repo de mi app.
3. Escribe bitacora/AAAA-MM-DD.md (la fecha de hoy) con cuatro apartados
   cortos: qué quería conseguir, qué te pedí (los dos o tres prompts que
   funcionaron, tal cual), qué falló y cómo lo arreglamos, y qué he
   aprendido. Que suene a mí, sin adornos.
4. Añade un quinto apartado, "Mi agente programado": el patrón y la regla;
   la URL de mi función (nunca el token); la hora en Madrid y su cron en
   UTC; qué responde mi función sin token; y el texto del aviso que me
   llegó (te lo pego yo). Ningún token, ninguna clave, ningún chat_id.
5. Actualiza estado.yaml (la pieza "agente" con su estado y su url; no
   cambies las claves), todo.md y urls.md con la URL de mi función.
6. Commit y push en el cuaderno.
```

Después, el prompt de [`revisa-mi-proyecto.md`](revisa-mi-proyecto.md) de hoy: comprueba el 401, que ningún token ni clave está en tus repos y que el reloj está a tu hora.

---

## Si vas por delante

Siete escalones, de 10 a 30 minutos. Todos mejoran el aviso de hoy y no hace falta hacerlos en orden. Como en la S4, **un escalón no está hecho cuando existe el código**: está hecho con lo que pide su "Hecho cuando", que tu agente no puede hacer solo. Y siempre vale el escalón cero: ayudar al de al lado con su `chat_id` o su cron.

**1. El aviso que se usa** (15 min). Cada caso con su enlace a tu app (si tu web tiene una URL por fila), los tres mejores primero con todo el detalle y el resto en una línea.
*Hecho cuando:* enseñas el aviso de hoy en tu móvil a un compañero diez segundos, y en la bitácora apuntas qué entendió, qué no y qué cambiaste.

**2. Que te avise también cuando falla** (15 min). Si el trabajo acaba con `ok: false`, que mande a tu Telegram "Mi agente ha fallado en el paso X: error". Usa la función `limpio` de la plantilla: quita el token del bot del texto.
*Hecho cuando:* rompes a propósito una cosa (el nombre de `TABLA`, o `API_MODELO` con una URL que no existe), te llega el mensaje de error, compruebas que no lleva ningún token y lo copias a la bitácora. Después lo arreglas.

**3. El diario del agente** (25 min). Una tabla `diario_agente` (cuándo, filas, avisos, `ok`, error) con RLS y **sin** ninguna política de lectura pública. Para escribir en ella, la función usa la clave secreta que Supabase ya le pone (`SUPABASE_SECRET_KEYS`), solo para esa tabla y nunca escrita en el código.
*Hecho cuando:* hay tres filas (dos llamadas a mano y una del reloj), y con la clave publicable la tabla devuelve `[]`; en `decisiones.md`, por qué esa tabla no es pública.

**4. Despierta y reintenta** (20 min). Si `/health` o `/predict` fallan, espera 20 segundos y reintenta una vez; si sigue, el aviso sale igual, sin predicciones, y dice qué falló.
*Hecho cuando:* con `API_MODELO` apuntando a una URL que no existe, te llega el aviso con la nota del fallo; en la bitácora, el mensaje y cuántos segundos tardó.

**5. Tu bot contesta a `/hoy`** (30 min). Una segunda función, `bot-hoy`, que Telegram llama cada vez que alguien escribe a tu bot (un webhook, con `setWebhook` y un `secret_token`). La función comprueba la cabecera `X-Telegram-Bot-Api-Secret-Token` y que el mensaje viene de **tu** `chat_id`; si es `/hoy`, responde con el aviso de hoy. La URL de `setWebhook` lleva tu token: la misma regla que `getUpdates`.
*Hecho cuando:* escribes `/hoy` y te contesta en menos de un minuto; un compañero escribe `/hoy` a tu bot y no recibe nada, y en los Logs se ve que tu función lo rechazó. Las dos cosas, en la bitácora.

**6. El vigilante** (25 min). Otra función, sin LLM, cada 30 minutos (`*/30 * * * *`): abre tu web y el `/health` de tu Render y solo te escribe si algo no responde 200 en 10 segundos.
*Hecho cuando:* cambias la URL vigilada por una que no existe y te llega el aviso; y en `decisiones.md` respondes: con un `/health` cada 30 minutos tu Render ya no se duerme; ¿cuántas horas gratis al mes te da Render y cuántas gastas así?

**7. Un grupo** (15 min). Un grupo de Telegram con tu pareja y tu bot. En los grupos, el bot solo ve los comandos: escribe `/hola@<usuario_de_tu_bot>` en el grupo y saca su `chat_id` con `getUpdates` (el de un grupo es negativo). Cámbialo en el secreto `TELEGRAM_CHAT_ID`.
*Hecho cuando:* el aviso llega al grupo y tu pareja lo ve; en `decisiones.md`, quién puede estar en ese grupo y por qué, según lo que cuenta tu aviso.

---

## Si has subido toda la escalera: retos

De 45 a 90 minutos, abiertos. Apunta en `decisiones.md` qué intentas y por qué; lo que no funcione, también.

### Reto 1: botones en el aviso

Debajo de cada caso, dos botones: "Me interesa" y "No". Telegram los pinta con `reply_markup` e `inline_keyboard`; al pulsar, llama a tu webhook del escalón 5 con un `callback_query`, y tu función guarda la respuesta en una tabla (con RLS, sin lectura pública).

*Hecho cuando:* respondes a cinco casos y la tabla tiene cinco filas (caso, respuesta, cuándo); un botón pulsado desde otro `chat_id` no entra; y en `decisiones.md`, cómo cambiarías tu regla con esas respuestas.

### Reto 2: GitHub Actions como reloj

El mismo aviso, con un workflow de GitHub Actions (`on: schedule` con un cron, y `workflow_dispatch` para probarlo a mano) que hace el `curl` a tu función. El token va en los secretos del repo (**Settings, Secrets and variables, Actions**), nunca en el YAML.

*Hecho cuando:* el aviso te llega lanzado desde Actions, y en `decisiones.md` hay una tabla `pg_cron` frente a Actions: dónde viven los secretos, en qué zona horaria va el cron, qué pasa si falla (quién se entera) y con qué puntualidad sale. Y cuál te quedas, con su porqué.

---

## Si algo falla

| Qué ves | Qué pasa | Qué hacer |
|---|---|---|
| **Tu función** | | |
| `401` "Falta el token o no es el bueno" | Sin token, con `<` `>`, sin `Bearer `, o con otro token | Pega el de tu gestor. Si cambiaste `AGENTE_TOKEN`, cámbialo también en Vault |
| `401` "Missing authorization header" o "Invalid JWT" | Lo dice Supabase, no tu función: la verificación de JWT sigue encendida | Apágala en los ajustes de la función (parte 3, paso 5) |
| `500` "Falta el secreto AGENTE_TOKEN" o "Faltan estos secretos" | No están en Edge Functions, Secrets, o tienen otro nombre | Los nombres exactos de la tabla de la parte 4 |
| `404` al llamar a la función | La URL o el nombre de la función no cuadran | `.../functions/v1/aviso-diario`, con el nombre exacto |
| **Leer tus datos** | | |
| "Supabase respondió 404 al leer..." | `TABLA` no existe con ese nombre | El nombre exacto de Table Editor, en minúsculas |
| "Supabase respondió 400... does not exist" | Una columna de `COLUMNAS` o `COLUMNA_FECHA` no existe | Los nombres exactos de tu tabla |
| "Supabase respondió 401" o `permission denied` | La clave publicable no puede leer esa tabla | Nunca la clave secreta. La RLS de la sesión 2 o una vista con lo que se puede enseñar |
| `"filas": 0` y tu tabla tiene datos | La RLS no deja leer sin login, o no ha llegado nada en las últimas `HORAS` | Prueba con "el caso del día"; si también da 0, es la RLS |
| **Tu modelo** | | |
| "El modelo no despierta" | Render dormido más de 90 segundos, o `API_MODELO` mal | Abre tu `/health`, espera al `{"ok":true}` y repite. `API_MODELO` sin `/health` ni `/` al final |
| "Ojo: 50 de 50 sin predicción (/predict respondió 422...)" | `aPeticion` no manda lo que pide tu `/predict` | El 422 dice qué campo falta: los nombres y tipos de tu `main.py`. En algunos modelos, un campo de más también da 422 |
| **Gemini** (el aviso sale igual, con la plantilla) | | |
| `plantilla (Gemini respondió 400)` | Clave mal copiada, o tu región no está admitida | Copia otra vez la clave de AI Studio |
| `plantilla (Gemini respondió 403)` | La clave no tiene permiso para esa API | Crea otra clave en https://aistudio.google.com/apikey |
| `plantilla (Gemini respondió 429)` | Se acabó la cuota gratis de ese modelo | Añade el secreto `GEMINI_MODEL` con `gemini-3.5-flash-lite` |
| **Telegram** | | |
| "Telegram respondió 400: Bad Request: chat not found" | No has escrito a tu bot, o el `chat_id` está mal | Escribe "hola" a tu bot y copia otra vez el `chat_id` |
| "Telegram respondió 401: Unauthorized" | El token del bot está mal | Cópialo otra vez de BotFather (`/mybots`, tu bot, API Token) |
| `getUpdates` da `409 Conflict` | Tu bot tiene un webhook (escalón 5) | Saca el `chat_id` de los Logs de `bot-hoy`, o borra el webhook con `deleteWebhook` |
| `getUpdates` da `"result":[]` | Aún no le has escrito, o ya leíste ese mensaje | Escribe otro mensaje y recarga |
| **El reloj** | | |
| No llega nada a la hora | La hora está en Madrid y no en UTC | `select jobname, schedule from cron.job`. Las 20:40 de Madrid, hoy, son `40 19 * * *` |
| `cron.job_run_details` vacío | `pg_cron` apagada, o el trabajo no existe o está pausado | Parte 1, paso 4; `active` en `t` |
| `job_run_details` dice `failed`, `schema "net" does not exist` | `pg_net` apagada | Actívala en Database, Extensions |
| `net._http_response` con `401` | Vault no tiene `agente_token` con ese nombre exacto, o no es el mismo valor que `AGENTE_TOKEN` | Revisa el nombre en Vault y el largo (43) |
| `job_run_details` dice `failed`, "invalid URL" | Se quedó `<ref>` en la URL del cron | El bloque 2 otra vez, con la URL de tu función: sustituye el trabajo |
| `net._http_response` sin `status_code`, con `error_msg` | La URL apunta a un sitio que no existe | Copia la URL de tu función del panel y repite el bloque 2 |
| `202` pero no llega nada | Falló dentro, en segundo plano | Edge Functions, `aviso-diario`, Logs: `paso` y `error` |
| El aviso llega dos veces | Tienes dos trabajos | `select jobid, jobname, schedule, active from cron.job` y pausa uno con `cron.alter_job` |

Para cualquier otro error: copia el JSON que devuelve tu función, o la línea de los Logs (sin ningún token), y pégaselo a tu agente con "Mi agente programado da este error. Lee apps/<mi-app>/supabase/functions/aviso-diario/index.ts y dime qué cambio. Solo los bloques CAMBIA AQUÍ".
