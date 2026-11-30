# Revisa mi proyecto (sesión 5)

Cinco minutos para saber si tu agente programado está bien de verdad: que tiene puerta, que suena a su hora y que ningún token se ha quedado en un repo. Dos partes: un prompt para tu agente y una búsqueda que haces **tú** en la terminal, porque tu agente no debe ver tu `AGENTE_TOKEN`.

## 1. Tu agente revisa

Con tu agente abierto en la carpeta de tu cuaderno, pega esto:

```text
Haz de revisor de mi agente programado (sesión 5 del Módulo 10). Sé
directo: dime qué hay y qué falta. No cambies código ni despliegues nada;
solo los archivos del cuaderno que te digo al final.

Lee decisiones.md (la entrada "Mi agente programado"), urls.md, estado.yaml
y apps/<mi-app>/supabase/functions/ del repo de mi app.

1. LA DECISIÓN. ¿Tiene "Mi agente programado" los siete puntos: patrón, qué
   lee, regla con cifras, cuándo (hora de Madrid y cron en UTC), a quién,
   qué hace el LLM y qué no hace? Si el patrón es "lo nuevo de hoy" con
   filas simuladas, ¿dice si el modelo las vio al entrenar (fuga de datos)?
2. LA PUERTA. Haz un POST sin cabecera Authorization a la URL de mi función
   (está en urls.md) y dime el código y el mensaje. Tiene que ser 401 con
   "Falta el token o no es el bueno". Un 200 o un 202 sin token es grave:
   dímelo el primero. Si el 401 dice "Missing authorization header" o
   "Invalid JWT", la verificación de JWT sigue encendida.
3. EL CÓDIGO. ¿Solo cambian los bloques CAMBIA AQUÍ de la plantilla? ¿Lee
   los secretos con Deno.env.get, sin ninguno escrito? ¿Usa la clave
   publicable y no la secreta ni service_role? ¿Queda algo de Pisos Madrid
   que no sea mío (pisos_publicados, precio_estimado, "Chollos del día")?
4. EL RELOJ. Si tienes el MCP de Supabase, ejecuta (solo lectura):
   select jobname, schedule, active from cron.job;
   Si no, pídeme que lo ejecute en el SQL Editor y te pegue el resultado.
   ¿Hay un solo trabajo activo por aviso, con la hora de mi decisión en UTC
   (Madrid es UTC+1 hasta el 28/03/2027)? ¿Queda alguno de prueba activo?
5. EL AVISO. Pregúntame si me llegó el aviso a la hora programada sin tocar
   nada, y a qué hora. Apunta mi respuesta tal cual: tú no puedes verlo.
6. SECRETOS. Busca en los dos repos, también en el historial (git log -p):
   tokens de bot de Telegram (de 8 a 10 cifras, dos puntos y 35
   caracteres), claves de Gemini (AIza...), claves secretas de Supabase
   (sb_secret_, o service_role seguido de una clave), y líneas con
   AGENTE_TOKEN, TELEGRAM_CHAT_ID o "Authorization: Bearer" seguidas de un
   valor que no sea un marcador como <tu token>. Dime el archivo y la
   línea, nunca el valor.
7. LAS TRES SIGUIENTES. Las tres tareas que más me acercan a tener todo
   funcionando, también lo de sesiones anteriores, cada una de menos de una
   hora.

Escribe el resultado en revision/AAAA-MM-DD.md (la fecha de hoy), con una
tabla de los puntos 1 a 6 (hecho, a medias o falta, con la prueba).
Actualiza estado.yaml (la pieza "agente"; no cambies las claves), pon las
tres tareas en todo.md y haz commit y push en el cuaderno. Ningún token ni
clave en lo que escribas.
```

## 2. Tú buscas tus secretos

En cada uno de tus dos repos (el cuaderno y el de tu app), abre una terminal en su carpeta. Las dos primeras líneas buscan tokens de bot, claves de Gemini y claves secretas de Supabase: en tus archivos y en todo el historial. Las otras buscan tu `AGENTE_TOKEN` exacto, que pegas sin que se vea. **Si no sale nada, está bien.** Si sale un archivo o un commit, mira "Qué hacer con el resultado".

**Mac (zsh), Linux o Git Bash:**

```bash
git grep -l -E "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_"
git log --all --oneline -G "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_"
printf "AGENTE_TOKEN: "; read -s T; echo
git grep -l -F -e "$T"
git log --all --oneline "-S$T"
```

**Windows PowerShell** (los mismos comandos de `git`; cambia cómo se pega el token):

```powershell
git grep -l -E "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_"
git log --all --oneline -G "[0-9]{8,10}:[A-Za-z0-9_-]{35}|AIza[0-9A-Za-z_-]{35}|sb_secret_"
$s = Read-Host "AGENTE_TOKEN" -AsSecureString
$T = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
git grep -l -F -e $T
git log --all --oneline "-S$T"
```

`git grep` mira los archivos que git sigue hoy; `git log` mira cada commit, también los de archivos que ya borraste. Los comandos solo enseñan el nombre del archivo o del commit, nunca el valor: puedes ejecutarlos con el proyector encendido. Probados el 29/11 en zsh y bash con un repo de prueba (secretos falsos en un archivo, en commits ya borrados y un token que empieza por `-`); en PowerShell, sin probar.

## 3. Lo que miras tú en Supabase

En SQL Editor, si tu agente no tiene el MCP de Supabase:

```sql
select jobname, schedule, active from cron.job;
```

Un trabajo `aviso-diario` con `active` en `t` y la hora de tu decisión en UTC (las 8:00 de Madrid, hoy, son `0 7 * * *`). Si hay otro activo de una prueba, páusalo (`cron.alter_job`, bloque 4b de `plantilla-agente/cron.sql`).

## Qué hacer con el resultado

- **Tu función responde sin token (200 o 202):** la puerta no está. Vuelve a la plantilla: todo lo de debajo de "NO HACE FALTA TOCAR NADA", tal cual, y publica otra vez. Hasta entonces, pausa el trabajo del reloj.
- **Un secreto en un repo:** cámbialo ya. Borrarlo del archivo no basta: sigue en el historial de git.
  - Token del bot: en BotFather, `/revoke` y tu bot. Pon el nuevo en el secreto `TELEGRAM_BOT_TOKEN`.
  - Clave de Gemini: bórrala en https://aistudio.google.com/apikey, crea otra y ponla en `GEMINI_API_KEY`.
  - `AGENTE_TOKEN`: genera otro (parte 1 de la guía) y cámbialo en **los dos sitios**, el secreto de la función y `agente_token` en Vault. Si solo cambias uno, el reloj recibe 401.
  - Clave secreta de Supabase: avisa al docente antes de seguir.
- **El aviso no llegó a su hora:** la tabla "Si algo falla" de `tu-agente-programado.md`, sección "El reloj".
- **Dos trabajos activos para el mismo aviso:** pausa el de prueba. Si no, te llega dos veces.
- **Falta la parte 2 en `decisiones.md`:** escríbela ahora con el prompt de la parte 2. Es lo que defiendes el 9 de diciembre: qué avisa tu agente, con qué regla y por qué.
- **Todo bien y te sobra tiempo:** "Si vas por delante", en la guía del día.
