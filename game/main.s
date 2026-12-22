IPC_PARAM_IN equ $30
BPL_SIZE equ 80*480
    machine 68040
    section code,code

start:
    movem.l d0-a6,-(sp)
    bsr.w   af_load_world_assets
    jsr     sys_takeover
    tst.l   d0
    bne.s   .ok_sys
    jmp     exit_program
.ok_sys:

    move.l  #0,vbl_tick
    jsr     thea1200_init_hw
    jsr     af_load_progress_disk
    jsr     fs2_audio_init
    jsr     pt_init
    move.w  #$820f,$dff096
    jsr     pt_init
    jsr     fs2_build_ship_textures

    lea     aga_pal256,a0
    jsr     load_aga_256_palette

    move.w  #320,mouse_x
    move.w  #240,mouse_y
    clr.w   mouse_dx
    clr.w   mouse_dy
    move.b  #1,in_space_mode
    move.b  #33,ship_throttle
    move.b  #1,cam_3d_active

    lea     fs2_ships+6*32,a0
    move.l  #310<<16,(a0)
    move.l  #-40<<16,4(a0)
    move.l  #940<<16,8(a0)
    clr.l   12(a0)
    clr.w   16(a0)
    clr.l   18(a0)
    clr.w   22(a0)
    move.w  #9999,24(a0)
    move.w  #9999,26(a0)
    move.b  #5,28(a0)
    move.b  #2,29(a0)
    clr.w   30(a0)
    moveq   #1,d0
    bsr.w   af_switch_music
    bsr.w   fs2_show_title_screen
    moveq   #2,d0
    bsr.w   af_switch_music
    move.b  player_role,d0
    cmp.b   #1,d0
    bne.s   .rl_eng
    move.b  #1,af_wpn_level
    bra.s   .rl_dn
.rl_eng:cmp.b   #2,d0
    bne.s   .rl_dn
    move.w  #160,af_max_shield
    move.w  #160,player_shield
.rl_dn:
    lea     fs2_ships+5*32,a0
    move.l  #-260<<16,(a0)
    move.l  #45<<16,4(a0)
    move.l  #860<<16,8(a0)
    clr.l   12(a0)
    clr.w   16(a0)
    clr.l   18(a0)
    clr.w   22(a0)
    move.w  #9999,24(a0)
    move.w  #9999,26(a0)
    move.b  #4,28(a0)
    move.b  #2,29(a0)
    clr.w   30(a0)
    lea     fs2_ships,a0
    clr.w   3*32+24(a0)             ; usun mylacego bota Hercules ze slotu 3
    jsr     af_setup_sector_encounter
    bsr.w   af_setup_sector_encounter
    clr.w   user_yaw
    clr.w   user_pitch
    clr.w   cam_yaw
    clr.w   cam_pitch
    clr.w   cam_yaw_10
    clr.w   cam_pitch_10
    clr.w   ship_bank
    move.w  #320,mouse_x
    move.w  #240,mouse_y
    clr.w   mouse_dx
    clr.w   mouse_dy
    move.b  #$ff,kbd_held_raw
    clr.l   cam_x
    clr.l   cam_y
    clr.l   cam_z
    clr.b   cine_active
    jsr     fs2_play_voice_engage

    clr.b   in_title_menu
mainloop:
    jsr     wait_vbl
    jsr     input_update_controls
    jsr     thea1200_read_peripherals
    btst    #6,CIAAPRA
    seq     fire_held

    jsr     fs2_flight_update_360
    jsr     fs2_update_camera_matrix
    jsr     fs2_render_space_skybox
    jsr     fs2_update_and_draw_world
    ;jsr     vec3d_update_particles
    jsr     fs2_draw_cockpit_hud
    jsr     fs2_audio_tick
    bsr.w   fs2_check_victory
    bsr.w   fs2_check_defeat

    jsr     c2p_640x480_to_aga
    move.b  #1,swap_ready
    ;jsr     hud_draw_overlay

    move.b  kbd_held_raw,d0
    cmp.b   #$45,d0
    bne.s   .no_sh
    jmp     shutdown
.no_sh:
    jmp     mainloop


; ============================================================================
; DEDYKOWANY EKRAN TYTULOWY FREESPACE 2 AGA / THEA1200 (ZAMIAST STAREGO DEMA)
; ============================================================================
fs2_show_title_screen:
        movem.l d0-d7/a0-a5,-(sp)
        move.b  #$ff,kbd_held_raw
        clr.w   fs2_brf_rot
.tl_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        lea     chunky_buf,a0
        move.l  #76799,d0
        moveq   #0,d1
