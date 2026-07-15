-- ============================================================
-- Golfo Rápido y Seguro - Esquema de Base de Datos
-- Servicio de transporte marítimo/fluvial de pasajeros
-- Compatible con PostgreSQL 13+
-- ============================================================

DROP TABLE IF EXISTS boletos CASCADE;
DROP TABLE IF EXISTS viajes CASCADE;
DROP TABLE IF EXISTS embarcaciones CASCADE;
DROP TABLE IF EXISTS rutas CASCADE;
DROP TABLE IF EXISTS clientes CASCADE;

-- Rutas operadas por la empresa
CREATE TABLE rutas (
    ruta_id         SERIAL PRIMARY KEY,
    origen          VARCHAR(80) NOT NULL,
    destino         VARCHAR(80) NOT NULL,
    distancia_km    NUMERIC(6,2) NOT NULL,
    duracion_min    INT NOT NULL,
    precio_base     NUMERIC(10,2) NOT NULL CHECK (precio_base > 0)
);

-- Flota de embarcaciones
CREATE TABLE embarcaciones (
    embarcacion_id      SERIAL PRIMARY KEY,
    nombre              VARCHAR(80) NOT NULL,
    capacidad_pasajeros INT NOT NULL CHECK (capacidad_pasajeros > 0),
    costo_operativo_dia NUMERIC(10,2) NOT NULL, -- combustible, mantenimiento, tripulación
    anio_fabricacion    INT
);

-- Clientes
CREATE TABLE clientes (
    cliente_id      SERIAL PRIMARY KEY,
    nombre          VARCHAR(120) NOT NULL,
    tipo_cliente    VARCHAR(20) NOT NULL DEFAULT 'regular'
                        CHECK (tipo_cliente IN ('regular','frecuente','corporativo')),
    fecha_registro  DATE NOT NULL DEFAULT CURRENT_DATE
);

-- Viajes programados (una embarcación cubriendo una ruta en una fecha)
CREATE TABLE viajes (
    viaje_id            SERIAL PRIMARY KEY,
    ruta_id             INT NOT NULL REFERENCES rutas(ruta_id),
    embarcacion_id      INT NOT NULL REFERENCES embarcaciones(embarcacion_id),
    fecha_salida        TIMESTAMP NOT NULL,
    asientos_ocupados   INT NOT NULL DEFAULT 0 CHECK (asientos_ocupados >= 0),
    estado              VARCHAR(20) NOT NULL DEFAULT 'completado'
                            CHECK (estado IN ('programado','completado','cancelado'))
);

-- Boletos vendidos (nivel transaccional, un boleto = un pasajero en un viaje)
CREATE TABLE boletos (
    boleto_id       SERIAL PRIMARY KEY,
    viaje_id        INT NOT NULL REFERENCES viajes(viaje_id),
    cliente_id      INT NOT NULL REFERENCES clientes(cliente_id),
    precio_pagado   NUMERIC(10,2) NOT NULL CHECK (precio_pagado >= 0),
    fecha_compra    TIMESTAMP NOT NULL,
    metodo_pago     VARCHAR(20) NOT NULL DEFAULT 'efectivo'
                        CHECK (metodo_pago IN ('efectivo','tarjeta','transferencia'))
);

CREATE INDEX idx_viajes_fecha ON viajes(fecha_salida);
CREATE INDEX idx_boletos_viaje ON boletos(viaje_id);
CREATE INDEX idx_boletos_fecha ON boletos(fecha_compra);
