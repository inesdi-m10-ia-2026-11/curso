# Sesión 6: tu agente con herramientas, paso a paso

Módulo 10 · Sesión 6 · martes 01/12/2026

**Hecho** = tu función responde con datos que vienen de tu MCP (en sus Logs se ven las llamadas a tus herramientas) y funciona con dos modelos cambiando solo el secreto `GEMINI_MODEL`; la comparación de los dos (qué escribió cada uno y cuántos segundos tardó) está en `decisiones.md`.

Dos niveles, y los dos cuentan. **Mínimo:** tu función llama a dos herramientas de tu MCP en orden fijo y Gemini solo redacta (modo `fijo`). **Completo:** Gemini decide qué herramienta pide, en un bucle con límite de vueltas (modo `agente`).

| Parte | Qué | Dónde | Hacia las |
|---|---|---|---|
| 1 | Tu MCP responde: el 401, sus herramientas y dos secretos nuevos | Navegador, terminal y Supabase | 18:15 |
| 2 | Decides qué herramientas pide tu agente, sin código | `decisiones.md` | 18:30, antes del descanso |
| 3 | Tu función `agente-mcp` desde la plantilla, publicada | Tu agente y el panel de Supabase | 19:55 |
| 4 | La prueba a mano y los Logs | Tu terminal y Supabase | 20:10 |
| 5 | Dos modelos, cambiando solo `GEMINI_MODEL` | Supabase y `decisiones.md` | 20:30: la prueba del hito |
| 6 | Cierras el día | Tu cuaderno | 20:50 |

Los prompts se pegan en tu agente, abierto **en la carpeta de tu cuaderno**, como siempre. ¿Tu aviso ya pide los datos a tu MCP? Ve directo a "Si vas por delante".

> **Si llegas a las 19:00**
>
> 1. Abre el `/health` de tu Render: despierta tu modelo y tu MCP, que viven en el mismo servicio.
> 2. Haz la **parte 1** (10 minutos) y la **parte 2** (10 minutos). Si vas justo, decide el mínimo: modo fijo, tus dos herramientas y la regla de tu aviso de ayer.
> 3. A las 19:30, la parte 3 con todos.
>
> Lo mínimo de la teoría: **el LLM opina, el modelo calcula y la regla decide.** En modo fijo, tu código llama a las herramientas en el orden que escribes tú; en modo agente, Gemini elige cuál pide, con un límite de vueltas. Tu MCP es un contrato: las mismas herramientas que usa tu agente de código las usa tu función. Y el modelo es una variable: un secreto, `GEMINI_MODEL`. El cuaderno de Colab de las 17:20 (`es-un-chollo-de-tres-formas.ipynb`), para casa.

## Lo que necesitas

- **Tu MCP de la sesión 4 en Render**, que responde 401 sin token, y su token en tu gestor de contraseñas. ¿Solo tienes el mini MCP, o ninguno? Mira "Si algo falla", al final.
- **Los secretos de ayer en tu Supabase:** `AGENTE_TOKEN`, `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` y `GEMINI_API_KEY`. No se repiten: los secretos son de todo el proyecto, y tu función nueva los lee igual que `aviso-diario`. ¿No hiciste la S5? También en "Si algo falla".
- **Tu clave de Gemini, la tuya.** La de pago de ayer deja de funcionar al terminar el curso: pon la tuya hoy (parte 1, paso 4).
- **Telegram en el móvil** y el panel de Supabase abierto.

No instalas nada: navegador, panel de Supabase y, para las pruebas, la terminal (`curl` viene con Mac y con Windows 10 y 11).

**Una regla, sin excepciones: un token o una clave nunca va a un chat (tampoco el de tu agente de código), al foro ni a un archivo de tus repos.** Va a tu gestor de contraseñas y a los secretos de Supabase o de Render. Hoy manejas tres: el token de tu MCP, tu `AGENTE_TOKEN` y tu clave de Gemini.

---

## Parte 1: tu MCP responde

### 1. Despiértalo y mira el 401 (3 minutos)

En el navegador, con la URL de tu Render (la tienes en `urls.md`):

1. `https://tu-servicio.onrender.com/health`: espera al `{"ok":true}`. Si dormía, casi un minuto.
2. `https://tu-servicio.onrender.com/mcp`: `{"error":"Falta el token. Manda la cabecera  Authorization: Bearer <tu token>."}`. **Ese 401 es lo bueno:** vivo y protegido.

### 2. Con tu token, sus herramientas (5 minutos)

Tu función va a hablar con tu MCP como lo hace tu agente de código: un `POST` a `/mcp` con tu token y la petición `tools/list`, "dime qué herramientas tienes". Pruébalo tú antes. Cambia la URL por la tuya; el token, cuando te lo pida (no se verá).

**Mac (zsh), Linux o Git Bash.** Primero esta línea **sola**: Enter, pega el token y Enter. Si la pegas junto con las de abajo, se traga la siguiente como si fuera el token y no sale nada, ni siquiera un error.

```bash
printf "MCP_TOKEN: "; read -s MCP_TOKEN; echo
```

Después, el resto:

```bash
MCP_URL="https://tu-servicio.onrender.com/mcp"
R=$(curl -sS -X POST "$MCP_URL" -H "Authorization: Bearer $MCP_TOKEN" -H "Content-Type: application/json" -H "Accept: application/json, text/event-stream" -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}')
printf '%s\n' "$R" | grep -o '"name": *"[^"]*"' || printf '%s\n' "$R"
```

**Windows PowerShell:**

