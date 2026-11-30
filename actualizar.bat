@echo off
chcp 65001 > nul
rem Ciclo completo: descarga escuchas, tags y letras desde las APIs, genera los
rem dos reportes y los publica en GitHub Pages (carpeta docs).
rem Lo ejecuta la tarea "Last.fm escuchas" del Programador de tareas de Windows el
rem dia 1 de cada mes (o al prender el computador, si ese dia estaba apagado).
rem Cada paso que puede fallar se reintenta hasta 4 veces (red) o 2 (renders), con 1 minuto entre intentos
rem (ver docs_proyecto\FLUJO_DE_TRABAJO.txt). El log queda en data\logs\actualizacion.log

cd /d C:\git_joako\escuchas_last
if not exist data\logs mkdir data\logs
set LOG=data\logs\actualizacion.log
set RSCRIPT="C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe"
set QUARTO="C:\Program Files\RStudio\resources\app\bin\quarto\bin\quarto.exe"
if not defined ESPERA set ESPERA=60

echo ==== %date% %time% ==== >> %LOG%

rem Candado compartido con flujo_nocturno.sh: dos flujos a la vez danan los archivos.
rem mkdir falla si ya existe; un candado de mas de 1 dia es de una corrida que se corto.
forfiles /P data /M flujo.lock /D -1 /C "%ComSpec% /c rmdir @path" > nul 2>&1
mkdir data\flujo.lock 2> nul
if errorlevel 1 (
  echo [%time%] Hay otro flujo en curso: no se ejecuta >> %LOG%
  exit /b 1
)

rem 1. Datos (los scripts son incrementales: reintentar retoma donde quedo).
rem Fallan por la red, asi que se reintentan hasta 4 veces.
set MAXI=4
if not exist data\respaldo mkdir data\respaldo
copy /Y data\escuchas.parquet data\respaldo\escuchas_respaldo.parquet > nul
call :reintentar "Escuchas" %RSCRIPT% scripts\00.descargar_escuchas.R
rem Verificacion (paso 1.1): total no menor que el respaldo, rango, huecos y duplicados.
rem Si quedaron menos escuchas, se restaura el respaldo.
%RSCRIPT% scripts\01.verificar_escuchas.R data\respaldo\escuchas_respaldo.parquet >> %LOG% 2>&1
if errorlevel 1 (
  echo [%time%] Escuchas: menos que el respaldo, se restaura >> %LOG%
  copy /Y data\respaldo\escuchas_respaldo.parquet data\escuchas.parquet > nul
)
rem Base consolidada (paso 1.2): Last.fm + Spotify en los huecos del scrobbler
%RSCRIPT% scripts\01.1.consolidar_escuchas.R >> %LOG% 2>&1
call :reintentar "Etiquetas" %RSCRIPT% scripts\02.descargar_tags.R
call :reintentar "Letras" %RSCRIPT% scripts\03.descargar_letras.R
rem Letras buscadas en la web (data\letras_web.json), solo donde LRCLIB no tiene
%RSCRIPT% scripts\03.1.sumar_letras_web.R >> %LOG% 2>&1
rem Instrumentales marcadas por Joaquin en input\letras_por_revisar.xlsx
%RSCRIPT% scripts\03.3.marcar_instrumentales.R >> %LOG% 2>&1
rem Embeddings de las letras (unico paso en Python, entorno .venv); incremental
if exist .venv\Scripts\python.exe call :reintentar "Embeddings" .venv\Scripts\python.exe scripts\03.2.embeddings_letras.py
rem Vectores de las ideas ancla del reporte de letras (scripts\anclas_letras.csv)
if exist .venv\Scripts\python.exe call :reintentar "Anclas" .venv\Scripts\python.exe scripts\03.4.embeddings_anclas.py
call :reintentar "Clima" %RSCRIPT% scripts\04.descargar_clima.R
rem Audio de las canciones de mis playlists (ReccoBeats); incremental
call :reintentar "Audio" %RSCRIPT% scripts\04.1.descargar_audio.R
rem Anio de lanzamiento de cada disco (MusicBrainz, 1 consulta por segundo); incremental
call :reintentar "Lanzamientos" %RSCRIPT% scripts\04.2.descargar_lanzamientos.R
rem Chequeo de letras (paso 2.1): queda en el log
%RSCRIPT% scripts\05.chequear_letras.R >> %LOG% 2>&1

