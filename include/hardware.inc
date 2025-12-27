; hardware.inc - 816NIX Hardware Definitions
; Defines all memory-mapped hardware addresses and constants

;==============================================================================
; BANK 0 - SYSTEM MEMORY MAP
;==============================================================================

; System RAM
SYS_RAM_START   = $0000
SYS_RAM_END     = $3FFF
SYS_RAM_SIZE    = $4000         ; 16KB

; Peripheral Base
PERIPH_BASE     = $4000
PERIPH_END      = $7FFF

; System ROM
SYS_ROM_START   = $8000
SYS_ROM_END     = $FFFF
SYS_ROM_SIZE    = $8000         ; 32KB

;==============================================================================
; PERIPHERALS - BASE ADDRESSES
;==============================================================================

; Local Console UART (6551 ACIA)
UART_LOCAL      = $4000
UART_L_DATA     = UART_LOCAL + 0
UART_L_STATUS   = UART_LOCAL + 1
UART_L_RESET    = UART_LOCAL + 1
UART_L_CMD      = UART_LOCAL + 2
UART_L_CTRL     = UART_LOCAL + 3

; LCD Controller (6522 VIA)
LCD_VIA         = $4010
LCD_ORB         = LCD_VIA + 0   ; Output Register B (data)
LCD_IRB         = LCD_VIA + 0   ; Input Register B
LCD_ORA         = LCD_VIA + 1   ; Output Register A (control)
LCD_IRA         = LCD_VIA + 1   ; Input Register A
LCD_DDRB        = LCD_VIA + 2   ; Data Direction B
LCD_DDRA        = LCD_VIA + 3   ; Data Direction A
LCD_T1CL        = LCD_VIA + 4   ; Timer 1 Counter Low
LCD_T1CH        = LCD_VIA + 5   ; Timer 1 Counter High
LCD_T1LL        = LCD_VIA + 6   ; Timer 1 Latch Low
LCD_T1LH        = LCD_VIA + 7   ; Timer 1 Latch High
LCD_T2CL        = LCD_VIA + 8   ; Timer 2 Counter Low
LCD_T2CH        = LCD_VIA + 9   ; Timer 2 Counter High
LCD_SR          = LCD_VIA + 10  ; Shift Register
LCD_ACR         = LCD_VIA + 11  ; Auxiliary Control
LCD_PCR         = LCD_VIA + 12  ; Peripheral Control
LCD_IFR         = LCD_VIA + 13  ; Interrupt Flag
LCD_IER         = LCD_VIA + 14  ; Interrupt Enable

; IDE Controller (6522 VIA)
IDE_VIA         = $4020
IDE_ORB         = IDE_VIA + 0   ; Output Register B (data low)
IDE_IRB         = IDE_VIA + 0   ; Input Register B
IDE_ORA         = IDE_VIA + 1   ; Output Register A (data high)
IDE_IRA         = IDE_VIA + 1   ; Input Register A
IDE_DDRB        = IDE_VIA + 2   ; Data Direction B
IDE_DDRA        = IDE_VIA + 3   ; Data Direction A
IDE_T1CL        = IDE_VIA + 4   ; Timer 1 Counter Low
IDE_T1CH        = IDE_VIA + 5   ; Timer 1 Counter High
IDE_T1LL        = IDE_VIA + 6   ; Timer 1 Latch Low
IDE_T1LH        = IDE_VIA + 7   ; Timer 1 Latch High
IDE_T2CL        = IDE_VIA + 8   ; Timer 2 Counter Low
IDE_T2CH        = IDE_VIA + 9   ; Timer 2 Counter High
IDE_SR          = IDE_VIA + 10  ; Shift Register
IDE_ACR         = IDE_VIA + 11  ; Auxiliary Control
IDE_PCR         = IDE_VIA + 12  ; Peripheral Control
IDE_IFR         = IDE_VIA + 13  ; Interrupt Flag
IDE_IER         = IDE_VIA + 14  ; Interrupt Enable

; User UARTs (6551 ACIA) - Located in User Banks, NOT Bank 0
; Each user's UART is at offset $C000 in their respective bank
; Access via bank switching to user's bank
; User 0: Bank $10, offset $C000 ($10:C000)
; User 1: Bank $12, offset $C000 ($12:C000)
; User 2: Bank $14, offset $C000 ($14:C000)
; User 3: Bank $16, offset $C000 ($16:C000)
; User 4: Bank $18, offset $C000 ($18:C000)
; User 5: Bank $1A, offset $C000 ($1A:C000)
; User 6: Bank $1C, offset $C000 ($1C:C000)

