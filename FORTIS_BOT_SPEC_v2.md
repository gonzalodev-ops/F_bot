# 📋 FORTIS BOT - Especificación Técnica Completa v2.0

## Documento de Requerimientos del Proyecto

**Versión:** 2.0  
**Fecha:** 2026-01-16  
**Propósito:** Especificación técnica COMPLETA para construcción de bot de backtesting y alertas basado en el Sistema de Trading Fortis

---

# PARTE 1: VISIÓN GENERAL DEL PROYECTO

## 1.1 Objetivo
Desarrollar un bot automatizado que:
1. Analice datos históricos de criptomonedas usando TODAS las reglas del Sistema Fortis
2. Genere señales de trading con criterios explícitos y validados
3. Ejecute backtesting para validar la estrategia
4. Envíe alertas vía Telegram con información detallada
5. Integre filtros de Elliott y Divergencias para mayor precisión

## 1.2 Alcance Técnico
- **Fuente de datos:** API de Binance (OHLCV)
- **Activos objetivo:** BTCUSDT, SOLUSDT, SUIUSDT, ETHUSDT, ZECUSDT
- **Timeframes:** Mensual (1M), Semanal (1w), Diario (1d), 4 Horas (4h), 1 Hora (1h), 15 Minutos (15m)
- **Histórico:** 5 años de datos
- **Hosting objetivo:** Cloud (~$5/mes)

## 1.3 Arquitectura del Sistema

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         FORTIS BOT v2.0                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────┐     ┌──────────────┐     ┌─────────────────────┐      │
│  │   BINANCE   │────▶│  DATA LAYER  │────▶│   CACHE (SQLite)    │      │
│  │     API     │     │              │     │                     │      │
│  └─────────────┘     └──────────────┘     └─────────────────────┘      │
│                              │                                          │
│                              ▼                                          │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │                      FORTIS ENGINE                                │  │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐  ┌────────────┐ │  │
│  │  │ Structure  │  │  Stage 1   │  │  Stage 2   │  │  Triggers  │ │  │
│  │  │ Detector   │──│  Detector  │──│  Detector  │──│  Detector  │ │  │
│  │  └────────────┘  └────────────┘  └────────────┘  └────────────┘ │  │
│  │         │              │              │               │          │  │
│  │         ▼              ▼              ▼               ▼          │  │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐  ┌────────────┐ │  │
│  │  │   Elliott  │  │ Divergence │  │Convergence │  │  Context   │ │  │
│  │  │  Detector  │  │  Detector  │  │  Detector  │  │  Manager   │ │  │
│  │  └────────────┘  └────────────┘  └────────────┘  └────────────┘ │  │
│  │                         │                                        │  │
│  │                         ▼                                        │  │
│  │  ┌──────────────────────────────────────────────────────────┐   │  │
│  │  │              SIGNAL VALIDATOR (LA TRINIDAD)               │   │  │
│  │  │  • Zona de trabajo válida (Etapa 1 o Etapa 2)            │   │  │
│  │  │  • Gatillo válido (con regla del 50%)                    │   │  │
│  │  │  • Ratio >= 1:1                                          │   │  │
│  │  │  • Validación de timeframe para gatillo                  │   │  │
│  │  │  • Filtros opcionales: Elliott, Divergencias, Tendencia  │   │  │
│  │  └──────────────────────────────────────────────────────────┘   │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌─────────────────┐     ┌──────────────────────────────────────┐      │
│  │    BACKTEST     │     │         TELEGRAM ALERTS              │      │
│  │    ENGINE       │     │                                      │      │
│  └─────────────────┘     └──────────────────────────────────────┘      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

# PARTE 2: LA TRINIDAD - REQUISITOS OBLIGATORIOS

## ⚠️ REGLA CARDINAL
Para que una operación sea VÁLIDA, deben cumplirse **LOS 3 REQUISITOS**. No 2 de 3, sino **3 de 3**.

```
┌─────────────────────────────────────────────────────────────────┐
│              LOS 3 REQUISITOS OBLIGATORIOS                      │
├─────────────────────────────────────────────────────────────────┤
│  1. ZONA DE TRABAJO VÁLIDA                                      │
│     → Etapa 1: Líneas horizontales/inclinadas CONFIRMADAS       │
│     → Etapa 2: Patrones chartistas con pullback                 │
│     → Checkpoints                                               │
│     → DEBE estar en timeframe válido para gatillar              │
│                                                                 │
│  2. GATILLO VÁLIDO                                              │
│     → Patrón de velas en la zona de influencia                  │
│     → Regla del 50%: Al menos 50% del patrón a favor            │
│     → Reversión: Opera al CIERRE de vela                        │
│     → Continuación: Opera al SUPERAR la zona                    │
│                                                                 │
│  3. RATIO MÍNIMO 1:1                                            │
│     → Risk/Reward >= 1.0                                        │
│     → TP apunta a siguiente zona ACTIVA                         │
│     → Si ratio < 1, es "ratio negativo" = NO OPERAR             │
└─────────────────────────────────────────────────────────────────┘
```

## 2.1 Implementación de La Trinidad

```python
def is_valid_operation(zone, trigger, ratio, line_tf, trigger_tf):
    """
    TODOS los requisitos deben cumplirse.
    Si falta alguno, la operación NO ES VÁLIDA.
    """
    # Requisito 1: Zona de trabajo válida
    if zone is None:
        return False, "Sin zona de trabajo"
    if not zone.is_active:
        return False, "Zona eliminada o inactiva"
    if zone.zone_type == 'STAGE1' and not zone.confirmed:
        return False, "Línea de Etapa 1 no confirmada"
    
    # Validar timeframe permitido para gatillar
    if not can_trigger_in_timeframe(line_tf, trigger_tf):
        return False, f"No se puede gatillar línea de {line_tf} en {trigger_tf}"
    
    # Requisito 2: Gatillo válido
    if trigger is None:
        return False, "Sin gatillo válido"
    if not trigger.passes_50_percent_rule:
        return False, "Gatillo no cumple regla del 50%"
    
    # Requisito 3: Ratio mínimo
    if ratio < 1.0:
        return False, f"Ratio negativo: {ratio:.2f}"
    
    return True, "Operación válida"
```

---

# PARTE 3: ESTRUCTURAS DEL PRECIO

## 3.1 Jerarquía de Estructuras

```
RANGO (una vela)
    ↓
MOVIMIENTO (sucesión de rangos en misma dirección)
    ↓
IMPULSO (2+ movimientos en misma dirección con estructura zig-zag)
    ↓
TENDENCIA (sucesión de impulsos)
```

## 3.2 Definiciones Técnicas Detalladas

### RANGO
- **Definición:** Máximo y mínimo de UNA sola vela
- **Cálculo:** `rango = high - low`
- **Uso:** Detectar si se frena o rompe una caja
- **Importancia:** Es el SEXTO dato más importante de la vela (más que OHLC para estructuras)

```python
@dataclass
class Candle:
    timestamp: datetime
    open: float
    high: float
    low: float
    close: float
    volume: float
    
    @property
    def range_size(self) -> float:
        """El rango es el dato MÁS IMPORTANTE para estructuras"""
        return self.high - self.low
    
    @property
    def is_bullish(self) -> bool:
        return self.close > self.open
    
    @property
    def is_bearish(self) -> bool:
        return self.close < self.open
    
    @property
    def body_size(self) -> float:
        return abs(self.close - self.open)
    
    @property
    def upper_wick(self) -> float:
        return self.high - max(self.open, self.close)
    
    @property
    def lower_wick(self) -> float:
        return min(self.open, self.close) - self.low
```

### MOVIMIENTO
- **Definición:** Sucesión de rangos en la MISMA dirección
- **Inicio:** Cuando un rango aporta información en una nueva dirección
- **Continuación:** Mientras cada nuevo rango aporte información en la misma dirección
- **Fin:** Cuando una vela rompe el rango en dirección contraria

```python
class MovementDetector:
    def __init__(self):
        self.current_movement = None
        self.movements = []
    
    def process_candle(self, candle: Candle, previous_candle: Candle) -> Optional[Movement]:
        """
        Detecta si el nuevo rango aporta información o es ruido.
        RUIDO = cuando el rango de la nueva vela está DENTRO del rango anterior
        """
        if previous_candle is None:
            self.current_movement = Movement(
                start_idx=0,
                start_price=candle.low if candle.is_bullish else candle.high,
                direction='BULLISH' if candle.is_bullish else 'BEARISH'
            )
            return None
        
        # ¿El nuevo rango aporta información?
        breaks_high = candle.high > previous_candle.high
        breaks_low = candle.low < previous_candle.low
        
        # Si no rompe ningún extremo, es RUIDO - ignorar
        if not breaks_high and not breaks_low:
            return None
        
        # Determinar dirección del aporte
        if self.current_movement.direction == 'BULLISH':
            if breaks_high and not breaks_low:
                # Continúa alcista - extender movimiento
                self.current_movement.extend(candle)
                return None
            elif breaks_low:
                # Rompe en contra - finaliza movimiento, inicia nuevo
                completed = self.current_movement.complete(candle)
                self.movements.append(completed)
                self.current_movement = Movement(
                    start_idx=candle.idx,
                    start_price=candle.high,
                    direction='BEARISH'
                )
                return completed
        else:  # BEARISH
            if breaks_low and not breaks_high:
                # Continúa bajista - extender movimiento
                self.current_movement.extend(candle)
                return None
            elif breaks_high:
                # Rompe en contra - finaliza movimiento, inicia nuevo
                completed = self.current_movement.complete(candle)
                self.movements.append(completed)
                self.current_movement = Movement(
                    start_idx=candle.idx,
                    start_price=candle.low,
                    direction='BULLISH'
                )
                return completed
        
        return None
```

### CAJA
- **Definición:** El rango del último movimiento válido
- **Uso:** Detectar checkpoints y cambios de estructura
- **Ampliación:** La caja se amplía mientras el precio aporte información en la misma dirección
- **Fijación:** La caja se "fija" cuando hay un rango en contra

```python
@dataclass
class Box:
    high: float
    low: float
    direction: str  # 'BULLISH' o 'BEARISH'
    start_idx: int
    end_idx: int = None
    is_fixed: bool = False
    
    @property
    def size(self) -> float:
        return self.high - self.low
    
    def is_price_inside(self, price: float) -> bool:
        """Todo lo que pasa DENTRO de la caja es RUIDO"""
        return self.low <= price <= self.high
```

### IMPULSO
- **Requisitos para ser válido:**
  1. Estructura zig-zag: máximo-mínimo-máximo (alcista) o mínimo-máximo-mínimo (bajista)
  2. Al menos 2 movimientos en la misma dirección
  3. **DEBE romper el checkpoint anterior**

```python
class ImpulseValidator:
    def validate_impulse(self, movements: List[Movement], checkpoint: float, direction: str) -> dict:
        """
        Impulso válido requiere:
        1. Estructura de máximos y mínimos en la misma dirección
        2. Ruptura del checkpoint
        
        IMPORTANTE: Si hay estructura pero NO rompe checkpoint = NO ES IMPULSO
                   Si rompe checkpoint pero NO hay estructura = SOSPECHA DE FALLA
        """
        if len(movements) < 2:
            return {'valid': False, 'reason': 'Necesita al menos 2 movimientos'}
        
        # Extraer swing points
        swings = self._extract_swings(movements)
        
        if direction == 'BULLISH':
            # Necesita: Higher Highs Y Higher Lows
            has_structure = self._has_higher_highs_and_lows(swings)
            breaks_checkpoint = movements[-1].high > checkpoint
            
            if has_structure and breaks_checkpoint:
                return {'valid': True, 'type': 'CONFIRMED_IMPULSE'}
            elif breaks_checkpoint and not has_structure:
                return {'valid': False, 'type': 'SUSPECTED_FAILURE', 'reason': 'Rompe check sin estructura'}
            else:
                return {'valid': False, 'reason': 'No rompe checkpoint'}
        
        else:  # BEARISH
            # Necesita: Lower Highs Y Lower Lows
            has_structure = self._has_lower_highs_and_lows(swings)
            breaks_checkpoint = movements[-1].low < checkpoint
            
            if has_structure and breaks_checkpoint:
                return {'valid': True, 'type': 'CONFIRMED_IMPULSE'}
            elif breaks_checkpoint and not has_structure:
                return {'valid': False, 'type': 'SUSPECTED_FAILURE', 'reason': 'Rompe check sin estructura'}
            else:
                return {'valid': False, 'reason': 'No rompe checkpoint'}
    
    def _has_higher_highs_and_lows(self, swings: List[SwingPoint]) -> bool:
        highs = [s for s in swings if s.type == 'HIGH']
        lows = [s for s in swings if s.type == 'LOW']
        
        if len(highs) < 2 or len(lows) < 2:
            return False
        
        # Verificar higher highs
        for i in range(1, len(highs)):
            if highs[i].price <= highs[i-1].price:
                return False
        
        # Verificar higher lows
        for i in range(1, len(lows)):
            if lows[i].price <= lows[i-1].price:
                return False
        
        return True
    
    def _has_lower_highs_and_lows(self, swings: List[SwingPoint]) -> bool:
        highs = [s for s in swings if s.type == 'HIGH']
        lows = [s for s in swings if s.type == 'LOW']
        
        if len(highs) < 2 or len(lows) < 2:
            return False
        
        # Verificar lower highs
        for i in range(1, len(highs)):
            if highs[i].price >= highs[i-1].price:
                return False
        
        # Verificar lower lows
        for i in range(1, len(lows)):
            if lows[i].price >= lows[i-1].price:
                return False
        
        return True
```

