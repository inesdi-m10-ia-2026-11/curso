# Sesión 8: cierra tu proyecto

Módulo 10 · Sesión 8 · jueves 03/12/2026

**Hecho** = has tenido tu revisión de 3 minutos con el docente y tu autoevaluación, firmada y en PDF, está entregada en la Actividad del aula virtual **antes del viernes 04/12 a las 23:59**.

Hoy no hay pieza nueva: es el último día de trabajo del proyecto en clase. Puedes seguir mejorándolo hasta el 9/12; ese día presentas lo que diga tu documento.

| Parte | Qué | Dónde | Hacia las |
|---|---|---|---|
| 1 | El mínimo para aprobar, comprobado | Tu navegador y tu terminal | 16:45 |
| 2 | El check de ayer, si no lo hiciste | [`revision-en-parejas.md`](../sesion-07/revision-en-parejas.md) (sesión 7) | Antes del descanso |
| 3 | Tu revisión de 3 minutos | Tu mesa | De 16:45 a 20:25 |
| 4 | RAG, con un select (solo para entender) | Las diapositivas y [`rag-en-supabase.md`](rag-en-supabase.md), desde las 19:30 | 19:05 a 19:30 |
| 5 | El 9 de diciembre | Aquí | 20:30 |
| 6 | Cierra el día y tu autoevaluación | Tu agente, la plantilla y el aula | 20:40, y antes del viernes 04/12 a las 23:59 |
| 7 | Antes de irte | [`revisa-mi-proyecto.md`](revisa-mi-proyecto.md) | 21:20 |

> **Si llegas a las 19:00**
>
> 1. `git pull` en tus repos y tu agente abierto ("Lo que necesitas").
> 2. Pide tu revisión de 3 minutos: levanta la mano cuando acabe la RAG, a las 19:35.
> 3. La parte 1 y, si no hiciste ayer la revisión en parejas, la parte 2 con otro que tampoco la hizo.
>
> Lo mínimo de lo que te has perdido: **en tu system prompt, nada que no puedas enseñar**; se puede sacar, y lo que protege tus datos va en el código y en la base de datos. **La autoevaluación se entrega el viernes 04/12 antes de las 23:59, en PDF, en el aula. Es obligatoria.** La RAG empieza a las 19:05: llegas a tiempo.

## Lo que necesitas

- **Tus repos en tu portátil:** el cuaderno, el de tu app y, si lo tienes aparte, el de tu MCP o tu modelo. Con `git pull` hecho en cada uno.
- **Tu proyecto publicado:** tu web, tu `/health`, tu `/mcp` y tu agente.
- **Tu agente de código** abierto en la carpeta de tu cuaderno.
- **Para la autoevaluación:** Word o Google Docs, y el aula virtual (Actividades: la plantilla, el prompt "Tu autoevaluación, con tu agente" y la Actividad de entrega).

**La regla de siempre:** una clave o un token nunca va a un chat, al foro, a un compañero ni a un archivo de tus repos. La única excepción es la tabla 1.5 de tu autoevaluación: las claves para que el docente arranque tu proyecto en local (sin las de IA), que pegas tú a mano y que en enero cambias todas. Nunca en las capturas.

---

## Parte 1: el mínimo para aprobar, comprobado

La guía docente (5.3): **para aprobar, tu aplicación con datos, tu modelo como API y tu MCP tienen que funcionar y estar accesibles el 9 de diciembre. El agente suma nota.** Compruébalo desde fuera, como lo hará el docente:

1. **Tu web** abre en una ventana de incógnito y enseña tus datos.
2. **Tu modelo:** `/health` responde. Si Render está dormido, tarda un minuto: espera y recarga.
3. **Tu MCP:** sin token, `/mcp` tiene que dar **401** (la puerta cerrada). Con tu asistente, una pregunta que use una herramienta.
4. **Tu agente** (suma): el último aviso, en tu Telegram.

Para ver el código de respuesta de tu `/mcp` sin token, cambia la URL por la tuya:

**Mac, Linux o Git Bash:**

```bash
curl -s -o /dev/null -w "%{http_code}\n" https://tu-modelo.onrender.com/mcp
```

**Windows PowerShell** (escribe `curl.exe`, no `curl`: en Windows PowerShell, `curl` es otro comando):

```powershell
curl.exe -s -o NUL -w "%{http_code}" https://tu-modelo.onrender.com/mcp
```