UART_USER_OFFSET = $C000       ; Offset in user bank where UART is located

;==============================================================================
; UART (6551) REGISTER OFFSETS
;==============================================================================

UART_DATA       = 0             ; Data register
UART_STATUS     = 1             ; Status register (read)
UART_RESET      = 1             ; Reset register (write)
UART_CMD        = 2             ; Command register
UART_CTRL       = 3             ; Control register

; UART Status Register Bits
UART_ST_PARITY  = $01           ; Parity error
UART_ST_FRAME   = $02           ; Framing error
UART_ST_OVERRUN = $04           ; Overrun error
UART_ST_RXFULL  = $08           ; Receive data register full
UART_ST_TXEMPTY = $10           ; Transmit data register empty
UART_ST_DCD     = $20           ; Data Carrier Detect
UART_ST_DSR     = $40           ; Data Set Ready
UART_ST_IRQ     = $80           ; IRQ occurred

; UART Command Register Bits
UART_CMD_DTR    = $01           ; DTR (Data Terminal Ready)
UART_CMD_RXIRQD = $02           ; Receiver IRQ disable
UART_CMD_TXIRQD = $04           ; Transmitter IRQ disable (modes 0,1)
UART_CMD_TXIRQE = $04           ; Transmitter IRQ enable (modes 2,3)
UART_CMD_ECHOMD = $08           ; Echo mode
UART_CMD_PARMD  = $10           ; Parity mode enable

; UART Control Register
; Baud rates (assuming 1.8432 MHz crystal)
UART_BAUD_115200 = $00          ; 115200 baud
UART_BAUD_57600  = $01          ; 57600 baud
UART_BAUD_38400  = $02          ; 38400 baud
UART_BAUD_19200  = $03          ; 19200 baud
UART_BAUD_9600   = $04          ; 9600 baud
UART_BAUD_4800   = $05          ; 4800 baud
UART_BAUD_2400   = $06          ; 2400 baud
UART_BAUD_1200   = $07          ; 1200 baud

; Word length and stop bits
UART_WL_8BIT_1STOP = $00        ; 8 data bits, 1 stop bit
UART_WL_8BIT_2STOP = $80        ; 8 data bits, 2 stop bits
UART_WL_7BIT_1STOP = $20        ; 7 data bits, 1 stop bit
UART_WL_7BIT_2STOP = $A0        ; 7 data bits, 2 stop bits

;==============================================================================
; HD44780 LCD COMMANDS
;==============================================================================

; LCD Control Pins (Port A of LCD_VIA)
LCD_RS          = $01           ; Register Select (0=command, 1=data)
LCD_RW          = $02           ; Read/Write (0=write, 1=read)
LCD_E           = $04           ; Enable

; LCD Commands
LCD_CMD_CLEAR   = $01           ; Clear display
LCD_CMD_HOME    = $02           ; Return home
LCD_CMD_ENTRY   = $04           ; Entry mode set
LCD_CMD_DISPLAY = $08           ; Display control
LCD_CMD_SHIFT   = $10           ; Cursor/display shift
LCD_CMD_FUNC    = $20           ; Function set
LCD_CMD_CGRAM   = $40           ; Set CGRAM address
LCD_CMD_DDRAM   = $80           ; Set DDRAM address

; LCD Entry Mode Flags
LCD_ENTRY_INC   = $02           ; Increment cursor
LCD_ENTRY_DEC   = $00           ; Decrement cursor
LCD_ENTRY_SHIFT = $01           ; Shift display

; LCD Display Control Flags
LCD_DISPLAY_ON  = $04           ; Display on
LCD_DISPLAY_OFF = $00           ; Display off
LCD_CURSOR_ON   = $02           ; Cursor on
LCD_CURSOR_OFF  = $00           ; Cursor off
LCD_BLINK_ON    = $01           ; Blink on
LCD_BLINK_OFF   = $00           ; Blink off

; LCD Function Set Flags
LCD_8BIT        = $10           ; 8-bit interface
LCD_4BIT        = $00           ; 4-bit interface
LCD_2LINE       = $08           ; 2-line display
LCD_1LINE       = $00           ; 1-line display
LCD_5x10        = $04           ; 5x10 font
LCD_5x8         = $00           ; 5x8 font

