# Migraciones de Supabase (PostgreSQL)

Migraciones SQL versionadas de la base de datos de **AE Plataforma Digital**.

## Convención de nombres

```
<timestamp>_<descripcion>.sql
```

Ejemplo: `20260630000000_esquema_inicial.sql`

## Estado actual

La base de datos real **ya está creada** en Supabase (project ref
`kywthkgfiuppeyddlfaz`): 15 tablas, RLS activo en todas, y la vista
`v_regla_de_oro` con `security_invoker=true`.

⚠️ El esquema inicial se aplicó **directo en Supabase** (vía conector MCP desde
otra sesión), por lo que el SQL todavía **no está guardado aquí como archivo**.
Para tener el esquema versionado en el repo, pegar el SQL completo del esquema
inicial como:

```
supabase/migrations/<timestamp>_esquema_inicial.sql
```

## Notas

- No incluir credenciales ni datos sensibles en las migraciones.
- Cualquier cambio futuro de esquema debe ir como una nueva migración versionada
  aquí (no editar la inicial), para mantener el historial reproducible.
