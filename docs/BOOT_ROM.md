# 816NIX Boot ROM Specification

## Overview

The Boot ROM resides in Bank $00 at addresses $8000-$FFFF (32KB). It must be compatible with 6502 emulation mode and provide the foundation for bringing up the system and transitioning to 65816 native mode.

## Boot ROM Memory Layout

| Address Range | Size | Contents |
|---------------|------|----------|
| $8000-$DFFF | 24KB | System primitives and utilities |
| $E000-$F7FF | 6KB | WOZMON-style monitor |
| $F800-$FFF9 | ~2KB | POST and boot code |
| $FFFA-$FFFF | 6 bytes | Interrupt vectors |

## Interrupt Vectors

Located at the top of Bank 0 ROM:

| Address | Vector | Description |
|---------|--------|-------------|
| $FFFA-$FFFB | NMI | Non-Maskable Interrupt (6502 mode) |
| $FFFC-$FFFD | RESET | Reset vector (boot entry point) |
| $FFFE-$FFFF | IRQ/BRK | IRQ and BRK handler (6502 mode) |

**Note**: In native mode, vectors are at $00:FFE0-$00:FFFF, but boot uses 6502 vectors.

## Boot Sequence

### Phase 1: Power-On Reset (6502 Emulation Mode)
```
1. CPU starts in 6502 emulation mode
2. Jump to address in $FFFC-$FFFD
3. Execute POST (Power-On Self Test)
```

### Phase 2: POST (Power-On Self Test)
```
1. Initialize stack pointer ($01FF)
2. Test System RAM ($0000-$3FFF)
   - Write test patterns
   - Read back and verify
   - Report failures via LCD
3. Initialize local console UART
   - Set baud rate (9600 for dev, 115200 for prod)
   - Configure 8-N-1
   - Enable transmitter/receiver
4. Send boot banner to console
5. Initialize LCD controller (6522)
   - Configure 6522 ports
   - Initialize LCD (HD44780 commands)
   - Display "816NIX BOOTING..."
6. Test ROM checksum (optional but recommended)
7. Detect IDE drives (basic detection)
```

### Phase 3: Native Mode Transition
```
1. Clear decimal mode (CLD)
2. Switch to native mode:
   - CLC
   - XCE (Exchange Carry with Emulation)
3. Set up native mode vectors
4. Set stack to 16-bit mode (REP #$10)
5. Optionally set accumulator to 16-bit (REP #$20)
```

### Phase 4: Extended Initialization
```
1. Initialize Bank $01 extended ROM routines
2. Set up interrupt handlers
3. Initialize user UART controllers
4. Display status on LCD
5. Jump to monitor or OS loader
```

## WOZMON-Style Monitor

Based on Steve Wozniak's original monitor, adapted for 65816.

### Required Commands

| Command | Syntax | Description |
|---------|--------|-------------|
| Examine | `AAAA` | Display byte at address AAAA |
| Examine range | `AAAA.BBBB` | Display bytes from AAAA to BBBB |
| Change | `AAAA: DD` | Write byte DD to address AAAA |
| Change multiple | `AAAA: DD DD DD` | Write multiple bytes |
| Run | `AAAAG` | Execute code at address AAAA |
| Registers | `R` | Display CPU registers |
| Bank | `BNNNN` | Set current bank to NN |

### Extended Commands (816-specific)

| Command | Syntax | Description |
|---------|--------|-------------|
| Mode | `M` | Display current CPU mode (emulation/native) |
| Native | `N` | Switch to native mode |
| Emulation | `E` | Switch to emulation mode |
| Test RAM | `TAAAA.BBBB` | Memory test from AAAA to BBBB |
| IDE Info | `I` | Display IDE drive information |
| Load | `L` | Load program from IDE |
| Save | `SAAAA.BBBB` | Save memory range to IDE |

### Monitor Features

1. **Input**:
   - Accept hex input from console UART
   - Echo characters
   - Backspace support
   - Line editing

