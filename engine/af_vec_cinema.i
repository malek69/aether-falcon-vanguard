        section code,code
; ============================================================================
; ENGINE/AF_VEC_CINEMA.I — 5. Tryb Silnika Wektorowego (M68040 Flat-Shaded 3D)
; Pelne sceny wieloobiektowe 50 FPS: Intro, Skok [G] i Outro 6/6 (PL/EN)
; Zero LoadSeg, ciagla muzyka .MOD, Z-buffer + kierunkowe cieniowanie 3D
; ============================================================================

; af_vc_draw_shaded_mesh
; Wejscie: a0 = *_mesh (count.w, [i0,i1,i2, uv0,uv1,uv2, tex, col] * count)
;          a1 = fs2_proj_verts (po transform_and_project_verts: x.w, y.w, z.w)
;          d5.b = bazowy kolor cieniowania (np. 148=turkus GTVA, 176=miedz Vane)
af_vc_draw_shaded_mesh:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  (a0)+,d7
        subq.w  #1,d7
        blt.w   .vsm_done
        move.b  d5,af_vc_base_col

.vsm_lp:
        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.w  (a0)+,d2
        addq.l  #8,a0
        move.w  (a0)+,d6

        movem.l d7/a0-a1,-(sp)
        mulu.w  #6,d0
        mulu.w  #6,d1
        mulu.w  #6,d2
        lea     (a1,d0.w),a2
        lea     (a1,d1.w),a3
        lea     (a1,d2.w),a4

        move.w  4(a2),d3
        add.w   4(a3),d3
        add.w   4(a4),d3
        divs.w  #3,d3
        cmp.w   #40,d3
        ble.w   .vsm_skip
        move.w  d3,af_vc_tri_z

        ; Cross product (widocznosc i pole trojkata)
        move.w  (a3),d0
        sub.w   (a2),d0                 ; dx1
        move.w  2(a4),d1
        sub.w   2(a2),d1                 ; dy2
        muls.w  d1,d0

        move.w  2(a3),d2
        sub.w   2(a2),d2                 ; dy1
        move.w  (a4),d3
        sub.w   (a2),d3                 ; dx2
        muls.w  d3,d2
        sub.l   d2,d0                   ; cross > 0 -> widoczna sciana
        ble.w   .vsm_skip

        ; 32-stopniowe cieniowanie kierunkowe w rampie (base_col + 2..28)
        moveq   #12,d4
        move.w  2(a3),d1
        sub.w   2(a2),d1
        add.w   2(a4),d1
        sub.w   2(a2),d1                 ; nachylenie Y (swiatlo z gory)
        asr.w   #2,d1
        sub.w   d1,d4
        move.w  (a3),d1
        sub.w   (a2),d1
        asr.w   #3,d1
        sub.w   d1,d4                   ; swiatlo z lewej
        cmp.w   #3,d4
        bge.s   .sh_min
        moveq   #3,d4
.sh_min:cmp.w   #26,d4
        ble.s   .sh_max
        moveq   #26,d4
.sh_max:add.b   af_vc_base_col,d4
        move.b  d4,d6

        move.w  (a2),d0
        move.w  2(a2),d1
        move.w  (a3),d2
        move.w  2(a3),d3
        move.w  (a4),d4
        move.w  2(a4),d5
        bsr.w   af_vc_fill_z_tri

        ; Ostre konturowanie krawedzi trojkata jasniejszym odcieniem (+5 w rampie)
        move.b  af_vc_cur_col,d6
        addq.b  #5,d6
        move.w  (a2),d0
        move.w  2(a2),d1
        move.w  (a3),d2
        move.w  2(a3),d3
        bsr.w   af_vc_draw_edge
        move.w  (a3),d0
        move.w  2(a3),d1
        move.w  (a4),d2
        move.w  2(a4),d3
        bsr.w   af_vc_draw_edge
        move.w  (a4),d0
        move.w  2(a4),d1
        move.w  (a2),d2
        move.w  2(a2),d3
        bsr.w   af_vc_draw_edge

.vsm_skip:
        movem.l (sp)+,d7/a0-a1
        dbf     d7,.vsm_lp
.vsm_done:
        movem.l (sp)+,d0-d7/a0-a5
        rts

; Szybka linia krawedzi wektorowej z testem Z-buffera
af_vc_draw_edge:
        movem.l d0-d7/a0-a1,-(sp)
        move.w  d2,d4
        sub.w   d0,d4
        bpl.s   .dxp
        neg.w   d4
