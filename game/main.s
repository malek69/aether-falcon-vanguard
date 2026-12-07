BPL_SIZE equ 40*256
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
    jsr     hud_fps_init
    jsr     thea1200_init_hw
    jsr     af_load_progress_disk
    jsr     fs2_audio_init
    jsr     pt_init
    jsr     fs2_build_ship_textures

    lea     aga_pal256,a0
    jsr     load_aga_256_palette

    move.w  #160,mouse_x
    move.w  #116,mouse_y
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
    jsr     fs2_run_full_prologue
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
    move.w  #160,mouse_x
    move.w  #116,mouse_y
    clr.w   mouse_dx
    clr.w   mouse_dy
    move.b  #$ff,kbd_held_raw
    clr.l   cam_x
    clr.l   cam_y
    clr.l   cam_z
    clr.b   cine_active
    jsr     fs2_play_voice_engage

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

    jsr     c2p_160x128_to_aga
    jsr     hud_fps_tick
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
        movem.l d0-d7/a0-a3,-(sp)
.tl_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        ; Wyczysc ekran na gleboka czern kosmosu
        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.cl_t:  move.l  d1,(a0)+
        dbf     d0,.cl_t

        ; Rysuj gwiazdy w tle
        jsr     fs2_render_space_skybox

        ; Ramka odprawy VANGUARD (X=24..296, Y=48..196)
        lea     chunky_buf+48*320+24,a0
        move.w  #271,d0
.bx_h:  move.b  #158,(a0,d0.w)
        move.b  #158,148*320(a0,d0.w)
        move.b  #148,28*320(a0,d0.w)
        dbf     d0,.bx_h
        move.w  #148,d1
.bx_v:  move.b  #158,(a0)
        move.b  #158,271(a0)
        adda.w  #320,a0
        dbf     d1,.bx_v

        ; Teksty ekranu tytulowego (czcionka 5x5)
        lea     fs2_ttl_1,a2
        lea     chunky_buf+58*320+74,a3
        jsr     fs2_draw_mini_text

        lea     fs2_ttl_2,a2
        lea     chunky_buf+88*320+40,a3
        jsr     fs2_draw_mini_text

        lea     fs2_ttl_3,a2
        lea     chunky_buf+104*320+40,a3
        jsr     fs2_draw_mini_text

        lea     fs2_ttl_4,a2
        lea     chunky_buf+120*320+40,a3
        jsr     fs2_draw_mini_text

        lea     fs2_ttl_5,a2
        lea     chunky_buf+168*320+66,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        ; Start misji po kliknieciu LPM lub nacisnieciu Spacji ($40) / Enter ($44)
        btst    #6,CIAAPRA
        beq.s   .tl_go
        cmp.b   #$40,kbd_held_raw
        beq.s   .tl_go
        cmp.b   #$44,kbd_held_raw
        bne.w   .tl_lp

.tl_go: move.b  #$ff,kbd_held_raw
        ; Poczekaj az gracz pusci LPM, zeby nie wystrzelil w 1. klatce misji
.rel_m: btst    #6,CIAAPRA
        beq.s   .rel_m
        movem.l (sp)+,d0-d7/a0-a3
        rts

fs2_ttl_1:      dc.b "FREESPACE DWA EDYCJA AGA",0
fs2_ttl_2:      dc.b "SEKTOR SOLIS  OBRONA VANGUARD",0
fs2_ttl_3:      dc.b "UZBROJENIE  DZIALKA SUBACH HL",0
fs2_ttl_4:      dc.b "RAKIETY  GLOWICE MX PIECDZIESIAT",0
fs2_ttl_5:      dc.b "WCISNIJ OGIEN LUB SPACJE ABY START",0
        even


; ============================================================================
; EKRAN ZWYCIESTWA / PODSUMOWANIA MISJI VANGUARD (PO ZNISZCZENIU ESKADRY VANE)
; ============================================================================
fs2_check_victory:
        cmp.w   #2,fs2_stage
        bne.w   .cv_dn
        movem.l d0-d7/a0-a4,-(sp)
        jsr     fs2_play_voice_kill

        ; AKT I OUTRA HI-RES: UPADEK FLOTY KAELENA VANE
        lea     af_vec_path_victory(pc),a1
        lea     af_out_a1_tbl(pc),a2
        move.w  #150,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        move.l  #7,d2
        jsr     af_run_vec_tunnel_phase

        ; AKT II OUTRA HI-RES: OTWARCIE SZLAKU 6/6 SEKTOROW
        lea     af_vec_path_gate(pc),a1
        lea     af_out_a2_tbl(pc),a2
        move.w  #150,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        move.l  #8,d2
        jsr     af_run_vec_tunnel_phase

        ; AKT III OUTRA HI-RES: POWROT ESKADRY VANGUARD NA TCS AETHER
        lea     af_vec_path_vespera(pc),a1
        lea     af_out_a3_tbl(pc),a2
        move.w  #200,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        move.l  #9,d2
        jsr     af_run_vec_tunnel_phase
        jsr     af_restore_aga_aura_display

        jsr     af_save_progress_disk
        clr.w   fs2_kills
        clr.w   fs2_stage
        clr.w   af_liberated_cnt
        lea     af_sector_ctrl,a0
        move.b  #35,(a0)+
        move.b  #20,(a0)+
        move.b  #5,(a0)+
        move.b  #15,(a0)+
        move.b  #25,(a0)+
        move.b  #30,(a0)+
        addq.b  #1,af_sys_idx
        cmp.b   #6,af_sys_idx
        blt.s   .vc_s_ok
        clr.b   af_sys_idx
