        section code,code
; ============================================================================
; PELNY PROLOG FABULARNY FREESPACE 2 AGA (TURBO 3-AKTOWE INTRO 3D 50 FPS)
; ============================================================================
fs2_run_full_prologue:
        movem.l d0-d7/a0-a4,-(sp)

.pr_intro:
        bsr.w   fs2_stage_intro_video

.pr_hall:
        bsr.w   fs2_stage_main_hall
        cmp.w   #2,d0
        beq.w   .pr_intro

        jsr     af_run_vector_briefing_ipc

        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        movem.l (sp)+,d0-d7/a0-a4
        rts

fs2_stage_intro_video:
        move.w  #360,fs2_pr_timer
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        clr.w   user_zoom

.iv_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick

        ; Stabilne tlo gwiazd z lekkim ruchem kamery (brak czarnego ekranu!)
        move.w  vbl_tick+2,d0
        and.w   #1,d0
        bne.s   *+8
        addq.w  #1,cam_yaw
        move.w  #12,cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        jsr     fs2_update_camera_matrix
        jsr     fs2_render_space_skybox

        ; Wyczysc caly bufor glebi Z (zbuf_3d, 320x256 -> 40960 longow)
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.cl_zb: move.l  d1,(a0)+
        dbf     d0,.cl_zb

        move.w  #360,d2
        sub.w   fs2_pr_timer,d2         ; d2 = 0..360

        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        ble.w   .act2_or_3

        ; ====================================================================
        ; AKT 1 (d2=0..120): POJEDYNEK GTC FENRIS VS SD LUCIFER + LECACE SALWY
        ; ====================================================================
        lea     sin_tab_1024,a0
        move.w  d2,d0
        lsr.w   #1,d0
        add.w   #185,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1
        lea     rot_m00,a2
        move.w  d1,(a2)
        clr.w   2(a2)
        move.w  d3,4(a2)
        clr.w   6(a2)
        move.w  #256,8(a2)
        clr.w   10(a2)
        neg.w   d3
        move.w  d3,12(a2)
        clr.w   14(a2)
        move.w  d1,16(a2)

        ; Brama Skokowa 3D po prawej na bliskiej orbicie (Z: 2100 -> 1500)
        move.w  d2,d6
        muls.w  #5,d6
        neg.w   d6
        add.w   #2100,d6

        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #440,d4
        move.w  #-150,d5
        jsr     transform_and_project_verts

        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Stacja Orbitalna Coriolis 3D po lewej na bliskiej orbicie (Z: 1900 -> 1400)
        move.w  d2,d6
        muls.w  #4,d6
        neg.w   d6
        add.w   #1900,d6

        lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-420,d4
        move.w  #-140,d5
        jsr     transform_and_project_verts

        lea     af_coriolis_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        bra.w   .sub_box

        ; Lecace impulsy laserowe i plazmowe (cykl 24-klatkowy -> wyrazny ruch pociskow!)
        moveq   #0,d0
        move.w  d2,d0
        divu.w  #24,d0
        swap    d0                      ; d0 = 0..23
        cmp.w   #1,d0
        bne.s   .a1_mv
        jsr     fs2_play_laser_sfx
.a1_mv: cmp.w   #12,d0
        bge.s   .a1_red

        ; Cyjanowy impuls laserowy GTVA lecacy z lewej (X=102) w prawo (X=198)
        lea     chunky_buf+84*320+102,a0
        move.w  d0,d3
        muls.w  #8,d3
        adda.w  d3,a0
        moveq   #18,d1
.b1_lp: move.b  #159,(a0)
        move.b  #255,1(a0)
        move.b  #159,320(a0)
        move.b  #255,2560(a0)
        addq.l  #1,a0
        dbf     d1,.b1_lp
        bra.w   .sub_box

.a1_red:
        ; Czerwony pocisk Shivan lecacy z prawej (X=204) w lewo (X=108)
        sub.w   #12,d0                  ; d0 = 0..11
        lea     chunky_buf+76*320+192,a0
        move.w  d0,d3
        muls.w  #8,d3
        suba.w  d3,a0
        moveq   #16,d1
.sh_bl: move.b  #158,(a0)
        move.b  #255,1(a0)
        move.b  #190,320(a0)
        addq.l  #1,a0
        dbf     d1,.sh_bl
        bra.w   .sub_box

