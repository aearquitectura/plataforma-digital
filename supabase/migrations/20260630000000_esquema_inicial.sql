-- =====================================================================
-- AE · SISTEMA AE · PLATAFORMA DIGITAL
-- Esquema de base de datos — Núcleo de Catálogos + Módulo Financiero
-- PostgreSQL 15+ / Supabase
-- v1.0 · 2026
-- =====================================================================
create extension if not exists "pgcrypto";

-- 0. ENUMS
create type nivel_rol as enum ('N1', 'N2', 'N3');
create type tipo_proyecto as enum ('obra', 'mantenimiento', 'proyecto_arquitectonico', 'inmobiliario');
create type estado_proyecto as enum ('activa', 'pausada', 'cerrada');
create type region_ae as enum ('OBR', 'SC');
create type tipo_movimiento as enum ('ingreso', 'gasto', 'traspaso');
create type estado_pago as enum ('pagado', 'pendiente', 'credito');
create type tipo_contenedor_tesoreria as enum ('cuenta', 'caja');
create type tipo_fondo as enum ('obra', 'mantenimiento', 'operativo_ae', 'rentas', 'venta_material', 'impuestos', 'laboral', 'social', 'emergencia', 'desarrollo');
create type tipo_almacen as enum ('cliente_obra', 'ae', 'socio', 'credito_proveedor');
create type nivel_honorario as enum ('A_estandar', 'B_reducido', 'C_cero');
create type modalidad_honorario as enum ('porcentaje', 'mensualidad_acordada', 'monto_fijo_acordado');
create type tipo_prestamo as enum ('trabajador', 'cliente');
create type estado_activo_fijo as enum ('activo', 'vendido', 'baja');

-- 1. NÚCLEO — Usuarios y Roles
create table roles (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  nombre text not null,
  nivel nivel_rol not null,
  area text,
  created_at timestamptz not null default now()
);

create table usuarios (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  email text not null unique,
  activo boolean not null default true,
  es_socio boolean not null default false,
  created_at timestamptz not null default now()
);

create table usuario_roles (
  usuario_id uuid not null references usuarios(id) on delete cascade,
  rol_id uuid not null references roles(id) on delete restrict,
  primary key (usuario_id, rol_id)
);

-- 2. NÚCLEO — Clientes y Proveedores
create table clientes (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  contacto text,
  telefono text,
  email text,
  rfc text,
  notas text,
  created_at timestamptz not null default now()
);

create table proveedores (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  contacto text,
  telefono text,
  email text,
  rfc text,
  created_at timestamptz not null default now()
);

-- 3. NÚCLEO — Proyectos / Obras
create table proyectos (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  tipo tipo_proyecto not null,
  estado estado_proyecto not null default 'activa',
  region region_ae,
  cliente_id uuid references clientes(id) on delete restrict,
  responsable_id uuid references usuarios(id),
  fecha_inicio date,
  fecha_corte_inicial date,
  saldo_inicial_fondo numeric(14,2) default 0,
  created_at timestamptz not null default now()
);

create index idx_proyectos_estado on proyectos(estado);
create index idx_proyectos_cliente on proyectos(cliente_id);

create table proyecto_honorarios (
  id uuid primary key default gen_random_uuid(),
  proyecto_id uuid not null references proyectos(id) on delete cascade,
  nivel nivel_honorario not null default 'A_estandar',
  modalidad modalidad_honorario not null default 'porcentaje',
  porcentaje numeric(5,2),
  monto_fijo numeric(14,2),
  notas text,
  created_at timestamptz not null default now()
);
comment on table proyecto_honorarios is 'RESERVADO: honorarios, márgenes y condiciones económicas — exclusivo Dirección General y socios.';

-- 4. FINANCIERO — Tesorería (capa física)
create table tesoreria_contenedores (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  tipo tipo_contenedor_tesoreria not null,
  responsable_id uuid references usuarios(id),
  reservado boolean not null default false,
  fecha_corte_inicial date,
  saldo_inicial numeric(14,2) default 0,
  saldo_actual numeric(14,2) default 0,
  created_at timestamptz not null default now()
);
comment on column tesoreria_contenedores.reservado is 'true = Bancomer o el total consolidado de Efectivo. Nadie fuera de Dirección General/socios lo consulta.';

-- 5. FINANCIERO — Fondos (capa lógica)
create table fondos (
  id uuid primary key default gen_random_uuid(),
  tipo tipo_fondo not null,
  proyecto_id uuid references proyectos(id) on delete cascade,
  nombre text not null,
  fecha_corte_inicial date,
  saldo_inicial numeric(14,2) default 0,
  saldo_actual numeric(14,2) default 0,
  reservado boolean not null default false,
  created_at timestamptz not null default now(),
  constraint chk_fondo_proyecto check (
    (tipo in ('obra','mantenimiento') and proyecto_id is not null)
    or (tipo not in ('obra','mantenimiento') and proyecto_id is null)
  )
);
comment on column fondos.saldo_actual is 'Los fondos de Obra/Mantenimiento pueden ir negativos. Eso ya representa la Cuenta por Cobrar al cliente — no se duplica aparte.';

