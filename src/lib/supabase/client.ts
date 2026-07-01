import { createBrowserClient } from '@supabase/ssr'

import type { Database } from './database.types'

/**
 * Cliente de Supabase para el navegador (Client Components).
 *
 * Usa la llave pública (anon / publishable): la seguridad real vive en las
 * políticas RLS de la base de datos, no en el cliente. Nunca exponer la
 * service_role key aquí.
 */
export function createClient() {
  return createBrowserClient<Database>(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
  )
}
