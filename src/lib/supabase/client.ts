import { createBrowserClient } from '@supabase/ssr'

import type { Database } from './types'

/**
 * Cliente de Supabase para Componentes de Cliente ("use client").
 *
 * Usa la URL y la llave publicable (anon) expuestas como variables
 * `NEXT_PUBLIC_*`. Estas llaves son públicas por diseño; la seguridad real
 * se aplica con RLS en Supabase (ver reglas de visibilidad en CLAUDE.md).
 */
export function createClient() {
  return createBrowserClient<Database>(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
  )
}
