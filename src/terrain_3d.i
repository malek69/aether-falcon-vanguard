        section code,code
init_terrain_lut_68040:
        lea     vx_row_lut,a0
        moveq   #0,d0
        move.w  #255,d1
.rl_lp: move.l  d0,(a0)+
        add.l   #320,d0
        dbf     d1,.rl_lp
        rts

; ============================================================================
; Renderuje tlo: w kosmosie (in_space_mode=1) -> 3D pole gwiazd + mglawica;
; w atmosferze (in_space_mode=0) -> gladkie niebo 360 + wygladzone woksele 3D
; ============================================================================
render_voxel_3d:
        movem.l d0-d7/a0-a6,-(sp)
        tst.b   in_space_mode
        bne.w   render_deep_space_3d

        ; --- TRYB PLANETARNY (WYGLADZONY TEREN BEZ ARTEFAKTOW WODY) ---
        lea     chunky_buf,a1
        lea     exo_sky_360,a2
        move.w  cam_yaw(pc),d6
        asr.w   #1,d6
        and.w   #511,d6
        move.w  cam_pitch(pc),d4
        sub.w   #110,d4
        moveq   #0,d7
.sk_y:  move.w  d7,d0
        sub.w   d4,d0
        bpl.s   .sy_ok
        moveq   #0,d0
.sy_ok: cmp.w   #159,d0
        ble.s   .sy_c
        move.w  #159,d0
.sy_c:  mulu.w  #512,d0
        lea     (a2,d0.l),a3
        move.w  d6,d0
        moveq   #79,d5
.sk_x:  move.w  d0,d1
        and.w   #511,d1
        move.l  (a3,d1.w),(a1)+
        addq.w  #4,d0
        dbf     d5,.sk_x
        addq.w  #1,d7
        cmp.w   #256,d7
        blt.s   .sk_y

        lea     sin_tab,a0
        move.w  cam_yaw(pc),d0
        and.w   #255,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d4
        sub.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d5
        move.w  d4,d0
        sub.w   d5,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #4,d0
        move.l  d0,vx_rx
        move.w  d5,d1
        add.w   d4,d1
        ext.l   d1
        asl.l   #8,d1
        asl.l   #4,d1
        move.l  d1,vx_ry
        move.w  d4,d2
        add.w   d5,d2
        ext.l   d2
        asl.l   #8,d2
        asl.l   #4,d2
        sub.l   d0,d2
        asr.l   #8,d2
        move.l  d2,vx_sx
        move.w  d5,d3
        sub.w   d4,d3
        ext.l   d3
        asl.l   #8,d3
        asl.l   #4,d3
        sub.l   d1,d3
        asr.l   #8,d3
        move.l  d3,vx_sy

        lea     exo_voxel_data,a2
        lea     65536(a2),a3
        lea     chunky_buf,a4
        lea     vx_ybuf,a6
        moveq   #0,d7
.col_lp:move.w  #255,d6
        clr.w   vx_prev_h
        moveq   #4,d5                   ; Start promienia blizej dziobu statku (d5=4)
        move.l  vx_rx(pc),d0
        asr.l   #8,d0
        asr.l   #4,d0
        move.l  d0,d3
        muls.l  #4,d3
        add.l   cam_x(pc),d3
        move.l  d0,a0                   ; Krok bazowy = 1 jednostka (ultra-gladki teren blisko kamery)
        move.l  vx_ry(pc),d0
        asr.l   #8,d0
        asr.l   #4,d0
        move.l  d0,d4
        muls.l  #4,d4
        add.l   cam_y(pc),d4
        move.l  d0,a1
.ray_lp:move.l  d3,d0
        lsr.l   #8,d0
        and.w   #255,d0
        move.l  d4,d1
        lsr.l   #8,d1
        and.w   #255,d1
        lsl.w   #8,d1
        or.w    d0,d1
        and.l   #$ffff,d1
        moveq   #0,d0
        move.b  (a2,d1.l),d0
        move.b  (a3,d1.l),d2
        ; Cieniowanie stokow Comanche (roznica wysokosci h - prev_h moduluje jasnosc w rampie AGA)
        move.w  d0,d1
        sub.w   vx_prev_h(pc),d1
        move.w  d0,vx_prev_h
        cmp.b   #136,d2
        blt.s   .sl_shd
        cmp.b   #143,d2
        bgt.s   .sl_shd
        move.w  vbl_tick+2(pc),d1
        lsr.w   #3,d1
        add.w   d5,d1
        add.w   d7,d1
        and.w   #15,d1
        bne.s   .nw_fx
        move.b  #142,d2
        bra.s   .nw_fx
