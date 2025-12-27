# 816NIX Memory Map

## Overview
This document describes the complete memory map for the 816NIX multi-user operating system based on the WDC 65816 processor.

## Clock Speed
- **Development**: 1 MHz
- **Production Target**: 10 MHz

## Bank 0 - System Bank (6502 Emulation Mode Compatible)

Bank 0 must remain compatible with 6502 emulation mode as the 65816 boots in this mode.

### Address Range: $00:0000 - $00:FFFF

| Address Range | Size  | Description                    |
|---------------|-------|--------------------------------|
| $00:0000-$00:3FFF | 16KB  | System RAM                     |
| $00:4000-$00:7FFF | 16KB  | Peripheral Address Space       |
| $00:8000-$00:FFFF | 32KB  | System ROM (Boot ROM)          |

### System RAM ($00:0000 - $00:3FFF)
- Zero Page: $00:0000-$00:00FF
- Stack Page: $00:0100-$00:01FF
- General Purpose: $00:0200-$00:3FFF

### System ROM ($00:8000 - $00:FFFF)
- WOZMON-style monitor
- System primitives for IDE, console, LCD
- Boot code and POST
- Interrupt vectors at $00:FFFA-$00:FFFF

## Bank 01 - Extended System ROM

### Address Range: $01:0000 - $01:FFFF

| Address Range | Size  | Description                    |
|---------------|-------|--------------------------------|
| $01:0000-$01:FFFF | 64KB  | Extended System ROM            |

Contains extended OS routines, utilities, and additional system code.

## Banks 02-0F - Reserved

### Address Range: $02:0000 - $0F:FFFF

These 14 banks (896KB) are reserved for future system expansion.

## Banks 10-1D - User Banks (7 Users)

Each user is allocated 2 banks (128KB total).

### User Allocation Table

| User # | Bank 1 (Primary) | Bank 2 (Reserved) | Total Size |
|--------|------------------|-------------------|------------|
| User 0 | $10              | $11               | 128KB      |
| User 1 | $12              | $13               | 128KB      |
| User 2 | $14              | $15               | 128KB      |
| User 3 | $16              | $17               | 128KB      |
| User 4 | $18              | $19               | 128KB      |
| User 5 | $1A              | $1B               | 128KB      |
| User 6 | $1C              | $1D               | 128KB      |

### User Bank 1 Layout (Primary Bank)

Each user's first bank follows this layout:

| Offset        | Size  | Description                    |
|---------------|-------|--------------------------------|
| $xx:0000-$xx:00FF | 256B  | User Direct Page (relocated DP) |
| $xx:0100-$xx:05FF | 1.25KB | User Stack                     |
| $xx:0600-$xx:BFFF | ~46KB | User RAM (code, data, BSS)     |
| $xx:C000-$xx:C00F | 16B   | WDC 6551 ACIA (User UART)      |
| $xx:C010-$xx:FFFF | ~16KB | User RAM (additional)          |

Example for User 0:
- Direct Page: $10:0000-$10:00FF (accessed via Direct Page Register)
- Stack: $10:0100-$10:05FF (accessed via Stack Pointer)
- RAM: $10:0600-$10:BFFF (46KB)
- UART: $10:C000-$10:C00F
- RAM: $10:C010-$10:FFFF (16KB)

### User Bank 2 Layout (Reserved Bank)

| Offset        | Size  | Description                    |
|---------------|-------|--------------------------------|
| $xx:0000-$xx:FFFF | 64KB  | Reserved (likely RAM in future) |

### Context Switching and Register Relocation

The 65816's ability to relocate the Direct Page and Stack enables efficient context switching:

**System Context (Bank 0)**:
- Direct Page Register (D) = $0000 → Direct Page at $00:0000-$00:00FF
- Stack Pointer (S) = $01FF → Stack at $00:0100-$00:01FF
- Data Bank Register (DBR) = $00

**User Context** (e.g., User 0 in Bank $10):
- Direct Page Register (D) = $0000 → Direct Page at $10:0000-$10:00FF
- Stack Pointer (S) = $05FF → Stack at $10:0100-$10:05FF
- Data Bank Register (DBR) = $10

**Context Switch Process**:
```assembly
; Switch to User 0 context
LDA     #BANK_USER0     ; $10
PHA
PLB                     ; DBR = $10 (Data Bank)
LDA     #$0000
TCD                     ; D = $0000 (Direct Page at $10:0000)
LDA     #$05FF
TCS                     ; S = $05FF (Stack top at $10:05FF)
```

This design allows:
- No saving/restoring of Direct Page or Stack contents
- Fast context switches (just set 3 registers)
- Complete user isolation (each user has own workspace)
- Natural memory layout (DP at $0000, Stack at $0100)

## Banks 1E-3D - System RAM

### Address Range: $1E:0000 - $3D:FFFF

| Address Range | Size  | Description                    |
|---------------|-------|--------------------------------|
| $1E:0000-$3D:FFFF | 2MB   | System RAM (32 banks × 64KB)   |

This provides the minimum 2MB of system RAM. Additional RAM can be allocated in banks $3E and above if needed.

## Banks 3E-FF - Available for Expansion

### Address Range: $3E:0000 - $FF:FFFF

Approximately 12.3MB available for additional system RAM or other purposes.

## Memory Map Summary

| Banks    | Purpose              | Total Size |
|----------|----------------------|------------|
| $00      | System Bank (Boot)   | 64KB       |
| $01      | Extended System ROM  | 64KB       |
| $02-$0F  | Reserved             | 896KB      |
| $10-$1D  | User Banks (7 users) | 896KB      |
| $1E-$3D  | System RAM           | 2MB        |
| $3E-$FF  | Expansion            | ~12.3MB    |

**Total Addressable:** 16MB (24-bit addressing)

## Design Notes

1. **Bank 0 Compatibility**: All boot and diagnostic code must work in 6502 emulation mode.
2. **Native Mode Switch**: System switches to 65816 native mode after basic POST.
3. **User Isolation**: Each user has dedicated RAM and UART, accessed via bank switching.
4. **Scalability**: Reserved banks allow for future expansion of system features.
5. **Memory Protection**: Hardware glue logic should enforce bank access permissions.

## Future Considerations

- Memory protection unit (MPU) to prevent users from accessing other user banks
- Virtual memory management for paging user programs
- Shared memory regions for inter-process communication
- DMA controller for high-speed IDE transfers
