        section code,code
; ============================================================================
; AETHER FALCON: VANGUARD v0.3 - KOKPIT FPP (ELITE / FRONTIER / PRIVATEER)
; ============================================================================
exo_draw_ship_and_hud:
        movem.l d0-d7/a0-a5,-(sp)
        jsr     vec3d_clear_zbuf_fast
        clr.w   cam_ox
        clr.w   cam_oy
        move.w  #-150,cam_oz
        clr.w   cam_sin
        move.w  #256,cam_cos
        clr.b   cam_3d_active
        tst.b   in_title_menu
        bne.w   .hud_end

        ; 1. Celownik bojowy FPP na szybie kokpitu (X=160, Y=116)
        lea     chunky_buf,a0
        move.b  #158,d0                 ; Domyslny turkusowy celownik HUD
        tst.b   target_locked
        beq.s   .xh_dr
        move.b  #188,d0                 ; Czerwony lock-on!
        move.b  #190,108*320+150(a0)
        move.b  #190,108*320+151(a0)
        move.b  #190,109*320+150(a0)
        move.b  #190,108*320+169(a0)
        move.b  #190,108*320+170(a0)
        move.b  #190,109*320+170(a0)
        move.b  #190,124*320+150(a0)
        move.b  #190,124*320+151(a0)
        move.b  #190,123*320+150(a0)
        move.b  #190,124*320+169(a0)
        move.b  #190,124*320+170(a0)
        move.b  #190,123*320+170(a0)
.xh_dr: move.b  d0,111*320+160(a0)
        move.b  d0,112*320+160(a0)
        move.b  d0,120*320+160(a0)
        move.b  d0,121*320+160(a0)
        move.b  d0,116*320+153(a0)
        move.b  d0,116*320+154(a0)
        move.b  d0,116*320+166(a0)
        move.b  d0,116*320+167(a0)
        move.b  #255,116*320+160(a0)
        ; Wskaznik wirtualnego wolantu myszy (Freelancer / Privateer flight cursor)
        move.w  mouse_x(pc),d2
        cmp.w   #28,d2
        blt.s   .no_fc
        cmp.w   #292,d2
        bgt.s   .no_fc
        move.w  mouse_y(pc),d3
        cmp.w   #18,d3
        blt.s   .no_fc
        cmp.w   #190,d3
        bgt.s   .no_fc
        mulu.w  #320,d3
        add.w   d2,d3
        move.b  #255,(a0,d3.l)
        move.b  #190,-1(a0,d3.l)
        move.b  #190,1(a0,d3.l)
        move.b  #190,-320(a0,d3.l)
        move.b  #190,320(a0,d3.l)
        move.w  mouse_x(pc),d2
        add.w   #160,d2
        asr.w   #1,d2
        move.w  mouse_y(pc),d3
        add.w   #116,d3
        asr.w   #1,d3
        mulu.w  #320,d3
        add.w   d2,d3
        move.b  #158,(a0,d3.l)
.no_fc:
        ; Nowoczesny Hit-Marker (4 ukosne ramiona przy trafieniu celu)
        tst.w   hit_marker_timer
        beq.s   .no_hm
        subq.w  #1,hit_marker_timer
        move.b  #255,110*320+154(a0)
        move.b  #190,111*320+155(a0)
        move.b  #255,112*320+156(a0)
        move.b  #255,110*320+166(a0)
        move.b  #190,111*320+165(a0)
        move.b  #255,112*320+164(a0)
        move.b  #255,122*320+154(a0)
        move.b  #190,121*320+155(a0)
        move.b  #255,120*320+156(a0)
        move.b  #255,122*320+166(a0)
        move.b  #190,121*320+165(a0)
        move.b  #255,120*320+164(a0)
.no_hm:

        ; 2. Podwojne wiazki laserowe FPP z dolnych burt kokpitu przy strzale
        tst.b   fire_held
        beq.s   .no_fpp_lz
        bsr.w   cockpit_draw_twin_lasers
.no_fpp_lz:

        ; 3. Boczne slupki owiewki kokpitu (lewy i prawy skos)
        bsr.w   cockpit_draw_canopy_struts

        ; 4. Dolny panel przyrzadow kokpitu (Y=196..255)
        lea     chunky_buf+196*320,a0
        moveq   #59,d7