.sl_shd:
        asr.w   #1,d1                   ; skala nachylenia stoku
        cmp.w   #-6,d1
        bge.s   .sl_lo
        moveq   #-6,d1
.sl_lo: cmp.w   #6,d1
        ble.s   .sl_hi
        moveq   #6,d1
.sl_hi: and.w   #$ff,d2
        move.w  d2,a5
        and.w   #$e0,d2                 ; 32-kolorowa rampa barwna
        move.w  a5,d0
        and.w   #$1f,d0
        add.w   d1,d0
        bpl.s   .sr_0
        moveq   #1,d0
.sr_0:  cmp.w   #31,d0
        ble.s   .sr_1
        moveq   #31,d0
.sr_1:  or.w    d0,d2
        moveq   #0,d0
        move.w  vx_prev_h(pc),d0
.nw_fx:
        move.w  cam_alt(pc),d1
        sub.w   d0,d1
        ext.l   d1
        asl.l   #6,d1
        divs.w  d5,d1
        add.w   cam_pitch(pc),d1
        bge.s   .y_ok
        moveq   #0,d1
.y_ok:  cmp.w   d6,d1
        bge.s   .ray_nx
        cmp.w   #128,d5
        blt.s   .zf_ok
        move.b  #156,d2
.zf_ok: lea     vx_row_lut,a5
        move.w  d6,d0
        add.w   d0,d0
        add.w   d0,d0
        move.l  (a5,d0.w),d0
        lea     (a4,d0.l),a5
.dr_v:  move.b  d2,(a5)
        suba.w  #320,a5
        subq.w  #1,d6
        cmp.w   d1,d6
        bgt.s   .dr_v
.ray_nx:add.l   a0,d3
        add.l   a1,d4
        addq.w  #1,d5
        cmp.w   #36,d5
        ble.s   .st_ok
        add.l   a0,d3
        add.l   a1,d4
        addq.w  #1,d5
        cmp.w   #84,d5
        ble.s   .st_ok
        add.l   a0,d3
        add.l   a1,d4
        addq.w  #2,d5
.st_ok: cmp.w   #156,d5
        blt.w   .ray_lp
        move.w  d6,(a6)+
        addq.l  #1,a4
        move.l  vx_sx(pc),d0
        add.l   d0,vx_rx
        move.l  vx_sy(pc),d0
        add.l   d0,vx_ry
        addq.w  #1,d7
        cmp.w   #320,d7
        blt.w   .col_lp
        movem.l (sp)+,d0-d7/a0-a6
        rts

; ============================================================================
; TRYB KOSMICZNY (ELITE / PRIVATEER): Glebia kosmosu + 96 gwiazd 3D parallax
; ============================================================================
render_deep_space_3d:
        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
.sp_cl: clr.l   (a0)+
        dbf     d0,.sp_cl

        ; Cieniowana tarcza planety / gwiazdy ukladu na tle kosmosu
        move.w  #210,d4
        sub.w   cam_yaw(pc),d4
        ext.w   d4
        asl.w   #1,d4
        add.w   #160,d4                 ; center_x
        move.w  #68,d5
        add.w   user_pitch(pc),d5       ; center_y
        cmp.w   #-24,d4
        blt.w   .no_pl
        cmp.w   #344,d4
        bgt.w   .no_pl
        cmp.w   #-24,d5
        blt.w   .no_pl
        cmp.w   #185,d5
        bgt.w   .no_pl
        lea     chunky_buf,a0
        moveq   #-22,d7                 ; dy = -22..22
.pl_y:  move.w  d5,d1
        add.w   d7,d1
        cmp.w   #14,d1
        blt.s   .pl_ny
        cmp.w   #194,d1
        bgt.s   .pl_ny
        move.w  d7,d2
        muls.w  d2,d2                   ; dy^2
        move.w  #484,d3
        sub.w   d2,d3                   ; r^2 - dy^2
        ble.s   .pl_ny
        ; Przyblizony pierwiastek polowy szerokosci cieniwy (0..22)
        moveq   #0,d6