2. **Output**:
   - Hex dump format with ASCII preview
   - Error messages
   - Status display on LCD

3. **Error Handling**:
   - Syntax error detection
   - Invalid address warnings
   - Hardware error reporting

### Monitor Memory Usage

- Zero page: $00E0-$00FF (32 bytes for monitor variables)
- Stack: $0100-$01FF (normal stack)
- Input buffer: $0200-$027F (128 bytes)
- Working RAM: $0280-$02FF (128 bytes)

## System Primitives

Low-level routines that will be called by the OS and applications.

### Console I/O Primitives

Located at known addresses in $8000-$8FFF:

| Routine | Address | Description |
|---------|---------|-------------|
| `COUT` | $8000 | Output character in A to console |
| `CIN` | $8003 | Input character from console to A |
| `CSTAT` | $8006 | Check console status (Z=no data) |
| `CSTR` | $8009 | Output null-terminated string (ptr in X/Y) |
| `CHEX` | $800C | Output byte in A as hex |
| `CHEX16` | $800F | Output 16-bit value in X/Y as hex |

### LCD Primitives

| Routine | Address | Description |
|---------|---------|-------------|
| `LCD_INIT` | $8100 | Initialize LCD controller |
| `LCD_CLEAR` | $8103 | Clear LCD display |
| `LCD_HOME` | $8106 | Move cursor to home position |
| `LCD_CHAR` | $8109 | Output character in A to LCD |
| `LCD_STR` | $810C | Output string (ptr in X/Y) to LCD |
| `LCD_POS` | $810F | Position cursor (row in A, col in X) |

### IDE Primitives

| Routine | Address | Description |
|---------|---------|-------------|
| `IDE_INIT` | $8200 | Initialize IDE controller |
| `IDE_DETECT` | $8203 | Detect IDE drives |
| `IDE_READ` | $8206 | Read sector (LBA in X/Y, buf in A) |
| `IDE_WRITE` | $8209 | Write sector |
| `IDE_STATUS` | $820C | Get IDE status |

### Memory Utilities

| Routine | Address | Description |
|---------|---------|-------------|
| `MEM_TEST` | $8300 | Test memory range |
| `MEM_COPY` | $8303 | Copy memory block |
| `MEM_FILL` | $8306 | Fill memory with pattern |
| `MEM_CMP` | $8309 | Compare memory blocks |

### String Utilities

| Routine | Address | Description |
|---------|---------|-------------|
| `STR_LEN` | $8400 | Get string length |
| `STR_CPY` | $8403 | Copy string |
| `STR_CMP` | $8406 | Compare strings |
| `HEX_TO_BIN` | $8409 | Convert hex ASCII to binary |
| `BIN_TO_HEX` | $840C | Convert binary to hex ASCII |

### Delay Routines

| Routine | Address | Description |
|---------|---------|-------------|
| `DELAY_MS` | $8500 | Delay A milliseconds (1MHz clock) |
| `DELAY_US` | $8503 | Delay A microseconds |

## Interrupt Handlers

### IRQ Handler (6502 Emulation Mode)

```assembly
IRQ_HANDLER:
    PHA             ; Save A
    PHX             ; Save X
    PHY             ; Save Y

    ; Identify interrupt source
    ; Check each device in priority order

    ; Service interrupt

    PLY             ; Restore Y
    PLX             ; Restore X
    PLA             ; Restore A
    RTI
```

### NMI Handler

```assembly
NMI_HANDLER:
    ; Critical error handling
    ; Display error on LCD
    ; Halt or attempt recovery
    RTI
```

### Native Mode Vectors

When in native mode, additional vectors at $FFE0-$FFFF are used.

## Constants and Equates

Create include file with all hardware addresses:

