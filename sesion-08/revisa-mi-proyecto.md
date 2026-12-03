# Revisa mi proyecto (sesión 8)

Diez minutos para saber si llegas al 9 de diciembre con lo que dice tu documento: que tus URLs responden hoy, que tu autoevaluación dice lo que hay de verdad y tu borrador no lleva ninguna clave (las de la tabla 1.5 van solo en la plantilla), y que tu demo cabe en 5 minutos. Tres partes: un prompt para tu agente, lo que miras **tú** y lo que haces con el resultado.

Va después del prompt de la autoevaluación ("Tu autoevaluación, con tu agente", en el aula), no en su lugar. Aquel escribe tu documento sin llamar a tus URLs; este las comprueba desde fuera, sin ningún token.

## 1. Tu agente revisa

Con tu agente abierto en la carpeta de tu cuaderno, pega esto:

```text
Haz de revisor de mi proyecto antes de la presentación del 9/12 (sesión 8
del Módulo 10). Sé directo: dime qué hay y qué falta. No cambies código,
no ejecutes SQL y no despliegues nada; solo escribes los archivos del
cuaderno que te digo al final. No me pidas ninguna clave ni token, ni
los busques fuera de mis repos.

Lee autoevaluacion.md (o, si aún no existe, urls.md y estado.yaml),
todo.md, pruebas.md, arquitectura.md, decisiones.md y la bitácora de hoy.

1. MIS URLS, DESDE FUERA. Para cada URL pública de mi documento o de
   urls.md, haz una petición GET sin ningún token y dime el código de
   respuesta: mi web (tiene que dar 200), el /health de mi modelo (200;
   si tarda, Render está despertando: espera un minuto y repite una vez)
   y mi /mcp sin token (tiene que dar 401; si da 200, está abierto y es
   grave: dímelo el primero). No llames a /predict ni a nada que escriba.
2. EL MÍNIMO PARA APROBAR. Con eso, ¿funcionan hoy mi aplicación con
   datos, mi modelo como API y mi MCP? Es el mínimo de la guía docente;
   el agente suma. Dime cuál falta, si falta alguna.
3. MI DOCUMENTO DICE LA VERDAD. ¿Cada pieza que mi documento marca como
   "Funciona" responde en el punto 1? ¿Cada técnica con X está en mis
   archivos o en mi código? Lista lo que no cuadre.
4. NINGUNA CLAVE. Busca en autoevaluacion.md y en las imágenes que
   enlaza, por la forma de las claves: tokens de bot de Telegram (de 8 a
   10 cifras, dos puntos y 35 caracteres), claves de Gemini (AIza...),
   claves secretas de Supabase (sb_secret_), claves sk-..., y líneas con
   MCP_TOKEN, AGENTE_TOKEN o "Bearer" seguidas de un valor. Dime el
   archivo y la línea, nunca el valor. Las capturas no las puedes leer:
   recuérdame mirarlas yo.
5. MI DEMO CABE. Suma los tiempos de la sección 4 de mi documento. ¿Pasa
   de 5:00? Si pasa, propón qué recortar.
6. LAS TRES PREGUNTAS MÁS DIFÍCILES. Escríbeme las tres preguntas más
   difíciles que me puede hacer el docente el 9/12 sobre mi arquitectura,
   mis errores y mis decisiones, sacadas de mis archivos. Solo las
   preguntas: las respuestas las escribo yo, sin ti.
7. LAS TRES SIGUIENTES. Las tres tareas que más me acercan a presentar
   bien el 9/12, cada una de menos de una hora.

Escribe el resultado en revision/AAAA-MM-DD.md (la fecha de hoy), con una
tabla de los puntos 1 a 5 (bien, a medias o falta, con la prueba) y las
preguntas del punto 6 con un hueco debajo de cada una para mi respuesta.
Pon las tres tareas en todo.md y haz commit y push en el cuaderno.
Ninguna clave, token ni contraseña en lo que escribas.
```

## 2. Lo que miras tú

- **Tu entrega en el aula:** en la Actividad, tu PDF sale como enviado, con la fecha y la hora. Si subiste un borrador, que el último sea el definitivo.
- **Tu PDF, abierto:** todas las secciones, las capturas y la firma, sin nada cortado.
- **Tus capturas,** una a una: ninguna clave ni token, tampoco en la barra de direcciones. Tu agente no puede leerlas.
- **Tus URLs en una ventana de incógnito:** como las verá el docente, sin tu sesión.
- **"Ideas y URLs":** tus enlaces, al día. Ninguna clave, ningún token, ninguna contraseña.

## Qué hacer con el resultado

- **Tu `/mcp` da 200 sin token:** lo primero. Tu MCP está abierto: vuelve a poner el token (sesión 4) y comprueba que da 401.
- **Falta una pieza del mínimo:** es tu tarea hasta el 9/12, antes que cualquier otra. Si no llegas, dilo en tu documento y en tu presentación: qué falta y qué has intentado.
- **Tu documento dice "Funciona" y no responde:** o lo arreglas, o cambias el documento a "A medias" y lo vuelves a subir antes del viernes 04/12 a las 23:59. El 9/12 se presenta lo que dice el documento.
- **Una clave en tu documento o en una captura:** quítala, vuelve a sacar el PDF y súbelo otra vez. Y cambia esa clave (sesión 7, parte 1): ya ha salido de tu portátil.
- **Tu demo pasa de 5 minutos:** recorta por donde dice tu agente y cronométrala (escalón 1 de `cierra-tu-proyecto.md`).
- **Las tres preguntas:** contéstalas tú, por escrito y en voz alta, sin tu agente (escalón 3).
- **Todo bien y te sobra tiempo:** "Si vas por delante", en [`cierra-tu-proyecto.md`](cierra-tu-proyecto.md).
