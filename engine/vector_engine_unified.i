        section code,code
; ============================================================================
; ENGINE/VECTOR_ENGINE_UNIFIED.I — VectorEngine AGA 3.0 (Gouraud + High-Poly)
; ============================================================================

vec_transform_hp_mesh:
        movem.l d0-d7/a0-a3,-(sp)
        subq.w  #1,d7
        bmi.w   .thp_dn
        lea     rot_m00,a2
        lea     hp_proj_buf,a1

.thp_lp:
        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.w  (a0)+,d2

        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,-(sp)
        muls.w  2(a2),d1
        add.l   d1,d3
        move.w  d2,d1
        muls.w  4(a2),d1
        add.l   d1,d3
        asr.l   #8,d3
        add.w   d4,d3
        move.w  (sp)+,d1

        move.w  d3,-(sp)
        move.w  d0,d3
        muls.w  6(a2),d3
        move.w  d1,-(sp)
        muls.w  8(a2),d1
        add.l   d1,d3
        move.w  d2,d1
        muls.w  10(a2),d1
        add.l   d1,d3
        asr.l   #8,d3
        add.w   d5,d3
        move.w  (sp)+,d1

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        add.w   d6,d0
        sub.w   vec_cam_z,d0
        move.w  d0,d2
        move.w  d3,d1
        sub.w   vec_cam_y,d1
        move.w  (sp)+,d0
        sub.w   vec_cam_x,d0

        cmp.w   #8,d2
        bgt.s   .z_clmp
        clr.l   (a1)+
        move.w  #$7fff,(a1)+
        clr.w   (a1)+
        addq.l  #6,a0
        dbf     d7,.thp_lp
        bra.w   .thp_dn
.z_clmp:cmp.w   #48,d2
        bge.s   .z_ok
        moveq   #48,d2                  ; plynne ciecie na plaszczyznie przedniej Z=48

.z_ok:  ext.l   d0
        asl.l   #8,d0
        divs.w  d2,d0
        tst.b   vec_hires_mode
        beq.s   .p320
        add.w   d0,d0
        add.w   #320,d0
        bra.s   .px_st
.p320:  add.w   #160,d0
.px_st: move.w  d0,(a1)+

        ext.l   d1
        asl.l   #8,d1
        divs.w  d2,d1
        neg.w   d1
        add.w   #118,d1
        move.w  d1,(a1)+
        move.w  d2,(a1)+

        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.w  (a0)+,d2

        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,-(sp)
        muls.w  2(a2),d1
        add.l   d1,d3
        move.w  d2,d1
        muls.w  4(a2),d1
        add.l   d1,d3
        asr.l   #8,d3
        move.w  (sp)+,d1

        move.w  d3,-(sp)
        move.w  d0,d3
        muls.w  6(a2),d3
        move.w  d1,-(sp)
        muls.w  8(a2),d1
        add.l   d1,d3
        move.w  d2,d1
        muls.w  10(a2),d1
        add.l   d1,d3
        asr.l   #8,d3
        move.w  (sp)+,d1

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  (sp)+,d1

        muls.w  vec_light_x,d1
        muls.w  vec_light_y,d3
        add.l   d3,d1
        muls.w  vec_light_z,d0
        add.l   d0,d1
        asr.l   #8,d1

        add.w   #256,d1
        asr.w   #4,d1
        add.w   vec_light_boost,d1
        cmp.w   #24,d1
        blt.s   .no_spec
        addq.w  #3,d1
.no_spec:
        cmp.w   #2,d1
        bge.s   .s_mn
        moveq   #2,d1
.s_mn:  cmp.w   #31,d1
        ble.s   .s_mx
        moveq   #31,d1
.s_mx:  lsl.w   #8,d1
        move.w  d1,(a1)+
        dbf     d7,.thp_lp
.thp_dn:movem.l (sp)+,d0-d7/a0-a3
        rts

vec_draw_gouraud_mesh:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  (a0)+,d7
        subq.w  #1,d7
        blt.w   .dgm_dn
        move.b  d5,vec_base_col
        lea     hp_proj_buf,a1