.act2_or_3:
        cmp.w   #120,d0
        ble.w   .act3_scene

        ; ====================================================================
        ; AKT 2 (d2=120..240): JEDEN WYRAZNY MYSLIWIEC GTF HERCULES Z BECZKA 3D
        ; ====================================================================
        sub.w   #120,d2                 ; d2 = 0..120
        lea     sin_tab_1024,a0
        move.w  d2,d0
        muls.w  #5,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3          ; sin(roll)
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1          ; cos(roll)

        ; Macierz z obrotem beczki (roll) + lekkim pochyleniem w strone kamery
        lea     rot_m00,a2
        move.w  d1,(a2)                 ; m00 = cos(roll)
        move.w  d3,2(a2)                ; m01 = sin(roll)
        move.w  #50,4(a2)
        neg.w   d3
        move.w  d3,6(a2)                ; m10 = -sin(roll)
        move.w  d1,8(a2)                ; m11 = cos(roll)
        clr.w   10(a2)
        move.w  #-50,12(a2)
        clr.w   14(a2)
        move.w  #250,16(a2)

        ; Plynny przelot pojedynczego mysliwca od lewej-gory do prawej-przodu (zero plam!)
        move.w  d2,d4
        muls.w  #10,d4
        sub.w   #600,d4                 ; X: -600 -> +600

        move.w  d2,d6
        muls.w  #10,d6
        neg.w   d6
        add.w   #2150,d6                ; Z: 2150 -> 950 (bliski przelot!)

        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-140,d5
        jsr     transform_and_project_verts

        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Skrzydlowy SF Mara w szyku obok lidera
        sub.w   #240,d4
        add.w   #260,d6
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-85,d5
        jsr     transform_and_project_verts

        lea     fs2_mara_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; W tle Aktu 2: Stacja Orbitalna Coriolis 3D po lewej oraz Brama Skokowa 3D po prawej!
        lea     af_coriolis_verts,a0
        move.w  #af_coriolis_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-720,d4
        move.w  #-260,d5
        move.w  #2600,d6
        jsr     transform_and_project_verts

        lea     af_coriolis_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        lea     af_jumpgate_verts,a0
        move.w  #af_jumpgate_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #740,d4
        move.w  #-220,d5
        move.w  #2800,d6
        jsr     transform_and_project_verts

        lea     af_jumpgate_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        bra.w   .sub_box

.act3_scene:
        ; ====================================================================
        ; AKT 3 (d2=240..360): MAJESTATYCZNY KRAZOWNIK GTC FENRIS + LOGO GRY
        ; ====================================================================
        sub.w   #240,d2                 ; d2 = 0..120
        lea     sin_tab_1024,a0
        move.w  d2,d0
        add.w   #80,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1
        lea     rot_m00,a2
        move.w  d1,(a2)
        clr.w   2(a2)
        move.w  d3,4(a2)
        clr.w   6(a2)
        move.w  #256,8(a2)
        clr.w   10(a2)
        neg.w   d3
        move.w  d3,12(a2)
        clr.w   14(a2)
        move.w  d1,16(a2)

        ; Jeden czysty krazownik GTC Fenris na srodku ekranu (Z: 3400 -> 2600)
        move.w  d2,d6
        muls.w  #6,d6
        neg.w   d6
        add.w   #3400,d6

        lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-220,d5
        jsr     transform_and_project_verts

        lea     fs2_capital_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        lea     fs2_in_logo,a2
        lea     chunky_buf+14*320+94,a3
        jsr     fs2_draw_mini_text

.sub_box:
        lea     chunky_buf+156*320+16,a0
        moveq   #62,d1
.iv_bg: move.w  #287,d0
.iv_bx: clr.b   (a0,d0.w)
        dbf     d0,.iv_bx
        adda.w  #320,a0
        dbf     d1,.iv_bg

        lea     chunky_buf+156*320+16,a0
        move.w  #287,d0
.iv_bh: move.b  #158,(a0,d0.w)
        move.b  #158,62*320(a0,d0.w)
        dbf     d0,.iv_bh
        moveq   #62,d1
.iv_bv: move.b  #158,(a0)
        move.b  #158,287(a0)
        adda.w  #320,a0
        dbf     d1,.iv_bv

        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        bgt.s   .txt_a1
        cmp.w   #120,d0
        bgt.s   .txt_a2

        lea     fs2_in_a3_0,a2
        lea     chunky_buf+165*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a3_1,a2
        lea     chunky_buf+179*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a3_2,a2
        lea     chunky_buf+193*320+24,a3
        jsr     fs2_draw_mini_text
        bra.s   .txt_dn

