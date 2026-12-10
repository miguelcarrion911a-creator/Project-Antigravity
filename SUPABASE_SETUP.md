# Guía de Configuración en la Nube (Supabase + GitHub Pages)

Con estos pasos tu aplicación **KaizenQ — Control de Tiempos Muertos & OEE** guardará toda la información en PostgreSQL en la nube, con inicio de sesión seguro (correo y contraseña), trazabilidad GMP (`ALCOA+`) y actualización en tiempo real entre todos los dispositivos que abran el enlace.

---

## Paso 1: Crear tu proyecto gratuito en Supabase
1. Entra a https://supabase.com y haz clic en **Start your project** (puedes iniciar sesión con tu cuenta de GitHub).
2. Haz clic en **New project**.
3. Asigna un nombre (ej. `kaizenq-oee`), crea una contraseña segura para la base de datos y elige la región más cercana (ej. `US East` o `West US`).
4. Espera 1–2 minutos a que el proyecto termine de aprovisionarse.

---

## Paso 2: Crear las tablas, seguridad RLS y Tiempo Real
1. En el menú lateral izquierdo de Supabase, entra a **SQL Editor**.
2. Haz clic en **New query**.
3. Abre el archivo `supabase_setup.sql` de este proyecto, copia todo su contenido, pégalo en el editor de Supabase y pulsa **Run**.
4. Verifica que aparezca el mensaje `Success. No rows returned`.
   - Esto crea automáticamente `downtime_events`, `shift_productivity`, los índices, las políticas **Row Level Security** (solo usuarios con sesión iniciada pueden leer/escribir) y activa **Realtime**.

---

## Paso 3: Configurar el inicio de sesión (Auth)
1. En Supabase ve a **Authentication → Providers → Email**.
2. Asegúrate de que **Email** esté activado (**Enabled**).
3. **Recomendación práctica para planta / equipo interno:**
   - Si deseas que un compañero pueda crear su cuenta e ingresar **al instante sin esperar un correo de confirmación**, desactiva temporalmente **Confirm email** y guarda cambios.
   - Si prefieres validación estricta por correo, déjalo activado y en **Authentication → URL Configuration → Site URL** coloca la URL de tu GitHub Pages (ej. `https://TU_USUARIO.github.io/TU_REPO/`).
   - *(También puedes dar de alta usuarios manualmente desde **Authentication → Users → Add user** si no quieres que cualquiera cree cuenta).*

---

## Paso 4: Pegar tus credenciales en `config.js`
1. En Supabase ve a **Project Settings → API** (o **API Keys**).
2. Copia:
   - **Project URL** (ej. `https://abcdefghijkl.supabase.co`)
   - **anon / publishable public key** (clave pública; **nunca** uses `service_role`)
3. Abre el archivo `config.js` de este proyecto y pega ambos valores:
   ```js
   window.KAIZENQ_CONFIG = {
     SUPABASE_URL: 'https://TU-PROYECTO.supabase.co',
     SUPABASE_ANON_KEY: 'TU_CLAVE_ANON_PUBLICA'
   };
   ```

---

## Paso 5: Subir los cambios a GitHub Pages
En la terminal dentro de la carpeta del proyecto:
```bash
git add index.html config.js supabase_setup.sql SUPABASE_SETUP.md
git commit -m "Integra base de datos compartida en la nube con Supabase Auth y Realtime"
git push
```

En 1–2 minutos GitHub Pages actualizará tu enlace. Al abrirlo:
1. Verás la pantalla de inicio de sesión **KaizenQ**.
2. Crea tu cuenta (o inicia sesión).
3. Si ya tenías registros locales guardados en tu navegador, aparecerá el botón **Subir locales** en la barra superior para migrarlos a la nube en 1 clic sin duplicados.
4. Abre el mismo enlace en otro dispositivo o ventana de incógnito e inicia sesión: verás los mismos datos y cualquier cambio nuevo se reflejará en tiempo real.