```powershell
$mcp = "https://tu-servicio.onrender.com/mcp"
$s = Read-Host "MCP_TOKEN" -AsSecureString
$t = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
$r = Invoke-RestMethod -Method Post -Uri $mcp -Headers @{ Authorization = "Bearer $t"; Accept = "application/json, text/event-stream" } -ContentType "application/json" -Body '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' -TimeoutSec 120
$r.result.tools | Format-List name, description
```

Tiene que salir una línea por herramienta, con tus nombres: `"name":"buscar_..."` y `"name":"predecir_..."` (en PowerShell, con su descripción). **Apúntalos letra a letra:** la plantilla los necesita exactos. Si sale `{"error":"El token no es correcto..."}`, el token no es el de tu Render.

El bloque de Mac, probado el 30/11 en zsh y en bash contra la base del mini MCP de la S4 en local (contesta a `tools/list` sin ningún saludo previo); el de PowerShell, **sin probar** en Windows.

### 3. Los dos secretos nuevos (3 minutos)

En el panel de Supabase: **Edge Functions, Secrets, Add new secret**. Nombre y valor, pegado desde tu gestor (nunca a través de tu agente), y **Save**:

| Nombre | Valor |
|---|---|
| `MCP_URL` | `https://tu-servicio.onrender.com/mcp`: la de arriba, acabada en `/mcp`, sin `/` al final |
| `MCP_TOKEN` | El token de tu MCP: el de tu gestor ("token de mi MCP", S4) o, si no lo encuentras, el de Render: tu servicio, **Environment**, `MCP_TOKEN` |

¿El jueves publicaste el token de tu MCP en el foro, o lo pasaste por un chat? Cámbialo hoy: genera otro (como en la parte 4 de la S4) y ponlo en Render (**Environment**), aquí en `MCP_TOKEN` y en tu agente de código. El mismo valor en los tres sitios.

### 4. Tu clave de Gemini y tu modelo (2 minutos)

En la misma página de Secrets:

- `GEMINI_API_KEY`: si ayer usaste la clave de pago del foro, deja de funcionar al terminar el curso. Crea la tuya en https://aistudio.google.com/apikey, guárdala en tu gestor y cambia el valor. **Save**.
- `GEMINI_MODEL`: si no existe, créalo con `gemini-3.5-flash-lite`. Sin él, `aviso-diario` usa `gemini-3.8-flash`, el del 503 de ayer.

### Dónde va cada cosa

Ayer se confundieron los secretos de la función con Vault (también en el proyector). Son dos sitios distintos, y los lee alguien distinto:

| Qué | Dónde va | Quién lo lee |
|---|---|---|
| `MCP_URL` | Secretos de la función. También en `urls.md`: no es secreta | Tu función |
| `MCP_TOKEN` | En Render, tu servicio, **Environment** (desde la S4), y en los secretos de la función, con el mismo valor. Y en tu gestor y en la configuración de usuario de tu agente de código (S4) | Render: tu MCP, para comprobarlo. Supabase y tu agente de código: para mandarlo |
| `AGENTE_TOKEN` | En los secretos de la función y en Vault (`agente_token`), con el mismo valor. Y en tu gestor | Secretos: tu función, para saber quién la llama. Vault: el reloj (`pg_cron`, desde SQL), para mandarlo |
| `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`, `GEMINI_API_KEY` | Secretos de la función (desde ayer). Y en tu gestor | Tus funciones |
| `GEMINI_MODEL` | Secretos de la función. No es secreto: se puede enseñar | Todas tus funciones, también `aviso-diario` |

`MCP_URL` y `MCP_TOKEN` **no van a Vault**: Vault solo guarda lo que lee el reloj desde SQL, y hoy el reloj no necesita nada nuevo.

**Hecho:** `/mcp` sin token da 401; con token, ves los nombres de tus herramientas y los tienes apuntados; en **Edge Functions, Secrets** están `MCP_URL` y `MCP_TOKEN`, y `GEMINI_API_KEY` es la tuya.

---

## Parte 2: decide qué herramientas pide tu agente (sin código)

Tu aviso de ayer hacía cinco pasos: leer, preguntar a tu modelo, decidir, redactar y avisar. Hoy los dos primeros se piden a tu MCP, con sus dos herramientas. Lo que decides es quién elige el orden:

| Modo | Quién elige qué herramienta se llama | Quién aplica la regla | Qué escribe Gemini | Nivel |
|---|---|---|---|---|
| `fijo` | Tu código: la de buscar, una vez; la de predecir, una vez por fila | Tu código | Una o dos frases de entrada; la lista, el código | Mínimo |
| `agente` | Gemini, en un bucle: en cada vuelta pide herramientas o escribe el aviso | Gemini, leyendo los números | El aviso entero | Completo |

**Empieza por el fijo.** Es el mínimo, cuenta para el hito y es tu referencia: después, el agente tiene que decir lo mismo. En modo agente la regla la aplica un LLM, y puede equivocarse: lo comprobarás en la parte 5.

Pega esto a tu agente:

