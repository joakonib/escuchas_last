remove(list=ls())

# 0. Cargo paquetes ------
pacman::p_load(tidyverse)

# 1. Mes del reporte ------
#### sin argumento usa el mes anterior
args <- commandArgs(trailingOnly = TRUE)
mes <- if (length(args) > 0) args[1] else format(floor_date(today(), "month") - months(1), "%Y-%m")

dir.create("reportes", showWarnings = FALSE)
salida <- paste0("reporte_", mes, ".html")

# 2. Render y copia ------
quarto <- Sys.which("quarto")
if (quarto == "") quarto <- "C:/Program Files/RStudio/resources/app/bin/quarto/bin/quarto.exe"

#### sin --output: dentro del proyecto (_quarto.yml) Quarto buscaría los archivos de apoyo en la raíz.
#### El HTML queda junto al qmd, en reportes_qmd/reporte_mensual.html, y de ahí se copia a reportes/
estado <- system2(quarto, c("render", "reportes_qmd/08.reporte_mensual.qmd", "-P", paste0("mes:", mes)))
if (estado != 0) stop("Falló el render del reporte de ", mes)

file.copy("reportes_qmd/reporte_mensual.html", file.path("reportes", salida), overwrite = TRUE)
message("Reporte listo: reportes_qmd/reporte_mensual.html (copia en reportes/", salida, ")")
