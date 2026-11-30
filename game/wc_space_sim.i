; ============================================================================
; GAME/WC_SPACE_SIM.I — FreeSpace 2 Combat Engine, HUD, Lead Indicator & Radio
; ============================================================================
        section code,code

wc_setup_mission_entities:
        movem.l d0-d3/a0,-(sp)
        clr.b   wc_mission_kills
        clr.b   wc_gate_ready
        clr.b   wc_target_locked
        move.b  #1,wc_brief_open
        move.w  #100,player_shield
        move.w  #100,wc_weap_energy
        move.w  #100,wc_afterburner
        move.b  #6,wc_missiles_left
        move.b  #2,ship_throttle
        move.w  #180,wc_radio_timer

        cmp.b   #2,wc_ship_class
        bne.s   .cl1
        move.w  #150,player_shield
        move.b  #10,wc_missiles_left
.cl1:   ; Kazdy wrog: [wx.w, wy.w, wz.w, vx.w, vy.w, vz.w, hp.b, alive.b] = 14 bajtow -> wyrównane do 16 B!
        lea     wc_enemies,a0
        moveq   #0,d0
        move.b  wc_enemies_req(pc),d0
        moveq   #5,d7
        moveq   #0,d1
.elp:   cmp.w   d0,d1
        bge.s   .edead
        move.w  d1,d2
        mulu.w  #56,d2
        sub.w   #130,d2
        move.w  d2,(a0)+                ; wx
        move.w  d1,d2
        and.w   #1,d2
        mulu.w  #36,d2
        sub.w   #18,d2
        move.w  d2,(a0)+                ; wy
        move.w  d1,d2
        mulu.w  #26,d2
        add.w   #95,d2
        move.w  d2,(a0)+                ; wz
        move.w  #1,(a0)+                ; vx
        move.w  #0,(a0)+                ; vy
        move.w  #-1,(a0)+               ; vz
        move.b  #4,(a0)+                ; hp
        move.b  #1,(a0)+                ; alive
        clr.w   (a0)+                   ; pad -> 16 bajtow na wpis!
        bra.s   .enx
.edead: clr.l   (a0)+
        clr.l   (a0)+
        clr.l   (a0)+
        clr.l   (a0)+
.enx:   addq.w  #1,d1
        dbf     d7,.elp

        move.b  #1,pt_paused
        move.w  #$000f,$dff096
        move.b  #1,pt_use_battle
        jsr     pt_init
        clr.b   pt_paused
        movem.l (sp)+,d0-d3/a0
        rts

wc_update_and_render_space:
        movem.l d0-d7/a0-a6,-(sp)
        clr.b   wc_target_locked
        move.w  #160,wc_aim_x
        move.w  #100,wc_aim_y
        move.w  #160,wc_lead_x
        move.w  #100,wc_lead_y
        move.w  #160,wc_off_x
        move.w  #100,wc_off_y
        clr.b   wc_has_offscreen

        ; Regeneracja energii broni i dopalacza (FreeSpace 2 ETS)
        cmp.w   #100,wc_weap_energy
        bge.s   .we_ok
        addq.w  #1,wc_weap_energy
.we_ok: tst.b   boost_held
        beq.s   .ab_reg
        tst.w   wc_afterburner
        ble.s   .ab_no
        subq.w  #2,wc_afterburner
        bra.s   .ab_ok
.ab_no: clr.b   boost_held
        bra.s   .ab_ok
.ab_reg:cmp.w   #100,wc_afterburner
        bge.s   .ab_ok
        addq.w  #1,wc_afterburner
.ab_ok:

        ; 1. Glebia kosmosu (0)
        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
.clr:   clr.l   (a0)+
        dbf     d0,.clr

        ; 2. 96 gwiazd 3D parallax (pelny obrot 360 st. z user_yaw i user_pitch)
        lea     chunky_buf+24*320,a0
        move.w  user_yaw(pc),d4
        asl.w   #2,d4
        move.w  user_pitch(pc),d5
        asl.w   #1,d5
        moveq   #95,d7
