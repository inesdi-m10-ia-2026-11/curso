# Sesión 7: que no te lo rompan, paso a paso

Módulo 10 · Sesión 7 · miércoles 02/12/2026

**Hecho** = las dos búsquedas de claves no encuentran nada en ninguno de tus repos (lo que salió, cambiado) y los tokens de tu agente de código están en tu configuración de usuario; tu pareja te ha pasado la hoja de la revisión y lo que encontró está en tu bitácora; y tus seis pruebas están en `pruebas.md` con el resultado de hoy.

Dos niveles, y los dos cuentan. **Mínimo:** tus claves fuera y la hoja de tu pareja en tu bitácora. **Completo:** además, tus seis pruebas en verde.

| Parte | Qué | Dónde | Hacia las |
|---|---|---|---|
| 1 | Tus claves, fuera del código y del historial | El paso 1, tu pareja en tu portátil; los pasos 2 y 3, tú | 19:30, en la revisión; lo que salga, a las 20:15 |
| 2 | Tus tokens en tu sitio, el mapa de tus claves y tu usuario de prueba | Tu agente de código, `decisiones.md` y Supabase | El usuario de prueba, antes de las 19:30; lo demás, a las 20:15 |
| 3 | La revisión en parejas | [`revision-en-parejas.md`](revision-en-parejas.md) | 19:30 a 20:15 |
| 4 | Arreglas lo que encontró tu pareja | Supabase, tu repo y tu agente | 20:40 |
| 5 | Tus seis pruebas, en `pruebas.md` | Tu cuaderno | 20:40: la prueba del hito |
| 6 | Cierras el día | Tu cuaderno | 20:50 |

Hoy es el último día de contenido. El jueves es todo para tu proyecto y para entregar la autoevaluación: lo que escribas hoy en tu cuaderno te lo ahorras el jueves.

> **Si llegas a las 19:00**
>
> 1. Crea el **usuario de prueba** para tu pareja (parte 2, paso 3, 2 minutos).
> 2. `git pull` en tus repos ("Lo que necesitas").
> 3. A las 19:30, la revisión en parejas con todos. Empieza por tus claves: tu pareja lanza las dos búsquedas de la parte 1 en tu portátil.
>
> Lo mínimo de la teoría: **la llave publicable de Supabase es pública** (está en tu web); lo que protege tus datos es la RLS. La secreta, el token del bot, la clave de Gemini y tus tokens no van nunca a tu web ni a git; **borrar una clave de un archivo no basta**, sigue en el historial: se cambia. **Al prompt lo convences; a una regla de la base de datos, no.** Y la **tríada** de tu agente: datos privados, contenido de fuera y un canal para mandar cosas fuera; con las tres, te pueden robar: corta una en el código. El cuaderno de Colab de las 17:40 (`rompe-pisos-madrid.ipynb`), para casa.

## Lo que necesitas

- **Tus repos en tu portátil:** el cuaderno, el de tu app y, si lo tienes aparte, el de tu MCP o tu modelo. Con `git pull` hecho en cada uno.
- **Tu proyecto publicado:** tu web, tu `/health`, tu `/mcp` (401 sin token) y tu función del agente. Si algo está dormido, despiértalo antes de las 19:30.
- **Tu gestor de contraseñas,** por si tienes que cambiar alguna clave.
- **El panel de Supabase** abierto.

No instalas nada: terminal, navegador y panel de Supabase.

**La regla de siempre, hoy más que nunca: una clave o un token nunca va a un chat (tampoco el de tu agente de código), al foro, a tu pareja ni a un archivo de tus repos.** Hoy tu pareja va a mirar tu proyecto: no necesita ninguna clave tuya para hacerlo.

---

## Parte 1: tus claves, fuera del código y del historial