.txt_a2:lea     fs2_in_a2_0,a2
        lea     chunky_buf+165*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a2_1,a2
        lea     chunky_buf+179*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a2_2,a2
        lea     chunky_buf+193*320+24,a3
        jsr     fs2_draw_mini_text
        bra.s   .txt_dn

.txt_a1:lea     fs2_in_a1_0,a2
        lea     chunky_buf+165*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a1_1,a2
        lea     chunky_buf+179*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a1_2,a2
        lea     chunky_buf+193*320+24,a3
        jsr     fs2_draw_mini_text

.txt_dn:lea     fs2_pr_skip,a2
        lea     chunky_buf+226*320+66,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .iv_end
        cmp.b   #$40,kbd_held_raw
        beq.s   .iv_end

        subq.w  #1,fs2_pr_timer
        bgt.w   .iv_lp

.iv_end:bsr.w   fs2_wait_release
        rts

fs2_stage_main_hall:
.mh_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals

        addq.w  #1,cam_yaw
        move.w  #10,cam_pitch
        jsr     fs2_update_camera_matrix
        jsr     fs2_render_space_skybox
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.hl_cz: move.l  d1,(a0)+
        dbf     d0,.hl_cz
        move.w  cam_yaw,d0
        move.w  #20,d1
        moveq   #6,d2
        lea     rot_m00,a1
        jsr     build_rot_matrix_3d
        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-210,d5
        move.w  #1750,d6
        jsr     transform_and_project_verts
        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Czarny panel HUD wewnatrz ramki (zero przebijajacych gwiazd pod tekstem!)
        lea     chunky_buf+138*320+16,a0
        moveq   #96,d1
.hl_bg: move.w  #295,d0
.hl_bx: clr.b   (a0,d0.w)
        dbf     d0,.hl_bx
        adda.w  #320,a0
        dbf     d1,.hl_bg

        lea     chunky_buf+138*320+16,a0
        move.w  #279,d0
.mh_bh: move.b  #158,(a0,d0.w)
        move.b  #158,96*320(a0,d0.w)
        move.b  #148,14*320(a0,d0.w)
        dbf     d0,.mh_bh
        move.w  #96,d1
.mh_bv: move.b  #158,(a0)
        move.b  #158,295(a0)
        adda.w  #320,a0
        dbf     d1,.mh_bv

        lea     fs2_mh_t1,a2
        lea     chunky_buf+143*320+56,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t2,a2
        lea     chunky_buf+156*320+28,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t3,a2
        lea     chunky_buf+167*320+28,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_sys0,a2
        move.b  af_sys_idx,d0
        cmp.b   #1,d0
        bne.s   .mh_s2
        lea     fs2_mh_sys1,a2
        bra.s   .mh_sd
.mh_s2: cmp.b   #2,d0
        bne.s   .mh_sd
        lea     fs2_mh_sys2,a2
.mh_sd: lea     chunky_buf+178*320+28,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t4,a2
        lea     chunky_buf+189*320+28,a3
        jsr     fs2_draw_mini_text

        lea     af_mh_cls0,a2
        move.b  player_role,d0
        cmp.b   #1,d0
        bne.s   .mh_c2
        lea     af_mh_cls1,a2
        bra.s   .mh_cd
.mh_c2: cmp.b   #2,d0
        bne.s   .mh_c3
        lea     af_mh_cls2,a2
        bra.s   .mh_cd
.mh_c3: cmp.b   #3,d0
        bne.s   .mh_cd
        lea     af_mh_cls3,a2
.mh_cd: lea     chunky_buf+200*320+28,a3
        jsr     fs2_draw_mini_text

        lea     af_mh_sav0,a2
        move.b  af_sav_status,d0
        cmp.b   #1,d0
        bne.s   .mh_sv2
        lea     af_mh_sav1,a2
        bra.s   .mh_svd
.mh_sv2:cmp.b   #2,d0
        bne.s   .mh_sv3
        lea     af_mh_sav2,a2
        bra.s   .mh_svd
.mh_sv3:cmp.b   #3,d0
        bne.s   .mh_svd
        lea     af_mh_sav3,a2
.mh_svd:lea     chunky_buf+211*320+28,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t5,a2
        lea     chunky_buf+225*320+48,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        cmp.b   #$02,kbd_held_raw
        bne.s   .mh_chk1
        bsr.w   fs2_wait_release
        moveq   #2,d0
        rts

.mh_chk1:
        cmp.b   #$03,kbd_held_raw
        bne.s   .mh_chk_go
        bsr.w   fs2_wait_release
        addq.b  #1,af_sys_idx
        cmp.b   #3,af_sys_idx
        blt.w   .mh_lp
        clr.b   af_sys_idx
        bra.w   .mh_lp

