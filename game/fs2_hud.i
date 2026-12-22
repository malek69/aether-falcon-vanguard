        section code,code
; ============================================================================
; AETHER FALCON: VANGUARD v2.0 - KOKPIT 3D FPP (640x480 NON-INTERLACED AGA)
; ============================================================================
fs2_draw_cockpit_hud:
        movem.l d0-d7/a0-a5,-(sp)
        tst.b   in_title_menu
        bne.w   .hud_end

        ; 1. Pelna rama owiewki kokpitu FPP (gorna belka + boczne slupki)
        lea     chunky_buf,a0
        move.w  #639,d0
.top_c: move.b  #12,(a0,d0.w)
        move.b  #22,640(a0,d0.w)
        move.b  #156,1280(a0,d0.w)
        move.b  #159,1920(a0,d0.w)
        dbf     d0,.top_c

        ; Gorny kompas kursu (Yaw) na belce owiewki (X=220..420, Y=6..14)
        lea     chunky_buf+6*640+220,a0
        move.w  #200,d0
.cmp_b: move.b  #140,(a0,d0.w)
        move.b  #140,8*640(a0,d0.w)
        dbf     d0,.cmp_b
        move.w  cam_yaw_10,d0
        and.w   #$3ff,d0
        mulu.w  #196,d0
        lsr.l   #8,d0
        lsr.l   #2,d0
        add.w   #222,d0
        lea     chunky_buf+7*640,a0
        move.b  #255,(a0,d0.w)
        move.b  #190,640(a0,d0.w)
        move.b  #255,1280(a0,d0.w)

        ; Boczne slupki kabiny z nitami
        lea     chunky_buf,a0
        moveq   #0,d1
.st_lp: move.w  d1,d0
        lsr.w   #2,d0
        move.b  #12,(a0,d0.w)
        move.b  #24,1(a0,d0.w)
        move.b  #156,2(a0,d0.w)
        move.b  #159,3(a0,d0.w)
        move.w  #636,d2
        sub.w   d0,d2
        move.b  #159,(a0,d2.w)
        move.b  #156,1(a0,d2.w)
        move.b  #24,2(a0,d2.w)
        move.b  #12,3(a0,d2.w)
        adda.w  #640,a0
        addq.w  #1,d1
        cmp.w   #310,d1
        blt.s   .st_lp

        ; 2. Wiazki laserowe FPP przy strzale skierowane idealnie w centrum wizjera (320, 155)
        tst.b   fire_held
        beq.s   .no_lz
        move.w  #105,d0
        move.w  #309,d1
        move.w  #314,d2
        move.w  #157,d3
        bsr.w   hud_draw_laser_ray
        move.w  #535,d0
        move.w  #309,d1
        move.w  #326,d2
        move.w  #157,d3
        bsr.w   hud_draw_laser_ray
.no_lz:

        ; 3. Bojowy celownik FPP wycentrowany w wizjerze (X=320, Y=155) z lukami tarcz i energii
        lea     chunky_buf+155*640+320,a0
        move.b  #158,d0
        tst.b   target_locked
        beq.s   .xh_ok
        move.b  #188,d0
        ; Zewnetrzne narozniki bojowe przy namierzeniu celu
        move.b  #190,-18*640-26(a0)
        move.b  #190,-18*640-25(a0)
        move.b  #190,-17*640-26(a0)
        move.b  #190,-18*640+25(a0)
        move.b  #190,-18*640+26(a0)
        move.b  #190,-17*640+26(a0)
        move.b  #190,18*640-26(a0)
        move.b  #190,18*640-25(a0)
        move.b  #190,17*640-26(a0)
        move.b  #190,18*640+25(a0)
        move.b  #190,18*640+26(a0)
        move.b  #190,17*640+26(a0)
.xh_ok: move.b  d0,-12*640(a0)
        move.b  d0,-11*640(a0)
        move.b  d0,11*640(a0)
        move.b  d0,12*640(a0)
        move.b  d0,-16(a0)
        move.b  d0,-15(a0)
        move.b  d0,15(a0)
        move.b  d0,16(a0)
        move.b  #255,(a0)

        ; Boczne wskazniki HUD przy celowniku: Lewy = Tarcze (cyjan), Prawy = Energia broni (zloto)
        move.w  player_shield,d2
        lsr.w   #3,d2
        cmp.w   #24,d2
        ble.s   .sh_h
        moveq   #24,d2
.sh_h:  lea     chunky_buf+167*640+284,a1
        subq.w  #1,d2
        bmi.s   .wp_h
.sh_lp: move.b  #159,(a1)
        move.b  #158,1(a1)
        suba.w  #640,a1
        dbf     d2,.sh_lp

