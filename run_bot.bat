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

REM Verificar si existe .env
if not exist ".env" (
    echo [AVISO] No se encontro archivo .env
    echo Para usar Telegram, copia .env.example a .env y configura tus datos.
    echo.
)

echo Selecciona una opcion:
echo.
echo === MODO LIVE (con Telegram) ===
echo [1] LIVE - BTCUSDT (4h, 1h) - Alertas Telegram
echo [2] LIVE - Multi-moneda (BTC, ETH, SOL)
echo.
echo === ESCANEO (sin Telegram) ===
echo [3] Escanear BTCUSDT (1h)
echo [4] Escanear BTCUSDT (4h)
echo [5] Escanear todas las monedas
echo.
echo === BACKTEST ===
echo [6] Backtest BTCUSDT (1 año)
echo [7] Backtest ETHUSDT (1 año)
echo.
echo === OTROS ===
echo [8] Ejecutar tests
echo [9] Configurar Telegram
echo [0] Salir
echo.

set /p opcion="Tu opcion: "

if "%opcion%"=="1" (
    echo.
    echo Iniciando modo LIVE con alertas Telegram...
    echo Presiona Ctrl+C para detener
    echo.
    python main.py --mode live --symbol BTCUSDT --timeframes 4h,1h
    goto end
)

if "%opcion%"=="2" (
    echo.
    echo Iniciando modo LIVE multi-moneda...
    echo Presiona Ctrl+C para detener
    echo.
    python main.py --mode live --symbols BTCUSDT,ETHUSDT,SOLUSDT --timeframes 4h,1h
    goto end
)

if "%opcion%"=="3" (
    echo.
    echo Escaneando BTCUSDT en 1h...
    python main.py --mode scan --symbol BTCUSDT --timeframe 1h
    goto end
)

if "%opcion%"=="4" (
    echo.
    echo Escaneando BTCUSDT en 4h...
    python main.py --mode scan --symbol BTCUSDT --timeframe 4h
    goto end
)

if "%opcion%"=="5" (
    echo.
    echo Escaneando todas las monedas...
    python main.py --mode scan --symbols BTCUSDT,ETHUSDT,SOLUSDT,SUIUSDT --timeframes 4h,1h
    goto end
)

if "%opcion%"=="6" (
    echo.
    echo Ejecutando backtest BTCUSDT...
    python main.py --mode backtest --symbol BTCUSDT --timeframe 4h --days 365
    goto end
)

if "%opcion%"=="7" (
    echo.
    echo Ejecutando backtest ETHUSDT...
    python main.py --mode backtest --symbol ETHUSDT --timeframe 4h --days 365
    goto end
)

if "%opcion%"=="8" (
    echo.
    echo Ejecutando tests...
    python -m pytest tests/ -v
    goto end
)

if "%opcion%"=="9" (
    echo.
    echo ============================================
    echo    CONFIGURAR TELEGRAM
    echo ============================================
    echo.
    if not exist ".env" (
        copy .env.example .env
        echo Archivo .env creado desde .env.example
    )
    echo.
    echo Abre el archivo .env con un editor de texto y configura:
    echo.
    echo 1. TELEGRAM_BOT_TOKEN - Obtenlo de @BotFather en Telegram
    echo 2. TELEGRAM_CHAT_ID   - Obtenlo de @userinfobot en Telegram
    echo 3. TELEGRAM_ENABLED   - Cambia a "true"
    echo.
    echo Presiona cualquier tecla para abrir .env...
    pause >nul
    notepad .env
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