.mh_chk_go:
        cmp.b   #$04,kbd_held_raw
        bne.s   .mh_chk_seed
        bsr.w   fs2_wait_release
        addq.b  #1,player_role
        cmp.b   #4,player_role
        blt.w   .mh_lp
        clr.b   player_role
        bra.w   .mh_lp

.mh_chk_seed:
        cmp.b   #$05,kbd_held_raw
        bne.s   .mh_chk_fire
        bsr.w   fs2_wait_release
        move.w  vbl_tick+2,d0
        eor.w   #$5a3c,d0
        move.w  d0,af_world_seed
        addq.b  #1,af_sys_idx
        cmp.b   #6,af_sys_idx
        blt.w   .mh_lp
        clr.b   af_sys_idx
        bra.w   .mh_lp

.mh_chk_save:
        cmp.b   #$21,kbd_held_raw
        bne.s   .mh_chk_load
        bsr.w   fs2_wait_release
        jsr     af_save_progress_disk
        bra.w   .mh_lp

.mh_chk_load:
        cmp.b   #$28,kbd_held_raw
        bne.s   .mh_chk_fire
        bsr.w   fs2_wait_release
        jsr     af_load_progress_disk
        bra.w   .mh_lp

.mh_chk_fire:
        btst    #6,CIAAPRA
        beq.s   .mh_go
        cmp.b   #$40,kbd_held_raw
        beq.s   .mh_go
        cmp.b   #$44,kbd_held_raw
        bne.w   .mh_lp

.mh_go: bsr.w   fs2_wait_release
        moveq   #1,d0
        rts

fs2_stage_cmd_briefing:
.cb_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        move.l  af_bg_hall_ptr,a0
        bsr.w   af_blit_bg_screen

        lea     chunky_buf+138*320+12,a0
        move.w  #295,d0
.cb_bh: move.b  #158,(a0,d0.w)
        move.b  #158,106*320(a0,d0.w)
        move.b  #148,14*320(a0,d0.w)
        dbf     d0,.cb_bh
        move.w  #106,d1
.cb_bv: move.b  #158,(a0)
        move.b  #158,295(a0)
        adda.w  #320,a0
        dbf     d1,.cb_bv

        lea     fs2_cb_hdr,a2
        lea     chunky_buf+144*320+68,a3
        jsr     fs2_draw_mini_text

        lea     af_br_m1_0,a1
        move.b  af_sys_idx,d0
        cmp.b   #1,d0
        bne.s   .cb_s2
        lea     af_br_m2_0,a1
        bra.s   .cb_drw
.cb_s2: cmp.b   #2,d0
        bne.s   .cb_drw
        lea     af_br_m3_0,a1
.cb_drw:
        moveq   #0,d0                   ; Portret 0 = Kmd. Elena Vance
        lea     chunky_buf+164*320+20,a3
        bsr.w   af_draw_talking_head

        move.l  (a1),a2
        lea     chunky_buf+160*320+76,a3
        jsr     fs2_draw_mini_text

        move.l  4(a1),a2
        lea     chunky_buf+173*320+76,a3
        jsr     fs2_draw_mini_text

        move.l  8(a1),a2
        lea     chunky_buf+186*320+76,a3
        jsr     fs2_draw_mini_text

        move.l  12(a1),a2
        lea     chunky_buf+199*320+76,a3
        jsr     fs2_draw_mini_text

        move.l  16(a1),a2
        lea     chunky_buf+212*320+76,a3
        jsr     fs2_draw_mini_text

        lea     fs2_cb_nxt,a2
        lea     chunky_buf+232*320+44,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .cb_go
        cmp.b   #$40,kbd_held_raw
        beq.s   .cb_go
        cmp.b   #$44,kbd_held_raw
        bne.w   .cb_lp
.cb_go: bsr.w   fs2_wait_release
        rts

fs2_stage_mis_briefing:
        jsr     af_run_vector_briefing_ipc
        rts
.mb_legacy:
.mb_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals

        addq.w  #1,cam_yaw
        move.w  #10,cam_pitch
        jsr     fs2_update_camera_matrix
        jsr     fs2_render_space_skybox
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.mh_cz: move.l  d1,(a0)+
        dbf     d0,.mh_cz
        move.w  cam_yaw,d0
        move.w  #20,d1
        moveq   #6,d2
        lea     rot_m00,a1
        jsr     build_rot_matrix_3d
        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-210,d5
        move.w  #1750,d6
        jsr     transform_and_project_verts
        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Czarny panel HUD wewnatrz ramki odprawy (Y=138..244)
        lea     chunky_buf+138*320+12,a0
        moveq   #106,d1
