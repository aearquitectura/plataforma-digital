# Migraciones de Supabase (PostgreSQL)

Migraciones SQL versionadas de la base de datos de **AE Plataforma Digital**.

## Convención de nombres

```
<timestamp>_<descripcion>.sql
```

Ejemplo: `20260630000000_esquema_inicial.sql`

## Orden

1. **Esquema inicial** — la primera migración contiene el esquema completo
   (núcleo de catálogos + módulo Financiero). _Pendiente: lo provee el dueño del proyecto._

## Notas

- Todavía no hay un proyecto Supabase real conectado. Estas migraciones se aplican
  cuando se configuren las llaves de conexión.
- No incluir credenciales ni datos sensibles en las migraciones.
