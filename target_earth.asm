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
temp_ptr:               .RES 2                  ; Temporary pointer; no guarantees about lifetime.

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
initialization:         SEI

                        LDA #>main_jump_table   ; Initialize the high byte of the main state ptr to the high byte of 
                        STA main_state_ptr+1    ;    the main jump table address.  We only have to do this ONCE.

                        LDA #<splash_screen_state ; Set the current state to the address of the splash screen handler.
                        STA main_state_ptr      ;

                        LDA #1                  ; "We are here!"
                        STA $8000               ;
                        ;RTS

;---------------------------------------------------------------------------------------------------------------------
; SERVICE LOOP
;---------------------------------------------------------------------------------------------------------------------
.segment "CODE"                                 ; Generic code segment.

service_loop:           LDA #0                  ; Initialize update_frame_size to 0 (the beginning of the
                        STA update_frame_size   ;    update_frame routine).

                        JMP (main_state_ptr)    ; Jump to the current main state handler.

wait_vblank_begin:      LDA $E840               ; Read VIA Port B
                        AND #$20                ; Mask bit 5 (%00100000)
                        BNE wait_vblank_begin   ; If 1, VBLANK hasn't started, loop back

                        LDA #$20                ; Add an RTS instruction to the end of the update frame routine.
                        STA update_frame_size   ;
                        JSR update_frame        ; Update the video frame.

                        JMP service_loop        ; Next frame.

;---------------------------------------------------------------------------------------------------------------------
; DRAW SHIELD LAYER
;---------------------------------------------------------------------------------------------------------------------
; A                     character to draw
; temp_ptr              address of first char to draw *plus 40*
;---------------------------------------------------------------------------------------------------------------------
draw_shield_layer:      
                        LDY #$28                ;
shield_loop1:           DEY                     ;
                        STA (<temp_ptr),Y       ;
                        DEY                     ;
                        STA (<temp_ptr),Y       ;
                        DEY                     ;
                        STA (<temp_ptr),Y       ;
                        DEY                     ;
                        STA (<temp_ptr),Y       ;
                        BNE shield_loop1        ;

                        RTS
;---------------------------------------------------------------------------------------------------------------------
; SPLASH SCREEN STATE HANDLER
;---------------------------------------------------------------------------------------------------------------------
splash_screen:          LDA #$93                ; Clear the screen.
                        JSR $FFD2               ;

                        LDA #$81                ;
                        STA temp_ptr+1          ;

                        LDA #$90                ; Draw top shield layer.
                        STA temp_ptr            ;
                        LDA #$BA                ; 7F?
                        JSR draw_shield_layer   ;

                        LDA #$B8                ; Draw middle shield layer.
                        STA temp_ptr            ;
                        LDA #$66                ;
                        JSR draw_shield_layer   ;

                        LDA #$E0                ; Draw bottom shield layer.
                        STA temp_ptr            ;
                        LDA #$78                ; E8?
                        JSR draw_shield_layer   ;

                        JMP wait_vblank_begin

draw_base:              LDA #$70
                        STA $83AB
                        LDA #$5B                ; 71?
                        STA $83AC
                        LDA #$6E
                        STA $83AD
                        LDA #$A0                ; E8?
                        STA $83D3
                        LDA #$A0
                        STA $83D4
                        LDA #$A0
                        STA $83D5
                        RTS

                        RTS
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