.stlp:  move.w  d7,d0
        mulu.w  #37,d0
        add.w   d4,d0
        and.w   #255,d0
        add.w   #32,d0
        move.w  d7,d1
        mulu.w  #53,d1
        add.w   d5,d1
        and.w   #127,d1
        addq.w  #4,d1
        mulu.w  #320,d1
        ext.l   d0
        add.l   d0,d1
        move.b  #250,(a0,d1.l)
        dbf     d7,.stlp

        ; 3. Krazownik macierzysty TCS AETHER + promien energetyczny Beam Cannon!
        lea     mesh_cruiser_v,a0
        lea     mesh_cruiser_f,a1
        move.w  vbl_tick+2(pc),d0
        asr.w   #3,d0
        moveq   #12,d1
        move.w  #-75,d4
        move.w  user_yaw(pc),d0
        ext.w   d0
        add.w   d0,d4
        move.w  user_pitch(pc),d5
        add.w   #18,d5
        move.w  #145,d6
        move.w  vbl_tick+2(pc),d0
        asr.w   #3,d0
        jsr     poly3d_render_mesh

        ; 4. Brama Podprzestrzenna (aktywna pod [G] po oczyszczeniu sektora)
        tst.b   wc_gate_ready
        beq.s   .enemies_loop
        lea     mesh_gate_v,a0
        lea     mesh_gate_f,a1
        move.w  vbl_tick+2(pc),d0
        asr.w   #2,d0
        moveq   #8,d1
        move.w  user_yaw(pc),d4
        ext.w   d4
        move.w  user_pitch(pc),d5
        subq.w  #8,d5
        move.w  #105,d6
        jsr     poly3d_render_mesh

        cmp.b   #$22,kbd_held_raw       ; [G] Skok podprzestrzenny!
        bne.s   .enemies_loop
        clr.b   kbd_held_raw
        bsr.w   wc_advance_next_mission
        bra.w   .done

.enemies_loop:
        ; 5. Eskadra wrogich mysliwcow 3D (16 bajtow na wpis) + Lead Indicator + Rakiety [R]
        lea     wc_enemies,a4
        moveq   #5,d7
        moveq   #0,d3
.elp:   tst.b   13(a4)
        beq.w   .enx
        addq.w  #1,d3

        ; Dynamika lotu wroga w 3D (wiraże + natarcie)
        move.w  vbl_tick+2(pc),d0
        lsr.w   #1,d0
        add.w   d7,d0
        and.w   #255,d0
        add.w   d0,d0
        lea     sin_tab,a0
        move.w  (a0,d0.w),d1
        asr.w   #6,d1
        move.w  d1,6(a4)                ; vx (predkosc boczna do Lead Indicatora!)
        add.w   d1,(a4)

        moveq   #0,d1
        move.b  ship_throttle(pc),d1
        tst.b   boost_held
        beq.s   .sp0
        addq.w  #3,d1
.sp0:   sub.w   d1,4(a4)                ; wz -= predkosc
        cmp.w   #52,4(a4)
        bge.s   .zw_ok
        move.w  #165,4(a4)
.zw_ok:
        ; Wzgledna pozycja w przestrzeni gracza (pelny obrot 360 st.)
        move.w  (a4),d4
        move.w  user_yaw(pc),d0
        ext.w   d0
        add.w   d0,d4

        move.w  2(a4),d5
        move.w  user_pitch(pc),d0
        add.w   d0,d5

        move.w  4(a4),d6

        ; Rzut srodka celu na ekran
        move.w  d4,d0
        ext.l   d0
        asl.l   #8,d0
        divs.w  d6,d0
        add.w   #160,d0                 ; sx

        move.w  d5,d1
        ext.l   d1
        asl.l   #8,d1
        divs.w  d6,d1
        add.w   #100,d1                 ; sy

        ; Jesli wrog poza kadrem -> zapisz wspolrzedne strzalki kierunkowej FreeSpace 2!
        cmp.w   #24,d0
        blt.s   .off_scr
        cmp.w   #296,d0
        bgt.s   .off_scr
        cmp.w   #28,d1
        blt.s   .off_scr
        cmp.w   #172,d1
        bgt.s   .off_scr
        bra.s   .in_scr