.cl_t:  move.l  d1,(a0)+
        dbf     d0,.cl_t
        jsr     clear_zbuffer_v2
        jsr     fs2_render_space_skybox

        lea     chunky_buf+24*640+32,a0
        move.w  #575,d0
.top_b: move.b  #159,(a0,d0.w)
        move.b  #159,424*640(a0,d0.w)
        dbf     d0,.top_b

        lea     chunky_buf+64*640+32,a0
        move.w  #278,d0
.lp_h:  move.b  #156,(a0,d0.w)
        move.b  #156,326*640(a0,d0.w)
        move.b  #156,264(a0,d0.w)
        move.b  #156,326*640+264(a0,d0.w)
        dbf     d0,.lp_h
        move.w  #326,d1
.lp_v:  move.b  #156,(a0)
        move.b  #156,278(a0)
        move.b  #156,296(a0)
        move.b  #156,576(a0)
        adda.w  #640,a0
        dbf     d1,.lp_v

        addq.w  #4,fs2_brf_rot
        move.w  fs2_brf_rot,d0
        move.w  #90,d1
        moveq   #0,d2
        bsr.w   vec_set_rot_xyz
        clr.w   vec_cam_x
        clr.w   vec_cam_y
        clr.w   vec_cam_z
        move.w  #90,vec_light_x
        move.w  #140,vec_light_y
        move.w  #-240,vec_light_z
        move.w  #8,vec_light_boost
        lea     g_fs2_mara_verts,a0
        move.w  #g_fs2_mara_vcount,d7
        move.w  #-260,d4
        move.w  #20,d5
        move.w  #780,d6
        bsr.w   vec_transform_hp_mesh
        lea     g_fs2_mara_tris,a0
        move.b  #160,d5
        move.b  #1,vec_cockpit_mode
        bsr.w   vec_draw_gouraud_mesh
        clr.b   vec_cockpit_mode

        cmp.b   #$01,kbd_held_raw
        bne.s   .chk_w2
        move.b  #$ff,kbd_held_raw
        clr.b   af_wpn_level
.chk_w2:cmp.b   #$02,kbd_held_raw
        bne.s   .txt_b
        move.b  #$ff,kbd_held_raw
        move.b  #1,af_wpn_level
.txt_b: lea     fs2_ttl_1,a2
        lea     chunky_buf+36*640+176,a3
        jsr     fs2_draw_mini_text
        lea     fs2_brf_h1,a2
        lea     chunky_buf+74*640+52,a3
        jsr     fs2_draw_mini_text
        lea     fs2_brf_h2,a2
        lea     chunky_buf+74*640+348,a3
        jsr     fs2_draw_mini_text
        lea     fs2_ttl_2,a2
        lea     chunky_buf+112*640+344,a3
        jsr     fs2_draw_mini_text
        lea     fs2_brf_obj1,a2
        lea     chunky_buf+136*640+344,a3
        jsr     fs2_draw_mini_text
        lea     fs2_brf_obj2,a2
        lea     chunky_buf+154*640+344,a3
        jsr     fs2_draw_mini_text
        lea     fs2_ttl_3,a2
        tst.b   af_wpn_level
        beq.s   .w1_ok
        lea     fs2_brf_w2,a2
.w1_ok: lea     chunky_buf+204*640+344,a3
        jsr     fs2_draw_mini_text
        lea     fs2_brf_wsel,a2
        lea     chunky_buf+224*640+344,a3
        jsr     fs2_draw_mini_text
        lea     fs2_ttl_4,a2
        lea     chunky_buf+264*640+344,a3
        jsr     fs2_draw_mini_text
        lea     fs2_ttl_5,a2
        lea     chunky_buf+432*640+168,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_640x480_to_aga
        move.b  #1,swap_ready
        btst    #6,CIAAPRA
        beq.s   .tl_go
        cmp.b   #$40,kbd_held_raw
        beq.s   .tl_go
        cmp.b   #$44,kbd_held_raw
        bne.w   .tl_lp
.tl_go: move.b  #$ff,kbd_held_raw
.rel_m: btst    #6,CIAAPRA
        beq.s   .rel_m
        movem.l (sp)+,d0-d7/a0-a5
        rts

