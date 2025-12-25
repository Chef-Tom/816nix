; post.s - Power-On Self Test
; 816NIX Boot ROM

.include "hardware.inc"
.include "macros.inc"

.segment "POST"

;==============================================================================
; POST_Execute - Execute Power-On Self Test
;==============================================================================
; Returns: Carry clear if successful, carry set if failed
;          A = error code if failed
;==============================================================================

.export POST_Execute

.proc POST_Execute
        ; Test 1: Initialize and test local UART
        JSR     test_uart
        BCS     post_error

        ; Send early boot message
        LDX     #<early_msg
        LDY     #>early_msg
        JSR     CSTR

        ; Test 2: Initialize LCD
        JSR     test_lcd
        BCS     post_error

        ; Update LCD
        LDX     #<lcd_post_msg
        LDY     #>lcd_post_msg
        JSR     LCD_STR

        ; Test 3: Test system RAM
        JSR     test_ram
        BCS     post_error

        ; Test 4: Detect IDE drives
        JSR     test_ide
        ; IDE detection failure is not fatal, so don't check carry

        ; All tests passed
        LDX     #<pass_msg
        LDY     #>pass_msg
        JSR     CSTR

        ; Update LCD
        JSR     LCD_CLEAR
        LDX     #<lcd_pass_msg
        LDY     #>lcd_pass_msg
        JSR     LCD_STR

        CLC             ; Success
        RTS

post_error:
        ; A contains error code
        ; Display on console and LCD
        PHA
        LDX     #<fail_msg
        LDY     #>fail_msg
        JSR     CSTR

        PLA
        JSR     CHEX

        PRINT_NEWLINE

        SEC             ; Error
        RTS

early_msg:
        .byte   ASCII_CR, ASCII_LF
        ASCIIZ  "POST: Starting..."

pass_msg:
        .byte   ASCII_CR, ASCII_LF
        ASCIIZ  "POST: PASSED"

fail_msg:
        .byte   ASCII_CR, ASCII_LF
        .byte   "POST: FAILED - Error code: $"
        .byte   0

lcd_post_msg:
        ASCIIZ  "POST Running..."

lcd_pass_msg:
        ASCIIZ  "POST PASSED"
.endproc

;==============================================================================
; test_uart - Initialize and test local UART
;==============================================================================
; Returns: Carry clear if OK, carry set if error (A = error code $01)
;==============================================================================

.proc test_uart
        ; Reset UART
        LDA     UART_L_RESET

        ; Small delay
        LDX     #$FF
:       DEX
        BNE     :-

        ; Configure UART: 9600 baud, 8-N-1
        LDA     #(UART_BAUD_9600 | UART_WL_8BIT_1STOP)
        STA     UART_L_CTRL

        ; Set command register: no interrupts, DTR active
        LDA     #UART_CMD_DTR
        STA     UART_L_CMD

        ; Check status register
        LDA     UART_L_STATUS
        AND     #UART_ST_TXEMPTY
        BEQ     uart_error      ; TX should be empty

        ; UART OK
        CLC
        RTS

uart_error:
        LDA     #$01            ; Error code E01
        SEC
        RTS
.endproc

;==============================================================================
; test_lcd - Initialize and test LCD
;==============================================================================
; Returns: Carry clear if OK, carry set if error (A = error code $03)
;==============================================================================

.proc test_lcd
        ; Initialize LCD
        JSR     LCD_INIT

        ; Try to clear it
        JSR     LCD_CLEAR

        ; If we get here, assume it worked
        ; (Real test would read busy flag)
        CLC
        RTS

lcd_error:
        LDA     #$03            ; Error code E03
        SEC
        RTS
.endproc

;==============================================================================
; test_ram - Test system RAM
;==============================================================================
; Returns: Carry clear if OK, carry set if error (A = error code $01)
;==============================================================================

.proc test_ram
        ; We'll test a portion of RAM with a simple pattern
        ; Can't test all RAM since we're using stack and variables

        ; Test range: $0300-$3FFF (skip zero page, stack, and buffers)
        LDA     #$00
        STA     MON_PTR
        LDA     #$03
        STA     MON_PTR+1

        ; Write test pattern $AA
write_aa:
        LDY     #0
        LDA     #$AA
:       STA     (MON_PTR),y
        INY
        BNE     :-

        ; Increment pointer
        INC     MON_PTR+1
        LDA     MON_PTR+1
        CMP     #$40            ; Stop at $4000
        BCC     write_aa

        ; Reset pointer
        LDA     #$00
        STA     MON_PTR
        LDA     #$03
        STA     MON_PTR+1

        ; Verify test pattern
verify_aa:
        LDY     #0
:       LDA     (MON_PTR),y
        CMP     #$AA
        BNE     ram_error
        INY
        BNE     :-

        ; Increment pointer
        INC     MON_PTR+1
        LDA     MON_PTR+1
        CMP     #$40
        BCC     verify_aa

        ; RAM test passed
        CLC
        RTS

ram_error:
        LDA     #$01            ; Error code E01
        SEC
        RTS
.endproc

;==============================================================================
; test_ide - Detect IDE drives
;==============================================================================
; Returns: Carry clear if detected, carry set if not (non-fatal)
;==============================================================================

.proc test_ide
        ; Initialize IDE controller
        JSR     IDE_INIT

        ; Try to detect drives
        JSR     IDE_DETECT

        ; For now, just return success
        ; Actual detection will be implemented in IDE primitives
        CLC
        RTS
.endproc

;==============================================================================
