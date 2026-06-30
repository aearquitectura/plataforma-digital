@AGENTS.md

# AE Plataforma Digital

Software propio de **AE Arquitectura y Construcción** (Sonora, México). Plataforma
interna de gestión para una empresa de arquitectura y construcción.

> **Nota Next.js:** este proyecto usa Next.js 16 (App Router). Hay cambios de
> ruptura respecto a versiones previas. Antes de escribir código de framework,
> consulta `node_modules/next/dist/docs/` (ver `AGENTS.md`).

## Stack

- **Frontend/Backend:** Next.js (App Router, TypeScript, Tailwind CSS), `src/` dir, alias `@/*`
- **Hosting:** Vercel
- **Base de datos:** Supabase (PostgreSQL) — con Row Level Security (RLS)
- **Migraciones SQL:** `/supabase/migrations`

## Arquitectura

La plataforma se organiza como un **Núcleo de catálogos compartidos** + **módulos
funcionales** que se conectan a ese núcleo.

### Núcleo (catálogos compartidos)
- Usuarios / Roles
- Proyectos / Obras
- Clientes
- Proveedores

### Módulos funcionales
- **Financiero** ← *primer módulo a construir*
- Construcción (submódulos, p. ej. → Remodelaciones)
- Diseño / Proyectos
- Servicios Inmobiliarios
- Mantenimiento
- Renta de Herramienta y Equipo
- Comercial
- RH (Recursos Humanos)
- Tablero de Dirección

Algunos módulos tienen submódulos (ej. Construcción → Remodelaciones).

## Módulo Financiero (en construcción)

### Regla de Oro (invariante contable)
```
Σ Fondos Lógicos = Σ Tesorería Física − Cuentas por Pagar + Almacenes
```
- Los **Fondos de Obra** y **Fondos de Mantenimiento** PUEDEN ir en negativo.
- Esta igualdad debe mantenerse siempre como invariante del sistema.

### Control de acceso (reglas de visibilidad — críticas)
- Cada **operador** ve **solo su propia caja de efectivo asignada**.
- **Nadie** fuera de **Dirección General y socios** ve:
  - el **saldo total consolidado de Efectivo**,
  - el saldo de la **cuenta Bancomer**,
  - **honorarios / márgenes por proyecto**.
- Estas restricciones deben reforzarse a nivel de base de datos con **RLS**, no solo en la UI.

## Convenciones de base de datos

- Todo el esquema vive en `/supabase/migrations` como migraciones SQL versionadas.
- La primera migración contiene el esquema completo + las **políticas RLS al final**
  (las políticas dependen de que las tablas ya existan).
- **No** hay conexión a un Supabase real todavía; las llaves de conexión se
  agregarán después (vía variables de entorno `.env`, no commiteadas).

## Estado actual

- [x] Proyecto Next.js inicializado (App Router, TS, Tailwind)
- [x] Carpeta `/supabase/migrations` creada
- [ ] Primera migración con el esquema SQL completo + RLS
- [ ] Conexión a Supabase (pendiente de llaves)
- [ ] Implementación del módulo Financiero
