@AGENTS.md

# AE Plataforma Digital

Software propio de **AE Arquitectura y Construcción** (Sonora, México). Plataforma
interna de gestión para una empresa de arquitectura y construcción.

> Este archivo es la memoria persistente del proyecto. Mantenerlo actualizado
> conforme el sistema crece (nuevos módulos, decisiones de arquitectura, reglas
> de negocio). En cada sesión, leer este archivo primero.

---

## Stack técnico

- **Framework:** Next.js (App Router) + TypeScript + Tailwind CSS
  - ⚠️ Es **Next.js 16** — tiene cambios respecto a versiones previas. Consultar
    las guías en `node_modules/next/dist/docs/` antes de escribir código de framework.
- **Hosting / deploy:** Vercel
- **Base de datos / backend:** Supabase (PostgreSQL)
- **Estructura:** `src/` con import alias `@/*`, ESLint configurado.

> **Conexión a Supabase:** ✅ la base de datos real YA existe.
> - **Project ref:** `kywthkgfiuppeyddlfaz` (region `us-east-2`, Postgres 17).
> - **URL:** `https://kywthkgfiuppeyddlfaz.supabase.co`.
> - **Estado del esquema:** 15 tablas creadas, RLS activo en TODAS.
>   - 3 tablas reservadas (`proyecto_honorarios`, `cuentas_por_pagar`, `activos_fijos`)
>     con políticas funcionando.
>   - 12 tablas cerradas sin políticas aún → **deny-by-default a propósito**.
>   - Vista `v_regla_de_oro` corregida con `security_invoker=true`.
> - **Cliente:** scaffolding en `src/lib/supabase/` (`client.ts`, `server.ts`,
>   `proxy.ts`) usando `@supabase/ssr`. La seguridad vive en RLS, no en el cliente.
> - **Credenciales:** NUNCA inventar ni hardcodear. Solo variables de entorno.
>   La URL es pública (ya en `.env.local`); la anon/publishable key la pega el
>   dueño desde el dashboard. `.env*` está en `.gitignore`. La `service_role`
>   nunca se expone al cliente ni se prefija con `NEXT_PUBLIC_`.
> - **Tipos TS:** `src/lib/supabase/database.types.ts` es un **stub temporal** —
>   regenerar con `generate_typescript_types` (MCP) o `npx supabase gen types
>   typescript --project-id kywthkgfiuppeyddlfaz`.

---

## Arquitectura del sistema

La plataforma se organiza como un **Núcleo de catálogos compartidos** + **módulos
funcionales** que se conectan a ese núcleo. Algunos módulos tienen submódulos.

### Núcleo (catálogos compartidos)
- Usuarios / Roles
- Proyectos / Obras
- Clientes
- Proveedores

### Módulos funcionales
- **Financiero** ← primer módulo a construir
- Construcción (submódulo: Remodelaciones)
- Diseño / Proyectos
- Servicios Inmobiliarios
- Mantenimiento
- Renta de Herramienta y Equipo
- Comercial
- RH
- Tablero de Dirección

---

## Módulo Financiero (primer módulo)

### La "Regla de Oro" (invariante contable del sistema)

```
Σ Fondos Lógicos  =  Σ Tesorería Física  −  Cuentas por Pagar  +  Almacenes
```

- Es la ecuación de cuadre que SIEMPRE debe sostenerse en el módulo financiero.
- Los **Fondos de Obra** y **Fondos de Mantenimiento** PUEDEN quedar en **negativo**
  (es válido y esperado; no tratar el negativo como error de validación).

### Control de acceso (reglas de visibilidad — críticas)

- Cada **operador** ve **solo su propia caja de efectivo asignada**.
- **Nadie fuera de Dirección General y socios** puede ver:
  - el **saldo total consolidado de Efectivo**,
  - el saldo de la **cuenta Bancomer**,
  - los **honorarios / márgenes por proyecto**.
- Estas reglas deben reflejarse en el control de acceso (roles + RLS de Supabase
  cuando se conecte). Diseñar las consultas y vistas pensando en este particionado
  de visibilidad desde el inicio.

---

## Estructura de carpetas relevante

- `supabase/migrations/` — migraciones SQL versionadas. La primera migración es el
  esquema completo de base de datos (lo provee el dueño del proyecto).
- `src/app/` — App Router de Next.js.

---

## Convenciones

- Idioma del dominio y de la UI: **español** (México). Nombres de tablas/campos y
  textos de negocio en español, según el esquema provisto.
- No conectar servicios externos reales ni crear PRs sin que el dueño lo pida
  explícitamente.
- Mantener este `CLAUDE.md` como fuente de verdad del contexto del proyecto.
