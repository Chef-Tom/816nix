; ide.s - IDE/ATA Controller Primitives
; 816NIX Boot ROM
; IDE interface via 6522 VIA

.include "hardware.inc"
.include "macros.inc"

.segment "IDE_CODE"

;==============================================================================
; IDE_INIT - Initialize IDE controller
;==============================================================================
; Input: None
; Output: Carry clear if OK, set if error
; Destroys: A
;==============================================================================

.export IDE_INIT
IDE_INIT = ide_init_impl

.proc ide_init_impl
        ; Configure 6522 VIA for IDE interface
        ; Port B = data low byte (bidirectional)
        ; Port A = data high byte (bidirectional)

        ; For now, just set to input mode
        LDA     #$00
        STA     IDE_DDRB
        STA     IDE_DDRA

        ; TODO: Implement actual IDE initialization
        ; - Reset IDE bus
        ; - Wait for BSY to clear
        ; - Check for device presence

        CLC                     ; Success (placeholder)
        RTS
.endproc

;==============================================================================
; IDE_DETECT - Detect IDE drives
;==============================================================================
; Input: None
; Output: A = drive status (bit 0 = master, bit 1 = slave)
; Destroys: A
;==============================================================================

.export IDE_DETECT
IDE_DETECT = ide_detect_impl

.proc ide_detect_impl
        ; TODO: Implement drive detection
        ; - Select master drive
        ; - Read status
        ; - Select slave drive
        ; - Read status

        LDA     #$00            ; No drives detected (placeholder)
        RTS
.endproc

;==============================================================================
; IDE_READ - Read sector from IDE drive
;==============================================================================
; Input: A = drive number (0 = master, 1 = slave)
;        X/Y = LBA sector number (24-bit, low word in X/Y)
;        MON_PTR = buffer address
; Output: Carry clear if OK, set if error
; Destroys: A, X, Y
;==============================================================================

.export IDE_READ
IDE_READ = ide_read_impl

.proc ide_read_impl
        ; TODO: Implement sector read
        ; - Set LBA address
        ; - Issue read command
        ; - Wait for DRQ
        ; - Read 512 bytes to buffer

        SEC                     ; Error (not implemented)
        RTS
.endproc

;==============================================================================
; IDE_WRITE - Write sector to IDE drive
;==============================================================================
; Input: A = drive number (0 = master, 1 = slave)
;        X/Y = LBA sector number (24-bit, low word in X/Y)
;        MON_PTR = buffer address
; Output: Carry clear if OK, set if error
; Destroys: A, X, Y
;==============================================================================

.export IDE_WRITE
IDE_WRITE = ide_write_impl

.proc ide_write_impl
        ; TODO: Implement sector write
        ; - Set LBA address
        ; - Issue write command
        ; - Wait for DRQ
        ; - Write 512 bytes from buffer

        SEC                     ; Error (not implemented)
        RTS
.endproc

;==============================================================================
; IDE_STATUS - Get IDE controller status
;==============================================================================
; Input: None
; Output: A = status register value
; Destroys: A
;==============================================================================

.export IDE_STATUS
IDE_STATUS = ide_status_impl

.proc ide_status_impl
        ; TODO: Read IDE status register
        LDA     #$00            ; Placeholder
        RTS
.endproc

;==============================================================================