Tiene que salir `401`. Si sale `200` sin token, tu MCP está abierto: es lo primero que arreglas hoy (sesión 4, la parte del token). Con la misma línea y tu `/health`, tiene que salir `200`.

**Lo que no funcione, a `todo.md`,** y por ahí empiezas. Lo que ya funciona, no lo toques: hoy se cierra.

## Parte 2: el check de ayer, si no lo hiciste

Si ayer no hiciste la revisión en parejas, hoy la haces con otro que tampoco la hizo: [`revision-en-parejas.md`](../sesion-07/revision-en-parejas.md), con las recetas y las seis pruebas de [`seguridad-y-pruebas.md`](../sesion-07/seguridad-y-pruebas.md). Lo que os encontréis, a vuestra bitácora.

**Si no tienes pareja,** hazte la hoja tú: las cinco comprobaciones desde fuera en tu propio proyecto y las demás con tu código. Cuenta igual. Y si ya la hiciste ayer, que la hoja esté en tu bitácora o en `revision/`, y tus seis pruebas en `pruebas.md`.

## Parte 3: tu revisión de 3 minutos

El docente pasa por tu mesa. No es una nota: te dice si con lo que tienes llegas al mínimo para aprobar y, si no, qué te falta (guía docente, 5.3). En esos 3 minutos:

- abre tu web, tu `/health` y tu `/mcp` (la parte 1);
- mira la hoja de la revisión en parejas o tu `pruebas.md`;
- si traes el borrador de tu autoevaluación, míralo con él.

Tenlo todo abierto en pestañas antes de que llegue. Si entrenaste tu modelo con datos que generó tu agente, dilo: tu error sale de esos datos, y tiene que estar en tu autoevaluación.

## Parte 4: RAG, con un select

A las 19:05, 25 minutos para entender cómo busca RAG por dentro: qué es un embedding, dónde se guarda (tu Supabase, con pgvector) y que buscar es un select. **No es para montarlo hoy.** Si quieres, el fin de semana: [`rag-en-supabase.md`](rag-en-supabase.md), en `curso` desde las 19:30, con el select de clase y el camino entero del extra de la sesión 4.

## Parte 5: el 9 de diciembre

- **8 minutos: 5 de demo y 3 de preguntas.** Obligatoria y presencial, con turno fijo, desde las 16:30 en el Aula 106. Los turnos te llegan antes.
- **Presentas lo que dice tu documento:** es tu guion. Una demo rápida de tu app y de tu Telegram.
- **Las preguntas,** sobre todo del docente; las de tus compañeros, si sobra tiempo. Sobre tu arquitectura, tus errores y tus decisiones. Contestas tú, sin portátil ni agente, salvo que te pidan "enséñame dónde".
- **¿Necesitas una franja?** Escríbelo en tu documento, al final de la sección 4 ("Tu franja el 9 de diciembre").
- **¿No puedes venir?** Por motivos médicos o de fuerza mayor, con justificante: una presentación online antes del 15 de diciembre, con nota máxima 8,0. Sin causa justificada, la actividad de recuperación.

**Tus 5 minutos, en el orden de Pisos Madrid** (es el que sugiere la plantilla; cámbialo si tu proyecto pide otro):

| Tiempo | Qué enseñas |
|---|---|
| 0:30 | La pregunta de tu proyecto |
| 0:30 | Tus datos y su licencia |
| 1:00 | Tu web |
| 1:00 | Tu modelo y cómo lo evaluaste |
| 1:00 | Un asistente de IA usando tu MCP |
| 0:30 | El aviso de tu agente en el móvil |
| 0:30 | Qué falló y cómo lo arreglaste |

**La nota** (guía docente, 5.3 y 5.4): 100 % tu proyecto. Complejidad técnica, 50 % (piezas funcionando e integradas, datos y arquitectura); técnicas del módulo, 30 %; presentación y resolución de problemas, 20 %. Para aprobar, la parte 1. La autoevaluación es obligatoria. La puntualidad suma hasta +0,5.

## Parte 6: cierra el día y tu autoevaluación

**1. Cierra el día (5 minutos).** En tu agente, abierto en tu cuaderno:

