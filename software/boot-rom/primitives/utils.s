; utils.s - String and Utility Primitives
; 816NIX Boot ROM

.include "hardware.inc"
.include "macros.inc"

.segment "UTILS"

;==============================================================================
; STR_LEN - Get string length
;==============================================================================
; Input: X/Y = string address
; Output: X/Y = string length
; Destroys: A
;==============================================================================

.export STR_LEN
STR_LEN = str_len_impl

.proc str_len_impl
        STX     MON_PTR
        STY     MON_PTR+1
        LDY     #0

loop:
        LDA     (MON_PTR),y
        BEQ     done
        INY
        BNE     loop

done:
        LDX     #0              ; High byte of length
        ; Y already contains low byte
        RTS
.endproc

;==============================================================================
; STR_CPY - Copy string
;==============================================================================
; Input: MON_PTR = source address
;        MON_PTR2 = destination address
; Output: None
; Destroys: A, Y
;==============================================================================

.export STR_CPY
STR_CPY = str_cpy_impl

.proc str_cpy_impl
        ; TODO: Implement string copy
        RTS
.endproc

;==============================================================================
; STR_CMP - Compare strings
;==============================================================================
; Input: MON_PTR = first string address
;        MON_PTR2 = second string address
; Output: Z flag set if equal, clear if different
; Destroys: A, Y
;==============================================================================

.export STR_CMP
STR_CMP = str_cmp_impl

.proc str_cmp_impl
        ; TODO: Implement string compare
        LDA     #0              ; Set Z (equal, placeholder)
        RTS
.endproc

;==============================================================================
; HEX_TO_BIN - Convert hex ASCII to binary
;==============================================================================
; Input: A = hex digit ('0'-'9', 'A'-'F', 'a'-'f')
; Output: A = binary value (0-15)
;         Carry set if invalid character
; Destroys: A
;==============================================================================

.export HEX_TO_BIN
HEX_TO_BIN = hex_to_bin_impl

.proc hex_to_bin_impl
        ; Check if 0-9
        CMP     #'0'
        BCC     invalid
        CMP     #'9'+1
        BCC     is_digit

        ; Check if A-F
        CMP     #'A'
        BCC     invalid
        CMP     #'F'+1
        BCC     is_upper

        ; Check if a-f
        CMP     #'a'
        BCC     invalid
        CMP     #'f'+1
        BCS     invalid

        ; Convert a-f
        SEC
        SBC     #'a'-10
        CLC
        RTS

is_upper:
        ; Convert A-F
        SEC
        SBC     #'A'-10
        CLC
        RTS

is_digit:
        ; Convert 0-9
        SEC
        SBC     #'0'
        CLC
        RTS

invalid:
        SEC                     ; Error
        RTS
.endproc

;==============================================================================
; BIN_TO_HEX - Convert binary to hex ASCII
;==============================================================================
; Input: A = binary value (0-15)
; Output: A = hex digit ('0'-'9', 'A'-'F')
; Destroys: A
;==============================================================================

.export BIN_TO_HEX
BIN_TO_HEX = bin_to_hex_impl

.proc bin_to_hex_impl
        AND     #$0F            ; Ensure 0-15
        CMP     #10
        BCC     is_digit

        ; Convert 10-15 to A-F
        ADC     #'A'-10-1       ; -1 because carry is set
        RTS

is_digit:
        ; Convert 0-9
        ADC     #'0'
        RTS
.endproc

;==============================================================================
; DELAY_MS - Delay in milliseconds
;==============================================================================
; Input: A = milliseconds to delay (1-255)
; Output: None
; Destroys: A, X
;==============================================================================

.export DELAY_MS
DELAY_MS = delay_ms_impl

.proc delay_ms_impl
        TAX                     ; Counter in X

delay_loop:
        LDA     #250            ; ~1ms @ 1MHz
        JSR     delay_cycles
        DEX
        BNE     delay_loop
        RTS

delay_cycles:
        ; Simple delay loop
:       DEC
        BNE     :-
        RTS
.endproc

;==============================================================================
; DELAY_US - Delay in microseconds
;==============================================================================
; Input: A = microseconds to delay (1-255)
; Output: None
; Destroys: A, X
;==============================================================================

.export DELAY_US
DELAY_US = delay_us_impl

.proc delay_us_impl
        TAX

delay_loop:
        NOP
        NOP
        DEX
        BNE     delay_loop
        RTS
.endproc

;==============================================================================
