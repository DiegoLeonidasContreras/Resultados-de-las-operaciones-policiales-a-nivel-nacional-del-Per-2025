#============================================================================================================
# EVALUACIÓN FINAL - MÓDULO IV - R STUDIO
# Tema: Resultados de las operaciones policiales a nivel nacional (2025)
# ¿Qué ocurre más? ¿Dónde es más "fácil" capturar? ¿Qué rinde más?
# Equipo: LEONIDAS CONTRERAS DIEGO 
#         QUISPE PINO JULIO SANTIAGO
# Fuente: Plataforma Nacional de Datos Abiertos - MININTER
# https://www.datosabiertos.gob.pe/dataset/resultados-de-las-operaciones-policiales-nivel-nacional-mininter
#===========================================================================================================

# 0. PAQUETES ---------------------------------------------------------
paquetes <- c("ggplot2", "dplyr", "tidyr", "scales", "ggrepel")
for (p in paquetes) {
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p)
  library(p, character.only = TRUE)
}

rm(list = ls())

# 1. CONFIGURACIÓN ----------------------------------------------------
ruta <- "D:/CLASES R STUDIO/DATOS/DATASET_Produccion Policial_2025.csv"
fuente <- "Elaboración propia con datos del MININTER (Datos Abiertos, 2025)"
dir.create("graficos", showWarnings = FALSE)


# 2. CARGA Y REVISIÓN -------------------------------------------------
df <- read.csv(ruta, encoding = "UTF-8", stringsAsFactors = FALSE)
# Renombramos por posición para evitar problemas con la Ñ de "AÑO"
ncol(df)   # debe ser 6
names(df) <- c("ANIO", "MES", "VARIABLE", "DEPENDENCIAS", "DIR_REG_FRE", "VALOR")
glimpse(df)
colSums(is.na(df))          # no debería haber NA
table(df$ANIO)              # solo 2025
table(df$MES)               # 12 meses
table(df$VARIABLE)          # 18 indicadores policiales
table(df$DIR_REG_FRE)       # tipo de unidad: Región, DIRNIC, DIRNOS, Frente...

# Limpieza: texto sin espacios sobrantes, VALOR numérico, meses ordenados
df <- df %>%
  mutate(across(where(is.character), ~ gsub(" {2,}", " ", trimws(.x))),
         VALOR = as.numeric(as.character(VALOR)),
         MES = factor(MES, levels = c("ENE","FEB","MAR","ABR","MAY","JUN",
                                      "JUL","AGO","SET","OCT","NOV","DIC")))

summary(df$VALOR)


# Función de asimetría y curtosis 
asimetria <- function(x) { x <- x[!is.na(x)]; mean((x - mean(x))^3) / sd(x)^3 }
curtosis  <- function(x) { x <- x[!is.na(x)]; mean((x - mean(x))^4) / sd(x)^4 }