.dgm_lp:
        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.w  (a0)+,d2
        movem.l d7/a0-a1,-(sp)

        lsl.w   #3,d0
        lsl.w   #3,d1
        lsl.w   #3,d2
        lea     (a1,d0.w),a2
        lea     (a1,d1.w),a3
        lea     (a1,d2.w),a4

        move.w  4(a2),d3
        cmp.w   #$7fff,d3
        beq.w   .dgm_sk
        move.w  4(a3),d4
        cmp.w   #$7fff,d4
        beq.w   .dgm_sk
        move.w  4(a4),d5
        cmp.w   #$7fff,d5
        beq.w   .dgm_sk
        add.w   d4,d3
        add.w   d5,d3
        divs.w  #3,d3
        move.w  d3,vec_tri_z

        move.w  (a3),d0
        sub.w   (a2),d0
        move.w  2(a4),d1
        sub.w   2(a2),d1
        muls.w  d1,d0
        move.w  2(a3),d2
        sub.w   2(a2),d2
        move.w  (a4),d3
        sub.w   (a2),d3
        muls.w  d3,d2
        sub.l   d2,d0
        ble.w   .dgm_sk

        move.w  (a2),d0
        move.w  2(a2),d1
        move.w  6(a2),vec_vs0
        move.w  (a3),d2
        move.w  2(a3),d3
        move.w  6(a3),vec_vs1
        move.w  (a4),d4
        move.w  2(a4),d5
        move.w  6(a4),vec_vs2
        bsr.w   vec_fill_gouraud_tri

.dgm_sk:movem.l (sp)+,d7/a0-a1
        dbf     d7,.dgm_lp
.dgm_dn:movem.l (sp)+,d0-d7/a0-a5
        rts

vec_fill_gouraud_tri:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  vec_vs0,d6
        move.w  vec_vs1,d7
        move.w  vec_vs2,a5

        cmp.w   d3,d1
        ble.s   .g1
        exg     d0,d2
        exg     d1,d3
        exg     d6,d7
.g1:    cmp.w   d5,d1
        ble.s   .g2
        exg     d0,d4
        exg     d1,d5
        exg     d6,a5
.g2:    cmp.w   d5,d3
        ble.s   .g3
        exg     d2,d4
        exg     d3,d5
        exg     d7,a5
.g3:    move.w  d0,vec_vx0
        move.w  d1,vec_vy0
        move.w  d6,vec_vs0
        move.w  d2,vec_vx1
        move.w  d3,vec_vy1
        move.w  d7,vec_vs1
        move.w  d4,vec_vx2
        move.w  d5,vec_vy2
        move.w  a5,vec_vs2

        move.w  d1,d6
        move.w  d5,d7
        cmp.w   d7,d6
        beq.w   .gt_end
        tst.w   d6
        bge.s   .gymn
        moveq   #0,d6
.gymn:  cmp.w   #255,d7
        ble.s   .gymx
        move.w  #255,d7
.gymx:  cmp.w   d7,d6
        bgt.w   .gt_end

.gylp:  move.w  vec_vy2,d3
        sub.w   vec_vy0,d3
        beq.w   .gnxt
        move.w  d6,d2
        sub.w   vec_vy0,d2

        move.w  vec_vx2,d4
        sub.w   vec_vx0,d4
        muls.w  d2,d4
        divs.w  d3,d4
        add.w   vec_vx0,d4

        move.w  vec_vs2,d0
        sub.w   vec_vs0,d0
        muls.w  d2,d0
        divs.w  d3,d0
        add.w   vec_vs0,d0
        move.w  d0,vec_sl

        move.w  vec_vy1,d3
        cmp.w   d3,d6
        bge.s   .gbh
        sub.w   vec_vy0,d3
        beq.s   .gxb0
        move.w  vec_vx1,d5
        sub.w   vec_vx0,d5
        muls.w  d2,d5
        divs.w  d3,d5
        add.w   vec_vx0,d5
        move.w  vec_vs1,d0
        sub.w   vec_vs0,d0
        muls.w  d2,d0
        divs.w  d3,d0
        add.w   vec_vs0,d0
        move.w  d0,vec_sr
        bra.s   .gsp
.gxb0:  move.w  vec_vx0,d5
        move.w  vec_vs0,vec_sr
        bra.s   .gsp

.gbh:   move.w  vec_vy2,d3
        sub.w   vec_vy1,d3
        beq.s   .gxb1
        move.w  d6,d2
        sub.w   vec_vy1,d2
        move.w  vec_vx2,d5
        sub.w   vec_vx1,d5
        muls.w  d2,d5
        divs.w  d3,d5
        add.w   vec_vx1,d5
        move.w  vec_vs2,d0
        sub.w   vec_vs1,d0
        muls.w  d2,d0
        divs.w  d3,d0
        add.w   vec_vs1,d0
        move.w  d0,vec_sr
        bra.s   .gsp
.gxb1:  move.w  vec_vx1,d5
        move.w  vec_vs1,vec_sr

