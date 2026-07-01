import type { NextRequest } from 'next/server'

import { updateSession } from '@/lib/supabase/proxy'

/**
 * Proxy de Next.js 16 (antes llamado `middleware`).
 *
 * Por ahora solo refresca la sesión de Supabase en cada request. Cuando existan
 * rutas protegidas y una página de login, aquí se agregarán las redirecciones
 * de autenticación (chequeos optimistas), NO la autorización completa: esa vive
 * en RLS.
 */
export async function proxy(request: NextRequest) {
  const { supabaseResponse } = await updateSession(request)
  return supabaseResponse
}

export const config = {
  /**
   * Corre en todas las rutas excepto assets estáticos y de imagen.
   */
  matcher: [
    '/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)',
  ],
}