.off_scr:
        move.b  #1,wc_has_offscreen
        move.w  d0,wc_off_x
        move.w  d1,wc_off_y
        bra.w   .draw_e

.in_scr:
        ; Namierzony wrog w polu widzenia + obliczenie Lead Indicatora (vyprzedzenia)!
        move.b  #1,wc_target_locked
        move.w  d0,wc_aim_x
        move.w  d1,wc_aim_y

        move.w  6(a4),d2
        asl.w   #2,d2
        add.w   d0,d2
        move.w  d2,wc_lead_x
        move.w  d1,wc_lead_y

        ; Rakieta samonaprowadzajaca [R] ($13)
        cmp.b   #$13,kbd_held_raw
        bne.s   .chk_lz
        clr.b   kbd_held_raw
        tst.b   wc_missiles_left
        beq.s   .chk_lz
        subq.b  #1,wc_missiles_left
        clr.b   13(a4)
        addq.b  #1,wc_mission_kills
        addq.w  #1,wc_kills_total
        add.l   #150,wc_score
        move.w  #150,wc_radio_timer
        jsr     audio_sfx_boom
        bra.w   .enx

.chk_lz:tst.b   fire_held
        beq.s   .draw_e
        tst.b   wc_hit_cd
        bne.s   .draw_e
        move.b  #6,wc_hit_cd
        subq.b  #1,12(a4)
        bgt.s   .ehit
        clr.b   13(a4)
        addq.b  #1,wc_mission_kills
        addq.w  #1,wc_kills_total
        add.l   #100,wc_score
        move.w  #150,wc_radio_timer
        jsr     audio_sfx_boom
        bra.w   .enx
.ehit:  jsr     audio_sfx_laser

.draw_e:movem.l d3/d7/a4,-(sp)
        lea     mesh_enemy_v,a0
        lea     mesh_enemy_f,a1
        move.w  vbl_tick+2(pc),d0
        asr.w   #2,d0
        add.w   d7,d0
        moveq   #18,d1
        jsr     poly3d_render_mesh
        movem.l (sp)+,d3/d7/a4

.enx:   adda.w  #16,a4
        dbf     d7,.elp

        tst.w   d3
        bne.s   .cd_ok
        cmp.b   #2,wc_obj_mode
        bne.s   .win_now
        move.b  #1,wc_gate_ready
        bra.s   .cd_ok
.win_now:
        bsr.w   wc_advance_next_mission

.cd_ok: tst.b   wc_hit_cd
        beq.s   .done
        subq.b  #1,wc_hit_cd
.done:  movem.l (sp)+,d0-d7/a0-a6
        rts

wc_advance_next_mission:
        moveq   #0,d0
        move.w  wc_reward_pts(pc),d0
        add.l   d0,wc_score
        addq.b  #1,wc_mission_num
        cmp.b   #6,wc_mission_num
        ble.s   .m_ok
        move.b  #1,wc_mission_num
.m_ok:  move.w  #180,wc_radio_timer
        jsr     audio_sfx_dock
        jsr     wc_set_mission_rom
        jsr     wc_setup_mission_entities
        rts

; ============================================================================
; KOKPIT BOJOWY FREESPACE 2 (Lead Indicator, Strzalka Celu, ETS, Radio)
; ============================================================================
wc_render_cockpit:
        movem.l d0-d7/a0-a5,-(sp)

        ; 1. Podwojne wiazki laserowe z obu skrzydel przy strzale
        tst.b   fire_held
        beq.w   .no_lz
        tst.w   wc_weap_energy
        ble.w   .no_lz
        subq.w  #1,wc_weap_energy

        move.w  wc_lead_x(pc),d4
        cmp.w   #44,d4
        bge.s   .lx1
        moveq   #44,d4