fs2_brf_rot:    dc.w 0
fs2_ttl_1:      dc.b "AETHER FALCON VANGUARD  ODPRAWA TAKTYCZNA",0
fs2_brf_h1:     dc.b "ANALIZA CELU 3D  SF MARA SHIVAN",0
fs2_brf_h2:     dc.b "PARAMETRY SEKTORA I UZBROJENIE",0
fs2_ttl_2:      dc.b "SEKTOR SOLIS  OBRONA VANGUARD",0
fs2_brf_obj1:   dc.b "CEL 1  ZNISZCZ ESKADRE SF MARA",0
fs2_brf_obj2:   dc.b "CEL 2  ELIMINUJ KRAZOWNIK SD LUCIFER",0
fs2_ttl_3:      dc.b "DZIALKA  SUBACH HL SIEDEM STANDARD",0
fs2_brf_w2:     dc.b "DZIALKA  PROMETHEUS S CIEZKIE",0
fs2_brf_wsel:   dc.b "KLAWISZ JEDEN LUB DWA ZMIANA DZIALEK",0
fs2_ttl_4:      dc.b "RAKIETY  GLOWICE MX PIECDZIESIAT R",0
fs2_ttl_5:      dc.b "NACISNIJ OGIEN LUB SPACJE ABY ROZPOCZAC MISJE",0
        even

fs2_check_victory:
        cmp.w   #2,fs2_stage
        bne.w   .cv_dn
        movem.l d0-d7/a0-a3,-(sp)
        jsr     fs2_play_voice_kill
        jsr     vec_play_victory

.vc_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        lea     chunky_buf,a0
        move.l  #76799,d0
        moveq   #0,d1
.cl_v:  move.l  d1,(a0)+
        dbf     d0,.cl_v

        jsr     fs2_render_space_skybox

        ; Ramka podsumowania misji VANGUARD (X=24..296, Y=48..196)
        lea     chunky_buf+110*640+120,a0
        move.w  #399,d0
.vh_lp: move.b  #158,(a0,d0.w)
        move.b  #158,148*640(a0,d0.w)
        move.b  #148,28*640(a0,d0.w)
        dbf     d0,.vh_lp
        move.w  #240,d1
.vv_lp: move.b  #158,(a0)
        move.b  #158,399(a0)
        adda.w  #640,a0
        dbf     d1,.vv_lp

        lea     fs2_vic_1,a2
        lea     chunky_buf+128*640+210,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_2,a2
        lea     chunky_buf+176*640+150,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_3,a2
        lea     chunky_buf+204*640+150,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_4,a2
        lea     chunky_buf+232*640+150,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_kills,d0
        lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        lea     chunky_buf+232*640+340,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_5,a2
        lea     chunky_buf+308*640+190,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_640x480_to_aga
    move.b  #1,swap_ready

        btst    #6,CIAAPRA
        beq.s   .vc_rst
        cmp.b   #$40,kbd_held_raw
        beq.s   .vc_rst
        cmp.b   #$45,kbd_held_raw
        beq.s   .vc_rst
        bra.w   .vc_lp

.vc_rst:jsr     af_save_progress_disk
        clr.w   fs2_kills
        clr.w   fs2_stage
        addq.b  #1,af_sys_idx
        cmp.b   #3,af_sys_idx
        blt.s   .vc_s_ok
        clr.b   af_sys_idx
.vc_s_ok:
        move.w  #90,d1
        move.b  af_sys_idx,d0
        cmp.b   #1,d0
        bne.s   .vc_hp2
        move.w  #140,d1
        bra.s   .vc_set
.vc_hp2:cmp.b   #2,d0
        bne.s   .vc_set
        move.w  #180,d1
.vc_set:lea     fs2_ships,a0
        move.w  d1,24(a0)
        move.w  #600,1*32+24(a0)
        move.w  d1,2*32+24(a0)
        clr.w   4*32+24(a0)
        move.w  #150,af_max_shield
    move.w  #150,player_shield
        move.w  #1,fs2_msg_id
        move.w  #180,fs2_msg_timer
        move.b  #$ff,kbd_held_raw
.rel_v: btst    #6,CIAAPRA
        beq.s   .rel_v
        jsr     fs2_stage_cmd_briefing
        jsr     fs2_stage_mis_briefing
        movem.l (sp)+,d0-d7/a0-a3
.cv_dn: rts

fs2_vic_1:      dc.b "MISJA VANGUARD ZAKONCZONA SUKCESEM",0
fs2_vic_2:      dc.b "UKLAD SEKTORA SOLIS ZABEZPIECZONY",0
fs2_vic_3:      dc.b "FLOTA KAELENA VANE ROZBITA",0
fs2_vic_4:      dc.b "POTWIERDZONE ZESTRZELENIA",0
fs2_vic_5:      dc.b "WCISNIJ OGIEN LUB SPACJE ABY GRAC",0
        even