.cp_bg: moveq   #79,d6
.cp_bx: move.l  #$80808080,(a0)+        ; Ciemny grafit kokpitu (kolor 128)
        dbf     d6,.cp_bx
        dbf     d7,.cp_bg

        ; Metaliczna gorna krawedz kokpitu z podswietleniem (Y=196..198)
        lea     chunky_buf+196*320,a0
        move.w  #319,d6
.cp_rim:move.b  #152,(a0,d6.w)
        move.b  #158,320(a0,d6.w)
        move.b  #132,640(a0,d6.w)
        dbf     d6,.cp_rim

        ; 5. Lewy blok przyrzadow: TARCZA (SHD), ENERGIA BRONI (WPN), CIAG (THR)
        bsr.w   cockpit_draw_left_gauges

        ; 6. Centralny eliptyczny RADAR 3D ze slupkami wysokosci (X=160, Y=226)
        bsr.w   cockpit_draw_3d_radar

        ; 7. Prawy blok przyrzadow: PALIWO, LADOWNIA, TRYB ORBITA/PLANETA
        bsr.w   cockpit_draw_right_telemetry

.hud_end:
        movem.l (sp)+,d0-d7/a0-a5
        rts

; ============================================================================
; Slupki owiewki kokpitu (nadaja perspektywe kabiny pilota FPP)
; ============================================================================
cockpit_draw_canopy_struts:
        ; Gorna rama owiewki kokpitu (Y=14..17) z metalicznym refleksem
        lea     chunky_buf+6*320+16,a0
        move.w  #287,d6
.tp_rm: move.b  #130,(a0,d6.w)
        move.b  #152,320(a0,d6.w)
        move.b  #158,640(a0,d6.w)
        dbf     d6,.tp_rm

        ; Boczne wielowarstwowe slupki owiewki z nitami konstrukcyjnymi
        lea     chunky_buf+13*320,a0
        moveq   #0,d7
.st_lp: move.w  d7,d0
        lsr.w   #3,d0
        addq.w  #4,d0
        move.b  #128,-1(a0,d0.w)
        move.b  #132,(a0,d0.w)
        move.b  #152,1(a0,d0.w)
        move.b  #158,2(a0,d0.w)
        move.b  #130,3(a0,d0.w)
        move.w  #319,d1
        sub.w   d0,d1
        move.b  #130,-3(a0,d1.w)
        move.b  #158,-2(a0,d1.w)
        move.b  #152,-1(a0,d1.w)
        move.b  #132,(a0,d1.w)
        move.b  #128,1(a0,d1.w)
        ; Co 24 linie dodaj zloty nit / wskaznik na slupku
        move.w  d7,d2
        and.w   #31,d2
        bne.s   .no_rv
        move.b  #190,1(a0,d0.w)
        move.b  #190,-1(a0,d1.w)
.no_rv: adda.w  #320,a0
        addq.w  #1,d7
        cmp.w   #180,d7
        blt.s   .st_lp

        ; Frezowane ramki monitorow MFD na dolnej konsoli (lewy i prawy panel)
        lea     chunky_buf,a0
        moveq   #71,d6
.mf_h:  move.b  #152,201*320+8(a0,d6.w)
        move.b  #134,251*320+8(a0,d6.w)
        move.b  #152,201*320+214(a0,d6.w)
        move.b  #134,251*320+214(a0,d6.w)
        dbf     d6,.mf_h
        ; Rozblysk dopalacza na krawedziach kokpitu przy wcisnietej Spacji
        tst.b   boost_held
        beq.s   .no_bg
        move.b  #190,195*320+28(a0)
        move.b  #255,195*320+29(a0)
        move.b  #255,195*320+290(a0)
        move.b  #190,195*320+291(a0)
.no_bg: rts

; ============================================================================
; Podwojne wiazki laserowe z dolnych dzialek kokpitu do punktu celowania
; ============================================================================
cockpit_draw_twin_lasers:
        lea     chunky_buf+194*320,a0
        move.b  #255,46(a0)
        move.b  #190,45(a0)
        move.b  #190,47(a0)
        move.b  #255,320+46(a0)
        move.b  #255,274(a0)
        move.b  #190,273(a0)
        move.b  #190,275(a0)
        move.b  #255,320+274(a0)
        move.w  target_aim_x(pc),d4
        move.w  target_aim_y(pc),d5
        moveq   #15,d3
