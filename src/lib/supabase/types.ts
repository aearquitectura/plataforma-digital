/**
 * Tipos de la base de datos de AE Plataforma Digital.
 *
 * ⚠️ PLACEHOLDER — estos tipos se generan a partir del esquema real una vez
 * aplicada la migración inicial. NO editar a mano; regenerar con:
 *
 *   npx supabase gen types typescript \
 *     --project-id <PROJECT_ID> \
 *     --schema public > src/lib/supabase/types.ts
 *
 * (o `--db-url` apuntando a la base local). Mientras el esquema SQL no esté
 * cargado, este tipo deja a los clientes de Supabase con tipado abierto para
 * que el proyecto compile sin romper.
 */
export type Database = {
  public: {
    Tables: Record<string, never>
    Views: Record<string, never>
    Functions: Record<string, never>
    Enums: Record<string, never>
    CompositeTypes: Record<string, never>
  }
}
