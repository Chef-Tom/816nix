# 816NIX Peripheral Address Map

## Bank 0 Peripheral Space ($00:4000 - $00:7FFF)

Total peripheral space: 16KB (sufficient for all system peripherals with room for expansion)

## Peripheral Allocation

| Address Range | Size | Device | Description |
|---------------|------|--------|-------------|
| $00:4000-$00:400F | 16B | Local UART | WDC 6551 ACIA - Local console/terminal |
| $00:4010-$00:401F | 16B | LCD Controller | 6522 VIA - 4x20 LCD display |
| $00:4020-$00:402F | 16B | IDE Controller | 6522 VIA - IDE/ATA interface |
| $00:4030-$00:7FFF | ~16KB | Reserved | Future expansion (RTC, GPIO, etc.) |

## WDC 6551 ACIA Register Map

Each UART occupies 4 registers (mirrored 4 times in 16-byte space):

| Offset | Register | R/W | Description |
|--------|----------|-----|-------------|
| +0 | DATA | R/W | Receive/Transmit Data Register |
| +1 | STATUS | R | Status Register |
| +1 | RESET | W | Programmed Reset |
| +2 | COMMAND | R/W | Command Register |
| +3 | CONTROL | R/W | Control Register (baud rate, word length) |

### Local Console UART ($00:4000-$00:400F)
- **Base Address**: $4000 (Bank 0)
- **IRQ Line**: Dedicated (TBD - see glue logic doc)
- **Default Config**:
  - 9600 baud (development @ 1MHz)
  - 115200 baud target (production @ 10MHz)
  - 8-N-1 (8 data bits, no parity, 1 stop bit)
  - RTS/CTS hardware flow control

### User UARTs (In User Banks $10-$1C)
- **7 UARTs total** - one per remote user, located in their respective banks
- **NOT in Bank 0** - Each UART is at offset $C000 in its user's bank
- **IRQ Lines**: Dedicated per UART (see glue logic doc)
- **Default Config**: Same as local console
- **Bank Mapping**:
  - User 0 → $10:C000-$10:C00F (Bank $10, offset $C000)
  - User 1 → $12:C000-$12:C00F (Bank $12, offset $C000)
  - User 2 → $14:C000-$14:C00F (Bank $14, offset $C000)
  - User 3 → $16:C000-$16:C00F (Bank $16, offset $C000)
  - User 4 → $18:C000-$18:C00F (Bank $18, offset $C000)
  - User 5 → $1A:C000-$1A:C00F (Bank $1A, offset $C000)
  - User 6 → $1C:C000-$1C:C00F (Bank $1C, offset $C000)

## 6522 VIA - LCD Controller ($00:4010-$00:401F)

Controls a 4x20 character LCD for system status messages.

| Offset | Register | Description |
|--------|----------|-------------|
| +0 | ORB/IRB | Output/Input Register B (LCD data bus) |
| +1 | ORA/IRA | Output/Input Register A (LCD control) |
| +2 | DDRB | Data Direction Register B |
| +3 | DDRA | Data Direction Register A |
| +4 | T1C-L | Timer 1 Counter Low |
| +5 | T1C-H | Timer 1 Counter High |
| +6 | T1L-L | Timer 1 Latch Low |
| +7 | T1L-H | Timer 1 Latch High |
| +8 | T2C-L | Timer 2 Counter Low |
| +9 | T2C-H | Timer 2 Counter High |
| +10 | SR | Shift Register |
| +11 | ACR | Auxiliary Control Register |
| +12 | PCR | Peripheral Control Register |
| +13 | IFR | Interrupt Flag Register |
| +14 | IER | Interrupt Enable Register |
| +15 | ORA/IRA | Same as +1 without handshake |

### LCD Connection (Typical HD44780 Interface)
- **Port B (ORB)**: LCD Data Bus (DB0-DB7) or 4-bit mode (DB4-DB7)
- **Port A bits**:
  - PA0: RS (Register Select)
  - PA1: R/W (Read/Write)
  - PA2: E (Enable)
  - PA3-PA7: Unused

## 6522 VIA - IDE Controller ($00:4020-$00:402F)

Provides parallel interface to IDE/ATA hard drive.

Register map same as LCD controller above, but different pin usage:

### IDE Connection (8-bit PIO Mode)
- **Port B (ORB)**: IDE Data Bus (DD0-DD7) - low byte
- **Port A (ORA)**: IDE Data Bus (DD8-DD15) - high byte
- **CA1**: IDE interrupt request
- **CA2**: IDE DRQ (data request)
- **CB1**: IDE /DMARQ (optional, future DMA)
- **CB2**: IDE /DMACK (optional, future DMA)

### IDE Control Signals (via address decoding)
Separate chip selects and register addressing will be handled by glue logic:
- /CS0, /CS1: Chip selects
- DA0-DA2: Register address lines
- /DIOW, /DIOR: Write/Read strobes

## Interrupt Priority

Since we're using dedicated interrupts per peripheral:

### Bank 0 IRQ Priority (Hardware Implementation Dependent)
1. **Highest**: NMI (reserved for critical errors)
2. Local Console UART
3. IDE Controller
4. LCD Controller (if interrupts needed)
5. **Lowest**: Unused

### User Bank Interrupts
- Each user UART has its own dedicated IRQ line
- These are handled separately from Bank 0 interrupts
- User context switching will poll user UART interrupts in priority order (User 0-6)

### BRK/IRQ Vector: $00:FFFE-$00:FFFF
### NMI Vector: $00:FFFA-$00:FFFB

## Expansion Considerations

The peripheral space allows for adding:
- Real-time clock (DS1307 or similar)
- Additional 6522 for GPIO expansion
- SPI/I2C interfaces
- Ethernet controller
- Sound generator (SID, YM2149, etc.)
- Additional storage controllers

Addresses $00:4030-$00:7FFF remain available (~16KB).

## Design Notes

1. **16-byte spacing**: Simplifies address decoding (only A4-A7 needed)
2. **Mirroring**: UARTs mirror their 4 registers across 16 bytes
3. **Dedicated IRQs**: Each UART should have separate interrupt line for efficiency
4. **Bank 0 only**: All system peripherals accessible in emulation mode
5. **User peripherals**: Users access their UART via their own bank mapping (not Bank 0)