.wp_h:  move.w  weapon_energy,d2
        lsr.w   #3,d2
        cmp.w   #24,d2
        ble.s   .wp_ok
        moveq   #24,d2
.wp_ok: lea     chunky_buf+167*640+355,a1
        subq.w  #1,d2
        bmi.s   .hm_chk
.wp_lp: move.b  #60,(a1)
        move.b  #62,1(a1)
        suba.w  #640,a1
        dbf     d2,.wp_lp

        ; Hit-marker przy trafieniu
.hm_chk:tst.w   hit_marker_timer
        ble.s   .no_hm
        subq.w  #1,hit_marker_timer
        move.b  #255,-8*640-8(a0)
        move.b  #255,-6*640-6(a0)
        move.b  #255,-8*640+8(a0)
        move.b  #255,-6*640+6(a0)
        move.b  #255,8*640-8(a0)
        move.b  #255,6*640-6(a0)
        move.b  #255,8*640+8(a0)
        move.b  #255,6*640+6(a0)
.no_hm:

        ; 4. Dolny pulpit kokpitu (Y=382..479, pelne 640 px)
        lea     chunky_buf,a5
        adda.l  #198400,a5              ; 382 * 640
        move.l  a5,a0
        move.w  #14079,d0
        move.l  #$04040404,d1
.pn_bg: move.l  d1,(a0)+
        dbf     d0,.pn_bg

        ; Gorna metaliczna listwa pulpitu
        move.l  a5,a0
        move.w  #639,d0
.pn_rm: move.b  #46,(a0,d0.w)
        move.b  #158,640(a0,d0.w)
        move.b  #128,1280(a0,d0.w)
        dbf     d0,.pn_rm

        ; 3 ekrany taktyczne MFD
        move.l  a5,a0
        adda.l  #5140,a0                ; +8*640 + 20
        move.w  #190,d0
        moveq   #82,d1
        bsr.w   hud_draw_mfd_box

        move.l  a5,a0
        adda.l  #5350,a0                ; +8*640 + 230
        move.w  #180,d0
        moveq   #82,d1
        bsr.w   hud_draw_mfd_box

        move.l  a5,a0
        adda.l  #5550,a0                ; +8*640 + 430
        move.w  #190,d0
        moveq   #82,d1
        bsr.w   hud_draw_mfd_box

        ; 5. Lewy MFD: Slupki SHD, HULL, WPN, THR
        move.w  player_shield,d2
        lsr.w   #1,d2
        move.b  #159,d3
        move.l  a5,a1
        adda.l  #33322,a1               ; +74*640 + 42
        bsr.w   hud_draw_vbar

        move.w  player_hull,d2
        lsr.w   #1,d2
        move.b  #255,d3
        move.l  a5,a1
        adda.l  #33362,a1               ; +74*640 + 82
        bsr.w   hud_draw_vbar

        move.w  weapon_energy,d2
        lsr.w   #1,d2
        move.b  #62,d3
        move.l  a5,a1
        adda.l  #33402,a1               ; +74*640 + 122
        bsr.w   hud_draw_vbar

        moveq   #0,d2
        move.b  ship_throttle,d2
        lsr.w   #1,d2
        move.b  #158,d3
        move.l  a5,a1
        adda.l  #33442,a1               ; +74*640 + 162
        bsr.w   hud_draw_vbar

        lea     hud_txt_gauges(pc),a2
        move.l  a5,a3
        adda.l  #37796,a3               ; +80*640 + 36
        bsr.w   fs2_draw_mini_text

        ; 6. Centralny MFD: Sferyczny RADAR 3D (X=320, Y=431)
        move.l  a5,a0
        adda.l  #31680,a0               ; +49*640 + 320
        move.w  #-72,d0
.rd_h:  move.b  #156,(a0,d0.w)
        addq.w  #1,d0
        cmp.w   #72,d0
        ble.s   .rd_h
        move.l  a5,a0
        adda.l  #10560,a0               ; +16*640 + 320
        moveq   #66,d0
.rd_v:  move.b  #156,(a0)
        adda.w  #640,a0
        dbf     d0,.rd_v

        lea     fs2_ships,a4
        moveq   #11,d7
.rd_lp: tst.w   24(a4)
        ble.s   .rd_nx
        move.w  (a4),d0
        asr.w   #5,d0
        cmp.w   #-68,d0
        blt.s   .rd_nx
        cmp.w   #68,d0
        bgt.s   .rd_nx
        move.w  8(a4),d1
        asr.w   #6,d1
        neg.w   d1
        cmp.w   #-30,d1
        blt.s   .rd_nx
        cmp.w   #30,d1
        bgt.s   .rd_nx
        add.w   #49,d1
        mulu.w  #640,d1
        add.w   #320,d1
        add.w   d0,d1
        move.b  #190,d2
        cmp.b   #1,29(a4)
        beq.s   .rd_pt
        move.b  #158,d2
