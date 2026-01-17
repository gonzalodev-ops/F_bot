# 🛠️ FORTIS BOT - Guía de Implementación v2.0

## Manual Técnico para Claude Code

**Versión:** 2.0  
**Fecha:** 2026-01-16  
**Propósito:** Guía paso a paso para implementar TODAS las funcionalidades del bot Fortis

---

# ÍNDICE

1. [Arquitectura del Proyecto](#parte-1-arquitectura)
2. [Fase 1: Infraestructura Base](#parte-2-fase-1)
3. [Fase 2: Motor de Estructuras](#parte-3-fase-2)
4. [Fase 3: Etapa 1 - Líneas de Tendencia](#parte-4-fase-3)
5. [Fase 4: Etapa 2 - Patrones Chartistas](#parte-5-fase-4)
6. [Fase 5: Sistema de Gatillos](#parte-6-fase-5)
7. [Fase 6: Multiframe y Convergencias](#parte-7-fase-6)
8. [Fase 7: Filtros Avanzados (Elliott y Divergencias)](#parte-8-fase-7)
9. [Fase 8: Backtesting Engine](#parte-9-fase-8)
10. [Fase 9: Alertas Telegram](#parte-10-fase-9)
11. [Fase 10: Integración y Deploy](#parte-11-fase-10)
12. [Testing y Validación](#parte-12-testing)

---

# PARTE 1: ARQUITECTURA DEL PROYECTO {#parte-1-arquitectura}

## 1.1 Estructura de Directorios

```
fortis_bot/
├── main.py                     # Punto de entrada
├── config.py                   # Configuración global
├── requirements.txt            # Dependencias
├── .env                        # Variables de entorno (no commitear)
│
├── data/                       # Capa de datos
│   ├── __init__.py
│   ├── binance_client.py       # Cliente API Binance
│   ├── data_fetcher.py         # Descarga de datos históricos
│   ├── cache_manager.py        # Gestión de caché SQLite
│   └── models.py               # Modelos de datos (Candle, etc.)
│
├── core/                       # Motor principal
│   ├── __init__.py
│   ├── structures/             # Detección de estructuras
│   │   ├── __init__.py
│   │   ├── range_detector.py   # Rangos y ruido
│   │   ├── movement_detector.py # Movimientos
│   │   ├── box_detector.py     # Cajas
│   │   ├── impulse_detector.py # Impulsos
│   │   ├── checkpoint_manager.py # Checkpoints
│   │   └── swing_detector.py   # Swing points
│   │
│   ├── stage1/                 # Etapa 1
│   │   ├── __init__.py
│   │   ├── pivot_detector.py   # Detección de pivotes
│   │   ├── horizontal_lines.py # Líneas horizontales
│   │   ├── inclined_lines.py   # Líneas inclinadas
│   │   ├── line_manager.py     # Gestión 1-2-3-4
│   │   └── reaction_analyzer.py # Reacciones y strikes
│   │
│   ├── stage2/                 # Etapa 2
│   │   ├── __init__.py
│   │   ├── double_patterns.py  # Doble techo/suelo
│   │   ├── head_shoulders.py   # HCH
│   │   ├── triangles.py        # Triángulos
│   │   ├── channels.py         # Canales
│   │   ├── flags.py            # Banderas y banderines
│   │   └── pattern_manager.py  # Gestión de patrones
│   │
│   ├── triggers/               # Gatillos
│   │   ├── __init__.py
│   │   ├── engulfing.py        # Envolvente
│   │   ├── tweezer.py          # Pinzas
│   │   ├── star_patterns.py    # Morning/Evening Star
│   │   ├── fakeout.py          # Fake outs
│   │   ├── pullback.py         # Pullbacks
│   │   ├── fifty_percent_rule.py # Regla del 50%
│   │   └── trigger_validator.py # Validador general
│   │
│   ├── filters/                # Filtros avanzados
│   │   ├── __init__.py
│   │   ├── divergence.py       # Divergencias RSI/MACD
│   │   ├── elliott.py          # Ondas de Elliott
│   │   ├── convergence.py      # Detector de convergencias
│   │   └── context_manager.py  # Contexto dinámico
│   │
│   ├── multiframe/             # Análisis multiframe
│   │   ├── __init__.py
│   │   ├── timeframe_rules.py  # Reglas de TF
│   │   └── multiframe_analyzer.py
│   │
│   ├── risk/                   # Gestión de riesgo
│   │   ├── __init__.py
│   │   ├── stop_loss.py        # Cálculo de SL
│   │   ├── take_profit.py      # Cálculo de TP
│   │   └── position_sizer.py   # Tamaño de posición
│   │
│   └── engine.py               # Motor principal (integración)
│
├── backtest/                   # Backtesting
│   ├── __init__.py
│   ├── backtest_engine.py      # Motor de backtesting
│   ├── trade.py                # Modelo de trade
│   ├── portfolio.py            # Gestión de portfolio
│   └── metrics.py              # Métricas de rendimiento
│
├── alerts/                     # Sistema de alertas
│   ├── __init__.py
│   ├── telegram_bot.py         # Bot de Telegram
│   ├── signal_formatter.py     # Formateo de señales
│   └── alert_manager.py        # Gestión de alertas
│
├── utils/                      # Utilidades
│   ├── __init__.py
│   ├── logger.py               # Sistema de logging
│   ├── validators.py           # Validadores
│   └── helpers.py              # Funciones auxiliares
│
├── tests/                      # Tests
│   ├── __init__.py
│   ├── test_structures.py
│   ├── test_stage1.py
│   ├── test_stage2.py
│   ├── test_triggers.py
│   └── test_backtest.py
│
└── scripts/                    # Scripts útiles
    ├── download_data.py        # Descarga inicial
    ├── run_backtest.py         # Ejecutar backtest
    └── validate_rules.py       # Validar reglas
```

## 1.2 Dependencias (requirements.txt)

```txt
# Core
python-binance==1.0.19
pandas==2.1.4
numpy==1.26.2
sqlalchemy==2.0.23

# Technical Analysis
ta-lib==0.4.28  # Requiere instalación de TA-Lib C library
pandas-ta==0.3.14b  # Alternativa sin dependencias C

# Async
aiohttp==3.9.1
asyncio==3.4.3

# Telegram
python-telegram-bot==20.7

# Utilities
python-dotenv==1.0.0
loguru==0.7.2
pydantic==2.5.2

# Testing
pytest==7.4.3
pytest-asyncio==0.23.2

# Optional: Visualization
matplotlib==3.8.2
plotly==5.18.0
```

## 1.3 Configuración Base (config.py)

```python
"""
Configuración global del bot Fortis.
Todos los parámetros ajustables están aquí.
"""
from dataclasses import dataclass
from typing import List, Dict
import os
from dotenv import load_dotenv

load_dotenv()

@dataclass
class BinanceConfig:
    api_key: str = os.getenv('BINANCE_API_KEY', '')
    api_secret: str = os.getenv('BINANCE_API_SECRET', '')
    testnet: bool = True

@dataclass
class TelegramConfig:
    bot_token: str = os.getenv('TELEGRAM_BOT_TOKEN', '')
    chat_id: str = os.getenv('TELEGRAM_CHAT_ID', '')
    enabled: bool = True

@dataclass
class TradingConfig:
    # Símbolos a monitorear
    symbols: List[str] = None
    
    # Timeframes
    timeframes: List[str] = None
    
    # Años de histórico
    years_history: int = 5
    
    def __post_init__(self):
        if self.symbols is None:
            self.symbols = ['BTCUSDT', 'SOLUSDT', 'ETHUSDT', 'SUIUSDT', 'ZECUSDT']
        if self.timeframes is None:
            self.timeframes = ['1M', '1w', '1d', '4h', '1h', '15m']

@dataclass
class StructureConfig:
    """Configuración para detección de estructuras."""
    # Tolerancias
    zone_tolerance: float = 0.005        # 0.5% zona de influencia
    swing_lookback: int = 5              # Velas para detectar swings
    range_similarity: float = 0.003      # 0.3% para tweezers
    
    # Ruido
    noise_threshold: float = 0.001       # 0.1% movimiento mínimo significativo

@dataclass
class Stage1Config:
    """Configuración para Etapa 1."""
    # Regla 1-2-3-4
    pivots_to_confirm: int = 2           # Pivotes para confirmar línea
    strikes_unconfirmed: int = 3         # Strikes para eliminar no confirmada
    strikes_confirmed: int = 4           # Strikes para eliminar confirmada
    
    # Líneas inclinadas
    min_slope: float = 0.0001            # Pendiente mínima
    max_slope: float = 0.1               # Pendiente máxima

@dataclass
class Stage2Config:
    """Configuración para Etapa 2."""
    # Tolerancias de patrones
    double_pattern_tolerance: float = 0.02    # 2% para doble techo/suelo
    hch_shoulder_tolerance: float = 0.03      # 3% para hombros iguales
    
    # Validación
    require_pullback: bool = True             # Siempre operar con pullback

@dataclass
class TriggerConfig:
    """Configuración para gatillos."""
    # Regla del 50%
    min_favorable_percent: float = 0.50       # 50% mínimo
    
    # Engulfing
    engulfing_min_body_ratio: float = 0.6     # 60% del rango debe ser cuerpo
    
    # Star patterns
    star_small_body_ratio: float = 0.3        # 30% máximo para estrella
    
    # Pullback
    pullback_tolerance: float = 0.005         # 0.5% zona de pullback

@dataclass
class FilterConfig:
    """Configuración para filtros avanzados."""
    # Divergencias
    use_divergence_filter: bool = True
    rsi_period: int = 14
    divergence_lookback: int = 50
    
    # Elliott
    use_elliott_filter: bool = False          # Desactivado por defecto (avanzado)
    
    # Convergencias
    use_convergence_filter: bool = True
    convergence_tolerance: float = 0.01       # 1%
    min_convergence_zones: int = 2
    
    # Contexto
    strictness_decay_candles: int = 20

@dataclass
class RiskConfig:
    """Configuración de gestión de riesgo."""
    # Ratios
    min_ratio: float = 1.0                    # Ratio mínimo
    default_ratio_tp1: float = 1.0            # TP1 a 1:1
    default_ratio_tp2: float = 1.5            # TP2 a 1.5:1
    default_ratio_tp3: float = 2.0            # TP3 a 2:1
    
    # Stop Loss
    stop_buffer_percent: float = 0.001        # 0.1% buffer
    
    # Position Sizing
    risk_per_trade_percent: float = 1.0       # 1% de capital por trade
    max_concurrent_trades: int = 5

@dataclass
class TimeframeRules:
    """Reglas de timeframe para gatillar."""
    valid_trigger_tfs: Dict[str, List[str]] = None
    
    def __post_init__(self):
        if self.valid_trigger_tfs is None:
            self.valid_trigger_tfs = {
                '1M': ['1M', '1w'],
                '1w': ['1w', '1d'],
                '1d': ['1d', '4h'],
                '4h': ['4h', '1h'],
                '1h': ['1h', '15m'],
                '15m': ['15m', '5m'],
                '5m': ['5m', '1m'],
            }
    
    def can_trigger(self, line_tf: str, current_tf: str) -> bool:
        """Verifica si se puede gatillar una línea en el TF actual."""
        valid = self.valid_trigger_tfs.get(line_tf, [])
        return current_tf in valid

@dataclass
class TimeframeColors:
    """Colores por timeframe (para visualización)."""
    colors: Dict[str, str] = None
    
    def __post_init__(self):
        if self.colors is None:
            self.colors = {
                '1M': '#4A0080',  # Morado oscuro
                '1w': '#800080',  # Morado
                '1d': '#40E0D0',  # Turquesa
                '4h': '#FFFFFF',  # Blanco
                '1h': '#0000FF',  # Azul
                '15m': '#FFA500', # Naranja
                '5m': '#00FF00',  # Verde
            }

# Configuración global
class Config:
    binance = BinanceConfig()
    telegram = TelegramConfig()
    trading = TradingConfig()
    structure = StructureConfig()
    stage1 = Stage1Config()
    stage2 = Stage2Config()
    trigger = TriggerConfig()
    filter = FilterConfig()
    risk = RiskConfig()
    timeframe_rules = TimeframeRules()
    timeframe_colors = TimeframeColors()
    
    # Database
    db_path: str = 'data/fortis_cache.db'
    
    # Logging
    log_level: str = 'INFO'
    log_file: str = 'logs/fortis_bot.log'

config = Config()
```

---

# PARTE 2: FASE 1 - INFRAESTRUCTURA BASE {#parte-2-fase-1}

## 2.1 Modelos de Datos (data/models.py)

```python
"""
Modelos de datos fundamentales.
"""
from dataclasses import dataclass, field
from datetime import datetime
from typing import Optional, List
from enum import Enum

class Direction(Enum):
    BULLISH = "BULLISH"
    BEARISH = "BEARISH"
    NEUTRAL = "NEUTRAL"

class LineType(Enum):
    SUPPORT = "SUPPORT"
    RESISTANCE = "RESISTANCE"

class TriggerType(Enum):
    ENGULFING = "ENGULFING"
    TWEEZER = "TWEEZER"
    MORNING_STAR = "MORNING_STAR"
    EVENING_STAR = "EVENING_STAR"
    FAKE_OUT = "FAKE_OUT"
    PULLBACK_PERFECT = "PULLBACK_PERFECT"
    PULLBACK_LONG = "PULLBACK_LONG"
    PULLBACK_SHORT = "PULLBACK_SHORT"

class SignalType(Enum):
    REVERSAL = "REVERSAL"
    CONTINUATION = "CONTINUATION"

@dataclass
class Candle:
    """Vela OHLCV con propiedades calculadas."""
    timestamp: datetime
    open: float
    high: float
    low: float
    close: float
    volume: float
    idx: int = 0  # Índice en el array
    
    @property
    def range_size(self) -> float:
        """El RANGO es el dato más importante para estructuras."""
        return self.high - self.low
    
    @property
    def body_size(self) -> float:
        return abs(self.close - self.open)
    
    @property
    def body_high(self) -> float:
        return max(self.open, self.close)
    
    @property
    def body_low(self) -> float:
        return min(self.open, self.close)
    
    @property
    def upper_wick(self) -> float:
        return self.high - self.body_high
    
    @property
    def lower_wick(self) -> float:
        return self.body_low - self.low
    
    @property
    def is_bullish(self) -> bool:
        return self.close > self.open
    
    @property
    def is_bearish(self) -> bool:
        return self.close < self.open
    
    @property
    def is_doji(self) -> bool:
        if self.range_size == 0:
            return True
        return self.body_size / self.range_size < 0.1
    
    @property
    def direction(self) -> Direction:
        if self.is_bullish:
            return Direction.BULLISH
        elif self.is_bearish:
            return Direction.BEARISH
        return Direction.NEUTRAL

@dataclass
class SwingPoint:
    """Punto de swing (máximo o mínimo local)."""
    idx: int
    price: float
    swing_type: str  # 'HIGH' o 'LOW'
    timestamp: datetime = None
    confirmed: bool = False

@dataclass
class Movement:
    """Movimiento: sucesión de rangos en misma dirección."""
    start_idx: int
    end_idx: int = None
    start_price: float = 0
    end_price: float = 0
    direction: Direction = Direction.NEUTRAL
    candles: List[Candle] = field(default_factory=list)
    
    @property
    def size(self) -> float:
        return abs(self.end_price - self.start_price)
    
    @property
    def is_complete(self) -> bool:
        return self.end_idx is not None

@dataclass  
class Box:
    """Caja: rango del último movimiento."""
    high: float
    low: float
    direction: Direction
    start_idx: int
    end_idx: int = None
    is_fixed: bool = False
    
    @property
    def size(self) -> float:
        return self.high - self.low
    
    @property
    def mid(self) -> float:
        return (self.high + self.low) / 2
    
    def contains_price(self, price: float) -> bool:
        """Todo dentro de la caja es RUIDO."""
        return self.low <= price <= self.high

@dataclass
class Impulse:
    """Impulso: 2+ movimientos con estructura zig-zag."""
    direction: Direction
    start_idx: int
    end_idx: int = None
    movements: List[Movement] = field(default_factory=list)
    swings: List[SwingPoint] = field(default_factory=list)
    confirmed: bool = False
    
    @property
    def last_high(self) -> float:
        highs = [s.price for s in self.swings if s.swing_type == 'HIGH']
        return max(highs) if highs else 0
    
    @property
    def last_low(self) -> float:
        lows = [s.price for s in self.swings if s.swing_type == 'LOW']
        return min(lows) if lows else float('inf')

@dataclass
class Checkpoint:
    """Checkpoint: extremo del último impulso."""
    price: float
    idx: int
    direction: Direction
    created_at: datetime = None

@dataclass
class Pivot:
    """Pivote: punto donde termina un impulso e inicia otro."""
    idx: int
    price: float
    pivot_type: str  # 'HIGH' o 'LOW'
    timeframe: str = ""
    created_at: datetime = None

@dataclass
class TrendLine:
    """Línea de tendencia (Etapa 1)."""
    # Identificación
    id: str = ""
    timeframe: str = ""
    creation_idx: int = 0
    
    # Geometría
    price: float = 0              # Para horizontales
    slope: float = 0              # Para inclinadas
    intercept: float = 0          # Para inclinadas
    
    # Tipo
    line_type: LineType = LineType.SUPPORT
    is_horizontal: bool = True
    pivot_type: str = ""          # 'HIGH' o 'LOW' para inclinadas
    
    # Estado (Regla 1-2-3-4)
    touches: int = 1              # Pivotes/toques
    strikes: int = 0              # Veces atravesada
    active: bool = True
    
    @property
    def confirmed(self) -> bool:
        return self.touches >= 2
    
    @property
    def strikes_to_eliminate(self) -> int:
        return 4 if self.confirmed else 3
    
    def should_eliminate(self) -> bool:
        return self.strikes >= self.strikes_to_eliminate
    
    def get_price_at_index(self, idx: int) -> float:
        """Calcula precio en un índice (para inclinadas)."""
        if self.is_horizontal:
            return self.price
        return self.slope * idx + self.intercept
    
    def add_touch(self):
        """Nuevo toque/pivote - resetea strikes."""
        self.touches += 1
        self.strikes = 0
    
    def add_strike(self):
        """Atravesó la línea sin reacción."""
        self.strikes += 1
        if self.should_eliminate():
            self.active = False

@dataclass
class Stage2Pattern:
    """Patrón de Etapa 2 (chartista)."""
    pattern_type: str  # 'DOUBLE_TOP', 'HEAD_SHOULDERS', etc.
    direction: Direction
    neckline: float
    target: float
    creation_idx: int
    valid: bool = True
    completed: bool = False
    
    # Puntos del patrón
    points: List[SwingPoint] = field(default_factory=list)

@dataclass
class Trigger:
    """Gatillo detectado."""
    trigger_type: TriggerType
    signal_type: SignalType
    direction: Direction
    candles: List[Candle] = field(default_factory=list)
    quality: str = "STANDARD"  # 'IDEAL', 'STANDARD', 'MINIMUM'
    score: float = 0.5
    
    # Regla del 50%
    fifty_percent_valid: bool = False
    fifty_percent_value: float = 0

@dataclass
class Signal:
    """Señal de trading completa."""
    # Identificación
    id: str = ""
    symbol: str = ""
    timeframe: str = ""
    timestamp: datetime = None
    
    # Dirección
    direction: Direction = Direction.NEUTRAL
    signal_type: SignalType = SignalType.REVERSAL
    
    # Zona de trabajo
    zone: TrendLine = None
    zone_type: str = ""
    
    # Gatillo
    trigger: Trigger = None
    
    # Niveles
    entry_price: float = 0
    stop_loss: float = 0
    tp1: float = 0
    tp2: float = 0
    tp3: float = 0
    tp_zone: float = 0
    
    # Métricas
    risk_percent: float = 0
    ratio: float = 0
    
    # Contexto
    higher_tf_trend: Direction = Direction.NEUTRAL
    boxes_state: str = ""
    convergence_count: int = 0
    divergence: str = None
    elliott_position: str = None
    
    # Filtros
    filters_passed: List[str] = field(default_factory=list)
    filters_failed: List[str] = field(default_factory=list)
    
    # Validación
    is_valid: bool = False
    rejection_reason: str = None
```

## 2.2 Cliente de Binance (data/binance_client.py)

```python
"""
Cliente para API de Binance.
"""
import asyncio
from datetime import datetime, timedelta
from typing import List, Optional
import pandas as pd
from binance.client import Client
from binance.exceptions import BinanceAPIException
from loguru import logger

from data.models import Candle
from config import config

class BinanceClient:
    """Cliente para interactuar con Binance API."""
    
    TIMEFRAME_MAP = {
        '1M': Client.KLINE_INTERVAL_1MONTH,
        '1w': Client.KLINE_INTERVAL_1WEEK,
        '1d': Client.KLINE_INTERVAL_1DAY,
        '4h': Client.KLINE_INTERVAL_4HOUR,
        '1h': Client.KLINE_INTERVAL_1HOUR,
        '15m': Client.KLINE_INTERVAL_15MINUTE,
        '5m': Client.KLINE_INTERVAL_5MINUTE,
        '1m': Client.KLINE_INTERVAL_1MINUTE,
    }
    
    def __init__(self):
        self.client = Client(
            config.binance.api_key,
            config.binance.api_secret,
            testnet=config.binance.testnet
        )
        logger.info("Binance client initialized")
    
    def get_historical_klines(
        self,
        symbol: str,
        timeframe: str,
        start_date: datetime = None,
        end_date: datetime = None,
        limit: int = 1000
    ) -> List[Candle]:
        """
        Obtiene velas históricas de Binance.
        
        Args:
            symbol: Par de trading (ej: 'BTCUSDT')
            timeframe: Intervalo ('1d', '4h', etc.)
            start_date: Fecha de inicio
            end_date: Fecha de fin
            limit: Máximo de velas por request
        
        Returns:
            Lista de objetos Candle
        """
        interval = self.TIMEFRAME_MAP.get(timeframe)
        if interval is None:
            raise ValueError(f"Timeframe no soportado: {timeframe}")
        
        # Calcular fechas si no se proporcionan
        if end_date is None:
            end_date = datetime.utcnow()
        if start_date is None:
            start_date = end_date - timedelta(days=365 * config.trading.years_history)
        
        start_str = start_date.strftime('%d %b %Y')
        end_str = end_date.strftime('%d %b %Y')
        
        logger.info(f"Fetching {symbol} {timeframe} from {start_str} to {end_str}")
        
        try:
            klines = self.client.get_historical_klines(
                symbol=symbol,
                interval=interval,
                start_str=start_str,
                end_str=end_str,
                limit=limit
            )
        except BinanceAPIException as e:
            logger.error(f"Binance API error: {e}")
            raise
        
        candles = []
        for idx, k in enumerate(klines):
            candle = Candle(
                timestamp=datetime.fromtimestamp(k[0] / 1000),
                open=float(k[1]),
                high=float(k[2]),
                low=float(k[3]),
                close=float(k[4]),
                volume=float(k[5]),
                idx=idx
            )
            candles.append(candle)
        
        logger.info(f"Fetched {len(candles)} candles for {symbol} {timeframe}")
        return candles
    
    def get_current_price(self, symbol: str) -> float:
        """Obtiene el precio actual."""
        ticker = self.client.get_symbol_ticker(symbol=symbol)
        return float(ticker['price'])
    
    def get_all_symbols(self) -> List[str]:
        """Obtiene todos los símbolos disponibles."""
        info = self.client.get_exchange_info()
        return [s['symbol'] for s in info['symbols'] if s['status'] == 'TRADING']
```

## 2.3 Gestor de Caché (data/cache_manager.py)

```python
"""
Gestor de caché con SQLite para datos históricos.
"""
import sqlite3
from datetime import datetime
from typing import List, Optional
import json
from loguru import logger

from data.models import Candle
from config import config

class CacheManager:
    """Gestiona el caché de datos en SQLite."""
    
    def __init__(self, db_path: str = None):
        self.db_path = db_path or config.db_path
        self._init_db()
    
    def _init_db(self):
        """Inicializa la base de datos."""
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()
        
        # Tabla de velas
        cursor.execute('''
            CREATE TABLE IF NOT EXISTS candles (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                symbol TEXT NOT NULL,
                timeframe TEXT NOT NULL,
                timestamp INTEGER NOT NULL,
                open REAL NOT NULL,
                high REAL NOT NULL,
                low REAL NOT NULL,
                close REAL NOT NULL,
                volume REAL NOT NULL,
                UNIQUE(symbol, timeframe, timestamp)
            )
        ''')
        
        # Índices
        cursor.execute('''
            CREATE INDEX IF NOT EXISTS idx_candles_symbol_tf 
            ON candles(symbol, timeframe)
        ''')
        
        cursor.execute('''
            CREATE INDEX IF NOT EXISTS idx_candles_timestamp 
            ON candles(timestamp)
        ''')
        
        # Tabla de metadatos
        cursor.execute('''
            CREATE TABLE IF NOT EXISTS metadata (
                key TEXT PRIMARY KEY,
                value TEXT
            )
        ''')
        
        conn.commit()
        conn.close()
        logger.info(f"Database initialized at {self.db_path}")
    
    def save_candles(self, symbol: str, timeframe: str, candles: List[Candle]):
        """Guarda velas en caché."""
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()
        
        for candle in candles:
            cursor.execute('''
                INSERT OR REPLACE INTO candles 
                (symbol, timeframe, timestamp, open, high, low, close, volume)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            ''', (
                symbol,
                timeframe,
                int(candle.timestamp.timestamp()),
                candle.open,
                candle.high,
                candle.low,
                candle.close,
                candle.volume
            ))
        
        conn.commit()
        conn.close()
        logger.debug(f"Saved {len(candles)} candles for {symbol} {timeframe}")
    
    def get_candles(
        self,
        symbol: str,
        timeframe: str,
        start_date: datetime = None,
        end_date: datetime = None
    ) -> List[Candle]:
        """Obtiene velas del caché."""
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()
        
        query = '''
            SELECT timestamp, open, high, low, close, volume
            FROM candles
            WHERE symbol = ? AND timeframe = ?
        '''
        params = [symbol, timeframe]
        
        if start_date:
            query += ' AND timestamp >= ?'
            params.append(int(start_date.timestamp()))
        
        if end_date:
            query += ' AND timestamp <= ?'
            params.append(int(end_date.timestamp()))
        
        query += ' ORDER BY timestamp ASC'
        
        cursor.execute(query, params)
        rows = cursor.fetchall()
        conn.close()
        
        candles = []
        for idx, row in enumerate(rows):
            candle = Candle(
                timestamp=datetime.fromtimestamp(row[0]),
                open=row[1],
                high=row[2],
                low=row[3],
                close=row[4],
                volume=row[5],
                idx=idx
            )
            candles.append(candle)
        
        return candles
    
    def get_last_timestamp(self, symbol: str, timeframe: str) -> Optional[datetime]:
        """Obtiene el timestamp de la última vela en caché."""
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()
        
        cursor.execute('''
            SELECT MAX(timestamp) FROM candles
            WHERE symbol = ? AND timeframe = ?
        ''', (symbol, timeframe))
        
        result = cursor.fetchone()[0]
        conn.close()
        
        if result:
            return datetime.fromtimestamp(result)
        return None
    
    def clear_cache(self, symbol: str = None, timeframe: str = None):
        """Limpia el caché."""
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()
        
        if symbol and timeframe:
            cursor.execute(
                'DELETE FROM candles WHERE symbol = ? AND timeframe = ?',
                (symbol, timeframe)
            )
        elif symbol:
            cursor.execute('DELETE FROM candles WHERE symbol = ?', (symbol,))
        else:
            cursor.execute('DELETE FROM candles')
        
        conn.commit()
        conn.close()
        logger.info("Cache cleared")
```

## 2.4 Data Fetcher (data/data_fetcher.py)

```python
"""
Gestiona la obtención de datos (caché + API).
"""
from datetime import datetime, timedelta
from typing import List, Dict
from loguru import logger

from data.binance_client import BinanceClient
from data.cache_manager import CacheManager
from data.models import Candle
from config import config

class DataFetcher:
    """Obtiene datos de caché o API según necesidad."""
    
    def __init__(self):
        self.binance = BinanceClient()
        self.cache = CacheManager()
    
    def get_candles(
        self,
        symbol: str,
        timeframe: str,
        start_date: datetime = None,
        end_date: datetime = None,
        force_refresh: bool = False
    ) -> List[Candle]:
        """
        Obtiene velas, usando caché cuando es posible.
        
        Args:
            symbol: Par de trading
            timeframe: Intervalo
            start_date: Fecha inicio
            end_date: Fecha fin
            force_refresh: Forzar descarga desde API
        
        Returns:
            Lista de Candles
        """
        if end_date is None:
            end_date = datetime.utcnow()
        if start_date is None:
            start_date = end_date - timedelta(days=365 * config.trading.years_history)
        
        if force_refresh:
            # Descargar todo desde API
            candles = self._fetch_from_api(symbol, timeframe, start_date, end_date)
            self.cache.save_candles(symbol, timeframe, candles)
            return candles
        
        # Verificar caché
        cached = self.cache.get_candles(symbol, timeframe, start_date, end_date)
        last_cached = self.cache.get_last_timestamp(symbol, timeframe)
        
        if cached and last_cached:
            # Verificar si necesita actualización
            time_diff = datetime.utcnow() - last_cached
            
            # Determinar intervalo de actualización según timeframe
            update_intervals = {
                '1M': timedelta(days=1),
                '1w': timedelta(hours=4),
                '1d': timedelta(hours=1),
                '4h': timedelta(minutes=30),
                '1h': timedelta(minutes=10),
                '15m': timedelta(minutes=5),
                '5m': timedelta(minutes=2),
            }
            
            min_interval = update_intervals.get(timeframe, timedelta(hours=1))
            
            if time_diff > min_interval:
                # Actualizar solo las velas nuevas
                new_candles = self._fetch_from_api(
                    symbol, timeframe, 
                    last_cached, 
                    end_date
                )
                if new_candles:
                    self.cache.save_candles(symbol, timeframe, new_candles)
                    # Recargar todo
                    cached = self.cache.get_candles(symbol, timeframe, start_date, end_date)
            
            return cached
        
        # No hay caché, descargar todo
        candles = self._fetch_from_api(symbol, timeframe, start_date, end_date)
        self.cache.save_candles(symbol, timeframe, candles)
        return candles
    
    def _fetch_from_api(
        self,
        symbol: str,
        timeframe: str,
        start_date: datetime,
        end_date: datetime
    ) -> List[Candle]:
        """Descarga datos desde API de Binance."""
        return self.binance.get_historical_klines(
            symbol=symbol,
            timeframe=timeframe,
            start_date=start_date,
            end_date=end_date
        )
    
    def get_multi_timeframe_data(
        self,
        symbol: str,
        timeframes: List[str] = None
    ) -> Dict[str, List[Candle]]:
        """
        Obtiene datos de múltiples timeframes.
        
        Returns:
            Dict con timeframe como key y lista de candles como value
        """
        if timeframes is None:
            timeframes = config.trading.timeframes
        
        data = {}
        for tf in timeframes:
            logger.info(f"Fetching {symbol} {tf}...")
            data[tf] = self.get_candles(symbol, tf)
        
        return data
    
    def sync_all_data(self, force_refresh: bool = False):
        """Sincroniza todos los datos de todos los símbolos y timeframes."""
        for symbol in config.trading.symbols:
            for tf in config.trading.timeframes:
                logger.info(f"Syncing {symbol} {tf}...")
                self.get_candles(symbol, tf, force_refresh=force_refresh)
        
        logger.info("All data synchronized")
```

---

# PARTE 3: FASE 2 - MOTOR DE ESTRUCTURAS {#parte-3-fase-2}

## 3.1 Detector de Swings (core/structures/swing_detector.py)

```python
"""
Detecta swing highs y swing lows.
"""
from typing import List, Optional
from data.models import Candle, SwingPoint
from config import config

class SwingDetector:
    """
    Detecta puntos de swing (máximos y mínimos locales).
    Un swing high tiene máximos menores a ambos lados.
    Un swing low tiene mínimos mayores a ambos lados.
    """
    
    def __init__(self, lookback: int = None):
        self.lookback = lookback or config.structure.swing_lookback
    
    def detect_swings(self, candles: List[Candle]) -> List[SwingPoint]:
        """
        Detecta todos los swings en una serie de velas.
        """
        swings = []
        
        for i in range(self.lookback, len(candles) - self.lookback):
            # Verificar swing high
            if self._is_swing_high(candles, i):
                swings.append(SwingPoint(
                    idx=i,
                    price=candles[i].high,
                    swing_type='HIGH',
                    timestamp=candles[i].timestamp,
                    confirmed=True
                ))
            
            # Verificar swing low
            if self._is_swing_low(candles, i):
                swings.append(SwingPoint(
                    idx=i,
                    price=candles[i].low,
                    swing_type='LOW',
                    timestamp=candles[i].timestamp,
                    confirmed=True
                ))
        
        return sorted(swings, key=lambda x: x.idx)
    
    def _is_swing_high(self, candles: List[Candle], idx: int) -> bool:
        """Verifica si es un máximo local."""
        current_high = candles[idx].high
        
        # Verificar velas anteriores
        for i in range(idx - self.lookback, idx):
            if candles[i].high >= current_high:
                return False
        
        # Verificar velas posteriores
        for i in range(idx + 1, idx + self.lookback + 1):
            if candles[i].high >= current_high:
                return False
        
        return True
    
    def _is_swing_low(self, candles: List[Candle], idx: int) -> bool:
        """Verifica si es un mínimo local."""
        current_low = candles[idx].low
        
        for i in range(idx - self.lookback, idx):
            if candles[i].low <= current_low:
                return False
        
        for i in range(idx + 1, idx + self.lookback + 1):
            if candles[i].low <= current_low:
                return False
        
        return True
    
    def get_recent_swings(
        self, 
        candles: List[Candle], 
        count: int = 10,
        swing_type: str = None
    ) -> List[SwingPoint]:
        """
        Obtiene los swings más recientes.
        """
        all_swings = self.detect_swings(candles)
        
        if swing_type:
            all_swings = [s for s in all_swings if s.swing_type == swing_type]
        
        return all_swings[-count:]
```

## 3.2 Detector de Movimientos (core/structures/movement_detector.py)

```python
"""
Detecta movimientos del precio.
Un movimiento es una sucesión de rangos en la misma dirección.
"""
from typing import List, Optional
from data.models import Candle, Movement, Direction
from config import config

class MovementDetector:
    """
    Detecta movimientos direccionales del precio.
    
    REGLAS:
    - Un movimiento inicia cuando el rango aporta información nueva
    - Continúa mientras el rango aporte en la misma dirección
    - Finaliza cuando el rango aporta en dirección contraria
    - RUIDO: cuando el rango está DENTRO del rango anterior
    """
    
    def __init__(self):
        self.current_movement: Optional[Movement] = None
        self.completed_movements: List[Movement] = []
        self.noise_threshold = config.structure.noise_threshold
    
    def reset(self):
        """Reinicia el detector."""
        self.current_movement = None
        self.completed_movements = []
    
    def process_candle(self, candle: Candle, prev_candle: Candle) -> Optional[Movement]:
        """
        Procesa una nueva vela y detecta movimientos.
        
        Returns:
            Movement completado si hubo cambio de dirección, None si no.
        """
        if prev_candle is None:
            # Primera vela - iniciar movimiento
            direction = Direction.BULLISH if candle.is_bullish else Direction.BEARISH
            self.current_movement = Movement(
                start_idx=candle.idx,
                start_price=candle.low if direction == Direction.BULLISH else candle.high,
                direction=direction,
                candles=[candle]
            )
            return None
        
        # Analizar si el nuevo rango aporta información
        breaks_high = candle.high > prev_candle.high
        breaks_low = candle.low < prev_candle.low
        
        # RUIDO: No rompe ningún extremo
        if not breaks_high and not breaks_low:
            # Agregar al movimiento actual pero no afecta dirección
            if self.current_movement:
                self.current_movement.candles.append(candle)
            return None
        
        # Determinar acción según dirección actual
        if self.current_movement is None:
            # Iniciar primer movimiento
            if breaks_high and not breaks_low:
                direction = Direction.BULLISH
                start_price = candle.low
            else:
                direction = Direction.BEARISH
                start_price = candle.high
            
            self.current_movement = Movement(
                start_idx=candle.idx,
                start_price=start_price,
                direction=direction,
                candles=[candle]
            )
            return None
        
        # Evaluar continuación o cambio
        if self.current_movement.direction == Direction.BULLISH:
            if breaks_high and not breaks_low:
                # Continúa alcista
                self.current_movement.candles.append(candle)
                self.current_movement.end_price = candle.high
                return None
            
            elif breaks_low:
                # Cambio a bajista - completar movimiento actual
                return self._complete_and_start_new(candle, Direction.BEARISH)
        
        else:  # BEARISH
            if breaks_low and not breaks_high:
                # Continúa bajista
                self.current_movement.candles.append(candle)
                self.current_movement.end_price = candle.low
                return None
            
            elif breaks_high:
                # Cambio a alcista - completar movimiento actual
                return self._complete_and_start_new(candle, Direction.BULLISH)
        
        return None
    
    def _complete_and_start_new(self, candle: Candle, new_direction: Direction) -> Movement:
        """Completa el movimiento actual e inicia uno nuevo."""
        # Completar actual
        completed = self.current_movement
        completed.end_idx = candle.idx - 1
        
        if completed.direction == Direction.BULLISH:
            completed.end_price = max(c.high for c in completed.candles)
        else:
            completed.end_price = min(c.low for c in completed.candles)
        
        self.completed_movements.append(completed)
        
        # Iniciar nuevo
        if new_direction == Direction.BULLISH:
            start_price = candle.low
        else:
            start_price = candle.high
        
        self.current_movement = Movement(
            start_idx=candle.idx,
            start_price=start_price,
            direction=new_direction,
            candles=[candle]
        )
        
        return completed
    
    def detect_all_movements(self, candles: List[Candle]) -> List[Movement]:
        """
        Detecta todos los movimientos en una serie de velas.
        """
        self.reset()
        
        for i, candle in enumerate(candles):
            prev = candles[i-1] if i > 0 else None
            self.process_candle(candle, prev)
        
        # Agregar movimiento actual si existe
        if self.current_movement and self.current_movement.candles:
            self.completed_movements.append(self.current_movement)
        
        return self.completed_movements
```

## 3.3 Detector de Cajas (core/structures/box_detector.py)

```python
"""
Detecta cajas (rangos de movimientos).
La caja es el rango del último movimiento válido.
"""
from typing import List, Optional
from data.models import Candle, Movement, Box, Direction
from config import config

class BoxDetector:
    """
    Detecta y gestiona cajas.
    
    REGLAS:
    - La caja se amplía mientras precio aporte en misma dirección
    - La caja se "fija" cuando hay rango en contra
    - Todo lo que pasa DENTRO de la caja es RUIDO
    """
    
    def __init__(self):
        self.current_box: Optional[Box] = None
        self.completed_boxes: List[Box] = []
    
    def reset(self):
        """Reinicia el detector."""
        self.current_box = None
        self.completed_boxes = []
    
    def create_box_from_movement(self, movement: Movement) -> Box:
        """Crea una caja a partir de un movimiento."""
        return Box(
            high=max(c.high for c in movement.candles),
            low=min(c.low for c in movement.candles),
            direction=movement.direction,
            start_idx=movement.start_idx,
            end_idx=movement.end_idx
        )
    
    def process_movement(self, movement: Movement) -> Optional[Box]:
        """
        Procesa un movimiento completado y actualiza cajas.
        
        Returns:
            Box completada si se creó nueva, None si se extendió
        """
        if self.current_box is None:
            # Crear primera caja
            self.current_box = self.create_box_from_movement(movement)
            return None
        
        if movement.direction == self.current_box.direction:
            # Misma dirección - extender caja
            self._extend_box(movement)
            return None
        else:
            # Dirección contraria - fijar caja actual, crear nueva
            self.current_box.is_fixed = True
            self.completed_boxes.append(self.current_box)
            
            completed = self.current_box
            self.current_box = self.create_box_from_movement(movement)
            
            return completed
    
    def _extend_box(self, movement: Movement):
        """Extiende la caja actual con nuevo movimiento."""
        new_high = max(c.high for c in movement.candles)
        new_low = min(c.low for c in movement.candles)
        
        self.current_box.high = max(self.current_box.high, new_high)
        self.current_box.low = min(self.current_box.low, new_low)
        self.current_box.end_idx = movement.end_idx
    
    def is_price_in_box(self, price: float) -> bool:
        """Verifica si el precio está dentro de la caja actual."""
        if self.current_box is None:
            return False
        return self.current_box.contains_price(price)
    
    def detect_all_boxes(self, movements: List[Movement]) -> List[Box]:
        """Detecta todas las cajas en una lista de movimientos."""
        self.reset()
        
        for movement in movements:
            self.process_movement(movement)
        
        # Agregar caja actual
        if self.current_box:
            self.completed_boxes.append(self.current_box)
        
        return self.completed_boxes


class BoxAccelerationAnalyzer:
    """
    Analiza aceleración/desaceleración de cajas.
    
    REGLAS:
    - Cajas más GRANDES = movimiento ACELERANDO
    - Cajas más PEQUEÑAS = movimiento DESACELERANDO
    """
    
    def __init__(self, lookback: int = 5):
        self.lookback = lookback
    
    def analyze(self, boxes: List[Box]) -> dict:
        """
        Analiza tendencia de tamaños de cajas.
        """
        if len(boxes) < 2:
            return {
                'state': 'INSUFFICIENT_DATA',
                'confidence': 0,
                'implication': 'Datos insuficientes'
            }
        
        recent = boxes[-self.lookback:] if len(boxes) >= self.lookback else boxes
        sizes = [box.size for box in recent]
        
        # Contar incrementos vs decrementos
        increasing = 0
        decreasing = 0
        
        for i in range(1, len(sizes)):
            if sizes[i] > sizes[i-1] * 1.05:  # 5% mayor
                increasing += 1
            elif sizes[i] < sizes[i-1] * 0.95:  # 5% menor
                decreasing += 1
        
        total = len(sizes) - 1
        if total == 0:
            return {'state': 'NEUTRAL', 'confidence': 0.5}
        
        if increasing > total * 0.6:
            return {
                'state': 'ACCELERATING',
                'confidence': increasing / total,
                'implication': 'Movimiento ganando fuerza - probable continuación'
            }
        elif decreasing > total * 0.6:
            return {
                'state': 'DECELERATING',
                'confidence': decreasing / total,
                'implication': 'Movimiento perdiendo fuerza - posible cambio'
            }
        
        return {
            'state': 'NEUTRAL',
            'confidence': 0.5,
            'implication': 'Sin tendencia clara'
        }
```

## 3.4 Validador de Impulsos (core/structures/impulse_detector.py)

```python
"""
Detecta y valida impulsos.
Un impulso requiere estructura zig-zag + ruptura de checkpoint.
"""
from typing import List, Optional, Tuple
from data.models import Candle, Movement, Impulse, SwingPoint, Direction
from core.structures.swing_detector import SwingDetector
from config import config

class ImpulseDetector:
    """
    Detecta impulsos válidos.
    
    REGLAS CRÍTICAS:
    - Requiere estructura zig-zag (HH-HL o LH-LL)
    - DEBE romper el checkpoint anterior
    - Si rompe check SIN estructura = SOSPECHA DE FALLA
    - Si hay estructura pero NO rompe check = NO ES IMPULSO
    """
    
    def __init__(self):
        self.swing_detector = SwingDetector()
    
    def validate_impulse(
        self,
        movements: List[Movement],
        swings: List[SwingPoint],
        checkpoint: float,
        direction: Direction
    ) -> dict:
        """
        Valida si los movimientos forman un impulso válido.
        
        Returns:
            dict con 'valid', 'type', 'reason'
        """
        if len(movements) < 2:
            return {
                'valid': False,
                'type': 'INSUFFICIENT',
                'reason': 'Necesita al menos 2 movimientos'
            }
        
        # Verificar estructura
        has_structure = self._verify_structure(swings, direction)
        
        # Verificar ruptura de checkpoint
        breaks_checkpoint = self._breaks_checkpoint(movements, checkpoint, direction)
        
        # Evaluar combinación
        if has_structure and breaks_checkpoint:
            return {
                'valid': True,
                'type': 'CONFIRMED_IMPULSE',
                'reason': 'Estructura válida + ruptura de checkpoint'
            }
        
        if breaks_checkpoint and not has_structure:
            return {
                'valid': False,
                'type': 'SUSPECTED_FAILURE',
                'reason': 'Rompe checkpoint sin estructura válida'
            }
        
        if has_structure and not breaks_checkpoint:
            return {
                'valid': False,
                'type': 'INTERNAL_MOVEMENT',
                'reason': 'Estructura válida pero no rompe checkpoint'
            }
        
        return {
            'valid': False,
            'type': 'INVALID',
            'reason': 'No cumple ningún criterio'
        }
    
    def _verify_structure(self, swings: List[SwingPoint], direction: Direction) -> bool:
        """
        Verifica estructura zig-zag.
        
        ALCISTA: Higher Highs + Higher Lows
        BAJISTA: Lower Highs + Lower Lows
        """
        highs = [s for s in swings if s.swing_type == 'HIGH']
        lows = [s for s in swings if s.swing_type == 'LOW']
        
        if len(highs) < 2 or len(lows) < 2:
            return False
        
        # Tomar los más recientes
        recent_highs = highs[-3:]
        recent_lows = lows[-3:]
        
        if direction == Direction.BULLISH:
            # Verificar Higher Highs
            hh_valid = all(
                recent_highs[i].price > recent_highs[i-1].price 
                for i in range(1, len(recent_highs))
            )
            # Verificar Higher Lows
            hl_valid = all(
                recent_lows[i].price > recent_lows[i-1].price 
                for i in range(1, len(recent_lows))
            )
            return hh_valid and hl_valid
        
        else:  # BEARISH
            # Verificar Lower Highs
            lh_valid = all(
                recent_highs[i].price < recent_highs[i-1].price 
                for i in range(1, len(recent_highs))
            )
            # Verificar Lower Lows
            ll_valid = all(
                recent_lows[i].price < recent_lows[i-1].price 
                for i in range(1, len(recent_lows))
            )
            return lh_valid and ll_valid
    
    def _breaks_checkpoint(
        self, 
        movements: List[Movement], 
        checkpoint: float, 
        direction: Direction
    ) -> bool:
        """Verifica si los movimientos rompen el checkpoint."""
        if not movements:
            return False
        
        last_movement = movements[-1]
        
        if direction == Direction.BULLISH:
            # Para alcista, debe superar el checkpoint
            highest = max(c.high for m in movements for c in m.candles)
            return highest > checkpoint
        else:
            # Para bajista, debe romper por debajo
            lowest = min(c.low for m in movements for c in m.candles)
            return lowest < checkpoint
    
    def detect_impulse(
        self,
        candles: List[Candle],
        checkpoint: float,
        direction: Direction
    ) -> Optional[Impulse]:
        """
        Detecta un impulso en las velas dadas.
        """
        # Detectar swings
        swings = self.swing_detector.detect_swings(candles)
        
        # Validar
        validation = self.validate_impulse(
            [],  # Movimientos se calcularán internamente
            swings,
            checkpoint,
            direction
        )
        
        if validation['valid']:
            return Impulse(
                direction=direction,
                start_idx=candles[0].idx,
                end_idx=candles[-1].idx,
                swings=swings,
                confirmed=True
            )
        
        return None
```

## 3.5 Gestor de Checkpoints (core/structures/checkpoint_manager.py)

```python
"""
Gestiona checkpoints (puntos de control).
El checkpoint es el extremo del último impulso confirmado.
"""
from typing import List, Optional
from data.models import Checkpoint, Impulse, Direction
from datetime import datetime

class CheckpointManager:
    """
    Gestiona los checkpoints del mapa.
    
    REGLAS:
    - En impulso ALCISTA: checkpoint = último MÍNIMO
    - En impulso BAJISTA: checkpoint = último MÁXIMO
    - Se actualiza cada vez que se confirma nuevo impulso
    """
    
    def __init__(self):
        self.checkpoints: List[Checkpoint] = []
        self.current_checkpoint: Optional[Checkpoint] = None
    
    def reset(self):
        """Reinicia el gestor."""
        self.checkpoints = []
        self.current_checkpoint = None
    
    def update_from_impulse(self, impulse: Impulse) -> Checkpoint:
        """
        Crea/actualiza checkpoint basado en un impulso confirmado.
        """
        if impulse.direction == Direction.BULLISH:
            # El check es el último mínimo del impulso
            lows = [s for s in impulse.swings if s.swing_type == 'LOW']
            if not lows:
                return None
            
            last_low = max(lows, key=lambda x: x.idx)
            price = last_low.price
            idx = last_low.idx
        else:
            # El check es el último máximo del impulso
            highs = [s for s in impulse.swings if s.swing_type == 'HIGH']
            if not highs:
                return None
            
            last_high = max(highs, key=lambda x: x.idx)
            price = last_high.price
            idx = last_high.idx
        
        new_checkpoint = Checkpoint(
            price=price,
            idx=idx,
            direction=impulse.direction,
            created_at=datetime.utcnow()
        )
        
        # Guardar anterior
        if self.current_checkpoint:
            self.checkpoints.append(self.current_checkpoint)
        
        self.current_checkpoint = new_checkpoint
        return new_checkpoint
    
    def get_current_checkpoint(self) -> Optional[Checkpoint]:
        """Obtiene el checkpoint actual."""
        return self.current_checkpoint
    
    def is_checkpoint_broken(self, price: float) -> bool:
        """
        Verifica si el precio rompió el checkpoint actual.
        """
        if self.current_checkpoint is None:
            return False
        
        if self.current_checkpoint.direction == Direction.BULLISH:
            # Para alcista, se rompe si precio baja del check
            return price < self.current_checkpoint.price
        else:
            # Para bajista, se rompe si precio sube del check
            return price > self.current_checkpoint.price
```

---

# PARTE 4: FASE 3 - ETAPA 1 (LÍNEAS DE TENDENCIA) {#parte-4-fase-3}

## 4.1 Detector de Pivotes (core/stage1/pivot_detector.py)

```python
"""
Detecta pivotes (puntos donde termina un impulso e inicia otro).
Los pivotes son la base de las líneas de Etapa 1.
"""
from typing import List, Optional
from data.models import Candle, Pivot, SwingPoint, Impulse, Direction
from core.structures.swing_detector import SwingDetector
from core.structures.impulse_detector import ImpulseDetector

class PivotDetector:
    """
    Detecta pivotes basados en impulsos confirmados.
    
    REGLA: Un pivote se crea donde TERMINA un impulso e INICIA otro.
    """
    
    def __init__(self, timeframe: str = ""):
        self.timeframe = timeframe
        self.swing_detector = SwingDetector()
        self.pivots: List[Pivot] = []
    
    def detect_pivots(self, candles: List[Candle]) -> List[Pivot]:
        """
        Detecta todos los pivotes en una serie de velas.
        """
        swings = self.swing_detector.detect_swings(candles)
        
        # Filtrar swings significativos
        significant_swings = self._filter_significant_swings(swings, candles)
        
        # Convertir a pivotes
        pivots = []
        for swing in significant_swings:
            pivot = Pivot(
                idx=swing.idx,
                price=swing.price,
                pivot_type=swing.swing_type,
                timeframe=self.timeframe,
                created_at=candles[swing.idx].timestamp if swing.idx < len(candles) else None
            )
            pivots.append(pivot)
        
        self.pivots = pivots
        return pivots
    
    def _filter_significant_swings(
        self, 
        swings: List[SwingPoint], 
        candles: List[Candle]
    ) -> List[SwingPoint]:
        """
        Filtra swings que son significativos (cambios de impulso reales).
        """
        if len(swings) < 3:
            return swings
        
        significant = []
        
        for i, swing in enumerate(swings):
            # Verificar que hubo movimiento significativo desde el swing anterior
            if i > 0:
                prev_swing = swings[i-1]
                price_change = abs(swing.price - prev_swing.price) / prev_swing.price
                
                # Debe haber al menos 1% de cambio
                if price_change >= 0.01:
                    significant.append(swing)
            else:
                significant.append(swing)
        
        return significant
    
    def get_recent_pivots(self, count: int = 10) -> List[Pivot]:
        """Obtiene los pivotes más recientes."""
        return self.pivots[-count:] if self.pivots else []
```

## 4.2 Gestor de Líneas (core/stage1/line_manager.py)

```python
"""
Gestor de líneas de tendencia con regla 1-2-3-4.
"""
from typing import List, Optional, Dict
from data.models import TrendLine, Pivot, Candle, LineType
from config import config
import uuid

class LineManager:
    """
    Gestiona líneas de tendencia aplicando regla 1-2-3-4.
    
    REGLAS:
    1 pivote = línea NO CONFIRMADA (discontinua)
    2 pivotes = línea CONFIRMADA (sólida)
    3 strikes = elimina NO CONFIRMADA
    4 strikes = elimina CONFIRMADA
    
    Nuevo toque/pivote = resetea strikes
    """
    
    def __init__(self, timeframe: str = ""):
        self.timeframe = timeframe
        self.lines: Dict[str, TrendLine] = {}  # id -> line
        self.zone_tolerance = config.structure.zone_tolerance
    
    def create_line_from_pivot(self, pivot: Pivot) -> TrendLine:
        """
        Crea una nueva línea horizontal desde un pivote.
        Inicia NO CONFIRMADA (1 pivote).
        """
        line_id = str(uuid.uuid4())[:8]
        
        line = TrendLine(
            id=line_id,
            timeframe=self.timeframe,
            creation_idx=pivot.idx,
            price=pivot.price,
            line_type=LineType.RESISTANCE if pivot.pivot_type == 'HIGH' else LineType.SUPPORT,
            is_horizontal=True,
            pivot_type=pivot.pivot_type,
            touches=1,  # Inicia con 1 pivote (no confirmada)
            strikes=0,
            active=True
        )
        
        self.lines[line_id] = line
        return line
    
    def process_price_at_lines(self, candle: Candle) -> List[dict]:
        """
        Procesa el precio actual contra todas las líneas activas.
        
        Returns:
            Lista de eventos (reacciones, strikes, eliminaciones)
        """
        events = []
        
        for line_id, line in list(self.lines.items()):
            if not line.active:
                continue
            
            event = self._evaluate_price_at_line(candle, line)
            if event:
                events.append(event)
        
        return events
    
    def _evaluate_price_at_line(self, candle: Candle, line: TrendLine) -> Optional[dict]:
        """
        Evalúa si el precio reaccionó o atravesó la línea.
        """
        line_price = line.get_price_at_index(candle.idx)
        zone_size = line_price * self.zone_tolerance
        zone_high = line_price + zone_size
        zone_low = line_price - zone_size
        
        # Verificar si el precio tocó la zona
        touched_zone = (candle.low <= zone_high and candle.high >= zone_low)
        
        if not touched_zone:
            return None
        
        # Determinar si fue reacción o strike
        if line.line_type == LineType.SUPPORT:
            # Para soporte: reacción si cerró arriba
            if candle.low <= zone_high and candle.close > line_price:
                # REACCIÓN - rebote alcista
                line.add_touch()
                return {
                    'type': 'REACTION',
                    'line_id': line.id,
                    'line_price': line_price,
                    'candle_idx': candle.idx,
                    'new_touches': line.touches,
                    'confirmed': line.confirmed
                }
            
            # Strike si atravesó
            if candle.close < zone_low:
                line.add_strike()
                event = {
                    'type': 'STRIKE',
                    'line_id': line.id,
                    'line_price': line_price,
                    'candle_idx': candle.idx,
                    'strikes': line.strikes,
                    'eliminated': not line.active
                }
                if not line.active:
                    event['type'] = 'ELIMINATED'
                return event
        
        else:  # RESISTANCE
            # Para resistencia: reacción si cerró abajo
            if candle.high >= zone_low and candle.close < line_price:
                line.add_touch()
                return {
                    'type': 'REACTION',
                    'line_id': line.id,
                    'line_price': line_price,
                    'candle_idx': candle.idx,
                    'new_touches': line.touches,
                    'confirmed': line.confirmed
                }
            
            if candle.close > zone_high:
                line.add_strike()
                event = {
                    'type': 'STRIKE',
                    'line_id': line.id,
                    'line_price': line_price,
                    'candle_idx': candle.idx,
                    'strikes': line.strikes,
                    'eliminated': not line.active
                }
                if not line.active:
                    event['type'] = 'ELIMINATED'
                return event
        
        return None
    
    def get_active_lines(self) -> List[TrendLine]:
        """Obtiene todas las líneas activas."""
        return [l for l in self.lines.values() if l.active]
    
    def get_confirmed_lines(self) -> List[TrendLine]:
        """Obtiene solo líneas confirmadas (2+ toques)."""
        return [l for l in self.lines.values() if l.active and l.confirmed]
    
    def get_lines_near_price(self, price: float, tolerance: float = None) -> List[TrendLine]:
        """Obtiene líneas cercanas a un precio."""
        if tolerance is None:
            tolerance = self.zone_tolerance
        
        nearby = []
        for line in self.get_active_lines():
            diff = abs(line.price - price) / price
            if diff <= tolerance:
                nearby.append(line)
        
        return nearby
```

## 4.3 Líneas Inclinadas (core/stage1/inclined_lines.py)

```python
"""
Crea y gestiona líneas de tendencia inclinadas.
"""
from typing import List, Optional, Tuple
from data.models import TrendLine, Pivot, LineType
from config import config
import uuid

class InclinedLineCreator:
    """
    Crea líneas inclinadas uniendo pivotes del MISMO TIPO.
    
    REGLA CRÍTICA:
    - Solo unir MÁXIMOS con MÁXIMOS
    - Solo unir MÍNIMOS con MÍNIMOS
    - PROHIBIDO cruzar máximo con mínimo
    """
    
    def __init__(self, timeframe: str = ""):
        self.timeframe = timeframe
        self.min_slope = config.stage1.min_slope
        self.max_slope = config.stage1.max_slope
    
    def create_from_pivots(self, pivot1: Pivot, pivot2: Pivot) -> Optional[TrendLine]:
        """
        Crea línea inclinada desde dos pivotes.
        
        IMPORTANTE: Ambos pivotes deben ser del MISMO TIPO.
        """
        # Validar mismo tipo
        if pivot1.pivot_type != pivot2.pivot_type:
            return None  # PROHIBIDO mezclar
        
        # Asegurar orden cronológico
        if pivot1.idx > pivot2.idx:
            pivot1, pivot2 = pivot2, pivot1
        
        # Calcular pendiente
        dx = pivot2.idx - pivot1.idx
        if dx == 0:
            return None
        
        dy = pivot2.price - pivot1.price
        slope = dy / dx
        
        # Validar pendiente razonable
        if abs(slope) < self.min_slope or abs(slope) > self.max_slope:
            return None
        
        # Calcular intercept
        intercept = pivot1.price - slope * pivot1.idx
        
        # Determinar tipo de línea
        if pivot1.pivot_type == 'HIGH':
            line_type = LineType.RESISTANCE
        else:
            line_type = LineType.SUPPORT
        
        line_id = str(uuid.uuid4())[:8]
        
        return TrendLine(
            id=line_id,
            timeframe=self.timeframe,
            creation_idx=pivot1.idx,
            price=pivot1.price,
            slope=slope,
            intercept=intercept,
            line_type=line_type,
            is_horizontal=False,
            pivot_type=pivot1.pivot_type,
            touches=2,  # Ya tiene 2 pivotes = CONFIRMADA
            strikes=0,
            active=True
        )
    
    def find_potential_lines(self, pivots: List[Pivot]) -> List[TrendLine]:
        """
        Encuentra todas las líneas inclinadas potenciales.
        """
        lines = []
        
        # Separar por tipo
        highs = [p for p in pivots if p.pivot_type == 'HIGH']
        lows = [p for p in pivots if p.pivot_type == 'LOW']
        
        # Crear líneas de resistencia (máximos)
        for i, p1 in enumerate(highs):
            for p2 in highs[i+1:]:
                line = self.create_from_pivots(p1, p2)
                if line:
                    lines.append(line)
        
        # Crear líneas de soporte (mínimos)
        for i, p1 in enumerate(lows):
            for p2 in lows[i+1:]:
                line = self.create_from_pivots(p1, p2)
                if line:
                    lines.append(line)
        
        return lines
```

---

# PARTE 5: FASE 4 - ETAPA 2 (PATRONES CHARTISTAS) {#parte-5-fase-4}

## 5.1 Patrones Dobles (core/stage2/double_patterns.py)

```python
"""
Detecta doble techo y doble suelo.
"""
from typing import List, Optional
from data.models import SwingPoint, Stage2Pattern, Direction
from config import config

class DoublePatternDetector:
    """
    Detecta patrones de doble techo y doble suelo.
    
    DOBLE TECHO:
    - Dos máximos aproximadamente al mismo nivel
    - Mínimo intermedio (neckline)
    - Target = profundidad proyectada abajo
    
    DOBLE SUELO:
    - Dos mínimos aproximadamente al mismo nivel
    - Máximo intermedio (neckline)
    - Target = altura proyectada arriba
    """
    
    def __init__(self):
        self.tolerance = config.stage2.double_pattern_tolerance
    
    def detect(self, swings: List[SwingPoint]) -> Optional[Stage2Pattern]:
        """
        Detecta doble techo o suelo en los swings.
        """
        # Intentar doble techo
        double_top = self._detect_double_top(swings)
        if double_top:
            return double_top
        
        # Intentar doble suelo
        double_bottom = self._detect_double_bottom(swings)
        if double_bottom:
            return double_bottom
        
        return None
    
    def _detect_double_top(self, swings: List[SwingPoint]) -> Optional[Stage2Pattern]:
        """Detecta doble techo."""
        highs = [s for s in swings if s.swing_type == 'HIGH'][-3:]
        lows = [s for s in swings if s.swing_type == 'LOW'][-2:]
        
        if len(highs) < 2 or len(lows) < 1:
            return None
        
        h1, h2 = highs[-2], highs[-1]
        middle_low = lows[-1]
        
        # Verificar que el mínimo está entre los máximos
        if not (h1.idx < middle_low.idx < h2.idx):
            return None
        
        # Verificar que los máximos están al mismo nivel
        diff = abs(h1.price - h2.price) / h1.price
        if diff > self.tolerance:
            return None
        
        # Calcular target
        height = h1.price - middle_low.price
        target = middle_low.price - height
        
        return Stage2Pattern(
            pattern_type='DOUBLE_TOP',
            direction=Direction.BEARISH,
            neckline=middle_low.price,
            target=target,
            creation_idx=h2.idx,
            valid=True,
            points=[h1, middle_low, h2]
        )
    
    def _detect_double_bottom(self, swings: List[SwingPoint]) -> Optional[Stage2Pattern]:
        """Detecta doble suelo."""
        lows = [s for s in swings if s.swing_type == 'LOW'][-3:]
        highs = [s for s in swings if s.swing_type == 'HIGH'][-2:]
        
        if len(lows) < 2 or len(highs) < 1:
            return None
        
        l1, l2 = lows[-2], lows[-1]
        middle_high = highs[-1]
        
        if not (l1.idx < middle_high.idx < l2.idx):
            return None
        
        diff = abs(l1.price - l2.price) / l1.price
        if diff > self.tolerance:
            return None
        
        height = middle_high.price - l1.price
        target = middle_high.price + height
        
        return Stage2Pattern(
            pattern_type='DOUBLE_BOTTOM',
            direction=Direction.BULLISH,
            neckline=middle_high.price,
            target=target,
            creation_idx=l2.idx,
            valid=True,
            points=[l1, middle_high, l2]
        )
```

## 5.2 Hombro-Cabeza-Hombro (core/stage2/head_shoulders.py)

```python
"""
Detecta patrón Hombro-Cabeza-Hombro.
"""
from typing import List, Optional
from data.models import SwingPoint, Stage2Pattern, Direction
from config import config

class HeadShouldersDetector:
    """
    Detecta HCH normal e invertido.
    
    HCH NORMAL (techo):
    - Hombro izquierdo, Cabeza (más alto), Hombro derecho
    - Hombros aproximadamente al mismo nivel
    - Neckline une los mínimos
    
    HCH INVERTIDO (suelo):
    - Hombro izquierdo, Cabeza (más bajo), Hombro derecho
    - Neckline une los máximos
    """
    
    def __init__(self):
        self.tolerance = config.stage2.hch_shoulder_tolerance
    
    def detect(self, swings: List[SwingPoint]) -> Optional[Stage2Pattern]:
        """Detecta HCH o HCH invertido."""
        # HCH normal
        hch = self._detect_hch(swings)
        if hch:
            return hch
        
        # HCH invertido
        ihch = self._detect_inverse_hch(swings)
        if ihch:
            return ihch
        
        return None
    
    def _detect_hch(self, swings: List[SwingPoint]) -> Optional[Stage2Pattern]:
        """Detecta HCH normal (techo)."""
        highs = [s for s in swings if s.swing_type == 'HIGH'][-5:]
        lows = [s for s in swings if s.swing_type == 'LOW'][-4:]
        
        if len(highs) < 3 or len(lows) < 2:
            return None
        
        # Buscar patrón
        for i in range(len(highs) - 2):
            h1, h2, h3 = highs[i], highs[i+1], highs[i+2]
            
            # La cabeza (h2) debe ser la más alta
            if not (h2.price > h1.price and h2.price > h3.price):
                continue
            
            # Los hombros deben estar al mismo nivel
            shoulder_diff = abs(h1.price - h3.price) / h1.price
            if shoulder_diff > self.tolerance:
                continue
            
            # Buscar los mínimos entre los máximos
            neck_lows = [l for l in lows if h1.idx < l.idx < h3.idx]
            if len(neck_lows) < 2:
                continue
            
            l1, l2 = neck_lows[0], neck_lows[-1]
            neckline = (l1.price + l2.price) / 2
            
            height = h2.price - neckline
            target = neckline - height
            
            return Stage2Pattern(
                pattern_type='HEAD_SHOULDERS',
                direction=Direction.BEARISH,
                neckline=neckline,
                target=target,
                creation_idx=h3.idx,
                valid=True,
                points=[h1, l1, h2, l2, h3]
            )
        
        return None
    
    def _detect_inverse_hch(self, swings: List[SwingPoint]) -> Optional[Stage2Pattern]:
        """Detecta HCH invertido (suelo)."""
        lows = [s for s in swings if s.swing_type == 'LOW'][-5:]
        highs = [s for s in swings if s.swing_type == 'HIGH'][-4:]
        
        if len(lows) < 3 or len(highs) < 2:
            return None
        
        for i in range(len(lows) - 2):
            l1, l2, l3 = lows[i], lows[i+1], lows[i+2]
            
            # La cabeza (l2) debe ser la más baja
            if not (l2.price < l1.price and l2.price < l3.price):
                continue
            
            shoulder_diff = abs(l1.price - l3.price) / l1.price
            if shoulder_diff > self.tolerance:
                continue
            
            neck_highs = [h for h in highs if l1.idx < h.idx < l3.idx]
            if len(neck_highs) < 2:
                continue
            
            h1, h2 = neck_highs[0], neck_highs[-1]
            neckline = (h1.price + h2.price) / 2
            
            height = neckline - l2.price
            target = neckline + height
            
            return Stage2Pattern(
                pattern_type='INVERSE_HEAD_SHOULDERS',
                direction=Direction.BULLISH,
                neckline=neckline,
                target=target,
                creation_idx=l3.idx,
                valid=True,
                points=[l1, h1, l2, h2, l3]
            )
        
        return None
```

## 5.3 Gestor de Etapa 2 (core/stage2/pattern_manager.py)

```python
"""
Gestor de patrones de Etapa 2.
"""
from typing import List, Optional
from data.models import Stage2Pattern, SwingPoint, Candle, Direction
from core.stage2.double_patterns import DoublePatternDetector
from core.stage2.head_shoulders import HeadShouldersDetector
from config import config

class Stage2Manager:
    """
    Gestiona patrones de Etapa 2.
    
    REGLAS:
    - Se opera por CONTEXTO (no permanencia)
    - Se ELIMINA cuando completa objetivo o se anula
    - SIEMPRE operar con PULLBACK post-ruptura
    - NUNCA al rompimiento directo
    """
    
    def __init__(self):
        self.double_detector = DoublePatternDetector()
        self.hch_detector = HeadShouldersDetector()
        self.active_patterns: List[Stage2Pattern] = []
    
    def scan_patterns(self, swings: List[SwingPoint]) -> List[Stage2Pattern]:
        """
        Escanea todos los patrones de Etapa 2.
        """
        patterns = []
        
        # Doble techo/suelo
        double = self.double_detector.detect(swings)
        if double:
            patterns.append(double)
        
        # HCH
        hch = self.hch_detector.detect(swings)
        if hch:
            patterns.append(hch)
        
        # Agregar a activos
        for p in patterns:
            if p not in self.active_patterns:
                self.active_patterns.append(p)
        
        return patterns
    
    def check_breakout(self, pattern: Stage2Pattern, candle: Candle) -> Optional[dict]:
        """
        Verifica si hubo ruptura del neckline.
        """
        if pattern.direction == Direction.BEARISH:
            if candle.close < pattern.neckline:
                return {
                    'broken': True,
                    'direction': 'SHORT',
                    'neckline': pattern.neckline,
                    'target': pattern.target
                }
        else:
            if candle.close > pattern.neckline:
                return {
                    'broken': True,
                    'direction': 'LONG',
                    'neckline': pattern.neckline,
                    'target': pattern.target
                }
        
        return None
    
    def check_pullback(
        self, 
        pattern: Stage2Pattern, 
        candle: Candle
    ) -> Optional[dict]:
        """
        Verifica si hay pullback al neckline después de ruptura.
        
        CRÍTICO: Solo operar en pullback, NUNCA al rompimiento directo.
        """
        tolerance = pattern.neckline * config.trigger.pullback_tolerance
        zone_high = pattern.neckline + tolerance
        zone_low = pattern.neckline - tolerance
        
        if pattern.direction == Direction.BEARISH:
            # Short: pullback alcista al neckline
            if candle.high >= zone_low and candle.close < pattern.neckline:
                return {
                    'pullback_valid': True,
                    'entry': candle.close,
                    'stop': pattern.neckline * 1.005,
                    'target': pattern.target,
                    'type': 'PULLBACK_PERFECT' if zone_low <= candle.high <= zone_high else 'PULLBACK_LONG'
                }
        else:
            # Long: pullback bajista al neckline
            if candle.low <= zone_high and candle.close > pattern.neckline:
                return {
                    'pullback_valid': True,
                    'entry': candle.close,
                    'stop': pattern.neckline * 0.995,
                    'target': pattern.target,
                    'type': 'PULLBACK_PERFECT' if zone_low <= candle.low <= zone_high else 'PULLBACK_LONG'
                }
        
        return None
    
    def remove_completed(self, pattern: Stage2Pattern):
        """Elimina patrón completado o anulado."""
        if pattern in self.active_patterns:
            self.active_patterns.remove(pattern)
```

---

# PARTE 6: FASE 5 - SISTEMA DE GATILLOS {#parte-6-fase-5}

## 6.1 Regla del 50% (core/triggers/fifty_percent_rule.py)

```python
"""
Implementa la regla del 50% para gatillos.
"""
from typing import List
from data.models import Candle, Direction
from config import config

class FiftyPercentRule:
    """
    Valida que al menos 50% del patrón esté "a favor" de la zona.
    
    Para SOPORTE con rebote ALCISTA:
    - El cuerpo debe estar mayormente ARRIBA de la zona
    
    Para RESISTENCIA con rebote BAJISTA:
    - El cuerpo debe estar mayormente DEBAJO de la zona
    """
    
    def __init__(self):
        self.min_percent = config.trigger.min_favorable_percent
    
    def validate(
        self,
        trigger_candles: List[Candle],
        zone_price: float,
        direction: Direction,
        zone_type: str  # 'SUPPORT' o 'RESISTANCE'
    ) -> dict:
        """
        Valida la regla del 50%.
        
        Returns:
            dict con 'valid', 'percentage', 'reason'
        """
        if not trigger_candles:
            return {'valid': False, 'percentage': 0, 'reason': 'Sin velas'}
        
        last_candle = trigger_candles[-1]
        
        body_high = last_candle.body_high
        body_low = last_candle.body_low
        body_size = last_candle.body_size
        
        # Caso especial: Doji
        if body_size == 0 or last_candle.is_doji:
            mid = (last_candle.high + last_candle.low) / 2
            if direction == Direction.BULLISH:
                valid = mid > zone_price
            else:
                valid = mid < zone_price
            return {
                'valid': valid,
                'percentage': 0.5,
                'reason': 'Doji evaluado por posición'
            }
        
        # Calcular porcentaje favorable
        if direction == Direction.BULLISH:
            # Rebote alcista desde soporte
            # Queremos ver qué porcentaje del cuerpo está ARRIBA de la zona
            if body_high <= zone_price:
                percentage = 0
            elif body_low >= zone_price:
                percentage = 1.0
            else:
                portion_above = body_high - zone_price
                percentage = portion_above / body_size
        
        else:  # BEARISH
            # Rebote bajista desde resistencia
            # Queremos ver qué porcentaje del cuerpo está DEBAJO de la zona
            if body_low >= zone_price:
                percentage = 0
            elif body_high <= zone_price:
                percentage = 1.0
            else:
                portion_below = zone_price - body_low
                percentage = portion_below / body_size
        
        valid = percentage >= self.min_percent
        
        return {
            'valid': valid,
            'percentage': percentage,
            'reason': f'{percentage*100:.1f}% del cuerpo a favor'
        }
```

## 6.2 Detector de Engulfing (core/triggers/engulfing.py)

```python
"""
Detecta patrones Engulfing (Envolvente).
"""
from typing import List, Optional
from data.models import Candle, Trigger, TriggerType, SignalType, Direction
from config import config

class EngulfingDetector:
    """
    Detecta Engulfing alcista y bajista.
    
    IDEAL: El cuerpo de la segunda envuelve TODO el rango de la primera
    MÍNIMO: El cuerpo de la segunda envuelve el cuerpo de la primera
    """
    
    def __init__(self):
        self.min_body_ratio = config.trigger.engulfing_min_body_ratio
    
    def detect(self, candles: List[Candle], direction: Direction) -> Optional[Trigger]:
        """
        Detecta patrón Engulfing.
        """
        if len(candles) < 2:
            return None
        
        prev, current = candles[-2], candles[-1]
        
        if direction == Direction.BULLISH:
            return self._detect_bullish(prev, current)
        else:
            return self._detect_bearish(prev, current)
    
    def _detect_bullish(self, prev: Candle, current: Candle) -> Optional[Trigger]:
        """Detecta Engulfing alcista."""
        # Vela anterior debe ser bajista, actual alcista
        if not prev.is_bearish or not current.is_bullish:
            return None
        
        # Verificar que el cuerpo actual tenga tamaño significativo
        if current.body_size < current.range_size * self.min_body_ratio:
            return None
        
        # IDEAL: cuerpo verde envuelve TODO el rango de la roja
        ideal = (current.close > prev.high and current.open < prev.low)
        
        # MÍNIMO: cuerpo verde envuelve el cuerpo de la roja
        minimum = (current.close > prev.open and current.open < prev.close)
        
        if ideal:
            return Trigger(
                trigger_type=TriggerType.ENGULFING,
                signal_type=SignalType.REVERSAL,
                direction=Direction.BULLISH,
                candles=[prev, current],
                quality='IDEAL',
                score=1.0
            )
        elif minimum:
            return Trigger(
                trigger_type=TriggerType.ENGULFING,
                signal_type=SignalType.REVERSAL,
                direction=Direction.BULLISH,
                candles=[prev, current],
                quality='MINIMUM',
                score=0.6
            )
        
        return None
    
    def _detect_bearish(self, prev: Candle, current: Candle) -> Optional[Trigger]:
        """Detecta Engulfing bajista."""
        if not prev.is_bullish or not current.is_bearish:
            return None
        
        if current.body_size < current.range_size * self.min_body_ratio:
            return None
        
        ideal = (current.close < prev.low and current.open > prev.high)
        minimum = (current.close < prev.open and current.open > prev.close)
        
        if ideal:
            return Trigger(
                trigger_type=TriggerType.ENGULFING,
                signal_type=SignalType.REVERSAL,
                direction=Direction.BEARISH,
                candles=[prev, current],
                quality='IDEAL',
                score=1.0
            )
        elif minimum:
            return Trigger(
                trigger_type=TriggerType.ENGULFING,
                signal_type=SignalType.REVERSAL,
                direction=Direction.BEARISH,
                candles=[prev, current],
                quality='MINIMUM',
                score=0.6
            )
        
        return None
```

## 6.3 Validador de Gatillos (core/triggers/trigger_validator.py)

```python
"""
Validador central de todos los gatillos.
"""
from typing import List, Optional
from data.models import Candle, Trigger, TrendLine, Direction
from core.triggers.engulfing import EngulfingDetector
from core.triggers.tweezer import TweezerDetector
from core.triggers.star_patterns import StarPatternDetector
from core.triggers.fakeout import FakeoutDetector
from core.triggers.pullback import PullbackDetector
from core.triggers.fifty_percent_rule import FiftyPercentRule
from config import config

class TriggerValidator:
    """
    Valida y detecta todos los tipos de gatillos.
    
    TIPOS DE GATILLOS:
    
    REVERSIÓN (se operan al CIERRE de vela):
    - Engulfing
    - Tweezer
    - Morning/Evening Star
    - Fake Out
    
    CONTINUACIÓN (se operan al SUPERAR zona):
    - Pullback Perfecto
    - Pullback Largo
    - Pullback Corto
    """
    
    def __init__(self):
        self.engulfing = EngulfingDetector()
        self.tweezer = TweezerDetector()
        self.star = StarPatternDetector()
        self.fakeout = FakeoutDetector()
        self.pullback = PullbackDetector()
        self.fifty_percent = FiftyPercentRule()
    
    def find_trigger(
        self,
        candles: List[Candle],
        zone: TrendLine,
        expected_direction: Direction
    ) -> Optional[Trigger]:
        """
        Busca un gatillo válido en las velas dadas.
        """
        # Intentar cada detector
        detectors = [
            ('engulfing', self.engulfing),
            ('tweezer', self.tweezer),
            ('star', self.star),
            ('fakeout', self.fakeout),
            ('pullback', self.pullback),
        ]
        
        for name, detector in detectors:
            if name == 'pullback':
                # Pullback necesita la zona y dirección de breakout
                trigger = detector.detect(
                    candles, 
                    zone.price, 
                    expected_direction
                )
            elif name == 'fakeout':
                trigger = detector.detect(
                    candles[-1], 
                    zone.price, 
                    zone.line_type.value
                )
            else:
                trigger = detector.detect(candles, expected_direction)
            
            if trigger:
                # Validar regla del 50%
                fifty = self.fifty_percent.validate(
                    candles[-3:],
                    zone.price,
                    expected_direction,
                    zone.line_type.value
                )
                
                trigger.fifty_percent_valid = fifty['valid']
                trigger.fifty_percent_value = fifty['percentage']
                
                if fifty['valid']:
                    return trigger
        
        return None
    
    def get_entry_timing(self, trigger: Trigger) -> dict:
        """
        Determina el momento de entrada según tipo de gatillo.
        """
        REVERSAL_TYPES = [
            TriggerType.ENGULFING,
            TriggerType.TWEEZER,
            TriggerType.MORNING_STAR,
            TriggerType.EVENING_STAR,
            TriggerType.FAKE_OUT
        ]
        
        CONTINUATION_TYPES = [
            TriggerType.PULLBACK_PERFECT,
            TriggerType.PULLBACK_LONG,
            TriggerType.PULLBACK_SHORT
        ]
        
        if trigger.trigger_type in REVERSAL_TYPES:
            return {
                'timing': 'AT_CLOSE',
                'description': 'Entrar al cierre de la vela del patrón',
                'wait_for': 'Cierre de vela'
            }
        elif trigger.trigger_type in CONTINUATION_TYPES:
            return {
                'timing': 'ON_BREAKOUT',
                'description': 'Entrar cuando el precio supera la zona',
                'wait_for': 'Ruptura con cierre'
            }
        
        return {'timing': 'UNKNOWN'}
```

---

# PARTE 7: FASE 6 - MULTIFRAME Y CONVERGENCIAS {#parte-7-fase-6}

## 7.1 Reglas de Timeframe (core/multiframe/timeframe_rules.py)

```python
"""
Reglas de timeframe para gatillar.
"""
from config import config

class TimeframeRules:
    """
    Valida reglas de timeframe para gatillar líneas.
    
    REGLA: Una línea de TF mayor solo se puede gatillar en TF cercano.
    
    Línea de SEMANAL → gatillar en SEMANAL o DIARIO
    Línea de DIARIO → gatillar en DIARIO o 4H
    etc.
    """
    
    VALID_TRIGGER_TFS = {
        '1M': ['1M', '1w'],
        '1w': ['1w', '1d'],
        '1d': ['1d', '4h'],
        '4h': ['4h', '1h'],
        '1h': ['1h', '15m'],
        '15m': ['15m', '5m'],
        '5m': ['5m', '1m'],
    }
    
    INVESTMENT_VELOCITY = {
        'YEARS': {'analysis': '1M', 'trigger': '1w'},
        'MONTHS': {'analysis': '1w', 'trigger': '1d'},
        'WEEKS': {'analysis': '1d', 'trigger': '4h'},
        'DAYS': {'analysis': '4h', 'trigger': '1h'},
        'HOURS': {'analysis': '1h', 'trigger': '15m'},
        'INTRADAY': {'analysis': '15m', 'trigger': '5m'},
    }
    
    @classmethod
    def can_trigger(cls, line_tf: str, current_tf: str) -> bool:
        """Verifica si se puede gatillar la línea en el TF actual."""
        valid = cls.VALID_TRIGGER_TFS.get(line_tf, [])
        return current_tf in valid
    
    @classmethod
    def get_recommended_tfs(cls, holding_period: str) -> dict:
        """Obtiene TFs recomendados según período de holding."""
        return cls.INVESTMENT_VELOCITY.get(holding_period, cls.INVESTMENT_VELOCITY['WEEKS'])
```

## 7.2 Detector de Convergencias (core/filters/convergence.py)

```python
"""
Detecta convergencias de múltiples zonas.
"""
from typing import List, Dict
from data.models import TrendLine
from config import config

class ConvergenceDetector:
    """
    Detecta cuando 2+ zonas coinciden en el mismo precio.
    
    TIPOS DE CONVERGENCIA:
    1. Etapa 1 + Etapa 1 (diferentes frames) → MUY ALTA
    2. Etapa 1 + Etapa 2 → ALTA
    3. Múltiples Etapa 1 del mismo frame → ALTA
    4. Etapa 2 + Etapa 2 → MEDIA
    """
    
    def __init__(self):
        self.tolerance = config.filter.convergence_tolerance
    
    def detect(
        self, 
        zones: List[TrendLine], 
        current_price: float
    ) -> List[dict]:
        """
        Detecta convergencias cerca del precio actual.
        """
        # Filtrar zonas cercanas al precio
        nearby = []
        for zone in zones:
            if not zone.active:
                continue
            
            distance = abs(current_price - zone.price) / current_price
            if distance <= self.tolerance * 3:
                nearby.append(zone)
        
        # Buscar convergencias
        convergences = []
        processed = set()
        
        for i, zone1 in enumerate(nearby):
            if i in processed:
                continue
            
            converging = [zone1]
            
            for j, zone2 in enumerate(nearby[i+1:], i+1):
                if j in processed:
                    continue
                
                diff = abs(zone1.price - zone2.price) / zone1.price
                if diff <= self.tolerance:
                    converging.append(zone2)
                    processed.add(j)
            
            if len(converging) >= 2:
                convergences.append({
                    'zones': converging,
                    'count': len(converging),
                    'avg_price': sum(z.price for z in converging) / len(converging),
                    'strength': self._calculate_strength(converging)
                })
        
        return sorted(convergences, key=lambda x: x['strength'], reverse=True)
    
    def _calculate_strength(self, zones: List[TrendLine]) -> float:
        """Calcula fuerza de la convergencia."""
        strength = len(zones)
        
        TF_WEIGHTS = {
            '1M': 3.0, '1w': 2.5, '1d': 2.0, 
            '4h': 1.5, '1h': 1.0, '15m': 0.5
        }
        
        for zone in zones:
            if zone.confirmed:
                strength += 0.5
            strength += TF_WEIGHTS.get(zone.timeframe, 1.0)
        
        return strength
```

---

# PARTE 8: FASE 7 - FILTROS AVANZADOS {#parte-8-fase-7}

## 8.1 Divergencias (core/filters/divergence.py)

```python
"""
Detecta divergencias entre precio e indicadores.
"""
from typing import List, Optional
from data.models import Candle, SwingPoint
from config import config

class DivergenceDetector:
    """
    Detecta divergencias RSI.
    
    REGULAR (Reversión):
    - Alcista: Precio lower low, RSI higher low
    - Bajista: Precio higher high, RSI lower high
    
    OCULTA (Continuación):
    - Alcista: Precio higher low, RSI lower low
    - Bajista: Precio lower high, RSI higher high
    """
    
    def __init__(self):
        self.rsi_period = config.filter.rsi_period
        self.lookback = config.filter.divergence_lookback
    
    def calculate_rsi(self, candles: List[Candle]) -> List[float]:
        """Calcula RSI."""
        closes = [c.close for c in candles]
        
        if len(closes) < self.rsi_period + 1:
            return [50] * len(closes)
        
        gains = []
        losses = []
        
        for i in range(1, len(closes)):
            change = closes[i] - closes[i-1]
            gains.append(max(0, change))
            losses.append(max(0, -change))
        
        rsi_values = []
        
        for i in range(self.rsi_period, len(gains)):
            avg_gain = sum(gains[i-self.rsi_period:i]) / self.rsi_period
            avg_loss = sum(losses[i-self.rsi_period:i]) / self.rsi_period
            
            if avg_loss == 0:
                rsi = 100
            else:
                rs = avg_gain / avg_loss
                rsi = 100 - (100 / (1 + rs))
            
            rsi_values.append(rsi)
        
        return [50] * self.rsi_period + rsi_values
    
    def detect(self, candles: List[Candle]) -> Optional[dict]:
        """Detecta divergencias."""
        if len(candles) < self.lookback:
            return None
        
        recent = candles[-self.lookback:]
        rsi = self.calculate_rsi(recent)
        
        # Encontrar swings
        price_highs = self._find_swing_highs(recent)
        price_lows = self._find_swing_lows(recent)
        
        # Buscar divergencias
        # Regular bajista
        if len(price_highs) >= 2:
            h1, h2 = price_highs[-2], price_highs[-1]
            if h2['price'] > h1['price']:  # Higher high en precio
                rsi1 = rsi[h1['idx']] if h1['idx'] < len(rsi) else 50
                rsi2 = rsi[h2['idx']] if h2['idx'] < len(rsi) else 50
                if rsi2 < rsi1:  # Lower high en RSI
                    return {
                        'type': 'REGULAR_BEARISH',
                        'signal': 'SELL',
                        'description': 'Precio HH, RSI LH',
                        'strength': self._calc_strength(h1['price'], h2['price'], rsi1, rsi2)
                    }
        
        # Regular alcista
        if len(price_lows) >= 2:
            l1, l2 = price_lows[-2], price_lows[-1]
            if l2['price'] < l1['price']:  # Lower low en precio
                rsi1 = rsi[l1['idx']] if l1['idx'] < len(rsi) else 50
                rsi2 = rsi[l2['idx']] if l2['idx'] < len(rsi) else 50
                if rsi2 > rsi1:  # Higher low en RSI
                    return {
                        'type': 'REGULAR_BULLISH',
                        'signal': 'BUY',
                        'description': 'Precio LL, RSI HL',
                        'strength': self._calc_strength(l1['price'], l2['price'], rsi1, rsi2)
                    }
        
        # Oculta alcista
        if len(price_lows) >= 2:
            l1, l2 = price_lows[-2], price_lows[-1]
            if l2['price'] > l1['price']:  # Higher low en precio
                rsi1 = rsi[l1['idx']] if l1['idx'] < len(rsi) else 50
                rsi2 = rsi[l2['idx']] if l2['idx'] < len(rsi) else 50
                if rsi2 < rsi1:  # Lower low en RSI
                    return {
                        'type': 'HIDDEN_BULLISH',
                        'signal': 'BUY_CONTINUATION',
                        'description': 'Precio HL, RSI LL'
                    }
        
        return None
    
    def _find_swing_highs(self, candles: List[Candle], window: int = 5) -> List[dict]:
        """Encuentra máximos locales."""
        highs = []
        for i in range(window, len(candles) - window):
            is_high = all(
                candles[j].high <= candles[i].high 
                for j in range(i-window, i+window+1) if j != i
            )
            if is_high:
                highs.append({'idx': i, 'price': candles[i].high})
        return highs
    
    def _find_swing_lows(self, candles: List[Candle], window: int = 5) -> List[dict]:
        """Encuentra mínimos locales."""
        lows = []
        for i in range(window, len(candles) - window):
            is_low = all(
                candles[j].low >= candles[i].low 
                for j in range(i-window, i+window+1) if j != i
            )
            if is_low:
                lows.append({'idx': i, 'price': candles[i].low})
        return lows
    
    def _calc_strength(self, p1, p2, r1, r2) -> float:
        """Calcula fuerza de divergencia."""
        price_change = abs(p2 - p1) / p1
        rsi_change = abs(r2 - r1) / max(r1, 1)
        return min(1.0, (price_change + rsi_change) * 5)
```

## 8.2 Ondas de Elliott (core/filters/elliott.py)

```python
"""
Detector de Ondas de Elliott (versión simplificada).
"""
from typing import List, Optional
from data.models import SwingPoint, Direction

class ElliottWaveDetector:
    """
    Detecta posición en ciclo de Elliott.
    
    ONDAS IMPULSIVAS: 1-2-3-4-5
    ONDAS CORRECTIVAS: A-B-C
    
    REGLAS:
    - Onda 2 no retrocede más del 100% de onda 1
    - Onda 3 no es la más corta
    - Onda 4 no solapa con onda 1
    """
    
    def analyze(self, swings: List[SwingPoint]) -> dict:
        """Analiza posición en Elliott."""
        if len(swings) < 5:
            return {'position': 'INSUFFICIENT_DATA'}
        
        # Intentar identificar estructura impulsiva
        impulse = self._try_impulse(swings)
        if impulse['valid']:
            return {
                'structure': 'IMPULSE',
                'current_wave': impulse['wave'],
                'completion': impulse['completion'],
                'next_expected': impulse['next']
            }
        
        # Intentar correctiva
        corrective = self._try_corrective(swings)
        if corrective['valid']:
            return {
                'structure': 'CORRECTIVE',
                'current_wave': corrective['wave'],
                'next_expected': corrective['next']
            }
        
        return {'position': 'UNCLEAR'}
    
    def _try_impulse(self, swings: List[SwingPoint]) -> dict:
        """Intenta identificar estructura 1-2-3-4-5."""
        # Tomar últimos swings relevantes
        recent = swings[-9:]
        
        # Necesitamos alternar high/low
        highs = [s for s in recent if s.swing_type == 'HIGH']
        lows = [s for s in recent if s.swing_type == 'LOW']
        
        if len(highs) < 2 or len(lows) < 2:
            return {'valid': False}
        
        # Simplificado: buscar estructura de higher highs y higher lows
        # para impulso alcista
        if len(highs) >= 3 and len(lows) >= 2:
            # Verificar tendencia alcista
            hh = all(highs[i].price > highs[i-1].price for i in range(1, len(highs)))
            hl = all(lows[i].price > lows[i-1].price for i in range(1, len(lows)))
            
            if hh and hl:
                # Estimar onda actual
                wave_count = len(highs)
                if wave_count >= 3:
                    return {
                        'valid': True,
                        'wave': '5' if wave_count >= 3 else '3',
                        'completion': min(1.0, wave_count / 3),
                        'next': 'CORRECTION' if wave_count >= 3 else 'WAVE_' + str(wave_count + 1)
                    }
        
        return {'valid': False}
    
    def _try_corrective(self, swings: List[SwingPoint]) -> dict:
        """Intenta identificar estructura A-B-C."""
        recent = swings[-5:]
        
        if len(recent) < 3:
            return {'valid': False}
        
        # Buscar estructura correctiva simple
        highs = [s for s in recent if s.swing_type == 'HIGH']
        lows = [s for s in recent if s.swing_type == 'LOW']
        
        if len(highs) >= 1 and len(lows) >= 2:
            # Verificar lower highs y lower lows (corrección bajista)
            if lows[-1].price < lows[-2].price:
                return {
                    'valid': True,
                    'wave': 'C',
                    'next': 'NEW_IMPULSE'
                }
        
        return {'valid': False}
```

---

# PARTE 9: FASE 8 - BACKTESTING ENGINE {#parte-9-fase-8}

## 9.1 Motor de Backtesting (backtest/backtest_engine.py)

```python
"""
Motor de backtesting para validar estrategia.
"""
from typing import List, Dict, Optional
from dataclasses import dataclass, field
from datetime import datetime
from data.models import Candle, Signal, Direction
from core.engine import FortisEngine
from config import config

@dataclass
class Trade:
    """Representa un trade ejecutado."""
    id: str
    symbol: str
    timeframe: str
    direction: Direction
    entry_price: float
    stop_loss: float
    take_profit: float
    entry_time: datetime
    exit_time: datetime = None
    exit_price: float = 0
    exit_reason: str = ""
    pnl: float = 0
    pnl_percent: float = 0
    is_winner: bool = False

@dataclass
class BacktestResult:
    """Resultados del backtest."""
    # Totales
    total_trades: int = 0
    winners: int = 0
    losers: int = 0
    
    # Ratios
    win_rate: float = 0
    avg_win: float = 0
    avg_loss: float = 0
    profit_factor: float = 0
    
    # Retornos
    total_pnl: float = 0
    total_pnl_percent: float = 0
    max_drawdown: float = 0
    
    # Por filtro
    trades_by_filter: Dict[str, int] = field(default_factory=dict)
    win_rate_by_filter: Dict[str, float] = field(default_factory=dict)
    
    # Lista de trades
    trades: List[Trade] = field(default_factory=list)


class BacktestEngine:
    """
    Motor de backtesting.
    
    Simula trades históricos para validar la estrategia.
    """
    
    def __init__(self, initial_capital: float = 10000):
        self.initial_capital = initial_capital
        self.capital = initial_capital
        self.engine = FortisEngine()
        self.trades: List[Trade] = []
        self.open_trades: List[Trade] = []
    
    def run(
        self,
        candles: List[Candle],
        symbol: str,
        timeframe: str
    ) -> BacktestResult:
        """
        Ejecuta backtest sobre datos históricos.
        """
        self.trades = []
        self.open_trades = []
        self.capital = self.initial_capital
        
        # Procesar vela por vela
        for i in range(50, len(candles)):  # Empezar después de warmup
            current_candles = candles[:i+1]
            current = candles[i]
            
            # Verificar trades abiertos
            self._check_open_trades(current)
            
            # Buscar nuevas señales
            if len(self.open_trades) < config.risk.max_concurrent_trades:
                signal = self.engine.analyze(current_candles, symbol, timeframe)
                
                if signal and signal.is_valid:
                    self._open_trade(signal, current)
        
        # Cerrar trades restantes
        for trade in self.open_trades:
            self._close_trade(trade, candles[-1].close, candles[-1].timestamp, 'END_OF_DATA')
        
        return self._calculate_results()
    
    def _check_open_trades(self, candle: Candle):
        """Verifica stops y targets de trades abiertos."""
        for trade in self.open_trades[:]:  # Copia para modificar durante iteración
            if trade.direction == Direction.BULLISH:
                # Stop loss
                if candle.low <= trade.stop_loss:
                    self._close_trade(trade, trade.stop_loss, candle.timestamp, 'STOP_LOSS')
                # Take profit
                elif candle.high >= trade.take_profit:
                    self._close_trade(trade, trade.take_profit, candle.timestamp, 'TAKE_PROFIT')
            else:
                # Short
                if candle.high >= trade.stop_loss:
                    self._close_trade(trade, trade.stop_loss, candle.timestamp, 'STOP_LOSS')
                elif candle.low <= trade.take_profit:
                    self._close_trade(trade, trade.take_profit, candle.timestamp, 'TAKE_PROFIT')
    
    def _open_trade(self, signal: Signal, candle: Candle):
        """Abre un nuevo trade."""
        trade = Trade(
            id=f"trade_{len(self.trades) + 1}",
            symbol=signal.symbol,
            timeframe=signal.timeframe,
            direction=signal.direction,
            entry_price=signal.entry_price,
            stop_loss=signal.stop_loss,
            take_profit=signal.tp1,  # Usar TP1 por defecto
            entry_time=candle.timestamp
        )
        
        self.open_trades.append(trade)
        self.trades.append(trade)
    
    def _close_trade(self, trade: Trade, exit_price: float, exit_time: datetime, reason: str):
        """Cierra un trade."""
        trade.exit_price = exit_price
        trade.exit_time = exit_time
        trade.exit_reason = reason
        
        # Calcular PnL
        if trade.direction == Direction.BULLISH:
            trade.pnl = exit_price - trade.entry_price
        else:
            trade.pnl = trade.entry_price - exit_price
        
        trade.pnl_percent = trade.pnl / trade.entry_price * 100
        trade.is_winner = trade.pnl > 0
        
        # Actualizar capital
        position_size = self.capital * (config.risk.risk_per_trade_percent / 100)
        self.capital += position_size * (trade.pnl_percent / 100)
        
        # Remover de abiertos
        if trade in self.open_trades:
            self.open_trades.remove(trade)
    
    def _calculate_results(self) -> BacktestResult:
        """Calcula métricas del backtest."""
        result = BacktestResult()
        result.trades = self.trades
        result.total_trades = len(self.trades)
        
        if result.total_trades == 0:
            return result
        
        # Conteos
        result.winners = sum(1 for t in self.trades if t.is_winner)
        result.losers = result.total_trades - result.winners
        
        # Win rate
        result.win_rate = result.winners / result.total_trades * 100
        
        # Promedios
        wins = [t.pnl_percent for t in self.trades if t.is_winner]
        losses = [t.pnl_percent for t in self.trades if not t.is_winner]
        
        result.avg_win = sum(wins) / len(wins) if wins else 0
        result.avg_loss = sum(losses) / len(losses) if losses else 0
        
        # Profit factor
        total_wins = sum(wins) if wins else 0
        total_losses = abs(sum(losses)) if losses else 1
        result.profit_factor = total_wins / total_losses if total_losses > 0 else 0
        
        # PnL total
        result.total_pnl = self.capital - self.initial_capital
        result.total_pnl_percent = result.total_pnl / self.initial_capital * 100
        
        # Drawdown
        result.max_drawdown = self._calculate_max_drawdown()
        
        return result
    
    def _calculate_max_drawdown(self) -> float:
        """Calcula máximo drawdown."""
        if not self.trades:
            return 0
        
        capital = self.initial_capital
        peak = capital
        max_dd = 0
        
        for trade in self.trades:
            position_size = capital * (config.risk.risk_per_trade_percent / 100)
            capital += position_size * (trade.pnl_percent / 100)
            
            if capital > peak:
                peak = capital
            
            dd = (peak - capital) / peak * 100
            max_dd = max(max_dd, dd)
        
        return max_dd
```

---

# PARTE 10: FASE 9 - ALERTAS TELEGRAM {#parte-10-fase-9}

## 10.1 Bot de Telegram (alerts/telegram_bot.py)

```python
"""
Bot de Telegram para alertas.
"""
import asyncio
from telegram import Bot
from telegram.error import TelegramError
from loguru import logger
from config import config

class TelegramAlertBot:
    """Bot para enviar alertas de trading."""
    
    def __init__(self):
        self.bot = Bot(token=config.telegram.bot_token)
        self.chat_id = config.telegram.chat_id
        self.enabled = config.telegram.enabled
    
    async def send_signal(self, signal) -> bool:
        """Envía señal de trading."""
        if not self.enabled:
            logger.info("Telegram disabled, skipping alert")
            return False
        
        try:
            message = self._format_signal(signal)
            await self.bot.send_message(
                chat_id=self.chat_id,
                text=message,
                parse_mode='Markdown'
            )
            logger.info(f"Alert sent: {signal.symbol} {signal.direction}")
            return True
        
        except TelegramError as e:
            logger.error(f"Telegram error: {e}")
            return False
    
    def _format_signal(self, signal) -> str:
        """Formatea señal para Telegram."""
        emoji = "🟢" if signal.direction.value == 'BULLISH' else "🔴"
        
        msg = f"""
{emoji} *SEÑAL FORTIS - {signal.symbol} {signal.timeframe}*

📊 *SETUP:*
• Dirección: {signal.direction.value}
• Tipo: {signal.signal_type.value}
• Zona: {signal.zone_type}
• Gatillo: {signal.trigger.trigger_type.value if signal.trigger else 'N/A'}
• Regla 50%: {'✅' if signal.trigger and signal.trigger.fifty_percent_valid else '❌'}

📍 *NIVELES:*
• Entrada: ${signal.entry_price:,.2f}
• Stop Loss: ${signal.stop_loss:,.2f} ({signal.risk_percent:.1f}%)
• TP1: ${signal.tp1:,.2f}
• TP2: ${signal.tp2:,.2f}
• TP3: ${signal.tp3:,.2f}

📈 *MÉTRICAS:*
• Ratio: {signal.ratio:.2f}:1
• Convergencias: {signal.convergence_count}
• Divergencia: {signal.divergence or 'Ninguna'}

✅ *Filtros: {', '.join(signal.filters_passed[:3])}...*
"""
        return msg
    
    async def send_message(self, text: str) -> bool:
        """Envía mensaje genérico."""
        if not self.enabled:
            return False
        
        try:
            await self.bot.send_message(
                chat_id=self.chat_id,
                text=text,
                parse_mode='Markdown'
            )
            return True
        except TelegramError as e:
            logger.error(f"Telegram error: {e}")
            return False
```

---

# PARTE 11: FASE 10 - INTEGRACIÓN Y DEPLOY {#parte-11-fase-10}

## 11.1 Motor Principal (core/engine.py)

```python
"""
Motor principal que integra todos los componentes.
"""
from typing import List, Optional
from data.models import Candle, Signal, Direction
from core.structures.swing_detector import SwingDetector
from core.structures.movement_detector import MovementDetector
from core.structures.box_detector import BoxDetector, BoxAccelerationAnalyzer
from core.structures.checkpoint_manager import CheckpointManager
from core.stage1.pivot_detector import PivotDetector
from core.stage1.line_manager import LineManager
from core.stage2.pattern_manager import Stage2Manager
from core.triggers.trigger_validator import TriggerValidator
from core.filters.divergence import DivergenceDetector
from core.filters.convergence import ConvergenceDetector
from core.multiframe.timeframe_rules import TimeframeRules
from core.risk.stop_loss import StopLossCalculator
from core.risk.take_profit import TakeProfitCalculator
from config import config
from datetime import datetime
import uuid

class FortisEngine:
    """Motor principal del sistema Fortis."""
    
    def __init__(self):
        # Estructuras
        self.swing_detector = SwingDetector()
        self.movement_detector = MovementDetector()
        self.box_detector = BoxDetector()
        self.box_analyzer = BoxAccelerationAnalyzer()
        self.checkpoint_manager = CheckpointManager()
        
        # Etapa 1
        self.pivot_detector = PivotDetector()
        self.line_manager = LineManager()
        
        # Etapa 2
        self.stage2_manager = Stage2Manager()
        
        # Gatillos
        self.trigger_validator = TriggerValidator()
        
        # Filtros
        self.divergence_detector = DivergenceDetector()
        self.convergence_detector = ConvergenceDetector()
        
        # Riesgo
        self.stop_calculator = StopLossCalculator()
        self.tp_calculator = TakeProfitCalculator()
    
    def analyze(
        self,
        candles: List[Candle],
        symbol: str,
        timeframe: str
    ) -> Optional[Signal]:
        """
        Análisis completo para generar señal.
        """
        if len(candles) < 50:
            return None
        
        current = candles[-1]
        
        # 1. Detectar estructuras
        swings = self.swing_detector.detect_swings(candles)
        movements = self.movement_detector.detect_all_movements(candles)
        boxes = self.box_detector.detect_all_boxes(movements)
        
        # 2. Detectar pivotes y actualizar líneas
        pivots = self.pivot_detector.detect_pivots(candles)
        for pivot in pivots[-5:]:  # Últimos pivotes
            existing = self.line_manager.get_lines_near_price(pivot.price)
            if not existing:
                self.line_manager.create_line_from_pivot(pivot)
        
        # 3. Procesar precio contra líneas
        self.line_manager.process_price_at_lines(current)
        
        # 4. Obtener zonas activas
        active_zones = self.line_manager.get_active_lines()
        if config.filter.confirmed_lines_only:
            active_zones = self.line_manager.get_confirmed_lines()
        
        if not active_zones:
            return None
        
        # 5. Buscar zonas cercanas al precio
        nearby_zones = self.line_manager.get_lines_near_price(
            current.close, 
            config.structure.zone_tolerance
        )
        
        if not nearby_zones:
            return None
        
        # 6. Para cada zona, intentar encontrar gatillo
        for zone in nearby_zones:
            # Validar timeframe
            if not TimeframeRules.can_trigger(zone.timeframe or timeframe, timeframe):
                continue
            
            # Determinar dirección esperada
            expected_dir = Direction.BULLISH if zone.line_type.value == 'SUPPORT' else Direction.BEARISH
            
            # Buscar gatillo
            trigger = self.trigger_validator.find_trigger(
                candles[-10:], zone, expected_dir
            )
            
            if not trigger or not trigger.fifty_percent_valid:
                continue
            
            # Calcular niveles
            stop_info = self.stop_calculator.calculate(
                current.close, expected_dir, candles[-5:], zone
            )
            
            tp_info = self.tp_calculator.calculate(
                current.close, stop_info['stop_loss'], expected_dir, active_zones
            )
            
            # Calcular ratio
            risk = abs(current.close - stop_info['stop_loss'])
            reward = abs(tp_info['tp_zone'] - current.close)
            ratio = reward / risk if risk > 0 else 0
            
            if ratio < config.risk.min_ratio:
                continue
            
            # Obtener contexto
            box_state = self.box_analyzer.analyze(boxes)
            convergences = self.convergence_detector.detect(active_zones, current.close)
            divergence = self.divergence_detector.detect(candles)
            
            # Crear señal
            signal = Signal(
                id=str(uuid.uuid4())[:8],
                symbol=symbol,
                timeframe=timeframe,
                timestamp=current.timestamp,
                direction=expected_dir,
                signal_type=trigger.signal_type,
                zone=zone,
                zone_type=f"STAGE1_{zone.line_type.value}",
                trigger=trigger,
                entry_price=current.close,
                stop_loss=stop_info['stop_loss'],
                tp1=tp_info['tp1'],
                tp2=tp_info['tp2'],
                tp3=tp_info['tp3'],
                tp_zone=tp_info['tp_zone'],
                risk_percent=stop_info['risk_percent'],
                ratio=ratio,
                boxes_state=box_state.get('state', 'NEUTRAL'),
                convergence_count=len(convergences),
                divergence=divergence.get('type') if divergence else None,
                filters_passed=self._get_passed_filters(trigger, convergences, divergence),
                is_valid=True
            )
            
            return signal
        
        return None
    
    def _get_passed_filters(self, trigger, convergences, divergence) -> List[str]:
        """Lista filtros que pasó la señal."""
        passed = [
            'Zona activa',
            'Gatillo válido',
            'Regla 50%',
            'Ratio >= 1:1'
        ]
        
        if convergences:
            passed.append(f"Convergencia ({len(convergences)} zonas)")
        
        if divergence:
            passed.append(f"Divergencia: {divergence.get('type', 'N/A')}")
        
        return passed
```

## 11.2 Main Entry Point (main.py)

```python
"""
Punto de entrada principal del bot Fortis.
"""
import asyncio
from datetime import datetime
from loguru import logger

from data.data_fetcher import DataFetcher
from core.engine import FortisEngine
from alerts.telegram_bot import TelegramAlertBot
from backtest.backtest_engine import BacktestEngine
from config import config

# Configurar logging
logger.add(
    config.log_file,
    rotation="10 MB",
    level=config.log_level
)

async def run_scanner():
    """Ejecuta el escáner en tiempo real."""
    fetcher = DataFetcher()
    engine = FortisEngine()
    telegram = TelegramAlertBot()
    
    logger.info("Starting Fortis Bot scanner...")
    await telegram.send_message("🤖 *Fortis Bot iniciado*")
    
    while True:
        try:
            for symbol in config.trading.symbols:
                for tf in config.trading.timeframes:
                    # Obtener datos actualizados
                    candles = fetcher.get_candles(symbol, tf)
                    
                    if not candles:
                        continue
                    
                    # Analizar
                    signal = engine.analyze(candles, symbol, tf)
                    
                    if signal and signal.is_valid:
                        logger.info(f"Signal found: {symbol} {tf} {signal.direction}")
                        await telegram.send_signal(signal)
            
            # Esperar antes del siguiente ciclo
            await asyncio.sleep(60)  # 1 minuto
        
        except Exception as e:
            logger.error(f"Scanner error: {e}")
            await asyncio.sleep(60)

def run_backtest(symbol: str, timeframe: str):
    """Ejecuta backtest para un símbolo."""
    logger.info(f"Running backtest for {symbol} {timeframe}...")
    
    fetcher = DataFetcher()
    candles = fetcher.get_candles(symbol, timeframe)
    
    bt = BacktestEngine()
    result = bt.run(candles, symbol, timeframe)
    
    logger.info(f"""
    === BACKTEST RESULTS ===
    Symbol: {symbol} {timeframe}
    Total Trades: {result.total_trades}
    Win Rate: {result.win_rate:.1f}%
    Profit Factor: {result.profit_factor:.2f}
    Total PnL: {result.total_pnl_percent:.1f}%
    Max Drawdown: {result.max_drawdown:.1f}%
    ========================
    """)
    
    return result

if __name__ == "__main__":
    import sys
    
    if len(sys.argv) > 1 and sys.argv[1] == "backtest":
        symbol = sys.argv[2] if len(sys.argv) > 2 else "BTCUSDT"
        tf = sys.argv[3] if len(sys.argv) > 3 else "4h"
        run_backtest(symbol, tf)
    else:
        asyncio.run(run_scanner())
```

---

# PARTE 12: TESTING Y VALIDACIÓN {#parte-12-testing}

## 12.1 Tests de Estructuras (tests/test_structures.py)

```python
"""
Tests para detectores de estructuras.
"""
import pytest
from datetime import datetime
from data.models import Candle, Direction
from core.structures.swing_detector import SwingDetector
from core.structures.movement_detector import MovementDetector
from core.structures.box_detector import BoxDetector

class TestSwingDetector:
    def test_detect_swing_high(self):
        candles = [
            Candle(datetime.now(), 100, 105, 99, 102, 1000, i)
            for i in range(20)
        ]
        # Crear un máximo claro en posición 10
        candles[10] = Candle(datetime.now(), 100, 115, 99, 110, 1000, 10)
        
        detector = SwingDetector(lookback=3)
        swings = detector.detect_swings(candles)
        
        highs = [s for s in swings if s.swing_type == 'HIGH']
        assert any(s.idx == 10 for s in highs)
    
    def test_detect_swing_low(self):
        candles = [
            Candle(datetime.now(), 100, 105, 99, 102, 1000, i)
            for i in range(20)
        ]
        # Crear un mínimo claro en posición 10
        candles[10] = Candle(datetime.now(), 100, 105, 85, 90, 1000, 10)
        
        detector = SwingDetector(lookback=3)
        swings = detector.detect_swings(candles)
        
        lows = [s for s in swings if s.swing_type == 'LOW']
        assert any(s.idx == 10 for s in lows)

class TestMovementDetector:
    def test_detect_bullish_movement(self):
        candles = [
            Candle(datetime.now(), 100 + i*2, 102 + i*2, 99 + i*2, 101 + i*2, 1000, i)
            for i in range(10)
        ]
        
        detector = MovementDetector()
        movements = detector.detect_all_movements(candles)
        
        assert len(movements) >= 1
        assert movements[0].direction == Direction.BULLISH
    
    def test_detect_direction_change(self):
        # Crear movimiento alcista seguido de bajista
        candles = []
        # Alcista
        for i in range(5):
            candles.append(Candle(datetime.now(), 100+i*2, 102+i*2, 99+i*2, 101+i*2, 1000, i))
        # Bajista
        for i in range(5, 10):
            candles.append(Candle(datetime.now(), 110-i*2, 112-i*2, 109-i*2, 111-i*2, 1000, i))
        
        detector = MovementDetector()
        movements = detector.detect_all_movements(candles)
        
        assert len(movements) >= 2
```

---

# RESUMEN DE IMPLEMENTACIÓN

## Orden de Implementación Recomendado

1. **Fase 1: Infraestructura** (1-2 días)
   - Modelos de datos
   - Cliente Binance
   - Cache SQLite
   - Data Fetcher

2. **Fase 2: Estructuras** (2-3 días)
   - Swing Detector
   - Movement Detector
   - Box Detector
   - Impulse Detector
   - Checkpoint Manager

3. **Fase 3: Etapa 1** (2-3 días)
   - Pivot Detector
   - Line Manager (regla 1-2-3-4)
   - Líneas inclinadas
   - Reaction Analyzer

4. **Fase 4: Etapa 2** (2 días)
   - Double Patterns
   - Head & Shoulders
   - Pattern Manager

5. **Fase 5: Gatillos** (2 días)
   - Regla del 50%
   - Todos los detectores
   - Trigger Validator

6. **Fase 6: Multiframe** (1 día)
   - Timeframe Rules
   - Convergence Detector

7. **Fase 7: Filtros** (2 días)
   - Divergencias
   - Elliott (simplificado)

8. **Fase 8: Backtesting** (2 días)
   - Backtest Engine
   - Métricas

9. **Fase 9: Alertas** (1 día)
   - Telegram Bot
   - Signal Formatter

10. **Fase 10: Integración** (2 días)
    - Engine principal
    - Main entry point
    - Deploy

## Total Estimado: 17-21 días

---

**FIN DEL DOCUMENTO DE IMPLEMENTACIÓN v2.0**

*Este documento contiene todas las instrucciones necesarias para que Claude Code implemente el bot Fortis completo.*