# Tabla ancha: una fila por dependencia-mes y una columna por indicador
ancho <- df %>%
  group_by(MES, DEPENDENCIAS, DIR_REG_FRE, VARIABLE) %>%
  summarise(VALOR = sum(VALOR, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(names_from = VARIABLE, values_from = VALOR, values_fill = 0)

ancho <- ancho %>%
  mutate(DETENIDOS = `DETENIDOS DIVERSOS DELITOS (PERUANOS)` +
                     `DETENIDOS DIVERSOS DELITOS (EXTRANJEROS)`)

# 3. ANÁLISIS UNIVARIADO ----------------------------------------------

# 3.1 Estadísticos de los detenidos por dependencia-mes
ancho %>%
  summarise(N = n(),
            Promedio  = mean(DETENIDOS),
            Mediana   = median(DETENIDOS),
            Sd        = sd(DETENIDOS),
            Varianza  = sd(DETENIDOS)^2,
            CV        = Sd * 100 / Promedio,   # alta dispersión
            Asimetria = asimetria(DETENIDOS),  # >0: cola derecha
            Curtosis  = curtosis(DETENIDOS))

# GRÁFICO 1 (univariado): distribución de detenidos por dependencia-mes
g1 <- ancho %>%
  ggplot(aes(x = log(DETENIDOS + 1))) +
  geom_histogram(fill = "steelblue", color = "white", bins = 25) +
  labs(title = "Distribución de detenidos por dependencia y mes",
       subtitle = "Pocas unidades concentran la mayor parte de las detenciones (2025)",
       x = "Detenidos (log)", y = "Frecuencia", caption = fuente) +
  theme_minimal()
print(g1)
ggsave("graficos/g1_histograma_detenidos.png", g1, width = 8, height = 5, dpi = 300)

# GRÁFICO 2 (univariado): ¿QUÉ ES LO QUE MÁS OCURRE?
# Solo indicadores contados en "casos/personas" (comparables entre sí)
casos <- c("OPERATIVOS", "PAPELETAS INFRACCION RNT",
           "DETENIDOS DIVERSOS DELITOS (PERUANOS)", "DETENIDOS POR REQUISITORIADO",
           "INTERVENCION EXTRAJEROS (LEY MIGRATORIA)",
           "DETENIDOS DIVERSOS DELITOS (EXTRANJEROS)",
           "BANDAS CRIMINALES DESARTICULADAS", "ARMAS DE FUEGO", "ARMAS BLANCAS",
           "ORGANIZACIONES CRIMINALES DESARTICULADAS")

g2 <- df %>%
  filter(VARIABLE %in% casos) %>%
  group_by(VARIABLE) %>%
  summarise(Total = sum(VALOR, na.rm = TRUE), .groups = "drop") %>%
  mutate(Destacado = if_else(Total == max(Total), "#EC5A41", "steelblue")) %>%
  ggplot(aes(y = reorder(VARIABLE, Total), x = Total)) +
  geom_col(aes(fill = Destacado)) +
  scale_fill_identity() +
  geom_text(aes(label = scales::comma(Total)), hjust = -0.1, size = 3.2) +
  scale_x_log10(labels = scales::comma, expand = expansion(mult = c(0, 0.25))) +
  labs(title = "¿Qué es lo que más ocurre? Acciones policiales en 2025",
       subtitle = "Escala logarítmica (casos, personas o intervenciones)",
       x = "Total anual (log)", y = "", caption = fuente) +
  theme_minimal()
print(g2)
ggsave("graficos/g2_que_mas_ocurre.png", g2, width = 10, height = 5.5, dpi = 300)

# GRÁFICO 3 (univariado): ¿QUÉ DROGA SE INCAUTA MÁS? (en kilos)
g3 <- df %>%
  filter(VARIABLE %in% c("MARIHUANA (KILOS)", "CC (KILOS)", "PBC (KILOS)")) %>%
  group_by(VARIABLE) %>%
  summarise(Total = sum(VALOR, na.rm = TRUE), .groups = "drop") %>%
  ggplot(aes(x = reorder(VARIABLE, -Total), y = Total, fill = VARIABLE)) +
  geom_col(show.legend = FALSE) +
  geom_text(aes(label = scales::comma(Total, accuracy = 1)), vjust = -0.5) +
  scale_y_continuous(labels = scales::comma, expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Droga incautada en 2025 (kilos)",
       subtitle = "Marihuana, clorhidrato de cocaína (CC) y pasta básica (PBC)",
       x = "", y = "Kilos", caption = fuente) +
  theme_minimal()
print(g3)
ggsave("graficos/g3_drogas_kilos.png", g3, width = 8, height = 5, dpi = 300)

# 4. ANÁLISIS BIVARIADO -----------------------------------------------

# Resumen por dependencia: ¿quién captura más por cada operativo?
por_dep <- ancho %>%
  group_by(DEPENDENCIAS, DIR_REG_FRE) %>%
  summarise(Operativos = sum(OPERATIVOS),
            Detenidos  = sum(DETENIDOS),
            Dinero     = sum(`DINERO INCAUTADO (SOLES)`),
            Contrabando = sum(`CONTRABANDO (VALORIZACION)`),
            .groups = "drop") %>%
  mutate(Detenidos_x_100op = if_else(Operativos > 0, Detenidos * 100 / Operativos, NA_real_),
         Dinero_x_op       = if_else(Operativos > 0, Dinero / Operativos, NA_real_))

print(por_dep %>% arrange(desc(Detenidos)) %>% head(10))

# Solo unidades con operativos suficientes para comparar (evita ratios engañosos)
comparables <- por_dep %>% filter(Operativos >= 500)

# GRÁFICO 4 (bivariado): ¿DÓNDE ES MÁS "FÁCIL" ATRAPAR? detenidos por 100 operativos
g4 <- comparables %>%
  arrange(desc(Detenidos_x_100op)) %>%
  head(15) %>%
  ggplot(aes(y = reorder(DEPENDENCIAS, Detenidos_x_100op), x = Detenidos_x_100op,
             fill = DIR_REG_FRE)) +
  geom_col() +
  geom_text(aes(label = round(Detenidos_x_100op, 1)), hjust = -0.2, size = 3.2) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Eficiencia policial: detenidos por cada 100 operativos",
       subtitle = "Unidades con al menos 500 operativos en 2025",
       x = "Detenidos por 100 operativos", y = "", fill = "Tipo de unidad",
       caption = fuente) +
  theme_minimal()
print(g4)
ggsave("graficos/g4_eficiencia.png", g4, width = 9, height = 6, dpi = 300)

# GRÁFICO 5 (bivariado): más operativos -> ¿más detenidos? (elasticidad)
d_xy <- por_dep %>% filter(Operativos > 0, Detenidos > 0)

g5 <- d_xy %>%
  ggplot(aes(x = Operativos, y = Detenidos)) +
  geom_point(aes(color = DIR_REG_FRE), size = 2.5, alpha = 0.8) +
  geom_smooth(method = "lm", se = TRUE, color = "black", linewidth = 0.7) +
  geom_text_repel(aes(label = DEPENDENCIAS), size = 2.8, max.overlaps = Inf) +
  scale_x_log10(labels = scales::comma) +
  scale_y_log10(labels = scales::comma) +
  labs(title = "Operativos vs. detenidos por dependencia",
       subtitle = "Escala logarítmica: la pendiente es la elasticidad",
       x = "Operativos (log)", y = "Detenidos (log)", color = "Tipo de unidad",
       caption = fuente) +
  theme_minimal()
print(g5)
ggsave("graficos/g5_operativos_vs_detenidos.png", g5, width = 9, height = 6, dpi = 300)

# GRÁFICO 6 (bivariado): estacionalidad mensual
g6 <- df %>%
  filter(VARIABLE %in% c("OPERATIVOS", "DINERO INCAUTADO (SOLES)",
                         "DETENIDOS DIVERSOS DELITOS (PERUANOS)")) %>%
  group_by(MES, VARIABLE) %>%
  summarise(Total = sum(VALOR, na.rm = TRUE), .groups = "drop") %>%
  ggplot(aes(x = MES, y = Total, group = VARIABLE)) +
  geom_line(color = "steelblue", linewidth = 1) +
  geom_point(color = "steelblue", size = 2) +
  facet_wrap(~VARIABLE, scales = "free_y", ncol = 1) +
  scale_y_continuous(labels = scales::comma) +
  labs(title = "Evolución mensual de la producción policial (2025)",
       x = "Mes", y = "Total", caption = fuente) +
  theme_minimal()
print(g6)
ggsave("graficos/g6_estacionalidad.png", g6, width = 8, height = 8, dpi = 300)

# GRÁFICO 7 (bivariado): concentración (Pareto) del contrabando valorizado
g7 <- por_dep %>%
  filter(Contrabando > 0) %>%
  arrange(desc(Contrabando)) %>%
  mutate(Part = Contrabando / sum(Contrabando), Acum = cumsum(Part)) %>%
  head(10) %>%
  ggplot(aes(x = reorder(DEPENDENCIAS, -Contrabando), y = Part)) +
  geom_col(fill = "steelblue") +
  geom_line(aes(y = Acum, group = 1), color = "#EC5A41", linewidth = 1) +
  geom_point(aes(y = Acum), color = "#EC5A41") +
  scale_y_continuous(labels = scales::percent) +
  labs(title = "Contrabando valorizado: concentración por dependencia",
       subtitle = "Barras: participación | Línea: participación acumulada",
       x = "", y = "% del total (S/)", caption = fuente) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
print(g7)
ggsave("graficos/g7_pareto_contrabando.png", g7, width = 9, height = 5.5, dpi = 300)

# 5. PRIORIZACIÓN DE UN SEGMENTO --------------------------------------
# Criterio de relevancia: la dependencia con más detenidos en el año
segmento <- por_dep %>% arrange(desc(Detenidos)) %>% slice(1)
dep_prior <- segmento$DEPENDENCIAS
cat("Segmento priorizado:", dep_prior, "\n")
cat("Participación en detenidos nacionales:",
    scales::percent(segmento$Detenidos / sum(por_dep$Detenidos), accuracy = 0.1), "\n")

# GRÁFICO 8: segmento priorizado, evolución mensual y eficiencia
g8 <- ancho %>%
  filter(DEPENDENCIAS == dep_prior) %>%
  select(MES, OPERATIVOS, DETENIDOS) %>%
  pivot_longer(-MES, names_to = "Indicador", values_to = "Valor") %>%
  ggplot(aes(x = MES, y = Valor, color = Indicador, group = Indicador)) +
  geom_line(linewidth = 1) + geom_point() +
  scale_y_log10(labels = scales::comma) +
  labs(title = paste("Segmento priorizado:", dep_prior),
       subtitle = "Operativos y detenidos por mes (escala log)",
       x = "Mes", y = "Cantidad (log)", color = "", caption = fuente) +
  theme_minimal()
print(g8)
ggsave("graficos/g8_segmento_priorizado.png", g8, width = 8, height = 5, dpi = 300)

# 6. ANÁLISIS FINAL: RELACIÓN ENTRE VARIABLES -------------------------
# Elasticidad: ¿cuánto suben los detenidos si suben 1% los operativos?
modelo <- lm(log(Detenidos) ~ log(Operativos), data = d_xy)
summary(modelo)
cor(log(d_xy$Operativos), log(d_xy$Detenidos))

# Elasticidad dentro de dependencia-mes (más observaciones)
d_mes <- ancho %>% filter(OPERATIVOS > 0, DETENIDOS > 0)
modelo2 <- lm(log(DETENIDOS) ~ log(OPERATIVOS), data = d_mes)
summary(modelo2)

# 7. CONCLUSIONES -----------------------------------------------------

# - Lo que más ocurre:
#   Las acciones más frecuentes en 2025 son las papeletas de tránsito
#   (cerca de 1.3 millones) y los operativos (cerca de 1.1 millones).
#   Entre las detenciones, predominan los detenidos peruanos por diversos
#   delitos (cerca de 268 mil). En droga incautada, la marihuana lidera
#   en kilos (cerca de 128 mil), muy por encima del clorhidrato de cocaína
#   (cerca de 40 mil) y la pasta básica (cerca de 14 mil).

# - Dónde es más "fácil" capturar (detenidos por operativo):
#   RP La Libertad es la unidad más eficiente, con cerca de 220 detenidos
#   por cada 100 operativos, seguida de DIRINCRI (cerca de 126) y
#   DIVIIC-GRECCO (cerca de 124). Las unidades especializadas y algunas
#   regiones capturan más por operativo que el promedio, lo que sugiere
#   que operativos más focalizados rinden más que los masivos.

# - Concentración del contrabando:
#   El contrabando valorizado está muy concentrado: DIRNIC reúne cerca
#   de S/ 290 millones de un total de cerca de S/ 450 millones (más del
#   60%). Pocas unidades explican la mayor parte del valor incautado.

# - Segmento priorizado:
#   Se prioriza RP Lima por ser la dependencia con más detenidos en 2025
#   (23.7% del total nacional). Es el segmento donde cualquier mejora de
#   eficiencia tiene el mayor impacto en el resultado nacional.

# - Recomendación:
#   Redirigir recursos de operativos masivos hacia operativos focalizados
#   y de inteligencia, replicando las prácticas de las unidades más
#   eficientes, y reforzar la unidad que concentra el contrabando.

# - Limitaciones:
#   Los datos cubren solo 2025, los indicadores tienen unidades distintas
#   y no incluyen costos reales, por lo que se mide eficiencia operativa
#   y no rentabilidad económica. Hay muchos ceros y las distribuciones son
#   muy asimétricas. Los resultados son asociaciones descriptivas, no
#   efectos causales.