## 3.3 Checkpoint (Punto de Control)

### Definición y Reglas
- **Definición:** El extremo del último impulso confirmado
- **En impulso ALCISTA:** checkpoint = último MÍNIMO del impulso
- **En impulso BAJISTA:** checkpoint = último MÁXIMO del impulso
- **Actualización:** Se actualiza cada vez que se confirma un nuevo impulso

### Comportamiento del Checkpoint
```
┌─────────────────────────────────────────────────────────────────┐
│                   REGLAS DEL CHECKPOINT                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  CASO 1: Rompe checkpoint + Estructura válida                   │
│  → IMPULSO CONFIRMADO                                           │
│  → Se crea nuevo checkpoint en el extremo                       │
│  → Se crea nuevo pivote (zona de Etapa 1)                       │
│                                                                 │
│  CASO 2: Rompe checkpoint + SIN estructura válida               │
│  → SOSPECHA DE FALLA                                            │
│  → NO se crea pivote todavía                                    │
│  → Esperar confirmación o invalidación                          │
│                                                                 │
│  CASO 3: Estructura válida + NO rompe checkpoint                │
│  → NO ES IMPULSO (solo movimiento interno)                      │
│  → Es RUIDO dentro de la caja mayor                             │
│  → No afecta el mapa de Etapa 1                                 │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

```python
@dataclass
class Checkpoint:
    price: float
    idx: int
    direction: str  # Dirección del impulso que lo creó
    confirmed: bool = True
    
class CheckpointManager:
    def __init__(self):
        self.checkpoints = []
        self.current_checkpoint = None
    
    def update_checkpoint(self, impulse: Impulse):
        """
        Actualiza el checkpoint cuando se confirma un impulso.
        """
        if impulse.direction == 'BULLISH':
            # En alcista, el check es el último mínimo
            new_check = Checkpoint(
                price=impulse.last_low,
                idx=impulse.last_low_idx,
                direction='BULLISH'
            )
        else:
            # En bajista, el check es el último máximo
            new_check = Checkpoint(
                price=impulse.last_high,
                idx=impulse.last_high_idx,
                direction='BEARISH'
            )
        
        if self.current_checkpoint:
            self.checkpoints.append(self.current_checkpoint)
        self.current_checkpoint = new_check
        
        return new_check
```

## 3.4 Falla vs Trampa

### FALLA
- Rompe el checkpoint
- NO completa estructura de impulso
- Eventualmente regresa
- **Entrada:** Al confirmar la falla con pullback

### TRAMPA  
- Tiene patrón de reversión primero
- Luego rompe en contra
- Después regresa
- **Entrada:** Al pullback después de la trampa

```python
class FailureDetector:
    def __init__(self):
        self.suspected_failures = []
    
    def detect_failure(self, checkpoint_broken: bool, impulse_valid: bool, 
                       has_reversal_pattern: bool) -> dict:
        """
        Detecta fallas y trampas en la estructura.
        """
        if checkpoint_broken and not impulse_valid:
            if has_reversal_pattern:
                return {
                    'type': 'TRAP',
                    'description': 'Patrón de reversión + ruptura falsa',
                    'action': 'Esperar pullback para entrada'
                }
            else:
                return {
                    'type': 'SUSPECTED_FAILURE',
                    'description': 'Ruptura sin estructura',
                    'action': 'Esperar confirmación'
                }
        
        if checkpoint_broken and impulse_valid:
            return {
                'type': 'CONFIRMED_IMPULSE',
                'description': 'Impulso válido confirmado',
                'action': 'Actualizar mapa'
            }
        
        return {
            'type': 'NO_SIGNAL',
            'description': 'Sin ruptura de checkpoint',
            'action': 'Continuar monitoreando'
        }
    
    def confirm_failure(self, price_returned: bool, new_structure_formed: bool) -> bool:
        """
        Confirma una falla cuando el precio regresa y forma nueva estructura.
        """
        return price_returned and new_structure_formed
```

## 3.5 Aceleración y Desaceleración de Cajas

### Concepto
Las cajas nos indican la FUERZA del movimiento:
- **Cajas cada vez MÁS GRANDES:** Movimiento ACELERANDO (fuerza aumentando)
- **Cajas cada vez MÁS PEQUEÑAS:** Movimiento DESACELERANDO (posible cambio)

```python
class BoxAccelerationAnalyzer:
    def __init__(self, lookback: int = 5):
        self.lookback = lookback
    
    def analyze_acceleration(self, boxes: List[Box]) -> dict:
        """
        Analiza si las cajas están acelerando o desacelerando.
        """
        if len(boxes) < 2:
            return {'state': 'INSUFFICIENT_DATA'}
        
        recent_boxes = boxes[-self.lookback:]
        sizes = [box.size for box in recent_boxes]
        
        # Calcular tendencia de tamaños
        increasing_count = 0
        decreasing_count = 0
        
        for i in range(1, len(sizes)):
            if sizes[i] > sizes[i-1]:
                increasing_count += 1
            elif sizes[i] < sizes[i-1]:
                decreasing_count += 1
        
        total_comparisons = len(sizes) - 1
        
        if increasing_count > total_comparisons * 0.6:
            return {
                'state': 'ACCELERATING',
                'confidence': increasing_count / total_comparisons,
                'implication': 'Movimiento ganando fuerza - probable continuación'
            }
        elif decreasing_count > total_comparisons * 0.6:
            return {
                'state': 'DECELERATING',
                'confidence': decreasing_count / total_comparisons,
                'implication': 'Movimiento perdiendo fuerza - posible cambio de dirección'
            }
        else:
            return {
                'state': 'NEUTRAL',
                'confidence': 0.5,
                'implication': 'Sin tendencia clara en tamaño de cajas'
            }
```

---

# PARTE 4: ETAPA 1 - LÍNEAS DE TENDENCIA

## 4.1 Regla 1-2-3-4

Esta regla define la **creación** y **eliminación** de líneas de tendencia.

```
┌─────────────────────────────────────────────────────────────────┐
│                    REGLA 1-2-3-4                                │
├─────────────────────────────────────────────────────────────────┤
│  CREACIÓN (1-2):                                                │
│  • 1 pivote = línea NO CONFIRMADA (discontinua/punteada)        │
│  • 2 pivotes = línea CONFIRMADA (sólida)                        │
│                                                                 │
│  ELIMINACIÓN (3-4):                                             │
│  • 3 strikes = elimina línea NO CONFIRMADA                      │
│  • 4 strikes = elimina línea CONFIRMADA                         │
│                                                                 │
│  REACTIVACIÓN:                                                  │
│  • Si se genera nuevo pivote en línea activa = resetea strikes  │
│  • Líneas eliminadas NO se reactivan                            │
└─────────────────────────────────────────────────────────────────┘
```

## 4.2 Tipos de Líneas

### Líneas Horizontales
- Se crean en cada pivote (cambio de dirección de impulso)
- Inician como NO CONFIRMADAS (1 pivote)
- Se CONFIRMAN cuando el precio regresa y reacciona (2 pivotes)

### Líneas Inclinadas
- Se crean uniendo 2 pivotes del mismo tipo
- **REGLA CRÍTICA:** Solo unir MÁXIMOS con MÁXIMOS, MÍNIMOS con MÍNIMOS
- **PROHIBIDO:** Cruzar máximo con mínimo
- Se crean ya CONFIRMADAS (tienen 2 pivotes desde inicio)

```python
@dataclass
class TrendLine:
    price: float  # Para horizontales
    slope: float = 0  # Para inclinadas (0 = horizontal)
    intercept: float = 0  # Para inclinadas
    line_type: str  # 'SUPPORT' o 'RESISTANCE'
    creation_idx: int
    touches: int = 1  # Pivotes que la forman
    strikes: int = 0
    active: bool = True
    timeframe: str = ""
    pivot_type: str = ""  # 'HIGH' o 'LOW' para inclinadas
    
    @property
    def confirmed(self) -> bool:
        return self.touches >= 2
    
    @property
    def strikes_to_eliminate(self) -> int:
        return 4 if self.confirmed else 3
    
    def should_eliminate(self) -> bool:
        return self.strikes >= self.strikes_to_eliminate
    
    def get_price_at_index(self, idx: int) -> float:
        """Para líneas inclinadas, calcula el precio en un índice dado."""
        if self.slope == 0:
            return self.price
        return self.slope * idx + self.intercept
    
    def add_touch(self):
        """Añade un toque/pivote y resetea strikes."""
        self.touches += 1
        self.strikes = 0  # IMPORTANTE: nuevo toque resetea strikes
    
    def add_strike(self):
        """Añade un strike. Si alcanza límite, elimina la línea."""
        self.strikes += 1
        if self.should_eliminate():
            self.active = False

class InclinedLineCreator:
    @staticmethod
    def create_from_pivots(pivot1: Pivot, pivot2: Pivot) -> Optional[TrendLine]:
        """
        Crea línea inclinada uniendo dos pivotes del MISMO TIPO.
        """
        # Validar que sean del mismo tipo
        if pivot1.pivot_type != pivot2.pivot_type:
            return None  # PROHIBIDO mezclar máximos con mínimos
        
        # Calcular pendiente
        dx = pivot2.idx - pivot1.idx
        dy = pivot2.price - pivot1.price
        
        if dx == 0:
            return None  # Evitar división por cero
        
        slope = dy / dx
        intercept = pivot1.price - slope * pivot1.idx
        
        return TrendLine(
            price=pivot1.price,  # Precio inicial
            slope=slope,
            intercept=intercept,
            line_type='RESISTANCE' if pivot1.pivot_type == 'HIGH' else 'SUPPORT',
            creation_idx=pivot1.idx,
            touches=2,  # Ya tiene 2 pivotes
            pivot_type=pivot1.pivot_type,
            timeframe=pivot1.timeframe
        )
```

## 4.3 Reacción vs Strike

### REACCIÓN
- El precio llega a la zona y **rebota** (genera pivote)
- **Valida** la línea (suma un toque/pivote)
- Si ya tiene 1 pivote → pasa a 2 = CONFIRMADA
- **RESETEA** el contador de strikes

### STRIKE
- El precio **atraviesa** la línea con un movimiento completo
- **No genera pivote**, el precio continúa
- Suma al contador de strikes
- Cuando alcanza 3 o 4 strikes → línea se ELIMINA

```python
class LineReactionAnalyzer:
    def __init__(self, zone_tolerance: float = 0.005):
        self.zone_tolerance = zone_tolerance
    
    def analyze_price_at_line(self, candles: List[Candle], line: TrendLine) -> dict:
        """
        Analiza si el precio reaccionó o atravesó la línea.
        """
        current = candles[-1]
        line_price = line.get_price_at_index(current.idx)
        zone_size = line_price * self.zone_tolerance
        
        # Definir zona de influencia
        zone_high = line_price + zone_size
        zone_low = line_price - zone_size
        
        # ¿El precio está en la zona?
        price_in_zone = zone_low <= current.close <= zone_high
        
        if not price_in_zone:
            # Verificar si atravesó completamente
            if line.line_type == 'SUPPORT':
                if current.close < zone_low and current.high < line_price:
                    return {'action': 'STRIKE', 'reason': 'Atravesó soporte sin reacción'}
            else:  # RESISTANCE
                if current.close > zone_high and current.low > line_price:
                    return {'action': 'STRIKE', 'reason': 'Atravesó resistencia sin reacción'}
            
            return {'action': 'NONE', 'reason': 'Precio fuera de zona'}
        
        # Precio en zona - verificar si hay reacción
        # Una reacción requiere que se forme estructura de reversión
        if self._detect_reversal_structure(candles, line):
            return {'action': 'REACTION', 'reason': 'Formó pivote en la zona'}
        
        return {'action': 'PENDING', 'reason': 'En zona, esperando definición'}
    
    def _detect_reversal_structure(self, candles: List[Candle], line: TrendLine) -> bool:
        """
        Detecta si se formó estructura de reversión en la zona.
        """
        if len(candles) < 3:
            return False
        
        recent = candles[-3:]
        
        if line.line_type == 'SUPPORT':
            # Para soporte, buscar rechazo alcista
            found_low = min(c.low for c in recent)
            last_close = recent[-1].close
            # Si el mínimo tocó zona y cerró arriba, es reacción
            return last_close > found_low * 1.002
        else:
            # Para resistencia, buscar rechazo bajista
            found_high = max(c.high for c in recent)
            last_close = recent[-1].close
            return last_close < found_high * 0.998
