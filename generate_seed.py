"""
Genera seed_data.sql con datos sintéticos pero realistas para
Golfo Rápido y Seguro (empresa ficticia de transporte fluvial/marítimo).

Uso: python generate_seed.py > seed_data.sql
"""
import random
from datetime import datetime, timedelta

random.seed(42)  # reproducible

# ---------------------------------------------------------------
# Catálogo base
# ---------------------------------------------------------------
RUTAS = [
    ("Turbo", "Necoclí", 22.5, 35, 25000),
    ("Turbo", "Capurganá", 78.0, 120, 90000),
    ("Necoclí", "Capurganá", 60.0, 95, 75000),
    ("Turbo", "Acandí", 65.0, 100, 80000),
    ("Necoclí", "Acandí", 48.0, 80, 65000),
]

EMBARCACIONES = [
    ("Golfo Rápido I", 40, 850000, 2018),
    ("Golfo Rápido II", 55, 1100000, 2020),
    ("Golfo Seguro I", 30, 650000, 2016),
]

NOMBRES = [
    "Camila Torres","Andrés Mejía","Luisa Restrepo","Juan Pérez","María Gómez",
    "Carlos Ruiz","Valentina Ríos","Santiago López","Daniela Cárdenas","Felipe Ortiz",
    "Laura Muñoz","Diego Herrera","Sofía Castro","Miguel Ángel Pino","Paula Jiménez",
    "Jorge Salazar","Natalia Vélez","Ricardo Suárez","Isabella Correa","David Zapata",
]
TIPOS_CLIENTE = ["regular","regular","regular","frecuente","frecuente","corporativo"]
METODOS_PAGO = ["efectivo","tarjeta","tarjeta","transferencia"]

lines = []
lines.append("-- ============================================================")
lines.append("-- Seed data (sintética) para Golfo Rápido y Seguro")
lines.append("-- Generado con generate_seed.py — 6 meses de operación simulada")
lines.append("-- ============================================================\n")

# Rutas
lines.append("INSERT INTO rutas (origen, destino, distancia_km, duracion_min, precio_base) VALUES")
lines.append(",\n".join(
    f"('{o}', '{d}', {dist}, {dur}, {precio})" for o, d, dist, dur, precio in RUTAS
) + ";\n")

# Embarcaciones
lines.append("INSERT INTO embarcaciones (nombre, capacidad_pasajeros, costo_operativo_dia, anio_fabricacion) VALUES")
lines.append(",\n".join(
    f"('{n}', {cap}, {costo}, {anio})" for n, cap, costo, anio in EMBARCACIONES
) + ";\n")

# Clientes
lines.append("INSERT INTO clientes (nombre, tipo_cliente, fecha_registro) VALUES")
cliente_rows = []
start_reg = datetime(2025, 10, 1)
for nombre in NOMBRES:
    fecha = start_reg + timedelta(days=random.randint(0, 260))
    tipo = random.choice(TIPOS_CLIENTE)
    cliente_rows.append(f"('{nombre}', '{tipo}', '{fecha.date()}')")
lines.append(",\n".join(cliente_rows) + ";\n")

n_rutas = len(RUTAS)
n_embarcaciones = len(EMBARCACIONES)
n_clientes = len(NOMBRES)

# Viajes + boletos: 6 meses, ~2 viajes por ruta por semana
viaje_rows = []
boleto_rows = []
viaje_id = 1
boleto_id = 1
start_date = datetime(2025, 12, 1)
end_date = datetime(2026, 5, 31)

d = start_date
while d <= end_date:
    for ruta_id in range(1, n_rutas + 1):
        # ~60% de probabilidad de viaje en un día dado por ruta
        if random.random() < 0.6:
            embarcacion_id = random.randint(1, n_embarcaciones)
            capacidad = EMBARCACIONES[embarcacion_id - 1][1]
            precio_base = RUTAS[ruta_id - 1][4]

            # ocupación con estacionalidad: fines de semana más llenos
            factor_ocupacion = random.uniform(0.55, 0.95) if d.weekday() >= 4 else random.uniform(0.35, 0.75)
            ocupados = max(1, int(capacidad * factor_ocupacion))
            estado = "completado" if random.random() > 0.03 else "cancelado"

            hora = random.choice([6, 7, 9, 13, 15])
            fecha_salida = d.replace(hour=hora, minute=random.choice([0, 15, 30]))

            viaje_rows.append(
                f"({ruta_id}, {embarcacion_id}, '{fecha_salida}', "
                f"{ocupados if estado=='completado' else 0}, '{estado}')"
            )

            if estado == "completado":
                for _ in range(ocupados):
                    cliente_id = random.randint(1, n_clientes)
                    # variación de precio +/-10% (promociones, temporada)
                    precio_pagado = round(precio_base * random.uniform(0.9, 1.1), 2)
                    metodo = random.choice(METODOS_PAGO)
                    fecha_compra = fecha_salida - timedelta(days=random.randint(0, 14),
                                                              hours=random.randint(0, 23))
                    boleto_rows.append(
                        f"({viaje_id}, {cliente_id}, {precio_pagado}, '{fecha_compra}', '{metodo}')"
                    )
                    boleto_id += 1
            viaje_id += 1
    d += timedelta(days=1)

lines.append("INSERT INTO viajes (ruta_id, embarcacion_id, fecha_salida, asientos_ocupados, estado) VALUES")
lines.append(",\n".join(viaje_rows) + ";\n")

lines.append("INSERT INTO boletos (viaje_id, cliente_id, precio_pagado, fecha_compra, metodo_pago) VALUES")
lines.append(",\n".join(boleto_rows) + ";\n")

print("\n".join(lines))

import sys
print(f"-- Generado: {len(viaje_rows)} viajes, {len(boleto_rows)} boletos", file=sys.stderr)