.dxp:   move.w  d3,d5
        sub.w   d1,d5
        bpl.s   .dyp
        neg.w   d5
.dyp:   cmp.w   d5,d4
        bge.s   .st_ok
        move.w  d5,d4
.st_ok: tst.w   d4
        beq.s   .ed_dn
        cmp.w   #220,d4
        bgt.s   .ed_dn
        move.w  d2,d5
        sub.w   d0,d5
        ext.l   d5
        asl.l   #8,d5
        divs.w  d4,d5                   ; step_x (8.8)
        move.w  d3,d7
        sub.w   d1,d7
        ext.l   d7
        asl.l   #8,d7
        divs.w  d4,d7                   ; step_y (8.8)
        asl.w   #8,d0
        asl.w   #8,d1
        lea     chunky_buf,a0
        lea     zbuf_3d,a1
        move.w  af_vc_tri_z,d2
        subq.w  #4,d2
.ed_lp: move.w  d0,d3
        asr.w   #8,d3
        bmi.s   .ed_nx
        cmp.w   #319,d3
        bgt.s   .ed_nx
        move.w  d1,-(sp)
        asr.w   #8,d1
        bmi.s   .ed_pp
        cmp.w   #255,d1
        bgt.s   .ed_pp
        mulu.w  #320,d1
        add.w   d3,d1
        cmp.w   (a1,d1.l*2),d2
        bgt.s   .ed_pp
        move.b  d6,(a0,d1.l)
.ed_pp: move.w  (sp)+,d1
.ed_nx: add.w   d5,d0
        add.w   d7,d1
        dbf     d4,.ed_lp
.ed_dn: movem.l (sp)+,d0-d7/a0-a1
        rts

af_vc_fill_z_tri:
        movem.l d0-d7/a0-a5,-(sp)
        move.b  d6,af_vc_cur_col
        cmp.w   d3,d1
        ble.s   .s1
        exg     d0,d2
        exg     d1,d3
.s1:    cmp.w   d5,d1
        ble.s   .s2
        exg     d0,d4
        exg     d1,d5
.s2:    cmp.w   d5,d3
        ble.s   .s3
        exg     d2,d4
        exg     d3,d5
.s3:    move.w  d0,af_vx0
        move.w  d1,af_vy0
        move.w  d2,af_vx1
        move.w  d3,af_vy1
        move.w  d4,af_vx2
        move.w  d5,af_vy2

        move.w  d1,d6                   ; y = y0
        move.w  d5,d7                   ; y_end = y2
        cmp.w   d7,d6
        beq.w   .zt_end
        tst.w   d6
        bge.s   .ymn
        moveq   #0,d6
.ymn:   cmp.w   #255,d7
        ble.s   .ymx
        move.w  #255,d7
.ymx:   cmp.w   d7,d6
        bgt.w   .zt_end

.ylp:   move.w  af_vy2,d3
        sub.w   af_vy0,d3
        beq.w   .nxt
        move.w  af_vx2,d4
        sub.w   af_vx0,d4
        move.w  d6,d2
        sub.w   af_vy0,d2
        muls.w  d2,d4
        divs.w  d3,d4
        add.w   af_vx0,d4               ; x_long

        move.w  af_vy1,d3
        cmp.w   d3,d6
        bge.s   .bh
        sub.w   af_vy0,d3
        beq.s   .xb0
        move.w  af_vx1,d5
        sub.w   af_vx0,d5
        muls.w  d2,d5
        divs.w  d3,d5
        add.w   af_vx0,d5
        bra.s   .sp
.xb0:   move.w  af_vx0,d5
        bra.s   .sp

.bh:    move.w  af_vy2,d3
        sub.w   af_vy1,d3
        beq.s   .xb1
        move.w  af_vx2,d5
        sub.w   af_vx1,d5
        move.w  d6,d2
        sub.w   af_vy1,d2
        muls.w  d2,d5
        divs.w  d3,d5
        add.w   af_vx1,d5
        bra.s   .sp
.xb1:   move.w  af_vx1,d5

.sp:    cmp.w   d5,d4
        ble.s   .lr
        exg     d4,d5
.lr:    tst.w   d4
        bge.s   .xl
        moveq   #0,d4
.xl:    cmp.w   #319,d5
        ble.s   .xr
        move.w  #319,d5
