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

**Las partes 3 a 6, "Si vas por delante" y "Si algo falla" llegan a esta misma guía después de la demo.** Si ya tienes tu agente usando tu MCP, la escalera está en la diapositiva 21: pídemela.
