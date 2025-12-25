; boot.s - Boot and Reset Handler
; 816NIX Boot ROM

.include "hardware.inc"
.include "macros.inc"

.segment "BOOTCODE"

;==============================================================================
; RESET_Handler - System Reset Entry Point
;==============================================================================
; This is the first code executed when the system powers on or resets.
; CPU is in 6502 emulation mode with 8-bit registers.
;==============================================================================

.proc RESET_Handler
        ; Disable interrupts
        SEI

        ; Clear decimal mode (important for 65816)
        CLD

        ; Initialize stack pointer
        LDX     #$FF
        TXS

        ; Perform POST (Power-On Self Test)
        JSR     POST_Execute

        ; POST returns with carry clear if successful
        BCC     boot_ok

        ; POST failed - halt system
        JMP     halt_system

boot_ok:
        ; Display boot banner
        JSR     display_banner

        ; Switch to native mode
        JSR     switch_native

        ; Initialize extended systems
        JSR     init_extended

        ; Jump to monitor
        JMP     monitor_start

halt_system:
        ; Display error on LCD
        LDX     #<halt_msg
        LDY     #>halt_msg
        JSR     LCD_STR

        ; Infinite loop
:       BRA     :-

halt_msg:
        ASCIIZ  "SYSTEM HALTED"
.endproc

;==============================================================================
; display_banner - Display boot banner to console and LCD
;==============================================================================

.proc display_banner
        ; Send banner to console
        LDX     #<banner_text
        LDY     #>banner_text
        JSR     CSTR

        ; Update LCD
        JSR     LCD_CLEAR
        LDX     #<lcd_banner
        LDY     #>lcd_banner
        JSR     LCD_STR

        RTS

banner_text:
        .byte   ASCII_CR, ASCII_LF
        .byte   "816NIX v0.1", ASCII_CR, ASCII_LF
        .byte   "Copyright 2025", ASCII_CR, ASCII_LF
        .byte   "WDC 65816 @ 1.00 MHz", ASCII_CR, ASCII_LF
        .byte   "RAM: 16KB System + 2MB Extended", ASCII_CR, ASCII_LF
        .byte   "ROM: 32KB Boot + 64KB Extended", ASCII_CR, ASCII_LF
        .byte   "Ready.", ASCII_CR, ASCII_LF
        .byte   ASCII_CR, ASCII_LF
        .byte   0

lcd_banner:
        ASCIIZ  "816NIX v0.1"
.endproc

;==============================================================================
; switch_native - Switch CPU to native 65816 mode
;==============================================================================

.proc switch_native
        ; Switch to native mode
        NATIVE_MODE

        ; Now in native mode!
        ; Set registers to 16-bit for demonstration
        REG16

        ; Could do native mode initialization here

        ; Switch back to 8-bit for compatibility with ROM code
        REG8

        RTS
.endproc

;==============================================================================
; NMI_Handler - Non-Maskable Interrupt Handler
;==============================================================================

.proc NMI_Handler
        ; Save registers
        PHA

        ; Display error
        LDX     #<nmi_msg
        LDY     #>nmi_msg
        JSR     LCD_STR

        ; Restore and return
        PLA
        RTI

nmi_msg:
        ASCIIZ  "NMI!"
.endproc

;==============================================================================
; IRQ_Handler - Interrupt Request Handler
;==============================================================================

.proc IRQ_Handler
        ; Save registers
        PHA
        PHX
        PHY

        ; Check interrupt sources
        ; Priority order:
        ; 1. Local UART
        ; 2. IDE Controller
        ; 3. User UARTs

check_local_uart:
        LDA     UART_L_STATUS
        AND     #UART_ST_IRQ
        BEQ     check_ide

        ; Handle UART interrupt
        JSR     uart_irq_handler
        BRA     irq_done

check_ide:
        LDA     IDE_IFR
        BEQ     check_users

        ; Handle IDE interrupt
        JSR     ide_irq_handler
        BRA     irq_done

check_users:
        ; Check user UARTs (simplified for now)
        ; Would need to poll each one

irq_done:
        ; Restore registers
        PLY
        PLX
        PLA
        RTI
.endproc

;==============================================================================
; uart_irq_handler - Handle UART interrupt
;==============================================================================

.proc uart_irq_handler
        ; Placeholder - read and discard data for now
        LDA     UART_L_DATA
        RTS
.endproc

;==============================================================================
; ide_irq_handler - Handle IDE interrupt
;==============================================================================

.proc ide_irq_handler
        ; Placeholder - clear interrupt
        LDA     IDE_IFR
        RTS
.endproc

;==============================================================================
; monitor_start - Entry point to monitor
;==============================================================================
; This is defined in monitor.s, but we reference it here

.import monitor_start

;==============================================================================
