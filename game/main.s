; ============================================================================
; GAME/MAIN.S — AETHER FALCON: VANGUARD v0.4.0.0 (Nowa gra od zera)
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

    ; Inicjalizacja tablicy cieniowania 3D (16 poziomow x 256 kolorow)
    lea     shade_lut_v2,a0
    moveq   #0,d0
.sl_o:
    moveq   #0,d2
.sl_i:
    move.w  d2,d3
    and.w   #$e0,d3
    move.w  d2,d4
    and.w   #$1f,d4
    moveq   #15,d1
    sub.w   d0,d1
    subq.w  #8,d1
    add.w   d1,d4
    bpl.s   .sl_p0
    moveq   #2,d4
.sl_p0: cmp.w   #31,d4
    ble.s   .sl_p1
    moveq   #31,d4
.sl_p1: or.w    d3,d4
    move.b  d4,(a0)+
    addq.w  #1,d2
    cmp.w   #256,d2
    blt.s   .sl_i
    addq.w  #1,d0
    cmp.w   #16,d0
    blt.s   .sl_o

    move.w  #136,cam_alt
    jsr     init_terrain_lut_68040
    jsr     thea1200_init_hw
    jsr     pt_init

    ; 1. Pelne 4-aktowe intro wektorowe z tlem fabularnym z dysku + muzyka intro
    lea     intro_cine_path(pc),a0
    jsr     vcine_play_from_disk

    ; 2. Interaktywna rozmowa rekrutacyjna w Porcie Solis -> wybor zawodu -> odprawa -> wylot z hangaru
    jsr     recruit_run_dialogue
    jsr     hud_fps_init
    clr.b   info_visible

mainloop:
    jsr     wait_vbl
    jsr     input_update_controls
    jsr     thea1200_read_peripherals

    ; [F5] ($54) = Zapis kampanii na dysk
    cmp.b   #$54,kbd_held_raw
    bne.s   .no_sv
    clr.b   kbd_held_raw
    jsr     audio_sfx_ui
    jsr     mission_save_game
.no_sv:
    ; [M] ($37) = Wycisz / wlacz muzyke
    cmp.b   #$37,kbd_held_raw
    bne.s   .no_mu
    clr.b   kbd_held_raw
    eor.b   #1,music_muted
    beq.s   .mu_on
    move.w  #30000,pt_speed
    move.w  #$000f,$dff096
    bra.s   .no_mu
.mu_on:
    jsr     pt_init
.no_mu:
    ; [N] ($36) = Interaktywna Mapa Galaktyki
    cmp.b   #$36,kbd_held_raw
    bne.s   .no_gm
    clr.b   kbd_held_raw
    jsr     galaxy_open_map
.no_gm:
    jsr     flight_update_360
    tst.b   strato_req
    beq.s   .no_st
    clr.b   strato_req
    eor.b   #1,in_space_mode
    jsr     audio_sfx_thrust
    tst.b   in_space_mode
    bne.s   .to_orb
    move.w  #175,cam_alt
    bra.s   .no_st
.to_orb:
    move.l  #$00005800,cam_x
    move.l  #$00008000,cam_y
    move.b  #2,ship_throttle
.no_st:
    jsr     render_voxel_3d
    jsr     world_update_and_render
    tst.b   in_space_mode
    beq.s   .no_pt
    jsr     vec3d_update_particles
.no_pt:
    jsr     mission_tick_update
    jsr     cockpit_render_hud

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

    IFD LANG_PL
intro_cine_path: dc.b "assets/cine_intro_pl.bin",0
    ELSE
intro_cine_path: dc.b "assets/cine_intro_en.bin",0
    ENDC
    even

    include "flight_ctrl.i"
af_fill_lut_ptr: dc.l 0
    include "vec3d_engine.i"
    include "terrain_3d.i"
    include "thea1200_hw.i"
    include "disk_stream.i"
    include "audio_sfx.i"
    include "vector_cine.i"

cam_x:      dc.l 0
cam_y:      dc.l 0
cam_alt:    dc.w 136
cam_yaw:    dc.w 0
ship_bank:  dc.w 0
vx_rx:      dc.l 0
vx_ry:      dc.l 0
vx_sx:      dc.l 0
vx_sy:      dc.l 0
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

    include "gfx_engine.i"
    include "pt_player.i"
    include "copper_sky.i"
    include "engine3d_core.i"
    include "aura3d_v2.i"
    include "c2p_chunky.i"
    include "game_input.i"
    include "hud_fps.i"
    include "highpoly_meshes.i"
    include "ui_text.i"
    include "galaxy_nav.i"
    include "mission_director.i"
    include "recruit_scene.i"
    include "world_sim.i"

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
exo_voxel_data: incbin "../assets/planet_voxel.bin"
exo_sky_360:    incbin "../assets/sky360.bin"
portraits_gfx:  incbin "../assets/portraits.bin"
    even
exo_tex_solid:  incbin "../assets/textures.bin"

    section fastram_bss,bss
    even
chunky_buf:     ds.b 320*256
vx_ybuf:        ds.w 320
edge_buf:       ds.b 256*8

    section chip_mod,data_c
    even
mod_data:       incbin "../assets/mod_intro.mod"

music_muted: dc.b 0,0
