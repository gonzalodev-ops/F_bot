============================================
   FORTIS BOT - Guia de Instalacion Windows
============================================

REQUISITOS:
-----------
- Windows 10/11
- Python 3.11 o superior (https://www.python.org/downloads/)
  IMPORTANTE: Al instalar Python, marca "Add Python to PATH"

PASOS:
------
1. Descarga el repositorio:
   - Ve a: https://github.com/gonzalodev-ops/F_bot
   - Click en "Code" (boton verde) > "Download ZIP"
   - Extrae el ZIP en una carpeta (ej: C:\FortisBot)

2. Instalar (solo la primera vez):
   - Haz doble clic en: setup_windows.bat
   - Espera a que termine (puede tardar 2-3 minutos)
   - Veras los resultados de los tests al final

3. Ejecutar el bot:
   - Haz doble clic en: run_bot.bat
   - Selecciona una opcion del menu

ARCHIVOS IMPORTANTES:
---------------------
- setup_windows.bat  --> Instala todo automaticamente
- run_bot.bat        --> Ejecuta el bot con menu interactivo
- requirements.txt   --> Lista de dependencias Python

MODOS DE USO:
-------------
- scan     --> Escanea el mercado buscando senales
- backtest --> Prueba la estrategia con datos historicos
- live     --> Modo en vivo (requiere configuracion adicional)

NOTAS:
------
- El bot funciona SIN API keys para datos publicos de Binance
- Los datos se descargan automaticamente
- Para Telegram/Supabase, configura el archivo .env

PROBLEMAS COMUNES:
------------------
P: "Python no esta instalado"
R: Descarga Python desde python.org y reinstala marcando "Add to PATH"

P: "No se puede ejecutar scripts"
R: Abre PowerShell como admin y ejecuta:
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

P: Error de conexion
R: Verifica tu conexion a internet. Binance debe ser accesible.

============================================
