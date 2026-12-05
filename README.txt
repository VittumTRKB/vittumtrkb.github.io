VITTUM TRADUCCIONES — versión 0.7

1. Extrae el ZIP. Abre index.html en Chrome, Firefox u otro navegador.
2. Mantén mascota.webp junto a index.html.
3. Para modificar el catálogo sin código, abre index.html localmente, pulsa Editor local, elige un proyecto o crea uno nuevo, guarda y exporta el HTML. Reemplaza el index.html anterior por el exportado. Los cambios no se publican automáticamente. Guarda los campos del proyecto antes de exportar.
4. Publicación: crea un repositorio público en GitHub, sube index.html y mascota.webp a la raíz. En Settings > Pages, elige Deploy from a branch, rama main y /(root), y guarda. La dirección la proporciona GitHub. El editor no se muestra en el sitio público.
5. Para publicar parches, usa un enlace HTTPS o sube el archivo de parche al repositorio y escribe su ruta relativa en el editor. No publiques ROMs ni juegos completos. Se pueden añadir capturas y portadas de la misma manera.

La ficha de Claymore refleja avances comunicados, no una traducción terminada. No hay parches, portadas oficiales, capturas ni datos de contacto incorporados aún. El título usa letras góticas Fraktur en trazados SVG integrados. No requiere instalar fuentes ni conexión.


Versión 0.2: selector ES/EN, campos de traducción inglesa en el editor y nuevo grabado. El idioma se guarda localmente si el navegador lo permite.

Versión 0.3: sección Apoyo / Support. En el Editor local, al final, introduce tus enlaces públicos HTTPS de Ko-fi y PayPal, y exporta el HTML. No se inventan cuentas ni se procesan pagos en el sitio. Los enlaces vacíos no son clicables.

Versión 0.4: cambio exclusivo de tipografía del nombre de marca en la cabecera y página inicial. Se conservan el logotipo, catálogo, idiomas y sección de apoyo.

Versión 0.5: subcategorías PS2 y NDS. Se clasifican automáticamente por plataforma (PS2/PlayStation 2, NDS/Nintendo DS). El buscador móvil está arriba y permite buscar en todo el catálogo con el botón Buscar.

Versión 0.6 — Notificarme / Notify me
IMPORTANTE: Para activar los avisos, sustituye las instrucciones de publicación del paso 4 por las siguientes:
1. Sube todo el contenido del ZIP al repositorio público, incluida la carpeta oculta .github/workflows y scripts. Conserva los recursos y parches que ya existan. Usa la rama main.
2. En Settings > Pages > Build and deployment > Source, elige GitHub Actions. Ejecuta el flujo «Publish Vittum and release feed» desde Actions si no se inicia automáticamente. El flujo publica el sitio y genera feed.xml en la raíz. No hacen falta claves de correo. No habilites otro flujo de Pages a la vez.
3. Abre la URL pública de la página y comprueba que /feed.xml (dentro de la ruta del repositorio) funciona. Crea una cuenta en https://follow.it/ y registra la URL completa del feed.xml. Sigue los pasos de verificación de propiedad que indique el proveedor.
4. Obtén la URL de acción pública del formulario de suscripción y su método (GET o POST) del código de follow.it. En el Editor local, al final, sección Avisos por correo, copia esos datos. Exporta index.html y reemplázalo en GitHub. No pongas claves privadas ni contraseñas en el HTML.
5. Prueba una suscripción con tu propio email y completa la confirmación; elige Single emails si quieres avisos por separado. El proveedor administra las bajas. El plan gratuito puede mostrar publicidad en los correos y consultar el feed cada seis horas, además de los posibles retrasos de entrega.
6. Para avisar de una nueva traducción, crea/edita la ficha en el editor, marca el estado «Publicado», proporciona un enlace de parche válido, guarda y exporta index.html. Publica ese archivo (y el parche si es local) en GitHub. El flujo regenerará el RSS y follow.it detectará la nueva entrada. Solo se avisa de la primera publicación por ID de proyecto; las correcciones de texto o versiones del mismo ID no crean avisos nuevos. No cambies el ID de un proyecto publicado. Si quieres una ficha independiente por idioma, crea proyectos diferentes.
7. Prueba el envío real con un lanzamiento verdadero o un feed privado de prueba antes de anunciar la suscripción. Hasta introducir el endpoint, el formulario está deshabilitado y no guarda ni envía correos. Nunca se almacena la lista de seguidores en el repositorio.

