; vectors.s - Interrupt and Reset Vectors
; 816NIX Boot ROM

.include "hardware.inc"
.include "macros.inc"

.segment "VECTORS"

;==============================================================================
; 6502 EMULATION MODE VECTORS ($FFFA-$FFFF)
;==============================================================================

        .addr   NMI_Handler     ; $FFFA-$FFFB: NMI vector
        .addr   RESET_Handler   ; $FFFC-$FFFD: RESET vector
        .addr   IRQ_Handler     ; $FFFE-$FFFF: IRQ/BRK vector

;==============================================================================
; Notes:
; - These vectors are used when CPU is in 6502 emulation mode
; - Native mode uses vectors at $00FFE0-$00FFFF (in Bank 0)
; - Boot ROM starts in emulation mode, so RESET goes to RESET_Handler
;==============================================================================

; Native mode vectors would be defined elsewhere when we implement them
; For now, the boot ROM operates primarily in emulation mode for compatibility
