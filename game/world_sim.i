; ============================================================================
; GAME/WORLD_SIM.I — Nowy kokpit FPP, radar 3D, walka, bazy, brama skokowa i stratosfera
; ============================================================================
        section code,code

world_apply_system_palette:
        movem.l d0-d3/a0,-(sp)
        moveq   #0,d0
        move.b  current_system(pc),d0
        cmp.b   #6,d0
        blt.s   .ok
        moveq   #0,d0
.ok:    mulu.w  #6,d0
        lea     .tints(pc),a0
        move.w  (a0,d0.w),aga_tint_r
        move.w  2(a0,d0.w),aga_tint_g
        move.w  4(a0,d0.w),aga_tint_b
        lea     aga_pal256,a0
        jsr     aga_apply_24bit_tint
        movem.l (sp)+,d0-d3/a0
        rts
.tints:
        dc.w 256,256,256                ; 0: Solis Prime
        dc.w 310,235,190                ; 1: Kharak-IV
        dc.w 275,245,295                ; 2: Vespers Belt
        dc.w 205,255,315                ; 3: Glacies-9
        dc.w 215,285,275                ; 4: Aether-Ocean
        dc.w 325,185,185                ; 5: Tartarus

world_update_and_render:
        movem.l d0-d7/a0-a5,-(sp)
        clr.b   dock_in_zone
        clr.b   target_locked
        move.w  #160,target_aim_x
        move.w  #112,target_aim_y

        tst.b   in_space_mode
        bne.w   .space_mode

        ; === TRYB PLANETARNY: LADOWISKA BAZ & AKTYWACJA REAKTOROW ===
        lea     exo_bases(pc),a4
        moveq   #7,d7
.blp:   move.w  (a4),d0
        moveq   #0,d1
        move.b  cam_x+2(pc),d1
        sub.w   d1,d0
        ext.w   d0
        move.w  2(a4),d1
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        sub.w   d2,d1
        ext.w   d1

        move.w  d0,d2
        bpl.s   .dxp
        neg.w   d2
.dxp:   cmp.w   #14,d2
        bgt.s   .bnx
        move.w  d1,d3
        bpl.s   .dyp
        neg.w   d3
.dyp:   cmp.w   #14,d3
        bgt.s   .bnx
        cmp.b   #1,ship_throttle
        bgt.s   .bnx

        move.b  #1,dock_in_zone
        cmp.w   #100,player_shield
        bge.s   .sh_ok
        addq.w  #2,player_shield
.sh_ok: btst    #0,4(a4)
        bne.s   .bnx
        addq.w  #1,dock_progress
        cmp.w   #40,dock_progress
        blt.s   .bnx
        clr.w   dock_progress
        bset    #0,4(a4)
        add.w   #15,terraform_pct
        add.l   #150,colony_credits
        jsr     audio_sfx_dock
        jsr     thea1200_trigger_shake

.bnx:   addq.l  #6,a4
        dbf     d7,.blp
        bra.w   .done

.space_mode:
        ; Wyczysc 16-bitowy Z-Buffer (320x256) na wartosc dalekiego planu ($7FFF)
        clr.b   cam_3d_active
        lea     zbuf_3d,a0
        move.w  #(320*256/2)-1,d0
        move.l  #$7fff7fff,d1
.zb_cl: move.l  d1,(a0)+
        dbf     d0,.zb_cl
        ; === TRYB ORBITALNY: STACJA CORIOLIS, BRAMA SKOKOWA I ESKADRA ===
        ; 1. Stacja Orbitalna Coriolis (128, 128)
        move.w  #128,d0
        moveq   #0,d1
        move.b  cam_x+2(pc),d1
        sub.w   d1,d0
        ext.w   d0
        move.w  #128,d1
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        sub.w   d2,d1
        ext.w   d1
        move.w  #128,d2
        bsr.w   .project_3d
        tst.w   d5
        ble.w   .chk_gate

        cmp.w   #26,d5
        bgt.s   .dr_st
        move.b  #1,dock_in_zone
        cmp.b   #$14,kbd_held_raw       ; [T] Dokowanie i naprawa/handel w porcie
        bne.s   .dr_st
        clr.b   kbd_held_raw
        move.w  #100,player_shield
        move.w  #256,weapon_energy
        add.l   #120,colony_credits
        jsr     audio_sfx_dock