.vc_s_ok:
        move.w  #120,d1
        lea     fs2_ships,a0
        move.w  d1,24(a0)
        move.w  #600,1*32+24(a0)
        move.w  d1,2*32+24(a0)
        clr.w   4*32+24(a0)
        move.w  #150,af_max_shield
        move.w  #150,player_shield
        move.w  #1,fs2_msg_id
        move.w  #180,fs2_msg_timer
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_wait_release
        jsr     fs2_stage_mis_briefing
        movem.l (sp)+,d0-d7/a0-a4
.cv_dn: rts

af_out_a1_tbl: dc.l af_out_a1_0,af_out_a1_1,af_out_a1_2,af_out_a1_3
af_out_a2_tbl: dc.l af_out_a2_0,af_out_a2_1,af_out_a2_2,af_out_a2_3
af_out_a3_tbl: dc.l af_out_a3_0,af_out_a3_1,af_out_a3_2,af_out_a3_3

        ifd LANG_PL
af_out_a1_0: dc.b "KAMPANIA VANGUARD // ZWYCIESTWO 6/6",0
af_out_a1_1: dc.b "AKT I: ARMADA KAELENA VANE ROZBITA",0
af_out_a1_2: dc.b "OKRET FLAGOWY SD LUCIFER ZNISZCZONY",0
af_out_a1_3: dc.b "",0
af_out_a2_0: dc.b "SZLAK NADPRZESTRZENNY OTWARTY",0
af_out_a2_1: dc.b "AKT II: SZESC SEKTOROW WYZWOLONYCH",0
af_out_a2_2: dc.b "POKOJ PRZYWROCONY W SEKTORZE SOLIS",0
af_out_a2_3: dc.b "",0
af_out_a3_0: dc.b "LOTNISKOWIEC TCS AETHER",0
af_out_a3_1: dc.b "AKT III: POWROT ESKADRY VANGUARD",0
af_out_a3_2: dc.b "DZIEKUJEMY ZA GRE // MISJA WYKONANA",0
af_out_a3_3: dc.b "",0
        else
af_out_a1_0: dc.b "VANGUARD CAMPAIGN // VICTORY 6/6",0
af_out_a1_1: dc.b "ACT I: KAELEN VANE ARMADA DEFEATED",0
af_out_a1_2: dc.b "FLAGSHIP SD LUCIFER DESTROYED",0
af_out_a1_3: dc.b "",0
af_out_a2_0: dc.b "SUBSPACE CORRIDORS SECURED",0
af_out_a2_1: dc.b "ACT II: ALL SIX SECTORS LIBERATED",0
af_out_a2_2: dc.b "PEACE RESTORED TO SOLIS SECTOR",0
af_out_a2_3: dc.b "",0
af_out_a3_0: dc.b "CARRIER TCS AETHER",0
af_out_a3_1: dc.b "ACT III: VANGUARD RETURNS TO AETHER",0
af_out_a3_2: dc.b "THANK YOU FOR PLAYING // MISSION DONE",0
af_out_a3_3: dc.b "",0
        endif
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
        move.w  #20479,d0
        moveq   #0,d1
.cl_d:  move.l  d1,(a0)+
        dbf     d0,.cl_d

        jsr     fs2_render_space_skybox

        ; Czerwono-pomaranczowa ramka alarmowa (X=24..296, Y=48..196)
        lea     chunky_buf+48*320+24,a0
        move.w  #271,d0
.dh_lp: move.b  #190,(a0,d0.w)
        move.b  #190,148*320(a0,d0.w)
        move.b  #186,28*320(a0,d0.w)
        dbf     d0,.dh_lp
        move.w  #148,d1
.dv_lp: move.b  #190,(a0)
        move.b  #190,271(a0)
        adda.w  #320,a0
        dbf     d1,.dv_lp

        lea     fs2_def_1,a2
        lea     chunky_buf+58*320+68,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_2,a2
        lea     chunky_buf+88*320+40,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_3,a2
        lea     chunky_buf+106*320+40,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_4,a2
        lea     chunky_buf+168*320+56,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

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
    include "af_cutscene_player.i"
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
    include "vec3d_engine.i"
    include "scene_player.i"
    include "fs2_ptplayer.i"
    include "demo_gfx.i"
    include "engine3d_core.i"
    include "c2p_chunky.i"
    include "aura3d_v2.i"
    include "particle_trail.i"
    include "copper_sky.i"
    include "fs2_input.i"
    include "thea1200_hw.i"
    include "hud_fps.i"
    include "fs2_defs.i"
    include "fs2_tables.i"
    include "fs2_flight.i"
    include "fs2_world.i"
    include "fs2_hud.i"

    even
    section fastram_data,data
    even
disp_bpl1:      dc.l 0
draw_bpl1:      dc.l 0
disp_bpl2:      dc.l 0
draw_bpl2:      dc.l 0
disp_bpl3:      dc.l 0
draw_bpl3:      dc.l 0
disp_bpl4:      dc.l 0
draw_bpl4:      dc.l 0
disp_bpl5:      dc.l 0
draw_bpl5:      dc.l 0
disp_bpl6:      dc.l 0
draw_bpl6:      dc.l 0
disp_bpl7:      dc.l 0
draw_bpl7:      dc.l 0
disp_bpl8:      dc.l 0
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
    even
    section fastram_data,data
    even
    section fastram_data,data
    even
rot_m00:    dc.w 256,0,0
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
    ifd FULL_RES
chunky_buf:     ds.b 320*256
    else
chunky_buf:     ds.b 320*128
    endif
edge_buf:       ds.b 256*8
scroll_font:    ds.b 1024
ptrail_pool:    ds.b 1024
