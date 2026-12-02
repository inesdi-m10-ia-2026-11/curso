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

## Parte 3 en adelante, a las 19:30

La revisión en parejas, arreglar lo que encuentre tu pareja, tus seis pruebas y el cierre del día llegan a este mismo archivo a las 19:30, con la hoja `revision-en-parejas.md`.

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