.dr_st: movem.w d1/d5,-(sp)
        cmp.w   #48,d5
        bge.s   .sd5
        moveq   #48,d5
.sd5:   move.w  d1,d4
        sub.w   #160,d4
        move.w  d5,d6
        asl.w   #2,d6
        muls.w  d6,d4
        asr.l   #8,d4
        move.w  user_pitch(pc),d5
        add.w   d5,d5
        muls.w  d6,d5
        asr.l   #7,d5
        add.w   #40,d6
        move.w  vbl_tick+2(pc),d0
        asr.w   #4,d0
        and.w   #255,d0
        move.w  #204,d1
        move.w  #192,d2
        lea     station_mesh_v,a0
        lea     station_mesh_n,a2
        lea     station_mesh_t,a3
        moveq   #7,d7
        jsr     vec3d_draw_mesh_3d
        movem.w (sp)+,d1/d5

.chk_gate:
        ; 2. Brama Skokowa Torus (164, 96) — skok [G] do ukladu wyznaczonego na Mapie [N]
        move.w  #164,d0
        moveq   #0,d1
        move.b  cam_x+2(pc),d1
        sub.w   d1,d0
        ext.w   d0
        move.w  #96,d1
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        sub.w   d2,d1
        ext.w   d1
        move.w  #135,d2
        bsr.w   .project_3d
        tst.w   d5
        ble.s   .dr_ships

        cmp.w   #30,d5
        bgt.s   .dr_gt
        move.b  #1,gate_in_zone
        cmp.b   #$22,kbd_held_raw       ; [G] Skok hiperprzestrzenny
        bne.s   .dr_gt
        clr.b   kbd_held_raw
        bsr.w   world_hyperspace_jump
        bra.w   .done

.dr_gt: movem.w d1/d5,-(sp)
        cmp.w   #48,d5
        bge.s   .gd5
        moveq   #48,d5
.gd5:   move.w  d1,d4
        sub.w   #160,d4
        move.w  d5,d6
        asl.w   #2,d6
        muls.w  d6,d4
        asr.l   #8,d4
        move.w  user_pitch(pc),d5
        add.w   d5,d5
        muls.w  d6,d5
        asr.l   #7,d5
        add.w   #45,d6
        move.w  #192,d0
        move.w  #192,d1
        moveq   #24,d2
        lea     gate_mesh_v,a0
        lea     gate_mesh_n,a2
        lea     gate_mesh_t,a3
        moveq   #7,d7
        jsr     vec3d_draw_mesh_3d
        movem.w (sp)+,d1/d5

.dr_ships:
        ; 3. Eskadra mysliwcow 3D (lot falowy 3D, lock-on i walka laserowa)
        lea     exo_drones(pc),a4
        moveq   #7,d7
.dlp:   tst.b   4(a4)
        bne.w   .dnx
        addq.b  #1,5(a4)
        move.b  5(a4),d0
        and.b   #3,d0
        bne.s   .dmv
        addq.w  #1,(a4)
        and.w   #255,(a4)
.dmv:   move.w  (a4),d0
        moveq   #0,d1
        move.b  cam_x+2(pc),d1
        sub.w   d1,d0
        ext.w   d0
        move.w  2(a4),d1
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        sub.w   d2,d1
        ext.w   d1
        move.w  #130,d2
        bsr.w   .project_3d
        tst.w   d5
        ble.w   .dnx

        ; Wysokosc 3D danego mysliwca
        lea     sin_tab,a0
        moveq   #0,d0
        move.b  5(a4),d0
        move.w  d7,d2
        lsl.w   #5,d2
        add.w   d2,d0
        and.w   #255,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d0
        asr.w   #3,d0
        move.w  d0,drone_rel_alt

        ; Lock-on i trafienia laserem
        cmp.w   #96,d5
        bgt.w   .dr_m
        cmp.w   #80,d1
        blt.w   .dr_m
        cmp.w   #240,d1
        bgt.w   .dr_m
        move.b  #1,target_locked
        move.w  d1,target_aim_x
        move.w  user_pitch(pc),d0
        add.w   d0,d0
        add.w   drone_rel_alt(pc),d0
        add.w   #104,d0
        move.w  d0,target_aim_y

        tst.b   fire_held
        beq.s   .dr_m
        tst.b   hit_cd
        bne.s   .dr_m
        move.b  #5,hit_cd
        lea     exo_drone_hp(pc),a0
        subq.b  #1,(a0,d7.w)
        bgt.s   .dhit
        move.b  #1,4(a4)
        addq.w  #1,role_contracts_done
        add.l   #200,colony_credits
        movem.l d0-d1/d6,-(sp)
        move.w  d1,d0
        move.w  target_aim_y(pc),d1
        move.b  #184,d6
        jsr     vec3d_spawn_particles
        jsr     audio_sfx_boom
        movem.l (sp)+,d0-d1/d6
        bra.w   .dnx
