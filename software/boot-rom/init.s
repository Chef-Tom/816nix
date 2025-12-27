; init.s - Extended System Initialization
; 816NIX Boot ROM

.include "hardware.inc"
.include "macros.inc"

.segment "INIT"

;==============================================================================
; init_extended - Initialize extended systems
;==============================================================================
; Called after POST and native mode switch
; Initializes user UARTs and other extended peripherals
;==============================================================================

.export init_extended

.proc init_extended
        ; Initialize user UARTs
        JSR     init_user_uarts

        ; Initialize interrupt system
        JSR     init_interrupts

        ; Display ready message
        LDX     #<ready_msg
        LDY     #>ready_msg
        JSR     CSTR

        RTS

ready_msg:
        .byte   ASCII_CR, ASCII_LF
        ASCIIZ  "System initialized."
.endproc

;==============================================================================
; init_user_uarts - Initialize all 7 user UARTs
;==============================================================================

.proc init_user_uarts
        ; Configure all user UARTs with same settings as local
        ; 9600 baud, 8-N-1, DTR active, no interrupts (for now)
        ; Each UART is at offset $0000 in its respective user bank

        ; Save current data bank
        PHB

        ; User 0 (Bank $10)
        LDA     #BANK_USER0
        PHA
        PLB                             ; Set data bank
        LDA     UART_USER_OFFSET + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER_OFFSET + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER_OFFSET + UART_CMD

        ; User 1 (Bank $12)
        LDA     #BANK_USER1
        PHA
        PLB
        LDA     UART_USER_OFFSET + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER_OFFSET + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER_OFFSET + UART_CMD

        ; User 2 (Bank $14)
        LDA     #BANK_USER2
        PHA
        PLB
        LDA     UART_USER_OFFSET + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER_OFFSET + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER_OFFSET + UART_CMD

        ; User 3 (Bank $16)
        LDA     #BANK_USER3
        PHA
        PLB
        LDA     UART_USER_OFFSET + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER_OFFSET + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER_OFFSET + UART_CMD

        ; User 4 (Bank $18)
        LDA     #BANK_USER4
        PHA
        PLB
        LDA     UART_USER_OFFSET + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER_OFFSET + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER_OFFSET + UART_CMD

        ; User 5 (Bank $1A)
        LDA     #BANK_USER5
        PHA
        PLB
        LDA     UART_USER_OFFSET + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER_OFFSET + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER_OFFSET + UART_CMD

        ; User 6 (Bank $1C)
        LDA     #BANK_USER6
        PHA
        PLB
        LDA     UART_USER_OFFSET + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER_OFFSET + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER_OFFSET + UART_CMD

        ; Restore original data bank
        PLB
        RTS
.endproc

;==============================================================================
; init_interrupts - Initialize interrupt system
;==============================================================================

.proc init_interrupts
        ; For now, interrupts are disabled
        ; Future: Enable interrupt controller, set up vectors
        RTS
.endproc

;==============================================================================