```text
Lee AGENTS.md y decisiones.md (sobre todo "Mi agente programado" de ayer
y las dos herramientas de mi MCP de la sesión 4). Si tienes mi MCP
conectado, pídele la lista de herramientas con sus parámetros; si no, lee
modelo/servidor_mcp.py del repo de mi app. Hoy mi aviso de Telegram pide
los datos y las predicciones a mi MCP, en vez de ir directo a Supabase y
a mi /predict.

Antes de escribir código, proponme:
1. Modo fijo: la herramienta de buscar y sus argumentos exactos (como
   mucho 20 filas); qué columnas devuelve cada fila; la herramienta de
   predecir y de qué columna sale cada uno de sus parámetros; y en qué
   campo de su respuesta viene el número.
2. La regla, con cifras: cuándo una fila merece aviso. La de ayer, si
   sirve. En modo fijo la aplica el código.
3. Modo agente: qué herramientas puede pedir y la tarea, en tres o cuatro
   frases, como se la dirías a una persona (cuántas filas mirar, que pida
   las predicciones de cinco en cinco y qué escribir al final). Sus
   límites: cuántas vueltas y cuántas llamadas a mi MCP como mucho, y qué
   hace si se le acaban.
4. Qué hace el LLM en cada modo y qué NO hace: escribir en mi base de
   datos, inventar cifras, avisar a otros.
5. El mensaje de un día normal, con datos de verdad de mis herramientas.

No escribas código. Cuando yo elija, apúntalo en decisiones.md con la
fecha de hoy, bajo el título "Mi agente con herramientas".
```

**Tú decides, no tu agente.** Mira dos cosas. Que cada parámetro de tu herramienta de predecir sale de una columna que devuelve la de buscar: si falta una, el modo fijo no puede llamarla. Y que la regla, con 20 filas, avise de algo unos días sí y otros no.

**Hecho, antes del descanso:** en `decisiones.md`, "Mi agente con herramientas" con el modo con el que empiezas, las dos herramientas con sus argumentos, la regla con cifras, la tarea y los límites del modo agente, y qué hace el LLM y qué no.

---

## Parte 3: tu función `agente-mcp` desde la plantilla

Es otra Edge Function, al lado de `aviso-diario`: la de ayer no cambia y sigue sonando a su hora. La plantilla está en `curso`, en [`sesion-06/plantilla-agente-mcp/`](plantilla-agente-mcp/) (`index.ts`). Arriba trae **seis bloques "CAMBIA AQUÍ"**:

1. `MODO`: `"fijo"` o `"agente"`, el de por defecto.
2. La herramienta de buscar: `HERRAMIENTA_BUSCAR`, `ARGUMENTOS_BUSCAR` y `leerFilas` (dónde vienen las filas).
3. La de predecir: `HERRAMIENTA_PREDECIR`, `aArgumentos` (qué le pasas de cada fila) y `leerPrediccion` (dónde viene el número).
4. La regla: `UMBRAL`, `REGLA`, `esAviso` e `importancia`.
5. El mensaje: `NOMBRE`, `APP`, `PIE` y `lineaDe`.
6. El agente: `CONTEXTO`, `TAREA`, `MAX_VUELTAS` y `MAX_LLAMADAS`.

Viene rellena con Pisos Madrid y funciona tal cual contra el MCP del docente. Lo de debajo de "NO HACE FALTA TOCAR NADA" no se toca: la puerta con `AGENTE_TOKEN`, el cliente MCP (unas 40 líneas: `tools/list` y `tools/call`, léelo), Gemini con modelos de reserva, Telegram y la línea de Logs.

**Qué está probado:** la noche del 30/11, en local, contra el MCP de Pisos Madrid y con Gemini de verdad: los dos modos (resultados en la parte 5) y los errores sin token, con el token del MCP mal y con la URL sin `/mcp`. **Sin probar al escribir esta guía:** un proyecto de Supabase de verdad, los pasos del panel y el envío real a Telegram.

```text
Lee AGENTS.md y la entrada "Mi agente con herramientas" de
decisiones.md. Vamos a escribir mi agente con herramientas a partir de la
plantilla del curso:
https://github.com/inesdi-m10-ia-2026-11/curso/tree/main/sesion-06/plantilla-agente-mcp

1. Descarga index.ts de esa carpeta (la versión raw) y léelo entero.
2. Cópialo a apps/<mi-app>/supabase/functions/agente-mcp/index.ts.
3. Cambia SOLO los seis bloques "CAMBIA AQUÍ", con mis decisiones:
   - Bloques 2 y 3: los nombres EXACTOS de mis herramientas, como salen
     en tools/list (míralos en mi MCP, si lo tienes conectado, o en
     modelo/servidor_mcp.py del repo de mi app). ARGUMENTOS_BUSCAR con
     los parámetros de mi herramienta de buscar. aArgumentos con los
     parámetros de la de predecir, sacados de las columnas que devuelve
     la de buscar. leerPrediccion con el campo de mi /predict que trae
     el número (míralo en el main.py de mi app).
   - Bloque 4: mi regla, con mis columnas. Bloque 5: mi mensaje y la URL
     de mi web. Bloque 6: CONTEXTO y TAREA de mi proyecto (que pida las
     predicciones de cinco en cinco, como la plantilla) y los límites.
   Lo que está debajo de "NO HACE FALTA TOCAR NADA", no lo toques.
4. Compruébalo con datos de verdad: si tienes mi MCP conectado, llama una
   vez a mi herramienta de buscar con ARGUMENTOS_BUSCAR y otra a la de
   predecir con aArgumentos de la primera fila. Dime qué devuelven y qué
   número leería leerPrediccion.
5. Reglas: ningún token ni clave en ningún archivo (la función los lee de
   sus secretos). Sin importar librerías.
6. Escríbeme en el chat el aviso tal como saldría hoy en modo fijo, con
   cifras reales, y qué has cambiado en cada bloque.
7. Commit en el repo de mi app. No despliegues nada.
```

