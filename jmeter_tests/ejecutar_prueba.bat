@echo off
echo ========================================
echo   Prueba de Rendimiento - DishBudget
echo ========================================
echo.

set JMETER_HOME=C:\Users\Emersonx234\OneDrive\Desktop\apache-jmeter-5.6.3
set TEST_PLAN=%~dp0DishBudget_Firebase_Test.jmx
set RESULTS_FILE=%~dp0resultados_%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%.jtl
set REPORT_DIR=%~dp0reporte_html_%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%

echo Test Plan: %TEST_PLAN%
echo Resultados: %RESULTS_FILE%
echo Reporte: %REPORT_DIR%
echo.

echo Iniciando prueba...
"%JMETER_HOME%\bin\jmeter.bat" -n -t "%TEST_PLAN%" -l "%RESULTS_FILE%" -e -o "%REPORT_DIR%"

echo.
echo ========================================
echo   Prueba completada
echo ========================================
echo.
echo Abre el reporte en: %REPORT_DIR%\index.html
echo.
pause
