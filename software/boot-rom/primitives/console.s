; console.s - Console I/O Primitives
; 816NIX Boot ROM

.include "hardware.inc"
.include "macros.inc"

.segment "CONSOLE"

;==============================================================================
; COUT - Output character to console
;==============================================================================
; Input: A = character to output
; Output: None
; Destroys: None (A is preserved)
;==============================================================================

.export COUT
COUT = cout_impl

.proc cout_impl
        PHA                     ; Save character

wait_tx:
        LDA     UART_L_STATUS   ; Check UART status
        AND     #UART_ST_TXEMPTY
        BEQ     wait_tx         ; Wait for TX empty

        PLA                     ; Restore character
        STA     UART_L_DATA     ; Send it
        RTS
.endproc

;==============================================================================
; CIN - Input character from console
;==============================================================================
; Input: None
; Output: A = character received
; Destroys: A
;==============================================================================

.export CIN
CIN = cin_impl

.proc cin_impl
wait_rx:
        LDA     UART_L_STATUS   ; Check UART status
        AND     #UART_ST_RXFULL
        BEQ     wait_rx         ; Wait for RX ready

        LDA     UART_L_DATA     ; Get character
        RTS
.endproc

;==============================================================================
; CSTAT - Check console status
;==============================================================================
; Input: None
; Output: Z flag set if no character available, clear if character ready
;         A = status register value
; Destroys: A
;==============================================================================

.export CSTAT
CSTAT = cstat_impl

.proc cstat_impl
        LDA     UART_L_STATUS   ; Get UART status
        AND     #UART_ST_RXFULL ; Check RX full bit
        RTS                     ; Z flag indicates status
.endproc

;==============================================================================
; CSTR - Output null-terminated string to console
;==============================================================================
; Input: X = low byte of string address
;        Y = high byte of string address
; Output: None
; Destroys: A, X, Y
;==============================================================================

.export CSTR
CSTR = cstr_impl

.proc cstr_impl
        STX     MON_PTR         ; Store string pointer
        STY     MON_PTR+1

        LDY     #0              ; Index

loop:
        LDA     (MON_PTR),y     ; Get character
        BEQ     done            ; Exit if null terminator

        JSR     COUT            ; Output character

        INY                     ; Next character
        BNE     loop            ; Continue if not wrapped

        ; Handle page crossing
        INC     MON_PTR+1       ; Increment high byte
        BRA     loop

done:
        RTS
.endproc

;==============================================================================
; CHEX - Output byte as hexadecimal
;==============================================================================
; Input: A = byte to output
; Output: None
; Destroys: A
;==============================================================================

.export CHEX
CHEX = chex_impl

.proc chex_impl
        PHA                     ; Save original value

        ; Output high nibble
        LSR                     ; Shift high nibble to low
        LSR
        LSR
        LSR
        JSR     hex_digit       ; Convert and output

        ; Output low nibble
        PLA                     ; Restore original
        PHA                     ; Save again
        AND     #$0F            ; Mask low nibble
        JSR     hex_digit       ; Convert and output

        PLA                     ; Restore original
        RTS

hex_digit:
        CMP     #$0A            ; Check if 0-9 or A-F
        BCC     is_digit
        ADC     #$06            ; Add offset for A-F (carry is set)
is_digit:
        ADC     #'0'            ; Convert to ASCII
        JMP     COUT            ; Output and return
.endproc

;==============================================================================
; CHEX16 - Output 16-bit value as hexadecimal
;==============================================================================
; Input: Y = high byte
;        X = low byte
; Output: None
; Destroys: A, X, Y
;==============================================================================

.export CHEX16
CHEX16 = chex16_impl

.proc chex16_impl
        TYA                     ; Get high byte
        JSR     CHEX            ; Output it

        TXA                     ; Get low byte
        JMP     CHEX            ; Output it and return
.endproc

;==============================================================================
; CRLF - Output carriage return and line feed
;==============================================================================
; Input: None
; Output: None
; Destroys: A
;==============================================================================

.export CRLF
CRLF = crlf_impl

.proc crlf_impl
        LDA     #ASCII_CR
        JSR     COUT
        LDA     #ASCII_LF
        JMP     COUT
.endproc

;==============================================================================
