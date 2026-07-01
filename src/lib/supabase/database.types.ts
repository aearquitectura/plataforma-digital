/**
 * ⚠️ STUB TEMPORAL — REGENERAR CON EL ESQUEMA REAL.
 *
 * Estos NO son los tipos reales todavía. La generación automática desde el
 * proyecto Supabase (`kywthkgfiuppeyddlfaz`, 15 tablas) quedó pendiente porque
 * la llamada MCP `generate_typescript_types` requería una aprobación que no se
 * concedió en esta sesión.
 *
 * Para reemplazar este stub por los tipos reales, usar cualquiera de estas vías:
 *
 *   1) MCP de Supabase (aprobar la llamada):
 *        generate_typescript_types(project_id="kywthkgfiuppeyddlfaz")
 *
 *   2) Supabase CLI:
 *        npx supabase gen types typescript \
 *          --project-id kywthkgfiuppeyddlfaz > src/lib/supabase/database.types.ts
 *
 * El stub mantiene la forma que genera Supabase, así el reemplazo es directo y
 * el resto del código (`createClient<Database>()`) sigue compilando mientras
 * tanto.
 */
export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  public: {
    Tables: {
      [key: string]: {
        Row: Record<string, unknown>
        Insert: Record<string, unknown>
        Update: Record<string, unknown>
        Relationships: []
      }
    }
    Views: {
      [key: string]: {
        Row: Record<string, unknown>
        Relationships: []
      }
    }
    Functions: {
      [key: string]: unknown
    }
    Enums: {
      [key: string]: unknown
    }
    CompositeTypes: {
      [key: string]: unknown
    }
  }
}
