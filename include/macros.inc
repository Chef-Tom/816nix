; macros.inc - 816NIX Assembly Macros
; Useful macros for 65816 development

;==============================================================================
; CPU MODE MACROS
;==============================================================================

; Switch to Native Mode (from Emulation Mode)
.macro NATIVE_MODE
        CLC                     ; Clear carry
        XCE                     ; Exchange carry with emulation flag
.endmacro

; Switch to Emulation Mode (from Native Mode)
.macro EMULATION_MODE
        SEC                     ; Set carry
        XCE                     ; Exchange carry with emulation flag
.endmacro

; Set 16-bit Accumulator (Native Mode)
.macro ACC16
        REP     #$20            ; Clear M flag (16-bit A)
.endmacro

; Set 8-bit Accumulator (Native Mode)
.macro ACC8
        SEP     #$20            ; Set M flag (8-bit A)
.endmacro

; Set 16-bit Index Registers (Native Mode)
.macro INDEX16
        REP     #$10            ; Clear X flag (16-bit X/Y)
.endmacro

; Set 8-bit Index Registers (Native Mode)
.macro INDEX8
        SEP     #$10            ; Set X flag (8-bit X/Y)
.endmacro

; Set both Accumulator and Index to 16-bit
.macro REG16
        REP     #$30            ; Clear M and X flags
.endmacro

; Set both Accumulator and Index to 8-bit
.macro REG8
        SEP     #$30            ; Set M and X flags
.endmacro

;==============================================================================
; STACK MACROS
;==============================================================================

; Push all registers (8-bit mode)
.macro PUSH_ALL
        PHA
        PHX
        PHY
.endmacro

; Pull all registers (8-bit mode)
.macro PULL_ALL
        PLY
        PLX
        PLA
.endmacro

; Save processor status (8-bit)
.macro SAVE_P
        PHP
.endmacro

; Restore processor status (8-bit)
.macro RESTORE_P
        PLP
.endmacro

;==============================================================================
; BANK SWITCHING MACROS
;==============================================================================

; Set Data Bank Register
.macro SET_DBR bank
        PHA
        LDA     #bank
        PHA
        PLB
        PLA
.endmacro

; Set Program Bank (requires long jump)
.macro SET_PBR bank
        ; This requires a long JMP or JSL
        ; Use with caution
.endmacro

;==============================================================================
; UART MACROS
;==============================================================================

; Wait for UART transmit ready
.macro UART_TX_WAIT base
:       LDA     base + UART_STATUS
        AND     #UART_ST_TXEMPTY
        BEQ     :-
.endmacro

; Wait for UART receive ready
.macro UART_RX_WAIT base
:       LDA     base + UART_STATUS
        AND     #UART_ST_RXFULL
        BEQ     :-
.endmacro

; Send character in A to UART
.macro UART_SEND base
        UART_TX_WAIT base
        STA     base + UART_DATA
.endmacro

; Receive character from UART to A
.macro UART_RECV base
        UART_RX_WAIT base
        LDA     base + UART_DATA
.endmacro

;==============================================================================
; LCD MACROS
;==============================================================================

; Send command to LCD
.macro LCD_COMMAND cmd
        LDA     #cmd
        JSR     LCD_SEND_CMD
.endmacro

; Send data to LCD
.macro LCD_DATA data
        LDA     #data
        JSR     LCD_SEND_DATA
.endmacro

; Set LCD position (row, col)
.macro LCD_SETPOS row, col
        LDA     #row
        LDX     #col
        JSR     LCD_POS
.endmacro

;==============================================================================
; MEMORY OPERATION MACROS
;==============================================================================

; Zero a byte in memory
.macro ZERO_BYTE addr
        LDA     #0
        STA     addr
.endmacro

; Zero a word in memory
.macro ZERO_WORD addr
        LDA     #0
        STA     addr
        STA     addr+1
.endmacro

; Copy immediate byte to address
.macro STORE_BYTE addr, value
        LDA     #value
        STA     addr
.endmacro

; Copy immediate word to address (little endian)
.macro STORE_WORD addr, value
        LDA     #<value
        STA     addr
        LDA     #>value
        STA     addr+1
.endmacro