.gsp:   move.w  vec_sl,d0
        move.w  vec_sr,d1
        cmp.w   d5,d4
        ble.s   .glr
        exg     d4,d5
        exg     d0,d1
.glr:   move.w  d5,d3
        sub.w   d4,d3
        ble.w   .gnxt

        sub.w   d0,d1
        ext.l   d1
        divs.w  d3,d1

        tst.w   d4
        bge.s   .gxl
        neg.w   d4
        move.w  d4,d2
        muls.w  d1,d2
        add.w   d2,d0
        moveq   #0,d4
.gxl:   move.w  #319,d2
        tst.b   vec_hires_mode
        beq.s   .gxr_c
        move.w  #639,d2
.gxr_c: cmp.w   d2,d5
        ble.s   .gxr
        move.w  d2,d5
.gxr:   sub.w   d4,d5
        blt.s   .gnxt

        moveq   #0,d2
        move.w  d6,d2
        tst.b   vec_hires_mode
        beq.s   .gm320
        mulu.w  #640,d2
        bra.s   .gm_ok
.gm320: mulu.w  #320,d2
.gm_ok:
        add.w   d4,d2
        lea     chunky_buf,a3
        add.l   d2,a3
        lea     zbuf_3d,a4
        add.l   d2,d2
        add.l   d2,a4
        move.w  vec_tri_z,d2
        move.b  vec_base_col,d4

.gpx:   cmp.w   (a4),d2
        bge.s   .gsk
        move.w  d2,(a4)
        move.w  d0,d3
        lsr.w   #8,d3
        add.b   d4,d3
        move.b  d3,(a3)
.gsk:   add.w   d1,d0
        addq.l  #2,a4
        addq.l  #1,a3
        dbf     d5,.gpx

.gnxt:  addq.w  #1,d6
        cmp.w   d7,d6
        ble.w   .gylp
.gt_end:movem.l (sp)+,d0-d7/a0-a5
        rts

vec_set_rot_y:
        moveq   #0,d1
        moveq   #0,d2

; Pelna macierz obrotu 3D Euler XYZ: d0 = Yaw (Y), d1 = Pitch (X), d2 = Roll (Z) [0..1023]
vec_set_rot_xyz:
        movem.l d0-d7/a0-a2,-(sp)
        lea     sin_tab_1024,a0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3          ; sy
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d4          ; cy

        and.w   #$3ff,d1
        move.w  (a0,d1.w*2),d5          ; sx
        add.w   #256,d1
        and.w   #$3ff,d1
        move.w  (a0,d1.w*2),d6          ; cx

        and.w   #$3ff,d2
        move.w  (a0,d2.w*2),d7          ; sz
        add.w   #256,d2
        and.w   #$3ff,d2
        move.w  (a0,d2.w*2),d0          ; cz

        lea     rot_m00,a2
        ; m00 = cy*cz
        move.w  d4,d1
        muls.w  d0,d1
        asr.l   #8,d1
        move.w  d1,(a2)
        ; m01 = -cy*sz
        move.w  d4,d1
        muls.w  d7,d1
        asr.l   #8,d1
        neg.w   d1
        move.w  d1,2(a2)
        ; m02 = sy
        move.w  d3,4(a2)

        ; m10 = cx*sz + sx*sy*cz
        move.w  d6,d1
        muls.w  d7,d1
        asr.l   #8,d1
        move.w  d5,d2
        muls.w  d3,d2
        asr.l   #8,d2
        muls.w  d0,d2
        asr.l   #8,d2
        add.w   d2,d1
        move.w  d1,6(a2)

        ; m11 = cx*cz - sx*sy*sz
        move.w  d6,d1
        muls.w  d0,d1
        asr.l   #8,d1
        move.w  d5,d2
        muls.w  d3,d2
        asr.l   #8,d2
        muls.w  d7,d2
        asr.l   #8,d2
        sub.w   d2,d1
        move.w  d1,8(a2)

        ; m12 = -sx*cy
        move.w  d5,d1
        muls.w  d4,d1
        asr.l   #8,d1
        neg.w   d1
        move.w  d1,10(a2)

        ; m20 = sx*sz - cx*sy*cz
        move.w  d5,d1
        muls.w  d7,d1
        asr.l   #8,d1
        move.w  d6,d2
        muls.w  d3,d2
        asr.l   #8,d2
        muls.w  d0,d2
        asr.l   #8,d2
        sub.w   d2,d1
        move.w  d1,12(a2)

        ; m21 = sx*cz + cx*sy*sz
        move.w  d5,d1
        muls.w  d0,d1
        asr.l   #8,d1
        move.w  d6,d2
        muls.w  d3,d2
        asr.l   #8,d2
        muls.w  d7,d2
        asr.l   #8,d2
        add.w   d2,d1
        move.w  d1,14(a2)

        ; m22 = cx*cy
        move.w  d6,d1
        muls.w  d4,d1
        asr.l   #8,d1
        move.w  d1,16(a2)

        movem.l (sp)+,d0-d7/a0-a2
        rts

