# Revisa mi proyecto (sesión 6)

Cinco minutos para saber si tu agente con herramientas está bien de verdad: que tiene puerta, que pide los datos a tu MCP con los nombres buenos, que `GEMINI_MODEL` se ha quedado en un modelo que funciona y que ningún token se ha quedado en un repo o en el foro. Dos partes: un prompt para tu agente y una búsqueda que haces **tú** en la terminal, porque tu agente no debe ver tus tokens.

## 1. Tu agente revisa

Con tu agente abierto en la carpeta de tu cuaderno, pega esto:

```text
Haz de revisor de mi agente con herramientas (sesión 6 del Módulo 10).
Sé directo: dime qué hay y qué falta. No cambies código ni despliegues
nada; solo los archivos del cuaderno que te digo al final.

Lee decisiones.md (la entrada "Mi agente con herramientas" y la tabla de
los dos modelos), urls.md, estado.yaml y
apps/<mi-app>/supabase/functions/agente-mcp/index.ts del repo de mi app.

1. LA DECISIÓN. ¿Dice el modo (fijo o agente), qué herramientas pide y
   con qué argumentos, la regla con cifras, la tarea y los límites del
   modo agente (MAX_VUELTAS, MAX_LLAMADAS), y qué hace el LLM y qué no?
2. LA PUERTA. Haz un POST sin cabecera Authorization a la URL de
   agente-mcp (está en urls.md) y dime el código y el mensaje. Tiene que
   ser 401 con "Falta el token o no es el bueno". Un 200 o un 202 sin
   token es grave: dímelo el primero. Si dice "Missing authorization
   header" o "Invalid JWT", la verificación de JWT sigue encendida.
3. MI MCP. Abre sin token la URL de mi MCP (urls.md, acaba en /mcp):
   tiene que dar 401. Si tienes mi MCP conectado, lista sus herramientas
   y comprueba que HERRAMIENTA_BUSCAR y HERRAMIENTA_PREDECIR (bloques 2 y
   3) están en esa lista, letra a letra. Si solo tengo el mini MCP, que
   MODO sea "agente".
4. EL CÓDIGO. ¿Solo cambian los seis bloques CAMBIA AQUÍ de la
   plantilla? ¿Lee los secretos con Deno.env.get, sin ninguno escrito?
   ¿Queda algo de Pisos Madrid que no sea mío (buscar_pisos,
   estimar_precio, precio_estimado, Tetuán, "Chollos con MCP")? ¿La regla
   del bloque 4 usa columnas que devuelve mi herramienta de buscar?
5. LOS DOS MODELOS. ¿Hay en decisiones.md una tabla con dos modelos,
   rellena: el modelo que contestó, las herramientas, los segundos y qué
   escribió? Pregúntame qué valor tiene hoy GEMINI_MODEL y apúntalo, y
   recuérdame que lo usan todas mis funciones, también aviso-diario.
6. LA PRUEBA. Pregúntame si vi en los Logs de agente-mcp la línea con las
   llamadas a mi MCP, y pídeme que te la pegue. Apúntala tal cual: tú no
   puedes verla. Comprueba que no lleva ningún token.
7. SECRETOS. Busca en los dos repos, también en el historial (git log
   -p): tokens de bot de Telegram (de 8 a 10 cifras, dos puntos y 35
   caracteres), claves de Gemini (AIza...), claves secretas de Supabase
   (sb_secret_, o service_role seguido de una clave), y líneas con
   MCP_TOKEN, AGENTE_TOKEN o "Authorization: Bearer" seguidas de un valor
   que no sea un marcador como <tu token>. Mira también si hay un
   .mcp.json, un opencode.json o un .env dentro de algún repo. Dime el
   archivo y la línea, nunca el valor.
8. LAS TRES SIGUIENTES. Las tres tareas que más me acercan a tener todo
   funcionando y publicado (web, modelo, MCP y agente), también lo de
   sesiones anteriores, cada una de menos de una hora.

Escribe el resultado en revision/AAAA-MM-DD.md (la fecha de hoy), con una
tabla de los puntos 1 a 7 (hecho, a medias o falta, con la prueba).
Actualiza estado.yaml (la pieza "agente"; no cambies las claves), pon las
tres tareas en todo.md y haz commit y push en el cuaderno. Ningún token
ni clave en lo que escribas.
```

## 2. Tú buscas tus secretos

En cada uno de tus repos (el cuaderno, el de tu app y, si lo tienes, `mini-mcp`), abre una terminal en su carpeta. Las dos primeras líneas buscan tokens de bot, claves de Gemini y claves secretas de Supabase, en tus archivos y en todo el historial. Las otras buscan el token de tu MCP exacto, que pegas sin que se vea. **Si no sale nada, está bien.** Si sale un archivo o un commit, mira "Qué hacer con el resultado".

