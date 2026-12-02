# LAST ZONE — identidad del jugador y lobby 2.5D

Esta entrega consolida `lz-player-entry.html` sin modificar ni reemplazar `index.html`, el panel administrativo existente. La página abre siempre con una pantalla Android horizontal de acceso que solo contiene el título y los tres botones de cuenta; el lobby y la identidad permanecen bloqueados hasta una acción explícita del jugador. Se eliminó por completo la escena 3D y se sustituyó por una interfaz plana, ligera y táctil. El viewport vertical usa toda la pantalla como fallback, mientras que el viewport horizontal conserva la composición 16:9.

## Archivos nuevos

- `lz-player-entry.html`: entrada horizontal 16:9 para jugadores, sin interfaz vertical ni aviso de giro, con pantalla inicial obligatoria de Google, Facebook e invitado. Las sesiones guardadas se inspeccionan silenciosamente, pero no saltan la pantalla inicial; la cuenta invitada solo se recupera cuando el usuario pulsa el botón de invitado. La pantalla de nombre usa un campo móvil editable con selección, foco y desplazamiento al aparecer el teclado.
- `www/index.html`: copia sincronizada para la shell de Capacitor.
- `supabase/migrations/20261202_player_profiles_identity.sql`: añade `player_name`, unicidad sin distinguir mayúsculas/minúsculas, función segura de disponibilidad, RLS y actualización automática de `updated_at`.
- `android/`: proyecto Capacitor generado; la actividad principal declara `android:screenOrientation="landscape"`.
- `capacitor.config.json`: configuración inicial para empaquetar la web completa mediante Capacitor.
- `package.json`: dependencias y comandos de Capacitor.
- `docs/ANDROID-CAPACITOR.md`: pasos de preparación de la futura APK.

No se modificó `index.html`, ningún archivo de administración ni la configuración remota de Supabase.

## Publicación en GitHub Pages

1. Sube estos archivos al repositorio `personajeivo-blip/Juego-Battle-Royale` sin eliminar los archivos existentes.
2. Abre directamente `https://personajeivo-blip.github.io/Juego-Battle-Royale/lz-player-entry.html`.
3. En Supabase, ejecuta `supabase/migrations/20261202_player_profiles_identity.sql` en el SQL Editor.
4. Añade exactamente esa URL en `Authentication > URL Configuration > Redirect URLs`.
5. En `Authentication > Providers`, habilita Google y `Anonymous Sign-Ins`.
6. Para Facebook, crea una app en Meta, configura su OAuth redirect URI de Supabase y añade las credenciales en `Authentication > Providers > Facebook`. Si no se configura, LAST ZONE muestra el error de proveedor y no simula un acceso correcto.
7. La entrada no usa `service_role`; las operaciones de perfil dependen de las políticas RLS de la migración.

La página no afirma que Google, Anonymous Auth o la migración estén activos: si Supabase no los tiene habilitados, muestra un error explicativo y no presenta un éxito falso. La escritura de `player_profiles` usa `user_id` con `upsert` idempotente; el nombre se valida en cliente, se comprueba mediante la función segura y queda protegido por el índice único.

## Flujo de cuenta

- La primera pantalla muestra únicamente `Continuar con Google`, `Continuar con Facebook` y `Jugar como invitado`.
- La pantalla inicial no muestra nombre, UUID, lobby, panel de jugador ni textos técnicos. El HUD queda oculto mediante una capa de acceso hasta que comienza un flujo.
- Google y Facebook usan `signInWithOAuth`; Supabase conserva la sesión en el navegador y recupera el perfil existente.
- Invitado usa `signInAnonymously`. Solo después de seleccionar esta opción se abre automáticamente la pantalla de nombre cuando el perfil no tiene `player_name`.
- Una sesión anónima ya existente no crea otra cuenta: al pulsar de nuevo `Jugar como invitado`, se recupera la sesión y su UUID.
- En navegadores compatibles, el primer toque intenta activar `requestFullscreen()` y `screen.orientation.lock('landscape')`. La APK mantiene `android:screenOrientation="landscape"` en el manifiesto nativo.
- Cuando el usuario invitado pulsa `Vincular invitado con Google`, la página usa `linkIdentity`. Supabase conserva el UUID de la identidad anónima y se vuelve a verificar `player_profiles`.
- Una cuenta Google/Facebook sin nombre no queda bloqueada en la pantalla inicial: entra a su sesión y puede completar el nombre mediante `Entrar al lobby` o `Cambiar nombre`.
- El acceso de invitado no se convierte en una cuenta Google hasta que el proveedor y las políticas de Supabase estén correctamente configurados.

## Verificación de esta fase

- Validado: viewport base con `100svh`, composición 16:9 solo en landscape, lobby en dos columnas también en pantallas estrechas, campo de nombre editable con `visualViewport`, bloqueo de orientación compatible, errores de Supabase conservando el detalle real, permiso `GRANT UPDATE` en la migración, JavaScript embebido con `node --check`, copias `lz-player-entry.html` y `www/index.html` idénticas, `cap sync android` correcto y `index.html` administrativo sin cambios.
- Pendiente de dispositivo: no se ejecutó una prueba física de OAuth/Anonymous Auth ni de teclado Android en este entorno, y no se pudo generar el APK porque solo está instalado el runtime Java (`java`) y falta `javac`.
- El lobby actual es una interfaz plana y ligera; se eliminó completamente el 3D por solicitud de diseño. El servidor de partidas, matchmaking y el modo Battle Royale aún no están implementados.
