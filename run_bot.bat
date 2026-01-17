@echo off
chcp 65001 >nul
title FORTIS BOT

echo ============================================
echo           FORTIS BOT v2.0
echo ============================================
echo.

REM Activar entorno virtual
if exist "venv\Scripts\activate.bat" (
    call venv\Scripts\activate.bat
) else (
    echo [ERROR] No se encontro el entorno virtual.
    echo Ejecuta primero: setup_windows.bat
    pause
    exit /b 1
)

echo Selecciona una opcion:
echo.
echo [1] Escanear BTCUSDT (1h) - Modo rapido
echo [2] Escanear BTCUSDT (4h)
echo [3] Escanear ETHUSDT (1h)
echo [4] Escanear SOLUSDT (1h)
echo [5] Ejecutar backtest BTCUSDT
echo [6] Ejecutar todos los tests
echo [7] Modo personalizado
echo [0] Salir
echo.

set /p opcion="Tu opcion: "

if "%opcion%"=="1" (
    echo.
    echo Escaneando BTCUSDT en 1h...
    python main.py --mode scan --symbol BTCUSDT --timeframe 1h
    goto end
)

if "%opcion%"=="2" (
    echo.
    echo Escaneando BTCUSDT en 4h...
    python main.py --mode scan --symbol BTCUSDT --timeframe 4h
    goto end
)

if "%opcion%"=="3" (
    echo.
    echo Escaneando ETHUSDT en 1h...
    python main.py --mode scan --symbol ETHUSDT --timeframe 1h
    goto end
)

if "%opcion%"=="4" (
    echo.
    echo Escaneando SOLUSDT en 1h...
    python main.py --mode scan --symbol SOLUSDT --timeframe 1h
    goto end
)

if "%opcion%"=="5" (
    echo.
    echo Ejecutando backtest de BTCUSDT...
    python main.py --mode backtest --symbol BTCUSDT --timeframe 1h
    goto end
)

if "%opcion%"=="6" (
    echo.
    echo Ejecutando tests...
    python -m pytest tests/ -v
    goto end
)

if "%opcion%"=="7" (
    echo.
    set /p symbol="Simbolo (ej: BTCUSDT): "
    set /p tf="Timeframe (1h, 4h, 1d): "
    set /p mode="Modo (scan, backtest, live): "
    echo.
    echo Ejecutando: python main.py --mode %mode% --symbol %symbol% --timeframe %tf%
    python main.py --mode %mode% --symbol %symbol% --timeframe %tf%
    goto end
)

if "%opcion%"=="0" (
    exit /b 0
)

echo Opcion no valida

:end
echo.
echo ============================================
pause