### Publícala desde el panel (sin instalar nada)

Para desplegar, el panel. Tu MCP de Supabase es de solo lectura: lee, no despliega.

1. **Edge Functions, Deploy a new function, Via Editor.**
2. Borra el ejemplo del editor y pega tu `index.ts` entero (ábrelo en tu editor o en GitHub, botón **Raw**, y copia todo).
3. Nombre de la función: `agente-mcp`.
4. **Deploy function**, y espera a que acabe.
5. En la página de la función, **Settings**: desactiva **Verify JWT with legacy secret** y **Save**. Sin esto, Supabase pide el login de un usuario antes de llegar a tu código; tu función tiene su propia puerta, el `AGENTE_TOKEN`.
6. Copia su URL, `https://<ref>.supabase.co/functions/v1/agente-mcp`, y apúntala en `urls.md`.

**Cuando cambies el código:** abre tu función en el panel, pega el nuevo y **Deploy updates**. El panel no guarda versiones: tu copia buena es la del repo.

**Con la CLI, si ya la tienes** (igual en los dos sistemas, en `apps/<tu-app>`; `npx supabase` si no la instalaste):

```bash
supabase functions deploy agente-mcp --no-verify-jwt --use-api
```

**Hecho:** abres la URL de tu función en el navegador y dice `{"error": "Falta el token o no es el bueno"}`. Si dice "Missing authorization header" o "Invalid JWT", es Supabase, no tu función: el interruptor del paso 5.

---

## Parte 4: la prueba a mano y los Logs

Despierta antes tu Render (`/health`). La función también lo despierta sola, pero si dormía la primera llamada tarda casi un minuto más.

Cuatro llamadas: sin token; en modo fijo sin mandar nada (`sin_enviar`); en modo agente sin mandar nada; y una de verdad, que llega a tu móvil. El `AGENTE_TOKEN` es el mismo de `aviso-diario`.

**Mac (zsh), Linux o Git Bash.** Primero esta línea **sola**: Enter, pega tu token (no se verá) y Enter. Junto con las demás, se traga la siguiente como si fuera el token.

```bash
printf "AGENTE_TOKEN: "; read -s AGENTE_TOKEN; echo
```

Después, el resto. Cambia `<ref>`:

```bash
FUNCION="https://<ref>.supabase.co/functions/v1/agente-mcp"
llamar() { curl -sS -X POST "$FUNCION" -H "Authorization: Bearer $AGENTE_TOKEN" -H "Content-Type: application/json" -d "$1"; }
curl -sS -i -X POST "$FUNCION"
llamar '{"sin_enviar": true}'
llamar '{"modo": "agente", "sin_enviar": true}'
llamar '{}'
```

**Windows PowerShell.** Cambia `<ref>`; el token, cuando te lo pida:

```powershell
$funcion = "https://<ref>.supabase.co/functions/v1/agente-mcp"
$s = Read-Host "AGENTE_TOKEN" -AsSecureString
$token = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
$p = @{ Method = "Post"; Uri = $funcion; Headers = @{ Authorization = "Bearer $token" }; ContentType = "application/json"; TimeoutSec = 160 }
curl.exe -i -X POST $funcion
$r = Invoke-RestMethod @p -Body '{"sin_enviar": true}'
$r
$r.texto
$r = Invoke-RestMethod @p -Body '{"modo": "agente", "sin_enviar": true}'
$r
$r.texto
Invoke-RestMethod @p -Body '{}'
```

`curl.exe`, no `curl`: en Windows PowerShell 5.1, `curl` es otro comando. Si una llamada falla, tu función responde 502 e `Invoke-RestMethod` lo pinta en rojo, con el mensaje de tu función al final. Así el token no queda en el historial de tu terminal ni en ningún archivo; si cierras la terminal, vuelve a pegarlo. El bloque de Mac está probado el 30/11 en zsh y en bash contra la plantilla en local; el de PowerShell, **sin probar** en Windows.

Lo que tiene que salir, en orden:

1. **Sin token:** `401` y `{"error": "Falta el token o no es el bueno"}`.
2. **Modo fijo, `sin_enviar`:** `"ok": true`, `"modo": "fijo"`, `"herramientas"` con tus dos nombres (por ejemplo `["buscar_pisos", "estimar_precio x20"]`), `"llamadas_mcp"` (1 más una por fila: 21 con 20 filas), cuántas `filas` y cuántos `avisos`, `"modelo"` y el `texto`. Léelo: ¿es el mensaje que decidiste? `"modelo": "plantilla"` también vale: el aviso sale igual, sin las frases de Gemini, y `"sin_gemini"` dice por qué.
3. **Modo agente, `sin_enviar`:** `"vueltas"`, `"termino": true` y un `texto` que escribe Gemini entero. Compáralo con el del fijo en la parte 5.
4. **De verdad:** `"enviado": true` y el aviso en tu móvil. Al pie dice el modo, el modelo y las llamadas a tu MCP.

**Si siempre dice "Hoy no hay avisos":** puede ser que hoy no haya, o que tu regla (bloque 4) lea una columna que no existe en tus filas. Eso no da error: la regla no se cumple nunca. Cámbiala un momento para que se cumpla casi siempre, **Deploy updates** y mira que salen casos. Después, déjala como estaba.

### Los Logs: lo que enseñas a las 20:30

En el panel: **Edge Functions, `agente-mcp`, Logs**. Una línea por ejecución, sin el texto del aviso y sin ningún token:

```text
{"ok":true,"modo":"fijo","modelo":"gemini-3.5-flash-lite","modelo_pedido":"gemini-3.5-flash-lite","herramientas":["buscar_pisos","estimar_precio x20"],"llamadas_mcp":21, ... ,"segundos": ...}
```

En modo agente, además, una línea por vuelta con lo que pide Gemini: `{"vuelta":1,"pide":["buscar_pisos"]}`, `{"vuelta":2,"pide":["estimar_precio x5"]}`... Esas líneas son la prueba de que las cifras de tu aviso salen de tu MCP. Si algo falla, la línea dice `"ok": false`, en qué `paso` y el `error`.

### Opcional: que la llame tu reloj

Si prefieres que la prueba de las 20:30 la haga tu reloj: el `cron.schedule` de ayer (`sesion-05/tu-agente-programado.md`, parte 5, bloque 2), con tres cambios. El nombre del trabajo, `'agente-mcp'`; la URL, la de `agente-mcp`; y el cron, `'40 19 * * *'` (las 20:40 de Madrid). El token de Vault vale tal cual: tu `AGENTE_TOKEN` es el mismo. Para el modo agente, el cuerpo es `'{"segundo_plano": true, "modo": "agente"}'`. Después de la prueba, ponle tu hora de cada día o páusalo (`cron.alter_job`, como ayer): si no, mañana a las 20:40 vuelve a sonar.

**Hecho:** sin token, 401; con token, el aviso en tu móvil; y en los Logs de `agente-mcp`, la línea con las herramientas de tu MCP.

---

## Parte 5: dos modelos, cambiando solo `GEMINI_MODEL`

1. **Con Render despierto, la misma llamada de la parte 4:** `{"modo": "agente", "sin_enviar": true}` si tienes el modo agente; si no, `{"sin_enviar": true}`. Apunta `modelo`, `herramientas`, `vueltas`, `segundos` y la primera frase del `texto`.
2. **Edge Functions, Secrets, `GEMINI_MODEL`:** cambia el valor a `gemini-2.5-flash` (o a `gemini-flash-lite-latest`) y **Save**. Ninguna línea de código y sin volver a desplegar.
3. **La misma llamada otra vez.** `"modelo_pedido"` tiene que decir el nuevo; si dice el anterior, espera un minuto y repite.
4. **Compara y apúntalo** (abajo).

Para leer bien la comparación:

- `modelo` es el que contestó; `modelo_pedido`, el de tu secreto. Si no coinciden, el tuyo dio 503 o 429 (o ese nombre no existe) y contestó uno de reserva (`gemini-2.5-flash` o `gemini-flash-lite-latest`): el 503 de ayer, resuelto con una lista. Apúntalo también.
- En modo fijo cambia poco: Gemini solo escribe la entrada. Donde se nota es en modo agente: el aviso entero, las vueltas y cuántas herramientas pide.
- Los segundos valen con Render despierto (`despertar_mcp_s` en 0 o 1): si dormía, esa espera se suma.

**Lo que salió la noche del 30/11**, con la plantilla tal cual, Gemini de verdad y el MCP de Pisos Madrid en local (a ti puede salirte distinto, y de una vez a otra también):

- **Modo fijo:** lo mismo con todos los modelos probados: 21 llamadas al MCP y 4 chollos.
- **Modo agente con `gemini-3.5-flash-lite`:** 5 vueltas. Pidió solo 15 de las 20 estimaciones (en Logs, `estimar_precio x15`), pero escribió que había mirado 20; y en una de las ejecuciones metió como chollos dos pisos al 17 % y al 11 %, con la regla en el 20 %.
- **Modo agente con `gemini-2.5-flash`:** 6 vueltas, 20 de 20 y los mismos 4 chollos que el modo fijo, en 27 segundos.

**Esa es la lección de hoy.** Compara lo que escribe el agente con su línea de Logs (¿cuántas predicciones pidió de verdad?) y con el modo fijo (¿nombra los mismos casos, y cumplen la regla?). El LLM opina, el modelo calcula y la regla decide: si la regla la aplica un LLM, compruébala.

En `decisiones.md`, debajo de "Mi agente con herramientas", con lo que dicen tu terminal y tus Logs (tu agente de código no los ve: lo rellenas tú):

```markdown
### Dos modelos (01/12/2026)

| | Modelo 1 | Modelo 2 |
|---|---|---|
| modelo_pedido | gemini-3.5-flash-lite | |
| modelo (el que contestó) | | |
| Modo | | |
| Herramientas, como salen en Logs | | |
| Vueltas (modo agente) | | |
| Segundos (con despertar_mcp_s en 0 o 1) | | |
| Casos que avisa, y si cumplen la regla | | |
| Primera frase de lo que escribió | | |

Con cuál me quedo y por qué:
```

**Al acabar, deja `GEMINI_MODEL` en el modelo con el que te quedas, y que funcione.** Lo leen todas tus funciones: también `aviso-diario`, mañana por la mañana, que no tiene modelos de reserva. No lo borres: sin él, `aviso-diario` vuelve a `gemini-3.8-flash`. Si dudas, `gemini-3.5-flash-lite`.

**A las 20:30, la prueba del hito.** Llama a tu función de verdad (la última llamada de la parte 4, o tu reloj a las 20:40) y abre sus Logs. A las 20:40, manos arriba. Después, en "Ideas y URLs": una captura del aviso, las herramientas que llama, en orden, y tus dos modelos (qué escribió cada uno y cuántos segundos). Mira la captura antes de publicarla: ni el token de tu MCP, ni el de tu función, ni el de tu bot.