.lz_lp: move.w  #16,d0
        sub.w   d3,d0
        ; Y = 196 + (d5 - 196) * d0 / 16
        move.w  d5,d2
        sub.w   #196,d2
        muls.w  d0,d2
        asr.w   #4,d2
        add.w   #196,d2
        mulu.w  #320,d2
        lea     chunky_buf,a0
        add.l   d2,a0
        ; Lewy laser z X=46 -> d4
        move.w  d4,d2
        sub.w   #46,d2
        muls.w  d0,d2
        asr.w   #4,d2
        add.w   #46,d2
        move.b  #159,-1(a0,d2.w)
        move.b  #255,(a0,d2.w)
        move.b  #159,1(a0,d2.w)
        ; Prawy laser z X=274 -> d4
        move.w  d4,d2
        sub.w   #274,d2
        muls.w  d0,d2
        asr.w   #4,d2
        add.w   #274,d2
        move.b  #159,-1(a0,d2.w)
        move.b  #255,(a0,d2.w)
        move.b  #159,1(a0,d2.w)
        dbf     d3,.lz_lp
        rts

; ============================================================================
; Lewy panel przyrzadow: TARCZA (X=14..23), ENERGIA (X=30..39), CIAG (X=46..55)
; ============================================================================
cockpit_draw_left_gauges:
        ; Pasek Tarczy (SHD)
        move.w  player_shield(pc),d3
        move.b  #159,d4
        cmp.w   #30,d3
        bge.s   .sh_c
        move.b  #188,d4
.sh_c:  lea     chunky_buf+206*320+14,a1
        bsr.s   .draw_vbar

        ; Pasek Energii Broni (WPN)
        move.w  weapon_energy(pc),d3
        move.b  #190,d4
        lea     chunky_buf+206*320+38,a1
        bsr.s   .draw_vbar

        ; Pasek Przepustnicy (THR 0..4 -> 0..100%)
        moveq   #0,d3
        move.b  ship_throttle(pc),d3
        mulu.w  #25,d3
        move.b  #156,d4
        tst.b   boost_held
        beq.s   .th_c
        moveq   #100,d3
        move.b  #255,d4
.th_c:  lea     chunky_buf+206*320+62,a1
        bsr.s   .draw_vbar

        ; Etykiety pod slupkami (Y=246)
        lea     lbl_shd(pc),a2
        lea     chunky_buf+244*320+10,a3
        jsr     exo_hud_str
        lea     lbl_wpn(pc),a2
        lea     chunky_buf+244*320+34,a3
        jsr     exo_hud_str
        lea     lbl_thr(pc),a2
        lea     chunky_buf+244*320+58,a3
        jsr     exo_hud_str
        rts

.draw_vbar:
        ; a1 = lewy gorny rog ramki (8x36), d3 = wartosc 0..100, d4 = kolor
        move.l  a1,a2
        moveq   #35,d1
.vb_bg: moveq   #7,d0
.vb_bx: move.b  #130,(a2,d0.w)
        dbf     d0,.vb_bx
        adda.w  #320,a2
        dbf     d1,.vb_bg
        tst.w   d3
        ble.s   .vb_dn
        cmp.w   #100,d3
        ble.s   .vb_sc
        moveq   #100,d3
.vb_sc: mulu.w  #34,d3
        divu.w  #100,d3
        subq.w  #1,d3
        blt.s   .vb_dn
        adda.w  #34*320+1,a1
.vb_fl: move.b  d4,(a1)
        move.b  d4,1(a1)
        move.b  d4,2(a1)
        move.b  d4,3(a1)
        move.b  d4,4(a1)
        move.b  d4,5(a1)
        suba.w  #320,a1
        dbf     d3,.vb_fl
.vb_dn: rts

; ============================================================================
; Centralny eliptyczny RADAR 3D ze slupkami wysokosci (X=112..208, Y=201..251)
; ============================================================================
cockpit_draw_3d_radar:
        lea     chunky_buf+201*320+112,a0
        moveq   #50,d7
.rd_bg: moveq   #95,d6
.rd_bx: move.b  #130,(a0,d6.w)
        dbf     d6,.rd_bx
        adda.w  #320,a0
        dbf     d7,.rd_bg

        ; Ramka i osie celownicze radaru 3D (centrum 160, 226)
        lea     chunky_buf,a0
        moveq   #95,d6
.rd_h:  move.b  #158,201*320+112(a0,d6.w)
        move.b  #158,251*320+112(a0,d6.w)
        move.b  #134,226*320+112(a0,d6.w)
        dbf     d6,.rd_h
        moveq   #49,d6
        lea     201*320+160(a0),a1