> **Hoy, en parejas.** El paso 1 lo hace **tu pareja en tu portátil**, a las 19:30: es lo primero de cada ronda de la revisión (5 minutos; la comprobación 9 de la hoja). Antes de cambiar de portátil, el dueño cierra sus `.env` y limpia la terminal (Mac: **Cmd+K**; Windows: `cls`). Si preferís no cambiar, tecleas tú y tu pareja dicta y mira la salida. Empezad por el repo de tu app; el cuaderno y el de tu MCP, si da tiempo, y si no, tú a las 20:15. Los pasos 2 y 3, tú, a las 20:15.

### 1. Las dos búsquedas (5 minutos por repo)

En cada repo, abre una terminal en su carpeta. La primera línea busca en los archivos que git sigue hoy; la segunda, en **todos los commits**, también los de archivos que ya borraste. Buscan tokens de bot de Telegram, claves de Gemini (`AIza...`), claves secretas de Supabase (`sb_secret_`) y claves de OpenAI (`sk-...`). **Solo enseñan el nombre del archivo o del commit, nunca la clave:** puedes ejecutarlas con el proyector encendido.

**Mac (zsh), Linux o Git Bash:**

```bash
git grep -l -E "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_|sk-[A-Za-z0-9_-]{20,}"
git log --all --oneline -G "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_|sk-[A-Za-z0-9_-]{20,}"
```

**Windows PowerShell** (los mismos comandos; las comillas dobles hacen falta):

```powershell
git grep -l -E "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_|sk-[A-Za-z0-9_-]{20,}"
git log --all --oneline -G "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_|sk-[A-Za-z0-9_-]{20,}"
```

**Si no sale nada, está bien.** Si sale un archivo (primera línea) o un commit (segunda), mira el paso 3.

### 2. Tus tokens exactos (3 minutos por repo)

Los tokens que generaste tú (el de tu MCP y tu `AGENTE_TOKEN`) no tienen una forma fija: se buscan tal cual. Lo pegas sin que se vea.

**Mac (zsh), Linux o Git Bash.** Esta línea, **sola** (Enter, pega el token y Enter; junto con otras, se traga la siguiente como si fuera el token):

```bash
printf "Token: "; read -s T; echo
```

Y después:

```bash
git grep -l -F -e "$T"
git log --all --oneline "-S$T"
```

**Windows PowerShell:**

```powershell
$s = Read-Host "Token" -AsSecureString
$T = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
git grep -l -F -e $T
git log --all --oneline "-S$T"
```

Repite con tu `AGENTE_TOKEN`. Y una última, para archivos de configuración que nunca deberían estar en un repo (igual en Mac y en Windows):

```bash
git ls-files "*.env" "*.env.*" "*.mcp.json" "*opencode.json" "*mcp_config.json"
```

Si sale alguno, ábrelo: si lleva un token o una clave, al paso 3 y a la parte 2.

Probados el 01/12 en zsh con un repo de prueba (claves falsas en un archivo, en un commit ya borrado, un `.env` y un `opencode.json`); en PowerShell, sin probar.

### 3. Si ha salido algo: se cambia, no se borra

Borrar la clave del archivo y hacer commit no sirve: sigue en el commit de antes. Hay que **cambiarla** (rotarla) donde se crea, y poner la nueva en cada sitio donde se usa. Después, quita la vieja del archivo y haz commit.

| Si es | Se cambia en | La nueva va en |
|---|---|---|
| Token de tu bot | BotFather, `/revoke` y tu bot | `TELEGRAM_BOT_TOKEN` en los Secrets de Supabase |
| Clave de Gemini | https://aistudio.google.com/apikey: borra la vieja y crea otra | `GEMINI_API_KEY` en los Secrets de Supabase (y en Render, si la usa tu modelo) |
| Token de tu MCP | Genera otro (parte 4 de `sesion-04/tu-mcp.md`) | **Tres sitios, mismo valor:** Render (**Environment**, `MCP_TOKEN`), los Secrets de Supabase (`MCP_TOKEN`) y la configuración de usuario de tu agente de código |
| `AGENTE_TOKEN` | Genera otro (parte 1 de `sesion-05/tu-agente-programado.md`) | **Dos sitios:** el secreto de la función y `agente_token` en Vault |
| Clave secreta de Supabase (`sb_secret_`) | Avisa al docente antes de seguir | |