vec_play_intro:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  #360,fs2_pr_timer
        move.b  #$ff,kbd_held_raw

.vci_lp:jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick
        bsr.w   vec_clear_nebula
        bsr.w   vec_draw_stars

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
        bsr.w   vec_set_rot_y
        move.w  d2,d6
        muls.w  #3,d6
        neg.w   d6
        add.w   #1150,d6
        lea     hp_coriolis_verts,a0
        move.w  #hp_coriolis_vcount,d7
        move.w  #135,d4
        move.w  #-25,d5
        bsr.w   vec_transform_hp_mesh
        lea     hp_coriolis_tris,a0
        move.b  #32,d5
        bsr.w   vec_draw_gouraud_mesh

        move.w  #195,d0
        bsr.w   vec_set_rot_y
        move.w  d2,d4
        muls.w  #2,d4
        sub.w   #240,d4
        lea     hp_falcon_verts,a0
        move.w  #hp_falcon_vcount,d7
        move.w  #-25,d5
        move.w  #820,d6
        bsr.w   vec_transform_hp_mesh
        lea     hp_falcon_tris,a0
        move.b  #128,d5
        bsr.w   vec_draw_gouraud_mesh

        move.w  d2,d0
        and.w   #15,d0
        muls.w  #8,d0
        add.w   #105,d0
        move.w  d0,d2
        add.w   #26,d2
        move.w  #112,d1
        move.b  #158,d6
        bsr.w   vec_draw_beam
        cmp.w   #195,d0
        blt.w   .vci_hud
        move.w  #215,d0
        move.w  #108,d1
        move.w  #24,d2
        bsr.w   vec_draw_particles
        bra.w   .vci_hud

.vci_a23:
        cmp.w   #120,d0
        ble.w   .vci_a3

        sub.w   #120,d2
        move.w  #36,d0
        add.w   d2,d0
        bsr.w   vec_set_rot_y
        move.w  d2,d6
        muls.w  #10,d6
        neg.w   d6
        add.w   #1480,d6
        lea     hp_lucifer_verts,a0
        move.w  #hp_lucifer_vcount,d7
        clr.w   d4
        move.w  #-15,d5
        bsr.w   vec_transform_hp_mesh
        lea     hp_lucifer_tris,a0
        move.b  #96,d5
        bsr.w   vec_draw_gouraud_mesh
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
        move.w  #45,4(a2)
        neg.w   d3
        move.w  d3,6(a2)
        move.w  d1,8(a2)
        clr.w   10(a2)
        move.w  #-45,12(a2)
        clr.w   14(a2)
        move.w  #252,16(a2)

        move.w  d2,d6
        muls.w  #6,d6
        neg.w   d6
        add.w   #960,d6
        lea     hp_falcon_verts,a0
        move.w  #hp_falcon_vcount,d7
        clr.w   d4
        move.w  #-20,d5
        bsr.w   vec_transform_hp_mesh
        lea     hp_falcon_tris,a0
        move.b  #32,d5
        bsr.w   vec_draw_gouraud_mesh

.vci_hud:
        bsr.w   vec_draw_letterbox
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

vec_play_jump:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  #110,fs2_pr_timer
.vcj_lp:jsr     wait_vbl
        jsr     pt_music
        jsr     fs2_audio_tick
        bsr.w   vec_clear_nebula
        bsr.w   vec_draw_stars
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.vcj_zb:move.l  d1,(a0)+
        dbf     d0,.vcj_zb
        move.w  #110,d2
        sub.w   fs2_pr_timer,d2
        move.w  d2,d0
        muls.w  #6,d0
        bsr.w   vec_set_rot_y
        move.w  d2,d6
        muls.w  #8,d6
        neg.w   d6
        add.w   #1250,d6
        lea     hp_coriolis_verts,a0
        move.w  #hp_coriolis_vcount,d7
        clr.w   d4
        clr.w   d5
        bsr.w   vec_transform_hp_mesh
        lea     hp_coriolis_tris,a0
        move.b  #128,d5
        bsr.w   vec_draw_gouraud_mesh
        bsr.w   vec_draw_letterbox
        lea     vec_jg_txt(pc),a2
        lea     chunky_buf+226*320+40,a3
        jsr     fs2_draw_mini_text
        jsr     c2p_160x128_to_aga
        subq.w  #1,fs2_pr_timer
        bgt.w   .vcj_lp
        movem.l (sp)+,d0-d7/a0-a5
        rts

