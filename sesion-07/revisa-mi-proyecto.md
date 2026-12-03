# Revisa mi proyecto (sesión 7)

Diez minutos para saber si tu proyecto está bien cerrado: que ninguna clave está en tus repos ni en su historial, que cada tabla deja ver solo lo que debe, que los tokens de tu agente de código viven en tu configuración de usuario y que tu agente no tiene más permisos de los que necesita. Tres partes: un prompt para tu agente, lo que miras **tú** (porque tu agente no debe ver tus claves) y lo que haces con el resultado.

## 1. Tu agente revisa

Con tu agente abierto en la carpeta de tu cuaderno, pega esto:

```text
Haz de revisor de seguridad de mi proyecto (sesión 7 del Módulo 10). Sé
directo: dime qué hay y qué falta. No cambies código, no ejecutes SQL y
no despliegues nada; solo los archivos del cuaderno que te digo al final.
No me pidas ninguna clave ni token, ni los busques en mi ordenador fuera
de mis repos.

Lee urls.md, decisiones.md, pruebas.md, revision/ (la hoja de mi pareja
de hoy) y, en el repo de mi app, la carpeta sql/ (o supabase/migrations/),
el código de mi web y apps/<mi-app>/supabase/functions/.

1. CLAVES EN MIS REPOS. Busca en el cuaderno y en el repo de mi app,
   también en el historial (git log -p): tokens de bot de Telegram (de 8
   a 10 cifras, dos puntos y 35 caracteres), claves de Gemini (AIza...),
   claves secretas de Supabase (sb_secret_, o service_role seguido de una
   clave), claves sk-..., y líneas con MCP_TOKEN, AGENTE_TOKEN o
   "Authorization: Bearer" seguidas de un valor que no sea un marcador
   como <tu token>. Dime el archivo y la línea, nunca el valor.
2. CONFIGURACIÓN EN EL REPO. ¿Hay un .env, .mcp.json, opencode.json o
   mcp_config.json dentro de algún repo? ¿Están en .gitignore?
3. MI WEB. ¿El código de mi web lleva solo la llave publicable de
   Supabase? Cualquier otra clave en el HTML o el JavaScript es grave:
   dímelo el primero.
4. LA RLS. Por cada tabla que veas en mi SQL: ¿tiene la RLS encendida?
   ¿Qué políticas tiene y para quién (anon, authenticated)? Marca las que
   dicen using (true) y pregúntame si esa tabla debe ser pública entera.
   Si no encuentras el SQL, dímelo: lo miro yo en el panel (parte 3).
5. MI AGENTE. En el código de mi función: ¿comprueba un token antes de
   hacer nada? ¿Comprueba que el chat_id es el mío antes de contestar o
   mandar algo? ¿Tiene límite de vueltas y de tiempo? ¿Qué herramientas
   pueden escribir o mandar algo fuera? Con la tríada (datos privados,
   contenido de fuera, un canal hacia fuera): ¿cuáles tiene y cuál está
   cortada en el código?
6. MI MODELO. ¿El modelo de entrada de /predict tiene límites en los
   campos numéricos (Field con gt, ge, le)? ¿Qué devolvería con un valor
   imposible?
7. MIS PRUEBAS. ¿Existe pruebas.md con las seis pruebas, lo que tiene que
   salir y el resultado de hoy? ¿Alguna falla sin tarea en todo.md?
8. LA HOJA DE MI PAREJA. ¿Está en revision/? Cada "mal", ¿tiene su
   tarea en todo.md o está arreglado?
9. LAS TRES SIGUIENTES. Las tres tareas que más me acercan a tener el
   proyecto cerrado y seguro para presentarlo el 9 de diciembre, cada una
   de menos de una hora.

Escribe el resultado en revision/AAAA-MM-DD.md (la fecha de hoy), con una
tabla de los puntos 1 a 8 (bien, a medias o falta, con la prueba).
Actualiza estado.yaml (la pieza "seguridad"; no cambies las claves), pon
las tres tareas en todo.md y haz commit y push en el cuaderno. Ninguna
clave, token ni contraseña en lo que escribas.
```

## 2. Lo que buscas tú: tus claves

Tu agente busca por la forma de las claves. Tus tokens propios (el de tu MCP, tu `AGENTE_TOKEN`) no tienen forma fija: los buscas tú, tal cual, sin que se vean. Son los pasos 1 y 2 de la parte 1 de [`seguridad-y-pruebas.md`](seguridad-y-pruebas.md), con los comandos de Mac y de Windows. Si ya los hiciste hoy y no has tocado tus repos desde entonces, no hace falta repetirlos.

## 3. Lo que miras tú en el panel de Supabase

- **Advisors, Security Advisor:** ningún aviso "RLS disabled in public" ni nada en rojo. Si hay alguno, la parte 4 de la guía (comprobación 9).
- **Authentication, Policies:** cada tabla con la RLS encendida y, en cada política, para quién es y qué deja ver. Una política `using (true)` para `anon` solo en tablas que deben ser públicas enteras.
- **Edge Functions, Secrets:** solo nombres. Que estén los que usan tus funciones y ninguno que ya no uses (si cambiaste una clave hoy, que el valor sea el nuevo).
- **Authentication, Users:** el usuario de prueba de hoy. Cuando tu pareja acabe, cámbiale la contraseña o bórralo: era para la revisión.
- **"Ideas y URLs":** tu publicación de hoy, captura incluida, y las de días anteriores. Ninguna clave, ningún token, ninguna contraseña.

## Qué hacer con el resultado

- **Una clave en un repo, en tu web o en el foro:** cámbiala ya (parte 1, paso 3 de la guía). Borrarla no basta.
- **Un `.env`, `.mcp.json` u `opencode.json` dentro de un repo:** cambia lo que lleve dentro y pásalo a tu configuración de usuario (parte 2, paso 1).
- **Una tabla privada que se ve sin sesión, o una política `using (true)` que no debería:** parte 4, comprobaciones 2 a 4. Después, la URL de la prueba 2 otra vez.
- **Tu función sin token, o tu bot que contesta a cualquiera:** parte 4, comprobaciones 7 y 8.
- **Tu agente con las tres patas de la tríada:** corta una en el código, normalmente la de mandar fuera (solo tu `chat_id`). Escríbelo en `decisiones.md`.
- **`/predict` sin límites:** parte 4, comprobación 5.
- **Falta `pruebas.md` o la hoja de tu pareja:** escríbelas ahora (partes 3 y 5). Es lo que enseñas el 9 de diciembre cuando te pregunten por seguridad.
- **Todo bien y te sobra tiempo:** "Si vas por delante", en la guía de hoy.