```

## 4.4 Código de Colores por Timeframe

```python
TIMEFRAME_COLORS = {
    '1M': 'PURPLE_DARK',   # Mensual
    '1w': 'PURPLE',        # Semanal
    '1d': 'TURQUOISE',     # Diario
    '4h': 'WHITE',         # 4 Horas
    '1h': 'BLUE',          # 1 Hora
    '15m': 'ORANGE',       # 15 Minutos
    '5m': 'GREEN',         # 5 Minutos o menos
}

# Amarillo = Anotaciones y alarmas (no es timeframe)
```

---

# PARTE 5: ETAPA 2 - PATRONES CHARTISTAS

## 5.1 Diferencia con Etapa 1

```
┌─────────────────────────────────────────────────────────────────┐
│                 ETAPA 1 vs ETAPA 2                              │
├─────────────────────────────────────────────────────────────────┤
│  ETAPA 1:                                                       │
│  • Basada en PIVOTES (cambios de estructura)                    │
│  • Tiene permanencia histórica (regla 1-2-3-4)                  │
│  • SIEMPRE tiene prioridad sobre Etapa 2                        │
│  • No es interpretativa - son hechos del precio                 │
│                                                                 │
│  ETAPA 2:                                                       │
│  • Basada en MOVIMIENTOS (patrones chartistas)                  │
│  • Se opera por CONTEXTO (no permanencia)                       │
│  • Se ELIMINA cuando se completa objetivo o se anula            │
│  • Solo se trabaja en la parte MÁS RECIENTE del mapa            │
│  • SIEMPRE se opera con PULLBACK post-ruptura                   │
└─────────────────────────────────────────────────────────────────┘
```

## 5.2 Patrones de Reversión

### 5.2.1 Doble Techo / Doble Suelo

```python
@dataclass
class DoubleTopBottom:
    pattern_type: str  # 'DOUBLE_TOP' o 'DOUBLE_BOTTOM'
    first_extreme: float
    second_extreme: float
    neckline: float
    target: float  # Proyección del patrón
    valid: bool = False
    
    @classmethod
    def detect(cls, swings: List[SwingPoint], tolerance: float = 0.02) -> Optional['DoubleTopBottom']:
        """
        Detecta doble techo o doble suelo.
        Los dos extremos deben estar dentro de la tolerancia.
        """
        highs = [s for s in swings if s.type == 'HIGH'][-3:]
        lows = [s for s in swings if s.type == 'LOW'][-3:]
        
        # Buscar doble techo
        if len(highs) >= 2 and len(lows) >= 1:
            h1, h2 = highs[-2], highs[-1]
            middle_low = lows[-1]
            
            # Verificar que los máximos estén al mismo nivel
            diff_percent = abs(h1.price - h2.price) / h1.price
            if diff_percent <= tolerance and middle_low.idx > h1.idx and middle_low.idx < h2.idx:
                height = h1.price - middle_low.price
                target = middle_low.price - height  # Proyección 1:1
                
                return cls(
                    pattern_type='DOUBLE_TOP',
                    first_extreme=h1.price,
                    second_extreme=h2.price,
                    neckline=middle_low.price,
                    target=target,
                    valid=True
                )
        
        # Buscar doble suelo
        if len(lows) >= 2 and len(highs) >= 1:
            l1, l2 = lows[-2], lows[-1]
            middle_high = highs[-1]
            
            diff_percent = abs(l1.price - l2.price) / l1.price
            if diff_percent <= tolerance and middle_high.idx > l1.idx and middle_high.idx < l2.idx:
                height = middle_high.price - l1.price
                target = middle_high.price + height
                
                return cls(
                    pattern_type='DOUBLE_BOTTOM',
                    first_extreme=l1.price,
                    second_extreme=l2.price,
                    neckline=middle_high.price,
                    target=target,
                    valid=True
                )
        
        return None
```

### 5.2.2 Hombro-Cabeza-Hombro (HCH)

```python
@dataclass
class HeadAndShoulders:
    pattern_type: str  # 'HEAD_SHOULDERS' o 'INVERSE_HEAD_SHOULDERS'
    left_shoulder: float
    head: float
    right_shoulder: float
    neckline_start: float
    neckline_end: float
    target: float
    valid: bool = False
    
    @classmethod
    def detect(cls, swings: List[SwingPoint], tolerance: float = 0.03) -> Optional['HeadAndShoulders']:
        """
        Detecta Hombro-Cabeza-Hombro.
        La cabeza debe ser el extremo más pronunciado.
        Los hombros deben estar aproximadamente al mismo nivel.
        """
        highs = [s for s in swings if s.type == 'HIGH'][-5:]
        lows = [s for s in swings if s.type == 'LOW'][-4:]
        
        if len(highs) < 3 or len(lows) < 2:
            return None
        
        # HCH Normal (techo)
        h1, h2, h3 = highs[-3], highs[-2], highs[-1]
        l1, l2 = lows[-2], lows[-1]
        
        # La cabeza (h2) debe ser mayor que ambos hombros
        if h2.price > h1.price and h2.price > h3.price:
            # Los hombros deben estar al mismo nivel aproximado
            shoulder_diff = abs(h1.price - h3.price) / h1.price
            if shoulder_diff <= tolerance:
                # Calcular neckline (uniendo los mínimos)
                neckline_price = (l1.price + l2.price) / 2
                height = h2.price - neckline_price
                target = neckline_price - height
                
                return cls(
                    pattern_type='HEAD_SHOULDERS',
                    left_shoulder=h1.price,
                    head=h2.price,
                    right_shoulder=h3.price,
                    neckline_start=l1.price,
                    neckline_end=l2.price,
                    target=target,
                    valid=True
                )
        
        # HCH Invertido (suelo) - lógica inversa
        lows_check = [s for s in swings if s.type == 'LOW'][-5:]
        highs_check = [s for s in swings if s.type == 'HIGH'][-4:]
        
        if len(lows_check) >= 3 and len(highs_check) >= 2:
            l1, l2, l3 = lows_check[-3], lows_check[-2], lows_check[-1]
            h1, h2 = highs_check[-2], highs_check[-1]
            
            if l2.price < l1.price and l2.price < l3.price:
                shoulder_diff = abs(l1.price - l3.price) / l1.price
                if shoulder_diff <= tolerance:
                    neckline_price = (h1.price + h2.price) / 2
                    height = neckline_price - l2.price
                    target = neckline_price + height
                    
                    return cls(
                        pattern_type='INVERSE_HEAD_SHOULDERS',
                        left_shoulder=l1.price,
                        head=l2.price,
                        right_shoulder=l3.price,
                        neckline_start=h1.price,
                        neckline_end=h2.price,
                        target=target,
                        valid=True
                    )
        
        return None
```

## 5.3 Patrones de Continuación

### 5.3.1 Triángulos

```python
@dataclass
class Triangle:
    pattern_type: str  # 'SYMMETRIC', 'ASCENDING', 'DESCENDING'
    upper_line: TrendLine
    lower_line: TrendLine
    apex_price: float
    apex_idx: int
    breakout_direction: str = None  # Se define al romper
    target: float = None
    valid: bool = False
    
    @classmethod
    def detect(cls, swings: List[SwingPoint]) -> Optional['Triangle']:
        """
        Detecta triángulos conectando máximos y mínimos recientes.
        """
        highs = [s for s in swings if s.type == 'HIGH'][-4:]
        lows = [s for s in swings if s.type == 'LOW'][-4:]
        
        if len(highs) < 2 or len(lows) < 2:
            return None
        
        # Calcular pendientes
        high_slope = (highs[-1].price - highs[-2].price) / (highs[-1].idx - highs[-2].idx)
        low_slope = (lows[-1].price - lows[-2].price) / (lows[-1].idx - lows[-2].idx)
        
        # Clasificar tipo de triángulo
        if abs(high_slope) < 0.0001 and low_slope > 0:
            pattern_type = 'ASCENDING'  # Techo plano, suelo subiendo
        elif high_slope < 0 and abs(low_slope) < 0.0001:
            pattern_type = 'DESCENDING'  # Techo bajando, suelo plano
        elif high_slope < 0 and low_slope > 0:
            pattern_type = 'SYMMETRIC'  # Convergente
        else:
            return None  # No es triángulo válido
        
        # Crear líneas
        upper_line = InclinedLineCreator.create_from_pivots(
            Pivot(highs[-2].idx, highs[-2].price, 'HIGH'),
            Pivot(highs[-1].idx, highs[-1].price, 'HIGH')
        )
        lower_line = InclinedLineCreator.create_from_pivots(
            Pivot(lows[-2].idx, lows[-2].price, 'LOW'),
            Pivot(lows[-1].idx, lows[-1].price, 'LOW')
        )
        
        # Calcular apex (donde convergen)
        if high_slope != low_slope:
            apex_idx = int((lower_line.intercept - upper_line.intercept) / (high_slope - low_slope))
            apex_price = upper_line.get_price_at_index(apex_idx)
        else:
            apex_idx = highs[-1].idx + 50  # Estimación
            apex_price = (highs[-1].price + lows[-1].price) / 2
        
        return cls(
            pattern_type=pattern_type,
            upper_line=upper_line,
            lower_line=lower_line,
            apex_price=apex_price,
            apex_idx=apex_idx,
            valid=True
        )
```

### 5.3.2 Canales

```python
@dataclass
class Channel:
    channel_type: str  # 'ASCENDING', 'DESCENDING', 'HORIZONTAL'
    upper_line: TrendLine
    lower_line: TrendLine
    midline_price: float
    width: float
    valid: bool = False
    
    @classmethod
    def detect(cls, swings: List[SwingPoint]) -> Optional['Channel']:
        """
        Detecta canales paralelos.
        """
        highs = [s for s in swings if s.type == 'HIGH'][-3:]
        lows = [s for s in swings if s.type == 'LOW'][-3:]
        
        if len(highs) < 2 or len(lows) < 2:
            return None
        
        # Crear líneas
        upper_line = InclinedLineCreator.create_from_pivots(
            Pivot(highs[-2].idx, highs[-2].price, 'HIGH'),
            Pivot(highs[-1].idx, highs[-1].price, 'HIGH')
        )
        lower_line = InclinedLineCreator.create_from_pivots(
            Pivot(lows[-2].idx, lows[-2].price, 'LOW'),
            Pivot(lows[-1].idx, lows[-1].price, 'LOW')
        )
        
        if upper_line is None or lower_line is None:
            return None
        
        # Verificar que sean aproximadamente paralelas
        slope_diff = abs(upper_line.slope - lower_line.slope)
        if slope_diff > 0.001:  # Tolerancia para paralelismo
            return None
        
        # Clasificar tipo
        avg_slope = (upper_line.slope + lower_line.slope) / 2
        if avg_slope > 0.0001:
            channel_type = 'ASCENDING'
        elif avg_slope < -0.0001:
            channel_type = 'DESCENDING'
        else:
            channel_type = 'HORIZONTAL'
        
        # Calcular ancho y línea media
        current_idx = max(highs[-1].idx, lows[-1].idx)
        upper_price = upper_line.get_price_at_index(current_idx)
        lower_price = lower_line.get_price_at_index(current_idx)
        width = upper_price - lower_price
        midline = (upper_price + lower_price) / 2
        
        return cls(
            channel_type=channel_type,
            upper_line=upper_line,
            lower_line=lower_line,
            midline_price=midline,
            width=width,
            valid=True
        )
