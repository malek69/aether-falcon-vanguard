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
    lea     shade_lut_v2,a0
    moveq   #0,d0                   ; poziom jasnosci 0..15 (0=najjasniejszy, 15=cien)
.sl_o:
    moveq   #0,d2                   ; indeks koloru 0..255
.sl_i:
    move.w  d2,d3
    and.w   #$e0,d3                 ; baza 32-kolorowego banku palety (0,32,64,96,128,160,192,224)
    move.w  d2,d4
    and.w   #$1f,d4                 ; jasnosc bazowa w banku (0..31)
    moveq   #15,d1
    sub.w   d0,d1                   ; 15..0
    subq.w  #8,d1                   ; -8..+7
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
    move.w  #135,cam_alt
    jsr     init_terrain_lut_68040
    jsr     thea1200_init_hw
    lea     intro_disk_path(pc),a0
    jsr     af_play_disk_cutscene
    jsr     recruit_run_interview
    jsr     hud_fps_init
    clr.b   info_visible
    clr.w   cine_bar_h
mainloop:
    jsr     wait_vbl
    jsr     input_update_controls
    jsr     thea1200_read_peripherals
    cmp.b   #$54,kbd_held_raw
    bne.s   .no_sv
    clr.b   kbd_held_raw
    jsr     exo_play_sfx_ping
    jsr     exo_save_game
.no_sv:
    jsr     flight_update_360
    tst.b   strato_req
    beq.s   .no_strato
    clr.b   strato_req
    jsr     exo_play_stratosphere_transition
.no_strato:
    jsr     render_voxel_3d
    jsr     exo_update_and_draw_world
    jsr     vec3d_update_particles
    jsr     camp_update_progress
    jsr     exo_draw_ship_and_hud
    jsr     cine_update_and_draw
    jsr     exo_draw_logbook_overlay
    jsr     exo_check_victory
    clr.w   bbox_x1
    move.w  #319,bbox_x2
    clr.w   bbox_y1
    move.w  #255,bbox_y2
    jsr     cine_update_and_draw
    tst.w   cine_bar_h
    ble.s   .no_lb
    subq.w  #1,cine_bar_h
    jsr     cine_draw_letterbox
.no_lb:
    cmp.b   #$36,kbd_held_raw
    bne.w   .no_md
    clr.b   kbd_held_raw
    jsr     galaxy_open_map
    bra.w   .no_md
    nop
    addq.b  #1,aga_mood
    cmp.b   #3,aga_mood
    blt.s   .md_ok
    clr.b   aga_mood
.md_ok: move.b  aga_mood(pc),d0
    bne.s   .md1
    move.w  #256,aga_tint_r
    move.w  #256,aga_tint_g
    move.w  #256,aga_tint_b
    bra.s   .md_ap
.md1:   cmp.b   #1,d0
    bne.s   .md2
    move.w  #310,aga_tint_r
    move.w  #210,aga_tint_g
    move.w  #160,aga_tint_b
    bra.s   .md_ap
.md2:   move.w  #340,aga_tint_r
    move.w  #130,aga_tint_g
    move.w  #130,aga_tint_b
.md_ap: lea     aga_pal256,a0
    jsr     aga_apply_24bit_tint
.no_md:
    jsr     c2p_160x128_to_aga
    jsr     hud_fps_tick
    jsr     hud_draw_overlay
    tst.b   kbd_matrix+$45
    beq.w   mainloop
shutdown:
    jsr     sys_restore
exit_program:
    movem.l (sp)+,d0-a6
    moveq   #0,d0
    rts
    include "flight_ctrl.i"
af_fill_lut_ptr: dc.l 0
    IFD LANG_PL
intro_disk_path: dc.b "data/cine_intro_pl.bin",0
    ELSE
intro_disk_path: dc.b "data/cine_intro_en.bin",0
    ENDC
    even
    include "vec3d_engine.i"
    include "terrain_3d.i"
    include "cinematic_fx.i"
    include "thea1200_hw.i"
cam_x:      dc.l 0
cam_y:      dc.l 0
cam_alt:    dc.w 135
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

grid_enabled: dc.b 0
mirror_enabled: dc.b 0
shadows_enabled: dc.b 0
flare_enabled: dc.b 0
    include "game_input.i"

STATE_GAMEPLAY equ 2
af_state: dc.w 2
scene_timeline_table: dc.l 0,0,0,0
    include "hud_fps.i"
    include "exo_ship_hud.i"
    include "exo_world_objs.i"
    include "space_station_port.i"
    include "highpoly_meshes.i"
    include "galaxy_map.i"
    include "campaign_engine.i"
    include "recruit_dialogue.i"
    include "exo_menu.i"
    include "exo_save_load.i"
    include "exo_sound.i"
    include "exo_victory.i"
    include "af_cutscene_player.i"
    include "vec_cutscene_module.i"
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
aga_pal256:     incbin "../data/exo_pal256.bin"
    even
exo_voxel_data: incbin "../data/exo_voxel.bin"
exo_sky_360:
    incbin  "../data/exo_sky360.bin"
exo_portrait_gfx:
    incbin  "../data/exo_portrait.bin"
exo_role_portraits:
    incbin  "../data/exo_role_portraits.bin"
    even
exo_tex_solid:
    incbin  "../data/exo_textures.bin"
    section fastram_bss,bss
    even
chunky_buf:     ds.b 320*256
vx_ybuf:        ds.w 320
edge_buf:       ds.b 256*8

    section chip_mod,data_c
    even
mod_data: incbin "../data/exo_theme.mod"
    ds.b 16384