.rd_v:  move.b  #134,(a1)
        adda.w  #320,a1
        dbf     d6,.rd_v
        move.b  #255,226*320+160(a0)    ; Statek gracza w centrum radaru

        ; Rysuj obiekty na radarze 3D ze slupkiem wysokosci (bases=190, crystals=159, drones=188)
        lea     sin_tab,a1
        move.w  cam_yaw(pc),d2
        and.w   #255,d2
        add.w   d2,d2
        move.w  (a1,d2.w),d3            ; fwd_x
        sub.w   #128,d2
        and.w   #510,d2
        move.w  (a1,d2.w),d4            ; fwd_y

        lea     exo_bases(pc),a2
        moveq   #7,d7
.r3_b:  move.b  #190,d6                 ; Zlote stacje / porty
        moveq   #4,d5                   ; slupek wysokosci +4
        bsr.s   .plot_3d_blip
        addq.l  #6,a2
        dbf     d7,.r3_b

        lea     exo_crystals(pc),a2
        moveq   #7,d7
.r3_c:  tst.b   4(a2)
        bne.s   .r3_cn
        move.b  #159,d6                 ; Cyjanowe bramy / zasoby
        moveq   #2,d5
        bsr.s   .plot_3d_blip
.r3_cn: addq.l  #6,a2
        dbf     d7,.r3_c

        lea     exo_drones(pc),a2
        moveq   #7,d7
.r3_d:  tst.b   4(a2)
        bne.s   .r3_dn
        move.b  #188,d6                 ; Czerwoni piraci
        moveq   #-4,d5                  ; slupek wysokosci -4
        bsr.s   .plot_3d_blip
.r3_dn: addq.l  #6,a2
        dbf     d7,.r3_d
        rts

.plot_3d_blip:
        ; a2 = ptr (x.w, y.w), d3=fwd_x, d4=fwd_y, d5=alt_stick, d6=color
        movem.l d3-d7,-(sp)
        move.w  (a2),d0
        moveq   #0,d1
        move.b  cam_x+2(pc),d1
        sub.w   d1,d0
        ext.w   d0
        move.w  2(a2),d1
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        sub.w   d2,d1
        ext.w   d1
        ; forward = (dx*fwd_x + dy*fwd_y)>>8, right = (dy*fwd_x - dx*fwd_y)>>8
        move.w  d0,d7
        muls.w  d3,d7
        move.w  d1,d2
        muls.w  d4,d2
        add.l   d2,d7
        asr.l   #8,d7                   ; forward (-128..127)
        muls.w  d3,d1
        muls.w  d4,d0
        sub.l   d0,d1
        asr.l   #8,d1                   ; right (-128..127)
        ; Skala elipsy radaru 3D: X = 160 + right/3 (-42..+42), Y = 226 - forward/6 (-20..+20)
        divs.w  #3,d1
        cmp.w   #-43,d1
        bge.s   .bx1
        move.w  #-43,d1
.bx1:   cmp.w   #43,d1
        ble.s   .bx2
        move.w  #43,d1
.bx2:   asr.w   #3,d7
        neg.w   d7
        cmp.w   #-18,d7
        bge.s   .by1
        move.w  #-18,d7
.by1:   cmp.w   #18,d7
        ble.s   .by2
        move.w  #18,d7
.by2:   add.w   #160,d1
        add.w   #226,d7
        mulu.w  #320,d7
        add.w   d1,d7
        ; Punkt bazowy na siatce + slupek wysokosci (d5)
        move.b  #134,(a0,d7.l)
        move.w  d5,d2
        muls.w  #320,d2
        sub.l   d2,d7
        move.b  d6,(a0,d7.l)
        move.b  d6,1(a0,d7.l)
        movem.l (sp)+,d3-d7
        rts