Si el repo es público, cámbiala ya, antes que nada más: hay bots que buscan claves en GitHub.

---

## Parte 2: tus tokens en tu sitio, el mapa de tus claves y tu usuario de prueba

El paso 3 (el usuario de prueba), antes de las 19:30. Los pasos 1 y 2, a las 20:15, con la parte 4.

### 1. Los tokens de tu agente de código, fuera del repo (5 minutos)

El token de tu MCP va en la **configuración de tu usuario**, no en un archivo del proyecto. Si en la parte 1 salió un `opencode.json`, un `.mcp.json` o un `mcp_config.json` dentro de un repo:

1. Cambia el token (parte 1, paso 3): ya se ha visto.
2. Pon la configuración en la de tu usuario, como en la S4: `sesion-04/tu-mcp.md`, "Conectar un MCP con token, agente por agente". En OpenCode: `~/.config/opencode/opencode.json` en Mac y Linux, `$HOME\.config\opencode\opencode.json` en Windows.
3. Saca el archivo del repo y que no vuelva a entrar. En la carpeta del repo, con tu nombre de archivo:

**Mac (zsh), Linux o Git Bash:**

```bash
git rm --cached opencode.json
echo "opencode.json" >> .gitignore
git add .gitignore
git commit -m "Configuración del agente fuera del repo"
git push
```

**Windows PowerShell:**

```powershell
git rm --cached opencode.json
Add-Content .gitignore "opencode.json"
git add .gitignore
git commit -m "Configuración del agente fuera del repo"
git push
```

`git rm --cached` lo quita de git pero lo deja en tu disco. Lo mismo con un `.env`.

### 2. El mapa de tus claves, en `decisiones.md` (8 minutos)

Es lo que vas a contar el 9 de diciembre cuando te pregunten por seguridad. Pega esto en tu agente, abierto en la carpeta de tu cuaderno:

```text
Añade a decisiones.md una entrada "Mis claves" con una tabla: cada clave
o token de mi proyecto (la llave publicable de Supabase, la secreta, la
clave de Gemini, el token del bot, el token de mi MCP y mi AGENTE_TOKEN,
y cualquier otra que veas en mis repos por su NOMBRE, nunca su valor),
y para cada una: dónde está guardada (mi web, Secrets de Supabase, Vault,
Render, mi configuración de usuario, mi gestor de contraseñas), quién la
lee (mi web, mi función, el cron, mi MCP, mi agente de código) y dónde la
cambio si se filtra. Pregúntame lo que no sepas. Ningún valor en el
archivo. Commit y push en el cuaderno.
```

### 3. Un usuario de prueba para tu pareja (2 minutos)

Solo si tu app tiene login. En Supabase: **Authentication, Users, Add user, Create new user**, con un email inventado y una contraseña, y "Auto Confirm User" marcado. La contraseña **no** se manda por chat: a las 19:30 la tecleas tú en el portátil de tu pareja.

Si te sobra tiempo antes de las 19:30: la revisión de la parte 3 empieza por lo que ve un desconocido. Hazla tú primero sobre tu proyecto, con [`revision-en-parejas.md`](revision-en-parejas.md), comprobaciones 1 a 3.

---

## Parte 3: la revisión en parejas (19:30)

Todo en [`revision-en-parejas.md`](revision-en-parejas.md): la hoja de diez comprobaciones, las reglas y los tiempos. Resumen:

- **19:30** preparáis: la URL de tu web, de tu `/health`, de tu `/mcp` y de tu función, el nombre de tu bot y el usuario de prueba.
- **19:35** ronda 1: uno revisa con la hoja; el dueño mira y apunta. **19:53** ronda 2, al revés.
- **Lo primero de cada ronda (5 minutos): sus claves, en su portátil.** El revisor lanza las dos búsquedas de la parte 1, paso 1, en los repos del dueño. Antes de cambiar de portátil, el dueño cierra sus `.env` y limpia la terminal (Mac: **Cmd+K**; Windows: `cls`).
- **20:11** lo que te encontró tu pareja, a tu bitácora (el prompt está en la hoja).
- Ninguna clave pasa de uno a otro. Solo se mira: nada se borra ni se escribe. Lo que encuentres, a tu pareja, no al foro.

---

## Parte 4: arregla lo que encontró tu pareja

Una receta por cada comprobación de la hoja que salió mal. Empieza por lo más grave: una clave filtrada o una tabla privada abierta, antes que nada.

### Comprobación 1: una clave que no es la publicable, en el código de tu web

Cámbiala ya (parte 1, paso 3). En el código de una web solo cabe la llave publicable: lo que necesite otra clave (llamar a Gemini, mandar a Telegram) va a una función de Supabase o a tu API de Render, que la leen de sus secretos.

### Comprobaciones 2 y 3: una tabla que se ve sin sesión, o lo que no debería ver nadie

Es la demo de las 19:05. Dos casos:

- **La tabla tiene la RLS apagada** (el Security Advisor dice "RLS disabled"): enciéndela. Sin políticas, nadie la lee con la llave publicable; tu función, que entra con la secreta, sigue leyéndola.
- **La RLS está encendida, pero una política dice `using (true)`** para `anon`: cámbiala por una con condición. Pídeselo a tu agente:

```text
En mi Supabase, la tabla <tu tabla> se ve entera con la llave publicable y
sin sesión, y no debería. Escríbeme el SQL para el SQL Editor que la deje
así: <quién puede ver qué; por ejemplo: "un desconocido solo ve las filas
con publicado = true" o "cada usuario solo ve las suyas y un desconocido,
nada">. Primero dime qué políticas tiene ahora y cuál quitas; usa
drop policy if exists. No lo ejecutes tú: lo pego yo.
```

En Pisos Madrid fue esto (diapositiva 13):

```sql
drop policy if exists "pisos: lectura para todos" on public.pisos;

create policy "pisos: solo lo publicado" on public.pisos
  for select to anon, authenticated
  using (publicado_en <= now());
```

**Comprueba** con la misma URL de la hoja (comprobación 2): tiene que dar `[]` o solo lo que debe. Y tu web, que siga funcionando.

### Comprobación 4: con el usuario de prueba se ven datos de otro

La política deja ver a cualquier usuario con sesión (`to authenticated using (true)`). Cada usuario, lo suyo:

```sql
create policy "veo lo mío" on public.<tu tabla>
  for select to authenticated
  using ((select auth.uid()) = user_id);
```

Antes, quita la que dejaba ver todo (`drop policy if exists "<su nombre>" on public.<tu tabla>;`). El nombre lo ves en **Authentication, Policies**.

### Comprobación 5: tu `/predict` da una cifra con un piso imposible

Tu API es FastAPI: el modelo de entrada valida los tipos, y puede validar los límites. Pídeselo a tu agente, en el repo de tu modelo:

```text
En mi API de FastAPI, el modelo de entrada de /predict acepta valores
imposibles (por ejemplo, metros negativos). Añade límites con Field a
cada campo numérico (gt, ge, le), razonables para mis datos: mira data/
o el CSV de entrenamiento para ver el mínimo y el máximo de cada columna.
Un valor fuera de rango tiene que dar 422, no una cifra. Prueba con un
caso normal y uno imposible antes de hacer commit, y dime los dos
resultados. Después commit y push (Render se vuelve a publicar solo).
```

### Comprobación 6: tu `/mcp` responde sin token

Grave: cualquiera usa tus herramientas. `sesion-04/tu-mcp.md`, "Si algo falla", fila "`/mcp` responde sin pedir token".

### Comprobación 7: tu función del agente responde sin token

