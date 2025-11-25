@echo off
cd /d "C:\Users\Emersonx234\OneDrive\Desktop\apache-jmeter-5.6.3\bin"
jmeter.bat -n -t "C:\Users\Emersonx234\OneDrive\Desktop\primera_flut\jmeter_tests\DishBudget_Firebase_Test.jmx" -l "C:\Users\Emersonx234\OneDrive\Desktop\primera_flut\jmeter_tests\resultados.jtl" -e -o "C:\Users\Emersonx234\OneDrive\Desktop\primera_flut\jmeter_tests\reporte_html"