```

## 5.4 Operativa de Etapa 2

### REGLA CRÍTICA: Siempre con Pullback

```python
class Stage2Operator:
    """
    La Etapa 2 SIEMPRE se opera con pullback después de ruptura.
    NUNCA al rompimiento directo (ratio sería negativo).
    """
    
    def evaluate_entry(self, pattern, current_price: float, candles: List[Candle]) -> dict:
        """
        Evalúa si hay entrada válida en patrón de Etapa 2.
        """
        neckline = pattern.neckline if hasattr(pattern, 'neckline') else None
        
        if neckline is None:
            return {'valid': False, 'reason': 'Patrón sin neckline definido'}
        
        # Verificar si ya rompió el neckline
        breakout_confirmed = self._check_breakout(pattern, candles)
        
        if not breakout_confirmed:
            return {'valid': False, 'reason': 'Esperando ruptura del neckline'}
        
        # Verificar si está en pullback
        pullback_status = self._check_pullback(pattern, current_price, neckline)
        
        if pullback_status['in_pullback']:
            # Calcular ratio
            if pattern.pattern_type in ['DOUBLE_TOP', 'HEAD_SHOULDERS']:
                entry = current_price
                stop = neckline * 1.005  # Stop arriba del neckline
                target = pattern.target
                risk = stop - entry
                reward = entry - target
            else:  # Patrones alcistas
                entry = current_price
                stop = neckline * 0.995  # Stop debajo del neckline
                target = pattern.target
                risk = entry - stop
                reward = target - entry
            
            ratio = reward / risk if risk > 0 else 0
            
            if ratio >= 1.0:
                return {
                    'valid': True,
                    'entry': entry,
                    'stop': stop,
                    'target': target,
                    'ratio': ratio,
                    'pullback_type': pullback_status['type']
                }
            else:
                return {'valid': False, 'reason': f'Ratio negativo: {ratio:.2f}'}
        
        return {'valid': False, 'reason': 'No está en zona de pullback'}
    
    def _check_breakout(self, pattern, candles: List[Candle]) -> bool:
        """Verifica si el precio rompió el neckline."""
        neckline = pattern.neckline
        
        for candle in candles[-10:]:  # Últimas 10 velas
            if pattern.pattern_type in ['DOUBLE_TOP', 'HEAD_SHOULDERS']:
                if candle.close < neckline:
                    return True
            else:
                if candle.close > neckline:
                    return True
        return False
    
    def _check_pullback(self, pattern, current_price: float, neckline: float) -> dict:
        """
        Detecta el tipo de pullback.
        """
        tolerance = neckline * 0.005  # 0.5%
        
        # Pullback perfecto: regresa exactamente a la zona
        if abs(current_price - neckline) <= tolerance:
            return {'in_pullback': True, 'type': 'PERFECT'}
        
        # Pullback largo: pasa ligeramente la zona
        if pattern.pattern_type in ['DOUBLE_TOP', 'HEAD_SHOULDERS']:
            if neckline < current_price < neckline * 1.01:
                return {'in_pullback': True, 'type': 'LONG'}
        else:
            if neckline * 0.99 < current_price < neckline:
                return {'in_pullback': True, 'type': 'LONG'}
        
        # Pullback corto: no llega a la zona pero revierte
        # Este requiere confirmación de patrón de reversión
        
        return {'in_pullback': False, 'type': None}
```

---

# PARTE 6: GATILLOS (TRIGGERS)

## 6.1 Clasificación de Gatillos

```
┌─────────────────────────────────────────────────────────────────┐
│                    TIPOS DE GATILLOS                            │
├─────────────────────────────────────────────────────────────────┤
│  POR ZONA (Reacción a línea):                                   │
│  ├── REVERSIÓN (4 patrones)                                     │
│  │   • Engulfing                                                │
│  │   • Tweezer                                                  │
│  │   • Morning/Evening Star                                     │
│  │   • Fake Out                                                 │
│  │   → Se operan al CIERRE de la vela                          │
│  │                                                              │
│  └── CONTINUACIÓN (3 patrones)                                  │
│      • Pullback Perfecto                                        │
│      • Pullback Largo                                           │
│      • Pullback Corto                                           │
│      → Se operan al SUPERAR la zona                            │
│                                                                 │
│  POR ESTRUCTURA (con Elliott):                                  │
│  • Falla confirmada                                             │
│  • Trampa confirmada                                            │
│  → Requiere análisis de ondas                                   │
└─────────────────────────────────────────────────────────────────┘
```

## 6.2 Regla del 50%

### CONCEPTO CRÍTICO
Para que un gatillo sea válido, **al menos el 50% del patrón debe estar "a favor"** de la zona.

```python
class FiftyPercentRule:
    """
    La regla del 50% determina si un patrón está correctamente
    posicionado respecto a la zona de trabajo.
    """
    
    @staticmethod
    def validate(trigger_candles: List[Candle], zone_price: float, 
                 direction: str, zone_type: str) -> dict:
        """
        Valida que al menos 50% del patrón esté a favor.
        
        Para SOPORTE con rebote ALCISTA:
        - El cuerpo debe estar mayormente ARRIBA de la zona
        
        Para RESISTENCIA con rebote BAJISTA:
        - El cuerpo debe estar mayormente DEBAJO de la zona
        """
        last_candle = trigger_candles[-1]
        
        body_high = max(last_candle.open, last_candle.close)
        body_low = min(last_candle.open, last_candle.close)
        body_size = body_high - body_low
        
        if body_size == 0:
            # Doji - evaluar por posición general
            mid_point = (last_candle.high + last_candle.low) / 2
            if direction == 'BULLISH':
                return {
                    'valid': mid_point > zone_price,
                    'percentage': 0.5,
                    'reason': 'Doji evaluado por posición'
                }
            else:
                return {
                    'valid': mid_point < zone_price,
                    'percentage': 0.5,
                    'reason': 'Doji evaluado por posición'
                }
        
        if direction == 'BULLISH':
            # Rebote alcista desde soporte
            # Calcular qué porcentaje del cuerpo está ARRIBA de la zona
            if body_high <= zone_price:
                percentage = 0
            elif body_low >= zone_price:
                percentage = 1.0
            else:
                portion_above = body_high - zone_price
                percentage = portion_above / body_size
        else:
            # Rebote bajista desde resistencia
            # Calcular qué porcentaje del cuerpo está DEBAJO de la zona
            if body_low >= zone_price:
                percentage = 0
            elif body_high <= zone_price:
                percentage = 1.0
            else:
                portion_below = zone_price - body_low
                percentage = portion_below / body_size
        
        return {
            'valid': percentage >= 0.5,
            'percentage': percentage,
            'reason': f'{percentage*100:.1f}% del cuerpo a favor'
        }
```

## 6.3 Momento de Entrada

```python
class EntryTiming:
    """
    El momento de entrada depende del TIPO de gatillo.
    """
    
    @staticmethod
    def get_entry_timing(trigger_type: str) -> dict:
        """
        REVERSIÓN: Al cierre de la vela que forma el patrón
        CONTINUACIÓN: Al superar la zona (breakout)
        """
        REVERSAL_TRIGGERS = ['ENGULFING', 'TWEEZER', 'MORNING_STAR', 
                            'EVENING_STAR', 'FAKE_OUT']
        CONTINUATION_TRIGGERS = ['PULLBACK_PERFECT', 'PULLBACK_LONG', 
                                 'PULLBACK_SHORT']
        
        if trigger_type in REVERSAL_TRIGGERS:
            return {
                'timing': 'AT_CLOSE',
                'description': 'Entrar al cierre de la vela que completa el patrón',
                'risk': 'Menor - patrón ya confirmado',
                'wait_for': 'Cierre de vela'
            }
        elif trigger_type in CONTINUATION_TRIGGERS:
            return {
                'timing': 'ON_BREAKOUT',
                'description': 'Entrar cuando el precio supera la zona',
                'risk': 'Mayor - requiere confirmación de dirección',
                'wait_for': 'Ruptura de zona con cierre'
            }
        else:
            return {
                'timing': 'UNKNOWN',
                'description': 'Tipo de gatillo no reconocido'
            }
```

## 6.4 Gatillos de Reversión

### 6.4.1 Engulfing (Envolvente)

```python
class EngulfingDetector:
    """
    Patrón de 2 velas donde la segunda ENVUELVE completamente
    el RANGO (no solo el cuerpo) de la primera.
    
    IDEAL: El cuerpo de la segunda envuelve todo el rango de la primera
    MÍNIMO VÁLIDO: El cuerpo de la segunda envuelve al menos el cuerpo de la primera
    """
    
    @staticmethod
    def detect(candles: List[Candle], direction: str) -> Optional[dict]:
        if len(candles) < 2:
            return None
        
        prev, current = candles[-2], candles[-1]
        
        if direction == 'BULLISH':
            # Engulfing alcista: vela anterior roja, actual verde envolvente
            if not prev.is_bearish or not current.is_bullish:
                return None
            
            # IDEAL: cuerpo verde envuelve TODO el rango de la roja
            ideal = (current.close > prev.high and 
                    current.open < prev.low)
            
            # MÍNIMO: cuerpo verde envuelve el cuerpo de la roja
            minimum = (current.close > prev.open and 
                      current.open < prev.close)
            
            if ideal:
                return {'valid': True, 'quality': 'IDEAL', 'score': 1.0}
            elif minimum:
                return {'valid': True, 'quality': 'MINIMUM', 'score': 0.6}
        
        else:  # BEARISH
            # Engulfing bajista: vela anterior verde, actual roja envolvente
            if not prev.is_bullish or not current.is_bearish:
                return None
            
            ideal = (current.close < prev.low and 
                    current.open > prev.high)
            
            minimum = (current.close < prev.open and 
                      current.open > prev.close)
            
            if ideal:
                return {'valid': True, 'quality': 'IDEAL', 'score': 1.0}
            elif minimum:
                return {'valid': True, 'quality': 'MINIMUM', 'score': 0.6}
        
        return None
```

### 6.4.2 Tweezer (Pinzas)

```python
class TweezerDetector:
    """
    Patrón de 2 velas con RANGOS muy similares (mismos máximos/mínimos).
    Indica rechazo fuerte en la zona.
    
    TWEEZER TOP: Dos máximos iguales → señal bajista
    TWEEZER BOTTOM: Dos mínimos iguales → señal alcista
    """
    
    def __init__(self, tolerance: float = 0.003):
        self.tolerance = tolerance  # 0.3% de diferencia permitida
    
    def detect(self, candles: List[Candle], direction: str) -> Optional[dict]:
        if len(candles) < 2:
            return None
        
        prev, current = candles[-2], candles[-1]
        
        if direction == 'BULLISH':
            # Tweezer bottom: mínimos iguales, segunda vela alcista
            low_diff = abs(prev.low - current.low) / prev.low
            
            if low_diff <= self.tolerance and current.is_bullish:
                return {
                    'valid': True,
                    'type': 'TWEEZER_BOTTOM',
                    'level': (prev.low + current.low) / 2,
                    'score': 1.0 - (low_diff / self.tolerance)
                }
        
        else:  # BEARISH
            # Tweezer top: máximos iguales, segunda vela bajista
            high_diff = abs(prev.high - current.high) / prev.high
            
            if high_diff <= self.tolerance and current.is_bearish:
                return {
                    'valid': True,
                    'type': 'TWEEZER_TOP',
                    'level': (prev.high + current.high) / 2,
                    'score': 1.0 - (high_diff / self.tolerance)
                }
        
        return None
```

### 6.4.3 Morning Star / Evening Star

```python
class StarPatternDetector:
    """
    Patrón de 3 velas:
    
    MORNING STAR (alcista):
    1. Vela bajista grande
    2. Vela pequeña (doji o cuerpo pequeño) - la "estrella"
    3. Vela alcista grande que cierra arriba del 50% de la primera
    
    EVENING STAR (bajista):
    1. Vela alcista grande
    2. Vela pequeña (doji o cuerpo pequeño)
    3. Vela bajista grande que cierra debajo del 50% de la primera
    """
    
    def __init__(self, small_body_ratio: float = 0.3):
        self.small_body_ratio = small_body_ratio
    
    def detect(self, candles: List[Candle], direction: str) -> Optional[dict]:
        if len(candles) < 3:
            return None
        
        first, star, third = candles[-3], candles[-2], candles[-1]
        
        # La estrella debe tener cuerpo pequeño
        avg_body = (first.body_size + third.body_size) / 2
        if star.body_size > avg_body * self.small_body_ratio:
            return None
        
        if direction == 'BULLISH':
            # Morning Star
            if not first.is_bearish or not third.is_bullish:
                return None
            
            # Gap down entre primera y estrella (ideal pero no obligatorio)
            has_gap = star.high < first.close
            
            # La tercera debe cerrar arriba del 50% del cuerpo de la primera
            first_midpoint = (first.open + first.close) / 2
            closes_strong = third.close > first_midpoint
            
            if closes_strong:
                return {
                    'valid': True,
                    'type': 'MORNING_STAR',
                    'has_gap': has_gap,
                    'score': 0.8 if has_gap else 0.6
                }
        
        else:  # BEARISH
            # Evening Star
            if not first.is_bullish or not third.is_bearish:
                return None
            
            has_gap = star.low > first.close
            first_midpoint = (first.open + first.close) / 2
            closes_strong = third.close < first_midpoint
            
            if closes_strong:
                return {
                    'valid': True,
                    'type': 'EVENING_STAR',
                    'has_gap': has_gap,
                    'score': 0.8 if has_gap else 0.6
                }
        
        return None
```

### 6.4.4 Fake Out

```python
class FakeOutDetector:
    """
    El precio ROMPE la zona y en la MISMA VELA regresa.
    Es el rechazo más violento y confiable.
    
    La mecha sobrepasa la zona pero el cierre queda del lado correcto.
    """
    
    def detect(self, candle: Candle, zone_price: float, zone_type: str) -> Optional[dict]:
        if zone_type == 'SUPPORT':
            # Fake out en soporte: mecha baja rompe, cierre arriba
            broke_zone = candle.low < zone_price
            closed_above = candle.close > zone_price
            
            if broke_zone and closed_above:
                penetration = (zone_price - candle.low) / zone_price
                return {
                    'valid': True,
                    'type': 'FAKE_OUT_SUPPORT',
                    'penetration_percent': penetration * 100,
                    'score': min(1.0, penetration * 10)  # Más penetración = mejor señal
                }
        
        else:  # RESISTANCE
            # Fake out en resistencia: mecha alta rompe, cierre abajo
            broke_zone = candle.high > zone_price
            closed_below = candle.close < zone_price
            
            if broke_zone and closed_below:
                penetration = (candle.high - zone_price) / zone_price
                return {
                    'valid': True,
                    'type': 'FAKE_OUT_RESISTANCE',
                    'penetration_percent': penetration * 100,
                    'score': min(1.0, penetration * 10)
                }
        
        return None