-- 6. FINANCIERO — Tabla de Movimientos
create table movimientos (
  id uuid primary key default gen_random_uuid(),
  folio text not null unique,
  fecha date not null,
  tipo_movimiento tipo_movimiento not null,
  monto numeric(14,2) not null,
  contenedor_tesoreria_id uuid references tesoreria_contenedores(id),
  fondo_id uuid references fondos(id),
  fondo_destino_id uuid references fondos(id),
  contenedor_destino_id uuid references tesoreria_contenedores(id),
  a_cargo uuid references usuarios(id),
  estado_pago estado_pago not null default 'pagado',
  conciliado_bancos boolean not null default false,
  categoria text,
  subcategoria text,
  conciliado_categoria boolean not null default false,
  deducible boolean not null default false,
  proyecto_id uuid references proyectos(id),
  proveedor_id uuid references proveedores(id),
  cliente_id uuid references clientes(id),
  descripcion text,
  created_by uuid references usuarios(id),
  created_at timestamptz not null default now()
);

create index idx_movimientos_fecha on movimientos(fecha);
create index idx_movimientos_proyecto on movimientos(proyecto_id);
create index idx_movimientos_conciliado on movimientos(conciliado_bancos) where conciliado_bancos = false;

-- 7. FINANCIERO — Cuentas por Pagar
create table cuentas_por_pagar (
  id uuid primary key default gen_random_uuid(),
  proveedor_id uuid not null references proveedores(id),
  proyecto_id uuid references proyectos(id),
  movimiento_id uuid references movimientos(id),
  monto numeric(14,2) not null,
  fecha_registro date not null,
  fecha_vencimiento date,
  pagado boolean not null default false,
  fecha_pago date,
  created_at timestamptz not null default now()
);
comment on table cuentas_por_pagar is 'Ajusta la Regla de Oro: Σ Fondos = Σ Tesorería − Cuentas por Pagar + Almacenes.';

-- 8. FINANCIERO — Almacenes
create table almacenes (
  id uuid primary key default gen_random_uuid(),
  tipo tipo_almacen not null,
  proveedor_id uuid references proveedores(id),
  proyecto_id uuid references proyectos(id),
  monto_anticipado numeric(14,2) not null default 0,
  monto_consumido numeric(14,2) not null default 0,
  saldo numeric(14,2) generated always as (monto_anticipado - monto_consumido) stored,
  created_at timestamptz not null default now()
);

create table almacen_salidas (
  id uuid primary key default gen_random_uuid(),
  almacen_id uuid not null references almacenes(id),
  movimiento_id uuid references movimientos(id),
  monto numeric(14,2) not null,
  fecha date not null,
  created_at timestamptz not null default now()
);

-- 9. FINANCIERO — Préstamos
create table prestamos (
  id uuid primary key default gen_random_uuid(),
  tipo tipo_prestamo not null,
  beneficiario_id uuid references usuarios(id),
  cliente_id uuid references clientes(id),
  monto numeric(14,2) not null,
  movimiento_id uuid references movimientos(id),
  saldo_pendiente numeric(14,2) not null,
  fecha date not null,
  liquidado boolean not null default false,
  created_at timestamptz not null default now()
);

-- 10. RENTA DE HERRAMIENTA Y EQUIPO — submódulo Activos Fijos
create table activos_fijos (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  categoria text,
  valor_compra numeric(14,2) not null,
  fecha_compra date not null,
  movimiento_id uuid references movimientos(id),
  vida_util_meses integer,
  depreciacion_acumulada numeric(14,2) not null default 0,
  valor_libros numeric(14,2) generated always as (valor_compra - depreciacion_acumulada) stored,
  estado estado_activo_fijo not null default 'activo',
  fecha_baja date,
  created_at timestamptz not null default now()
);
comment on table activos_fijos is 'Fuera de la fórmula de la Regla de Oro. Revisión mensual/trimestral, no semanal. Pendientes T8-T10: política de reinversión, tratamiento de venta/baja.';

-- 11. VISTA — Verificación de la Regla de Oro
create view v_regla_de_oro as
select
  (select coalesce(sum(saldo_actual), 0) from fondos) as total_fondos_logicos,
  (select coalesce(sum(saldo_actual), 0) from tesoreria_contenedores) as total_tesoreria_fisica,
  (select coalesce(sum(monto), 0) from cuentas_por_pagar where pagado = false) as total_cuentas_por_pagar,
  (select coalesce(sum(saldo), 0) from almacenes) as total_almacenes,
  (
    (select coalesce(sum(saldo_actual), 0) from tesoreria_contenedores)
    - (select coalesce(sum(monto), 0) from cuentas_por_pagar where pagado = false)
    + (select coalesce(sum(saldo), 0) from almacenes)
  ) as tesoreria_ajustada,
  (
    (select coalesce(sum(saldo_actual), 0) from fondos)
    -
    (
      (select coalesce(sum(saldo_actual), 0) from tesoreria_contenedores)
      - (select coalesce(sum(monto), 0) from cuentas_por_pagar where pagado = false)
      + (select coalesce(sum(saldo), 0) from almacenes)
    )
  ) as diferencia;

-- 12. SEGURIDAD — Row Level Security
alter table tesoreria_contenedores enable row level security;
alter table fondos enable row level security;
alter table proyecto_honorarios enable row level security;

create policy socios_ven_todo_tesoreria on tesoreria_contenedores
  for select using (
    exists (select 1 from usuarios u where u.id = auth.uid() and u.es_socio = true)
  );

create policy operador_ve_su_caja on tesoreria_contenedores
  for select using (
    responsable_id = auth.uid() and reservado = false
  );

create policy socios_ven_fondo_desarrollo on fondos
  for select using (
    reservado = false
    or exists (select 1 from usuarios u where u.id = auth.uid() and u.es_socio = true)
  );

create policy socios_ven_honorarios on proyecto_honorarios
  for select using (
    exists (select 1 from usuarios u where u.id = auth.uid() and u.es_socio = true)
  );