.mb_bg: move.w  #295,d0
.mb_bx: clr.b   (a0,d0.w)
        dbf     d0,.mb_bx
        adda.w  #320,a0
        dbf     d1,.mb_bg

        ; Dolna ramka tekstu odprawy (Y=138..244)
        lea     chunky_buf+138*320+12,a0
        move.w  #295,d0
.mb_th: move.b  #158,(a0,d0.w)
        move.b  #158,106*320(a0,d0.w)
        move.b  #158,14*320(a0,d0.w)
        dbf     d0,.mb_th
        move.w  #106,d1
.mb_tv: move.b  #158,(a0)
        move.b  #158,295(a0)
        adda.w  #320,a0
        dbf     d1,.mb_tv

        lea     fs2_mb_hdr,a2
        lea     chunky_buf+144*320+56,a3
        jsr     fs2_draw_mini_text

        moveq   #1,d0                   ; Portret 1 = Skrzydlowy / Oficer Taktyczny
        lea     chunky_buf+164*320+20,a3
        bsr.w   af_draw_talking_head

        lea     fs2_mis_l0,a2
        lea     chunky_buf+160*320+76,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mis_l1,a2
        lea     chunky_buf+173*320+76,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mis_l2,a2
        lea     chunky_buf+186*320+76,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mis_l3,a2
        lea     chunky_buf+199*320+76,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_eqp,a2
        lea     chunky_buf+216*320+28,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_go,a2
        lea     chunky_buf+232*320+48,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .mb_go2
        cmp.b   #$40,kbd_held_raw
        beq.s   .mb_go2
        cmp.b   #$44,kbd_held_raw
        bne.w   .mb_lp
.mb_go2:bsr.w   fs2_wait_release
        rts

fs2_wait_release:
        move.b  #$ff,kbd_held_raw
.wr_lp: btst    #6,CIAAPRA
        beq.s   .wr_lp
        rts

fs2_pr_timer:   dc.w 0

        IFD LANG_PL
fs2_in_a1_0:    dc.b "ROK 2384  SEKTOR SOLIS ODCIETY",0
fs2_in_a1_1:    dc.b "TCS AETHER WIEZIE 40 000 LUDZI",0
fs2_in_a1_2:    dc.b "KORSARZE VANE ATAKUJA NASZ SZLAK",0

fs2_in_a2_0:    dc.b "ESKADRA VANGUARD RUSZA DO BOJU",0
fs2_in_a2_1:    dc.b "BY OBRONIC OSTATNIA BAZE LUDZI",0
fs2_in_a2_2:    dc.b "I PRZELAMAC BLOKADE BRAM SKOKU",0

fs2_in_a3_0:    dc.b "KOMANDOR ELENA VANCE WZYWA CIE",0
fs2_in_a3_1:    dc.b "DO KOKPITU MYSLIWCA VANGUARD MK2",0
fs2_in_a3_2:    dc.b "LOS SEKTORA SOLIS ZALEZY OD CIEBIE",0

fs2_in_logo:    dc.b "AETHER FALCON  VANGUARD",0
fs2_pr_skip:    dc.b "OGIEN LUB SPACJA POMIN INTRO",0
fs2_mh_t1:      dc.b "TCS AETHER  HALA ESKADRY VANGUARD",0
fs2_mh_t2:      dc.b "1  KAMPANIA SOLIS  ODPRAWA MISJI",0
fs2_mh_t3:      dc.b "2  POWTORZ INTRO FILMOWE",0
fs2_mh_t4:      dc.b "3  ZMIEN UKLAD GWIEZDNY KAMPANII",0
fs2_mh_sys0:    dc.b "CEL  1 SOLIS PRIME  ORBITA AETHER",0
fs2_mh_sys1:    dc.b "CEL  2 KHARAK IV  BRAMA SKOKOWA",0
fs2_mh_sys2:    dc.b "CEL  3 TARTARUS  OKRET KAELENA VANE",0
fs2_mh_t5:      dc.b "WCISNIJ OGIEN ABY PRZEJSC DALEJ",0

fs2_cb_hdr:     dc.b "ODPRAWA KMD ELENY VANCE",0
fs2_cb_nxt:     dc.b "OGIEN LUB SPACJA  ODPRAWA MISJI",0