```assembly
; System RAM
SYS_RAM_START   = $0000
SYS_RAM_END     = $3FFF

; Peripherals
UART_LOCAL      = $4000
UART_DATA       = UART_LOCAL + 0
UART_STATUS     = UART_LOCAL + 1
UART_CMD        = UART_LOCAL + 2
UART_CTRL       = UART_LOCAL + 3

LCD_VIA         = $4010
LCD_ORB         = LCD_VIA + 0
LCD_ORA         = LCD_VIA + 1
LCD_DDRB        = LCD_VIA + 2
LCD_DDRA        = LCD_VIA + 3

IDE_VIA         = $4020

; System ROM
SYS_ROM_START   = $8000
SYS_ROM_END     = $FFFF

; Monitor workspace
MON_ZPAGE       = $00E0
MON_INPUT_BUF   = $0200
MON_WORK_RAM    = $0280
```

## Boot Messages

### Console Boot Banner
```
816NIX v0.1
Copyright 2025
WDC 65816 @ 1.00 MHz
RAM: 16KB System + 2MB Extended
ROM: 32KB Boot + 64KB Extended
IDE: Detecting...
Ready.
*
```

### LCD Boot Messages
```
Line 1: "816NIX v0.1"
Line 2: "Booting..."
Line 3: "RAM OK  IDE OK"
Line 4: "Ready."
```

## Error Handling

### POST Error Codes

Display on LCD and optionally flash LED:

| Code | Description |
|------|-------------|
| E01 | RAM test failed |
| E02 | UART init failed |
| E03 | LCD init failed |
| E04 | IDE controller error |
| E05 | ROM checksum failed |

### Error Display
```
LCD: "ERROR: E01"
     "RAM FAILED"
     "ADDR: $AAAA"
     "Press RESET"
```

## ROM Development Workflow

1. **Write in Assembly**: Use ca65 assembler
2. **Include Files**: Hardware definitions, macros
3. **Build**: Link to create binary at $8000
4. **Pad**: Ensure 32KB total
5. **Checksum**: Add checksum at end
6. **Program**: Burn to EEPROM/Flash
7. **Test**: Install in system and boot

## ROM Update Mechanism

Future capability to update ROM from IDE:

1. Load new ROM image to System RAM
2. Verify checksum
3. Reprogram flash ROM (if using Flash)
4. Verify programming
5. Reboot

## Compatibility Notes

- **6502 Code**: All boot code must work in emulation mode
- **Timing**: Use delays appropriate for 1MHz development
- **Registers**: 8-bit A/X/Y in emulation mode
- **Stack**: Limited to page 1 ($0100-$01FF)

## Build Requirements

Files needed:
- `boot.s` - Main boot code and POST
- `monitor.s` - WOZMON implementation
- `primitives.s` - System primitive routines
- `uart.s` - UART driver code
- `lcd.s` - LCD driver code
- `ide.s` - IDE driver code
- `vectors.s` - Interrupt vector table
- `hardware.inc` - Hardware address definitions
- `macros.inc` - Assembly macros

Linker configuration:
```
MEMORY {
    ROM: start = $8000, size = $8000, fill = yes, fillval = $EA;
}

SEGMENTS {
    PRIMITIVES: load = ROM, start = $8000;
    MONITOR: load = ROM, start = $E000;
    BOOT: load = ROM, start = $F800;
    VECTORS: load = ROM, start = $FFFA;
}
```

## Testing Checklist

- [ ] ROM builds without errors
- [ ] Reset vector points to boot code
- [ ] POST executes completely
- [ ] RAM test passes
- [ ] UART outputs boot banner
- [ ] LCD displays status
- [ ] Monitor accepts input
- [ ] Examine memory works
- [ ] Change memory works
- [ ] Run program works
- [ ] Native mode transition works
- [ ] All primitives callable
- [ ] IDE detection works
- [ ] Interrupt handlers work

## Future Enhancements

- Boot menu for selecting OS or staying in monitor
- Network boot capability
- Self-test diagnostics
- Performance benchmarks
- Remote debugging support
- Flash update from network