```

## 6.5 Gatillos de Continuación (Pullbacks)

```python
class PullbackDetector:
    """
    Los pullbacks son retrocesos después de una ruptura.
    Hay 3 tipos según qué tan cerca llegan de la zona rota.
    """
    
    def __init__(self, zone_tolerance: float = 0.005):
        self.tolerance = zone_tolerance
    
    def detect(self, candles: List[Candle], zone_price: float, 
               breakout_direction: str) -> Optional[dict]:
        """
        Detecta el tipo de pullback.
        
        PERFECTO: Regresa exactamente a la zona
        LARGO: Pasa ligeramente la zona (entra en ella)
        CORTO: No llega a tocar la zona pero muestra rechazo
        """
        current = candles[-1]
        zone_high = zone_price * (1 + self.tolerance)
        zone_low = zone_price * (1 - self.tolerance)
        
        if breakout_direction == 'BULLISH':
            # Después de ruptura alcista, esperamos pullback bajista que toca zona
            
            # Pullback perfecto: toca exactamente la zona y rebota
            if zone_low <= current.low <= zone_high and current.is_bullish:
                return {
                    'valid': True,
                    'type': 'PULLBACK_PERFECT',
                    'description': 'Tocó zona exacta y rebotó',
                    'score': 1.0,
                    'entry_timing': 'ON_BREAKOUT'
                }
            
            # Pullback largo: entra ligeramente en la zona
            if current.low < zone_low and current.close > zone_low:
                return {
                    'valid': True,
                    'type': 'PULLBACK_LONG',
                    'description': 'Penetró zona pero cerró arriba',
                    'score': 0.8,
                    'entry_timing': 'ON_BREAKOUT'
                }
            
            # Pullback corto: no llega a la zona pero muestra fuerza compradora
            if current.low > zone_high:
                # Verificar que hay vela de reversión
                if self._has_reversal_candle(candles, 'BULLISH'):
                    return {
                        'valid': True,
                        'type': 'PULLBACK_SHORT',
                        'description': 'No tocó zona pero muestra fuerza',
                        'score': 0.6,
                        'entry_timing': 'ON_BREAKOUT',
                        'warning': 'Solo operar en zonas muy confirmadas (3+ toques)'
                    }
        
        else:  # BEARISH breakout
            # Después de ruptura bajista, esperamos pullback alcista
            
            if zone_low <= current.high <= zone_high and current.is_bearish:
                return {
                    'valid': True,
                    'type': 'PULLBACK_PERFECT',
                    'score': 1.0,
                    'entry_timing': 'ON_BREAKOUT'
                }
            
            if current.high > zone_high and current.close < zone_high:
                return {
                    'valid': True,
                    'type': 'PULLBACK_LONG',
                    'score': 0.8,
                    'entry_timing': 'ON_BREAKOUT'
                }
            
            if current.high < zone_low:
                if self._has_reversal_candle(candles, 'BEARISH'):
                    return {
                        'valid': True,
                        'type': 'PULLBACK_SHORT',
                        'score': 0.6,
                        'entry_timing': 'ON_BREAKOUT',
                        'warning': 'Solo operar en zonas muy confirmadas'
                    }
        
        return None
    
    def _has_reversal_candle(self, candles: List[Candle], direction: str) -> bool:
        """Verifica si hay vela de reversión en las últimas 3 velas."""
        for candle in candles[-3:]:
            if direction == 'BULLISH' and candle.is_bullish:
                if candle.lower_wick > candle.body_size:  # Hammer-like
                    return True
            elif direction == 'BEARISH' and candle.is_bearish:
                if candle.upper_wick > candle.body_size:  # Shooting star-like
                    return True
        return False
```

---

# PARTE 7: MULTIFRAME - REGLAS DE TIMEFRAME

## 7.1 Reglas de Gatillo por Timeframe

```
┌─────────────────────────────────────────────────────────────────┐
│            TIMEFRAMES VÁLIDOS PARA GATILLAR                     │
├─────────────────────────────────────────────────────────────────┤
│  Línea de:     │  Se puede gatillar en:                         │
│  ─────────────────────────────────────────────────────────────  │
│  MENSUAL (1M)  │  Mensual, Semanal                              │
│  SEMANAL (1w)  │  Semanal, Diario                               │
│  DIARIO (1d)   │  Diario, 4 Horas                               │
│  4 HORAS (4h)  │  4 Horas, 1 Hora                               │
│  1 HORA (1h)   │  1 Hora, 15 Minutos                            │
│  15 MIN (15m)  │  15 Minutos, 5 Minutos                         │
│                                                                 │
│  ⚠️ PROHIBIDO: Gatillar línea de semanal en 15 minutos         │
│                Gatillar línea de diario en 5 minutos            │
└─────────────────────────────────────────────────────────────────┘
```

```python
VALID_TRIGGER_TIMEFRAMES = {
    '1M': ['1M', '1w'],
    '1w': ['1w', '1d'],
    '1d': ['1d', '4h'],
    '4h': ['4h', '1h'],
    '1h': ['1h', '15m'],
    '15m': ['15m', '5m'],
    '5m': ['5m', '1m'],
}

def can_trigger_in_timeframe(line_timeframe: str, current_timeframe: str) -> bool:
    """
    Verifica si es válido gatillar una línea en el timeframe actual.
    """
    valid_tfs = VALID_TRIGGER_TIMEFRAMES.get(line_timeframe, [])
    return current_timeframe in valid_tfs
```

## 7.2 Velocidad de Inversión

```python
INVESTMENT_VELOCITY = {
    'YEARS': {'analysis_tf': '1M', 'trigger_tf': '1w'},
    'MONTHS': {'analysis_tf': '1w', 'trigger_tf': '1d'},
    'WEEKS': {'analysis_tf': '1d', 'trigger_tf': '4h'},
    'DAYS': {'analysis_tf': '4h', 'trigger_tf': '1h'},
    'HOURS': {'analysis_tf': '1h', 'trigger_tf': '15m'},
    'INTRADAY': {'analysis_tf': '15m', 'trigger_tf': '5m'},
}

def get_recommended_timeframes(holding_period: str) -> dict:
    """
    Retorna los timeframes recomendados según el período de holding.
    """
    return INVESTMENT_VELOCITY.get(holding_period, INVESTMENT_VELOCITY['WEEKS'])
```

## 7.3 Análisis Multiframe

```python
class MultiframeAnalyzer:
    """
    Analiza múltiples timeframes para determinar:
    1. Tendencia del frame mayor (contexto)
    2. Zonas activas en cada frame
    3. Convergencias entre frames
    """
    
    TIMEFRAME_HIERARCHY = ['1M', '1w', '1d', '4h', '1h', '15m', '5m']
    
    def __init__(self, data_by_timeframe: dict):
        self.data = data_by_timeframe
        self.analysis = {}
    
    def analyze(self, target_tf: str) -> dict:
        """
        Analiza el contexto multiframe para el timeframe objetivo.
        """
        tf_index = self.TIMEFRAME_HIERARCHY.index(target_tf)
        
        # Obtener tendencia del frame mayor
        if tf_index > 0:
            higher_tf = self.TIMEFRAME_HIERARCHY[tf_index - 1]
            higher_trend = self._get_trend(higher_tf)
        else:
            higher_trend = 'NEUTRAL'
        
        # Obtener zonas activas en frames mayores
        active_zones = []
        for i in range(tf_index):
            tf = self.TIMEFRAME_HIERARCHY[i]
            zones = self._get_active_zones(tf)
            active_zones.extend(zones)
        
        # Detectar convergencias
        convergences = self._detect_convergences(active_zones)
        
        return {
            'target_timeframe': target_tf,
            'higher_tf_trend': higher_trend,
            'active_zones': active_zones,
            'convergences': convergences,
            'bias': self._determine_bias(higher_trend, convergences)
        }
    
    def _get_trend(self, timeframe: str) -> str:
        """Determina la tendencia en un timeframe."""
        # Implementar basado en estructura de impulsos
        pass
    
    def _get_active_zones(self, timeframe: str) -> List[TrendLine]:
        """Obtiene zonas activas en un timeframe."""
        pass
    
    def _detect_convergences(self, zones: List[TrendLine]) -> List[dict]:
        """Detecta zonas que convergen (mismo precio aproximado)."""
        convergences = []
        tolerance = 0.01  # 1%
        
        for i, zone1 in enumerate(zones):
            for zone2 in zones[i+1:]:
                diff = abs(zone1.price - zone2.price) / zone1.price
                if diff <= tolerance:
                    convergences.append({
                        'zones': [zone1, zone2],
                        'price': (zone1.price + zone2.price) / 2,
                        'strength': 2 + (1 if zone1.confirmed else 0) + (1 if zone2.confirmed else 0)
                    })
        
        return convergences
    
    def _determine_bias(self, trend: str, convergences: List[dict]) -> str:
        """Determina el sesgo operativo."""
        if trend == 'BULLISH':
            return 'LONG_ONLY'
        elif trend == 'BEARISH':
            return 'SHORT_ONLY'
        else:
            return 'NEUTRAL'
```

---

# PARTE 8: CONVERGENCIAS

## 8.1 Definición
Una **convergencia** ocurre cuando 2 o más zonas de trabajo coinciden en el mismo nivel de precio.

## 8.2 Tipos de Convergencia

```
┌─────────────────────────────────────────────────────────────────┐
│                 TIPOS DE CONVERGENCIA                           │
├─────────────────────────────────────────────────────────────────┤
│  1. Etapa 1 + Etapa 1 (diferentes frames)                       │
│     Ejemplo: Soporte semanal + Soporte diario                   │
│     Fuerza: MUY ALTA                                            │
│                                                                 │
│  2. Etapa 1 + Etapa 2                                           │
│     Ejemplo: Resistencia semanal + Neckline de HCH              │
│     Fuerza: ALTA                                                │
│                                                                 │
│  3. Múltiples Etapa 1 del mismo frame                           │
│     Ejemplo: Horizontal + Inclinada cruzándose                  │
│     Fuerza: ALTA                                                │
│                                                                 │
│  4. Etapa 2 + Etapa 2                                           │
│     Ejemplo: Neckline + Línea de canal                          │
│     Fuerza: MEDIA                                               │
└─────────────────────────────────────────────────────────────────┘
```

```python
class ConvergenceDetector:
    def __init__(self, tolerance: float = 0.005):
        self.tolerance = tolerance
    
    def detect_convergences(self, zones: List[dict], current_price: float) -> List[dict]:
        """
        Detecta convergencias cerca del precio actual.
        """
        nearby_zones = []
        
        for zone in zones:
            zone_price = zone['price']
            distance = abs(current_price - zone_price) / current_price
            
            if distance <= self.tolerance * 3:  # Zonas cercanas
                nearby_zones.append(zone)
        
        # Buscar convergencias entre zonas cercanas
        convergences = []
        processed = set()
        
        for i, zone1 in enumerate(nearby_zones):
            if i in processed:
                continue
            
            converging = [zone1]
            
            for j, zone2 in enumerate(nearby_zones[i+1:], i+1):
                if j in processed:
                    continue
                
                diff = abs(zone1['price'] - zone2['price']) / zone1['price']
                if diff <= self.tolerance:
                    converging.append(zone2)
                    processed.add(j)
            
            if len(converging) >= 2:
                convergences.append({
                    'zones': converging,
                    'count': len(converging),
                    'avg_price': sum(z['price'] for z in converging) / len(converging),
                    'strength': self._calculate_strength(converging)
                })
        
        return sorted(convergences, key=lambda x: x['strength'], reverse=True)
    
    def _calculate_strength(self, zones: List[dict]) -> float:
        """
        Calcula la fuerza de una convergencia.
        """
        strength = len(zones)  # Base: número de zonas
        
        for zone in zones:
            # Bonus por confirmación
            if zone.get('confirmed', False):
                strength += 0.5
            
            # Bonus por timeframe mayor
            tf_weights = {'1M': 3, '1w': 2.5, '1d': 2, '4h': 1.5, '1h': 1, '15m': 0.5}
            strength += tf_weights.get(zone.get('timeframe', '1h'), 1)
            
            # Bonus por Etapa 1 vs Etapa 2
            if zone.get('stage') == 1:
                strength += 0.5
        
        return strength