.dhit:  jsr     audio_sfx_laser

.dr_m:  movem.w d1/d5,-(sp)
        cmp.w   #48,d5
        bge.s   .dd5
        moveq   #48,d5
.dd5:   move.w  d1,d4
        sub.w   #160,d4
        move.w  d5,d6
        asl.w   #2,d6
        muls.w  d6,d4
        asr.l   #8,d4
        move.w  user_pitch(pc),d5
        add.w   d5,d5
        add.w   drone_rel_alt(pc),d5
        subq.w  #4,d5
        muls.w  d6,d5
        asr.l   #7,d5
        add.w   #30,d6
        move.w  #128,d0
        sub.w   cam_yaw(pc),d0
        and.w   #255,d0
        move.w  drone_rel_alt(pc),d1
        neg.w   d1
        asr.w   #1,d1
        add.w   #196,d1
        and.w   #255,d1
        moveq   #0,d2
        move.b  5(a4),d2
        asr.b   #3,d2
        and.w   #31,d2
        sub.w   #16,d2
        lea     exo_drone_mesh_v,a0
        lea     exo_drone_mesh_n,a2
        lea     exo_drone_mesh_t,a3
        move.w  d7,-(sp)
        moveq   #7,d7
        jsr     vec3d_draw_mesh_3d
        move.w  (sp)+,d7
        movem.w (sp)+,d1/d5

.dnx:   addq.l  #6,a4
        dbf     d7,.dlp

.done:  tst.b   hit_cd
        beq.s   .ex
        subq.b  #1,hit_cd
.ex:    movem.l (sp)+,d0-d7/a0-a5
        rts

; Rzutowanie pozycji 3D (d0=dx, d1=dy) wzgledem kamery -> d5=glebia (<=0 poza kadrem), d1=ekran X
.project_3d:
        lea     sin_tab,a0
        move.w  cam_yaw(pc),d2
        and.w   #255,d2
        add.w   d2,d2
        move.w  (a0,d2.w),d3
        sub.w   #128,d2
        and.w   #510,d2
        move.w  (a0,d2.w),d4
        move.w  d0,d5
        muls.w  d3,d5
        move.w  d1,d6
        muls.w  d4,d6
        add.l   d6,d5
        asr.l   #8,d5
        cmp.w   #12,d5
        blt.s   .pf
        cmp.w   #210,d5
        bgt.s   .pf
        muls.w  d3,d1
        muls.w  d4,d0
        sub.l   d0,d1
        neg.l   d1
        asr.l   #8,d1
        cmp.w   #-210,d1
        blt.s   .pf
        cmp.w   #210,d1
        bgt.s   .pf
        asl.l   #7,d1
        divs.w  d5,d1
        add.w   #160,d1
        cmp.w   #-24,d1
        blt.s   .pf
        cmp.w   #344,d1
        bgt.s   .pf
        rts
.pf:    moveq   #0,d5
        rts

world_hyperspace_jump:
        jsr     audio_sfx_thrust
        move.b  nav_target_sys(pc),d0
        cmp.b   current_system(pc),d0
        bne.s   .st
        addq.b  #1,d0
        cmp.b   #6,d0
        blt.s   .st
        moveq   #0,d0
