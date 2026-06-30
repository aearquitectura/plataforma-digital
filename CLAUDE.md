@AGENTS.md

# AE Plataforma Digital

Software interno propio de **AE Arquitectura y Construcción** (Sonora, México).
Este archivo es la memoria del proyecto: contiene el contexto que debe recordarse
en cada sesión. Mantenerlo actualizado conforme evolucione la plataforma.

## 1. Qué es

Plataforma digital a la medida para administrar la operación completa de una
empresa de arquitectura y construcción: finanzas, obras, diseño, servicios
inmobiliarios, mantenimiento, renta de herramienta/equipo, comercial, recursos
humanos y dirección.

## 2. Stack tecnológico

- **Frontend / app:** Next.js (App Router) + TypeScript + Tailwind CSS.
- **Hosting:** Vercel.
- **Base de datos / backend:** Supabase (PostgreSQL).
- **Estado de conexión:** Aún NO se conecta a un Supabase real. El código y las
  migraciones quedan listos; las llaves de conexión las proveerá el dueño
  (`.env.local`) más adelante. No inventar credenciales ni URLs.

## 3. Arquitectura

Diseño de **Núcleo + Módulos**:

### Núcleo (catálogos compartidos)
Catálogos transversales que consumen todos los módulos:
- **Usuarios / Roles** (control de acceso)
- **Proyectos / Obras**
- **Clientes**
- **Proveedores**

### Módulos funcionales (se conectan al Núcleo)
- **Financiero** ← primer módulo a construir
- **Construcción** (submódulo: Remodelaciones)
- **Diseño / Proyectos**
- **Servicios Inmobiliarios**
- **Mantenimiento**
- **Renta de Herramienta y Equipo**
- **Comercial**
- **Recursos Humanos (RH)**
- **Tablero de Dirección**

Algunos módulos tienen submódulos (ej. Construcción → Remodelaciones).

## 4. Módulo Financiero — reglas de negocio

### Regla de Oro (invariante contable que SIEMPRE debe cumplirse)

```
Σ Fondos Lógicos = Σ Tesorería Física − Cuentas por Pagar + Almacenes
```

- Los **Fondos de Obra** y **Fondos de Mantenimiento** PUEDEN quedar en negativo.
- Cualquier operación financiera debe preservar esta igualdad.

### Control de acceso (confidencialidad de saldos)

- Cada **operador** ve ÚNICAMENTE su propia caja de efectivo asignada.
- El **saldo total consolidado de Efectivo** y el saldo de la cuenta **Bancomer**
  solo son visibles para **Dirección General y socios**.
- **Honorarios / márgenes por proyecto** solo visibles para Dirección General y
  socios.
- Nadie fuera de ese grupo ve consolidados ni márgenes.

> Implicación técnica: el control de acceso por rol/caja es central. Se espera
> usar Row Level Security (RLS) de Supabase y/o filtrado por rol en el servidor.

## 5. Estructura del repositorio

```
/src/app              App Router (rutas, layouts, páginas)
/supabase/migrations  Migraciones SQL (la 1ª es el esquema completo del dueño)
/public               Estáticos
CLAUDE.md             Este archivo (memoria del proyecto)
AGENTS.md             Notas de herramientas (incluye aviso Next.js 16)
```

## 6. Convenciones y notas

- Next.js está en versión 16 (App Router). Hay breaking changes respecto a
  versiones anteriores — ver `AGENTS.md` y los docs en `node_modules/next/dist/docs/`.
- El esquema de BD lo diseñó el dueño; tratarlo como fuente de verdad. No
  modificar las migraciones existentes; los cambios van como nuevas migraciones.
- Idioma del dominio y la UI: **español (México)**.

## 7. Estado actual / pendientes

- [x] Proyecto Next.js inicializado (TS, Tailwind, App Router, `src/`).
- [x] Carpeta `/supabase/migrations` creada.
- [ ] Guardar el esquema SQL del dueño como primera migración (esperando archivo).
- [ ] Conectar a Supabase real (pendiente de llaves).
- [ ] Construir el módulo Financiero.