.lx1:   cmp.w   #276,d4
        ble.s   .lx2
        move.w  #276,d4
.lx2:   move.w  wc_lead_y(pc),d5
        cmp.w   #30,d5
        bge.s   .ly1
        moveq   #30,d5
.ly1:   cmp.w   #174,d5
        ble.s   .ly2
        move.w  #174,d5
.ly2:   moveq   #15,d3
.lzl:   move.w  #16,d0
        sub.w   d3,d0
        move.w  d5,d2
        sub.w   #182,d2
        muls.w  d0,d2
        asr.w   #4,d2
        add.w   #182,d2
        mulu.w  #320,d2
        lea     chunky_buf,a0
        add.l   d2,a0
        move.w  d4,d2
        sub.w   #42,d2
        muls.w  d0,d2
        asr.w   #4,d2
        add.w   #42,d2
        and.w   #$01fe,d2
        move.b  #156,(a0,d2.w)
        move.b  #255,1(a0,d2.w)
        move.w  d4,d2
        sub.w   #278,d2
        muls.w  d0,d2
        asr.w   #4,d2
        add.w   #278,d2
        and.w   #$01fe,d2
        move.b  #255,(a0,d2.w)
        move.b  #156,1(a0,d2.w)
        dbf     d3,.lzl

        move.b  vbl_tick+3(pc),d0
        and.b   #3,d0
        bne.s   .no_lz
        jsr     audio_sfx_laser

.no_lz: ; 2. Wsporniki szyby kabiny mysliwca (FPP)
        lea     chunky_buf+24*320,a0
        move.w  #159,d7
.cb_lp: move.w  #159,d0
        sub.w   d7,d0
        lsr.w   #2,d0
        move.b  #38,(a0,d0.w)
        move.b  #46,1(a0,d0.w)
        move.w  #318,d1
        sub.w   d0,d1
        move.b  #46,(a0,d1.w)
        move.b  #38,1(a0,d1.w)
        adda.w  #320,a0
        dbf     d7,.cb_lp

        ; 3. Celownik FreeSpace 2 + Ramka celu + Lead Indicator + Strzalka poza kadrem!
        lea     chunky_buf+100*320+160,a0
        move.b  #156,d3
        tst.b   wc_target_locked
        beq.s   .ch0
        move.b  #124,d3
.ch0:   move.b  d3,-8(a0); move.b d3,-7(a0); move.b d3,7(a0); move.b d3,8(a0)
        move.b  d3,-7*320(a0); move.b d3,-6*320(a0); move.b d3,6*320(a0); move.b d3,7*320(a0)

        tst.b   wc_target_locked
        beq.s   .chk_off

        ; Ramka na celu (czerwona)
        move.w  wc_aim_x(pc),d1
        move.w  wc_aim_y(pc),d0
        subq.w  #8,d0
        mulu.w  #320,d0
        ext.l   d1
        add.l   d1,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        move.b  #124,-9(a0); move.b #124,-8(a0); move.b #124,8(a0); move.b #124,9(a0)
        move.b  #124,16*320-9(a0); move.b #124,16*320-8(a0); move.b #124,16*320+8(a0); move.b #124,16*320+9(a0)

        ; Lead Indicator (zolty punkt wyprzedzenia strzalu FreeSpace 2!)
        move.w  wc_lead_x(pc),d1
        cmp.w   #20,d1
        blt.s   .chk_off
        cmp.w   #300,d1
        bgt.s   .chk_off
        move.w  wc_lead_y(pc),d0
        mulu.w  #320,d0
        ext.l   d1
        add.l   d1,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        move.b  #94,-2(a0); move.b #94,2(a0); move.b #94,-2*320(a0); move.b #94,2*320(a0)

