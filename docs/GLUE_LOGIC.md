# 816NIX Glue Logic Requirements

## Overview

This document describes the hardware glue logic required to implement the 816NIX memory map and peripheral addressing. The glue logic handles address decoding, chip selects, bank switching, and interrupt management.

## Design Philosophy

- Use discrete logic (74-series) for critical paths where possible
- CPLDs/GALs for complex decode logic
- Keep bank 0 decoding simple for 6502 compatibility
- Ensure wait-state generation for slower peripherals

## Clock Distribution

### System Clock
- **Input**: Crystal oscillator or can
- **Development**: 1 MHz
- **Production**: 10 MHz
- **Distribution**: Buffered to all devices

### Peripheral Clocks
- **6551 UARTs**: System clock (PHI2) or dedicated baud rate generator
- **6522 VIAs**: System clock (PHI2)
- **IDE**: Asynchronous (use strobes)

### Clock Signal Buffering
```
OSC → 74HC04 (inverter/buffer) → PHI2 → All devices
```

## Address Decoding - Bank 0

Bank 0 contains three regions requiring different chip selects:

### System RAM ($00:0000 - $00:3FFF) - 16KB
```
Decode Logic:
  /SRAM_CS = /A15 AND /A14

Signals: A15=0, A14=0
Device: 62256 (32KB SRAM, only use 16KB)
```

### Peripheral Space ($00:4000 - $00:BFFF) - 32KB
```
Decode Logic:
  PERIPH_EN = /A15 AND A14

Base at $4000: A15=0, A14=1
```

#### Peripheral Sub-Decoding

Using A4-A7 for peripheral selection (16-byte addressing):

| Device | Address | A7 | A6 | A5 | A4 | Chip Select Logic |
|--------|---------|----|----|----|----|-------------------|
| Local UART | $4000 | 0 | 0 | 0 | 0 | PERIPH_EN AND /A7 AND /A6 AND /A5 AND /A4 |
| LCD 6522 | $4010 | 0 | 0 | 0 | 1 | PERIPH_EN AND /A7 AND /A6 AND /A5 AND A4 |
| IDE 6522 | $4020 | 0 | 0 | 1 | 0 | PERIPH_EN AND /A7 AND /A6 AND A5 AND /A4 |
| User UART 0 | $4030 | 0 | 0 | 1 | 1 | PERIPH_EN AND /A7 AND /A6 AND A5 AND A4 |
| User UART 1 | $4040 | 0 | 1 | 0 | 0 | PERIPH_EN AND /A7 AND A6 AND /A5 AND /A4 |
| User UART 2 | $4050 | 0 | 1 | 0 | 1 | PERIPH_EN AND /A7 AND A6 AND /A5 AND A4 |
| User UART 3 | $4060 | 0 | 1 | 1 | 0 | PERIPH_EN AND /A7 AND A6 AND A5 AND /A4 |
| User UART 4 | $4070 | 0 | 1 | 1 | 1 | PERIPH_EN AND /A7 AND A6 AND A5 AND A4 |
| User UART 5 | $4080 | 1 | 0 | 0 | 0 | PERIPH_EN AND A7 AND /A6 AND /A5 AND /A4 |
| User UART 6 | $4090 | 1 | 0 | 0 | 1 | PERIPH_EN AND A7 AND /A6 AND /A5 AND A4 |

**Implementation Suggestion**: Use 74HC138 (3-to-8 decoder) or CPLD for peripheral decoding.

### System ROM ($00:C000 - $00:FFFF) - 32KB
```
Decode Logic:
  /ROM_CS = A15 AND A14

Signals: A15=1, A14=1
Device: 28C256 EEPROM (32KB) or SST39SF040 Flash
```

## Bank Switching Logic

The 65816 provides 8 bank address lines (A16-A23) that must be decoded.

### Bank Decoder Requirements

Bank selection determines which physical memory/device is accessed:

```
Bank $00: System Bank (decoded as above)
Bank $01: Extended ROM (64KB)
Banks $02-$0F: Not used (return $FF or NOP on read)
Banks $10-$1D: User Banks (7 users × 2 banks)
Banks $1E-$3D: System RAM (2MB)
Banks $3E-$FF: Future expansion
```

### Implementation Options

#### Option 1: Full Discrete Logic
- Multiple 74HC138 decoders cascaded
- Bank address lines A16-A23 decoded to bank select lines
- Complex but fully customizable

#### Option 2: CPLD (Recommended)
- Single CPLD (ATF1504 or similar)
- Inputs: A16-A23, A14-A15, PHI2, R/W
- Outputs: Chip selects for all memory regions
- Programmable, easier to modify

#### Option 3: Hybrid
- CPLD for bank decoding
- Discrete 74-series for peripheral decoding
- Good balance of flexibility and simplicity

## Memory Device Organization

### Bank $00 - System Bank
- 62256 SRAM (32KB, use 16KB)
- 28C256 EEPROM (32KB)
- Peripherals (see peripheral decoding above)

### Bank $01 - Extended ROM
- 28C256 EEPROM or 27C512 EPROM (64KB)
- Or banked into larger Flash device

### Banks $10-$1D - User Banks
Each user needs:
- 64KB SRAM (first bank: 48KB usable after UART space)
- 64KB SRAM (second bank: reserved, likely all RAM)

**Implementation**:
- Could use individual 62256 chips (32KB each, need 2 per bank)
- Or modern SRAM chips (512KB+) with bank switching
- User bank selection maps to SRAM chip address lines

### Banks $1E-$3D - System RAM (2MB)
- Use modern SRAM: AS7C34096A (512KB × 4 = 2MB)
- Or Alliance AS6C4008 (512KB × 4 = 2MB)
- Bank lines drive high-order address lines on RAM

## Wait State Generation

Some peripherals may require wait states, especially at 10MHz.

### Devices Requiring Wait States
- **6551 UART**: May need 1 wait state at 10MHz
- **6522 VIA**: May need 1 wait state at 10MHz
- **ROM/EEPROM**: Check access time (70ns minimum for 10MHz)
- **SRAM**: Fast SRAM (55ns or faster) recommended

### Wait State Implementation
```
Use 65816 RDY pin:
  - Generate RDY LOW during peripheral access
  - Use PHI2 and device chip select to generate delay
  - Release RDY after appropriate cycles
```

**Circuit Suggestion**:
```
Peripheral_CS → D flip-flop (clocked by PHI2) → RDY (inverted)
Reset flip-flop after 1-2 cycles
```

## Interrupt Management

### Interrupt Sources
1. Local Console UART (6551)
2. 7× Remote User UARTs (6551)
3. LCD Controller (6522) - optional
4. IDE Controller (6522)

### Interrupt Lines

#### Option 1: Daisy Chain (Simple)
```
All IRQ sources → Wired-OR → 65816 /IRQ
Software polls status registers to find source
```

#### Option 2: Priority Encoder (Recommended)
```
Use 74HC148 (8-to-3 priority encoder):
  Input 0 (highest): Local UART /IRQ
  Input 1: IDE 6522 /IRQ
  Input 2-7: User UARTs /IRQ

Outputs provide 3-bit interrupt vector
Read via I/O port or latch to memory-mapped register
```

#### Option 3: Full Vectored (Advanced)
```
CPLD generates unique interrupt vectors
Each IRQ source gets unique vector number
Vector table lookup in ROM
Fastest response, most complex
```

### IRQ and NMI
- **IRQ**: Maskable interrupt (connected as above)
- **NMI**: Non-maskable interrupt (reserved for critical errors)
  - Could connect to power fail detector
  - Or manual reset button
  - Or watchdog timeout

## Reset Circuitry

### Power-On Reset
```
Components:
  - Reset supervisor IC (e.g., DS1233)
  - OR manual reset button
  - Generates clean /RES signal
  - Hold reset for >200ms after power stable
```

### Reset Distribution
```
/RES → All devices:
  - 65816 /RES
  - All 6551 /RES
  - All 6522 /RES
  - Memory (if needed)
```