fs2_mb_hdr:     dc.b "ODPRAWA MISJI  PAS ASTEROID SOLIS",0
fs2_mb_eqp:     dc.b "UZBROJENIE PULSE MK2 PLUS RAKIETY",0
fs2_mb_go:      dc.b "WCISNIJ OGIEN ABY WYSTARTOWAC",0
        ELSE
fs2_in_a1_0:    dc.b "YEAR 2384  SOLIS SECTOR CUT OFF",0
fs2_in_a1_1:    dc.b "TCS AETHER CARRIES 40000 SOULS",0
fs2_in_a1_2:    dc.b "VANE CORSAIRS RAID OUR CONVOY",0

fs2_in_a2_0:    dc.b "VANGUARD SQUADRON SCRAMBLES NOW",0
fs2_in_a2_1:    dc.b "TO DEFEND OUR LAST SPACE COLONY",0
fs2_in_a2_2:    dc.b "AND BREAK THE JUMP GATE BLOCKADE",0

fs2_in_a3_0:    dc.b "COMMANDER ELENA VANCE CALLS YOU",0
fs2_in_a3_1:    dc.b "TO YOUR VANGUARD MK2 COCKPIT",0
fs2_in_a3_2:    dc.b "SOLIS SECTOR FATE RESTS WITH YOU",0

fs2_in_logo:    dc.b "AETHER FALCON  VANGUARD",0
fs2_pr_skip:    dc.b "FIRE OR SPACE TO SKIP INTRO",0
fs2_mh_t1:      dc.b "TCS AETHER  VANGUARD FLIGHT DECK",0
fs2_mh_t2:      dc.b "1  SOLIS CAMPAIGN  BRIEFING",0
fs2_mh_t3:      dc.b "2  REPLAY CINEMATIC INTRO",0
fs2_mh_t4:      dc.b "3  SWITCH TARGET STAR SYSTEM",0
fs2_mh_sys0:    dc.b "SYS  1 SOLIS PRIME  AETHER ORBIT",0
fs2_mh_sys1:    dc.b "SYS  2 KHARAK IV  JUMP GATE SIEGE",0
fs2_mh_sys2:    dc.b "SYS  3 TARTARUS  VANE FLAGSHIP",0
fs2_mh_t5:      dc.b "PRESS FIRE TO CONTINUE",0

fs2_cb_hdr:     dc.b "CDR ELENA VANCE BRIEFING",0
fs2_cb_nxt:     dc.b "FIRE OR SPACE  MISSION BRIEFING",0

fs2_mb_hdr:     dc.b "MISSION BRIEFING  SOLIS BELT",0
fs2_mb_eqp:     dc.b "LOADOUT PULSE MK2 PLUS MISSILES",0
fs2_mb_go:      dc.b "PRESS FIRE TO LAUNCH FIGHTER",0
        ENDC
        even

        even
af_sys_idx:     dc.b 0
af_planet_vis:  dc.b 1

        even
af_br_m1_0: dc.l af_b1_0,af_b1_1,af_b1_2,af_b1_3,af_b1_4
af_br_m2_0: dc.l af_b2_0,af_b2_1,af_b2_2,af_b2_3,af_b2_4
af_br_m3_0: dc.l af_b3_0,af_b3_1,af_b3_2,af_b3_3,af_b3_4

        IFD LANG_PL
af_b1_0: dc.b "MISJA 1  SOLIS PRIME  ORBITA AETHER",0
af_b1_1: dc.b "KORSARZE VANE ATAKUJA NASZ REAKTOR",0
af_b1_2: dc.b "OSLON KRAZOWNIK TCS AETHER NA ORBICIE",0
af_b1_3: dc.b "ZESTRZEL ZWIADOWCOW I KORWETE WROGA",0
af_b1_4: dc.b "POWODZENIA PILOCIE ESKADRY VANGUARD",0

af_b2_0: dc.b "MISJA 2  KHARAK IV  BRAMA SKOKOWA",0
af_b2_1: dc.b "PIRACI ZABLOKOWALI WEZEL SKOKU SOLIS",0
af_b2_2: dc.b "PRZELAM OBRONE CIEZKICH MYSLIWCOW",0
af_b2_3: dc.b "I ZNISZCZ KRAZOWNIK OBLĘZNICZY VANE",0
af_b2_4: dc.b "UZYJ KLAWISZA V ABY WEZWAC WSPARCIE",0