La puerta no está. Vuelve a la plantilla de la S6: todo lo de debajo de "NO HACE FALTA TOCAR NADA", tal cual, y publica otra vez con **Deploy updates**. Si dice "Missing authorization header" o "Invalid JWT", la verificación de JWT sigue encendida: apágala en los ajustes de la función.

### Comprobación 8: tu bot contesta a otra persona

Tu función tiene que comparar el `chat_id` de cada mensaje con tu `TELEGRAM_CHAT_ID` y, si no es el tuyo, no hacer nada (ni contestar ni guardar). Pídeselo a tu agente con esa frase.

### Comprobación 9: algo en tus búsquedas o en el Security Advisor

Lo de las búsquedas, parte 1, paso 3. Lo del Security Advisor (**Advisors, Security Advisor** en el panel): cada aviso trae un enlace "Learn more" con el arreglo. Si no lo entiendes, pégale el texto del aviso a tu agente y pídele el SQL, sin ejecutarlo.

### Comprobación 10: en los Logs de tu agente no se ven las llamadas a tu MCP

Es el hito de ayer: `sesion-06/tu-agente-con-herramientas.md`, partes 3 y 4.

### Y tu agente: la tríada

Mira tu agente de la S5 y la S6 con las tres preguntas de la idea 5:

1. **¿Lee datos privados?** Tu función entra con la clave secreta que Supabase le pone: lee todas tus tablas, sin RLS.
2. **¿Lee contenido de fuera?** Una web, un email, un formulario, datos que escribe otra gente.
3. **¿Puede mandar algo fuera?** A un chat que no sea el tuyo, a una URL, a un email.

Si tiene las tres, corta una **en el código**: la más fácil suele ser la tercera, una lista de a quién puede escribir (tu `chat_id` y nadie más). Escríbelo en `decisiones.md`, entrada "Mi agente: permisos", aunque no tengas que cambiar nada.

---

## Parte 5: tus seis pruebas, en `pruebas.md`

Seis pruebas que cualquiera puede repetir, con lo que tiene que salir y lo que salió hoy. Son las de la hoja: si tu pareja ya las hizo, copia su resultado y repite las que arreglaste.

| # | Prueba | Tiene que salir |
|---|---|---|
| 1 | Ver el código de tu web (Mac Cmd+Option+U, Windows Ctrl+U) y buscar `sb_secret`, `AIza` y `service_role` | Nada |
| 2 | Tu tabla privada, con tu llave publicable y sin sesión, en el navegador | `[]` |
| 3 | Tu `/health` | `{"ok":true}` o lo que diga el tuyo |
| 4 | Tu `/predict` con un caso imposible, desde su página `/docs`, "Try it out" | 422, no una cifra |
| 5 | Tu `/mcp` en el navegador, sin token | 401 |
| 6 | Tu función del agente, sin token | 401 |

La URL de la prueba 2, con tus datos (los dos los ves en Supabase, **Project Settings, API**; la tabla, en el **Table Editor**):

```text
https://<tu-proyecto>.supabase.co/rest/v1/<tu-tabla>?select=*&limit=3&apikey=<tu-llave-publicable>
```

La prueba 6, en la terminal (tiene que salir `401`):

**Mac (zsh), Linux o Git Bash:**

```bash
curl -s -o /dev/null -w "%{http_code}\n" -X POST "https://<tu-proyecto>.supabase.co/functions/v1/<tu-función>"
```

**Windows PowerShell** (`curl.exe`, no `curl`, que en PowerShell 5.1 es otra cosa):

```powershell
curl.exe -s -o NUL -w "%{http_code}\n" -X POST "https://<tu-proyecto>.supabase.co/functions/v1/<tu-función>"
```

Después, en tu agente, en la carpeta del cuaderno:

```text
Crea pruebas.md en mi cuaderno con mis seis pruebas de seguridad (la
tabla de la parte 5 de seguridad-y-pruebas.md, sesión 7): para cada una,
la URL o el comando exacto con MIS URLs (están en urls.md; nunca un
token ni una clave, salvo la llave publicable de Supabase, que es
pública), lo que tiene que salir y una columna "Hoy (AAAA-MM-DD)" con lo
que salió. Los resultados te los digo yo, uno a uno; si alguno falla,
apúntalo como "falla" y añade en todo.md qué hay que arreglar. Commit y
push en el cuaderno.
```

---

## Parte 6: cierra el día en tu cuaderno

A las 20:50, en la misma conversación de tu agente:

```text
Cierra el día en mi cuaderno:

1. Repasa lo que hemos hecho hoy: esta conversación y el historial de git
   de hoy (git log --since=midnight) en el cuaderno y en el repo de mi
   app.
2. Escribe bitacora/AAAA-MM-DD.md (la fecha de hoy) con cuatro apartados
   cortos: qué quería conseguir, qué te pedí (los dos o tres prompts que
   funcionaron, tal cual), qué falló y cómo lo arreglamos, y qué he
   aprendido. Que suene a mí, sin adornos.
3. Añade un quinto apartado, "Seguridad": lo que salió en mis búsquedas de
   claves (el archivo o el commit, nunca el valor) y qué clave cambié; lo
   que encontró mi pareja (te lo pego yo, de la hoja) y qué arreglé; los
   permisos de mi agente (la tríada: qué tiene y qué corté); y el
   resultado de mis seis pruebas de pruebas.md. Ninguna clave, ningún
   token, ninguna contraseña.
4. Actualiza estado.yaml (sesion: 7; una pieza "seguridad" con su estado;
   no cambies las claves) y todo.md con lo que me falta para el jueves.
5. Commit y push en el cuaderno.
```

Después, el prompt de [`revisa-mi-proyecto.md`](revisa-mi-proyecto.md) de hoy.

**Para el jueves:** el borrador de tu autoevaluación (la plantilla, en el aula), tu proyecto publicado y lo que te falta, escrito en `todo.md`. Y tus enlaces en "Ideas y URLs", como tarde el jueves.

---

## Si vas por delante

Siete escalones, de fácil a difícil. Todos mejoran la seguridad de tu proyecto. El 3, el 4 y el 5 tienen diapositiva de reserva: llama al docente y te la enseña en dos minutos.

1. **Cambia una clave de verdad** (la de Gemini, por ejemplo) y comprueba que nada se rompe: tu aviso, tu agente y tu modelo siguen funcionando. Apunta en `decisiones.md` cuántos sitios tuviste que tocar. **Hecho cuando** todo funciona con la clave nueva y la vieja está borrada en AI Studio.
2. **Tus seis pruebas, en un script** (`pruebas.sh` o `pruebas.py`, que tu agente escribe desde `pruebas.md`): las pasa de una vez y acaba con error si alguna falla. Sin tokens dentro. **Hecho cuando** lo ejecutas y dice seis "bien"; rompes una a propósito y dice cuál falla.
3. **Las pruebas, solas en cada push:** un workflow de GitHub Actions (`.github/workflows/pruebas.yml`) que ejecuta tu script. Si una prueba necesitara un token, a **Settings, Secrets and variables, Actions** del repo, nunca al archivo. **Hecho cuando** haces push y en la pestaña Actions sale el check verde.
4. **`/predict` se defiende:** límites en cada campo (comprobación 5 de la parte 4) y un límite de peticiones por IP, en memoria: pasado el límite, 429. **Hecho cuando** un caso imposible da 422 y muchas peticiones seguidas acaban dando 429.
5. **Tu agente pide permiso** antes de escribir fuera de tu chat: una lista de permitidos en el código y, para lo demás, un botón de Telegram ("¿Lo mando? Sí / No", con `inline_keyboard`; tu webhook recibe un `callback_query`). Necesita que tu bot converse (escalón 5 de la S6). **Hecho cuando** tu agente te pregunta con un botón y, si dices no, no sale nada.
6. **La RLS, probada con dos usuarios desde el SQL Editor.** Pídele a tu agente un SQL que, dentro de `begin; ... rollback;`, haga `set local role authenticated;` y `set local request.jwt.claims` con el id de un usuario, y cuente las filas que ve; y lo mismo con otro usuario y con `anon`. **Hecho cuando** cada uno ve solo lo suyo y lo apuntas en `pruebas.md`.
7. **`seguridad.md`: lo peor que le puede pasar a tu proyecto** y quién podría hacerlo. Una tabla: qué (una clave filtrada, una tabla abierta, tu agente engañado), quién (un desconocido, un usuario, un dato de fuera), qué pasaría y qué lo impide hoy. **Hecho cuando** cada fila tiene su "qué lo impide" o una tarea en `todo.md`.

