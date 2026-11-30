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

**Las partes 3 a 6, "Si vas por delante" y "Si algo falla" llegan a esta misma guía a las 19:30, después de la demo.** Si ya tienes un bot que avisa, la escalera está en la diapositiva 18: pídemela.