.chk_off:
        ; Strzalka kierunkowa wroga poza kadrem (FreeSpace 2 Off-screen Indicator)
        tst.b   wc_has_offscreen
        beq.s   .pulpit
        move.w  wc_off_x(pc),d1
        cmp.w   #20,d1
        bge.s   .ox1
        moveq   #20,d1
.ox1:   cmp.w   #298,d1
        ble.s   .ox2
        move.w  #298,d1
.ox2:   move.w  wc_off_y(pc),d0
        cmp.w   #28,d0
        bge.s   .oy1
        moveq   #28,d0
.oy1:   cmp.w   #174,d0
        ble.s   .oy2
        move.w  #174,d0
.oy2:   mulu.w  #320,d0
        ext.l   d1
        add.l   d1,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        move.b  #124,(a0); move.b #124,1(a0); move.b #124,320(a0); move.b #124,321(a0)

.pulpit:
        ; 4. Dolny pulpit taktyczny FreeSpace 2 (Y=184..231)
        lea     chunky_buf+184*320,a0
        move.w  #47,d7
.py:    move.w  #319,d6
.px:    move.b  #34,(a0,d6.w)
        dbf     d6,.px
        adda.w  #320,a0
        dbf     d7,.py

        lea     chunky_buf+184*320,a0
        move.w  #319,d6
.tp:    move.b  #88,(a0)+
        dbf     d6,.tp

        ; Skaner radaru 3D na srodku (X=116..204, Y=188..228)
        lea     chunky_buf+208*320+116,a0
        moveq   #87,d6
.rh:    move.b  #146,(a0)+
        dbf     d6,.rh
        move.b  #255,chunky_buf+208*320+160

        lea     wc_enemies,a4
        moveq   #5,d7
.rd_lp: tst.b   13(a4)
        beq.s   .rd_nx
        move.w  (a4),d0
        add.w   user_yaw(pc),d0
        asr.w   #3,d0
        add.w   #160,d0
        cmp.w   #120,d0
        blt.s   .rd_nx
        cmp.w   #200,d0
        bgt.s   .rd_nx
        move.w  4(a4),d1
        asr.w   #3,d1
        move.w  #224,d2
        sub.w   d1,d2
        cmp.w   #190,d2
        blt.s   .rd_nx
        cmp.w   #226,d2
        bgt.s   .rd_nx
        mulu.w  #320,d2
        ext.l   d0
        add.l   d0,d2
        lea     chunky_buf,a0
        add.l   d2,a0
        move.b  #124,(a0); move.b #124,1(a0); move.b #124,320(a0)
.rd_nx: adda.w  #16,a4
        dbf     d7,.rd_lp

        ; Telemetria ETS (Bron/Dopalacz/Rakiety/Wynik)
        lea     wcs_shd(pc),a2
        lea     chunky_buf+190*320+12,a3
        move.b  #156,d6
        jsr     ui_draw_str

        lea     wcs_mis(pc),a2
        lea     chunky_buf+204*320+12,a3
        move.b  #124,d6
        jsr     ui_draw_str
        moveq   #0,d0
        move.b  wc_missiles_left(pc),d0
        cmp.b   #9,d0
        ble.s   .ms1
        moveq   #9,d0
.ms1:   add.b   #"0",d0
        jsr     ui_draw_char

        lea     wcs_thr(pc),a2
        lea     chunky_buf+218*320+12,a3
        move.b  #92,d6
        jsr     ui_draw_str
        moveq   #0,d0
        move.b  ship_throttle(pc),d0
        add.b   #"0",d0
        jsr     ui_draw_char

        lea     wcs_pts(pc),a2
        lea     chunky_buf+190*320+214,a3
        move.b  #94,d6
        jsr     ui_draw_str
        move.l  wc_score(pc),d2
        bsr.w   .pnum4

        lea     wcs_kls(pc),a2
        lea     chunky_buf+204*320+214,a3
        move.b  #255,d6
        jsr     ui_draw_str
        moveq   #0,d0
        move.b  wc_mission_kills(pc),d0
        add.b   #"0",d0
        jsr     ui_draw_char
        move.b  #"/",d0
        jsr     ui_draw_char
        move.b  wc_enemies_req(pc),d0
        add.b   #"0",d0
        jsr     ui_draw_char

        lea     wcs_gt(pc),a2
        tst.b   wc_gate_ready
        bne.s   .gto
        lea     wcs_key(pc),a2
