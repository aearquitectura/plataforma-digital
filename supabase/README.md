# Supabase

Migraciones SQL versionadas del esquema de **AE Plataforma Digital**.

## Convención

- Las migraciones viven en `migrations/` con prefijo de timestamp:
  `YYYYMMDDHHMMSS_descripcion.sql`.
- La primera migración contiene el **esquema completo** (núcleo + módulo Financiero)
  y, **al final**, las **políticas RLS** (Row Level Security), porque dependen de
  que las tablas ya existan.
- Aún **no** hay conexión a un proyecto Supabase real. Cuando estén las llaves, se
  configuran vía `.env.local` (ver `.env.example` en la raíz).