.xr:    sub.w   d4,d5
        blt.s   .nxt

        moveq   #0,d0
        move.w  d6,d0
        mulu.w  #320,d0
        add.w   d4,d0
        lea     chunky_buf,a3
        add.l   d0,a3
        lea     zbuf_3d,a4
        add.l   d0,d0
        add.l   d0,a4
        move.b  af_vc_cur_col,d1
        move.w  af_vc_tri_z,d2

.px:    cmp.w   (a4),d2
        bge.s   .skp
        move.w  d2,(a4)
        move.b  d1,(a3)
.skp:   addq.l  #2,a4
        addq.l  #1,a3
        dbf     d5,.px

.nxt:   addq.w  #1,d6
        cmp.w   d7,d6
        ble.w   .ylp
.zt_end:movem.l (sp)+,d0-d7/a0-a5
        rts

af_vc_set_rot_y:
        lea     sin_tab_1024,a0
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
        rts

af_vec_cinema_intro:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  #360,fs2_pr_timer
        move.b  #$ff,kbd_held_raw

.vci_lp:jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        bsr.w   af_vc_clear_with_nebula
        bsr.w   af_vc_draw_stars

        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.vci_zb:move.l  d1,(a0)+
        dbf     d0,.vci_zb

        move.w  #360,d2
        sub.w   fs2_pr_timer,d2
        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        ble.w   .vci_a23

        move.w  d2,d0
        muls.w  #3,d0
        bsr.w   af_vc_set_rot_y
        move.w  d2,d6
        muls.w  #5,d6
        neg.w   d6
        add.w   #1850,d6
        lea     af_coriolis_verts,a0
        move.w  #af_coriolis_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #260,d4
        move.w  #-65,d5
        jsr     transform_and_project_verts
        lea     af_coriolis_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #32,d5
        bsr.w   af_vc_draw_shaded_mesh

        move.w  #170,d0
        bsr.w   af_vc_set_rot_y
        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-340,d4
        move.w  #-35,d5
        move.w  #1450,d6
        jsr     transform_and_project_verts
        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #96,d5
        bsr.w   af_vc_draw_shaded_mesh

        move.w  d2,d0
        and.w   #15,d0
        muls.w  #9,d0
        add.w   #95,d0
        move.w  d0,d2
        add.w   #24,d2
        move.w  #108,d1
        move.w  #104,d3
        move.b  #125,d6
        bsr.w   af_vc_draw_beam

        cmp.w   #195,d0
        blt.w   .vci_hud
        move.w  #215,d0
        move.w  #102,d1
        move.w  #18,d2
        bsr.w   af_vc_draw_explosion
        bra.w   .vci_hud

.vci_a23:
        cmp.w   #120,d0
        ble.w   .vci_a3

        sub.w   #120,d2
        move.w  #32,d0
        add.w   d2,d0
        bsr.w   af_vc_set_rot_y
        move.w  d2,d6
        muls.w  #15,d6
        neg.w   d6
        add.w   #2850,d6
        lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-45,d5
        jsr     transform_and_project_verts
        lea     fs2_capital_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #96,d5
        bsr.w   af_vc_draw_shaded_mesh

        move.w  d6,d3
        sub.w   #250,d3
        move.w  d3,d6
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-260,d4
        move.w  #-95,d5
        jsr     transform_and_project_verts
        lea     fs2_mara_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #98,d5
        bsr.w   af_vc_draw_shaded_mesh

        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #260,d4
        move.w  #-95,d5
        jsr     transform_and_project_verts
        lea     fs2_mara_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #98,d5
        bsr.w   af_vc_draw_shaded_mesh
        bra.w   .vci_hud

.vci_a3:
        sub.w   #240,d2
        lea     sin_tab_1024,a0
        move.w  d2,d0
        muls.w  #8,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1
        lea     rot_m00,a2
        move.w  d1,(a2)
        move.w  d3,2(a2)
        move.w  #40,4(a2)
        neg.w   d3
        move.w  d3,6(a2)
        move.w  d1,8(a2)
        clr.w   10(a2)
        move.w  #-40,12(a2)
        clr.w   14(a2)
        move.w  #252,16(a2)

        move.w  d2,d6
        muls.w  #9,d6
        neg.w   d6
        add.w   #1850,d6
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-55,d5
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #34,d5
        bsr.w   af_vc_draw_shaded_mesh

        move.w  #160,d0
        move.w  #112,d1
        and.w   #7,d2
        addq.w  #6,d2
        bsr.w   af_vc_draw_explosion