.gto:   lea     chunky_buf+218*320+214,a3
        move.b  #156,d6
        jsr     ui_draw_str

        ; Komunikator taktyczny misji [J] u gory ekranu
        cmp.b   #$26,kbd_held_raw
        bne.s   .br_ok
        clr.b   kbd_held_raw
        eor.b   #1,wc_brief_open
.br_ok: tst.b   wc_brief_open
        beq.s   .end
        move.l  wc_m_title_ptr(pc),d0
        beq.s   .end
        move.l  d0,a2
        lea     chunky_buf+28*320+14,a3
        move.b  #94,d6
        jsr     ui_draw_str
        move.l  wc_m_goal_ptr(pc),a2
        lea     chunky_buf+40*320+14,a3
        move.b  #255,d6
        jsr     ui_draw_str

.end:   movem.l (sp)+,d0-d7/a0-a5
        rts

.pnum4: divu.w  #1000,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     ui_draw_char
        swap    d2
        and.l   #$ffff,d2
        divu.w  #100,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     ui_draw_char
        swap    d2
        and.l   #$ffff,d2
        divu.w  #10,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     ui_draw_char
        swap    d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     ui_draw_char
        rts

wc_set_mission_rom:
        moveq   #0,d0
        move.b  wc_mission_num(pc),d0
        subq.w  #1,d0
        bge.s   .m0
        moveq   #0,d0
.m0:    cmp.w   #5,d0
        ble.s   .m1
        moveq   #5,d0
.m1:    mulu.w  #18,d0
        lea     wc_rom_tbl(pc),a0
        add.l   d0,a0
        move.l  (a0)+,wc_m_title_ptr
        move.l  (a0)+,wc_m_desc_ptr
        move.l  (a0)+,wc_m_goal_ptr
        move.b  (a0)+,wc_enemies_req
        move.b  (a0)+,wc_ally_type
        move.b  (a0)+,wc_obj_mode
        addq.l  #1,a0
        move.w  (a0)+,wc_reward_pts
        rts

        even
wc_rom_tbl:
        dc.l wcm1_t, wcm1_d, wcm1_g
        dc.b 3, 0, 1, 0
        dc.w 250
        dc.l wcm2_t, wcm2_d, wcm2_g
        dc.b 4, 1, 1, 0
        dc.w 400
        dc.l wcm3_t, wcm3_d, wcm3_g
        dc.b 3, 0, 2, 0
        dc.w 550
        dc.l wcm4_t, wcm4_d, wcm4_g
        dc.b 5, 1, 1, 0
        dc.w 750
        dc.l wcm5_t, wcm5_d, wcm5_g
        dc.b 4, 2, 1, 0
        dc.w 1000
        dc.l wcm6_t, wcm6_d, wcm6_g
        dc.b 6, 2, 1, 0
        dc.w 1500

        IFD LANG_PL
