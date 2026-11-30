; ============================================================================
; GAME/WC_SPACE_SIM.I — Kokpit FPP, Radar 3D, Walka Eskadry & Misje (v0.4.0.0)
; ============================================================================
        section code,code

wc_setup_mission_entities:
        movem.l d0-d3/a0,-(sp)
        clr.b   wc_mission_kills
        clr.b   wc_gate_ready
        clr.b   wc_target_locked
        move.b  #1,wc_brief_open
        move.w  #100,player_shield
        move.b  #4,wc_missiles_left
        move.b  #2,ship_throttle

        cmp.b   #2,wc_ship_class
        bne.s   .cl1
        move.w  #150,player_shield
        move.b  #8,wc_missiles_left
.cl1:   ; Rozmiesc do 6 wrogich interceptorow wokol sektora (x, y, z, hp, alive, rot)
        lea     wc_enemies,a0
        moveq   #0,d0
        move.b  wc_enemies_req(pc),d0
        moveq   #5,d7
        moveq   #0,d1
.elp:   cmp.w   d0,d1
        bge.s   .edead
        move.w  d1,d2
        mulu.w  #48,d2
        sub.w   #110,d2
        move.w  d2,(a0)+                ; wx
        move.w  d1,d2
        and.w   #1,d2
        mulu.w  #32,d2
        sub.w   #16,d2
        move.w  d2,(a0)+                ; wy
        move.w  d1,d2
        mulu.w  #20,d2
        add.w   #75,d2
        move.w  d2,(a0)+                ; wz
        move.b  #3,(a0)+                ; hp
        move.b  #1,(a0)+                ; alive
        bra.s   .enx
.edead: clr.l   (a0)+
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
        move.w  #96,wc_aim_y

        ; 1. Czarna glebia kosmosu (0)
        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
.clr:   clr.l   (a0)+
        dbf     d0,.clr

        ; 2. 96 gwiazd 3D parallax reagujacych na obrot (user_yaw) i pochylenie (user_pitch)
        lea     chunky_buf+26*320,a0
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

        move.b  #248,d2
        btst    #0,d7
        beq.s   .sc1
        move.b  #236,d2
.sc1:   move.b  d2,(a0,d1.l)
        dbf     d7,.stlp

        ; 3. Sojuszniczy Krazownik / Konwoj (jesli ally_type > 0)
        tst.b   wc_ally_type
        beq.s   .chk_gate
        lea     mesh_cruiser_v,a0
        lea     mesh_cruiser_f,a1
        move.w  vbl_tick+2(pc),d0
        asr.w   #3,d0
        moveq   #12,d1
        move.w  #-55,d4
        move.w  user_pitch(pc),d5
        add.w   #14,d5
        move.w  #125,d6
        jsr     poly3d_render_mesh

.chk_gate:
        ; 4. Brama Podprzestrzenna (widoczna i aktywna pod [G], gdy sektor oczyszczony!)
        tst.b   wc_gate_ready
        beq.s   .enemies_loop
        lea     mesh_gate_v,a0
        lea     mesh_gate_f,a1
        move.w  vbl_tick+2(pc),d0
        asr.w   #2,d0
        moveq   #8,d1
        moveq   #0,d4
        move.w  user_pitch(pc),d5
        subq.w  #8,d5
        move.w  #95,d6
        jsr     poly3d_render_mesh

        cmp.b   #$22,kbd_held_raw       ; [G] = Skok przez Brame do kolejnej misji!
        bne.s   .enemies_loop
        clr.b   kbd_held_raw
        bsr.w   wc_advance_next_mission
        bra.w   .done

.enemies_loop:
        ; 5. Eskadra wrogich interceptorow 3D + lock-on + rakiety [R] + lasery
        lea     wc_enemies,a4
        moveq   #5,d7
        moveq   #0,d3                   ; licznik zywych wrogow
.elp:   tst.b   7(a4)
        beq.w   .enx
        addq.w  #1,d3

        ; Ruch taktyczny wroga w 3D (kraznie + zblizanie wzgledem predkosci gracza)
        move.w  vbl_tick+2(pc),d0
        add.w   d7,d0
        and.w   #255,d0
        add.w   d0,d0
        lea     sin_tab,a0
        move.w  (a0,d0.w),d1
        asr.w   #6,d1
        add.w   d1,(a4)                 ; wx += sin

        moveq   #0,d1
        move.b  ship_throttle(pc),d1
        tst.b   boost_held
        beq.s   .sp0
        addq.w  #3,d1
.sp0:   sub.w   d1,4(a4)                ; wz -= predkosc
        cmp.w   #42,4(a4)
        bge.s   .zw_ok
        move.w  #150,4(a4)              ; nawrot wroga na pozycje ataku
