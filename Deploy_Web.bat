@echo off
color 0B
echo ========================================================
echo    DESPLIEGUE DEL SITIO WEB A LOS NODOS DEL CLUSTER
echo ========================================================
echo.
echo Transfiriendo archivos al NODO MAESTRO (192.168.1.10)...
scp index.html ana@192.168.1.10:/var/www/html/index.html
scp capturaenunciadoproyecto.png ana@192.168.1.10:/var/www/html/capturaenunciadoproyecto.png 2>nul
scp logouth.png ana@192.168.1.10:/var/www/html/logouth.png 2>nul

echo.
echo Transfiriendo archivos al NODO RESPALDO (192.168.1.11)...
scp index.html ana@192.168.1.11:/var/www/html/index.html
scp capturaenunciadoproyecto.png ana@192.168.1.11:/var/www/html/capturaenunciadoproyecto.png 2>nul
scp logouth.png ana@192.168.1.11:/var/www/html/logouth.png 2>nul

echo.
echo ========================================================
echo    Despliegue finalizado correctamente.
echo ========================================================
pause
