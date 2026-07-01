import { createServerClient } from '@supabase/ssr'
import { cookies } from 'next/headers'

import type { Database } from './database.types'

/**
 * Cliente de Supabase para el servidor (Server Components, Server Actions,
 * Route Handlers).
 *
 * ⚠️ Next.js 16: `cookies()` es asíncrono — hay que usar `await`.
 *
 * Crear un cliente nuevo por request. La sesión del usuario viaja en cookies,
 * de modo que RLS aplica con la identidad real (las reglas de visibilidad del
 * módulo Financiero dependen de esto).
 */
export async function createClient() {
  const cookieStore = await cookies()

  return createServerClient<Database>(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return cookieStore.getAll()
        },
        setAll(cookiesToSet) {
          try {
            cookiesToSet.forEach(({ name, value, options }) =>
              cookieStore.set(name, value, options),
            )
          } catch {
            // `setAll` fue llamado desde un Server Component. Se puede ignorar
            // si el `proxy` (proxy.ts) se encarga de refrescar la sesión.
          }
        },
      },
    },
  )
}