;==============================================================================
; STRING MACROS
;==============================================================================

; Define a null-terminated string
.macro ASCIIZ str
        .byte   str, 0
.endmacro

; Print string to console (immediate)
.macro PRINT_STR str
        .local  msg, done
        LDX     #<msg
        LDY     #>msg
        JSR     CSTR
        BRA     done
msg:    ASCIIZ  str
done:
.endmacro

; Print character to console (immediate)
.macro PRINT_CHAR char
        LDA     #char
        JSR     COUT
.endmacro

; Print newline
.macro PRINT_NEWLINE
        PRINT_CHAR ASCII_CR
        PRINT_CHAR ASCII_LF
.endmacro

;==============================================================================
; DELAY MACROS
;==============================================================================

; Short delay (A iterations)
.macro DELAY_SHORT
:       DEX
        BNE     :-
.endmacro

; Delay for specified milliseconds
.macro DELAY count
        LDA     #count
        JSR     DELAY_MS
.endmacro

;==============================================================================
; DEBUGGING MACROS
;==============================================================================

; Breakpoint (BRK instruction with tag byte)
.macro BREAKPOINT tag
        .byte   $00, tag        ; BRK with signature byte
.endmacro

; Print debug message
.macro DEBUG_MSG msg
        .ifdef DEBUG
        PRINT_STR msg
        PRINT_NEWLINE
        .endif
.endmacro

; Print register A as hex
.macro DEBUG_A
        .ifdef DEBUG
        JSR     CHEX
        PRINT_NEWLINE
        .endif
.endmacro

;==============================================================================
; COMPARISON MACROS
;==============================================================================

; Compare A with immediate value
; Affects flags just like CMP
.macro CMP_IMM value
        CMP     #value
.endmacro

; Branch if equal to immediate value
.macro BEQ_IMM value, label
        CMP     #value
        BEQ     label
.endmacro

; Branch if not equal to immediate value
.macro BNE_IMM value, label
        CMP     #value
        BNE     label
.endmacro

;==============================================================================
; BIT MANIPULATION MACROS
;==============================================================================

; Set bit in memory location
.macro SET_BIT addr, bit
        LDA     addr
        ORA     #(1 << bit)
        STA     addr
.endmacro

; Clear bit in memory location
.macro CLEAR_BIT addr, bit
        LDA     addr
        AND     #(~(1 << bit) & $FF)
        STA     addr
.endmacro

; Test bit in memory location
.macro TEST_BIT addr, bit
        LDA     addr
        AND     #(1 << bit)
.endmacro

;==============================================================================
; LOOP MACROS
;==============================================================================

; Simple loop with counter in X
.macro LOOP_X count, label
        LDX     #count
label:
        ; ... loop body ...
        DEX
        BNE     label
.endmacro

; Simple loop with counter in Y
.macro LOOP_Y count, label
        LDY     #count
label:
        ; ... loop body ...
        DEY
        BNE     label
.endmacro

;==============================================================================
; ERROR HANDLING MACROS
;==============================================================================

; Return with carry set (error)
.macro RETURN_ERROR
        SEC
        RTS
.endmacro

; Return with carry clear (success)
.macro RETURN_SUCCESS
        CLC
        RTS
.endmacro

;==============================================================================
; OPTIMIZATION MACROS
;==============================================================================

; No operation (for timing)
.macro NOP2
        NOP
        NOP
.endmacro

; Clear accumulator (faster than LDA #0 in some contexts)
.macro CLEAR_A
        LDA     #0
.endmacro

; Increment 16-bit value at address
.macro INC16 addr
        INC     addr
        BNE     :+
        INC     addr+1
:
.endmacro

; Decrement 16-bit value at address
.macro DEC16 addr
        LDA     addr
        BNE     :+
        DEC     addr+1
:       DEC     addr
.endmacro

;==============================================================================
; CONDITIONAL ASSEMBLY
;==============================================================================

; Version string macro
.macro VERSION_STRING major, minor, patch
        .byte   "v"
        .byte   '0' + major
        .byte   '.'
        .byte   '0' + minor
        .byte   '.'
        .byte   '0' + patch
        .byte   0
.endmacro

;==============================================================================
