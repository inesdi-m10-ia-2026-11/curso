# Módulo 10 · Casos de Uso de Data Analytics e IA

Máster en Business Analytics e Inteligencia Artificial · Inesdi · Full Time · noviembre y diciembre de 2026

Aquí está lo que te llevas de cada sesión:

- **Las guías en Markdown**, para que se las pases tal cual a tu agente de programación (OpenCode, Claude Code, Codex, Gemini CLI...). Por ejemplo: copia la carpeta de la sesión en tu repositorio y dile a tu agente "lee sesion-01/de-cero-a-url.md y hazlo conmigo".
- **Las diapositivas en PDF**, al día siguiente de cada sesión.

Lo oficial (Guía Docente, Cronograma, entregas y notas) está en el aula virtual de Inesdi. Las guías de cada sesión también están allí, en PDF.

## Sesiones

| # | Fecha | Hito práctico | Materiales |
|---|---|---|---|
| 1 | Lun 23/11 | Idea aprobada (datos reales y algo que predecir) y primera página en Vercel desde GitHub | [sesion-01](sesion-01/) |
| 2 | Mar 24/11 | Tus datos en Supabase y una app con login, publicada en Vercel | [sesion-02](sesion-02/) |
| 3 | Mié 25/11 | Tu modelo servido como API en Render y usado desde tu app | [sesion-03](sesion-03/) |
| 4 | Jue 26/11 | Tu servidor MCP conectado a un asistente de IA. Comprobación: tus tres URLs | [sesion-04](sesion-04/) |
| 5 | Lun 30/11 | Tu agente programado que avisa por Telegram | [sesion-05](sesion-05/) |
| 6 | Mar 01/12 | Tu agente usa tu MCP como herramienta; cambiar su modelo | [sesion-06](sesion-06/) |
| 7 | Mié 02/12 | Claves fuera del código, permisos y pruebas mínimas; revisión en parejas | [sesion-07](sesion-07/) |
| 8 | Jue 03/12 | Revisión de 3 minutos con el docente; el documento de autoevaluación se entrega el viernes 04/12, antes de las 23:59 | |
| 9 | Mié 09/12 | Presentaciones: 8 minutos por alumno, obligatorias y presenciales | |

Cada tarde, de 16:30 a 21:30, con descanso de 18:30 a 19:00. La apertura de las 16:30 (el "truco del día") no se repite.

## Sesión 1

| Archivo | Para qué |
|---|---|
| [setup-paso-a-paso.md](sesion-01/setup-paso-a-paso.md) | Las cuentas y las herramientas del módulo: GitHub, Git, tu agente, Vercel, Supabase y Render |
| [de-cero-a-url.md](sesion-01/de-cero-a-url.md) | Tu idea en una frase, tu repositorio y tu primera página publicada en Vercel |
| [sparring-paco.md](sesion-01/sparring-paco.md) | Paco: sparring para tu idea, búsqueda de datos y mapa aproximado de tu proyecto |
| [tu-app-en-tu-cuenta.md](sesion-01/tu-app-en-tu-cuenta.md) | El prompt que crea el repo de tu app en tu cuenta y lo enlaza en tu cuaderno (`apps/`), y cómo publicarla en Vercel |
| [diapositivas-sesion-01.pdf](sesion-01/diapositivas-sesion-01.pdf) | Las diapositivas de la sesión, en PDF |

## Sesión 2

| Archivo | Para qué |
|---|---|
| [puesta-al-dia-s1.md](sesion-02/puesta-al-dia-s1.md) | La lista para llegar al hito de la sesión 1: tu cuaderno, tu app en tu cuenta y tu URL en Vercel |
| [tu-proyecto-en-documentos.md](sesion-02/tu-proyecto-en-documentos.md) | Brief, arquitectura, estado y tareas de tu proyecto, en tu cuaderno, con un solo prompt |
| [tu-app-con-datos.md](sesion-02/tu-app-con-datos.md) | Tus datos en Supabase y tu app con login, paso a paso |
| [diapositivas-sesion-02.pdf](sesion-02/diapositivas-sesion-02.pdf) | Las diapositivas de la sesión, en PDF |

## Sesión 3

| Archivo | Para qué |
|---|---|
| [de-los-datos-al-modelo.ipynb](sesion-03/de-los-datos-al-modelo.ipynb) | Práctica guiada en Colab, con los pisos de Madrid: de la predicción más tonta a un modelo que se equivoca la cuarta parte. Sin instalar nada |
| [tu-modelo-como-api.md](sesion-03/tu-modelo-como-api.md) | Tu modelo, entrenado con tus datos, publicado como API en Render y usado desde tu app, paso a paso |
| [revisa-mi-proyecto.md](sesion-03/revisa-mi-proyecto.md) | Un prompt para saber por dónde vas de verdad: tu agente comprueba cada pieza, te dice qué falta y te deja las tres tareas siguientes. Lo normal, una vez al día antes de cerrar |
| [avance-tu-modelo.md](sesion-03/avance-tu-modelo.md) | Si ya tenías la sesión 2 hecha: eliges qué predices, entrenas tu modelo con tus datos y lo guardas, en local |
| [diapositivas-sesion-03.pdf](sesion-03/diapositivas-sesion-03.pdf) | Las diapositivas de la sesión, en PDF, con las cuatro de reserva al final |

## Sesión 4