af_b3_0: dc.b "MISJA 3  TARTARUS  FINALNE STARCIE",0
af_b3_1: dc.b "WYKRYTO OKRET FLAGOWY KAELENA VANE",0
af_b3_2: dc.b "JEGO PANCERZ CHRONIA CIEZKIE TARCZE",0
af_b3_3: dc.b "ZNISZCZ ESKORTE I ZATOP OKRET VANE",0
af_b3_4: dc.b "LOS 40 000 KOLONISTOW W TWOICH REKACH",0
        ELSE
af_b1_0: dc.b "MISSION 1  SOLIS PRIME  AETHER ORBIT",0
af_b1_1: dc.b "VANE CORSAIRS STRIKE OUR REACTOR CORE",0
af_b1_2: dc.b "PROTECT CRUISER TCS AETHER IN ORBIT",0
af_b1_3: dc.b "DESTROY SCOUTS AND ASSAULT CORVETTE",0
af_b1_4: dc.b "GOOD LUCK VANGUARD SQUADRON PILOT",0

af_b2_0: dc.b "MISSION 2  KHARAK IV  JUMP GATE SIEGE",0
af_b2_1: dc.b "PIRATES BLOCKADED THE SOLIS JUMP GATE",0
af_b2_2: dc.b "BREAK THROUGH HEAVY INTERCEPTOR WING",0
af_b2_3: dc.b "AND DESTROY VANE SIEGE CRUISER",0
af_b2_4: dc.b "PRESS V ANYTIME FOR TCS SUPPORT",0

af_b3_0: dc.b "MISSION 3  TARTARUS  FINAL SHOWDOWN",0
af_b3_1: dc.b "KAELEN VANE FLAGSHIP DETECTED AHEAD",0
af_b3_2: dc.b "HEAVY ARMOR AND ESCORTS GUARD THE HULL",0
af_b3_3: dc.b "CLEAR ESCORTS AND SINK VANE FLAGSHIP",0
af_b3_4: dc.b "40000 COLONISTS DEPEND ON YOUR AIM",0
        ENDC
        even

        even
af_world_seed:  dc.w 2384
        IFD LANG_PL
af_mh_cls0:     dc.b "4  KLASA PIONIER  5  LOSUJ SEKTOR",0
af_mh_cls1:     dc.b "4  KLASA STRAZNIK  5  LOSUJ SEKTOR",0
af_mh_cls2:     dc.b "4  ZAWOD KUPIEC ORBITAL 5  LOSUJ",0
af_mh_cls3:     dc.b "4  ZAWOD BADACZ PLANET  5  LOSUJ",0
        ELSE
af_mh_cls0:     dc.b "4  CLASS PIONEER  5  RANDOM SECTOR",0
af_mh_cls1:     dc.b "4  CLASS GUARDIAN  5  RANDOM SECTOR",0
af_mh_cls2:     dc.b "4  CAREER FREE TRADER     5  SEED",0
af_mh_cls3:     dc.b "4  CAREER PLANET EXPLORER 5  SEED",0
        ENDC
        even


; ============================================================================
; Rysuje "gadajaca glowe" 48x48 z assets/portraits.bin pod adres a3 (numer w d0)
; ============================================================================
af_draw_talking_head:
        movem.l d0-d3/a0-a2,-(sp)
        and.w   #3,d0
        mulu.w  #2304,d0
        lea     af_portraits_gfx,a2
        add.l   d0,a2

        ; Ramka portretu (50x50 px wokol a3 - 321)
        lea     -321(a3),a0
        moveq   #49,d0
.hb_h:  move.b  #158,(a0,d0.w)
        move.b  #158,49*320(a0,d0.w)
        dbf     d0,.hb_h
        moveq   #49,d1
.hb_v:  move.b  #158,(a0)
        move.b  #158,49(a0)
        adda.w  #320,a0
        dbf     d1,.hb_v

        ; Kopiuj 48x48 pikseli portretu
        move.l  a3,a1
        moveq   #47,d1
.hp_y:  moveq   #11,d0
        move.l  a1,a0
.hp_x:  move.l  (a2)+,(a0)+
        dbf     d0,.hp_x
        adda.w  #320,a1
        dbf     d1,.hp_y

        ; Animacja mowienia ustami co 8 klatek VBL
        move.w  vbl_tick+2,d0
        and.w   #8,d0
        beq.s   .hp_dn
        lea     25*320+20(a3),a0
        move.b  #240,(a0)+
        move.b  #240,(a0)+
        move.b  #240,(a0)+
        move.b  #240,(a0)+
        move.b  #240,(a0)+
        move.b  #240,(a0)+
        lea     26*320+21(a3),a0
        move.b  #158,(a0)+
        move.b  #158,(a0)+
        move.b  #158,(a0)+
        move.b  #158,(a0)+