## Read/Write Control

The 65816 provides separate R/W signals, but some devices need /OE and /WE.

### Signal Generation
```
/OE (Output Enable) = R/W AND PHI2
/WE (Write Enable) = /R/W AND PHI2
```

For 65xx family peripherals (6551, 6522):
```
Direct connection of R/W and PHI2 (as CS)
```

## Example Glue Logic Block Diagram

```
65816 CPU
├─ A0-A15 ──────┐
├─ A16-A23 ─────┼──→ Bank Decoder (CPLD)
├─ R/W ─────────┼──→ R/W Signal Generator
├─ PHI2 ────────┼──→ Clock Distribution
├─ /IRQ ←───────┼──← Priority Encoder (74HC148)
├─ /NMI ←───────┼──← Reset/NMI Logic
└─ RDY ←────────┼──← Wait State Generator
                │
Bank Decoder ───┼──→ /ROM_CS (Bank 0 & 1)
                ├──→ /SRAM_CS (Bank 0 low)
                ├──→ PERIPH_EN
                ├──→ User Bank Selects
                └──→ System RAM Selects

Peripheral Decoder (74HC138)
├─ Input: A4-A7, PERIPH_EN
└─ Outputs:
   ├─ /LOCAL_UART_CS
   ├─ /LCD_CS
   ├─ /IDE_CS
   └─ /USER_UART_0_6_CS (7 signals)
```

## Bill of Materials (Glue Logic)

### Core Logic
- 1× CPLD (ATF1504AS or similar) - Bank decoding
- 2× 74HC138 (3-to-8 decoder) - Peripheral decoding
- 1× 74HC148 (8-to-3 priority encoder) - Interrupt priority
- 2× 74HC00 (NAND gates) - General glue logic
- 2× 74HC04 (Inverters) - Signal inversion
- 1× 74HC74 (Dual D flip-flop) - Wait state generation
- 1× DS1233 or similar - Reset supervisor

### Buffers/Drivers
- 2× 74HC245 (Bus transceiver) - Data bus buffering
- 1× 74HC373 (Latch) - Address latch if needed

### Passive Components
- Resistors for pull-ups (IRQ lines)
- Bypass capacitors (0.1µF) for all ICs

## Pin Count Considerations

### 65816 CPU
- 40-pin DIP package
- All address/data/control available

### Peripherals per Device
- 6551 UART: 28-pin DIP (×8 devices = need routing)
- 6522 VIA: 40-pin DIP (×2 devices)

**Total IC count estimate**: 20-30 chips depending on implementation.

## PCB Layout Considerations

1. **Power planes**: Separate +5V and GND planes
2. **Decoupling**: 0.1µF cap at each IC
3. **Clock routing**: Short, direct paths from oscillator
4. **Address/Data buses**: Keep traces equal length where possible
5. **Serial I/O**: Separate from high-speed signals

## Development vs Production

### Development Board (1 MHz)
- Wire-wrap or breadboard friendly
- DIP packages for all ICs
- Test points for all critical signals
- LEDs for status indication
- Simpler glue logic acceptable

### Production Board (10 MHz)
- PCB with proper ground planes
- Surface mount option for smaller size
- Optimized signal routing
- May need faster logic families (AC/ACT)

## Testing Strategy

1. **Phase 1**: Get Bank 0 working (ROM, RAM, local UART)
2. **Phase 2**: Add LCD and basic peripherals
3. **Phase 3**: Add user UARTs one at a time
4. **Phase 4**: Implement bank switching for user banks
5. **Phase 5**: Add system RAM banks
6. **Phase 6**: Add IDE controller

## Recommended Logic Simulator

For testing glue logic before building:
- Logisim Evolution
- Digital
- Or HDL simulation (VHDL/Verilog) if using CPLD

## Next Steps

1. Choose CPLD vs discrete implementation
2. Create detailed schematics in KiCad or Eagle
3. Simulate address decoding logic
4. Build prototype on breadboard
5. Test with simple monitor program