.zw_ok:
        ; Wzgledne wspolrzedne ekranowe z uwzglednieniem yaw i pitch gracza
        move.w  (a4),d4
        move.w  user_yaw(pc),d0
        ext.w   d0
        asr.w   #1,d0
        add.w   d0,d4

        move.w  2(a4),d5
        move.w  user_pitch(pc),d0
        add.w   d0,d5

        move.w  4(a4),d6

        ; Rzut srodka wroga do sprawdzenia lock-on
        move.w  d4,d0
        ext.l   d0
        asl.l   #8,d0
        divs.w  d6,d0
        add.w   #160,d0                 ; sx

        move.w  d5,d1
        ext.l   d1
        asl.l   #8,d1
        divs.w  d6,d1
        add.w   #104,d1                 ; sy

        cmp.w   #65,d0
        blt.w   .draw_e
        cmp.w   #255,d0
        bgt.w   .draw_e
        cmp.w   #32,d1
        blt.w   .draw_e
        cmp.w   #168,d1
        bgt.w   .draw_e

        move.b  #1,wc_target_locked
        move.w  d0,wc_aim_x
        move.w  d1,wc_aim_y

        ; Rakieta samonaprowadzajaca [R] ($13) — natychmiastowe zniszczenie namierzonego celu!
        cmp.b   #$13,kbd_held_raw
        bne.s   .chk_lz
        clr.b   kbd_held_raw
        tst.b   wc_missiles_left
        beq.s   .chk_lz
        subq.b  #1,wc_missiles_left
        clr.b   7(a4)
        addq.b  #1,wc_mission_kills
        addq.w  #1,wc_kills_total
        add.l   #150,wc_score
        jsr     audio_sfx_boom
        jsr     thea1200_trigger_shake
        bra.w   .enx

.chk_lz:tst.b   fire_held
        beq.s   .draw_e
        tst.b   wc_hit_cd
        bne.s   .draw_e
        move.b  #5,wc_hit_cd
        subq.b  #1,6(a4)
        bgt.s   .ehit
        clr.b   7(a4)
        addq.b  #1,wc_mission_kills
        addq.w  #1,wc_kills_total
        add.l   #100,wc_score
        jsr     audio_sfx_boom
        jsr     thea1200_trigger_shake
        bra.w   .enx
.ehit:  jsr     audio_sfx_laser

.draw_e:movem.l d3/d7/a4,-(sp)
        lea     mesh_enemy_v,a0
        lea     mesh_enemy_f,a1
        move.w  vbl_tick+2(pc),d0
        asr.w   #2,d0
        add.w   d7,d0
        moveq   #16,d1
        jsr     poly3d_render_mesh
        movem.l (sp)+,d3/d7/a4

.enx:   addq.l  #8,a4
        dbf     d7,.elp

        ; Sprawdz czy wyeliminowano wszystkich wrogow w sektorze!
        tst.w   d3
        bne.s   .cd_ok
        cmp.b   #2,wc_obj_mode
        bne.s   .win_now
        move.b  #1,wc_gate_ready        ; Misja 3: otworz Brame Skokowa [G]!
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
.m_ok:  jsr     audio_sfx_dock
        jsr     wc_set_mission_rom
        jsr     wc_setup_mission_entities
        rts

; ============================================================================
; KOKPIT BOJOWY FPP (Wing Commander / FreeSpace) + Radar 3D + Celownik
; ============================================================================
wc_render_cockpit:
        movem.l d0-d7/a0-a5,-(sp)

        ; 1. Podwojne wiazki laserowe z obu skrzydel przy strzale
        tst.b   fire_held
        beq.w   .no_lz
        move.w  wc_aim_x(pc),d4
        cmp.w   #44,d4
        bge.s   .lx1
        moveq   #44,d4
.lx1:   cmp.w   #276,d4
        ble.s   .lx2
        move.w  #276,d4
.lx2:   move.w  wc_aim_y(pc),d5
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
        sub.w   #184,d2
        muls.w  d0,d2
        asr.w   #4,d2
        add.w   #184,d2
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

.no_lz: ; Wsporniki ramy szyby kabiny mysliwca (Wing Commander FPP)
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

        ; 2. Dolny pulpit taktyczny kokpitu (Y=184..231)
        lea     chunky_buf+184*320,a0
        move.w  #47,d7
.py:    move.w  #319,d6
.px:    move.b  #34,(a0,d6.w)
        dbf     d6,.px
        adda.w  #320,a0
        dbf     d7,.py

        ; Zlota listwa kokpitu (Y=184)
        lea     chunky_buf+184*320,a0
        move.w  #319,d6
.tp:    move.b  #88,(a0)+
        dbf     d6,.tp

        ; 3. Celownik centralny + ramka Lock-On na wrogu
        lea     chunky_buf+104*320+160,a0
        move.b  #156,d3
        tst.b   wc_target_locked
        beq.s   .ch0
        move.b  #122,d3