## Más allá del curso: la lista de ideas

Para quien lo tenga todo y quiera seguir (lo prometido el 01/12). No son de hoy ni entran en la nota: son caminos para después.

- **RAG con pgvector:** tu agente pregunta a textos (informes, normativa) guardados en tu Supabase. El extra de la S4 (`sesion-04/extra-rag.md`) es el punto de partida.
- **Tu agente en un servidor:** un VPS o una máquina virtual con tu agente siempre encendido, en vez de una función que se despierta.
- **Hermes con un túnel:** el agente autónomo de la S5 en tu máquina, accesible desde fuera con Cloudflare Tunnel o Tailscale.
- **MCP Apps:** que tu MCP devuelva una pequeña interfaz (un mapa, una tabla) que el asistente enseña dentro del chat.
- **Evals de tu agente:** diez casos con su respuesta esperada y un script que lo puntúa cada vez que cambias el prompt o el modelo (el reto 1 de la S6).
- **Deep agents de LangChain con LangSmith:** un agente que planifica en varios pasos, con cada llamada a la vista en LangSmith.

---

## Si algo falla

| Síntoma | Qué pasa y qué haces |
|---|---|
| `git grep` dice "not a git repository" | No estás en la carpeta del repo. `cd` a la carpeta (la que tiene `.git`) y repite |
| `git log -G` tarda mucho | Repos grandes o con datos: espera. Si pasa de dos minutos, Ctrl+C y repite la línea añadiendo `--since="2026-11-20"` detrás de `--oneline` (igual en Mac y en Windows): mira solo lo del curso |
| En PowerShell, `git grep` no encuentra nada que sí está | Mira que las comillas sean dobles y rectas. Si sigue, ejecútalo en Git Bash |
| `read -s` se traga la línea siguiente | Ejecuta la línea del `read` sola, Enter, pega el token, Enter, y después las demás |
| He cambiado el token de mi MCP y mi función da 401 | Va en tres sitios con el mismo valor: Render, los Secrets de Supabase y tu agente de código. Te falta uno |
| He encendido la RLS y mi web ya no enseña nada | Sin políticas, nadie lee con la llave publicable. Añade la de lectura que necesita tu web (parte 4, comprobaciones 2 y 3) |
| La URL de la prueba 2 da `{"message":"Invalid API key"}` | La llave no es la publicable de ese proyecto, o está cortada. Cópiala otra vez de **Project Settings, API** |
| La URL de la prueba 2 da `permission denied for table` | Tu tabla no tiene permiso de lectura para `anon`: la puerta está cerrada. Para la prueba, cuenta como bien |
| `/docs` de mi API no abre | Render está dormido (espera un minuto) o tu API no es FastAPI. Prueba `/predict` con `curl` (pídeselo a tu agente) |
| Mi pareja no ha venido | Únete a otra pareja como trío: uno revisa, los otros dos miran |
| No tengo login en mi app | La comprobación 4 de la hoja no aplica: márcala "no aplica" |
| Mi agente de código me pide la clave para "comprobar" algo | No se la des. Las búsquedas de la parte 1 las haces tú en la terminal, sin enseñar valores |