vec_play_victory:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  #360,fs2_pr_timer
        move.b  #$ff,kbd_held_raw
.vcv_lp:jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick
        bsr.w   vec_clear_nebula
        bsr.w   vec_draw_stars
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
        muls.w  #5,d0
        bsr.w   vec_set_rot_y
        lea     hp_lucifer_verts,a0
        move.w  #hp_lucifer_vcount,d7
        clr.w   d4
        move.w  #-15,d5
        move.w  #1050,d6
        bsr.w   vec_transform_hp_mesh
        lea     hp_lucifer_tris,a0
        move.b  #96,d5
        bsr.w   vec_draw_gouraud_mesh
        move.w  d2,d0
        and.w   #15,d0
        asr.w   #1,d0
        move.w  d0,vec_light_boost      ; blysk wybuchu rozswietla pancernik 3D!
        move.w  #160,d0
        move.w  #112,d1
        lsr.w   #1,d2
        add.w   #12,d2
        bsr.w   vec_draw_particles
        move.b  #96,d5
        bsr.w   vec_draw_3d_debris
        clr.w   vec_light_boost
        bra.w   .vcv_hud

.vcv_a23:
        cmp.w   #120,d0
        ble.w   .vcv_a3
        sub.w   #120,d2
        move.w  d2,d0
        muls.w  #4,d0
        bsr.w   vec_set_rot_y
        lea     hp_coriolis_verts,a0
        move.w  #hp_coriolis_vcount,d7
        clr.w   d4
        clr.w   d5
        move.w  #980,d6
        bsr.w   vec_transform_hp_mesh
        lea     hp_coriolis_tris,a0
        move.b  #128,d5
        bsr.w   vec_draw_gouraud_mesh
        bra.w   .vcv_hud

.vcv_a3:
        sub.w   #240,d2
        move.w  d2,d0
        muls.w  #3,d0
        bsr.w   vec_set_rot_y
        move.w  d2,d6
        muls.w  #4,d6
        neg.w   d6
        add.w   #1050,d6
        lea     hp_falcon_verts,a0
        move.w  #hp_falcon_vcount,d7
        clr.w   d4
        move.w  #-15,d5
        bsr.w   vec_transform_hp_mesh
        lea     hp_falcon_tris,a0
        move.b  #32,d5
        bsr.w   vec_draw_gouraud_mesh

.vcv_hud:
        bsr.w   vec_draw_letterbox
        lea     vec_out_a1_0,a2
        lea     chunky_buf+10*320+44,a3
        jsr     fs2_draw_mini_text
        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        bgt.s   .ot1
        cmp.w   #120,d0
        bgt.s   .ot2
        lea     vec_out_a3_1,a4
        lea     vec_out_a3_2,a5
        bra.s   .otd
.ot2:   lea     vec_out_a2_1,a4
        lea     vec_out_a2_2,a5
        bra.s   .otd
.ot1:   lea     vec_out_a1_1,a4
        lea     vec_out_a1_2,a5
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

vec_clear_nebula:
        lea     chunky_buf,a0
        move.w  #255,d0
        moveq   #0,d1
.nb_y:  move.w  d1,d2
        sub.w   #128,d2
        bpl.s   .nb_p
        neg.w   d2
.nb_p:  lsr.w   #4,d2
        moveq   #12,d3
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
        tst.b   vec_hires_mode
        beq.s   .nb_x
        move.w  #159,d5
.nb_x:  move.l  d4,(a0)+
        dbf     d5,.nb_x
        addq.w  #1,d1
        dbf     d0,.nb_y
        rts

vec_draw_beam:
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

vec_draw_particles:
        movem.l d0-d7/a0-a2,-(sp)
        move.w  d2,vec_pt_rad
        moveq   #63,d7
        move.w  #$2b9d,d6
.pt_lp: rol.w   #5,d6
        eor.w   #$4d27,d6
        ; Wylicz pozycje 3D czasteczki wokol zrodla (wx=0, wy=-15, wz=1050)
        move.w  d6,d2
        ext.w   d2
        muls.w  vec_pt_rad,d2
        asr.l   #5,d2
        add.w   #1050,d2
        sub.w   vec_cam_z,d2
        cmp.w   #64,d2
        ble.w   .pt_nx                  ; pz <= 64 -> odrzuc

        rol.w   #3,d6
        move.w  d6,d0
        ext.w   d0
        muls.w  vec_pt_rad,d0
        asr.l   #5,d0
        sub.w   vec_cam_x,d0
        ext.l   d0
        asl.l   #8,d0
        divs.w  d2,d0
        tst.b   vec_hires_mode
        beq.s   .px3
        add.w   d0,d0
        add.w   #320,d0
        move.w  #636,d5
        bra.s   .px_c