; LCD Row Addresses (for 4x20 LCD)
LCD_ROW1        = $00
LCD_ROW2        = $40
LCD_ROW3        = $14
LCD_ROW4        = $54

;==============================================================================
; MONITOR WORKSPACE
;==============================================================================

; Zero Page Usage
MON_ZPAGE       = $E0           ; Start of monitor zero page
MON_ZP_SIZE     = $20           ; 32 bytes reserved

; Monitor Variables (Zero Page)
MON_PTR         = $E0           ; 2 bytes - general pointer
MON_PTR2        = $E2           ; 2 bytes - second pointer
MON_TEMP        = $E4           ; 2 bytes - temporary storage
MON_COUNT       = $E6           ; 1 byte - counter
MON_MODE        = $E7           ; 1 byte - mode flags
MON_BANK        = $E8           ; 1 byte - current bank
; $E9-$FF available for more variables

; Monitor Buffers
MON_INPUT_BUF   = $0200         ; 128 bytes - input buffer
MON_INPUT_SIZE  = $80
MON_WORK_RAM    = $0280         ; 128 bytes - working RAM
MON_WORK_SIZE   = $80

;==============================================================================
; SYSTEM PRIMITIVE ENTRY POINTS
;==============================================================================

; Console I/O
COUT            = $8000         ; Output character in A
CIN             = $8003         ; Input character to A
CSTAT           = $8006         ; Check console status
CSTR            = $8009         ; Output string
CHEX            = $800C         ; Output byte as hex
CHEX16          = $800F         ; Output 16-bit as hex

; LCD Routines
LCD_INIT        = $8100         ; Initialize LCD
LCD_CLEAR       = $8103         ; Clear LCD
LCD_HOME        = $8106         ; LCD home
LCD_CHAR        = $8109         ; Output character to LCD
LCD_STR         = $810C         ; Output string to LCD
LCD_POS         = $810F         ; Position cursor

; IDE Routines
IDE_INIT        = $8200         ; Initialize IDE
IDE_DETECT      = $8203         ; Detect IDE drives
IDE_READ        = $8206         ; Read sector
IDE_WRITE       = $8209         ; Write sector
IDE_STATUS      = $820C         ; Get IDE status

; Memory Utilities
MEM_TEST        = $8300         ; Test memory
MEM_COPY        = $8303         ; Copy memory
MEM_FILL        = $8306         ; Fill memory
MEM_CMP         = $8309         ; Compare memory

; String Utilities
STR_LEN         = $8400         ; Get string length
STR_CPY         = $8403         ; Copy string
STR_CMP         = $8406         ; Compare strings
HEX_TO_BIN      = $8409         ; Hex ASCII to binary
BIN_TO_HEX      = $840C         ; Binary to hex ASCII

; Delay Routines
DELAY_MS        = $8500         ; Delay milliseconds
DELAY_US        = $8503         ; Delay microseconds

;==============================================================================
; MISCELLANEOUS CONSTANTS
;==============================================================================

; ASCII Control Characters
ASCII_NUL       = $00
ASCII_BEL       = $07
ASCII_BS        = $08           ; Backspace
ASCII_TAB       = $09
ASCII_LF        = $0A           ; Line Feed
ASCII_CR        = $0D           ; Carriage Return
ASCII_ESC       = $1B
ASCII_SPACE     = $20
ASCII_DEL       = $7F

; System Constants
STACK_TOP       = $01FF         ; Top of stack
CLOCK_1MHZ      = 1             ; Development clock
CLOCK_10MHZ     = 10            ; Production clock

;==============================================================================
; INTERRUPT VECTORS (6502 Emulation Mode)
;==============================================================================

VEC_NMI         = $FFFA         ; NMI vector
VEC_RESET       = $FFFC         ; Reset vector
VEC_IRQ         = $FFFE         ; IRQ/BRK vector

;==============================================================================
; BANK DEFINITIONS
;==============================================================================

BANK_SYSTEM     = $00           ; System bank
BANK_EXTROM     = $01           ; Extended ROM
BANK_USER0      = $10           ; User 0 bank 1
BANK_USER1      = $12           ; User 1 bank 1
BANK_USER2      = $14           ; User 2 bank 1
BANK_USER3      = $16           ; User 3 bank 1
BANK_USER4      = $18           ; User 4 bank 1
BANK_USER5      = $1A           ; User 5 bank 1
BANK_USER6      = $1C           ; User 6 bank 1
BANK_SYSRAM     = $1E           ; System RAM start

;==============================================================================
