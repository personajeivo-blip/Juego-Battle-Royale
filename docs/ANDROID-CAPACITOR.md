# Plan Android para LAST ZONE

## Estado actual

La web debe ser funcional primero. `lz-player-entry.html` es la entrada de jugador para GitHub Pages y `www/index.html` es su copia sincronizada para Capacitor. No se incluye una APK vacía: el proyecto Android se genera después de validar la web y los proveedores de autenticación.

## Preparación local

Desde la raíz del repositorio, con Node.js y Android Studio instalados:

```bash
npm install
npx cap add android
npx cap sync android
npx cap open android
```

La configuración usa el identificador `com.lastzone.battleroyale`, el nombre `LAST ZONE` y empaqueta `www`. La interfaz está diseñada únicamente en horizontal; después de `npx cap add android`, declara `android:screenOrientation="landscape"` en la actividad principal de `android/app/src/main/AndroidManifest.xml`. No añadas una pantalla vertical y no modifiques `index.html`, que es el panel administrativo.

## Autenticación dentro de APK

El OAuth de Google necesita una estrategia de retorno móvil. La opción recomendada es implementar un deep link/App Link de Capacitor y registrar el esquema y la huella SHA-256 de la aplicación en Google Cloud y Supabase. No se deben inventar valores de cliente. El acceso anónimo y la vinculación deben probarse en un dispositivo real antes de publicar.

El progreso no se guarda en la APK. Se conserva en Supabase bajo el UUID del usuario, por lo que la misma cuenta puede continuar entre web y Android. Las políticas RLS deben impedir que un jugador lea o modifique los perfiles de otra persona.

## Orden seguro de trabajo

1. Publicar y probar la entrada web en GitHub Pages.
2. Habilitar y validar Google y Anonymous Auth en Supabase.
3. Validar la creación de `player_profiles` con un usuario invitado y la vinculación con Google.
4. Definir el perfil y el lobby real.
5. Ejecutar `cap sync`, configurar deep links y probar OAuth en Android.
6. Añadir partidas, inventario, personajes, mapa y multijugador antes de distribuir la APK final.
7. Mantener la versión web y la APK apuntando a los mismos servicios y publicar actualizaciones mediante una estrategia versionada.