**Hecho, el hito:** en los Logs de `agente-mcp` se ven las llamadas a tu MCP; la misma función ha funcionado con dos modelos cambiando solo `GEMINI_MODEL`; y la tabla está en `decisiones.md`.

---

## Parte 6: cierra el día en tu cuaderno

A las 20:50, en la misma conversación en la que has hecho tu función:

```text
Cierra el día en mi cuaderno:

1. Si no existe bitacora/2026-11-30.md (sesión 5, el agente programado),
   escríbela primero con el historial de git de ese día en el cuaderno y
   en el repo de mi app (git log --since="2026-11-30 00:00"
   --until="2026-12-01 00:00"), con los cuatro apartados del punto 3. Lo
   que no sepas, pregúntamelo.
2. Repasa lo que hemos hecho hoy: esta conversación y el historial de git
   de hoy (git log --since=midnight) en el cuaderno y en el repo de mi
   app.
3. Escribe bitacora/AAAA-MM-DD.md (la fecha de hoy) con cuatro apartados
   cortos: qué quería conseguir, qué te pedí (los dos o tres prompts que
   funcionaron, tal cual), qué falló y cómo lo arreglamos, y qué he
   aprendido. Que suene a mí, sin adornos.
4. Añade un quinto apartado, "Mi agente con herramientas": el modo (fijo
   o agente) y por qué; las herramientas de mi MCP que pide, en orden,
   como salen en la línea de los Logs (te la pego yo); la URL de mi
   función (nunca el token); la tabla de los dos modelos de decisiones.md
   y con cuál me quedo; y el aviso que me llegó en la prueba de las 20:30
   (te lo pego yo). Ningún token, ninguna clave, ningún chat_id.
5. Actualiza estado.yaml (sesion: 6; la pieza "agente", con su estado y,
   en su nota, que ya pide los datos a mi MCP; no cambies las claves),
   todo.md y urls.md con la URL de mi función agente-mcp.
6. Commit y push en el cuaderno.
```

Después, el prompt de [`revisa-mi-proyecto.md`](revisa-mi-proyecto.md) de hoy: comprueba el 401 de tu función y de tu MCP, que los nombres de tus herramientas cuadran, en qué modelo se ha quedado `GEMINI_MODEL` y que ningún token está en tus repos.

---

## Si vas por delante

Seis escalones, de 15 a 40 minutos. Todos mejoran el agente de hoy y no hace falta hacerlos en orden (el 6 va después del 5). Como siempre, **un escalón no está hecho cuando existe el código**: está hecho con lo que pide su "Hecho cuando", que tu agente no puede hacer solo. Y siempre vale el escalón cero: ayudar al de al lado con su `MCP_URL` o sus Logs.

**1. Tres modelos, las mismas diez entradas** (20 min). Pide a tu agente que tu función acepte en el cuerpo, solo para probar, `modelo` (gana a `GEMINI_MODEL`) y `tarea` (sustituye a `TAREA`). Diez tareas de tu proyecto por tres modelos, en modo agente y con `sin_enviar`: treinta llamadas, con tu `AGENTE_TOKEN` en una variable de tu terminal (nunca en el script). La tabla, en `decisiones.md`: tarea, modelo que contestó, herramientas, vueltas, segundos y si cumple la regla. Un 429 es la cuota: también es un resultado.
*Hecho cuando:* un compañero elige tres filas de tu tabla al azar y las encuentra en tus Logs, con los mismos segundos; y debajo de la tabla escribes tú, en dos frases, con qué modelo te quedas y en qué tarea falló cada uno.

**2. El prompt de tu agente, en `prompts/`, con ejemplos** (15 min). Copia `CONTEXTO` y `TAREA` a `prompts/agente-mcp.md` de tu cuaderno, con dos ejemplos de un buen aviso escritos por ti y uno malo con su porqué. Añade los ejemplos a `TAREA` ("escribe el aviso como en estos ejemplos") y **Deploy updates**.
*Hecho cuando:* tienes dos avisos de hoy con el mismo modelo, uno con el prompt de antes y otro con el nuevo; se los enseñas a un compañero sin decirle cuál es cuál, y apuntas en la bitácora cuál prefiere y por qué.

**3. Que no repita el aviso de ayer** (25 min). Una tabla con lo que ya avisó (el identificador de cada caso y cuándo), con RLS activada y **ninguna** política: con la clave publicable, la de tu web, nadie la lee. Tu función entra con la clave secreta que Supabase le pone (`SUPABASE_SECRET_KEYS`), nunca escrita en el código. Antes de avisar, quita lo que ya avisó; después, apunta lo nuevo. Siempre manda algo: si no hay nada nuevo, lo dice. Necesitas un identificador en las filas de tu herramienta de buscar; si no lo devuelve, añádelo a sus columnas en tu MCP.
*Hecho cuando:* llamas dos veces seguidas a tu función y el segundo aviso no repite ningún caso, o dice que no hay nada nuevo; y con la clave publicable la tabla devuelve `[]`. Las dos cosas, en la bitácora.

**4. El diario de herramientas** (25 min). Una tabla `diario_herramientas` (cuándo, modo, modelo, herramienta, argumentos, segundos y si dio error), con una fila por llamada a tu MCP, escritas de una vez al final. Toca `llamarHerramienta`, debajo de "NO HACE FALTA TOCAR NADA": que tu agente te enseñe el cambio antes. RLS sin políticas, como el 3.
*Hecho cuando:* después de una llamada en modo fijo y otra en modo agente, la tabla tiene tantas filas como la suma de sus `llamadas_mcp` (las comparas tú); con la clave publicable devuelve `[]`; y en `decisiones.md`, qué herramienta tarda más, con la consulta SQL que lo dice.