; ============================================================================
; EKRAN PORAZKI / KATAPULTOWANIA VANGUARD (GDY TARCZE GRACZA SPADNA DO ZERA)
; ============================================================================
fs2_check_defeat:
        tst.w   player_shield
        bgt.w   .cd_dn
        movem.l d0-d7/a0-a3,-(sp)
        jsr     fs2_play_boom_sfx

.df_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        lea     chunky_buf,a0
        move.l  #76799,d0
        moveq   #0,d1
.cl_d:  move.l  d1,(a0)+
        dbf     d0,.cl_d

        jsr     fs2_render_space_skybox

        ; Czerwono-pomaranczowa ramka alarmowa (X=24..296, Y=48..196)
        lea     chunky_buf+110*640+120,a0
        move.w  #399,d0
.dh_lp: move.b  #190,(a0,d0.w)
        move.b  #190,148*640(a0,d0.w)
        move.b  #186,28*640(a0,d0.w)
        dbf     d0,.dh_lp
        move.w  #240,d1
.dv_lp: move.b  #190,(a0)
        move.b  #190,271(a0)
        adda.w  #640,a0
        dbf     d1,.dv_lp

        lea     fs2_def_1,a2
        lea     chunky_buf+128*640+210,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_2,a2
        lea     chunky_buf+176*640+150,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_3,a2
        lea     chunky_buf+204*640+150,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_4,a2
        lea     chunky_buf+168*640+56,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_640x480_to_aga
    move.b  #1,swap_ready

        btst    #6,CIAAPRA
        beq.s   .df_rst
        cmp.b   #$40,kbd_held_raw
        beq.s   .df_rst
        cmp.b   #$45,kbd_held_raw
        beq.s   .df_rst
        bra.w   .df_lp

.df_rst:clr.w   fs2_kills
        clr.w   fs2_stage
        move.w  af_max_shield,player_shield
        move.w  #1,fs2_msg_id
        move.w  #180,fs2_msg_timer
        lea     fs2_ships,a0
        move.w  #90,24(a0)
        move.w  #600,1*32+24(a0)
        move.w  #90,2*32+24(a0)
        clr.w   4*32+24(a0)
        move.b  #$ff,kbd_held_raw
.rel_d: btst    #6,CIAAPRA
        beq.s   .rel_d
        movem.l (sp)+,d0-d7/a0-a3
.cd_dn: rts

fs2_def_1:      dc.b "KADLUB PRZEBITY  KATAPULTOWANIE",0
fs2_def_2:      dc.b "MYSLIWIEC VANGUARD ZNISZCZONY",0
fs2_def_3:      dc.b "SEKTOR SOLIS UTRACONY",0
fs2_def_4:      dc.b "WCISNIJ OGIEN LUB SPACJE ABY PONOWIC",0
        even
    include "af_save_load.i"
    include "fs2_prologue.i"
    include "fs2_story_data.i"

shutdown:
    jsr     sys_restore
exit_program:
    movem.l (sp)+,d0-a6
    moveq   #0,d0
    rts

