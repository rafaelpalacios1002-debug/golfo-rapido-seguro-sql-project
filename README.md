# 🚤 Golfo Rápido y Seguro — SQL KPI Project

Proyecto SQL enfocado en operaciones logísticas, análisis de KPIs e insights de negocio para un servicio ficticio de transporte marítimo/fluvial de pasajeros (rutas tipo Turbo–Necoclí–Capurganá–Acandí, golfo de Urabá).

Incluye un modelo relacional completo, datos sintéticos de 6 meses de operación (~542 viajes, ~13,600 boletos) y 7 queries de KPI listas para ejecutar.

## 📁 Estructura del proyecto

```
golfo-rapido-seguro-sql-project/
├── schema.sql          # DDL: 5 tablas relacionadas (rutas, embarcaciones, clientes, viajes, boletos)
├── generate_seed.py    # Script Python que genera datos sintéticos reproducibles (seed=42)
├── seed_data.sql       # Datos generados: 5 rutas, 3 embarcaciones, 20 clientes, 542 viajes, ~13,600 boletos
├── kpi_queries.sql     # 7 queries de análisis de negocio
├── LICENSE
└── README.md
```

## 🗄️ Modelo de datos

5 tablas relacionadas con llaves foráneas e índices sobre las columnas más consultadas (fecha de viaje, fecha de compra):

`rutas` → `viajes` → `boletos` ← `clientes`
`embarcaciones` → `viajes`

## 🚀 Cómo usarlo

```bash
# PostgreSQL
createdb golfo_rapido_seguro
psql -d golfo_rapido_seguro -f schema.sql
psql -d golfo_rapido_seguro -f seed_data.sql
psql -d golfo_rapido_seguro -f kpi_queries.sql

# Regenerar los datos sintéticos (opcional)
python generate_seed.py > seed_data.sql
```

> Las queries también se validaron en DuckDB (motor usado en mi proyecto [wine-classifier](https://github.com/rafaelpalacios1002-debug/wine-classifier)), ya que comparte gran parte de la sintaxis SQL estándar con PostgreSQL.

## 📊 KPIs incluidos y resultados de ejemplo

Resultados obtenidos al correr `kpi_queries.sql` contra los datos sintéticos incluidos (6 meses, dic 2025–may 2026):

| # | KPI | Resultado de ejemplo |
|---|-----|----------------------|
| 1 | Ingresos y boletos por mes | Entre ~$139M y ~$165M COP/mes, ticket promedio ~$64,000–$68,700 |
| 2 | Crecimiento mensual de ingresos (%) | Variación mensual entre -8.0% y +18.9% |
| 3 | Ocupación promedio por ruta | Entre 61.8% y 64.6% según ruta |
| 4 | ROI mensual por embarcación | Entre 60.9% y 117.5% según mes y embarcación |
| 5 | Top 5 clientes por gasto | Cliente top con ~$50.9M COP en boletos acumulados |
| 6 | Tasa de cancelación por ruta | Entre 0.9% y 3.7% según ruta |
| 7 | Mix de ingresos por método de pago | Tarjeta 49.7% · Transferencia 25.5% · Efectivo 24.8% |

*(Cifras generadas por un modelo sintético con estacionalidad de fin de semana — no son datos operativos reales, sino una simulación para efectos de portafolio.)*

## 🛠️ Tecnologías

- SQL (PostgreSQL — window functions, CTEs, `FILTER`, `LAG`)
- Python (generación de datos sintéticos reproducibles)
- DuckDB (validación local de las queries)

## 📈 Próximos pasos

- [ ] Agregar vista materializada para el dashboard de KPIs mensuales
- [ ] Conectar a Power BI / Metabase para visualización
- [ ] Agregar tabla de mantenimiento de embarcaciones y cruzar con costos operativos reales

## 📄 Licencia

MIT — ver [LICENSE](LICENSE).
