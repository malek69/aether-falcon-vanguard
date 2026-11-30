; ============================================================================
; GAME/MAIN.S — AETHER FALCON: VANGUARD v0.4.0.0 (Wing Commander / FreeSpace)
; Poligonowa grafika 3D AGA 60 FPS + Muzyka ProTracker + Misje z dysku
; ============================================================================
BPL_SIZE equ 40*256
    machine 68040
    section code,code

start:
    movem.l d0-a6,-(sp)
    jsr     sys_takeover
    tst.l   d0
    beq.w   exit_program

    lea     aga_pal256,a0
    jsr     load_aga_256_palette

    jsr     thea1200_init_hw
    jsr     pt_init
    jsr     hud_fps_init
    clr.b   info_visible

    ; 1. Intro 3D eskadry VANGUARD przed krazownikiem TCS Aether
    jsr     wc_play_intro_3d

    ; 2. Sala Odpraw Eskadry (wczytuje misje z dysku, wybor mysliwca, start z katapulty)
    jsr     wc_run_briefing_room

mainloop:
    jsr     wait_vbl
    jsr     input_update_controls
    jsr     thea1200_read_peripherals

    ; [M] ($37) = Wycisz / wlacz muzyke
    cmp.b   #$37,kbd_held_raw
    bne.s   .no_mu
    clr.b   kbd_held_raw
    eor.b   #1,music_muted
    beq.s   .mu_on
    move.b  #1,pt_paused
    move.w  #$000f,$dff096
    bra.s   .no_mu
.mu_on:
    clr.b   pt_paused
    jsr     pt_init
.no_mu:
    ; [F5] ($54) = Zapisz postep kampanii na dysk
    cmp.b   #$54,kbd_held_raw
    bne.s   .no_sv
    clr.b   kbd_held_raw
    jsr     audio_sfx_ui
    jsr     wc_save_disk
.no_sv:
    jsr     flight_update_360
    jsr     wc_update_and_render_space
    jsr     wc_render_cockpit

    moveq   #22,d7
    jsr     ui_draw_letterbox

    clr.w   bbox_x1
    move.w  #319,bbox_x2
    clr.w   bbox_y1
    move.w  #255,bbox_y2
    jsr     c2p_160x128_to_aga
    jsr     hud_fps_tick
    jsr     hud_draw_overlay

    tst.b   kbd_matrix+$45          ; ESC = wyjscie do systemu
    beq.w   mainloop

shutdown:
    jsr     sys_restore
exit_program:
    movem.l (sp)+,d0-a6
    moveq   #0,d0
    rts

music_muted: dc.b 0,0
in_space_mode: dc.b 1,0
cam_x:      dc.l 0
cam_y:      dc.l 0
cam_alt:    dc.w 136
cam_yaw:    dc.w 0
cam_pitch:  dc.w 112
copper_set_sky_theme: rts
ship_bank:  dc.w 0
disp_bpl1:  dc.l 0
draw_bpl1:  dc.l 0
disp_bpl2:  dc.l 0
draw_bpl2:  dc.l 0
disp_bpl3:  dc.l 0
draw_bpl3:  dc.l 0
disp_bpl4:  dc.l 0
draw_bpl4:  dc.l 0
disp_bpl5:  dc.l 0
draw_bpl5:  dc.l 0
disp_bpl6:  dc.l 0
draw_bpl6:  dc.l 0
disp_bpl7:  dc.l 0
draw_bpl7:  dc.l 0
disp_bpl8:  dc.l 0
draw_bpl8:  dc.l 0
cop_bpl1_ptr: dc.l 0
cop_bpl2_ptr: dc.l 0
cop_bpl3_ptr: dc.l 0
cop_bpl4_ptr: dc.l 0
cop_bpl5_ptr: dc.l 0
cop_bpl6_ptr: dc.l 0
cop_bpl7_ptr: dc.l 0
cop_bpl8_ptr: dc.l 0
copper_ptr:   dc.l 0
player_shield: dc.w 100
weapon_energy: dc.w 256
strato_req:    dc.b 0,0

    include "flight_ctrl.i"
    include "thea1200_hw.i"
    include "disk_stream.i"
    include "audio_sfx.i"
    include "poly3d_fast.i"
    include "wc_models.i"
    include "gfx_engine.i"
    include "pt_player.i"
    include "c2p_chunky.i"
    include "game_input.i"
    include "hud_fps.i"
    include "ui_text.i"
    include "wc_briefing.i"
    include "wc_space_sim.i"

    even
sin_tab:
    dc.w 256,256,256,255,255,254,253,252,251,250,248,247,245,243,241,239
    dc.w 237,234,231,229,226,223,220,216,213,209,206,202,198,194,190,185
    dc.w 181,177,172,167,162,157,152,147,142,137,132,126,121,115,109,104
    dc.w 98,92,86,80,74,68,62,56,50,44,38,31,25,19,13,6
    dc.w 0,-6,-13,-19,-25,-31,-38,-44,-50,-56,-62,-68,-74,-80,-86,-92
    dc.w -98,-104,-109,-115,-121,-126,-132,-137,-142,-147,-152,-157,-162,-167,-172,-177
    dc.w -181,-185,-190,-194,-198,-202,-206,-209,-213,-216,-220,-223,-226,-229,-231,-234
    dc.w -237,-239,-241,-243,-245,-247,-248,-250,-251,-252,-253,-254,-255,-255,-256,-256
    dc.w -256,-256,-256,-255,-255,-254,-253,-252,-251,-250,-248,-247,-245,-243,-241,-239
    dc.w -237,-234,-231,-229,-226,-223,-220,-216,-213,-209,-206,-202,-198,-194,-190,-185
    dc.w -181,-177,-172,-167,-162,-157,-152,-147,-142,-137,-132,-126,-121,-115,-109,-104
    dc.w -98,-92,-86,-80,-74,-68,-62,-56,-50,-44,-38,-31,-25,-19,-13,-6
    dc.w 0,6,13,19,25,31,38,44,50,56,62,68,74,80,86,92
    dc.w 98,104,109,115,121,126,132,137,142,147,152,157,162,167,172,177
    dc.w 181,185,190,194,198,202,206,209,213,216,220,223,226,229,231,234
    dc.w 237,239,241,243,245,247,248,250,251,252,253,254,255,255,256,256
    dc.w 256,256,256,255,255,254,253,252,251,250,248,247,245,243,241,239
    dc.w 237,234,231,229,226,223,220,216,213,209,206,202,198,194,190,185
    dc.w 181,177,172,167,162,157,152,147,142,137,132,126,121,115,109,104
    dc.w 98,92,86,80,74,68,62,56,50,44,38,31,25,19,13,6

    section fastram_data,data
    even
aga_pal256:     incbin "../assets/pal256.bin"
        even
portraits_gfx:  incbin "../assets/portraits.bin"

    section fastram_bss,bss
    even
chunky_buf:     ds.b 320*256
exo_voxel_data: ds.b 16
zbuf_3d:        ds.w 320*256

    section chip_mod,data_c
    even
mod_data:       incbin "../assets/mod_intro.mod"
        even
mod_battle_data: incbin "../assets/mod_battle.mod"