```

---

# PARTE 9: ONDAS DE ELLIOTT

## 9.1 Introducción
Las Ondas de Elliott nos ayudan a saber **DÓNDE** estamos en el ciclo del mercado y **QUÉ** esperar a continuación.

## 9.2 Estructura Básica

```
┌─────────────────────────────────────────────────────────────────┐
│              ESTRUCTURA DE ONDAS DE ELLIOTT                     │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ONDAS IMPULSIVAS (a favor de tendencia): 5 ondas              │
│                                                                 │
│         (5)                                                     │
│          /\                                                     │
│    (3)  /  \                                                    │
│     /\ /    \                                                   │
│    /  X      \                                                  │
│   /  / \(4)   \                                                 │
│  /  /   \      \                                                │
│ (1)/     \      \                                               │
│  /        \(2)   \                                              │
│ /                 \                                             │
│                                                                 │
│  Reglas:                                                        │
│  • Onda 2 NO puede retroceder más del 100% de onda 1           │
│  • Onda 3 NO puede ser la más corta de las impulsivas          │
│  • Onda 4 NO puede solapar con territorio de onda 1            │
│                                                                 │
│  ONDAS CORRECTIVAS (contra tendencia): 3 ondas (A-B-C)         │
│                                                                 │
│  \                                                              │
│   \  (B)                                                        │
│    \ /\                                                         │
│     X  \                                                        │
│    /    \(C)                                                    │
│   /(A)   \                                                      │
│  /        \                                                     │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

## 9.3 Implementación de Elliott

```python
class ElliottWaveDetector:
    """
    Detector de Ondas de Elliott.
    Identifica en qué fase del ciclo está el precio.
    """
    
    def __init__(self):
        self.rules = ElliottRules()
    
    def analyze_wave_position(self, swings: List[SwingPoint]) -> dict:
        """
        Analiza la posición actual en el conteo de Elliott.
        """
        if len(swings) < 5:
            return {'position': 'INSUFFICIENT_DATA'}
        
        # Intentar identificar estructura impulsiva
        impulse = self._try_identify_impulse(swings)
        
        if impulse['valid']:
            return {
                'structure': 'IMPULSE',
                'current_wave': impulse['current_wave'],
                'completion': impulse['completion_percent'],
                'next_expected': impulse['next_expected'],
                'targets': impulse['targets']
            }
        
        # Intentar identificar estructura correctiva
        corrective = self._try_identify_corrective(swings)
        
        if corrective['valid']:
            return {
                'structure': 'CORRECTIVE',
                'current_wave': corrective['current_wave'],
                'completion': corrective['completion_percent'],
                'next_expected': corrective['next_expected'],
                'targets': corrective['targets']
            }
        
        return {'position': 'UNCLEAR', 'reason': 'No se pudo identificar estructura clara'}
    
    def _try_identify_impulse(self, swings: List[SwingPoint]) -> dict:
        """Intenta identificar estructura impulsiva de 5 ondas."""
        
        # Necesitamos al menos 5 swings alternados
        if len(swings) < 5:
            return {'valid': False}
        
        # Extraer últimos 5 swings relevantes
        recent = swings[-9:]  # Buffer extra para análisis
        
        # Buscar patrón 1-2-3-4-5
        for i in range(len(recent) - 4):
            wave1_start = recent[i]
            wave1_end = recent[i+1]
            wave2_end = recent[i+2]
            wave3_end = recent[i+3]
            wave4_end = recent[i+4]
            
            # Validar reglas
            if not self.rules.validate_impulse(
                wave1_start, wave1_end, wave2_end, wave3_end, wave4_end
            ):
                continue
            
            # Estructura válida encontrada
            # Determinar en qué onda estamos
            current_price = swings[-1].price
            
            wave_position = self._determine_wave_position(
                wave1_start, wave1_end, wave2_end, wave3_end, wave4_end, current_price
            )
            
            return {
                'valid': True,
                'current_wave': wave_position['wave'],
                'completion_percent': wave_position['completion'],
                'next_expected': wave_position['next'],
                'targets': self._calculate_targets(
                    wave1_start, wave1_end, wave2_end, wave3_end, wave4_end
                )
            }
        
        return {'valid': False}
    
    def _try_identify_corrective(self, swings: List[SwingPoint]) -> dict:
        """Intenta identificar estructura correctiva A-B-C."""
        
        if len(swings) < 3:
            return {'valid': False}
        
        recent = swings[-5:]
        
        for i in range(len(recent) - 2):
            wave_a_start = recent[i]
            wave_a_end = recent[i+1]
            wave_b_end = recent[i+2]
            
            # Validar patrón correctivo básico
            if self.rules.validate_corrective(wave_a_start, wave_a_end, wave_b_end):
                return {
                    'valid': True,
                    'current_wave': 'C' if len(recent) > i + 3 else 'B',
                    'completion_percent': self._calculate_correction_completion(
                        wave_a_start, wave_a_end, wave_b_end
                    ),
                    'next_expected': 'IMPULSE' if len(recent) > i + 3 else 'WAVE_C',
                    'targets': self._calculate_corrective_targets(
                        wave_a_start, wave_a_end, wave_b_end
                    )
                }
        
        return {'valid': False}


class ElliottRules:
    """Reglas de validación para Ondas de Elliott."""
    
    def validate_impulse(self, w1_start, w1_end, w2_end, w3_end, w4_end) -> bool:
        """
        Valida las 3 reglas principales de ondas impulsivas.
        """
        # Regla 1: Onda 2 no retrocede más del 100% de onda 1
        wave1_size = abs(w1_end.price - w1_start.price)
        wave2_retrace = abs(w2_end.price - w1_end.price)
        
        if wave2_retrace >= wave1_size:
            return False
        
        # Regla 2: Onda 3 no es la más corta
        wave3_size = abs(w3_end.price - w2_end.price)
        wave5_estimated = wave1_size  # Estimación conservadora
        
        if wave3_size < wave1_size and wave3_size < wave5_estimated:
            return False
        
        # Regla 3: Onda 4 no solapa con onda 1
        if w1_start.price < w1_end.price:  # Impulso alcista
            if w4_end.price < w1_end.price:
                return False
        else:  # Impulso bajista
            if w4_end.price > w1_end.price:
                return False
        
        return True
    
    def validate_corrective(self, a_start, a_end, b_end) -> bool:
        """Valida estructura correctiva básica."""
        # B no puede superar el inicio de A
        if a_start.price < a_end.price:  # A es bajista
            return b_end.price < a_start.price
        else:  # A es alcista
            return b_end.price > a_start.price
```

## 9.4 Integración con Fortis

```python
class FortisElliottIntegration:
    """
    Integra el análisis de Elliott con las zonas de Fortis.
    """
    
    def get_trading_bias(self, elliott_position: dict, fortis_zones: List[TrendLine]) -> dict:
        """
        Combina Elliott con Fortis para determinar el sesgo operativo.
        """
        wave = elliott_position.get('current_wave', '')
        structure = elliott_position.get('structure', '')
        
        # Determinar sesgo según posición en Elliott
        if structure == 'IMPULSE':
            if wave in ['1', '3', '5']:
                bias = 'WITH_TREND'  # Operar a favor
                confidence = 'HIGH' if wave == '3' else 'MEDIUM'
            else:  # Ondas 2, 4
                bias = 'WAIT_OR_COUNTER'
                confidence = 'LOW'
        
        elif structure == 'CORRECTIVE':
            if wave in ['A', 'C']:
                bias = 'COUNTER_TREND'
                confidence = 'MEDIUM'
            else:  # Onda B
                bias = 'WAIT'
                confidence = 'LOW'
        
        else:
            bias = 'NEUTRAL'
            confidence = 'LOW'
        
        # Validar con zonas de Fortis
        recommendations = []
        
        for zone in fortis_zones:
            if zone.active:
                zone_bias = 'LONG' if zone.line_type == 'SUPPORT' else 'SHORT'
                
                # Verificar alineación con Elliott
                if bias == 'WITH_TREND':
                    if (elliott_position.get('trend_direction') == 'BULLISH' and zone_bias == 'LONG') or \
                       (elliott_position.get('trend_direction') == 'BEARISH' and zone_bias == 'SHORT'):
                        recommendations.append({
                            'zone': zone,
                            'action': zone_bias,
                            'alignment': 'ALIGNED',
                            'priority': 'HIGH'
                        })
        
        return {
            'elliott_bias': bias,
            'confidence': confidence,
            'recommended_zones': recommendations
        }
```

---

# PARTE 10: DIVERGENCIAS

## 10.1 Definición
Una **divergencia** ocurre cuando el precio y un indicador (RSI, MACD) muestran información contradictoria.

## 10.2 Tipos de Divergencias

```
┌─────────────────────────────────────────────────────────────────┐
│                  TIPOS DE DIVERGENCIAS                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  DIVERGENCIA REGULAR (Señal de REVERSIÓN):                      │
│  ───────────────────────────────────────                        │
│  Alcista: Precio hace LOWER LOW, Indicador hace HIGHER LOW      │
│           → El movimiento bajista pierde fuerza                 │
│           → Probable cambio a alcista                           │
│                                                                 │
│  Bajista: Precio hace HIGHER HIGH, Indicador hace LOWER HIGH    │
│           → El movimiento alcista pierde fuerza                 │
│           → Probable cambio a bajista                           │
│                                                                 │
│  DIVERGENCIA OCULTA (Señal de CONTINUACIÓN):                    │
│  ───────────────────────────────────────────                    │
│  Alcista: Precio hace HIGHER LOW, Indicador hace LOWER LOW      │
│           → La tendencia alcista mantiene fuerza                │
│           → Probable continuación alcista                       │
│                                                                 │
│  Bajista: Precio hace LOWER HIGH, Indicador hace HIGHER HIGH    │
│           → La tendencia bajista mantiene fuerza                │
│           → Probable continuación bajista                       │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

## 10.3 Implementación

```python
class DivergenceDetector:
    """
    Detecta divergencias entre precio e indicadores.
    Usa RSI como indicador principal.
    """
    
    def __init__(self, rsi_period: int = 14, lookback: int = 50):
        self.rsi_period = rsi_period
        self.lookback = lookback
    
    def calculate_rsi(self, candles: List[Candle]) -> List[float]:
        """Calcula el RSI."""
        closes = [c.close for c in candles]
        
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
        
        # Padding inicial
        return [50] * self.rsi_period + rsi_values
    
    def detect_divergence(self, candles: List[Candle]) -> Optional[dict]:
        """
        Detecta divergencias en las últimas velas.
        """
        if len(candles) < self.lookback:
            return None
        
        recent_candles = candles[-self.lookback:]
        rsi_values = self.calculate_rsi(recent_candles)
        
        # Encontrar swing points en precio
        price_highs = self._find_swing_highs(recent_candles)
        price_lows = self._find_swing_lows(recent_candles)
        
        # Encontrar swing points en RSI
        rsi_highs = self._find_indicator_highs(rsi_values, price_highs)
        rsi_lows = self._find_indicator_lows(rsi_values, price_lows)
        
        # Buscar divergencia regular bajista
        if len(price_highs) >= 2 and len(rsi_highs) >= 2:
            if price_highs[-1]['price'] > price_highs[-2]['price']:  # Higher high en precio
                if rsi_highs[-1]['value'] < rsi_highs[-2]['value']:  # Lower high en RSI
                    return {
                        'type': 'REGULAR_BEARISH',
                        'signal': 'SELL',
                        'description': 'Precio hace higher high, RSI hace lower high',
                        'strength': self._calculate_strength(
                            price_highs[-2]['price'], price_highs[-1]['price'],
                            rsi_highs[-2]['value'], rsi_highs[-1]['value']
                        ),
                        'price_points': [price_highs[-2], price_highs[-1]],
                        'rsi_points': [rsi_highs[-2], rsi_highs[-1]]
                    }
        
        # Buscar divergencia regular alcista
        if len(price_lows) >= 2 and len(rsi_lows) >= 2:
            if price_lows[-1]['price'] < price_lows[-2]['price']:  # Lower low en precio
                if rsi_lows[-1]['value'] > rsi_lows[-2]['value']:  # Higher low en RSI
                    return {
                        'type': 'REGULAR_BULLISH',
                        'signal': 'BUY',
                        'description': 'Precio hace lower low, RSI hace higher low',
                        'strength': self._calculate_strength(
                            price_lows[-2]['price'], price_lows[-1]['price'],
                            rsi_lows[-2]['value'], rsi_lows[-1]['value']
                        ),
                        'price_points': [price_lows[-2], price_lows[-1]],
                        'rsi_points': [rsi_lows[-2], rsi_lows[-1]]
                    }
        
        # Buscar divergencia oculta alcista
        if len(price_lows) >= 2 and len(rsi_lows) >= 2:
            if price_lows[-1]['price'] > price_lows[-2]['price']:  # Higher low en precio
                if rsi_lows[-1]['value'] < rsi_lows[-2]['value']:  # Lower low en RSI
                    return {
                        'type': 'HIDDEN_BULLISH',
                        'signal': 'BUY_CONTINUATION',
                        'description': 'Precio hace higher low, RSI hace lower low',
                        'strength': self._calculate_strength(
                            price_lows[-2]['price'], price_lows[-1]['price'],
                            rsi_lows[-2]['value'], rsi_lows[-1]['value']
                        )
                    }
        
        # Buscar divergencia oculta bajista
        if len(price_highs) >= 2 and len(rsi_highs) >= 2:
            if price_highs[-1]['price'] < price_highs[-2]['price']:  # Lower high en precio
                if rsi_highs[-1]['value'] > rsi_highs[-2]['value']:  # Higher high en RSI
                    return {
                        'type': 'HIDDEN_BEARISH',
                        'signal': 'SELL_CONTINUATION',
                        'description': 'Precio hace lower high, RSI hace higher high',
                        'strength': self._calculate_strength(
                            price_highs[-2]['price'], price_highs[-1]['price'],
                            rsi_highs[-2]['value'], rsi_highs[-1]['value']
                        )
                    }
        
        return None
    
    def _find_swing_highs(self, candles: List[Candle], window: int = 5) -> List[dict]:
        """Encuentra máximos locales."""
        highs = []
        for i in range(window, len(candles) - window):
            is_high = True
            for j in range(i - window, i + window + 1):
                if j != i and candles[j].high >= candles[i].high:
                    is_high = False
                    break
            if is_high:
                highs.append({'idx': i, 'price': candles[i].high})
        return highs
    
    def _find_swing_lows(self, candles: List[Candle], window: int = 5) -> List[dict]:
        """Encuentra mínimos locales."""
        lows = []
        for i in range(window, len(candles) - window):
            is_low = True
            for j in range(i - window, i + window + 1):
                if j != i and candles[j].low <= candles[i].low:
                    is_low = False
                    break
            if is_low:
                lows.append({'idx': i, 'price': candles[i].low})
        return lows
    
    def _find_indicator_highs(self, values: List[float], price_highs: List[dict]) -> List[dict]:
        """Encuentra valores del indicador en los máximos de precio."""
        return [{'idx': h['idx'], 'value': values[h['idx']]} for h in price_highs if h['idx'] < len(values)]
    
    def _find_indicator_lows(self, values: List[float], price_lows: List[dict]) -> List[dict]:
        """Encuentra valores del indicador en los mínimos de precio."""
        return [{'idx': l['idx'], 'value': values[l['idx']]} for l in price_lows if l['idx'] < len(values)]
    
    def _calculate_strength(self, price1, price2, ind1, ind2) -> float:
        """Calcula la fuerza de la divergencia."""
        price_change = abs(price2 - price1) / price1
        ind_change = abs(ind2 - ind1) / max(ind1, 1)
        return min(1.0, (price_change + ind_change) * 5)