.sq_l:  addq.w  #1,d6
        move.w  d6,d0
        muls.w  d0,d0
        cmp.w   d3,d0
        ble.s   .sq_l
        subq.w  #1,d6
        mulu.w  #320,d1
        lea     (a0,d1.l),a2
        move.w  d6,d2
        neg.w   d2                      ; dx = -w..+w
.pl_x:  move.w  d4,d0
        add.w   d2,d0
        cmp.w   #4,d0
        blt.s   .pl_nx
        cmp.w   #315,d0
        bgt.s   .pl_nx
        ; Cieniowanie kuli od lewego gornego rogu (swiatlo gwiazdy)
        move.w  d2,d1
        add.w   d7,d1
        move.b  #156,d3                 ; jasna strona
        cmp.w   #-8,d1
        blt.s   .pl_px
        move.b  #152,d3                 ; polcien
        cmp.w   #8,d1
        blt.s   .pl_px
        move.b  #132,d3                 ; terminator / cien
.pl_px: move.b  d3,(a2,d0.w)
.pl_nx: addq.w  #1,d2
        cmp.w   d6,d2
        ble.s   .pl_x
.pl_ny: addq.w  #1,d7
        cmp.w   #22,d7
        ble.s   .pl_y
.no_pl:

        ; Wyczysc vx_ybuf na 255 (nic nie zaslania obiektow 3D w kosmosie)
        lea     vx_ybuf,a0
        move.w  #319,d0
        move.w  #255,d1
.yb_cl: move.w  d1,(a0)+
        dbf     d0,.yb_cl

        ; Rysuj 96 gwiazd w 3 warstwach glebi (reaguja na cam_yaw i cam_pitch)
        lea     chunky_buf,a0
        lea     space_stars_tbl(pc),a1
        move.w  cam_yaw(pc),d4
        lsl.w   #2,d4
        move.w  cam_pitch(pc),d5
        sub.w   #110,d5
        lsl.w   #2,d5
        moveq   #95,d7
.st_lp: move.w  (a1)+,d0                ; base_x (0..511)
        move.w  (a1)+,d1                ; base_y (0..255)
        move.w  (a1)+,d2                ; speed_shift (0, 1, 2)
        move.w  (a1)+,d3                ; color_idx (134, 156, 255)
        move.w  d4,d6
        asr.w   d2,d6
        add.w   d6,d0
        and.w   #511,d0
        cmp.w   #318,d0
        bgt.s   .st_nx
        move.w  d5,d6
        asr.w   d2,d6
        sub.w   d6,d1
        and.w   #255,d1
        cmp.w   #254,d1
        bgt.s   .st_nx
        mulu.w  #320,d1
        add.w   d0,d1
        move.b  d3,(a0,d1.l)
        tst.w   d2
        bne.s   .st_nx
        move.b  #156,1(a0,d1.l)         ; Najblizsze gwiazdy maja jasniejszy rdzen 2px
.st_nx: dbf     d7,.st_lp

        ; Pedzacy pyl gwiezdny 3D (smugi predkosci reagujace na ciag i dopalacz!)
        move.w  ship_speed_val(pc),d6
        ble.w   .sp_dn
        lea     chunky_buf,a0
        lea     sin_tab,a1
        move.w  vbl_tick+2(pc),d4
        mulu.w  d6,d4
        moveq   #23,d7
.du_lp: move.w  d7,d0
        mulu.w  #11,d0
        and.w   #255,d0
        add.w   d0,d0
        move.w  (a1,d0.w),d1            ; cos
        sub.w   #128,d0
        and.w   #510,d0
        move.w  (a1,d0.w),d2            ; sin
        move.w  d7,d3
        lsl.w   #3,d3
        add.w   d4,d3
        and.w   #127,d3
        addq.w  #8,d3                   ; promien od centrum (8..135)
        muls.w  d3,d1
        asr.l   #7,d1
        add.w   #160,d1
        cmp.w   #4,d1
        blt.s   .du_nx
        cmp.w   #315,d1
        bgt.s   .du_nx
        muls.w  d3,d2
        asr.l   #7,d2
        add.w   #116,d2
        cmp.w   #4,d2
        blt.s   .du_nx
        cmp.w   #192,d2
        bgt.s   .du_nx
        mulu.w  #320,d2
        add.w   d1,d2
        move.b  #156,(a0,d2.l)
        cmp.w   #64,d3
        blt.s   .du_nx
        move.b  #255,1(a0,d2.l)