.ch0:   move.b  d3,-7(a0); move.b d3,-6(a0); move.b d3,6(a0); move.b d3,7(a0)
        move.b  d3,-6*320(a0); move.b d3,-5*320(a0); move.b d3,5*320(a0); move.b d3,6*320(a0)

        tst.b   wc_target_locked
        beq.s   .no_lk
        move.w  wc_aim_x(pc),d1
        move.w  wc_aim_y(pc),d0
        subq.w  #8,d0
        mulu.w  #320,d0
        add.w   d1,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        move.b  #124,-9(a0); move.b #124,-8(a0); move.b #124,8(a0); move.b #124,9(a0)
        move.b  #124,16*320-9(a0); move.b #124,16*320-8(a0); move.b #124,16*320+8(a0); move.b #124,16*320+9(a0)
.no_lk:
        ; 4. Skaner radaru 3D na srodku pulpitu (X=116..204, Y=188..228) z kropkami wrogow!
        lea     chunky_buf+208*320+116,a0
        moveq   #87,d6
.rh:    move.b  #146,(a0)+
        dbf     d6,.rh
        move.b  #255,chunky_buf+208*320+160

        lea     wc_enemies,a4
        moveq   #5,d7
.rd_lp: tst.b   7(a4)
        beq.s   .rd_nx
        move.w  (a4),d0
        asr.w   #3,d0
        add.w   #160,d0
        cmp.w   #120,d0
        blt.s   .rd_nx
        cmp.w   #200,d0
        bgt.s   .rd_nx
        move.w  4(a4),d1
        asr.w   #4,d1
        move.w  #224,d2
        sub.w   d1,d2
        cmp.w   #190,d2
        blt.s   .rd_nx
        cmp.w   #226,d2
        bgt.s   .rd_nx
        mulu.w  #320,d2
        add.w   d0,d2
        lea     chunky_buf,a0
        add.l   d2,a0
        move.b  #124,(a0)
        move.b  #124,1(a0)
        move.b  #124,320(a0)
.rd_nx: addq.l  #8,a4
        dbf     d7,.rd_lp

        ; 5. Telemetria po lewej (TARCZA, CIAG, RAKIETY [R]) i po prawej (WYNIK, ZESTRZELENIA)
        lea     .l_shd(pc),a2
        lea     chunky_buf+190*320+12,a3
        move.b  #156,d6
        jsr     ui_draw_str

        lea     .l_mis(pc),a2
        lea     chunky_buf+204*320+12,a3
        move.b  #124,d6
        jsr     ui_draw_str
        moveq   #0,d0
        move.b  wc_missiles_left(pc),d0
        add.b   #"0",d0
        jsr     ui_draw_char

        lea     .l_thr(pc),a2
        lea     chunky_buf+218*320+12,a3
        move.b  #92,d6
        jsr     ui_draw_str
        moveq   #0,d0
        move.b  ship_throttle(pc),d0
        add.b   #"0",d0
        jsr     ui_draw_char

        lea     .l_pts(pc),a2
        lea     chunky_buf+190*320+214,a3
        move.b  #94,d6
        jsr     ui_draw_str
        move.l  wc_score(pc),d2
        bsr.w   .pnum4

        lea     .l_kls(pc),a2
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

        lea     .l_gt(pc),a2
        tst.b   wc_gate_ready
        bne.s   .gto
        lea     .l_key(pc),a2
.gto:   lea     chunky_buf+218*320+214,a3
        move.b  #156,d6
        jsr     ui_draw_str

        ; 6. Pasek komunikatora taktycznego misji [J] ($26) u gory ekranu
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

        IFD LANG_PL
.l_shd: dc.b "TARCZA: OK",0
.l_mis: dc.b "RAKIETY[R]:",0
.l_thr: dc.b "CIAG [E/Q]:",0
.l_pts: dc.b "PKT:",0
.l_kls: dc.b "CELE:",0
.l_gt:  dc.b "[G] SKOCZ!",0
.l_key: dc.b "[J] ODPRAWA",0
        ELSE
.l_shd: dc.b "SHIELDS: OK",0
.l_mis: dc.b "MISSILES[R]:",0
.l_thr: dc.b "THRUST[E/Q]:",0
.l_pts: dc.b "PTS:",0
.l_kls: dc.b "KILLS:",0
.l_gt:  dc.b "[G] JUMP NOW!",0
.l_key: dc.b "[J] BRIEFING",0
        ENDC
mod_battle_path: dc.b "assets/mod_battle.mod",0
        even
wc_mission_kills: dc.b 0
wc_missiles_left: dc.b 4
wc_gate_ready:    dc.b 0
wc_target_locked: dc.b 0
wc_hit_cd:        dc.b 0,0
wc_aim_x:         dc.w 160
wc_aim_y:         dc.w 96
wc_enemies:       ds.w 24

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
