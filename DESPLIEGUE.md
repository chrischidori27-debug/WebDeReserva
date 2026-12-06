# Despliegue de Eventify en Render (plan gratuito)

Eventify no tiene base de datos propia: los datos viven en Supabase. Render solo ejecuta el PHP.
El `Dockerfile` construye la imagen (compila CSS/JS con Vite, instala Composer, sirve con Apache) y
`render.yaml` describe el servicio.

## Antes de empezar
- `.env`, `vendor/` y `node_modules/` NO se suben (ya están en `.gitignore`).
- Ten a mano: la URL de tu proyecto Supabase (`https://xxxx.supabase.co`) y su clave pública
  (anon / publishable). Nunca uses la `service_role`.
- Genera la clave de la app en tu PC: `php artisan key:generate --show` (copia el valor `base64:...`).

## Pasos
1. Sube el proyecto a un repositorio de GitHub.
2. En Render: **New > Blueprint**, conecta el repositorio y elige la rama. Render lee `render.yaml`.
3. Cuando lo pida, completa las tres variables:
   - `APP_KEY` (el valor `base64:...` del paso anterior)
   - `SUPABASE_URL`
   - `SUPABASE_PUBLISHABLE_KEY`
4. Pulsa **Apply**. La primera construcción tarda unos minutos; el estado pasa a *Live*.
5. Abre la URL `https://<nombre>.onrender.com`. No hace falta definir `APP_URL`: el contenedor usa la
   URL que Render asigna.
6. (Recomendado) En Supabase > Authentication > URL Configuration, pon esa URL como **Site URL**.

## Antes de una presentación
- El plan gratuito se duerme tras ~15 minutos sin visitas y tarda cerca de un minuto en despertar:
  abre la URL 2 minutos antes.
- Las sesiones se guardan en archivos del contenedor: al despertar o redesplegar se pierden y hay que
  volver a iniciar sesión. Inicia sesión **después** de que despierte.
- Las fotos y los datos no se pierden: están en Supabase.

## Si algo falla (Render > Logs)
- `ERROR: falta la variable de entorno X`: define esa variable en Render > Environment.
- Página sin estilos: la construcción falló en la etapa de assets; revisa el log de *Build*.
- Error 500: pon `LOG_LEVEL=debug` temporalmente y mira los logs (nunca dejes `APP_DEBUG=true`).
- "No se pudo conectar con el servicio": revisa `SUPABASE_URL` (sin `/rest/v1` ni barra final).
- Cambiaste una variable: Render reinicia el servicio solo; las cachés se regeneran al arrancar.