| Archivo | Para qué |
|---|---|
| [una-ia-pide-una-herramienta.ipynb](sesion-04/una-ia-pide-una-herramienta.ipynb) | Práctica guiada en Colab: haces a mano lo que hace un agente con un servidor MCP (conectarse, ver sus herramientas, llamarlas). El servidor de la clase ya está cerrado: usa la URL y el token de tu mini MCP |
| [tu-mcp.md](sesion-04/tu-mcp.md) | La guía de la sesión: conectas MCP a tu agente, publicas tu mini MCP y después el MCP de tu proyecto en Render. Con la parte 7 (tu MCP en Supabase, con login), la escalera y los retos |
| [mini-mcp/](sesion-04/mini-mcp/) | La base del mini MCP: el tiempo de cualquier ciudad, listo para publicar en Render y cambiar por tu caso |
| [plantilla-mcp/](sesion-04/plantilla-mcp/) | La plantilla para añadir el MCP a la API de tu proyecto |
| [madrid-ahora/supabase/](sesion-04/madrid-ahora/supabase/) | El ejemplo de la parte 7: un MCP en una Edge Function de Supabase, con login |
| [revisa-mi-proyecto.md](sesion-04/revisa-mi-proyecto.md) | El prompt para saber por dónde vas, con las piezas de la sesión 4 |
| [extra-rag.md](sesion-04/extra-rag.md) | Extra para quien ya tiene su MCP: RAG servido por tu MCP, con los archivos de apoyo en [extra-rag/](sesion-04/extra-rag/) |
| [diapositivas-sesion-04.pdf](sesion-04/diapositivas-sesion-04.pdf) | Las diapositivas de la sesión, en PDF, con las de reserva al final |

## Sesión 5

| Archivo | Para qué |
|---|---|
| [un-agente-en-40-lineas.ipynb](sesion-05/un-agente-en-40-lineas.ipynb) | Práctica guiada en Colab: montas un agente pequeño, pieza a pieza, sobre la muestra de Pisos Madrid. Primero un flujo fijo, después un modelo que pide herramientas y el bucle que lo convierte en agente |
| [tu-agente-programado.md](sesion-05/tu-agente-programado.md) | La guía de la sesión: tu agente en Supabase que te avisa por Telegram a la hora que programas, con su token |
| [plantilla-agente/](sesion-05/plantilla-agente/) | La plantilla de la función (`index.ts`) y el SQL del reloj con `pg_cron` (`cron.sql`) |
| [revisa-mi-proyecto.md](sesion-05/revisa-mi-proyecto.md) | El prompt para saber por dónde vas, con las piezas de la sesión 5 |
| [diapositivas-sesion-05.pdf](sesion-05/diapositivas-sesion-05.pdf) | Las diapositivas de la sesión, en PDF, con las de reserva al final |

## Sesión 6

| Archivo | Para qué |
|---|---|
| [es-un-chollo-de-tres-formas.ipynb](sesion-06/es-un-chollo-de-tres-formas.ipynb) | Práctica guiada en Colab: la misma pregunta contestada con una regla, con un LLM de salida cerrada y con un LLM a secas, y una tabla para compararlas |
| [tu-agente-con-herramientas.md](sesion-06/tu-agente-con-herramientas.md) | La guía de la sesión: tu agente pide los datos a tu MCP, en orden fijo o decidiendo él, y lo pruebas con dos modelos |
| [plantilla-agente-mcp/](sesion-06/plantilla-agente-mcp/) | La plantilla de la función `agente-mcp`, con los modos `fijo` y `agente` |
| [revisa-mi-proyecto.md](sesion-06/revisa-mi-proyecto.md) | El prompt para saber por dónde vas, con las piezas de la sesión 6 |
| [diapositivas-sesion-06.pdf](sesion-06/diapositivas-sesion-06.pdf) | Las diapositivas de la sesión, en PDF, con las de reserva al final |

## Sesión 7

| Archivo | Para qué |
|---|---|
| [rompe-pisos-madrid.ipynb](sesion-07/rompe-pisos-madrid.ipynb) | Práctica guiada en Colab: con la llave pública de una web lees pisos que aún no se han publicado y engañas a un agente; después, las defensas. Sin instalar nada |
| [seguridad-y-pruebas.md](sesion-07/seguridad-y-pruebas.md) | La guía de la sesión: tus claves fuera del código y del historial, tus tokens en su sitio, lo que encontró tu pareja arreglado y tus seis pruebas en `pruebas.md` |
| [revision-en-parejas.md](sesion-07/revision-en-parejas.md) | La hoja de la revisión en parejas: lo que miras en el proyecto de tu pareja, empezando por sus claves |
| [revisa-mi-proyecto.md](sesion-07/revisa-mi-proyecto.md) | El prompt para saber por dónde vas, con las piezas de la sesión 7 |
| [diapositivas-sesion-07.pdf](sesion-07/diapositivas-sesion-07.pdf) | Las diapositivas de la sesión, en PDF, con las de reserva al final |

## Otros repositorios

- [pisos-madrid](https://github.com/inesdi-m10-ia-2026-11/pisos-madrid): el proyecto de referencia que construye el docente en directo. No es para copiarlo: tú aplicas el mismo patrón a tu proyecto.

## Licencia

Materiales del curso bajo [Creative Commons Atribución 4.0 Internacional (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/deed.es): puedes compartirlos y adaptarlos citando la fuente. Los datos de terceros que se mencionan tienen su propia licencia.
