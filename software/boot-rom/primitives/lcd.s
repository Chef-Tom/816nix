; lcd.s - LCD Controller Primitives
; 816NIX Boot ROM
; HD44780-compatible 4x20 LCD via 6522 VIA

.include "hardware.inc"
.include "macros.inc"

.segment "LCD_CODE"

;==============================================================================
; LCD_INIT - Initialize LCD controller
;==============================================================================
; Input: None
; Output: None
; Destroys: A, X
;==============================================================================

.export LCD_INIT
LCD_INIT = lcd_init_impl

.proc lcd_init_impl
        ; Configure 6522 VIA ports
        LDA     #$FF
        STA     LCD_DDRB        ; Port B = output (data)
        LDA     #$07
        STA     LCD_DDRA        ; Port A low 3 bits = output (control)

        ; Wait for LCD power-up (>40ms @ 1MHz = ~40000 cycles)
        LDX     #50
:       JSR     delay_ms
        DEX
        BNE     :-

        ; Initialize LCD in 8-bit mode, 2-line, 5x8 font
        LDA     #(LCD_CMD_FUNC | LCD_8BIT | LCD_2LINE | LCD_5x8)
        JSR     lcd_cmd

        ; Display on, cursor off, blink off
        LDA     #(LCD_CMD_DISPLAY | LCD_DISPLAY_ON | LCD_CURSOR_OFF)
        JSR     lcd_cmd

        ; Clear display
        JSR     LCD_CLEAR

        ; Entry mode: increment, no shift
        LDA     #(LCD_CMD_ENTRY | LCD_ENTRY_INC)
        JSR     lcd_cmd

        RTS
.endproc

;==============================================================================
; LCD_CLEAR - Clear LCD display
;==============================================================================
; Input: None
; Output: None
; Destroys: A
;==============================================================================

.export LCD_CLEAR
LCD_CLEAR = lcd_clear_impl

.proc lcd_clear_impl
        LDA     #LCD_CMD_CLEAR
        JSR     lcd_cmd

        ; Clear command takes ~2ms
        LDA     #3
        JMP     delay_ms
.endproc

;==============================================================================
; LCD_HOME - Return cursor to home position
;==============================================================================
; Input: None
; Output: None
; Destroys: A
;==============================================================================

.export LCD_HOME
LCD_HOME = lcd_home_impl

.proc lcd_home_impl
        LDA     #LCD_CMD_HOME
        JSR     lcd_cmd

        ; Home command takes ~2ms
        LDA     #3
        JMP     delay_ms
.endproc

;==============================================================================
; LCD_CHAR - Output character to LCD
;==============================================================================
; Input: A = character to display
; Output: None
; Destroys: None (A preserved)
;==============================================================================

.export LCD_CHAR
LCD_CHAR = lcd_char_impl

.proc lcd_char_impl
        PHA                     ; Save character
        JSR     lcd_data        ; Send as data
        PLA                     ; Restore character
        RTS
.endproc

;==============================================================================
; LCD_STR - Output null-terminated string to LCD
;==============================================================================
; Input: X = low byte of string address
;        Y = high byte of string address
; Output: None
; Destroys: A, Y
;==============================================================================

.export LCD_STR
LCD_STR = lcd_str_impl

.proc lcd_str_impl
        STX     MON_PTR
        STY     MON_PTR+1

        LDY     #0

loop:
        LDA     (MON_PTR),y
        BEQ     done

        JSR     LCD_CHAR

        INY
        BNE     loop

        ; Handle page crossing
        INC     MON_PTR+1
        BRA     loop

done:
        RTS
.endproc

;==============================================================================
; LCD_POS - Position cursor on LCD
;==============================================================================
; Input: A = row (0-3)
;        X = column (0-19)
; Output: None
; Destroys: A, X
;==============================================================================

.export LCD_POS
LCD_POS = lcd_pos_impl

.proc lcd_pos_impl
        ; Save column
        STX     MON_TEMP

        ; Get row offset
        TAX
        LDA     row_offsets,x
        CLC
        ADC     MON_TEMP        ; Add column

        ORA     #LCD_CMD_DDRAM  ; Set DDRAM address command
        JMP     lcd_cmd

row_offsets:
        .byte   LCD_ROW1, LCD_ROW2, LCD_ROW3, LCD_ROW4
.endproc

;==============================================================================
; lcd_cmd - Send command to LCD
;==============================================================================
; Input: A = command byte
; Output: None
; Destroys: A
;==============================================================================

.proc lcd_cmd
        PHA                     ; Save command

        ; Set RS=0 (command), RW=0 (write), E=0
        LDA     #0
        STA     LCD_ORA

        ; Put command on data bus
        PLA
        STA     LCD_ORB

        ; Pulse Enable high then low
        LDA     #LCD_E
        STA     LCD_ORA
        LDA     #0
        STA     LCD_ORA

        ; Wait for command to execute (~50us minimum)
        JMP     delay_50us
.endproc

;==============================================================================
; lcd_data - Send data to LCD
;==============================================================================
; Input: A = data byte
; Output: None
; Destroys: A
;==============================================================================

.proc lcd_data
        PHA                     ; Save data

        ; Set RS=1 (data), RW=0 (write), E=0
        LDA     #LCD_RS
        STA     LCD_ORA

        ; Put data on data bus
        PLA
        STA     LCD_ORB

        ; Pulse Enable high then low
        LDA     #(LCD_RS | LCD_E)
        STA     LCD_ORA
        LDA     #LCD_RS
        STA     LCD_ORA

        ; Wait for data to be written (~50us minimum)
        JMP     delay_50us
.endproc

;==============================================================================
; Delay routines
;==============================================================================

; Delay approximately 1ms @ 1MHz
.proc delay_ms
        PHA
        PHX
delay_loop:
        LDX     #250            ; 250 * 4 cycles = 1000 cycles = 1ms @ 1MHz
:       DEX
        BNE     :-
        DEC
        BNE     delay_loop
        PLX
        PLA
        RTS
.endproc

; Delay approximately 50us @ 1MHz
.proc delay_50us
        PHX
        LDX     #12             ; 12 * 4 cycles ≈ 50 cycles ≈ 50us @ 1MHz
:       DEX
        BNE     :-
        PLX
        RTS
.endproc

;==============================================================================
