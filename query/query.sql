CREATE TABLE IF NOT EXISTS categories (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL UNIQUE,
    description     varchar(255),
    tracking_type   VARCHAR(20) NOT NULL DEFAULT 'quantity'
                    CHECK (tracking_type IN ('serialized', 'quantity')),
    active       BOOLEAN NOT NULL DEFAULT TRUE,
    created      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- ============================================================
-- ITAMS - IT Asset Management System
-- Fase 1: Base de datos + Tabla de Categorías
-- ============================================================

-- 1. Crear la base de datos (ejecutar como superusuario)
-- CREATE DATABASE it_asset_management;

-- 2. Conectarse a la base de datos y ejecutar lo siguiente:

-- Extensión para UUID (opcional, por si la necesitas después)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- Tabla: categories
-- Grupos de materiales (Laptops, Mouse, Pilas, etc.)
-- ============================================================
CREATE TABLE IF NOT EXISTS it.categories (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL UNIQUE,
    description     varchar(255),
    tracking_type   VARCHAR(20) NOT NULL DEFAULT 'quantity'
                    CHECK (tracking_type IN ('serialized', 'quantity')),
    active       BOOLEAN NOT NULL DEFAULT TRUE,
    created      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Índice para búsquedas por nombre
CREATE INDEX idx_categories_name ON it.categories (name);

-- Índice para filtrar activas/inactivas
CREATE INDEX idx_categories_active ON it.categories (active);

-- ============================================================
-- Función: actualizar updated automáticamente
-- ============================================================
CREATE OR REPLACE FUNCTION update_updated_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para categories
CREATE TRIGGER trg_categories_updated_at
    BEFORE UPDATE ON it.categories
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_column();

-- ============================================================
-- Datos iniciales: Categorías por defecto
-- ============================================================
INSERT INTO it.categories (name, description, tracking_type) VALUES
    ('Laptops', 'Computadoras portátiles', 'serialized'),
    ('PCs de escritorio', 'Computadoras de escritorio / desktops', 'serialized'),
    ('Monitores', 'Pantallas y monitores', 'serialized'),
    ('Celulares', 'Teléfonos celulares corporativos', 'serialized'),
    ('Impresoras Zebra', 'Impresoras de etiquetas Zebra', 'serialized'),
    ('Headsets', 'Audífonos con micrófono', 'quantity'),
    ('Teclados', 'Teclados alámbricos e inalámbricos', 'quantity'),
    ('Mouse', 'Mouse alámbricos e inalámbricos', 'quantity'),
    ('Pilas / Baterías', 'Baterías AA, AAA, CR2032, etc.', 'quantity'),
    ('Multicontactos', 'Multicontactos y extensiones eléctricas', 'quantity')
ON CONFLICT (name) DO NOTHING;