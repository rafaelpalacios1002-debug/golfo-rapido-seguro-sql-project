-- ============================================================
-- Golfo Rápido y Seguro — KPI Queries
-- ============================================================

-- 1. Ingresos totales y número de boletos por mes
SELECT
    DATE_TRUNC('month', b.fecha_compra) AS mes,
    COUNT(*)                             AS boletos_vendidos,
    ROUND(SUM(b.precio_pagado), 2)       AS ingresos_totales,
    ROUND(AVG(b.precio_pagado), 2)       AS ticket_promedio
FROM boletos b
GROUP BY 1
ORDER BY 1;

-- 2. Crecimiento mensual de ingresos (% respecto al mes anterior)
WITH ingresos_mes AS (
    SELECT DATE_TRUNC('month', fecha_compra) AS mes,
           SUM(precio_pagado)                AS ingresos
    FROM boletos
    GROUP BY 1
)
SELECT
    mes,
    ingresos,
    LAG(ingresos) OVER (ORDER BY mes)                              AS ingresos_mes_anterior,
    ROUND(
        100.0 * (ingresos - LAG(ingresos) OVER (ORDER BY mes))
        / NULLIF(LAG(ingresos) OVER (ORDER BY mes), 0)
    , 2)                                                            AS crecimiento_pct
FROM ingresos_mes
ORDER BY mes;

-- 3. Ocupación promedio por ruta (%)
SELECT
    r.origen || ' → ' || r.destino          AS ruta,
    COUNT(v.viaje_id)                        AS viajes_completados,
    ROUND(AVG(
        v.asientos_ocupados::NUMERIC / e.capacidad_pasajeros
    ) * 100, 1)                              AS ocupacion_promedio_pct
FROM viajes v
JOIN rutas r          ON r.ruta_id = v.ruta_id
JOIN embarcaciones e  ON e.embarcacion_id = v.embarcacion_id
WHERE v.estado = 'completado'
GROUP BY r.origen, r.destino
ORDER BY ocupacion_promedio_pct DESC;

-- 4. ROI mensual aproximado por embarcación
--    ROI = (ingresos generados - costos operativos) / costos operativos
WITH ingresos_embarcacion AS (
    SELECT
        v.embarcacion_id,
        DATE_TRUNC('month', v.fecha_salida) AS mes,
        SUM(b.precio_pagado)                AS ingresos,
        COUNT(DISTINCT v.viaje_id)          AS viajes
    FROM viajes v
    JOIN boletos b ON b.viaje_id = v.viaje_id
    WHERE v.estado = 'completado'
    GROUP BY v.embarcacion_id, DATE_TRUNC('month', v.fecha_salida)
)
SELECT
    e.nombre,
    ie.mes,
    ie.viajes,
    ROUND(ie.ingresos, 2)                                          AS ingresos,
    ROUND(ie.viajes * e.costo_operativo_dia, 2)                    AS costo_estimado,
    ROUND(
        (ie.ingresos - (ie.viajes * e.costo_operativo_dia))
        / NULLIF(ie.viajes * e.costo_operativo_dia, 0) * 100
    , 1)                                                            AS roi_pct
FROM ingresos_embarcacion ie
JOIN embarcaciones e ON e.embarcacion_id = ie.embarcacion_id
ORDER BY ie.mes, e.nombre;

-- 5. Top 5 clientes por gasto total (para programa de fidelización)
SELECT
    c.nombre,
    c.tipo_cliente,
    COUNT(b.boleto_id)               AS boletos_comprados,
    ROUND(SUM(b.precio_pagado), 2)   AS gasto_total
FROM clientes c
JOIN boletos b ON b.cliente_id = c.cliente_id
GROUP BY c.cliente_id, c.nombre, c.tipo_cliente
ORDER BY gasto_total DESC
LIMIT 5;

-- 6. Tasa de cancelación por ruta
SELECT
    r.origen || ' → ' || r.destino               AS ruta,
    COUNT(*) FILTER (WHERE v.estado = 'cancelado')          AS viajes_cancelados,
    COUNT(*)                                                 AS viajes_totales,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE v.estado = 'cancelado') / COUNT(*)
    , 1)                                                      AS tasa_cancelacion_pct
FROM viajes v
JOIN rutas r ON r.ruta_id = v.ruta_id
GROUP BY r.origen, r.destino
ORDER BY tasa_cancelacion_pct DESC;

-- 7. Comparación de método de pago (mix de ingresos)
SELECT
    metodo_pago,
    COUNT(*)                                                        AS transacciones,
    ROUND(SUM(precio_pagado), 2)                                    AS ingresos,
    ROUND(100.0 * SUM(precio_pagado) / SUM(SUM(precio_pagado)) OVER (), 1) AS pct_del_total
FROM boletos
GROUP BY metodo_pago
ORDER BY ingresos DESC;