```

---

# PARTE 11: CONTEXTO DINÁMICO

## 11.1 Concepto
El **contexto** permite revalidar estructuras pasadas con información nueva.

```
┌─────────────────────────────────────────────────────────────────┐
│                   REGLAS DE CONTEXTO                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  EN LO MÁS RECIENTE → SER SUPER ESTRICTO                        │
│  • Aplicar reglas a rajatabla                                   │
│  • Cualquier ruptura de check = marcar como ruptura             │
│  • Cualquier estructura = validar como estructura               │
│                                                                 │
│  CONFORME PASA EL TIEMPO → SER MÁS PERMISIVO                    │
│  • Preguntarse: ¿Fue realmente ruptura o fue reacción?          │
│  • Revalidar pivotes que parecían confirmados                   │
│  • Simplificar estructuras que resultan ser ruido               │
│                                                                 │
│  BENEFICIO:                                                     │
│  • Mapas más limpios y precisos                                 │
│  • Menos líneas innecesarias                                    │
│  • Mejor identificación de zonas importantes                    │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

## 11.2 Implementación

```python
class ContextManager:
    """
    Gestiona el contexto dinámico del mapa.
    Permite revalidar estructuras con información posterior.
    """
    
    def __init__(self, strictness_decay_candles: int = 20):
        self.strictness_decay = strictness_decay_candles
        self.pending_validations = []
    
    def get_strictness_level(self, candles_since_event: int) -> float:
        """
        Retorna el nivel de estrictez según qué tan reciente es el evento.
        1.0 = máxima estrictez (evento reciente)
        0.5 = mínima estrictez (evento antiguo)
        """
        if candles_since_event <= 3:
            return 1.0
        elif candles_since_event >= self.strictness_decay:
            return 0.5
        else:
            # Decaimiento lineal
            return 1.0 - (0.5 * (candles_since_event - 3) / (self.strictness_decay - 3))
    
    def should_revalidate_pivot(self, pivot: Pivot, current_candles: List[Candle]) -> dict:
        """
        Determina si un pivote debe ser revalidado.
        """
        candles_since = len(current_candles) - pivot.idx
        strictness = self.get_strictness_level(candles_since)
        
        if strictness >= 0.9:
            # Muy reciente - no revalidar
            return {'should_revalidate': False, 'reason': 'Evento muy reciente'}
        
        # Analizar comportamiento posterior
        subsequent_candles = current_candles[pivot.idx:]
        
        # ¿El precio regresó a la zona del pivote?
        pivot_zone_high = pivot.price * 1.005
        pivot_zone_low = pivot.price * 0.995
        
        returned_to_zone = any(
            pivot_zone_low <= c.close <= pivot_zone_high 
            for c in subsequent_candles[5:]  # Después de 5 velas
        )
        
        if returned_to_zone:
            # El precio regresó - posible que no fuera ruptura real
            return {
                'should_revalidate': True,
                'reason': 'Precio regresó a zona del pivote',
                'suggestion': 'Verificar si fue reacción en lugar de ruptura'
            }
        
        return {'should_revalidate': False, 'reason': 'Comportamiento consistente'}
    
    def revalidate_structure(self, pivots: List[Pivot], candles: List[Candle]) -> List[Pivot]:
        """
        Revalida la estructura completa y elimina pivotes inválidos.
        """
        valid_pivots = []
        
        for pivot in pivots:
            validation = self.should_revalidate_pivot(pivot, candles)
            
            if not validation['should_revalidate']:
                valid_pivots.append(pivot)
            else:
                # Realizar revalidación
                if self._confirm_pivot_validity(pivot, candles):
                    valid_pivots.append(pivot)
                # Si no es válido, simplemente no lo agregamos
        
        return valid_pivots
    
    def _confirm_pivot_validity(self, pivot: Pivot, candles: List[Candle]) -> bool:
        """
        Confirma si un pivote es realmente válido tras revalidación.
        """
        subsequent = candles[pivot.idx:]
        
        if len(subsequent) < 10:
            return True  # Muy poco contexto, mantener
        
        # Verificar si hubo continuación en la dirección del pivote
        if pivot.pivot_type == 'HIGH':
            # Para un máximo, el precio debió bajar significativamente después
            min_after = min(c.low for c in subsequent[:20])
            drop_percent = (pivot.price - min_after) / pivot.price
            return drop_percent > 0.02  # Al menos 2% de caída
        else:
            # Para un mínimo, el precio debió subir significativamente después
            max_after = max(c.high for c in subsequent[:20])
            rise_percent = (max_after - pivot.price) / pivot.price
            return rise_percent > 0.02  # Al menos 2% de subida
```

---

# PARTE 12: GESTIÓN DE RIESGO

## 12.1 Cálculo de Stop Loss

```python
class StopLossCalculator:
    """
    Calcula el stop loss TÉCNICO basado en la estructura.
    El stop debe estar en un lugar que invalide la tesis del trade.
    """
    
    def __init__(self, buffer_percent: float = 0.001):
        self.buffer = buffer_percent
    
    def calculate_stop(self, entry: float, direction: str, 
                       trigger_candles: List[Candle], 
                       zone: TrendLine) -> dict:
        """
        El stop loss debe estar:
        1. Pasando el patrón de gatillo, O
        2. Pasando la línea de tendencia
        
        Se usa el que esté MÁS ALEJADO (más seguro).
        """
        if direction == 'BULLISH':
            # Stop debajo del mínimo del patrón
            pattern_low = min(c.low for c in trigger_candles)
            stop_by_pattern = pattern_low * (1 - self.buffer)
            
            # Stop debajo de la línea de soporte
            stop_by_line = zone.price * (1 - self.buffer)
            
            # Usar el más alejado (más bajo para long)
            final_stop = min(stop_by_pattern, stop_by_line)
            
        else:  # BEARISH
            # Stop arriba del máximo del patrón
            pattern_high = max(c.high for c in trigger_candles)
            stop_by_pattern = pattern_high * (1 + self.buffer)
            
            # Stop arriba de la línea de resistencia
            stop_by_line = zone.price * (1 + self.buffer)
            
            # Usar el más alejado (más alto para short)
            final_stop = max(stop_by_pattern, stop_by_line)
        
        risk_percent = abs(entry - final_stop) / entry * 100
        
        return {
            'stop_loss': final_stop,
            'stop_by_pattern': stop_by_pattern,
            'stop_by_line': stop_by_line,
            'risk_percent': risk_percent
        }
```

## 12.2 Cálculo de Take Profits

```python
class TakeProfitCalculator:
    """
    Calcula los take profits basados en:
    1. La siguiente zona ACTIVA
    2. Ratios fijos (1:1, 1.5:1, 2:1)
    """
    
    def calculate_targets(self, entry: float, stop: float, direction: str,
                         active_zones: List[TrendLine]) -> dict:
        """
        Calcula múltiples niveles de take profit.
        """
        risk = abs(entry - stop)
        
        # TPs por ratio fijo
        if direction == 'BULLISH':
            tp1_ratio = entry + risk * 1.0    # 1:1
            tp2_ratio = entry + risk * 1.5    # 1.5:1
            tp3_ratio = entry + risk * 2.0    # 2:1
        else:
            tp1_ratio = entry - risk * 1.0
            tp2_ratio = entry - risk * 1.5
            tp3_ratio = entry - risk * 2.0
        
        # Buscar siguiente zona activa
        next_zone = self._find_next_zone(entry, direction, active_zones)
        
        if next_zone:
            tp_by_zone = next_zone.price
        else:
            tp_by_zone = tp2_ratio  # Default al 1.5:1 si no hay zona
        
        # Calcular ratios
        if direction == 'BULLISH':
            ratio_to_zone = (tp_by_zone - entry) / risk if risk > 0 else 0
        else:
            ratio_to_zone = (entry - tp_by_zone) / risk if risk > 0 else 0
        
        return {
            'tp1': tp1_ratio,
            'tp2': tp2_ratio,
            'tp3': tp3_ratio,
            'tp_zone': tp_by_zone,
            'next_zone': next_zone,
            'ratio_to_zone': ratio_to_zone,
            'risk_amount': risk
        }
    
    def _find_next_zone(self, entry: float, direction: str, 
                        zones: List[TrendLine]) -> Optional[TrendLine]:
        """
        Encuentra la siguiente zona activa en la dirección del trade.
        """
        if direction == 'BULLISH':
            # Buscar resistencia más cercana arriba
            candidates = [z for z in zones if z.active and 
                         z.line_type == 'RESISTANCE' and z.price > entry]
            if candidates:
                return min(candidates, key=lambda z: z.price)
        else:
            # Buscar soporte más cercano abajo
            candidates = [z for z in zones if z.active and 
                         z.line_type == 'SUPPORT' and z.price < entry]
            if candidates:
                return max(candidates, key=lambda z: z.price)
        
        return None
```

---

# PARTE 13: SEÑALES Y ALERTAS

## 13.1 Estructura de Señal Completa

```python
@dataclass
class Signal:
    # Identificación
    symbol: str
    timeframe: str
    timestamp: datetime
    candle_idx: int
    
    # Dirección y tipo
    direction: str  # 'BULLISH' o 'BEARISH'
    signal_type: str  # 'REVERSAL' o 'CONTINUATION'
    
    # Zona de trabajo
    zone_type: str  # 'STAGE1_SUPPORT', 'STAGE1_RESISTANCE', 'STAGE2_PATTERN', etc.
    zone_price: float
    zone_timeframe: str
    zone_touches: int
    zone_confirmed: bool
    
    # Gatillo
    trigger_type: str  # 'ENGULFING', 'TWEEZER', 'PULLBACK', etc.
    trigger_quality: str  # 'IDEAL', 'MINIMUM'
    fifty_percent_valid: bool
    fifty_percent_value: float
    
    # Niveles
    entry_price: float
    stop_loss: float
    tp1: float
    tp2: float
    tp3: float
    tp_zone: float
    
    # Métricas
    risk_percent: float
    ratio: float
    
    # Contexto
    higher_tf_trend: str
    boxes_state: str  # 'ACCELERATING', 'DECELERATING', 'NEUTRAL'
    convergence_count: int
    divergence: Optional[str]
    elliott_position: Optional[str]
    
    # Filtros aplicados
    filters_passed: List[str]
    filters_failed: List[str]
    
    # Validación
    is_valid: bool
    rejection_reason: Optional[str]
    
    def to_telegram_message(self) -> str:
        """Genera mensaje formateado para Telegram."""
        emoji = "🟢" if self.direction == 'BULLISH' else "🔴"
        
        msg = f"""
{emoji} *SEÑAL FORTIS - {self.symbol} {self.timeframe}*

📊 *SETUP:*
• Dirección: {self.direction}
• Tipo: {self.signal_type}
• Zona: {self.zone_type} ({self.zone_timeframe})
• Línea: {'✅ CONFIRMADA' if self.zone_confirmed else '⚠️ NO CONFIRMADA'} ({self.zone_touches} toques)
• Gatillo: {self.trigger_type} ({self.trigger_quality})
• Regla 50%: {'✅' if self.fifty_percent_valid else '❌'} ({self.fifty_percent_value:.1%})

📍 *NIVELES:*
• Entrada: ${self.entry_price:,.2f}
• Stop Loss: ${self.stop_loss:,.2f} ({self.risk_percent:.1f}%)
• TP1 (1:1): ${self.tp1:,.2f}
• TP2 (1.5:1): ${self.tp2:,.2f}
• TP3 (2:1): ${self.tp3:,.2f}
• TP Zona: ${self.tp_zone:,.2f}

📈 *MÉTRICAS:*
• Ratio: {self.ratio:.2f}:1
• Riesgo: {self.risk_percent:.1f}%

🔍 *CONTEXTO:*
• Tendencia TF mayor: {self.higher_tf_trend}
• Cajas: {self.boxes_state}
• Convergencias: {self.convergence_count}
• Divergencia: {self.divergence or 'Ninguna'}
• Elliott: {self.elliott_position or 'N/A'}

⚙️ *FILTROS:*
✅ {chr(10).join(self.filters_passed) if self.filters_passed else 'N/A'}
{'❌ ' + chr(10).join(self.filters_failed) if self.filters_failed else ''}
"""
        return msg
```