wcs_shd: dc.b "TARCZA: 100%",0
wcs_mis: dc.b "RAKIETY[R]:",0
wcs_thr: dc.b "CIAG [E/Q]:",0
wcs_pts: dc.b "PKT:",0
wcs_kls: dc.b "CELE:",0
wcs_gt:  dc.b "[G] SKOCZ!",0
wcs_key: dc.b "[J] ODPRAWA",0
wcm2_t: dc.b "MISJA 2: ESKORTA KONWOJU CERES",0
wcm2_d: dc.b "KONWOJ CERES WIEZIE OGNIWA AETHERU.",0
wcm2_g: dc.b "CEL: ZNISZCZ 4 MYSLIWCE PIRATOW",0
wcm3_t: dc.b "MISJA 3: BRAMA SKOKOWA KHARAK",0
wcm3_d: dc.b "OCZYSC BRAME SKOKOWA I SKOCZ [G].",0
wcm3_g: dc.b "CEL: ZESTRZEL 3 PIRATOW I SKOCZ [G]",0
wcm4_t: dc.b "MISJA 4: ZASADZKA W VESPERS",0
wcm4_d: dc.b "ESKADRA PIRATOW BLOKUJE SZLAK.",0
wcm4_g: dc.b "CEL: ZNISZCZ 5 MYSLIWCOW KORSARZY",0
wcm5_t: dc.b "MISJA 5: KRAZOWNIK BLOODCLAW",0
wcm5_d: dc.b "KRAZOWNIK WROGA PRZELAMUJE LINIE.",0
wcm5_g: dc.b "CEL: ZNISZCZ ESKORTE WROGA (4)",0
wcm6_t: dc.b "MISJA 6: BITWA O TARTARUS",0
wcm6_d: dc.b "FINALNA BITWA O SEKTOR SOLIS!",0
wcm6_g: dc.b "CEL: ROZBIJ ARMADE WROGA (6 CELOW)",0
        ELSE
wcs_shd: dc.b "SHIELDS:100%",0
wcs_mis: dc.b "MISSILES[R]:",0
wcs_thr: dc.b "THRUST[E/Q]:",0
wcs_pts: dc.b "PTS:",0
wcs_kls: dc.b "KILLS:",0
wcs_gt:  dc.b "[G] JUMP NOW!",0
wcs_key: dc.b "[J] BRIEFING",0
wcm2_t: dc.b "MISSION 2: CONVOY CERES ESCORT",0
wcm2_d: dc.b "CONVOY CERES CARRIES AETHER CELLS.",0
wcm2_g: dc.b "GOAL: DESTROY 4 RAIDING FIGHTERS",0
wcm3_t: dc.b "MISSION 3: KHARAK JUMP GATE",0
wcm3_d: dc.b "CLEAR JUMP GATE AND JUMP [G].",0
wcm3_g: dc.b "GOAL: DESTROY 3 PIRATES & JUMP [G]",0
wcm4_t: dc.b "MISSION 4: VESPERS AMBUSH",0
wcm4_d: dc.b "HEAVY SQUADRON BLOCKS SUPPLY LINE.",0
wcm4_g: dc.b "GOAL: DESTROY 5 CORSAIR FIGHTERS",0
wcm5_t: dc.b "MISSION 5: CRUISER BLOODCLAW",0
wcm5_d: dc.b "ENEMY CRUISER BREAKING PERIMETER.",0
wcm5_g: dc.b "GOAL: DESTROY ENEMY ESCORT (4)",0
wcm6_t: dc.b "MISSION 6: BATTLE OF TARTARUS",0
wcm6_d: dc.b "FINAL BATTLE FOR SOLIS SECTOR!",0
wcm6_g: dc.b "GOAL: CRUSH ENEMY ARMADA (6 TARGETS)",0
        ENDC
        even
wc_mission_kills: dc.b 0
wc_missiles_left: dc.b 6
wc_gate_ready:    dc.b 0
wc_target_locked: dc.b 0
wc_has_offscreen: dc.b 0
wc_hit_cd:        dc.b 0
wc_aim_x:         dc.w 160
wc_aim_y:         dc.w 100
wc_lead_x:        dc.w 160
wc_lead_y:        dc.w 100
wc_off_x:         dc.w 160
wc_off_y:         dc.w 100
wc_weap_energy:   dc.w 100
wc_afterburner:   dc.w 100
wc_radio_timer:   dc.w 180
wc_enemies:       ds.w 48
