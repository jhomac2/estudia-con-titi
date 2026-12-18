@echo off
cd /d "%~dp0"
python generador_titi_gui.py
if errorlevel 1 (
  echo.
  echo Ocurrio un error al abrir el generador. Verifica que Python 3 este instalado.
  pause
)
