Pipeline ETL y Gobierno de Datos Maestros: Migración ERP Legado a Odoo (Arquitectura Medallion)
    
Implementación end-to-end de un pipeline de ingeniería y gobierno de datos para la extracción, depuración, estandarización y carga masiva de datos maestros desde un sistema ERP legado hacia Odoo ERP (módulos de Inventario, Compras, Ventas y Manufactura/MRP).
Nota de Confidencialidad: Todos los datos, códigos internos (CP0000...), costos referenciales y entidades de este repositorio han sido completamente anonimizados bajo el caso de estudio "Empresa Manufacturera de Joyas", manteniendo intacta la complejidad relacional y las reglas de negocio reales.
________________


Arquitectura del Pipeline (Patrón Medallion)
El flujo de datos está estructurado en tres capas progresivas de calidad y trazabilidad:
```mermaid
flowchart LR
    subgraph BRONZE ["🥉 Capa Bronce (Raw Data)"]
        A1[("articulos_cabecera<br/>(Productos crudos.csv)")]
        A2[("articulos_variantes<br/>(variantes crudos.csv)")]
        A3[("ldm_cabecera & detalle<br/>(LDM / Cantidades crudos.csv)")]
    end


    subgraph SILVER ["🥈 Capa Plata (SQL Transformations)"]
        B1["01_limpieza_catalogo.sql<br/>• Inferencia transitiva de modelos<br/>• Explosión LDM hasta nivel 3"]
        B2["02_reglas_listas_materiales.sql<br/>• Normalización de variantes<br/>• Reglas comerciales y categorías"]
    end


    subgraph GOLD ["🥇 Capa Oro (Odoo Ready)"]
        C1[("DATA EXPORTADA.csv<br/>Maestros & Atributos")]
        C2[("LDM EXPORTADO.csv<br/>Recetas & Operaciones")]
        C3{{"Odoo ERP<br/>(7,858+ Bienes Activos)"}}
    end


    A1 & A2 & A3 --> B1
    B1 --> B2
    B2 --> C1 & C2
    C1 & C2 --> C3
```


________________


Aspectos Técnicos Destacados
* Inferencia Jerárquica y Recursiva en SQL (CTEs): Resolución automática de modelos de joyería (Alpha, Omega, Astra, etc.) mediante búsqueda transitiva padre-hijo en las Listas de Materiales (ModelosResueltos) y explosión recursiva hasta 3 niveles de profundidad para detectar broches y terminales ensamblados (BrochesCompletosPorArticulo).
* Normalización Determinística de Variantes: Uso de funciones de ventana (ROW_NUMBER() OVER (PARTITION BY ...)) para desnormalizar atributos heterogéneos (Color y Longitud), evitando la explosión combinatoria de SKUs duplicados durante la importación multi-fila de Odoo.
* Gobierno y Calidad de Datos (Data Quality Gates): Estandarización posicional estricta de nomenclaturas, reglas automatizadas para habilitar rutas de Compras (artículos importados) y Ventas (productos con acabado final), y documentación completa de linaje.
________________


Estructura del Repositorio
migracion-erp-odoo-medallion/
├── README.md                                  # Documentación principal y arquitectura
├── .gitignore                                 # Exclusión de credenciales y archivos temporales
├── 01_bronze_datos_crudos/                    # Muestras anonimizadas del sistema legado (Raw)
│   ├── Productos crudos.csv
│   ├── variantes crudos.csv
│   ├── LDM crudos.csv
│   └── Cantidades crudos.csv
├── 02_silver_limpieza_sql/                    # Scripts SQL de transformación y reglas de negocio
│   ├── 01_limpieza_catalogo.sql
│   └── 02_reglas_listas_materiales.sql
├── 03_gold_carga_odoo/                        # Datasets curados listos para ingesta en Odoo
│   ├── DATA EXPORTADA.csv
│   └── LDM EXPORTADO.csv
├── 04_gobierno_y_documentacion/               # Artefactos de Gobierno de Datos
│   ├── DATA_DICTIONARY.md                     # Diccionario de datos y mapa de linaje
│   └── DATA_QUALITY_RULES.md                  # Políticas de estandarización y calidad
└── imagenes/                                  # Evidencia visual del entorno desplegado
    └── odoo_inventory_kanban.png

________________
Evidencia del Entorno Desplegado en Odoo
Catálogo maestro estandarizado e importado en el módulo de Inventario de Odoo, con variantes, categorías jerárquicas y trazabilidad de referencias internas (CP0000...):

(Para revisar el detalle técnico campo por campo y las reglas de validación aplicadas, consulta DATA_DICTIONARY.md y DATA_QUALITY_RULES.md).
________________


Cómo Reproducir el Flujo
1. Explorar la Capa Bronce: Revisa los archivos fuente en 01_bronze_datos_crudos/ para observar el formato no estandarizado de origen.
2. Ejecutar Transformaciones (Capa Plata): Corre los scripts de 02_silver_limpieza_sql/ en un motor compatible con SQL estándar/SQLite/PostgreSQL sobre las tablas base (articulos_cabecera, articulos_variantes_atributos, ldm_cabecera, ldm_detalle_componentes).
3. Importar en Odoo (Capa Oro): En una instancia limpia de Odoo (v16/v17/v18) con los módulos de Inventario y Fabricación activos, dirígete a Inventario  Productos  Favoritos  Importar registros y carga 03_gold_carga_odoo/DATA EXPORTADA.csv, seguido de LDM EXPORTADO.csv en el módulo de Fabricación.
________________


Autor
Edeer Jadid Yauricasa Quispe — Ingeniero de Sistemas de Información | Especialista en ETL, SQL y Gobierno de Datos
   * Email: yauricasaquispeedeerjadid@gmail.com
   * Ubicación: Lima, Perú