.vci_hud:
        bsr.w   af_vc_draw_letterbox
        lea     fs2_in_a1_0,a2
        lea     chunky_buf+10*320+52,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        bgt.s   .it1
        cmp.w   #120,d0
        bgt.s   .it2
        lea     fs2_in_a3_1,a4
        lea     fs2_in_a3_2,a5
        bra.s   .itd
.it2:   lea     fs2_in_a2_1,a4
        lea     fs2_in_a2_2,a5
        bra.s   .itd
.it1:   lea     fs2_in_a1_1,a4
        lea     fs2_in_a1_2,a5
.itd:   move.l  a4,a2
        lea     chunky_buf+222*320+24,a3
        jsr     fs2_draw_mini_text
        move.l  a5,a2
        lea     chunky_buf+236*320+24,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        subq.w  #1,fs2_pr_timer
        ble.s   .vci_end
        cmp.w   #340,fs2_pr_timer
        bgt.w   .vci_lp
        btst    #6,CIAAPRA
        beq.s   .vci_end
        move.b  kbd_held_raw,d0
        cmp.b   #$40,d0
        beq.s   .vci_end
        cmp.b   #$44,d0
        beq.s   .vci_end
        cmp.b   #$45,d0
        beq.s   .vci_end
        bra.w   .vci_lp

.vci_end:
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_wait_release
        movem.l (sp)+,d0-d7/a0-a5
        rts

af_vec_cinema_jump:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  #120,fs2_pr_timer
        move.b  #$ff,kbd_held_raw

.vcj_lp:jsr     wait_vbl
        jsr     pt_music
        jsr     fs2_audio_tick
        bsr.w   af_vc_clear_with_nebula
        bsr.w   af_vc_draw_stars

        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.vcj_zb:move.l  d1,(a0)+
        dbf     d0,.vcj_zb

        move.w  #120,d2
        sub.w   fs2_pr_timer,d2
        lea     sin_tab_1024,a0
        move.w  d2,d0
        muls.w  #7,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1
        lea     rot_m00,a2
        move.w  d1,(a2)
        move.w  d3,2(a2)
        clr.w   4(a2)
        neg.w   d3
        move.w  d3,6(a2)
        move.w  d1,8(a2)
        clr.w   10(a2)
        clr.w   12(a2)
        clr.w   14(a2)
        move.w  #256,16(a2)

        move.w  d2,d6
        muls.w  #15,d6
        neg.w   d6
        add.w   #1950,d6
        lea     af_jumpgate_verts,a0
        move.w  #af_jumpgate_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-50,d5
        jsr     transform_and_project_verts
        lea     af_jumpgate_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #128,d5
        bsr.w   af_vc_draw_shaded_mesh

        add.w   #750,d6
        lea     af_jumpgate_verts,a0
        move.w  #af_jumpgate_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-50,d5
        jsr     transform_and_project_verts
        lea     af_jumpgate_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #132,d5
        bsr.w   af_vc_draw_shaded_mesh

        bsr.w   af_vc_draw_letterbox
        lea     af_vcj_txt(pc),a2
        lea     chunky_buf+226*320+40,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        subq.w  #1,fs2_pr_timer
        bgt.w   .vcj_lp
        movem.l (sp)+,d0-d7/a0-a5
        rts

af_vec_cinema_victory:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  #360,fs2_pr_timer
        move.b  #$ff,kbd_held_raw

.vcv_lp:jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick
        bsr.w   af_vc_clear_with_nebula
        bsr.w   af_vc_draw_stars

        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.vcv_zb:move.l  d1,(a0)+
        dbf     d0,.vcv_zb

        move.w  #360,d2
        sub.w   fs2_pr_timer,d2
        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        ble.w   .vcv_a23

        move.w  d2,d0
        muls.w  #6,d0
        bsr.w   af_vc_set_rot_y
        lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-55,d5
        move.w  #1650,d6
        jsr     transform_and_project_verts
        lea     fs2_capital_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #96,d5
        bsr.w   af_vc_draw_shaded_mesh

        move.w  #160,d0
        move.w  #108,d1
        lsr.w   #1,d2
        addq.w  #8,d2
        bsr.w   af_vc_draw_explosion
        bra.w   .vcv_hud