; ============================================================================
; Prawy panel telemetrii: PALIWO, LADOWNIA, UKLAD GWIEZDNY
; ============================================================================
cockpit_draw_right_telemetry:
        ; Nazwa ukladu gwiezdnego (Y=206, X=218)
        moveq   #0,d0
        move.b  current_system(pc),d0
        and.w   #7,d0
        lsl.w   #2,d0
        lea     sys_names_tbl(pc),a1
        move.l  (a1,d0.w),a2
        lea     chunky_buf+206*320+218,a3
        jsr     exo_hud_str

        ; Ladownia: CRG XX/YY T (Y=220, X=218)
        lea     lbl_crg(pc),a2
        lea     chunky_buf+220*320+218,a3
        jsr     exo_hud_str
        moveq   #0,d2
        move.b  cargo_used(pc),d2
        bsr.s   .pr_2d
        move.b  #"/",d0
        jsr     exo_hud_chr
        moveq   #0,d2
        move.b  cargo_cap(pc),d2
        bsr.s   .pr_2d

        ; Paliwo skokowe: FUEL XXX% (Y=234, X=218)
        lea     lbl_fuel(pc),a2
        lea     chunky_buf+234*320+218,a3
        jsr     exo_hud_str
        move.w  ship_fuel(pc),d2
        divu.w  #100,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     exo_hud_chr
        swap    d2
        and.l   #$ffff,d2
        bsr.s   .pr_2d

        ; Tryb lotu: [P] ORBIT / PLANET (Y=246, X=218)
        lea     lbl_orb(pc),a2
        tst.b   in_space_mode
        bne.s   .md_p
        lea     lbl_pln(pc),a2
.md_p:  lea     chunky_buf+244*320+218,a3
        jsr     exo_hud_str
        rts

.pr_2d: divu.w  #10,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     exo_hud_chr
        swap    d2
        move.b  d2,d0
        add.b   #"0",d0
        jmp     exo_hud_chr

in_title_menu:  dc.b 0,0
weapon_energy:  dc.w 100
ship_fuel:      dc.w 100
cargo_used:     dc.b 2
cargo_cap:      dc.b 8
        even
sys_names_tbl:
        dc.l sys_n0,sys_n1,sys_n2,sys_n3,sys_n4,sys_n5,sys_n0,sys_n0
sys_n0: dc.b "SOLIS PRIME",0
sys_n1: dc.b "KHARAK-IV",0
sys_n2: dc.b "VESPERS BELT",0
sys_n3: dc.b "GLACIES-9",0
sys_n4: dc.b "AETHER-OCEAN",0
sys_n5: dc.b "TARTARUS",0
lbl_shd:  dc.b "SHD",0
lbl_wpn:  dc.b "WPN",0
lbl_thr:  dc.b "THR",0
lbl_crg:  dc.b "CRG:",0
lbl_fuel: dc.b "FUEL:",0
        IFD LANG_PL
lbl_orb:  dc.b "[P] ORBITA",0
lbl_pln:  dc.b "[P] PLANETA",0
        ELSE
lbl_orb:  dc.b "[P] ORBIT",0
lbl_pln:  dc.b "[P] PLANET",0
        ENDC
        even

        even