---

# PARTE 14: MOTOR PRINCIPAL

## 14.1 Integración de Todos los Componentes

```python
class FortisEngine:
    """
    Motor principal que integra todos los componentes del Sistema Fortis.
    """
    
    def __init__(self, config: dict):
        self.config = config
        
        # Detectores de estructura
        self.movement_detector = MovementDetector()
        self.impulse_validator = ImpulseValidator()
        self.checkpoint_manager = CheckpointManager()
        self.box_analyzer = BoxAccelerationAnalyzer()
        
        # Detectores de zonas
        self.stage1_detector = Stage1Detector()
        self.stage2_detector = Stage2Detector()
        self.convergence_detector = ConvergenceDetector()
        
        # Detectores de gatillos
        self.trigger_detectors = {
            'ENGULFING': EngulfingDetector(),
            'TWEEZER': TweezerDetector(),
            'STAR': StarPatternDetector(),
            'FAKEOUT': FakeOutDetector(),
            'PULLBACK': PullbackDetector()
        }
        self.fifty_percent_rule = FiftyPercentRule()
        
        # Filtros avanzados
        self.divergence_detector = DivergenceDetector()
        self.elliott_detector = ElliottWaveDetector()
        self.multiframe_analyzer = MultiframeAnalyzer({})
        
        # Gestión de riesgo
        self.stop_calculator = StopLossCalculator()
        self.tp_calculator = TakeProfitCalculator()
        
        # Contexto
        self.context_manager = ContextManager()
    
    def analyze(self, candles: List[Candle], symbol: str, timeframe: str) -> Optional[Signal]:
        """
        Análisis completo para generar señal.
        """
        # 1. Detectar estructuras
        structures = self._analyze_structures(candles)
        
        # 2. Obtener zonas activas
        active_zones = self._get_active_zones(structures)
        
        if not active_zones:
            return None
        
        # 3. Verificar si precio está en zona
        current_price = candles[-1].close
        zones_in_range = self._get_zones_in_range(current_price, active_zones)
        
        if not zones_in_range:
            return None
        
        # 4. Para cada zona en rango, buscar gatillos
        for zone in zones_in_range:
            # Validar timeframe para gatillo
            if not can_trigger_in_timeframe(zone.timeframe, timeframe):
                continue
            
            # Determinar dirección esperada
            expected_direction = 'BULLISH' if zone.line_type == 'SUPPORT' else 'BEARISH'
            
            # Buscar gatillos
            trigger = self._detect_trigger(candles, zone, expected_direction)
            
            if trigger is None:
                continue
            
            # Validar regla del 50%
            fifty_result = self.fifty_percent_rule.validate(
                candles[-3:], zone.price, expected_direction, zone.line_type
            )
            
            if not fifty_result['valid']:
                continue
            
            # Calcular niveles
            stop_info = self.stop_calculator.calculate_stop(
                current_price, expected_direction, candles[-3:], zone
            )
            
            tp_info = self.tp_calculator.calculate_targets(
                current_price, stop_info['stop_loss'], expected_direction, active_zones
            )
            
            # Calcular ratio
            risk = abs(current_price - stop_info['stop_loss'])
            reward = abs(tp_info['tp_zone'] - current_price)
            ratio = reward / risk if risk > 0 else 0
            
            # Validar ratio mínimo
            if ratio < self.config.get('min_ratio', 1.0):
                continue
            
            # Obtener contexto
            context = self._get_context(candles, structures, active_zones)
            
            # Crear señal
            signal = Signal(
                symbol=symbol,
                timeframe=timeframe,
                timestamp=candles[-1].timestamp,
                candle_idx=len(candles) - 1,
                direction=expected_direction,
                signal_type=trigger['signal_type'],
                zone_type=f"STAGE1_{zone.line_type}",
                zone_price=zone.price,
                zone_timeframe=zone.timeframe,
                zone_touches=zone.touches,
                zone_confirmed=zone.confirmed,
                trigger_type=trigger['type'],
                trigger_quality=trigger.get('quality', 'STANDARD'),
                fifty_percent_valid=True,
                fifty_percent_value=fifty_result['percentage'],
                entry_price=current_price,
                stop_loss=stop_info['stop_loss'],
                tp1=tp_info['tp1'],
                tp2=tp_info['tp2'],
                tp3=tp_info['tp3'],
                tp_zone=tp_info['tp_zone'],
                risk_percent=stop_info['risk_percent'],
                ratio=ratio,
                higher_tf_trend=context['higher_tf_trend'],
                boxes_state=context['boxes_state'],
                convergence_count=context['convergence_count'],
                divergence=context.get('divergence'),
                elliott_position=context.get('elliott_position'),
                filters_passed=self._get_passed_filters(context),
                filters_failed=[],
                is_valid=True,
                rejection_reason=None
            )
            
            return signal
        
        return None
    
    def _analyze_structures(self, candles: List[Candle]) -> dict:
        """Analiza todas las estructuras del precio."""
        movements = []
        for i in range(1, len(candles)):
            mov = self.movement_detector.process_candle(candles[i], candles[i-1])
            if mov:
                movements.append(mov)
        
        # Detectar impulsos
        impulses = []
        # ... lógica de detección de impulsos
        
        # Detectar cajas
        boxes = self._detect_boxes(movements)
        
        return {
            'movements': movements,
            'impulses': impulses,
            'boxes': boxes,
            'pivots': self.stage1_detector.pivots
        }
    
    def _get_active_zones(self, structures: dict) -> List[TrendLine]:
        """Obtiene todas las zonas activas."""
        zones = []
        
        # Zonas de Etapa 1
        for pivot in structures.get('pivots', []):
            if pivot.line and pivot.line.active:
                zones.append(pivot.line)
        
        # Zonas de Etapa 2
        stage2_patterns = self.stage2_detector.detect_patterns(structures)
        for pattern in stage2_patterns:
            if hasattr(pattern, 'neckline'):
                zones.append(TrendLine(
                    price=pattern.neckline,
                    line_type='STAGE2',
                    creation_idx=pattern.creation_idx,
                    active=True
                ))
        
        return zones
    
    def _get_zones_in_range(self, price: float, zones: List[TrendLine], 
                           tolerance: float = 0.01) -> List[TrendLine]:
        """Obtiene zonas cercanas al precio actual."""
        return [
            z for z in zones 
            if abs(z.price - price) / price <= tolerance
        ]
    
    def _detect_trigger(self, candles: List[Candle], zone: TrendLine, 
                        direction: str) -> Optional[dict]:
        """Detecta gatillos válidos."""
        for name, detector in self.trigger_detectors.items():
            if name == 'PULLBACK':
                result = detector.detect(candles, zone.price, direction)
            elif name == 'FAKEOUT':
                result = detector.detect(candles[-1], zone.price, zone.line_type)
            else:
                result = detector.detect(candles, direction)
            
            if result and result.get('valid'):
                return {
                    'type': name,
                    'signal_type': 'CONTINUATION' if name == 'PULLBACK' else 'REVERSAL',
                    **result
                }
        
        return None
    
    def _get_context(self, candles: List[Candle], structures: dict, 
                    zones: List[TrendLine]) -> dict:
        """Obtiene el contexto completo."""
        # Tendencia de frame mayor
        higher_trend = 'NEUTRAL'  # Implementar con multiframe
        
        # Estado de cajas
        boxes_analysis = self.box_analyzer.analyze_acceleration(structures.get('boxes', []))
        
        # Convergencias
        convergences = self.convergence_detector.detect_convergences(
            [{'price': z.price} for z in zones], 
            candles[-1].close
        )
        
        # Divergencias
        divergence = self.divergence_detector.detect_divergence(candles)
        
        # Elliott
        swings = self._extract_swings(structures)
        elliott = self.elliott_detector.analyze_wave_position(swings)
        
        return {
            'higher_tf_trend': higher_trend,
            'boxes_state': boxes_analysis.get('state', 'NEUTRAL'),
            'convergence_count': len(convergences),
            'divergence': divergence.get('type') if divergence else None,
            'elliott_position': elliott.get('current_wave')
        }
    
    def _get_passed_filters(self, context: dict) -> List[str]:
        """Lista los filtros que pasó la señal."""
        passed = ['Zona activa', 'Gatillo válido', 'Regla 50%', 'Ratio >= 1:1']
        
        if context['convergence_count'] > 0:
            passed.append(f"Convergencia ({context['convergence_count']} zonas)")
        
        if context['divergence']:
            passed.append(f"Divergencia: {context['divergence']}")
        
        return passed
```

---

# PARTE 15: CONFIGURACIÓN Y PARÁMETROS

```python
CONFIG = {
    # Tolerancias
    'zone_tolerance': 0.005,           # 0.5% para zona de influencia
    'range_similarity_tolerance': 0.003, # 0.3% para tweezers
    'convergence_tolerance': 0.01,      # 1% para convergencias
    
    # Ratios
    'min_ratio': 1.0,                   # Ratio mínimo para operar
    
    # Stop Loss
    'stop_buffer_percent': 0.001,       # 0.1% buffer adicional
    
    # Swing Detection
    'swing_lookback': 5,                # Velas para detectar swings
    
    # Divergencias
    'rsi_period': 14,
    'divergence_lookback': 50,
    
    # Contexto
    'strictness_decay_candles': 20,     # Velas para decaimiento de estrictez
    
    # Símbolos y Timeframes
    'symbols': ['BTCUSDT', 'SOLUSDT', 'ETHUSDT', 'SUIUSDT', 'ZECUSDT'],
    'timeframes': ['1w', '1d', '4h', '1h'],
    
    # Filtros
    'filter_by_trend': True,            # Filtrar por tendencia de TF mayor
    'filter_by_divergence': True,       # Usar divergencias como filtro
    'use_elliott': False,               # Usar Elliott (avanzado)
    'require_convergence': False,       # Requerir convergencia
    'confirmed_lines_only': True,       # Solo operar líneas confirmadas
    
    # Alertas
    'telegram_enabled': True,
    'alert_on_zone_approach': True,     # Alertar cuando precio se acerca a zona
    'alert_on_trigger': True,           # Alertar cuando hay gatillo
}
```

---

# APÉNDICE A: GLOSARIO COMPLETO

| Término | Definición |
|---------|------------|
| Caja | Rango del último movimiento válido |
| Checkpoint | Extremo del último impulso (punto de control) |
| Convergencia | 2+ zonas de trabajo en el mismo nivel de precio |
| Divergencia | Discrepancia entre precio e indicador |
| Etapa 1 | Zonas de trabajo basadas en pivotes |
| Etapa 2 | Patrones chartistas |
| Falla | Ruptura de check sin estructura de impulso |
| Gatillo | Patrón que da la entrada |
| Impulso | 2+ movimientos en misma dirección con zig-zag |
| Movimiento | Sucesión de rangos en misma dirección |
| Pivote | Punto donde termina un impulso e inicia otro |
| Pullback | Retroceso después de ruptura para reentrar |
| Rango | High-Low de una vela |
| Ratio | Relación riesgo/beneficio |
| Regla 50% | Al menos 50% del patrón debe estar a favor |
| Reacción | Precio rebota en zona (genera pivote) |
| Strike | Precio atraviesa línea sin generar pivote |
| Trampa | Falsa señal que ejecuta stops y revierte |

---

**FIN DEL DOCUMENTO DE ESPECIFICACIONES v2.0**

*Este documento contiene TODAS las reglas del Sistema de Trading Fortis, incluyendo las reglas avanzadas de Elliott, Divergencias, Convergencias y Contexto Dinámico.*