.vcv_a23:
        cmp.w   #120,d0
        ble.w   .vcv_a3

        sub.w   #120,d2
        move.w  d2,d0
        muls.w  #4,d0
        bsr.w   af_vc_set_rot_y
        lea     af_jumpgate_verts,a0
        move.w  #af_jumpgate_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-60,d5
        move.w  #1400,d6
        jsr     transform_and_project_verts
        lea     af_jumpgate_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #128,d5
        bsr.w   af_vc_draw_shaded_mesh
        bra.w   .vcv_hud

.vcv_a3:
        sub.w   #240,d2
        move.w  d2,d0
        bsr.w   af_vc_set_rot_y
        lea     af_coriolis_verts,a0
        move.w  #af_coriolis_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #320,d4
        move.w  #-75,d5
        move.w  #1750,d6
        jsr     transform_and_project_verts
        lea     af_coriolis_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #32,d5
        bsr.w   af_vc_draw_shaded_mesh

        move.w  d2,d6
        muls.w  #8,d6
        neg.w   d6
        add.w   #1750,d6
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-120,d4
        move.w  #-55,d5
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        move.b  #34,d5
        bsr.w   af_vc_draw_shaded_mesh

.vcv_hud:
        bsr.w   af_vc_draw_letterbox
        lea     af_out_a1_0,a2
        lea     chunky_buf+10*320+44,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        bgt.s   .ot1
        cmp.w   #120,d0
        bgt.s   .ot2
        lea     af_out_a3_1,a4
        lea     af_out_a3_2,a5
        bra.s   .otd
.ot2:   lea     af_out_a2_1,a4
        lea     af_out_a2_2,a5
        bra.s   .otd
.ot1:   lea     af_out_a1_1,a4
        lea     af_out_a1_2,a5
.otd:   move.l  a4,a2
        lea     chunky_buf+222*320+24,a3
        jsr     fs2_draw_mini_text
        move.l  a5,a2
        lea     chunky_buf+236*320+24,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        subq.w  #1,fs2_pr_timer
        ble.s   .vcv_end
        cmp.w   #340,fs2_pr_timer
        bgt.w   .vcv_lp
        btst    #6,CIAAPRA
        beq.s   .vcv_end
        move.b  kbd_held_raw,d0
        cmp.b   #$40,d0
        beq.s   .vcv_end
        cmp.b   #$44,d0
        beq.s   .vcv_end
        cmp.b   #$45,d0
        beq.s   .vcv_end
        bra.w   .vcv_lp

.vcv_end:
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_wait_release
        movem.l (sp)+,d0-d7/a0-a5
        rts

af_vc_clear_with_nebula:
        lea     chunky_buf,a0
        move.w  #255,d0
        moveq   #0,d1
.nb_y:  move.w  d1,d2
        sub.w   #128,d2
        bpl.s   .nb_p
        neg.w   d2
.nb_p:  lsr.w   #4,d2
        moveq   #10,d3
        sub.w   d2,d3
        bpl.s   .nb_c
        moveq   #1,d3
.nb_c:  move.b  d3,d4
        lsl.w   #8,d4
        move.b  d3,d4
        move.w  d4,d5
        swap    d4
        move.w  d5,d4
        moveq   #79,d5
.nb_x:  move.l  d4,(a0)+
        dbf     d5,.nb_x
        addq.w  #1,d1
        dbf     d0,.nb_y
        rts

af_vc_draw_beam:
        movem.l d0-d7/a0,-(sp)
        lea     chunky_buf,a0
        mulu.w  #320,d1
        add.w   d0,d1
        add.l   d1,a0
        sub.w   d0,d2
        ble.s   .bm_dn
.bm_lp: move.b  d6,(a0)
        move.b  #255,320(a0)
        move.b  d6,640(a0)
        addq.l  #1,a0
        dbf     d2,.bm_lp
.bm_dn: movem.l (sp)+,d0-d7/a0
        rts

af_vc_draw_explosion:
        movem.l d0-d7/a0-a1,-(sp)
        cmp.w   #48,d2
        ble.s   .ex_r
        moveq   #48,d2
.ex_r:  move.w  d2,d7
        neg.w   d7
.ex_y:  move.w  d1,d4
        add.w   d7,d4
        cmp.w   #26,d4
        blt.s   .ex_ny
        cmp.w   #211,d4
        bgt.s   .ex_ny
        mulu.w  #320,d4
        lea     chunky_buf,a0
        add.l   d4,a0
        move.w  d2,d6
        neg.w   d6