exo_tex_solid:
        dc.b 132,132,132,132,132,132,132,132,132,132,132,132,132,132,132,132
        dc.b 132,132,132,132,132,132,132,132,132,132,132,132,132,132,132,132
        dc.b 132,156,156,156,156,156,156,156,156,156,156,156,156,156,156,132
        dc.b 156,156,156,156,156,156,156,156,156,156,156,156,156,156,156,132
        dc.b 132,156,150,255,150,152,150,152,150,152,150,152,150,255,150,132
        dc.b 156,152,255,152,150,152,150,152,150,152,150,152,150,255,150,132
        dc.b 132,156,152,150,152,150,152,150,152,150,152,150,152,150,152,132
        dc.b 156,150,152,150,152,150,152,150,152,150,152,150,152,150,152,132
        dc.b 132,156,150,152,150,152,150,152,150,152,150,152,150,152,150,132
        dc.b 156,152,150,152,150,152,150,152,150,152,150,152,150,152,150,132
        dc.b 132,156,152,150,152,150,152,150,152,150,152,150,152,150,152,132
        dc.b 156,150,152,150,152,150,152,150,152,150,152,150,152,150,152,132
        dc.b 132,156,150,152,150,152,150,152,150,152,150,152,150,152,150,132
        dc.b 156,152,150,152,150,152,150,152,150,152,150,152,150,152,150,132
        dc.b 132,156,152,150,152,150,152,150,152,150,152,150,152,150,152,132
        dc.b 156,150,152,150,152,150,152,150,152,150,152,150,152,150,152,132
        dc.b 132,156,150,152,150,152,150,152,150,152,150,152,150,152,150,132
        dc.b 156,152,150,152,150,152,150,152,150,152,150,152,150,152,150,132
        dc.b 132,156,152,255,152,150,152,150,152,150,152,150,152,255,152,132
        dc.b 156,150,255,150,152,150,152,150,152,150,152,150,152,255,152,132
        dc.b 132,156,150,152,150,152,150,152,150,152,150,152,150,152,150,132
        dc.b 156,152,150,152,150,152,150,152,150,152,150,152,150,152,150,132
        dc.b 132,132,132,132,132,132,132,132,132,132,132,132,132,132,132,132
        dc.b 132,132,132,132,132,132,132,132,132,132,132,132,132,132,132,132
        dc.b 132,132,132,132,132,132,132,132,132,132,132,132,132,132,132,132
        dc.b 132,132,132,132,132,132,132,132,132,132,132,132,132,132,132,132
        dc.b 132,255,190,190,132,255,190,190,132,255,190,190,132,255,190,190
        dc.b 132,255,190,190,132,255,190,190,132,255,190,190,132,255,190,190
        dc.b 132,190,190,190,132,190,190,190,132,190,190,190,132,190,190,190
        dc.b 132,190,190,190,132,190,190,190,132,190,190,190,132,190,190,190
        dc.b 132,190,190,190,132,190,190,190,132,190,190,190,132,190,190,190
        dc.b 132,190,190,190,132,190,190,190,132,190,190,190,132,190,190,190
        dc.b 130,130,130,130,130,130,130,130,130,130,130,130,130,130,130,130
        dc.b 130,130,130,130,130,130,130,130,130,130,130,130,130,130,130,130
        dc.b 130,255,255,130,130,255,255,130,130,255,255,130,130,255,255,130
        dc.b 130,255,255,130,130,255,255,130,130,255,255,130,130,255,255,130
        dc.b 130,255,255,130,130,255,255,130,130,255,255,130,130,255,255,130
        dc.b 130,255,255,130,130,255,255,130,130,255,255,130,130,255,255,130
        dc.b 130,130,130,130,130,130,130,130,130,130,130,130,130,130,130,130
        dc.b 130,130,130,130,130,130,130,130,130,130,130,130,130,130,130,130
        dc.b 255,158,159,159,158,158,255,159,158,158,159,159,255,158,159,159
        dc.b 158,158,255,159,158,158,159,159,255,158,159,159,158,158,255,159
        dc.b 158,158,159,159,158,255,159,159,158,158,159,255,158,158,159,159
        dc.b 158,255,159,159,158,158,159,255,158,158,159,159,158,255,159,159
        dc.b 159,159,158,158,255,159,158,158,159,159,255,158,159,159,158,158
        dc.b 255,159,158,158,159,159,255,158,159,159,158,158,255,159,158,158
        dc.b 159,159,158,255,159,159,158,158,159,255,158,158,159,159,158,255
        dc.b 159,159,158,158,159,255,158,158,159,159,158,255,159,159,158,158
        dc.b 158,158,255,159,158,158,159,159,255,158,159,159,158,158,255,159
        dc.b 158,158,159,159,255,158,159,159,158,158,255,159,158,158,159,159
        dc.b 158,255,159,159,158,158,159,255,158,158,159,159,158,255,159,159
        dc.b 158,158,159,255,158,158,159,159,158,255,159,159,158,158,159,255
        dc.b 255,159,158,158,159,159,255,158,159,159,158,158,255,159,158,158
        dc.b 159,159,255,158,159,159,158,158,255,159,158,158,159,159,255,158
        dc.b 159,159,158,158,159,255,158,158,159,159,158,255,159,159,158,158
        dc.b 159,255,158,158,159,159,158,255,159,159,158,158,159,255,158,158
        dc.b 158,158,159,159,255,158,159,159,158,158,255,159,158,158,159,159
        dc.b 255,158,159,159,158,158,255,159,158,158,159,159,255,158,159,159
        dc.b 158,158,159,255,158,158,159,159,158,255,159,159,158,158,159,255
        dc.b 158,158,159,159,158,255,159,159,158,158,159,255,158,158,159,159
        dc.b 159,159,255,158,159,159,158,158,255,159,158,158,159,159,255,158
        dc.b 159,159,158,158,255,159,158,158,159,159,255,158,159,159,158,158
        dc.b 159,255,158,158,159,159,158,255,159,159,158,158,159,255,158,158
        dc.b 159,159,158,255,159,159,158,158,159,255,158,158,159,159,158,255