.st:    move.b  d0,current_system
        move.b  d0,nav_target_sys
        bsr.w   world_apply_system_palette
        move.b  #1,in_space_mode
        move.l  #$00007800,cam_x
        move.l  #$00005800,cam_y
        lea     exo_drones,a0
        lea     exo_drone_hp,a1
        moveq   #7,d0
.rs:    clr.b   4(a0)
        move.b  #3,(a1)+
        addq.l  #6,a0
        dbf     d0,.rs
        jsr     audio_sfx_dock
        rts

; ============================================================================
; Nowy kokpit FPP, radar 3D, laser, kompas i pasek odprawy misji [J]
; ============================================================================
cockpit_render_hud:
        movem.l d0-d7/a0-a5,-(sp)
        tst.b   fire_held
        beq.s   .no_lz
        bsr.w   .draw_lasers
        move.b  vbl_tick+3(pc),d0
        and.b   #3,d0
        bne.s   .no_lz
        jsr     audio_sfx_laser
.no_lz:
        ; Dolny pulpit kokpitu (Y=200..255) z kolorem profesji
        move.b  #134,d4
        move.b  player_role(pc),d0
        cmp.b   #2,d0
        bne.s   .ck3
        move.b  #176,d4
        bra.s   .ckg
.ck3:   cmp.b   #3,d0
        bne.s   .ckg
        move.b  #82,d4
.ckg:   lea     chunky_buf+184*320,a0
        move.w  #47,d7
.p_y:   move.w  #319,d6
.p_x:   move.b  #130,(a0,d6.w)
        dbf     d6,.p_x
        move.b  d4,(a0)
        move.b  d4,319(a0)
        adda.w  #320,a0
        dbf     d7,.p_y

        ; Gorna ramka pulpitu
        lea     chunky_buf+184*320,a0
        move.w  #319,d6
.tp_l:  move.b  d4,(a0)+
        dbf     d6,.tp_l

        ; Celownik na szybie FPP (160, 108)
        lea     chunky_buf+108*320+160,a0
        move.b  #158,d3
        tst.b   target_locked
        beq.s   .ch_ok
        move.b  #184,d3
.ch_ok: move.b  d3,-6(a0); move.b d3,-5(a0); move.b d3,5(a0); move.b d3,6(a0)
        move.b  d3,-5*320(a0); move.b d3,-4*320(a0); move.b d3,4*320(a0); move.b d3,5*320(a0)

        ; Ramka lock-on wokol namierzonego celu
        tst.b   target_locked
        beq.s   .no_lk
        move.w  target_aim_x(pc),d1
        move.w  target_aim_y(pc),d0
        subq.w  #7,d0
        cmp.w   #18,d0
        blt.s   .no_lk
        cmp.w   #178,d0
        bgt.s   .no_lk
        cmp.w   #20,d1
        blt.s   .no_lk
        cmp.w   #300,d1
        bgt.s   .no_lk
        mulu.w  #320,d0
        add.w   d1,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        move.b  #188,-8(a0); move.b #188,-7(a0); move.b #188,7(a0); move.b #188,8(a0)
        move.b  #188,14*320-8(a0); move.b #188,14*320-7(a0); move.b #188,14*320+7(a0); move.b #188,14*320+8(a0)
.no_lk:
        ; Paski: TARCZA (X=16), CIAG (X=34), RADAR 3D (X=112..208)
        move.w  player_shield(pc),d3
        lsr.w   #2,d3
        lea     chunky_buf+224*320+16,a1
        move.b  #158,d4
        bsr.w   .vbar

        moveq   #0,d3
        move.b  ship_throttle(pc),d3
        mulu.w  #7,d3
        lea     chunky_buf+224*320+34,a1
        move.b  #60,d4
        bsr.w   .vbar

        ; Siatka radaru 3D (112..208, Y=204..250)
        lea     chunky_buf+208*320+112,a0
        moveq   #95,d6