.hp_dn: movem.l (sp)+,d0-d3/a0-a2
        rts

        section fastram_data,data
        even
af_portraits_gfx:
        incbin  "../assets/portraits.bin"
        section code,code
        even

        section fastram_data,data
        even
        IFD LANG_PL
af_mh_sav0:     dc.b "S  ZAPISZ STAN   L  WCZYTAJ ZAPIS",0
af_mh_sav1:     dc.b "ZAPISANO POSTEP NA DYSKU VANGUARD",0
af_mh_sav2:     dc.b "WCZYTANO POSTEP KAMPANII Z DYSKU",0
af_mh_sav3:     dc.b "BRAK ZAPISU NA DYSKU  NOWA GRA",0
        ELSE
af_mh_sav0:     dc.b "S  SAVE PROGRESS   L  LOAD SAVE",0
af_mh_sav1:     dc.b "PROGRESS SAVED TO VANGUARD DISK",0
af_mh_sav2:     dc.b "CAMPAIGN PROGRESS LOADED FROM DISK",0
af_mh_sav3:     dc.b "NO SAVE FOUND ON DISK  NEW GAME",0
        ENDC
        section code,code
        even

; ============================================================================
; Zywe tlo 3D dla Hali Eskadry i Odpraw (krazownik, stacja, przelatujace mysliwce)
; ============================================================================
af_render_hangar_bg_3d:
        movem.l d0-d7/a0-a3,-(sp)
        jsr     fs2_render_space_skybox
        jsr     clear_zbuffer_v2

        ; 1. Krazownik TCS Aether 3D patrolujacy po lewej na orbicie
        move.w  cam_yaw,d0
        asr.w   #2,d0
        move.w  #18,d1
        moveq   #0,d2
        lea     rot_m00,a1
        jsr     build_rot_matrix_3d
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-260,d4
        move.w  #-85,d5
        move.w  #1150,d6
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; 2. Obracajaca sie Stacja Orbitalna Coriolis 3D po prawej
        move.w  cam_yaw,d0
        move.w  #28,d1
        moveq   #16,d2
        lea     rot_m00,a1
        jsr     build_rot_matrix_3d
        lea     af_coriolis_verts,a0
        move.w  #af_coriolis_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #290,d4
        move.w  #-60,d5
        move.w  #1250,d6
        jsr     transform_and_project_verts
        lea     af_coriolis_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; 3. Eskadra 2 mysliwcow przelatujaca przed oknem mostka (petla po X)
        move.w  #256,d0
        moveq   #0,d1
        moveq   #12,d2
        lea     rot_m00,a1
        jsr     build_rot_matrix_3d
        move.w  cam_yaw,d4
        asl.w   #3,d4
        and.w   #$fff,d4
        sub.w   #2048,d4                ; X: -1024 -> +1024
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #75,d5
        move.w  #780,d6
        jsr     transform_and_project_verts
        lea     fs2_mara_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Przyciemnij lekko srodek ekranu pod ramka HUD (czytelny tekst na tle floty 3D)
        lea     chunky_buf+38*320+16,a0
        move.w  #169,d1
.dk_y:  move.w  #287,d0
.dk_x:  tst.b   (a0,d0.w)
        beq.s   .dk_nx
        move.b (a0,d0.w),d2
        lsr.b #1,d2
        move.b d2,(a0,d0.w)
.dk_nx: dbf     d0,.dk_x
        adda.w  #320,a0
        dbf     d1,.dk_y

        movem.l (sp)+,d0-d7/a0-a3
        rts

af_blit_bg_screen:
        lea     chunky_buf,a1
        move.w  #20479,d0
.bb_lp: move.l  (a0)+,(a1)+
        dbf     d0,.bb_lp
        rts

af_draw_tac_dot_ally:
        move.b  #158,(a0)
        move.b  #158,1(a0)
        move.b  #158,2(a0)
        move.b  #158,320(a0)
        move.b  #255,321(a0)
        move.b  #158,322(a0)
        move.b  #158,640(a0)
        move.b  #158,641(a0)
        move.b  #158,642(a0)
        rts

af_draw_tac_dot_enemy:
        move.b  #158,(a0)
        move.b  #190,1(a0)
        move.b  #190,2(a0)
        move.b  #190,320(a0)
        move.b  #255,321(a0)
        move.b  #190,322(a0)
        move.b  #190,640(a0)
        move.b  #190,641(a0)
        move.b  #190,642(a0)
        rts
