# AE Plataforma Digital

Software propio de **AE Arquitectura y Construcción** (Sonora, México). Plataforma
interna para la gestión integral de la empresa de arquitectura y construcción.

> **Nota Next.js:** Este proyecto usa Next.js 16 (App Router), que tiene cambios
> importantes respecto a versiones anteriores. Antes de escribir código de Next.js,
> consulta las guías en `node_modules/next/dist/docs/`. Ver también `@AGENTS.md`.

---

## Stack técnico

- **Framework:** Next.js 16 (App Router) + TypeScript + Tailwind CSS 4
- **Hosting:** Vercel
- **Base de datos:** Supabase (PostgreSQL)
- **Estructura:** `src/` con alias de import `@/*`

## Arquitectura general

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

## Módulo Financiero (en construcción)

### Regla de Oro
Invariante contable que debe cumplirse siempre:

```
Σ Fondos Lógicos = Σ Tesorería Física − Cuentas por Pagar + Almacenes
```

- Los **Fondos de Obra** y **Fondos de Mantenimiento** pueden quedar en **negativo**.

### Control de acceso (reglas de negocio críticas)
- Cada **operador** ve **solo su propia caja de efectivo asignada**.
- **Nadie fuera de Dirección General y socios** puede ver:
  - El **saldo total consolidado de Efectivo**.
  - El saldo de la **cuenta Bancomer**.
  - **Honorarios / márgenes por proyecto**.

> Estas restricciones deben implementarse a nivel de datos (RLS en Supabase) y
> también en la capa de aplicación.

## Base de datos

- El esquema PostgreSQL/Supabase completo lo provee el dueño del proyecto.
- Las migraciones viven en `/supabase/migrations` (la primera es el esquema completo).
- **No conectar a un Supabase real todavía** — las llaves de conexión las
  proporcionará el dueño del proyecto más adelante.

## Estado actual del proyecto

- [x] Scaffolding de Next.js 16 (App Router, TS, Tailwind 4, `src/`)
- [x] `CLAUDE.md` con contexto del proyecto
- [x] Carpeta `/supabase/migrations` creada
- [ ] Esquema SQL guardado como primera migración (pendiente: esperar el archivo SQL)
- [ ] Conexión a Supabase real (pendiente: llaves del dueño)
- [ ] Módulo Financiero

## Convenciones

- Código y comentarios pueden estar en español (dominio de negocio en español).
- Mantener nombres de tablas/columnas exactamente como en el esquema SQL provisto.
