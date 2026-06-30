import { cookies } from 'next/headers'
import { createServerClient } from '@supabase/ssr'

import type { Database } from './types'

/**
 * Cliente de Supabase para Componentes de Servidor, Server Actions y
 * Route Handlers.
 *
 * En Next.js 16 `cookies()` es asíncrono, por lo que esta función debe
 * usarse con `await createClient()`. Las RLS de Supabase usan la sesión
 * leída desde las cookies para aplicar el particionado de visibilidad
 * (cada operador ve solo su caja; consolidados solo Dirección/socios).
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
            // si hay un middleware refrescando la sesión del usuario.
          }
        },
      },
    },
  )
}