.px3:   add.w   #160,d0
        move.w  #316,d5
.px_c:  cmp.w   #4,d0
        blt.w   .pt_nx
        cmp.w   d5,d0
        bgt.w   .pt_nx

        rol.w   #3,d6
        move.w  d6,d1
        ext.w   d1
        muls.w  vec_pt_rad,d1
        asr.l   #5,d1
        sub.w   #15,d1
        sub.w   vec_cam_y,d1
        ext.l   d1
        asl.l   #8,d1
        divs.w  d2,d1
        neg.w   d1
        add.w   #118,d1
        cmp.w   #27,d1
        blt.s   .pt_nx
        cmp.w   #210,d1
        bgt.s   .pt_nx

        ; Test w Z-Buforze 3D (iskry przelatuja przed i za statkiem!)
        moveq   #0,d3
        move.w  d1,d3
        tst.b   vec_hires_mode
        beq.s   .pm3
        mulu.w  #640,d3
        bra.s   .pm_o
.pm3:   mulu.w  #320,d3
.pm_o:  add.w   d0,d3
        lea     zbuf_3d,a1
        cmp.w   (a1,d3.l*2),d2
        bge.s   .pt_nx
        move.w  d2,(a1,d3.l*2)

        lea     chunky_buf,a0
        move.b  #94,d4
        cmp.w   #20,d7
        bge.s   .pt_c
        move.b  #255,d4
.pt_c:  move.b  d4,(a0,d3.l)
        move.b  #90,1(a0,d3.l)
.pt_nx: dbf     d7,.pt_lp
        movem.l (sp)+,d0-d7/a0-a2
        rts

vec_draw_letterbox:
        tst.b   vec_hires_mode
        bne.s   .lb_hi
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
.lb_hi: lea     chunky_buf,a0
        move.w  #26*160-1,d0
        moveq   #0,d1
.vh1:   move.l  d1,(a0)+
        dbf     d0,.vh1
        lea     chunky_buf+212*640,a0
        move.w  #44*160-1,d0
.vh2:   move.l  d1,(a0)+
        dbf     d0,.vh2
        rts

vec_draw_stars:
        tst.b   vec_hires_mode
        bne.w   vec_draw_stars_hires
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
        move.b  #58,d6
        cmp.w   #3,d5
        blo.s   .st_p
        move.b  #254,d6
.st_p:  move.b  d6,(a0,d1.l)
        cmp.w   #4,d5
        blo.s   .st_s1
        move.b  #48,1(a0,d1.l)
        move.b  #40,2(a0,d1.l)
.st_s1:
        dbf     d3,.vsl
        rts

vec_draw_stars_hires:
        lea     chunky_buf+28*640,a0
        move.w  vbl_tick+2,d2
        move.w  #179,d3
        move.w  #$3a71,d4
.hvl:   rol.w   #3,d4
        eor.w   #$5935,d4
        move.w  d4,d0
        move.w  d4,d5
        and.w   #3,d5
        addq.w  #1,d5
        move.w  d2,d1
        mulu.w  d5,d1
        lsl.w   #1,d1
        sub.w   d1,d0
        and.w   #511,d0
        add.w   #64,d0
        move.w  d4,d1
        lsr.w   #5,d1
        and.w   #127,d1
        add.w   d5,d1
        mulu.w  #640,d1
        add.w   d0,d1
        move.b  #58,d6
        cmp.w   #3,d5
        blo.s   .hsp
        move.b  #254,d6
.hsp:   move.b  d6,(a0,d1.l)
        move.b  #48,1(a0,d1.l)
        dbf     d3,.hvl
        rts


; ============================================================================
; WIRUJACE 3D ODLAMKI PANCERZA W Z-BUFORZE (vec_draw_3d_debris)
; Wejscie: d2.w = promien/czas eksplozji (1..80), d5.b = rampa koloru (np. 96)
; ============================================================================
vec_draw_3d_debris:
        movem.l d0-d7/a0-a4,-(sp)
        move.w  d2,vec_pt_rad
        move.b  d5,vec_base_col
        moveq   #15,d7                  ; 16 wirujacych trojkatnych odlamkow 3D
        move.w  #$61a3,d6