Versión 0.7: filtros por plataforma y estado, orden por fecha de primera publicación (más recientes o más antiguas). Las fechas se calculan durante el despliegue a partir del primer commit en que cada proyecto tiene estado Publicado y un enlace de parche válido, igual que el RSS; se muestran en horario de Argentina. No se usa el año de lanzamiento del videojuego ni la fecha de modificación. Los proyectos sin fecha aparecen al final en ambos órdenes. En la vista local no se simulan fechas. Se actualiza también el encabezado del inicio.


Versión 0.11 — Comentarios públicos por juego (giscus)
1. En GitHub, usa un repositorio público, activa Settings > General > Discussions y crea una categoría de comentarios de tipo abierta (por ejemplo, General). Instala https://github.com/apps/giscus en ese repositorio.
2. En https://giscus.app/ introduce usuario/repositorio y elige la categoría. Usa la opción de mapeo por término específico (specific) y coincidencia estricta. Del código generado copia solo data-repo, data-repo-id, data-category y data-category-id.
3. Abre index.html localmente, entra al Editor local y rellena los cuatro campos de Configuración de comentarios. Exporta el sitio y sustituye index.html en GitHub; conserva el resto de archivos. No uses tokens ni claves.
4. La sección se activa en la web publicada. Cada juego emplea su ID permanente como término específico (Vittum · ID), no la ruta general, el idioma ni el título. No cambies los IDs existentes, ni la categoría o repositorio sin migrar los hilos.
5. Abre dos fichas, comprueba que los hilos sean distintos y que la misma ficha en ES/EN conserve los comentarios. Prueba publicación con una cuenta de GitHub y lectura sin iniciar sesión. Los comentarios se moderan desde GitHub Discussions. Se requiere cuenta de GitHub para escribir/reaccionar, pero no para leer. No se guardan comentarios ni correos localmente. La vista local muestra un aviso en vez de simular comentarios.


