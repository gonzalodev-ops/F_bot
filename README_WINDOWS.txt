============================================
   FORTIS BOT - Guia de Instalacion Windows
============================================

REQUISITOS:
-----------
- Windows 10/11
- Python 3.11 o superior (https://www.python.org/downloads/)
  IMPORTANTE: Al instalar Python, marca "Add Python to PATH"
- Cuenta de Telegram (para recibir alertas)

============================================
   INSTALACION RAPIDA
============================================

1. Descarga el repositorio:
   - Ve a: https://github.com/gonzalodev-ops/F_bot
   - Click en "Code" (boton verde) > "Download ZIP"
   - Extrae el ZIP en una carpeta (ej: C:\FortisBot)

2. Instalar (solo la primera vez):
   - Haz doble clic en: setup_windows.bat
   - Espera a que termine (2-3 minutos)

3. Configurar Telegram (ver instrucciones abajo)

4. Ejecutar el bot:
   - Haz doble clic en: run_bot.bat
   - Selecciona opcion [1] para modo LIVE con alertas

============================================
   CONFIGURAR TELEGRAM (5 minutos)
============================================

PASO 1: Crear tu bot en Telegram
--------------------------------
1. Abre Telegram y busca @BotFather
2. Escribe: /newbot
3. Ponle un nombre (ej: "Mi Fortis Bot")
4. Ponle un username (ej: "mi_fortis_bot")
5. BotFather te dara un TOKEN, copialo
   Ejemplo: 1234567890:ABCdefGHIjklMNOpqrsTUVwxyz

PASO 2: Obtener tu Chat ID
--------------------------
1. Busca @userinfobot en Telegram
2. Escribe: /start
3. Te mostrara tu ID, copialo
   Ejemplo: 123456789

PASO 3: Configurar el bot
-------------------------
1. Ejecuta run_bot.bat
2. Selecciona opcion [9] Configurar Telegram
3. Se abrira el archivo .env en Notepad
4. Modifica estas lineas:

   TELEGRAM_BOT_TOKEN=1234567890:ABCdefGHIjklMNOpqrsTUVwxyz
   TELEGRAM_CHAT_ID=123456789
   TELEGRAM_ENABLED=true

5. Guarda el archivo (Ctrl+S) y cierra Notepad

PASO 4: Probar
--------------
1. Ejecuta run_bot.bat
2. Selecciona opcion [1] LIVE
3. Deberias recibir un mensaje en Telegram cuando haya senales

============================================
   MODOS DE USO
============================================

LIVE (opcion 1 y 2):
- Monitorea el mercado en tiempo real
- Envia alertas a Telegram cuando detecta senales
- Se ejecuta continuamente hasta que lo detengas (Ctrl+C)

SCAN (opciones 3, 4, 5):
- Escanea una vez y muestra resultados en consola
- No envia alertas a Telegram
- Util para probar rapidamente

BACKTEST (opciones 6, 7):
- Prueba la estrategia con datos historicos
- Muestra estadisticas de rendimiento
- No requiere Telegram

============================================
   MONEDAS SOPORTADAS
============================================

- BTCUSDT (Bitcoin)
- ETHUSDT (Ethereum)
- SOLUSDT (Solana)
- SUIUSDT (Sui)
- ZECUSDT (Zcash)

============================================
   ALERTAS QUE RECIBIRAS
============================================

Cuando el bot detecte una senal, recibiras en Telegram:

  NEW SIGNAL
  Symbol: BTCUSDT
  Direction: LONG
  Timeframe: 4h

  Zone: 95,432.50
  Trigger: ENGULFING

  Entry: 95,500.00
  Stop Loss: 94,200.00
  Take Profit: 97,100.00

  R:R: 1:1.2
  Convergence: 85%

============================================
   PROBLEMAS COMUNES
============================================

P: "Python no esta instalado"
R: Descarga Python desde python.org y reinstala marcando "Add to PATH"

P: "No se puede ejecutar scripts"
R: Abre PowerShell como admin y ejecuta:
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

P: Error de conexion a Binance
R: Verifica tu conexion a internet. Binance debe ser accesible.

P: No recibo mensajes en Telegram
R: Verifica que:
   - El TELEGRAM_BOT_TOKEN es correcto
   - El TELEGRAM_CHAT_ID es correcto
   - TELEGRAM_ENABLED=true
   - Iniciaste una conversacion con tu bot (escribe /start)

P: "No module named telegram"
R: Ejecuta setup_windows.bat de nuevo para instalar dependencias

============================================
   ARCHIVOS IMPORTANTES
============================================

- setup_windows.bat  --> Instala todo automaticamente
- run_bot.bat        --> Menu interactivo para ejecutar el bot
- .env.example       --> Plantilla de configuracion
- .env               --> TU configuracion (no compartir!)
- requirements.txt   --> Lista de dependencias Python

============================================
   SOPORTE
============================================

Lee FORTIS_BOT_SPEC_v2.md para entender la estrategia completa.

============================================
