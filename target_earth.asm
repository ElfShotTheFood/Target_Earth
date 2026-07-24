;=================================================================================================
; target_earth.asm
;-------------------------------------------------------------------------------------------------
; (c) 2026 Brad Johnson - NWFC Heavy Industries
;=================================================================================================

.setcpu "6502"

;.import custom_routine
;.export global_var
SCREEN = $8000

.segment "LOADADDR"

                    .word $0401         ; Tells the PET to load this program at $0401

;-------------------------------------------------------------------------------------------------
; STARTUP SEGMENT
; Contains code that is the equivalent of: 10 SYS 1038
;-------------------------------------------------------------------------------------------------
.segment "STARTUP"

                    .word next_line     ; Pointer to the next BASIC line (little-endian)
                    .word 10            ; BASIC Line Number (10)
                    .byte $9E           ; BASIC Token for "SYS"

                    .byte " 1038"       ; The text string representation of the target address:
                                        ; " 1038" $0401 + 13 bytes of BASIC header = 1038 ($040E)
                                        ; where "main_start" lives.
    
                    .byte $00           ; End of this BASIC line
next_line:          .word $0000         ; $0000 marks the absolute end of the BASIC program

;-------------------------------------------------------------------------------------------------
; CODE SEGMENT
; This is the actual program, starting exactly at memory address 1038 / $040E
;-------------------------------------------------------------------------------------------------
.segment "CODE"
initialization:     NOP

                    JSR temp_routine

service_loop:       ; Main service loop code

wait_vblank_begin:  ; Wait for VBLANK begin

render_changes:     ; Render changes to the screen.

wait_vblank_end:    ; Wait for VBLANK end

                    JMP service_loop    ; Go do another frame.
