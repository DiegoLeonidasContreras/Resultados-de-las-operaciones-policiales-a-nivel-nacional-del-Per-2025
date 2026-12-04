[README.md](https://github.com/user-attachments/files/35892920/README.md)
Resultados de las operaciones policiales a nivel nacional (Perú, 2025)

Evaluación final del **Módulo IV – R Studio**. Análisis descriptivo (univariado y bivariado) de la producción policial del MININTER, con un enfoque económico: ¿qué ocurre más?, ¿dónde es más "fácil" capturar? y ¿cuánto rinde un operativo adicional?

**Equipo:** Leonidas Contreras Diego Mael
            Quispe Pino Julio Santiago

## Objetivo

Identificar patrones en las operaciones policiales de 2025 y priorizar un segmento relevante, usando eficiencia (detenidos por operativo), concentración (Pareto) y elasticidad (operativos → detenidos).

## Fuente de datos

- **Dataset:** Resultados de las operaciones policiales a nivel nacional – MININTER
- **Plataforma:** [Plataforma Nacional de Datos Abiertos](https://www.datosabiertos.gob.pe/dataset/resultados-de-las-operaciones-policiales-nivel-nacional-mininter)
- **Cobertura:** enero–diciembre de 2025, 10,584 registros, 18 indicadores, 49 dependencias policiales
- **Variables:** `AÑO`, `MES`, `VARIABLE`, `DEPENDENCIAS`, `DIR_REG_FRE`, `VALOR`

> Nota: `VALOR` mezcla unidades (casos, kilos, envoltorios, soles). El análisis nunca suma indicadores distintos entre sí.

## Estructura del repositorio

```
├── EVALUACION_FINAL_MODULO_IV.R      # script completo
├── data/
│   └── DATASET_Produccion_Policial_2025.csv
├── graficos/                         # se generan al ejecutar el script
└── README.md
```

## Cómo ejecutarlo

1. Clona el repositorio y abre `EVALUACION_FINAL_MODULO_IV.R` en RStudio.
2. Ajusta la ruta en la sección 1 del script:
   ```r
   ruta <- "data/DATASET_Produccion_Policial_2025.csv"
   ```
   Asegúrate de que el directorio de trabajo sea la carpeta del proyecto (`Session > Set Working Directory > To Source File Location`).
3. Ejecuta el script completo. Instala automáticamente los paquetes que falten.

**Paquetes:** `ggplot2`, `dplyr`, `tidyr`, `scales`, `ggrepel`

## Contenido del análisis

| Sección | Qué hace |
|---|---|
| Carga y limpieza | Lectura del CSV, renombrado de columnas, `VALOR` numérico, meses ordenados |
| Univariado | Estadísticos (media, mediana, CV, asimetría, curtosis), histograma de detenidos, ranking de lo que más ocurre, droga incautada en kilos |
| Bivariado | Eficiencia (detenidos por 100 operativos), operativos vs. detenidos, estacionalidad mensual, Pareto del contrabando |
| Priorización | Segmento con mayor relevancia: la dependencia con más detenidos |
| Análisis final | Regresión log-log (elasticidad) entre operativos y detenidos |

## Gráficos generados

1. `g1_histograma_detenidos.png`: distribución de detenidos por dependencia y mes
2. `g2_que_mas_ocurre.png`: acciones policiales más frecuentes
3. `g3_drogas_kilos.png`: marihuana, clorhidrato de cocaína y pasta básica incautadas
4. `g4_eficiencia.png`: detenidos por cada 100 operativos
5. `g5_operativos_vs_detenidos.png`: relación entre operativos y detenidos
6. `g6_estacionalidad.png`: evolución mensual
7. `g7_pareto_contrabando.png`: concentración del contrabando valorizado
8. `g8_segmento_priorizado.png`: segmento priorizado

## Principales hallazgos

- **Lo que más ocurre:** papeletas de tránsito (≈1.3 millones) y operativos (≈1.1 millones); entre detenciones, los detenidos peruanos por diversos delitos (≈268 mil).
- **Droga más incautada (kilos):** marihuana (≈128 mil), muy por encima de clorhidrato de cocaína (≈40 mil) y pasta básica (≈14 mil).
- **Mayor eficiencia:** RP La Libertad (≈220 detenidos por 100 operativos), seguida de DIRINCRI (≈126) y DIVIIC-GRECCO (≈124).
- **Rendimientos decrecientes:** la elasticidad operativos → detenidos es ≈0.71–0.76; un 1% más de operativos se asocia con menos de 1% más de detenidos.
- **Concentración:** DIRNIC reúne ≈S/ 290 millones de ≈S/ 450 millones de contrabando valorizado.
- **Segmento priorizado:** RP Lima, con 23.7% de los detenidos nacionales.

## Limitaciones

- Datos de un solo año (2025), sin comparación temporal entre años.
- Los indicadores están en unidades distintas y no incluyen costos, por lo que se habla de eficiencia operativa y no de rentabilidad económica.
- Muchos registros en cero (por ejemplo, organizaciones criminales desarticuladas), lo que genera distribuciones muy asimétricas.
- Los resultados son asociaciones descriptivas, no efectos causales.

## Licencia y uso de datos

Datos abiertos del Estado peruano. Proyecto con fines académicos.