```text
Cierra el día en mi cuaderno:

1. Repasa lo que hemos hecho hoy: esta conversación y el historial de git
   de hoy (git log --since=midnight) en el cuaderno y en el repo de mi
   app.
2. Escribe bitacora/AAAA-MM-DD.md (la fecha de hoy) con cuatro apartados
   cortos: qué quería conseguir, qué te pedí (los dos o tres prompts que
   funcionaron, tal cual), qué falló y cómo lo arreglamos, y qué he
   aprendido. Que suene a mí, sin adornos.
3. Añade un quinto apartado, "Cómo llego al 9/12": lo que me dijo el
   docente en la revisión de 3 minutos (te lo cuento yo), qué funciona
   hoy y qué me falta.
4. Actualiza estado.yaml (sesion: 8; el estado de cada pieza, sin cambiar
   las claves) y todo.md con lo que haré antes del 9/12.
5. Commit y push en el cuaderno. Ninguna clave, token ni contraseña en
   nada de lo que escribas.
```

**2. Tu autoevaluación.** En el aula, en Actividades, abre **"Tu autoevaluación, con tu agente"** y sigue sus cinco pasos:

1. Tu cuaderno al día y tu agente abierto en él.
2. El prompt: tu agente escribe `autoevaluacion.md` con las secciones de la plantilla. Marca `[COMPROBAR]` lo que no puede comprobar y `[FALTA URL]` lo que no está escrito.
3. Lo revisas tú: todo es verdad, cada URL abre hoy, ninguna clave.
4. Lo pasas a la plantilla (Word o Google Docs), con tus capturas.
5. Firmas, lo pasas a PDF y lo subes a la Actividad.

**Antes del viernes 04/12 a las 23:59.** Lo que no acabes en clase, en casa. Si el aula no te deja entregar, escribe al docente por el aula antes de esa hora y guarda tu PDF tal como está.

Tu documento lo lee un agente que ayuda al docente a preparar tus preguntas. Lo que firmas dice que no tiene nada oculto: ni texto invisible ni instrucciones para una IA.

## Parte 7: antes de irte

- El prompt de [`revisa-mi-proyecto.md`](revisa-mi-proyecto.md) de hoy, con tu agente: comprueba que tus URLs responden, que tu documento no lleva claves y que tu demo cabe en 5 minutos.
- **El miércoles 9/12, trae:** tu portátil y su cargador, con tu demo abierta en pestañas; Render despierto en los 15 minutos de antes (se duerme a los 15 minutos sin uso); un plan B con capturas o un vídeo corto de cada pieza; tu clave de AI Studio (la de pago dura hasta ese día); y tus enlaces en "Ideas y URLs".

---

## Si vas por delante

Siete escalones, de fácil a difícil. Todos mejoran tu presentación del 9/12; ninguno es una pieza nueva. El 2, el 5 y el 6 tienen diapositiva de reserva: llama al docente y te la enseña en dos minutos.

1. **Tu demo, cronometrada.** Hazla entera dos veces, en voz alta, con un cronómetro: los 5 minutos de la parte 5. **Hecho cuando** las dos veces cabe en 5 minutos y has apuntado en `todo.md` qué recortas si un día va lenta.
2. **Tu plan B, grabado.** Una captura o un vídeo corto de cada pieza funcionando, en una carpeta que abres sin internet. En Mac, **Cmd+Shift+5** y el botón de grabar; para parar, el botón de la barra de menús. En Windows 11, la herramienta **Recortes** en modo vídeo, o **Windows+Alt+R** (graba la ventana activa); si no te sale, capturas con **Windows+Shift+S**. **Hecho cuando** con la wifi apagada enseñas cada pieza desde esa carpeta.
3. **Las tres preguntas más difíciles.** Pídele a tu agente las tres preguntas más difíciles que te pueden hacer sobre tu arquitectura, tus errores y tus decisiones (con `revisa-mi-proyecto.md`, punto 6), y contéstalas tú, en voz alta y sin él. **Hecho cuando** las tres tienen tu respuesta, escrita por ti, en tu cuaderno.
4. **Tu README como portafolio.** En el repo de tu app: qué hace en dos frases, sus URLs, una captura y cómo se arranca en local. Sin claves: las variables, con su nombre y un marcador. **Hecho cuando** alguien que no te conoce entiende tu proyecto leyendo solo el README.
5. **Tu arquitectura en Mermaid.** Pídele a tu agente: "Lee arquitectura.md y urls.md y dibuja mi arquitectura en un bloque mermaid en README.md: cada pieza, dónde vive y quién llama a quién. Sin claves ni tokens." GitHub [dibuja solo esos bloques](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams). **Hecho cuando** el diagrama sale en tu README y cada flecha la sabes explicar.
6. **RAG en tu proyecto.** El camino de [`rag-en-supabase.md`](rag-en-supabase.md), con el extra de la sesión 4. Es el más largo (de 90 a 120 minutos): solo si tienes todo lo demás. **Hecho cuando** tu agente responde sobre tu texto con `buscar_en_textos` y cita la fuente y la página.
7. **Una idea de la lista,** de las de abajo, terminada y explicada en tu README. **Hecho cuando** funciona y está en tu README; si es antes de entregar, también en tu documento.

