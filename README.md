# Café Esquina — menú digital

Menú público de solo lectura con edición protegida para el dueño. La página puede mostrar una carta de ejemplo sin configurar el backend; no permite guardar cambios hasta conectar Supabase.

## Conectar Supabase

1. Crea un proyecto de Supabase y ejecuta `supabase/setup.sql` una sola vez desde **SQL Editor**.
2. En **Authentication → Users**, crea o invita la dirección de correo del dueño. El dueño solo necesitará su correo para recibir el código; no necesita entrar al panel de Supabase.
3. En SQL Editor, autoriza ese usuario, reemplazando el correo:

   ```sql
   insert into public.menu_admins (user_id)
   select id from auth.users
   where lower(email) = lower('dueno@example.com')
   on conflict do nothing;
   ```

4. En **Authentication → Email Templates**, configura la plantilla de acceso para mostrar el código `{{ .Token }}`. En **URL Configuration**, agrega la URL pública del sitio.
5. En `index.html`, completa `SUPABASE_URL` y `SUPABASE_ANON_KEY` con la URL del proyecto y su clave `anon` pública de **Settings → API Keys**. Esas dos configuraciones son públicas; no pongas una clave `service_role` o `secret` en la página.
6. Publica el cambio en GitHub Pages. El dueño pulsa **Editar menú**, solicita un código por correo y lo verifica antes de poder guardar.

La tabla de menú permite lectura pública y solo usuarios listados en `menu_admins` pueden actualizarla; esto se aplica con Row Level Security en la base de datos. No desactives RLS ni expongas una clave `service_role` en el navegador.
