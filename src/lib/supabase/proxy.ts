import { createServerClient } from '@supabase/ssr'
import { NextResponse, type NextRequest } from 'next/server'

import type { Database } from './database.types'

/**
 * Refresca la sesión de Supabase en cada request desde el `proxy` de Next.js.
 *
 * ⚠️ Next.js 16 renombró `middleware` a `proxy` (misma funcionalidad). Este
 * helper se invoca desde `src/proxy.ts`.
 *
 * Mantiene los tokens de sesión frescos y sincroniza las cookies entre el
 * request y la respuesta, para que tanto Server Components como Client
 * Components vean al usuario autenticado.
 */
export async function updateSession(request: NextRequest) {
  let supabaseResponse = NextResponse.next({ request })

  const supabase = createServerClient<Database>(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return request.cookies.getAll()
        },
        setAll(cookiesToSet) {
          cookiesToSet.forEach(({ name, value }) =>
            request.cookies.set(name, value),
          )
          supabaseResponse = NextResponse.next({ request })
          cookiesToSet.forEach(({ name, value, options }) =>
            supabaseResponse.cookies.set(name, value, options),
          )
        },
      },
    },
  )

  // IMPORTANTE: no ejecutar código entre `createServerClient` y `getUser()`.
  // Un error aquí puede provocar cierres de sesión intermitentes difíciles de
  // depurar. Esta llamada refresca el token si está por expirar.
  const {
    data: { user },
  } = await supabase.auth.getUser()

  return { supabaseResponse, user }
}