.du_nx: dbf     d7,.du_lp
.sp_dn: movem.l (sp)+,d0-d7/a0-a6
        rts

        even
space_stars_tbl:
        ; 96 deterministycznych gwiazd: x, y, shift(0..2), color
        dc.w  23, 18,0,255, 114, 42,1,190, 289, 12,2,134, 412, 88,0,255
        dc.w  67,134,1,159, 198,201,2,134, 345, 55,0,255, 488,176,1,156
        dc.w  12, 95,2,134, 156, 24,0,255, 267,148,1,156, 390,220,2,134
        dc.w  84,210,0,255, 221, 67,1,156, 311,112,2,134, 455, 34,0,255
        dc.w  45, 51,1,156, 178,185,2,134, 299,235,0,255, 432,129,1,156
        dc.w  99, 14,2,134, 244, 92,0,255, 376,164,1,156, 501,241,2,134
        dc.w  31,162,0,255, 139,119,1,156, 258, 39,2,134, 404,195,0,255
        dc.w  76, 78,1,156, 209,244,2,134, 332, 19,0,255, 469, 83,1,156
        dc.w  18,228,2,134, 165, 58,0,255, 281,173,1,156, 419, 11,2,134
        dc.w  92,145,0,255, 233, 29,1,156, 358,208,2,134, 492,107,0,255
        dc.w  54, 89,1,156, 187,152,2,134, 319, 74,0,255, 447,219,1,156
        dc.w  108,197,2,134, 251,131,0,255, 384, 46,1,156, 507,158,2,134
        dc.w  39, 33,0,255, 148,215,1,156, 273, 98,2,134, 426,171,0,255
        dc.w  81,116,1,156, 216, 17,2,134, 349,139,0,255, 478,233,1,156
        dc.w  15,181,2,134, 172, 84,0,255, 294,212,1,156, 439, 61,2,134
        dc.w  103, 47,0,255, 239,169,1,156, 366, 27,2,134, 496,142,0,255
        dc.w  61,239,1,156, 193,104,2,134, 325,188,0,255, 461, 15,1,156
        dc.w  27, 71,2,134, 159,138,0,255, 285, 53,1,156, 415,248,2,134
        dc.w  88,179,0,255, 227,223,1,156, 353, 86,2,134, 483, 49,0,255
        dc.w  49,124,1,156, 181, 36,2,134, 306,159,0,255, 443,191,1,156
        dc.w  111, 69,2,134, 248,198,0,255, 379,115,1,156, 504, 22,2,134
        dc.w  35,204,0,255, 144, 96,1,156, 269,246,2,134, 408,136,0,255
        dc.w  72, 19,1,156, 204,161,2,134, 338, 63,0,255, 474,184,1,156
        dc.w  21,149,2,134, 169,231,0,255, 291,122,1,156, 435, 94,2,134

in_space_mode:  dc.b 1
current_system: dc.b 0
cam_pitch:      dc.w 110
        section fastram_bss,bss
vx_row_lut:     ds.l 256
        section code,code

        even
vx_prev_h: dc.w 0

; ============================================================================
; Filmowe przejscie przez stratosfere pod klawiszem [P] (Orbita <-> Planeta)
; ============================================================================
exo_play_stratosphere_transition:
        movem.l d0-d7/a0-a5,-(sp)
        jsr     exo_play_sfx_dock
        tst.b   in_space_mode
        beq.w   .to_orbit

        ; --- ZEJSCE Z ORBITY W ATMOSFERE (56 klatek) ---
        moveq   #0,d7                   ; klatka 0..55
.dn_lp: move.w  d7,-(sp)
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        cmp.w   #26,d7
        bge.w   .dn_vox

        ; Faza 1 (0..25): Wejscie w stratosfere — gradient nieba + plazma ablacyjna na owiewce
        lea     chunky_buf,a0
        move.w  d7,d0
        lsr.w   #1,d0
        add.w   #128,d0                 ; 128..140 (granat -> blekit)
        move.b  d0,d1
        lsl.w   #8,d1
        move.b  d0,d1
        move.w  d1,d2
        swap    d1
        move.w  d2,d1
        move.w  #(320*200/4)-1,d3
