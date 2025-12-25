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

        ; User 0
        LDA     UART_USER0 + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER0 + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER0 + UART_CMD

        ; User 1
        LDA     UART_USER1 + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER1 + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER1 + UART_CMD

        ; User 2
        LDA     UART_USER2 + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER2 + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER2 + UART_CMD

        ; User 3
        LDA     UART_USER3 + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER3 + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER3 + UART_CMD

        ; User 4
        LDA     UART_USER4 + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER4 + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER4 + UART_CMD

        ; User 5
        LDA     UART_USER5 + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER5 + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER5 + UART_CMD

        ; User 6
        LDA     UART_USER6 + UART_RESET
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_USER6 + UART_CTRL
        LDA     #UART_CMD_DTR
        STA     UART_USER6 + UART_CMD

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