.rd_pt: move.b  d2,(a5,d1.l)
        move.b  d2,1(a5,d1.l)
        move.b  d2,640(a5,d1.l)
.rd_nx: adda.w  #32,a4
        dbf     d7,.rd_lp

        ; 7. Prawy MFD: Zaawansowany komputer taktyczny celu
        lea     hud_txt_tac1(pc),a2
        move.l  a5,a3
        adda.l  #10044,a3
        bsr.w   fs2_draw_mini_text
        tst.b   target_locked
        beq.w   .tc_scan
        lea     hud_txt_mara(pc),a2
        cmp.b   #2,fs2_tgt_type
        blt.s   .tn_ok
        lea     hud_txt_luci(pc),a2
.tn_ok: move.l  a5,a3
        adda.l  #18364,a3
        bsr.w   fs2_draw_mini_text
        lea     hud_txt_dist(pc),a2
        move.l  a5,a3
        adda.l  #26044,a3
        bsr.w   fs2_draw_mini_text
        move.w  fs2_tgt_dist,d0
        lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        move.l  a5,a3
        adda.l  #26116,a3
        bsr.w   fs2_draw_mini_text
        move.l  a5,a0
        adda.l  #34364,a0
        move.w  #150,d0
.hb_bg: move.b  #164,(a0,d0.w)
        move.b  #164,640(a0,d0.w)
        move.b  #164,1280(a0,d0.w)
        move.b  #164,1920(a0,d0.w)
        dbf     d0,.hb_bg
        move.w  fs2_tgt_hull,d0
        cmp.w   #150,d0
        ble.s   .hb_cl
        move.w  #150,d0
.hb_cl: subq.w  #1,d0
        bmi.s   .tc_ft
.hb_fg: move.b  #188,(a0,d0.w)
        move.b  #190,640(a0,d0.w)
        move.b  #190,1280(a0,d0.w)
        move.b  #188,1920(a0,d0.w)
        dbf     d0,.hb_fg
        bra.s   .tc_ft
.tc_scan:
        lea     hud_txt_tac2(pc),a2
        move.l  a5,a3
        adda.l  #23484,a3
        bsr.w   fs2_draw_mini_text
.tc_ft: lea     hud_txt_tac4(pc),a2
        move.l  a5,a3
        adda.l  #37564,a3
        bsr.w   fs2_draw_mini_text

.hud_end:
        movem.l (sp)+,d0-d7/a0-a5
        rts

hud_draw_mfd_box:
        ; a0=top-left, d0=w, d1=h
        movem.l d0-d2/a0,-(sp)
        move.w  d0,d2
.bx_h:  move.b  #159,(a0,d2.w)
        dbf     d2,.bx_h
        move.w  d1,d2
.bx_v:  move.b  #159,(a0)
        move.b  #159,(a0,d0.w)
        adda.w  #640,a0
        dbf     d2,.bx_v
        move.w  d0,d2
.bx_b:  move.b  #159,(a0,d2.w)
        dbf     d2,.bx_b
        movem.l (sp)+,d0-d2/a0
        rts

hud_draw_vbar:
        ; a1=bottom-left, d2=height (0..54), d3=color
        movem.l d0-d3/a1,-(sp)
        cmp.w   #54,d2
        ble.s   .vb_ok
        move.w  #54,d2
.vb_ok: subq.w  #1,d2
        bmi.s   .vb_dn
.vb_lp: moveq   #15,d0
.vb_x:  move.b  d3,(a1,d0.w)
        dbf     d0,.vb_x
        suba.w  #640,a1
        dbf     d2,.vb_lp
.vb_dn: movem.l (sp)+,d0-d3/a1
        rts

hud_draw_laser_ray:
        ; d0=x0, d1=y0, d2=x1, d3=y1
        movem.l d0-d7/a0,-(sp)
        lea     chunky_buf,a0
        moveq   #31,d7
.lz_lp: move.w  d2,d4
        sub.w   d0,d4
        muls.w  d7,d4
        asr.l   #5,d4
        add.w   d0,d4
        move.w  d3,d5
        sub.w   d1,d5
        muls.w  d7,d5
        asr.l   #5,d5
        add.w   d1,d5
        mulu.w  #640,d5
        add.w   d4,d5
        move.b  #158,-1(a0,d5.l)
        move.b  #255,(a0,d5.l)
        move.b  #158,1(a0,d5.l)
        dbf     d7,.lz_lp
        movem.l (sp)+,d0-d7/a0
        rts