**Mac (zsh), Linux o Git Bash:**

```bash
git grep -l -E "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_"
git log --all --oneline -G "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_"
```

Esta línea, **sola** (Enter, pega el token y Enter; junto con otras, se traga la siguiente como si fuera el token):

```bash
printf "MCP_TOKEN: "; read -s T; echo
```

```bash
git grep -l -F -e "$T"
git log --all --oneline "-S$T"
```

**Windows PowerShell** (los mismos comandos de `git`; cambia cómo se pega el token):

```powershell
git grep -l -E "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_"
git log --all --oneline -G "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_"
$s = Read-Host "MCP_TOKEN" -AsSecureString
$T = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
git grep -l -F -e $T
git log --all --oneline "-S$T"
```

Si ayer no lo hiciste, repite las tres últimas líneas pegando tu `AGENTE_TOKEN`. `git grep` mira los archivos que git sigue hoy; `git log` mira cada commit, también los de archivos que ya borraste. Los comandos solo enseñan el nombre del archivo o del commit, nunca el valor: puedes ejecutarlos con el proyector encendido. Probados en zsh y en bash con un repo de prueba (secretos falsos en un archivo, en commits ya borrados y un token que empieza por `-`); en PowerShell, sin probar.

## 3. Lo que miras tú en Supabase y en el foro

- **Edge Functions, Secrets:** están `MCP_URL` y `MCP_TOKEN`, y `GEMINI_MODEL` tiene un modelo que hoy te ha funcionado (si dudas, `gemini-3.5-flash-lite`).
- **Edge Functions, `agente-mcp`, Logs:** la última línea dice `"ok":true` y enseña las herramientas de tu MCP.
- **SQL Editor**, si tu agente no tiene el MCP de Supabase:

```sql
select jobname, schedule, active from cron.job;
```

`aviso-diario` con `active` en `t` y tu hora en UTC (las 8:00 de Madrid son `0 7 * * *`). Si creaste `agente-mcp` para la prueba de las 20:40 (`40 19 * * *`), o queda alguno de prueba de ayer, ponle tu hora o páusalo: si no, mañana vuelve a sonar.

- **"Ideas y URLs":** vuelve a mirar tu publicación de hoy, captura incluida, y las de días anteriores. Ningún token, ninguna clave.

## Qué hacer con el resultado

- **Tu función responde sin token (200 o 202):** la puerta no está. Vuelve a la plantilla: todo lo de debajo de "NO HACE FALTA TOCAR NADA", tal cual, y publica otra vez con **Deploy updates**. Si tiene reloj, páusalo hasta entonces.
- **Tu MCP responde sin token:** grave. La tabla "Si algo falla" de `sesion-04/tu-mcp.md` ("`/mcp` responde sin pedir token").
- **Un secreto en un repo o en el foro:** cámbialo ya. Borrarlo del archivo o de la publicación no basta: sigue en el historial de git, o alguien ya lo ha visto.
  - Token de tu MCP: genera otro (parte 4 de `sesion-04/tu-mcp.md`) y ponlo en **tres sitios** con el mismo valor: Render (**Environment**, `MCP_TOKEN`), los secretos de Supabase (`MCP_TOKEN`) y la configuración de usuario de tu agente de código. Si solo cambias Render, tu función recibe 401.
  - `AGENTE_TOKEN`: genera otro (parte 1 de `sesion-05/tu-agente-programado.md`) y cámbialo en **dos sitios**: el secreto de la función y `agente_token` en Vault.
  - Token del bot: en BotFather, `/revoke` y tu bot. El nuevo, en `TELEGRAM_BOT_TOKEN`.
  - Clave de Gemini: bórrala en https://aistudio.google.com/apikey, crea otra y ponla en `GEMINI_API_KEY`.
  - Clave secreta de Supabase: avisa al docente antes de seguir.
- **Un `.mcp.json`, `opencode.json` o `.env` con un token dentro de un repo:** cambia ese token (arriba) y pasa la configuración a la de tu usuario, fuera del repo, como en la S4.
- **Los nombres de los bloques 2 y 3 no están en tu MCP:** la fila "Tu MCP no tiene la herramienta..." de "Si algo falla", en la guía de hoy.
- **`GEMINI_MODEL` en un modelo que hoy ha dado 503 o 404, o vacío:** ponlo en `gemini-3.5-flash-lite`. `aviso-diario` lo usa mañana por la mañana y no tiene modelos de reserva.
- **Falta la parte 2 o la tabla de los dos modelos en `decisiones.md`:** escríbelas ahora, con lo que dicen tus Logs. Es lo que defiendes el 9 de diciembre: qué herramientas pide tu agente, quién decide y con qué modelo te quedas.
- **Todo bien y te sobra tiempo:** "Si vas por delante", en la guía de hoy.
