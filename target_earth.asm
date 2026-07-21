; ================================================================================================
;  target_earth.asm
; ================================================================================================

.setcpu "6502"

;.import custom_routine
;.export global_var
SCREEN = $8000

.segment "LOADADDR"
.word $0401             ; Tells the PET to load this program at $0401

; =========================================================================
; BASIC AUTOSTART HEADER
; This generates the equivalent of: 10 SYS 1037
; =========================================================================
.segment "STARTUP"
    .word next_line     ; Pointer to the next BASIC line (little-endian)
    .word 10            ; BASIC Line Number (10)
    .byte $9E           ; BASIC Token for "DeSYS"
    
    ; The text string representation of the target address: " 1038"
    ; $0401 + 13 bytes of BASIC header = 1038 ($040E) where "main_start" lives.
    .byte " 1038"       
    
    .byte $00           ; End of this BASIC line
next_line:
    .word $0000         ; $0000 marks the absolute end of the BASIC program

; =========================================================================
; YOUR MACHINE CODE (Starts exactly at memory address 1038 / $040E)
; =========================================================================
.segment "CODE"
main_start:
    
    LDA   #$01
    STA   SCREEN
    RTS                 ; RTS will now safely drop back to BASIC prompt!