fs2_draw_mini_text:
        movem.l d0-d4/a0-a3,-(sp)
.ch_lp: moveq   #0,d0
        move.b  (a2)+,d0
        beq.s   .tx_dn
        cmp.b   #32,d0
        beq.s   .sp_ch
        cmp.b   #48,d0
        blt.s   .sp_ch
        cmp.b   #57,d0
        bgt.s   .chk_az
        sub.b   #22,d0
        bra.s   .gl_ok
.chk_az:sub.b   #65,d0
        bcs.s   .sp_ch
        cmp.b   #25,d0
        bhi.s   .sp_ch
.gl_ok: mulu.w  #5,d0
        lea     fs2_font5x5,a0
        add.w   d0,a0
        move.l  a3,a1
        moveq   #4,d1
.row_lp:move.b  (a0)+,d2
        moveq   #4,d3
.col_lp:btst    d3,d2
        beq.s   .no_px
        moveq   #4,d4
        sub.w   d3,d4
        move.b  #159,(a1,d4.w)
        move.b  #159,1(a1,d4.w)
.no_px: dbf     d3,.col_lp
        adda.w  #640,a1
        dbf     d1,.row_lp
.sp_ch: addq.l  #6,a3
        bra.s   .ch_lp
.tx_dn: movem.l (sp)+,d0-d4/a0-a3
        rts

hud_txt_gauges: dc.b "SHD   HULL  WPN   THR",0
hud_txt_tac1:   dc.b "AETHER FALCON MK II",0
hud_txt_tac2:   dc.b "RADAR  SKANOWANIE",0
hud_txt_tac3:   dc.b "CEL NAMIERZONY LOCK",0
hud_txt_tac4:   dc.b "FIRE LASER  SPACE BOOST",0
        even

fs2_font5x5:
        dc.b $0e,$11,$1f,$11,$11,$1e,$11,$1e,$11,$1e,$0e,$11,$10,$11,$0e,$1c,$12,$11,$12,$1c
        dc.b $1f,$10,$1e,$10,$1f,$1f,$10,$1e,$10,$10,$0e,$10,$17,$11,$0e,$11,$11,$1f,$11,$11
        dc.b $0e,$04,$04,$04,$0e,$07,$02,$02,$12,$0c,$11,$12,$1c,$12,$11,$10,$10,$10,$10,$1f
        dc.b $11,$1b,$15,$11,$11,$11,$19,$15,$13,$11,$0e,$11,$11,$11,$0e,$1e,$11,$1e,$10,$10
        dc.b $0e,$11,$15,$12,$0d,$1e,$11,$1e,$12,$11,$0f,$10,$0e,$01,$1e,$1f,$04,$04,$04,$04
        dc.b $11,$11,$11,$11,$0e,$11,$11,$11,$0a,$04,$11,$11,$15,$1b,$11,$11,$0a,$04,$0a,$11
        dc.b $11,$0a,$04,$04,$04,$1f,$02,$04,$08,$1f
        dc.b $0e,$13,$15,$19,$0e,$04,$0c,$04,$04,$0e,$1e,$01,$0e,$10,$1f,$1e,$01,$0e,$01,$1e
        dc.b $12,$12,$1f,$02,$02,$1f,$10,$1e,$01,$1e,$0e,$10,$1e,$11,$0e,$1f,$01,$02,$04,$04
        dc.b $0e,$11,$0e,$11,$0e,$0e,$11,$0f,$01,$0e
        even

fs2_u16_to_3dec:
        movem.l d0-d2/a0,-(sp)
        lea     fs2_num_buf(pc),a0
        and.l   #$ffff,d0
        divu.w  #100,d0
        add.b   #48,d0
        move.b  d0,(a0)+
        clr.w   d0
        swap    d0
        divu.w  #10,d0
        add.b   #48,d0
        move.b  d0,(a0)+
        swap    d0
        add.b   #48,d0
        move.b  d0,(a0)+
        clr.b   (a0)
        movem.l (sp)+,d0-d2/a0
        rts

fs2_num_buf:    dc.b "000",0
        even
weapon_energy:  dc.w 100
in_title_menu:  dc.b 0,0
cargo_used:     dc.b 0,0

hud_txt_mara: dc.b "CEL  SF MARA SHIVAN",0
hud_txt_luci: dc.b "CEL  SD LUCIFER FLAGOWY",0
hud_txt_dist: dc.b "DYSTANS  ",0
        even
