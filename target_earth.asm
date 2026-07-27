;=====================================================================================================================
; target_earth.asm
;---------------------------------------------------------------------------------------------------------------------
; (c) 2026 Brad Johnson - NWFC Heavy Industries
;=====================================================================================================================

.setcpu "6502"

.export splash_screen

SCREEN = $8000

;---------------------------------------------------------------------------------------------------------------------
; LOAD ADDRESS
;---------------------------------------------------------------------------------------------------------------------
.segment "LOADADDR"

                        .word $0401             ; Tells the PET to load this program at $0401

;---------------------------------------------------------------------------------------------------------------------
; VARIABLES
;---------------------------------------------------------------------------------------------------------------------
.segment "ZEROPAGE"

main_state_ptr:         .RES 2                  ; Current state of the game = ptr to current state handler.
update_frame_size:      .RES 1                  ; Number of bytes in the update frame routine.

;---------------------------------------------------------------------------------------------------------------------
; ENTRY POINT
;---------------------------------------------------------------------------------------------------------------------
.segment "ENTRY_POINT"                          ; Entry point for the program.

                        .WORD next_line         ; Pointer to the next BASIC line (little-endian)
                        .WORD 10                ; BASIC Line Number
                        .BYTE $9E               ; BASIC Token for "SYS"

                        .BYTE " 1038"           ; The text string representation of the target address:
                                                ; " 1038" $0401 + 13 bytes of BASIC header = 1038 ($040E)
                                                ; where "main_start" lives.
    
                        .BYTE $00               ; Marks the end of this BASIC line
next_line:              .WORD $0000             ; Marks the absolute end of the BASIC program


;---------------------------------------------------------------------------------------------------------------------
; INITIALIZATION
;---------------------------------------------------------------------------------------------------------------------
initialization:         LDA #>main_jump_table   ; Initialize the high byte of the main state ptr to the high byte of 
                        STA main_state_ptr+1    ;    the main jump table address.  We only have to do this ONCE.

                        LDA #<splash_screen_state ; Set the current state to the address of the splash screen handler.
                        STA main_state_ptr      ;


;---------------------------------------------------------------------------------------------------------------------
; SERVICE LOOP
;---------------------------------------------------------------------------------------------------------------------
.segment "CODE"                                 ; Generic code segment.

service_loop:           LDA #0                  ; Initialize update_frame_size to 0 (the beginning of the
                        STA update_frame_size   ;    update_frame routine).

                        JMP (main_state_ptr)    ; Jump to the current main state handler.

wait_vblank_begin:      ; Wait for VBLANK begin

                        LDA #$20                ; Add an RTS instruction to the end of the update frame routine.
                        STA update_frame_size   ;
                        JSR update_frame        ; Update the video frame.

wait_vblank_end:        ; Wait for VBLANK end

                        JMP service_loop        ; Next frame.


;---------------------------------------------------------------------------------------------------------------------
; SPLASH SCREEN STATE HANDLER
;---------------------------------------------------------------------------------------------------------------------
splash_screen:          NOP
                        NOP
                        JMP service_loop        ; Return to the service loop.

;---------------------------------------------------------------------------------------------------------------------
; UPDATE_FRAME
;---------------------------------------------------------------------------------------------------------------------
.segment "UPDATE_FRAME"                         ; Because a single byte is used to keep track of the size of the
                                                ;    update_frame routine, keep the routine itself in its own
                                                ;    page-aligned segment.
update_frame:           .RES $100

.segment "JUMP_TABLES"                          ; Generic code segment.
;---------------------------------------------------------------------------------------------------------------------
; Tables are accessed via a segmented trampoline.
;---------------------------------------------------------------------------------------------------------------------
main_jump_table:
splash_screen_state:    JMP splash_screen       ; Splash screen state handler.