fs2_update_camera_matrix:
    movem.l d0-d7/a0-a1,-(sp)
    move.b  #1,cam_3d_active
    lea     sin_tab_1024,a0

    move.w  cam_yaw_10,d0
    and.w   #$3ff,d0
    move.w  (a0,d0.w*2),d3          ; sy = sin(yaw)
    add.w   #256,d0
    and.w   #$3ff,d0
    move.w  (a0,d0.w*2),d4          ; cy = cos(yaw)

    move.w  cam_pitch_10,d1
    and.w   #$3ff,d1
    move.w  (a0,d1.w*2),d5          ; sx = sin(pitch)
    add.w   #256,d1
    and.w   #$3ff,d1
    move.w  (a0,d1.w*2),d6          ; cx = cos(pitch)

    move.w  ship_bank,d2
    and.w   #$3ff,d2
    move.w  (a0,d2.w*2),d7          ; sz = sin(roll)
    add.w   #256,d2
    and.w   #$3ff,d2
    move.w  (a0,d2.w*2),d2          ; cz = cos(roll)

    lea     cam_m00,a1
    ; m00 = cy*cz + sy*sx*sz
    move.w  d4,d0
    muls.w  d2,d0
    asr.l   #8,d0
    move.w  d3,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d7,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,(a1)

    ; m10 = -cy*sz + sy*sx*cz
    move.w  d4,d0
    neg.w   d0
    muls.w  d7,d0
    asr.l   #8,d0
    move.w  d3,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d2,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,6(a1)

    ; m20 = sy*cx
    move.w  d3,d0
    muls.w  d6,d0
    asr.l   #8,d0
    move.w  d0,12(a1)

    ; m01 = cx*sz
    move.w  d6,d0
    muls.w  d7,d0
    asr.l   #8,d0
    move.w  d0,2(a1)

    ; m11 = cx*cz
    move.w  d6,d0
    muls.w  d2,d0
    asr.l   #8,d0
    move.w  d0,8(a1)

    ; m21 = -sx
    move.w  d5,d0
    neg.w   d0
    move.w  d0,14(a1)

    ; m02 = -sy*cz + cy*sx*sz
    move.w  d3,d0
    neg.w   d0
    muls.w  d2,d0
    asr.l   #8,d0
    move.w  d4,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d7,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,4(a1)

    ; m12 = sy*sz + cy*sx*cz
    move.w  d3,d0
    muls.w  d7,d0
    asr.l   #8,d0
    move.w  d4,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d2,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,10(a1)

    ; m22 = cy*cx
    move.w  d4,d0
    muls.w  d6,d0
    asr.l   #8,d0
    move.w  d0,16(a1)

    movem.l (sp)+,d0-d7/a0-a1
    rts

    include "gfx_engine.i"
    include "fs2_ptplayer.i"
    include "c2p_chunky.i"
    include "aura3d_v2.i"
    include "fs2_input.i"
    include "thea1200_hw.i"
    include "fs2_defs.i"
    include "fs2_tables.i"
    include "fs2_flight.i"
    include "fs2_world.i"
    include "fs2_hud.i"

    even
    section fastram_data,data
    even
cam_ox:         dc.w 0
cam_oy:         dc.w 0
cam_oz:         dc.w -150
cam_sin:        dc.w 0
cam_cos:        dc.w 256
disp_bpl1:      dc.l 0
disp_bpl2:      dc.l 0
disp_bpl3:      dc.l 0
disp_bpl4:      dc.l 0
disp_bpl5:      dc.l 0
disp_bpl6:      dc.l 0
disp_bpl7:      dc.l 0
disp_bpl8:      dc.l 0
draw_bpl1:      dc.l 0
draw_bpl2:      dc.l 0
draw_bpl3:      dc.l 0
draw_bpl4:      dc.l 0
draw_bpl5:      dc.l 0
draw_bpl6:      dc.l 0
draw_bpl7:      dc.l 0
draw_bpl8:      dc.l 0
cop_bpl1_ptr:   dc.l 0
cop_bpl2_ptr:   dc.l 0
cop_bpl3_ptr:   dc.l 0
cop_bpl4_ptr:   dc.l 0
cop_bpl5_ptr:   dc.l 0
cop_bpl6_ptr:   dc.l 0
cop_bpl7_ptr:   dc.l 0
cop_bpl8_ptr:   dc.l 0
copper_ptr:     dc.l 0
    section code,code
    even

    section rom_p,data_p
    even
uv_tex_bank:    incbin "../assets/textures.bin"
    ; Tablica cieniowania UV 3D (256 kolorow x 16 poziomow jasnosci = 4096 B).
    ; Uklad bajtow: [indeks_koloru * 16 + poziom_jasnosci (0..15)].
    ; Wymaga wyrownania cnop 0,256 i pelnej zgodnosci bankow z aga_pal256!
    cnop 0,256
shade_lut_v2:   incbin "shade_lut_v2.bin"

    even
    section fastram_data,data
    even
    section fastram_data,data
    even
    section code,code
    even

    section fastram_data,data
    even
aga_pal256:     incbin "../assets/pal256.bin"
    even
    include "fs2_models.i"
    include "fs2_sintab10.i"
    include "fs2_audio.i"
    include "fs2_texgen.i"
    include "af_vec_briefing.i"
    include "vector_engine_unified.i"

    section sintab_p,data_p
    even
sin_tab:
    dc.w 0,6,13,19,25,31,38,44,50,56,62,68,74,80,86,92
    dc.w 98,104,109,115,121,126,132,137,142,147,152,157,162,167,172,177
    dc.w 181,185,190,194,198,202,206,209,213,216,220,223,226,229,231,234
    dc.w 237,239,241,243,245,247,248,250,251,252,253,254,255,255,256,256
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


    section chip_mod,data_c
    even
mod_data:       incbin "../assets/mod_intro.mod"

    section fastram_bss,bss_p
    even
chunky_buf:     ds.b 640*480
edge_buf:       ds.b 256*8
scroll_font:    ds.b 1024
ptrail_pool:    ds.b 1024