**5. Tu bot conversa** (40 min). Como `agente-pisos`, el bot de las 16:30: una segunda función, sin verificación de JWT, que Telegram llama cada vez que escribes a tu bot (`setWebhook` con su URL y un `secret_token`). Comprueba la cabecera `X-Telegram-Bot-Api-Secret-Token` (si no coincide, 401), contesta 200 al momento y trabaja después (`EdgeRuntime.waitUntil`, como `segundo_plano`), y solo atiende a **tu** `chat_id`. Tu pregunta es la tarea del modo agente. Ojo: con el webhook puesto, `getUpdates` deja de funcionar, y la URL de `setWebhook` lleva el token de tu bot. Si ayer hiciste `bot-hoy`, amplía esa función: un bot tiene un solo webhook.
*Hecho cuando:* le preguntas algo a tu bot y contesta con datos de tu MCP (en sus Logs, las llamadas); un compañero le escribe y no recibe nada; y al abrir la URL de la función en el navegador, sin el secreto, da 401. Las tres cosas, en la bitácora.

**6. Notas de voz** (30 min, con el 5 hecho). Cuando mandas una nota de voz, el mensaje trae `voice` en vez de `text`. Con `getFile`, Telegram te da la ruta del audio; lo descargas y se lo mandas a Gemini en base64 con "transcribe literalmente". Tu bot contesta primero "Te he entendido: «...»" y después sigue como con un mensaje escrito. Cuidado: la URL de descarga del audio lleva el token de tu bot; nunca a los Logs ni a un mensaje de error.
*Hecho cuando:* mandas una nota de voz, te dice qué ha entendido y contesta lo mismo que a ese texto escrito; y buscas `api.telegram.org/file` en los Logs de la función y no sale nada.

---

## Si has subido toda la escalera: retos

De 60 a 90 minutos, abiertos. Apunta en `decisiones.md` qué intentas y por qué; lo que no funcione, también.

### Reto 1: diez casos y un script que puntúa a tu agente

Diez tareas con su respuesta esperada en `pruebas/casos.json` del repo de tu app: qué herramientas tiene que pedir, qué casos tiene que nombrar (los del modo fijo) y qué no puede decir (un caso que no cumple la regla, una cifra que no sale de una herramienta). Un script llama a tu función con cada tarea (`tarea` y `modelo` del escalón 1, con `sin_enviar`) y da una nota de 0 a 10 por modelo. El token, en una variable de tu terminal.

*Hecho cuando:* la nota de cada modelo está en `decisiones.md`; estropeas a propósito tu `TAREA` (por ejemplo, quitas "de cinco en cinco") y la nota baja; y enseñas a un compañero la salida del script antes y después.

### Reto 2: Hermes, con tu MCP

Hermes Agent es un agente de código abierto que habla contigo por Telegram, tiene reloj propio y es cliente MCP. Ejecuta comandos en la máquina donde vive: instálalo en una de pruebas (una máquina virtual o un usuario aparte), no en el portátil de tu trabajo. Tu MCP va en su `~/.hermes/config.yaml`:

```yaml
mcp_servers:
  mi_proyecto:
    url: "https://tu-servicio.onrender.com/mcp"
    headers:
      Authorization: "Bearer ${MI_PROYECTO_MCP_TOKEN}"
```

El token, en la variable `MI_PROYECTO_MCP_TOKEN` del archivo de secretos de Hermes (`~/.hermes/.env`, fuera de cualquier repo), nunca en `config.yaml`; después, `/reload-mcp`. Sacado de la documentación de Hermes (v0.23), **sin probar en clase**.

*Hecho cuando:* desde Telegram le preguntas a Hermes algo de tu proyecto, te dice qué herramientas de tu MCP ha llamado y contesta con tus cifras; y en `decisiones.md`, una tabla de tu función frente a Hermes: quién decide qué herramienta se llama, dónde viven los secretos, qué cuesta y qué puede romper.

---

## Si algo falla

