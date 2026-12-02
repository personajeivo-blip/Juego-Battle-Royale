# LAST ZONE — nueva entrada del jugador

Esta entrega consolida `lz-player-entry.html` sin modificar ni reemplazar `index.html`, el panel administrativo existente. La página usa los recursos visuales que ya estaban en el repositorio, mantiene una composición horizontal y conserva la URL y la clave pública de Supabase que ya utilizaba el proyecto.

## Archivos nuevos

- `lz-player-entry.html`: entrada horizontal para jugadores, sin interfaz vertical ni aviso de giro, con OAuth con Google, acceso de invitado con Anonymous Auth, recuperación de sesión, vinculación mediante `linkIdentity` y base funcional del lobby.
- `www/index.html`: copia sincronizada para la futura shell de Capacitor.
- `capacitor.config.json`: configuración inicial para empaquetar la web completa mediante Capacitor.
- `package.json`: dependencias y comandos de Capacitor.
- `docs/ANDROID-CAPACITOR.md`: pasos de preparación de la futura APK.

No se modificó `index.html`, ningún archivo de administración ni la configuración remota de Supabase.

## Publicación en GitHub Pages

1. Sube estos archivos al repositorio `personajeivo-blip/Juego-Battle-Royale` sin eliminar los archivos existentes.
2. Abre directamente `https://personajeivo-blip.github.io/Juego-Battle-Royale/lz-player-entry.html`.
3. En Supabase, añade exactamente esa URL en `Authentication > URL Configuration > Redirect URLs`.
4. En `Authentication > Providers`, habilita Google y `Anonymous Sign-Ins`.
5. En la tabla `player_profiles`, confirma que exista una columna `user_id` de tipo `uuid`, con la política RLS que permita al jugador crear/consultar su propio registro. La entrada no usa `service_role`.

La página no afirma que Google o Anonymous Auth estén activos: si Supabase no los tiene habilitados, muestra un error explicativo y no presenta un éxito falso. La escritura de `player_profiles` usa `user_id` con `upsert` idempotente; si RLS o el esquema no permiten la operación, el estado lo comunica como error de guardado.

## Flujo de cuenta

- Google usa `signInWithOAuth` y Supabase conserva la sesión en el navegador.
- Invitado usa `signInAnonymously`.
- Cuando el usuario invitado pulsa `Vincular invitado con Google`, la página usa `linkIdentity`. Supabase conserva el UUID de la identidad anónima y se vuelve a verificar `player_profiles`.
- El acceso de invitado no se convierte en una cuenta Google hasta que el proveedor y las políticas de Supabase estén correctamente configurados.

## Próxima etapa

El lobby visual incluido es deliberadamente una base, no el juego final. La siguiente implementación debe crear el perfil editable y la sala de espera sobre tablas y políticas RLS definidas, y después añadir matchmaking. El servidor de partidas y el modo Battle Royale 3D aún no están implementados.