.db_lp: rol.w   #5,d6
        eor.w   #$3c91,d6
        ; Srodek odlamka w 3D (wx, wy, wz)
        move.w  d6,d2
        ext.w   d2
        muls.w  vec_pt_rad,d2
        asr.l   #5,d2
        add.w   #1020,d2
        sub.w   vec_cam_z,d2
        cmp.w   #64,d2
        ble.w   .db_nx
        move.w  d2,vec_tri_z

        rol.w   #3,d6
        move.w  d6,d0
        ext.w   d0
        muls.w  vec_pt_rad,d0
        asr.l   #5,d0
        sub.w   vec_cam_x,d0
        ext.l   d0
        asl.l   #8,d0
        divs.w  d2,d0
        tst.b   vec_hires_mode
        beq.s   .dx3
        add.w   d0,d0
        add.w   #320,d0
        bra.s   .dx_o
.dx3:   add.w   #160,d0
.dx_o:  move.w  d0,d4                   ; sx srodka odlamka

        rol.w   #3,d6
        move.w  d6,d1
        ext.w   d1
        muls.w  vec_pt_rad,d1
        asr.l   #5,d1
        sub.w   #15,d1
        sub.w   vec_cam_y,d1
        ext.l   d1
        asl.l   #8,d1
        divs.w  d2,d1
        neg.w   d1
        add.w   #118,d1                 ; sy srodka odlamka

        ; 3 wirujace wierzcholki odlamka wokol (d4, d1)
        move.w  d4,d0
        subq.w  #7,d0
        move.w  d1,d2
        addq.w  #5,d2
        move.w  d4,d3
        addq.w  #8,d3
        move.w  d1,d5
        addq.w  #3,d5
        exg     d1,d2                   ; (x0,y0) = (d0,d1)
        move.w  d3,d2
        move.w  d5,d3                   ; (x1,y1) = (d2,d3)
        subq.w  #6,d4
        subq.w  #8,d5                   ; (x2,y2) = (d4,d5)
        move.w  #$1a00,vec_vs0
        move.w  #$0c00,vec_vs1
        move.w  #$1f00,vec_vs2
        bsr.w   vec_fill_gouraud_tri

.db_nx: dbf     d7,.db_lp
        movem.l (sp)+,d0-d7/a0-a4
        rts

; ============================================================================
; UNIWERSALNY ODTWARZACZ OSI CZASU PRZERYWNIKOW (vec_play_cutscene)
; Wejscie: a0 = wskaznik na tablice ujec (Shot Table):
;   Kazdy wpis (36 bajtow):
;     +0:  dur.w (liczba klatek, 0 = koniec filmu)
;     +2:  verts_ptr.l, +6: tris_ptr.l
;     +10: ramp_col.w (32=GTVA, 96=Vane, 128=Turkus)
;     +12: z_start.w, +14: z_step.w
;     +16: yaw_start.w, +18: yaw_step.w
;     +20: pitch.w, +22: roll_step.w
;     +24: fx_flags.w (bit0=particles/debris, bit1=light_pulse)
;     +26: title_ptr.l, +30: line1_ptr.l, +34: line2_ptr.l (razem 38 bajtow)
; ============================================================================
vec_play_cutscene:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  a0,a6
        move.b  #$ff,kbd_held_raw

.shot_lp:
        move.w  (a6),d0                 ; dur
        beq.w   .cs_done
        move.w  d0,fs2_pr_timer
        clr.w   vec_shot_tick

.frm_lp:jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        bsr.w   vec_clear_nebula
        bsr.w   vec_draw_stars

        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.cs_zb: move.l  d1,(a0)+
        dbf     d0,.cs_zb

        move.w  vec_shot_tick,d4
        ; Oblicz katy obrotu Eulera XYZ
        move.w  d4,d0
        muls.w  18(a6),d0
        add.w   16(a6),d0               ; yaw
        move.w  20(a6),d1               ; pitch
        move.w  d4,d2
        muls.w  22(a6),d2               ; roll
        bsr.w   vec_set_rot_xyz

        ; Oblicz glebie Z obiektu
        move.w  d4,d6
        muls.w  14(a6),d6
        add.w   12(a6),d6

        ; Dynamiczny blysk swiatla jesli ustawiony bit 1 w fx_flags
        clr.w   vec_light_boost
        btst    #1,25(a6)
        beq.s   .no_lp
        move.w  d4,d0
        and.w   #15,d0
        asr.w   #1,d0
        move.w  d0,vec_light_boost