| Qué ves | Qué pasa | Qué hacer |
|---|---|---|
| **Tu función** | | |
| `401` "Falta el token o no es el bueno" | Sin token, con `<` `>`, sin `Bearer ` o con otro token | El `AGENTE_TOKEN` de tu gestor: es el mismo de `aviso-diario` |
| `401` "Missing authorization header" o "Invalid JWT" | Lo dice Supabase, no tu función: la verificación de JWT sigue encendida | **Settings** de la función: **Verify JWT with legacy secret** apagado, **Save** |
| `500` "Faltan estos secretos: MCP_URL, MCP_TOKEN" | No están en **Edge Functions, Secrets**, o tienen otro nombre | Parte 1, paso 3, con los nombres exactos |
| `500` "Faltan estos secretos: TELEGRAM_BOT_TOKEN, TELEGRAM_CHAT_ID" | Te falta lo de la S5 | La fila "No hiciste la S5", abajo |
| `404` al llamar a la función | La URL o el nombre no cuadran | `.../functions/v1/agente-mcp`, con ese nombre exacto |
| **Tu MCP** | | |
| "Tu MCP no responde (...)" | Render dormido más de 90 segundos, caído, o `MCP_URL` con un dominio que no es | Abre tu `/health`, espera al `{"ok":true}` y repite |
| "Tu MCP respondió 401 (MCP_TOKEN no es el token de tu servidor)" | El `MCP_TOKEN` de Supabase no es el de Render | Copia el de tu gestor (o el de Render, **Environment**) a `MCP_TOKEN`. Si lo cambias en Render, cámbialo aquí también |
| "Tu MCP respondió 404 (¿MCP_URL acaba en /mcp?)" | Falta `/mcp` | `https://tu-servicio.onrender.com/mcp` |
| "Tu MCP no ha contestado en JSON" | `MCP_URL` apunta a otra cosa (tu web, tu `/health`) | La URL de tu MCP, acabada en `/mcp` |
| "Tu MCP no tiene la herramienta X; tiene: ... (bloques 2 y 3)" | Un nombre de los bloques 2 o 3 no es exacto | Copia uno de los que dice, letra a letra |
| "X dio error: ..." | Tu herramienta no acepta esos argumentos | El mensaje dice qué falta: `ARGUMENTOS_BUSCAR` (bloque 2) o `aArgumentos` (bloque 3), con los nombres y tipos de tu MCP |
| "... no ha predicho ninguna fila" o "no trae el número que espera leerPrediccion" | `aArgumentos` o `leerPrediccion` no cuadran con tu herramienta | Bloque 3. Pide a tu agente que llame una vez a tu herramienta de predecir y te diga en qué campo viene el número |
| "Hoy no hay nada que mirar: ... no ha devuelto filas" | Tu búsqueda no encuentra nada, `leerFilas` lee otro campo, o la RLS no deja leer sin login | `ARGUMENTOS_BUSCAR` con menos filtros; `leerFilas`, en el bloque 2 |
| Siempre "Hoy no hay avisos" | Puede ser de verdad, o la regla lee una columna que no existe (no da error) | Parte 4: la regla, un momento, que se cumpla casi siempre |
| **Gemini y el modelo** | | |
| `"modelo": "plantilla"` y `"sin_gemini"` con "400", "API key not valid", "403" o "falta el secreto GEMINI_API_KEY" | La clave está mal copiada, no está o es la de pago del foro después del curso | La tuya, de AI Studio, en `GEMINI_API_KEY` (parte 1, paso 4). Sin clave, el modo fijo sale con plantilla y el agente no funciona |
| `"modelo"` distinto de `"modelo_pedido"` | El tuyo dio 503 o 429, o ese nombre no existe: ha contestado uno de reserva | No es un error: apúntalo. Si el nombre está mal escrito, corrígelo en `GEMINI_MODEL` |
| "Gemini no responde (...: 503, ...: 503 ...)" | Los modelos de la lista, saturados o sin cuota | Espera unos minutos o prueba otro `GEMINI_MODEL`. En fijo, el aviso sale igual, con la plantilla |
| `"modo": "fijo, porque el agente falló"` | Gemini no ha podido (caído, o no acepta tus herramientas) y el aviso ha salido en modo fijo | Lee `"error_del_agente"`. Prueba otro `GEMINI_MODEL`. Si es un 400 que habla de "schema", copia ese texto, sin claves, a tu agente o al docente |
| `"termino": false`, "Me he quedado sin vueltas" | Gemini ha pedido de una en una y se le han acabado las vueltas | Es el límite haciendo su trabajo. En `TAREA`, "de cinco en cinco"; o sube `MAX_VUELTAS` (bloque 6) |
| "Me he quedado sin tiempo (110 s)" | Render despertando y muchas llamadas: la plantilla para antes de que Supabase la corte a los 150 | Despierta tu `/health` antes; menos filas en `ARGUMENTOS_BUSCAR` |
| **Si te falta algo de antes** | | |
| Solo tienes el mini MCP (`tiempo_en` y la tuya) | No tiene buscar ni predecir: el modo fijo no encaja | Modo agente: `MODO = "agente"` (bloque 1) y, en el bloque 6, `CONTEXTO` y `TAREA` con tus dos herramientas. Los bloques 2 a 5 no los usa. Si sale "ha fallado el flujo fijo (el agente falló)" con "no tiene la herramienta buscar_pisos", el que ha fallado es Gemini: tu clave, u otro `GEMINI_MODEL` |
| No tienes ningún MCP | | El mini MCP de `sesion-04/tu-mcp.md` (unos 40 minutos). O el mínimo sin MCP: la parte 5 con tu `aviso-diario` (su respuesta no dice qué modelo contestó: apúntalo tú) |
| No hiciste la S5 | Faltan tu bot y sus secretos | La parte 1 de `sesion-05/tu-agente-programado.md` (tu bot, tu `chat_id`, tu clave de Gemini y tu `AGENTE_TOKEN`) y su tabla de secretos (parte 4, paso 1): unos 20 minutos. Con eso, `agente-mcp` funciona; la función y el reloj de ayer, después |
| **Telegram** | | |
| "Telegram respondió 400: Bad Request: chat not found" | No has escrito a tu bot, o el `chat_id` está mal | Escribe "hola" a tu bot y copia otra vez el `chat_id` |
| "Telegram respondió 401: Unauthorized" | El token del bot está mal | Cópialo otra vez de BotFather (`/mybots`, tu bot, API Token) |

Para cualquier otro error: copia el JSON que devuelve tu función, o la línea de los Logs (sin ningún token), y pégaselo a tu agente con "Mi agente con herramientas da este error. Lee apps/<mi-app>/supabase/functions/agente-mcp/index.ts y dime qué cambio. Solo los bloques CAMBIA AQUÍ".