## Ideas para ir más allá

Para después del 9/12, o para quien va muy por delante. Una línea por idea y su enlace; ninguna hace falta para aprobar.

**Dentro de tu stack**

- **`pg_cron`:** que algo pase solo, como un resumen semanal por Telegram o recalcular algo cada noche. [Supabase Cron](https://supabase.com/docs/guides/cron).
- **Realtime de Supabase:** tu web se actualiza sola cuando cambia una tabla. [Realtime](https://supabase.com/docs/guides/realtime).
- **Storage de Supabase:** fotos o PDF de tus usuarios, con su RLS. [Storage](https://supabase.com/docs/guides/storage) y [su control de acceso](https://supabase.com/docs/guides/storage/security/access-control).
- **Login con Google,** en Supabase Auth. [Login con Google](https://supabase.com/docs/guides/auth/social-sign-in/auth-google).
- **`/info` en tu API:** la versión de tu modelo, con qué datos se entrenó y su error, a la vista; y un aviso si lo real se aleja de lo predicho.
- **Tu bot conversa y pide confirmación** con un botón antes de hacer algo. [Botones en línea de Telegram](https://core.telegram.org/bots/api#inlinekeyboardmarkup).
- **Evals:** diez preguntas fijas a tu agente, con lo que debería contestar, que repites cada vez que cambias el prompt o el modelo. [Evaluación en LangSmith](https://docs.langchain.com/langsmith/evaluation), como ejemplo de herramienta.
- **RAG con pgvector:** lo de hoy, en [`rag-en-supabase.md`](rag-en-supabase.md).

**Otros stacks**

- **n8n:** el mismo agente, con nodos en vez de código; se puede instalar en tu propio servidor. [Documentación](https://docs.n8n.io/).
- **LangGraph,** para agentes con más pasos, con [LangSmith](https://docs.langchain.com/langsmith/home) para ver cada paso. [LangGraph](https://docs.langchain.com/oss/python/langgraph/overview).
- **Streamlit:** una app de datos solo en Python. [Documentación](https://docs.streamlit.io/).
- **Next.js con el AI SDK de Vercel:** una web con un chat que usa tus herramientas. [AI SDK](https://ai-sdk.dev/docs/introduction).
- **Tu agente en un VPS, siempre encendido:** por ejemplo [Hermes Agent](https://github.com/NousResearch/hermes-agent), con [Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/) o [Tailscale](https://tailscale.com/docs/how-to/quickstart) para llegar a él sin abrir puertos.

---

## Si algo falla

| Síntoma | Qué haces |
|---|---|
| `/health` no responde | Render dormido: espera un minuto y recarga. Si sigue, mira los Logs de Render |
| `/mcp` da 200 sin token | Tu MCP está abierto: el token es lo primero que arreglas hoy |
| `/mcp` da 404 | La URL no es la de tu MCP: mira `urls.md` y la ruta en tu servidor |
| En PowerShell, `curl` pide parámetros o da un error raro | Escribe `curl.exe`, no `curl` |
| Tu agente te pide una clave "para comprobar" | No se la des. Para comprobar tus URLs desde fuera no hace falta |
| No tienes Word | Google Docs, gratis con tu cuenta de Google (el prompt del aula, paso 4) |
| El aula no te deja entregar | Escribe al docente por el aula antes del viernes 04/12 a las 23:59 y guarda tu PDF |

## Qué está probado

- **El comando de Mac, Linux o Git Bash de la parte 1,** ejecutado el 03/12/2026 contra un `/mcp` con token (sale `401`) y contra un `/health` (sale `200`). **El de Windows PowerShell, sin probar en un Windows.**
- **Los atajos de grabación del escalón 2,** sin probar. Si alguno no te sale, capturas: también valen.
- **Los enlaces de "Ideas para ir más allá",** abiertos el 03/12/2026.