.no_lp:
        move.l  2(a6),a0                ; verts
        move.w  -2(a0),d7               ; vcount (zapisany przed etykieta lub w naglowku)
        clr.w   d4
        move.w  #-15,d5
        bsr.w   vec_transform_hp_mesh
        move.l  6(a6),a0                ; tris
        move.b  11(a6),d5               ; ramp_col
        bsr.w   vec_draw_gouraud_mesh

        ; Czasteczki 3D i odlamki jesli ustawiony bit 0 w fx_flags
        btst    #0,25(a6)
        beq.s   .no_fx
        move.w  vec_shot_tick,d2
        lsr.w   #1,d2
        add.w   #10,d2
        bsr.w   vec_draw_particles
        move.b  11(a6),d5
        bsr.w   vec_draw_3d_debris
.no_fx:
        clr.w   vec_light_boost
        bsr.w   vec_draw_letterbox

        move.l  26(a6),a2
        lea     chunky_buf+10*320+48,a3
        jsr     fs2_draw_mini_text
        move.l  30(a6),a2
        lea     chunky_buf+222*320+24,a3
        jsr     fs2_draw_mini_text
        move.l  34(a6),a2
        lea     chunky_buf+236*320+24,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        addq.w  #1,vec_shot_tick
        subq.w  #1,fs2_pr_timer
        ble.s   .nxt_sh

        btst    #6,CIAAPRA
        beq.s   .cs_done
        move.b  kbd_held_raw,d0
        cmp.b   #$40,d0
        beq.s   .cs_done
        cmp.b   #$45,d0
        beq.s   .cs_done
        bra.w   .frm_lp

.nxt_sh:lea     38(a6),a6
        bra.w   .shot_lp

.cs_done:
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_wait_release
        movem.l (sp)+,d0-d7/a0-a6
        rts

        ifd LANG_PL
vec_jg_txt:   dc.b "SKOK NADPRZESTRZENNY  TUNEL GTVA",0
vec_out_a1_0: dc.b "KAMPANIA VANGUARD  ZWYCIESTWO 6/6",0
vec_out_a1_1: dc.b "AKT I  ARMADA KAELENA VANE ROZBITA",0
vec_out_a1_2: dc.b "OKRET FLAGOWY SD LUCIFER ZNISZCZONY",0
vec_out_a2_1: dc.b "AKT II  SZESC SEKTOROW WYZWOLONYCH",0
vec_out_a2_2: dc.b "SZLAK NADPRZESTRZENNY GTVA OTWARTY",0
vec_out_a3_1: dc.b "AKT III  POWROT ESKADRY NA TCS AETHER",0
vec_out_a3_2: dc.b "DZIEKUJEMY ZA GRE  MISJA WYKONANA",0
        else
vec_jg_txt:   dc.b "HYPERSPACE TRANSIT  GTVA CONDUIT",0
vec_out_a1_0: dc.b "VANGUARD CAMPAIGN  VICTORY 6/6",0
vec_out_a1_1: dc.b "ACT I  KAELEN VANE ARMADA DEFEATED",0
vec_out_a1_2: dc.b "FLAGSHIP SD LUCIFER DESTROYED",0
vec_out_a2_1: dc.b "ACT II  ALL SIX SECTORS LIBERATED",0
vec_out_a2_2: dc.b "GTVA SUBSPACE CORRIDORS SECURED",0
vec_out_a3_1: dc.b "ACT III  VANGUARD RETURNS TO AETHER",0
vec_out_a3_2: dc.b "THANK YOU FOR PLAYING  MISSION DONE",0
        endif
        even

        include "hp_meshes.i"


        section vec_ctrl,data
        even
vec_cam_x:       dc.w 0
vec_cam_y:       dc.w 0
vec_cam_z:       dc.w 0
vec_light_x:     dc.w 115
vec_light_y:     dc.w 165
vec_light_z:     dc.w -155
vec_light_boost: dc.w 0
vec_pt_rad:      dc.w 16
vec_shot_tick:   dc.w 0
        section code,code

        section fastram_bss,bss
        even
hp_proj_buf:  ds.l 256
vec_tri_z:    ds.w 1
vec_vx0:      ds.w 1
vec_vy0:      ds.w 1
vec_vs0:      ds.w 1
vec_vx1:      ds.w 1
vec_vy1:      ds.w 1
vec_vs1:      ds.w 1
vec_vx2:      ds.w 1
vec_vy2:      ds.w 1
vec_vs2:      ds.w 1
vec_sl:       ds.w 1
vec_sr:       ds.w 1
vec_base_col: ds.b 1
vec_cur_col:    ds.b 1
vec_hires_mode: ds.b 1
        even
        section code,code