.dn_bg: move.l  d1,(a0)+
        dbf     d3,.dn_bg

        ; Pędzace w gore smugi ognistej plazmy tarcia atmosferycznego (kolory 176, 184, 188, 255)
        lea     chunky_buf,a0
        moveq   #27,d6
.pl_s:  move.w  d6,d0
        mulu.w  #11,d0
        addq.w  #8,d0
        and.w   #319,d0                 ; X smugi
        move.w  d6,d1
        mulu.w  #19,d1
        move.w  d7,d2
        mulu.w  #13,d2
        sub.w   d2,d1
        and.w   #127,d1
        add.w   #22,d1                  ; Y = 22..149
        mulu.w  #320,d1
        add.w   d0,d1
        move.w  #$bcbc,(a0,d1.l)
        move.w  #$ffff,320(a0,d1.l)
        move.w  #$ffff,640(a0,d1.l)
        move.w  #$b8b8,960(a0,d1.l)
        move.w  #$b0b0,1280(a0,d1.l)
        dbf     d6,.pl_s
        bra.s   .dn_hud

.dn_vox:
        ; Faza 2 (26..55): Przebicie chmur i opadanie z pulapu 245 -> 145 nad teren wokselski
        clr.b   in_space_mode
        move.w  #55,d0
        sub.w   d7,d0
        mulu.w  #3,d0
        add.w   #145,d0
        move.w  d0,cam_alt
        move.w  d7,d1
        sub.w   #26,d1
        lsr.w   #1,d1
        add.w   #96,d1
        move.w  d1,cam_pitch
        addq.l  #1,cam_x
        jsr     render_voxel_3d

.dn_hud:
        jsr     exo_draw_hud_and_radar
        jsr     exo_draw_ship_and_hud
        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga
        move.w  (sp)+,d7
        addq.w  #1,d7
        cmp.w   #56,d7
        blt.w   .dn_lp
        clr.b   in_space_mode
        move.w  #145,cam_alt
        move.w  #112,cam_pitch
        bra.w   .st_done

        ; --- WZLOT Z PLANETY NA ORBITE (56 klatek) ---
.to_orbit:
        moveq   #0,d7
.up_lp: move.w  d7,-(sp)
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        cmp.w   #28,d7
        bge.s   .up_spc

        ; Faza 1 (0..27): Gwałtowne wznoszenie nad terenem (cam_alt 145 -> 255)
        move.w  d7,d0
        lsl.w   #2,d0
        add.w   #145,d0
        move.w  d0,cam_alt
        addq.l  #1,cam_x
        jsr     render_voxel_3d
        bra.w   .up_hud

.up_spc:
        ; Faza 2 (28..55): Wyjscie ze stratosfery w czern kosmosu + smugi pedzace w dol
        move.b  #1,in_space_mode
        lea     chunky_buf,a0
        move.w  #55,d0
        sub.w   d7,d0
        lsr.w   #1,d0
        add.w   #128,d0                 ; blekit -> granat -> czern
        cmp.w   #30,d7
        blt.s   .up_c
        cmp.w   #50,d7
        ble.s   .up_c
        moveq   #0,d0
.up_c:  move.b  d0,d1
        lsl.w   #8,d1
        move.b  d0,d1
        move.w  d1,d2
        swap    d1
        move.w  d2,d1
        move.w  #(320*200/4)-1,d3
.up_bg: move.l  d1,(a0)+
        dbf     d3,.up_bg

        lea     chunky_buf,a0
        moveq   #27,d6
.up_s:  move.w  d6,d0
        mulu.w  #11,d0
        addq.w  #8,d0
        and.w   #319,d0
        move.w  d6,d1
        mulu.w  #19,d1
        move.w  d7,d2
        mulu.w  #13,d2
        add.w   d2,d1
        and.w   #127,d1
        add.w   #22,d1
        mulu.w  #320,d1
        add.w   d0,d1
        move.b  #156,(a0,d1.l)
        move.b  #255,320(a0,d1.l)
        move.b  #158,640(a0,d1.l)
        dbf     d6,.up_s

.up_hud:
        jsr     exo_draw_hud_and_radar
        jsr     exo_draw_ship_and_hud
        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga
        move.w  (sp)+,d7
        addq.w  #1,d7
        cmp.w   #56,d7
        blt.w   .up_lp
        move.b  #1,in_space_mode

.st_done:
        movem.l (sp)+,d0-d7/a0-a5
        rts

        even
strato_req: dc.b 0,0
