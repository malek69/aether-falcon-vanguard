; ============================================================================
; ENGINE/AUDIO_SFX.I — Lekkie, nieblokujace SFX DMA na ukladzie Paula (kanal 3)
; ============================================================================
        section code,code

audio_play_sfx:
        movem.l d0/a0-a1,-(sp)
        and.w   #7,d0
        lsl.w   #8,d0
        add.w   d0,d0
        lea     sfx_bank_chip,a1
        adda.w  d0,a1
        lea     $dff000,a0
        move.w  #$0008,$96(a0)          ; Zatrzymaj DMA kanalu 3
        move.l  a1,$d0(a0)              ; AUD3LCH/L
        move.w  #256,$d4(a0)            ; AUD3LEN
        move.w  d1,$d6(a0)              ; AUD3PER
        move.w  #64,$d8(a0)             ; AUD3VOL
        move.w  #$8008,$96(a0)          ; Wlacz DMA kanalu 3
        movem.l (sp)+,d0/a0-a1
        rts

audio_sfx_ui:     moveq #0,d0; move.w #160,d1; bra.s audio_play_sfx
audio_sfx_laser:  moveq #1,d0; move.w #145,d1; bra.s audio_play_sfx
audio_sfx_boom:   moveq #2,d0; move.w #240,d1; bra.s audio_play_sfx
audio_sfx_dock:   moveq #3,d0; move.w #175,d1; bra.s audio_play_sfx
audio_sfx_thrust: moveq #4,d0; move.w #220,d1; bra.s audio_play_sfx
audio_sfx_alarm:  moveq #5,d0; move.w #155,d1; bra.s audio_play_sfx

exo_play_sfx_ping:      bra.s audio_sfx_ui
exo_play_sfx_beam:      bra.s audio_sfx_laser
exo_play_sfx_dock:      bra.s audio_sfx_dock
exo_draw_hud_and_radar: rts
exo_draw_ship_and_hud:  jmp   wc_render_cockpit
safe_nop_rts:           rts

        even
cine_active:          dc.b 0
in_title_menu:        dc.b 0
logbook_open:         dc.b 0
ship_upg_lvl:         dc.b 0
        even
scene_timeline_table: dc.l safe_nop_rts,safe_nop_rts,safe_nop_rts,safe_nop_rts

        section sfx_chip,data_c
        even
sfx_bank_chip:
        incbin  "../assets/sfx_bank.bin"
        section code,code