.rh:    move.b  #156,(a0)+
        dbf     d6,.rh
        move.b  #255,chunky_buf+208*320+160

        ; Teksty telemetryczne: CR, RANGA, TRYB [P]
        lea     .lbl_cr(pc),a2
        lea     chunky_buf+190*320+216,a3
        move.b  #60,d6
        jsr     ui_draw_str
        move.l  colony_credits(pc),d2
        bsr.w   .print_num

        lea     .lbl_rk(pc),a2
        lea     chunky_buf+204*320+216,a3
        move.b  #158,d6
        jsr     ui_draw_str
        moveq   #0,d0
        move.b  hero_rank_lvl(pc),d0
        add.b   #"0",d0
        jsr     ui_draw_char

        lea     .lbl_orb(pc),a2
        tst.b   in_space_mode
        bne.s   .mdo
        lea     .lbl_pln(pc),a2
.mdo:   lea     chunky_buf+218*320+216,a3
        move.b  #255,d6
        jsr     ui_draw_str

        ; Okno odprawy misji z dysku (przelaczane klawiszem [J] $26)
        cmp.b   #$26,kbd_held_raw
        bne.s   .chk_br
        clr.b   kbd_held_raw
        eor.b   #1,briefing_visible
.chk_br:tst.b   briefing_visible
        beq.s   .hud_end
        lea     chunky_buf+26*320+10,a0
        moveq   #31,d7
.br_y:  move.w  #299,d6
.br_x:  move.b  #129,(a0,d6.w)
        dbf     d6,.br_x
        adda.w  #320,a0
        dbf     d7,.br_y

        move.l  mis_line1_ptr(pc),d0
        beq.s   .hud_end
        move.l  d0,a2
        lea     chunky_buf+29*320+16,a3
        move.b  #62,d6
        jsr     ui_draw_str
        move.l  mis_line3_ptr(pc),a2
        lea     chunky_buf+42*320+16,a3
        move.b  #255,d6
        jsr     ui_draw_str

.hud_end:
        movem.l (sp)+,d0-d7/a0-a5
        rts

.vbar:  cmp.w   #32,d3
        ble.s   .vb1
        moveq   #32,d3
.vb1:   subq.w  #1,d3
        blt.s   .vbe
.vbl:   move.b  d4,(a1)
        move.b  d4,1(a1)
        move.b  d4,2(a1)
        move.b  d4,3(a1)
        suba.w  #320,a1
        dbf     d3,.vbl
.vbe:   rts

.print_num:
        divu.w  #1000,d2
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

.draw_lasers:
        move.w  target_aim_x(pc),d4
        cmp.w   #40,d4
        bge.s   .lx1
        moveq   #40,d4
.lx1:   cmp.w   #280,d4
        ble.s   .lx2
        move.w  #280,d4
.lx2:   move.w  target_aim_y(pc),d5
        cmp.w   #30,d5
        bge.s   .ly1
        moveq   #30,d5
.ly1:   cmp.w   #175,d5
        ble.s   .ly2
        move.w  #175,d5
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
        sub.w   #46,d2
        muls.w  d0,d2
        asr.w   #4,d2
        add.w   #46,d2
        move.b  #184,(a0,d2.w)
        move.b  #255,1(a0,d2.w)
        move.w  d4,d2
        sub.w   #274,d2
        muls.w  d0,d2
        asr.w   #4,d2
        add.w   #274,d2
        move.b  #255,(a0,d2.w)
        move.b  #184,1(a0,d2.w)
        dbf     d3,.lzl
        rts

.lbl_cr:  dc.b "CR:",0
.lbl_rk:  dc.b "RANGA:",0
.lbl_orb: dc.b "[P]ORBITA",0
.lbl_pln: dc.b "[P]PLANETA",0

        even
player_role:         dc.b 1
dock_in_zone:        dc.b 0
gate_in_zone:        dc.b 0
target_locked:       dc.b 0
cargo_cap:           dc.b 8
hit_cd:              dc.b 0
player_shield:       dc.w 100
weapon_energy:       dc.w 256
dock_progress:       dc.w 0
terraform_pct:       dc.w 0
role_contracts_done: dc.w 0
target_aim_x:        dc.w 160
target_aim_y:        dc.w 112
drone_rel_alt:       dc.w 0
colony_credits:      dc.l 0
exo_bases:           ds.w 24
exo_crystals:        ds.w 24
exo_drones:          ds.w 24
exo_drone_hp:        dcb.b 8,3
