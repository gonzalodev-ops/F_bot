@echo off
chcp 65001 >nul
title FORTIS BOT - Setup

echo ============================================
echo    FORTIS BOT - Instalacion Automatica
echo ============================================
echo.

REM Verificar si Python esta instalado
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python no esta instalado.
    echo.
    echo Por favor descarga Python desde:
    echo https://www.python.org/downloads/
    echo.
    echo IMPORTANTE: Marca la opcion "Add Python to PATH" durante la instalacion.
    echo.
    pause
    exit /b 1
)

echo [OK] Python encontrado
python --version
echo.

REM Crear entorno virtual si no existe
if not exist "venv" (
    echo [1/4] Creando entorno virtual...
    python -m venv venv
    echo [OK] Entorno virtual creado
) else (
    echo [1/4] Entorno virtual ya existe
)
echo.

REM Activar entorno virtual
echo [2/4] Activando entorno virtual...
call venv\Scripts\activate.bat
echo [OK] Entorno activado
echo.

REM Instalar dependencias
echo [3/4] Instalando dependencias (esto puede tardar unos minutos)...
pip install -r requirements.txt --quiet
if errorlevel 1 (
    echo [ERROR] Fallo la instalacion de dependencias
    pause
    exit /b 1
)
echo [OK] Dependencias instaladas
echo.

REM Ejecutar tests
echo [4/4] Ejecutando tests...
python -m pytest tests/ -v --tb=short
echo.

echo ============================================
echo    INSTALACION COMPLETADA
echo ============================================
echo.
echo Para usar el bot, ejecuta: run_bot.bat
echo.
pause