Versión 0.12 — Peticiones y votación pública
1. Abre index.html localmente y navega a Peticiones. «Probar votación de ejemplo» solo simula un voto en memoria; no transmite datos. Los títulos iniciales son ejemplos, no una lista de obras sin traducción comprobada.
2. Crea un proyecto Supabase, abre SQL Editor y ejecuta setup/peticiones.sql UNA vez. Crea la primera ronda, funciones protegidas, límites y restricciones. No publiques claves secretas. En Authentication habilita GitHub como proveedor OAuth: https://supabase.com/docs/guides/auth/social-login/auth-github ; configura la URL de callback que indica Supabase en GitHub y permite la URL publicada del sitio con ?requests=1 en Redirect URLs (y Site URL). El secreto OAuth permanece en Supabase, no en GitHub Pages.
3. En el Editor local de Vittum, introduce URL del proyecto (https://...supabase.co) y clave pública sb_publishable_... en Configuración de peticiones. Exporta index.html y publica con el resto del ZIP. No uses service_role ni sb_secret_.
4. El ranking es público. Para proponer/votar se requiere iniciar sesión con GitHub. Una cuenta = un voto por ronda; proponer asigna el voto al título, que se puede cambiar. Máximo cinco propuestas nuevas por cuenta/ronda. No garantiza una persona por cuenta. El ranking se actualiza tras votar o con Actualizar ranking. No publica identidades de votantes. Revisa y modera propuestas en la tabla vittum_proposals desde Supabase; eliminar una elimina los votos correspondientes. No se debe eliminar una cuenta sin considerar su voto.
5. Para cerrar: SQL Editor: UPDATE public.vittum_rounds SET is_open=false WHERE is_open; el primer puesto será el de mayor número de votos (si hay votos); si hay empate, Vittum decide. Guarda los resultados si quieres mostrarlos históricamente; la web muestra la ronda más reciente. Para otra ronda: INSERT INTO public.vittum_rounds(title) VALUES ('Ronda 2 / Round 2'); no borres rondas anteriores.
6. El buscador incluye una selección inicial y el flujo de GitHub Actions intenta importar títulos de los DAT de Libretro Database (https://github.com/libretro/libretro-database), sin ROM ni hashes. Si una fuente falla, se conserva la lista inicial y la propuesta manual. Al filtrar Visual Novel, se intenta consultar VNDB Kana (https://api.vndb.org/kana); si falla, sigue disponible el catálogo inicial y propuesta manual. La cobertura no es universal y no verifica traducciones existentes. Alias/ediciones pueden requerir moderación. Verifica traducción previa, viabilidad, derechos y contenido antes de elegir proyecto.
7. Prueba en producción: dos cuentas distintas votan el mismo título, una cambia de voto, una intenta volver a votar el mismo título; el total no se duplica. Cierra ronda y verifica que no admite votos. Prueba ES/EN, móvil, propuesta manual, OAuth, y catálogo importado. El SQL, OAuth y conexiones externas no se han ejecutado en el entorno local. Consulta precios y cuotas de Supabase antes de activarlo. No hay servicio conectado por defecto.

Versión 0.15 — preparación editorial y utilidades
- En el Scriptorium: proyectos en desarrollo/pruebas, porcentaje opcional medido; nunca se estima automáticamente. En Editor local agrega género, idioma original, formato de parche, hash verificado (algoritmo + valor), compatibilidad, porcentaje, colaboradores, portada y fuente. Guarda cada ficha antes de exportar.
- Comparación: sube dos capturas reales de la misma escena e introduce sus rutas en los campos Captura original/traducida. Claymore tiene una referencia de portada japonesa en LaunchBox; todavía falta un archivo de portada autorizado y las capturas comparativas propias. No se incluyen imágenes ajenas sin verificar permiso.
- Versiones anteriores: introduce una línea por versión (versión | AAAA-MM-DD | URL o ruta relativa), mantén los archivos disponibles. El historial de cambios existente permanece.
- Informes de errores: plantilla copiable; utiliza el enlace configurado para el proyecto o, si has configurado giscus, GitHub Issues del repositorio correspondiente (habilita Issues). Requiere cuenta para publicar. Sin servicio configurado no se envía nada.
- Descargas: si el parche apunta a un archivo de GitHub Releases con URL https://github.com/OWNER/REPO/releases/download/TAG/FILE, consulta download_count de la API pública. No cuenta descargas de otros sitios ni visitantes únicos; sujeto a límites de la API. No inventa cifras si no hay dato.
- Favoritos guardados en el navegador; no se sincronizan entre dispositivos. Juego aleatorio usa el catálogo existente. Filtro de género dinámico. Plataformas desplegables (cerradas inicialmente en móvil). FAQ y manifiesto bilingües.
- Historial de votaciones: después de ejecutar setup/peticiones.sql ejecuta setup/historial_v015.sql una vez. Muestra los primeros puestos de las rondas cerradas, incluidos empates; registra el ganador elegido mediante el UPDATE comentado en la migración. Mantén las rondas y sus votos; no es un archivo inmutable, borrar datos cambia los totales. No se exponen identidades.
- Los servicios externos (GitHub Pages, follow.it, giscus, Supabase, OAuth y API de Releases) necesitan configuración y pruebas públicas. No hay cuentas ni claves conectadas en esta entrega.

Versión 1.0 — paquete de publicación
- Nueva ficha de Valkyrie Profile: Covenant of the Plume, NDS. El ZIP incluido en downloads contiene exclusivamente el parche BPS y sus instrucciones. No se incluye la ROM. La traducción 1.0 RC2 fue probada en DraStic y melonDS. El botón enlaza directamente al ZIP.
- Con GitHub Actions como fuente en Settings > Pages, el flujo «Publish Vittum and release feed» publica los cambios de main. También genera el RSS y las fechas de publicación durante el despliegue. Los servicios externos siguen sin configurar.

Valoraciones de traducciones
1. En el SQL Editor de Supabase, ejecuta setup/valoraciones.sql. La migración habilita Valkyrie Profile y guarda un voto editable de 1 a 5 por cuenta. La ficha muestra el promedio y el total de votos sin revelar quién votó.
2. En Supabase Authentication, habilita GitHub como proveedor. Configura en GitHub la URL de callback que indica Supabase y añade https://vittumtrkb.github.io/?ratings=1 a Redirect URLs en Supabase. La guía está en https://supabase.com/docs/guides/auth/social-login/auth-github.
3. En el Editor local de Vittum, completa Configuración de valoraciones con la URL del proyecto y una clave pública sb_publishable_. Exporta index.html y publícalo. Guarda el secreto OAuth en Supabase.
4. Para habilitar otro juego publicado, inserta su ID de ficha en public.vittum_rating_projects. Puedes usar el mismo proyecto de Supabase para valoraciones y peticiones.
