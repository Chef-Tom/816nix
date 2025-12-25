; monitor.s - WOZMON-Style Monitor for 65816
; 816NIX Boot ROM

.include "hardware.inc"
.include "macros.inc"

.segment "MONITOR"

;==============================================================================
; monitor_start - Main monitor entry point
;==============================================================================

.export monitor_start

.proc monitor_start
        ; Display prompt
        JSR     print_prompt

main_loop:
        ; Get input line
        JSR     get_line

        ; Parse and execute command
        JSR     parse_command

        ; Repeat
        BRA     main_loop
.endproc

;==============================================================================
; print_prompt - Display monitor prompt
;==============================================================================

.proc print_prompt
        LDA     #'*'
        JSR     COUT
        LDA     #' '
        JMP     COUT
.endproc

;==============================================================================
; get_line - Get input line from console
;==============================================================================
; Output: Input stored in MON_INPUT_BUF
;         X = length of input
;==============================================================================

.proc get_line
        LDX     #0              ; Buffer index

input_loop:
        JSR     CIN             ; Get character

        ; Check for backspace
        CMP     #ASCII_BS
        BEQ     handle_backspace

        ; Check for CR/LF
        CMP     #ASCII_CR
        BEQ     handle_enter
        CMP     #ASCII_LF
        BEQ     handle_enter

        ; Check buffer full
        CPX     #MON_INPUT_SIZE-1
        BCS     input_loop      ; Ignore if buffer full

        ; Echo character
        JSR     COUT

        ; Store in buffer
        STA     MON_INPUT_BUF,x
        INX
        BRA     input_loop

handle_backspace:
        ; Check if buffer empty
        CPX     #0
        BEQ     input_loop

        ; Move cursor back
        LDA     #ASCII_BS
        JSR     COUT
        LDA     #' '
        JSR     COUT
        LDA     #ASCII_BS
        JSR     COUT

        ; Decrement index
        DEX
        BRA     input_loop

handle_enter:
        ; Echo newline
        JSR     CRLF

        ; Null terminate
        LDA     #0
        STA     MON_INPUT_BUF,x

        RTS
.endproc

;==============================================================================
; parse_command - Parse and execute command
;==============================================================================

.proc parse_command
        ; Check if empty line
        LDA     MON_INPUT_BUF
        BEQ     done

        ; Check for single letter commands
        CMP     #'R'
        BEQ     cmd_registers
        CMP     #'r'
        BEQ     cmd_registers

        CMP     #'M'
        BEQ     cmd_mode
        CMP     #'m'
        BEQ     cmd_mode

        ; TODO: Implement hex address parsing for examine/change
        ; For now, just echo back
        LDX     #<unknown_msg
        LDY     #>unknown_msg
        JSR     CSTR

done:
        RTS

cmd_registers:
        JSR     display_registers
        RTS

cmd_mode:
        JSR     display_mode
        RTS

unknown_msg:
        ASCIIZ  "Unknown command"
.endproc

;==============================================================================
; display_registers - Display CPU registers
;==============================================================================

.proc display_registers
        ; TODO: Implement register display
        ; For now, just placeholder
        LDX     #<reg_msg
        LDY     #>reg_msg
        JSR     CSTR
        JSR     CRLF
        RTS

reg_msg:
        ASCIIZ  "A=00 X=00 Y=00 S=FF P=00"
.endproc

;==============================================================================
; display_mode - Display CPU mode
;==============================================================================

.proc display_mode
        LDX     #<mode_msg
        LDY     #>mode_msg
        JSR     CSTR

        ; Check if in native mode
        ; XCE exchanges carry with emulation flag
        ; We can't easily check without changing mode, so just report
        LDX     #<native_msg
        LDY     #>native_msg
        JSR     CSTR

        JSR     CRLF
        RTS

mode_msg:
        ASCIIZ  "CPU Mode: "

native_msg:
        ASCIIZ  "65816 Native"
.endproc

;==============================================================================
; Future commands to implement:
;
; examine      AAAA            - Display byte at address
; examine_range AAAA.BBBB      - Display range
; change       AAAA: DD DD DD  - Write bytes
; run          AAAAG           - Execute at address
; bank         BNN             - Set bank
; test         TAAAA.BBBB      - Test memory
; ide          I               - IDE info
; load         L               - Load from IDE
; save         SAAAA.BBBB      - Save to IDE
;==============================================================================

;==============================================================================
