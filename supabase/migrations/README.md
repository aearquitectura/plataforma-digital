# Migraciones de Supabase (PostgreSQL)

Migraciones SQL versionadas de la base de datos de **AE Plataforma Digital**.

## Convención de nombres

```
<timestamp>_<descripcion>.sql
```

Ejemplo: `20260630000000_esquema_inicial.sql`

## Orden

1. **`20260630000000_esquema_inicial.sql`** — esquema completo: núcleo de catálogos
   (usuarios/roles, clientes, proveedores, proyectos) + módulo Financiero
   (tesorería, fondos, movimientos, cuentas por pagar, almacenes, préstamos),
   submódulo de activos fijos, la vista `v_regla_de_oro` y las políticas RLS de
   visibilidad (socios / operadores).

## Notas

- Todavía no hay un proyecto Supabase real conectado. Estas migraciones se aplican
  cuando se configuren las llaves de conexión.
- No incluir credenciales ni datos sensibles en las migraciones.