.ex_x:  move.w  d0,d5
        add.w   d6,d5
        cmp.w   #4,d5
        blt.s   .ex_nx
        cmp.w   #315,d5
        bgt.s   .ex_nx
        move.w  d7,d3
        muls.w  d3,d3
        move.w  d6,d4
        muls.w  d4,d4
        add.w   d4,d3
        move.w  d2,d4
        muls.w  d4,d4
        cmp.w   d4,d3
        bgt.s   .ex_nx
        move.b  #92,(a0,d5.w)
.ex_nx: addq.w  #1,d6
        cmp.w   d2,d6
        ble.s   .ex_x
.ex_ny: addq.w  #1,d7
        cmp.w   d2,d7
        ble.s   .ex_y
        movem.l (sp)+,d0-d7/a0-a1
        rts

af_vc_draw_letterbox:
        lea     chunky_buf,a0
        move.w  #26*80-1,d0
        moveq   #0,d1
.vl1:   move.l  d1,(a0)+
        dbf     d0,.vl1
        lea     chunky_buf+212*320,a0
        move.w  #44*80-1,d0
.vl2:   move.l  d1,(a0)+
        dbf     d0,.vl2
        rts

af_vc_draw_stars:
        lea     chunky_buf+28*320,a0
        move.w  vbl_tick+2,d2
        moveq   #119,d3
        move.w  #$3a71,d4
.vsl:   rol.w   #3,d4
        eor.w   #$5935,d4
        move.w  d4,d0
        move.w  d4,d5
        and.w   #3,d5
        addq.w  #1,d5
        move.w  d2,d1
        mulu.w  d5,d1
        sub.w   d1,d0
        and.w   #319,d0
        move.w  d4,d1
        lsr.w   #5,d1
        and.w   #127,d1
        add.w   d5,d1
        mulu.w  #320,d1
        add.w   d0,d1
        move.b  #56,d6
        cmp.w   #3,d5
        blo.s   .st_p
        move.b  #254,d6
.st_p:  move.b  d6,(a0,d1.l)
        dbf     d3,.vsl
        rts

        ifd LANG_PL
af_vcj_txt:  dc.b "SKOK NADPRZESTRZENNY  TUNEL GTVA",0
af_out_a1_0: dc.b "KAMPANIA VANGUARD  ZWYCIESTWO 6/6",0
af_out_a1_1: dc.b "AKT I  ARMADA KAELENA VANE ROZBITA",0
af_out_a1_2: dc.b "OKRET FLAGOWY SD LUCIFER ZNISZCZONY",0
af_out_a2_1: dc.b "AKT II  SZESC SEKTOROW WYZWOLONYCH",0
af_out_a2_2: dc.b "SZLAK NADPRZESTRZENNY GTVA OTWARTY",0
af_out_a3_1: dc.b "AKT III  POWROT ESKADRY NA TCS AETHER",0
af_out_a3_2: dc.b "DZIEKUJEMY ZA GRE  MISJA WYKONANA",0
        else
af_vcj_txt:  dc.b "HYPERSPACE TRANSIT  GTVA CONDUIT",0
af_out_a1_0: dc.b "VANGUARD CAMPAIGN  VICTORY 6/6",0
af_out_a1_1: dc.b "ACT I  KAELEN VANE ARMADA DEFEATED",0
af_out_a1_2: dc.b "FLAGSHIP SD LUCIFER DESTROYED",0
af_out_a2_1: dc.b "ACT II  ALL SIX SECTORS LIBERATED",0
af_out_a2_2: dc.b "GTVA SUBSPACE CORRIDORS SECURED",0
af_out_a3_1: dc.b "ACT III  VANGUARD RETURNS TO AETHER",0
af_out_a3_2: dc.b "THANK YOU FOR PLAYING  MISSION DONE",0
        endif
        even

        section fastram_bss,bss
        even
af_vc_tri_z:    ds.w 1
af_vx0:         ds.w 1
af_vy0:         ds.w 1
af_vx1:         ds.w 1
af_vy1:         ds.w 1
af_vx2:         ds.w 1
af_vy2:         ds.w 1
af_vc_base_col: ds.b 1
af_vc_cur_col:  ds.b 1
        even
        section code,code
