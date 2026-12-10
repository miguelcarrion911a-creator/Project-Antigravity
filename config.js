/**
 * KaizenQ — Configuración de conexión a Supabase (Nube PostgreSQL + Auth + Tiempo Real)
 *
 * Cómo completarlo:
 *   1. Entra a tu proyecto en https://supabase.com
 *   2. Ve a Project Settings -> API (o Data API / API Keys)
 *   3. Copia tu "Project URL" y tu clave pública "anon" / "publishable" abajo.
 *
 * Nota de seguridad:
 *   La clave `anon` es segura en repositorios públicos de GitHub Pages porque la
 *   seguridad se aplica en PostgreSQL mediante Row Level Security (RLS) exigiendo
 *   sesión autenticada. NUNCA coloques aquí la clave `service_role`.
 *
 * Si dejas ambos valores vacíos, la aplicación operará automáticamente en Modo Local (localStorage).
 */
window.KAIZENQ_CONFIG = {
  SUPABASE_URL: 'https://ypbjvzhlerpxoouvhxhw.supabase.co',
  SUPABASE_ANON_KEY: 'sb_publishable_6nMwSRwC0s_qa8Fp_rUQww_JbRM_qIg'
};