rem 2. Reportes: un error de codigo no se arregla reintentando, por eso 2 intentos.
rem Si alguno falla, no se publica (para no subir HTML viejo como si fuera nuevo).
set MAXI=2
set FALLO=
call :reintentar "Reporte general" %QUARTO% render reportes_qmd\07.analisis_escuchas.qmd
if errorlevel 1 set FALLO=1
rem Letras va despues del general: usa data\eras.parquet, que guarda el general
call :reintentar "Letras" %QUARTO% render reportes_qmd\11.letras.qmd
if errorlevel 1 set FALLO=1
call :reintentar "Reporte mensual" %RSCRIPT% scripts\08.generar_reporte_mensual.R
if errorlevel 1 set FALLO=1
call :reintentar "Metodologia" %QUARTO% render reportes_qmd\09.metodologia.qmd
if errorlevel 1 set FALLO=1
call :reintentar "Flujo" %QUARTO% render reportes_qmd\10.flujo_de_trabajo.qmd
if errorlevel 1 set FALLO=1
if defined FALLO (
  echo [%time%] Un render fallo: NO se publica. Revisar el log. >> %LOG%
  echo Fin con errores: %date% %time% >> %LOG%
  rmdir data\flujo.lock
  exit /b 1
)

rem 3. Publicacion en GitHub Pages y subida de cambios
copy /Y reportes_qmd\analisis_escuchas.html docs\analisis_escuchas.html >> %LOG% 2>&1
copy /Y reportes_qmd\letras.html docs\letras.html >> %LOG% 2>&1
copy /Y reportes_qmd\reporte_mensual.html docs\reporte_mensual.html >> %LOG% 2>&1
copy /Y reportes_qmd\metodologia.html docs\metodologia.html >> %LOG% 2>&1
copy /Y reportes_qmd\flujo.html docs\flujo.html >> %LOG% 2>&1
del /q reportes_qmd\*.knit.md reportes_qmd\*.rmarkdown > nul 2>&1
rem Los HTML de reportes_qmd ya quedaron copiados en docs: se borran para no duplicarlos
del /q reportes_qmd\analisis_escuchas.html reportes_qmd\letras.html reportes_qmd\reporte_mensual.html reportes_qmd\metodologia.html reportes_qmd\flujo.html > nul 2>&1
git add docs >> %LOG% 2>&1
git commit -m "Actualizacion mensual de los reportes" >> %LOG% 2>&1
set MAXI=4
call :reintentar "Pull" git pull --rebase --autostash
call :reintentar "Push" git push
echo Fin: %date% %time% >> %LOG%
rmdir data\flujo.lock
exit /b 0

rem Ejecuta un comando hasta MAXI veces y registra cada intento con la hora.
rem Uso: set MAXI=n y luego call :reintentar "Descripcion" comando argumentos...
:reintentar
set "DESC=%~1"
set "CMD="
:reintentar_armar
shift
if "%~1"=="" goto reintentar_correr
set CMD=%CMD% %1
goto reintentar_armar
:reintentar_correr
set /a INTENTO=1
:reintentar_intento
echo [%time%] %DESC%: intento %INTENTO% de %MAXI% >> %LOG%
%CMD% >> %LOG% 2>&1
if not errorlevel 1 (
  echo [%time%] %DESC%: OK >> %LOG%
  exit /b 0
)
echo [%time%] %DESC%: fallo >> %LOG%
if %INTENTO% GEQ %MAXI% (
  echo [%time%] %DESC%: FALLO %MAXI% veces >> %LOG%
  exit /b 1
)
set /a INTENTO+=1
rem Pausa con ping: funciona sin consola (timeout falla en la tarea programada)
set /a PINGS=%ESPERA%+1
"%SystemRoot%\System32\ping.exe" -n %PINGS% 127.0.0.1 > nul
goto reintentar_intento
