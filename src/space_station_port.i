        section code,code
; ============================================================================
; AETHER FALCON: VANGUARD v0.3 - STACJE 3D, RYNEK 8 TOWAROW, ZLECENIA I PRZEMYT
; ============================================================================

space_apply_system_palette:
        movem.l d0/a0,-(sp)
        moveq   #0,d0
        move.b  current_system(pc),d0
        and.w   #7,d0
        mulu.w  #6,d0
        lea     sys_tints_tbl(pc),a0
        move.w  (a0,d0.w),aga_tint_r
        move.w  2(a0,d0.w),aga_tint_g
        move.w  4(a0,d0.w),aga_tint_b
        lea     aga_pal256,a0
        jsr     aga_apply_24bit_tint
        movem.l (sp)+,d0/a0
        rts

sys_tints_tbl:
        dc.w 256,256,256                ; 0: Solis Prime
        dc.w 310,225,165                ; 1: Kharak-IV
        dc.w 220,190,320                ; 2: Vespers Belt
        dc.w 180,250,330                ; 3: Glacies-9
        dc.w 175,285,275                ; 4: Aether-Ocean
        dc.w 340,150,140                ; 5: Tartarus

; ============================================================================
; Renderuje Stacje Orbitalna 3D, Brame Skokowa 3D oraz kontrole celna przemytu
; ============================================================================
space_draw_orbital_objects:
        movem.l d0-d7/a0-a5,-(sp)
        clr.b   station_in_range
        clr.b   gate_in_range

        ; Okresowa kontrola celna gdy gracz przewozi kontrabande (contract_type=3)
        cmp.b   #3,active_contract_type
        bne.s   .no_scan
        cmp.b   #2,current_system       ; Vespers Belt = brak celnikow
        beq.s   .no_scan
        cmp.b   #5,current_system       ; Tartarus = brak celnikow
        beq.s   .no_scan
        addq.w  #1,customs_timer
        cmp.w   #420,customs_timer
        blt.s   .no_scan
        clr.w   customs_timer
        tst.b   boost_held              ; Dopalacz pozwala uciec przed skanem celnym!
        bne.s   .no_scan
        move.b  #10,shield_flash
        jsr     exo_play_sfx_beam
        cmp.l   #150,colony_credits
        blt.s   .cs_z
        sub.l   #150,colony_credits
        bra.s   .no_scan
.cs_z:  clr.l   colony_credits
.no_scan:

        ; 1. Wielka Stacja Orbitalna 3D (X=128, Y=128)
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
        move.w  #0,d2                   ; Z stacji = 0
        bsr.w   .project_space_pos
        tst.w   d5
        ble.w   .chk_gate
        cmp.w   #46,d5
        bgt.s   .st_draw
        move.b  #1,station_in_range
.st_draw:
        cmp.w   #48,d5
        bge.s   .st_d5
        moveq   #48,d5
.st_d5: move.w  d5,d6
        asl.w   #2,d6
        move.w  d7,d4
        sub.w   #160,d4
        muls.w  d6,d4
        asr.l   #7,d4
        move.w  proj_rel_y(pc),d5
        muls.w  d6,d5
        asr.l   #7,d5
        sub.w   #135,d6
        move.w  vbl_tick+2(pc),d0
        asr.w   #2,d0
        and.w   #255,d0
        move.w  #204,d1
        move.w  #192,d2
        lea     station_mesh_v(pc),a0
        lea     station_mesh_n(pc),a2
        lea     station_mesh_t(pc),a3
        jsr     vec3d_draw_mesh_3d
        ; Pulsujacy zloty beacon dokujacy Stacji Coriolis
        move.b  vbl_tick+3(pc),d0
        and.b   #3,d0
        bne.s   .chk_gate
        move.w  d7,d0
        move.w  #112,d1
        add.w   proj_rel_y(pc),d1
        move.b  #190,d6
        ; czysty obraz bez rozsypanych czasteczek

        ; 2. Brama Skokowa 3D (X=185, Y=75)
.chk_gate:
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
        move.w  #14,d2                  ; Z bramy = +14 (lekko nad plaszczyzna stacji)
        bsr.w   .project_space_pos
        tst.w   d5
        ble.s   .sp_keys
        cmp.w   #42,d5
        bgt.s   .gt_draw
        move.b  #1,gate_in_range
.gt_draw:
        cmp.w   #48,d5
        bge.s   .gt_d5
        moveq   #48,d5
.gt_d5: move.w  d5,d6
        asl.w   #2,d6
        move.w  d7,d4
        sub.w   #160,d4
        muls.w  d6,d4
        asr.l   #7,d4
        move.w  proj_rel_y(pc),d5
        muls.w  d6,d5
        asr.l   #7,d5
        sub.w   #135,d6
        move.w  #192,d0
        move.w  #192,d1
        move.w  vbl_tick+2(pc),d2
        and.w   #255,d2
        lea     gate_mesh_v(pc),a0
        lea     gate_mesh_n(pc),a2
        lea     gate_mesh_t(pc),a3
        jsr     vec3d_draw_mesh_3d
        ; Cyjanowy wir energii nadprzestrzennej wewnatrz Bramy Skokowej
        move.b  vbl_tick+3(pc),d0
        and.b   #1,d0
        bne.s   .sp_keys
        move.w  d7,d0
        move.w  #114,d1
        add.w   proj_rel_y(pc),d1
        move.b  #159,d6
        ; czysty obraz bez rozsypanych czasteczek

.sp_keys:
        ; Pasek aktywnego zlecenia na HUD (Y=18, X=84)
        move.b  active_contract_type(pc),d0
        beq.s   .no_hud_jb
        lea     chunky_buf+18*320+84,a3
        cmp.b   #2,d0
        bne.s   .hj_13
        lea     txt_job_bounty(pc),a2
        jsr     exo_hud_str
        moveq   #0,d0
        move.b  contract_kills(pc),d0
        add.b   #"0",d0
        jsr     exo_hud_chr
        lea     txt_job_b3(pc),a2
        jsr     exo_hud_str
        bra.s   .no_hud_jb
.hj_13: cmp.b   #3,d0
        bne.s   .hj_1
        lea     txt_job_smug(pc),a2
        bra.s   .hj_ds
.hj_1:  lea     txt_job_cour(pc),a2
.hj_ds: jsr     exo_hud_str
        moveq   #0,d0
        move.b  contract_target_sys(pc),d0
        and.w   #7,d0
        lsl.w   #2,d0
        lea     sys_names_tbl(pc),a1
        move.l  (a1,d0.w),a2
        jsr     exo_hud_str
.no_hud_jb:
        tst.b   station_in_range
        beq.s   .no_st_msg
        lea     txt_dock_prompt(pc),a2
        lea     chunky_buf+172*320+72,a3
        jsr     exo_hud_str
        cmp.b   #$14,kbd_last_press      ; Klawisz T = Dokuj w porcie!
        bne.s   .no_st_msg
        move.b  #$ff,kbd_last_press
        bsr.w   space_open_port_menu
.no_st_msg:
        tst.b   gate_in_range
        beq.s   .no_gt_msg
        lea     txt_gate_prompt(pc),a2
        lea     chunky_buf+182*320+64,a3
        jsr     exo_hud_str
        cmp.b   #$24,kbd_last_press      ; Klawisz G = Skok nadprzestrzenny!
        bne.s   .no_gt_msg
        move.b  #$ff,kbd_last_press
        bsr.w   space_hyperspace_jump
.no_gt_msg:
        movem.l (sp)+,d0-d7/a0-a5
        rts

.project_space_pos:
        ; Wejscie: d0=dx, d1=dy, d2=obj_z
        move.l  cam_z(pc),d3
        asr.l   #8,d3
        sub.w   d2,d3                   ; rel_z = cam_z - obj_z (dodatnie -> obiekt ponizej nas)
        move.w  d3,proj_rel_z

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
        blt.s   .pr_fail
        cmp.w   #220,d5
        bgt.s   .pr_fail
        muls.w  d3,d1
        muls.w  d4,d0
        sub.l   d0,d1
        asr.l   #8,d1
        cmp.w   #-220,d1
        blt.s   .pr_fail
        cmp.w   #220,d1
        bgt.s   .pr_fail
        asl.l   #7,d1
        divs.w  d5,d1
        add.w   #160,d1
        cmp.w   #-32,d1
        blt.s   .pr_fail
        cmp.w   #352,d1
        bgt.s   .pr_fail
        move.w  d1,d7

        ; Pionowe przesuniecie ekranowe Y od rel_z oraz user_pitch!
        move.w  proj_rel_z(pc),d0
        ext.l   d0
        asl.l   #6,d0
        divs.w  d5,d0
        add.w   user_pitch(pc),d0
        add.w   user_pitch(pc),d0
        cmp.w   #-110,d0
        blt.s   .pr_fail
        cmp.w   #85,d0
        bgt.s   .pr_fail
        move.w  d0,proj_rel_y
        rts
.pr_fail:
        moveq   #0,d5
        rts
proj_rel_z: dc.w 0
proj_rel_y: dc.w 0

; ============================================================================
; Kinowy Skok Nadprzestrzenny (Hyperspace Tunnel) do kolejnego ukladu (0..5)
; ============================================================================
space_hyperspace_jump:
        movem.l d0-d7/a0-a4,-(sp)
        cmp.w   #15,ship_fuel
        blt.w   .hj_end
        bsr.w   space_run_jump_gate_ipc
        sub.w   #15,ship_fuel
        jsr     exo_play_sfx_dock
        move.w  #16,d7
.hj_lp: jsr     wait_vbl
        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
.hj_cl: clr.l   (a0)+
        dbf     d0,.hj_cl
        lea     sin_tab,a1
        lea     chunky_buf,a0
        moveq   #47,d6
.ray_l: move.w  d6,d0
        mulu.w  #5,d0
        add.w   d7,d0
        and.w   #255,d0
        add.w   d0,d0
        move.w  (a1,d0.w),d1
        sub.w   #128,d0
        and.w   #510,d0
        move.w  (a1,d0.w),d2
        moveq   #12,d3
.seg_l: move.w  #48,d4
        sub.w   d7,d4
        add.w   d3,d4
        move.w  d1,d5
        muls.w  d4,d5
        asr.l   #7,d5
        add.w   #160,d5
        cmp.w   #2,d5
        blt.s   .seg_n
        cmp.w   #317,d5
        bgt.s   .seg_n
        move.w  d2,d0
        muls.w  d4,d0
        asr.l   #7,d0
        add.w   #128,d0
        cmp.w   #2,d0
        blt.s   .seg_n
        cmp.w   #253,d0
        bgt.s   .seg_n
        mulu.w  #320,d0
        add.w   d5,d0
        move.b  #159,(a0,d0.l)
        cmp.w   #8,d3
        blt.s   .seg_n
        move.b  #255,(a0,d0.l)
.seg_n: dbf     d3,.seg_l
        dbf     d6,.ray_l
        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga
        dbf     d7,.hj_lp

        addq.b  #1,current_system
        cmp.b   #6,current_system
        blt.s   .sys_ok
        clr.b   current_system
.sys_ok:bsr.w   space_apply_system_palette
        move.b  #1,in_space_mode
        move.l  #$00007800,cam_x
        move.l  #$00005800,cam_y
        ; Zrespawnuj eskadre piratow w nowym ukladzie
        lea     exo_drones,a0
        lea     exo_drone_hp,a1
        moveq   #7,d0
.rs_dr: clr.b   4(a0)
        move.b  #3,(a1)+
        addq.l  #6,a0
        dbf     d0,.rs_dr
        jsr     exo_play_sfx_ping
.hj_end:movem.l (sp)+,d0-d7/a0-a4
        rts

; ============================================================================
; Pelnoekranowy Terminal Portu Kosmicznego:
; Rynek 8 towarow + Tablica Zadan (Kurier / Lowca Nagrod / Przemyt) + Stocznia
; ============================================================================
space_open_port_menu:
        movem.l d0-d7/a0-a5,-(sp)
        clr.b   ship_throttle
        move.w  #100,player_shield
        jsr     exo_play_sfx_dock
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click

        ; Sprawdz, czy gracz wlasnie ukonczyl aktywne zlecenie w tym ukladzie!
        move.b  active_contract_type(pc),d0
        beq.s   .pm_lp
        cmp.b   #2,d0                 ; Typ 2 = Lowca Nagrod (3 piratow)
        bne.s   .chk_dlv
        cmp.b   #3,contract_kills
        blt.s   .pm_lp
        add.l   #900,colony_credits
        clr.b   active_contract_type
        clr.b   contract_kills
        jsr     exo_play_sfx_ping
        bra.s   .pm_lp
.chk_dlv:
        move.b  current_system(pc),d1
        cmp.b   contract_target_sys(pc),d1
        bne.s   .pm_lp
        cmp.b   #3,d0                 ; Typ 3 = Przemyt (+1200 CR)
        bne.s   .dlv_1
        add.l   #1200,colony_credits
        bra.s   .dlv_cl
.dlv_1: add.l   #650,colony_credits     ; Typ 1 = Kurier (+650 CR)
.dlv_cl:clr.b   active_contract_type
        jsr     exo_play_sfx_ping

.pm_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals

        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
.pm_cl: move.l  #$80808080,(a0)+
        dbf     d0,.pm_cl

        ; Zlota ramka terminala portu
        lea     chunky_buf+8*320+10,a0
        move.w  #299,d0
.pm_bd: move.b  #190,(a0,d0.w)
        move.b  #158,320(a0,d0.w)
        move.b  #190,238*320(a0,d0.w)
        dbf     d0,.pm_bd

        ; Naglowek stacji + nazwa ukladu
        lea     txt_port_hdr(pc),a2
        lea     chunky_buf+15*320+18,a3
        jsr     exo_hud_str
        moveq   #0,d0
        move.b  current_system(pc),d0
        and.w   #7,d0
        lsl.w   #2,d0
        lea     sys_names_tbl(pc),a1
        move.l  (a1,d0.w),a2
        lea     chunky_buf+15*320+196,a3
        jsr     exo_hud_str

        ; Sekcja 1: Rynek 8 towarow (wybor [7]/[8], kup [1], sprzedaj [2])
        lea     txt_port_m1(pc),a2
        lea     chunky_buf+34*320+18,a3
        jsr     exo_hud_str
        moveq   #0,d0
        move.b  selected_good(pc),d0
        and.w   #7,d0
        lsl.w   #2,d0
        lea     goods_names_tbl(pc),a1
        move.l  (a1,d0.w),a2
        lea     chunky_buf+46*320+30,a3
        jsr     exo_hud_str
        ; Cena wybranego towaru w tym ukladzie
        bsr.w   .calc_good_price
        move.l  d2,-(sp)
        lea     txt_price_lbl(pc),a2
        lea     chunky_buf+46*320+176,a3
        jsr     exo_hud_str
        move.l  (sp)+,d2
        bsr.w   .pr_3d
        lea     txt_cr_sfx(pc),a2
        jsr     exo_hud_str

        ; Sekcja 2: Tablica Zadan / Kontraktow ([3] Pobierz nowe zadanie)
        lea     txt_port_m3_job(pc),a2
        lea     chunky_buf+66*320+18,a3
        jsr     exo_hud_str
        lea     chunky_buf+78*320+30,a3
        move.b  active_contract_type(pc),d0
        bne.s   .jb_act
        lea     txt_job_none(pc),a2
        jsr     exo_hud_str
        bra.s   .jb_dn
.jb_act:cmp.b   #2,d0
        bne.s   .jb_c13
        lea     txt_job_bounty(pc),a2
        jsr     exo_hud_str
        moveq   #0,d0
        move.b  contract_kills(pc),d0
        add.b   #"0",d0
        jsr     exo_hud_chr
        lea     txt_job_b3(pc),a2
        jsr     exo_hud_str
        bra.s   .jb_dn
.jb_c13:cmp.b   #3,d0
        bne.s   .jb_c1
        lea     txt_job_smug(pc),a2
        bra.s   .jb_dst
.jb_c1: lea     txt_job_cour(pc),a2
.jb_dst:jsr     exo_hud_str
        moveq   #0,d0
        move.b  contract_target_sys(pc),d0
        and.w   #7,d0
        lsl.w   #2,d0
        lea     sys_names_tbl(pc),a1
        move.l  (a1,d0.w),a2
        jsr     exo_hud_str
.jb_dn:

        ; Sekcja 3: Stocznia [4], Serwis [5], Skok [6]
        lea     txt_port_m4_upg(pc),a2
        lea     chunky_buf+98*320+18,a3
        jsr     exo_hud_str
        lea     txt_port_m5_srv(pc),a2
        lea     chunky_buf+112*320+18,a3
        jsr     exo_hud_str
        lea     txt_port_m6_jmp(pc),a2
        lea     chunky_buf+126*320+18,a3
        jsr     exo_hud_str

        ; Telemetria pilota na dole ekranu (Y=154..228)
        lea     exo_lbl_cr(pc),a2
        lea     chunky_buf+156*320+18,a3
        jsr     exo_hud_str
        move.l  colony_credits(pc),d2
        bsr.w   .pr_4d
        addq.l  #8,a3
        lea     lbl_fuel(pc),a2
        jsr     exo_hud_str
        moveq   #0,d2
        move.w  ship_fuel(pc),d2
        bsr.w   .pr_3d
        addq.l  #8,a3
        lea     lbl_crg(pc),a2
        jsr     exo_hud_str
        moveq   #0,d2
        move.b  cargo_used(pc),d2
        bsr.w   .pr_2d
        move.b  #"/",d0
        jsr     exo_hud_chr
        moveq   #0,d2
        move.b  cargo_cap(pc),d2
        bsr.w   .pr_2d

        lea     txt_port_upg(pc),a2
        lea     chunky_buf+174*320+18,a3
        jsr     exo_hud_str
        moveq   #0,d0
        move.b  ship_upg_lvl(pc),d0
        add.b   #"0",d0
        jsr     exo_hud_chr

        lea     txt_port_exit(pc),a2
        lea     chunky_buf+218*320+18,a3
        jsr     exo_hud_str

        move.b  #120,mouse_active
        jsr     thea1200_draw_mouse_cursor
        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga

        tst.b   mouse_lmb_click
        beq.w   .pm_kb
        clr.b   mouse_lmb_click
        move.w  mouse_y(pc),d1
        cmp.w   #42,d1
        blt.s   .pm_kb
        cmp.w   #58,d1
        bgt.s   .mc2
        move.b  #$01,kbd_last_press
        bra.s   .pm_kb
.mc2:   cmp.w   #64,d1
        blt.s   .pm_kb
        cmp.w   #88,d1
        bgt.s   .mc3
        move.b  #$03,kbd_last_press
        bra.s   .pm_kb
.mc3:   cmp.w   #96,d1
        blt.s   .pm_kb
        cmp.w   #108,d1
        bgt.s   .mc4
        move.b  #$04,kbd_last_press
        bra.s   .pm_kb
.mc4:   cmp.w   #110,d1
        blt.s   .pm_kb
        cmp.w   #122,d1
        bgt.s   .mc5
        move.b  #$05,kbd_last_press
        bra.s   .pm_kb
.mc5:   cmp.w   #124,d1
        blt.s   .pm_kb
        cmp.w   #138,d1
        bgt.s   .mc6
        move.b  #$06,kbd_last_press
        bra.s   .pm_kb
.mc6:   cmp.w   #212,d1
        blt.s   .pm_kb
        move.b  #$40,kbd_last_press
.pm_kb: move.b  kbd_last_press(pc),d0
        cmp.b   #$ff,d0
        beq.w   .pm_lp
        move.b  #$ff,kbd_last_press

        cmp.b   #$07,d0                 ; 7 = Poprzedni towar
        bne.s   .ck_8
        subq.b  #1,selected_good
        and.b   #7,selected_good
        bra.w   .pm_lp
.ck_8:  cmp.b   #$08,d0                 ; 8 = Nastepny towar
        bne.s   .ck_1
        addq.b  #1,selected_good
        and.b   #7,selected_good
        bra.w   .pm_lp

.ck_1:  cmp.b   #$01,d0                 ; 1 = Kup 1 tone wybranego towaru
        bne.s   .ck_2
        move.b  cargo_used(pc),d1
        cmp.b   cargo_cap(pc),d1
        bge.w   .pm_lp
        bsr.w   .calc_good_price
        cmp.l   colony_credits(pc),d2
        bgt.w   .pm_lp
        sub.l   d2,colony_credits
        addq.b  #1,cargo_used
        jsr     exo_play_sfx_ping
        bra.w   .pm_lp

.ck_2:  cmp.b   #$02,d0                 ; 2 = Sprzedaj 1 tone z marza +25%
        bne.s   .ck_3
        tst.b   cargo_used
        beq.w   .pm_lp
        bsr.w   .calc_good_price
        add.l   #25,d2
        add.l   d2,colony_credits
        subq.b  #1,cargo_used
        jsr     exo_play_sfx_ping
        bra.w   .pm_lp

.ck_3:  cmp.b   #$03,d0                 ; 3 = Pobierz nowe zadanie z Tablicy Zadan!
        bne.s   .ck_4
        addq.b  #1,job_board_seed
        move.b  job_board_seed(pc),d1
        and.b   #3,d1
        bne.s   .jb_nz
        moveq   #1,d1
.jb_nz: move.b  d1,active_contract_type
        clr.b   contract_kills
        move.b  current_system(pc),d2
        addq.b  #2,d2
        cmp.b   #6,d2
        blt.s   .jb_s
        subq.b  #6,d2
.jb_s:  move.b  d2,contract_target_sys
        jsr     exo_play_sfx_ping
        bra.w   .pm_lp

.ck_4:  cmp.b   #$04,d0                 ; 4 = Stocznia: Ulepsz statek (300 CR)
        bne.s   .ck_5
        cmp.b   #4,ship_upg_lvl
        bge.w   .pm_lp
        cmp.l   #300,colony_credits
        blt.w   .pm_lp
        sub.l   #300,colony_credits
        addq.b  #1,ship_upg_lvl
        addq.b  #8,cargo_cap
        move.w  #100,player_shield
        move.w  #100,weapon_energy
        jsr     exo_play_sfx_dock
        bra.w   .pm_lp

.ck_5:  cmp.b   #$05,d0                 ; 5 = Serwis + Zapis gry (40 CR)
        bne.s   .ck_6
        cmp.l   #40,colony_credits
        blt.s   .sv_onl
        sub.l   #40,colony_credits
        move.w  #100,ship_fuel
        move.w  #100,player_shield
.sv_onl:jsr     exo_save_game
        jsr     exo_play_sfx_ping
        bra.w   .pm_lp

.ck_6:  cmp.b   #$06,d0                 ; 6 = Skok nadprzestrzenny do kolejnego ukladu
        bne.s   .ck_ex
        bsr.w   space_hyperspace_jump
        bra.s   .pm_out

.ck_ex: cmp.b   #$40,d0                 ; Spacja / ESC = Wylot na orbite
        beq.s   .pm_out
        cmp.b   #$45,d0
        bne.w   .pm_lp
.pm_out:clr.b   kbd_matrix+$45
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
        movem.l (sp)+,d0-d7/a0-a5
        rts

; Wylicza dynamiczna cene towaru (selected_good 0..7) w ukladzie (current_system 0..5) -> d2.l
.calc_good_price:
        moveq   #0,d0
        move.b  selected_good(pc),d0
        and.w   #7,d0
        add.w   d0,d0
        lea     goods_base_prices(pc),a0
        move.w  (a0,d0.w),d2
        moveq   #0,d1
        move.b  current_system(pc),d1
        move.b  selected_good(pc),d0
        eor.b   d0,d1
        and.w   #7,d1
        mulu.w  #15,d1
        add.w   d1,d2
        ext.l   d2
        rts

.pr_4d: cmp.l   #9999,d2
        ble.s   .p4_ok
        move.l  #9999,d2
.p4_ok: divu.w  #1000,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     exo_hud_chr
        swap    d2
        and.l   #$ffff,d2
.pr_3d: divu.w  #100,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     exo_hud_chr
        swap    d2
        and.l   #$ffff,d2
.pr_2d: divu.w  #10,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     exo_hud_chr
        swap    d2
        move.b  d2,d0
        add.b   #"0",d0
        jmp     exo_hud_chr

station_in_range:     dc.b 0
gate_in_range:        dc.b 0
ship_upg_lvl:         dc.b 1
selected_good:        dc.b 0
active_contract_type: dc.b 0            ; 0=brak, 1=Kurier, 2=Lowca Nagrod, 3=Przemyt
contract_target_sys:  dc.b 0
contract_kills:       dc.b 0
job_board_seed:       dc.b 0
customs_timer:        dc.w 0
        even

goods_base_prices:
        dc.w 40, 65, 110, 95, 50, 160, 210, 260
goods_names_tbl:
        dc.l gd_0,gd_1,gd_2,gd_3,gd_4,gd_5,gd_6,gd_7

        IFD LANG_PL
gd_0: dc.b "1. ZYWNOSC",0
gd_1: dc.b "2. RUDA METALI",0
gd_2: dc.b "3. ELEKTRONIKA",0
gd_3: dc.b "4. MEDYCYNA",0
gd_4: dc.b "5. PALIWO",0
gd_5: dc.b "6. BRON*",0
gd_6: dc.b "7. KONTRABANDA*",0
gd_7: dc.b "8. RELIKTY AETHERU",0
txt_dock_prompt: dc.b "[T] DOKUJ W PORCIE STACJI ",0
txt_gate_prompt: dc.b "[G] SKOK NADPRZESTRZENNY",0
txt_port_hdr:    dc.b "PORT KOSMICZNY //",0
txt_port_m1:     dc.b "[7/8] TOWAR  [1] KUP  [2] SPRZEDAJ",0
txt_price_lbl:   dc.b "CENA: ",0
txt_cr_sfx:      dc.b " CR",0
txt_port_m3_job: dc.b "[3] TABLICA ZADAN (POBIERZ MISJE):",0
txt_job_none:    dc.b "BRAK AKTYWNEGO ZLECENIA",0
txt_job_bounty:  dc.b "LOWCA NAGROD: PIRACI ",0
txt_job_b3:      dc.b "/3 (+900CR)",0
txt_job_cour:    dc.b "KURIER -> ",0
txt_job_smug:    dc.b "PRZEMYT* -> ",0
txt_port_m4_upg: dc.b "[4] STOCZNIA: ULEPSZ STATEK (300CR)",0
txt_port_m5_srv: dc.b "[5] SERWIS + ZAPIS PILOTA (40CR)",0
txt_port_m6_jmp: dc.b "[6] SKOK NADPRZESTRZENNY",0
txt_port_upg:    dc.b "KLASA STATKU MK-",0
txt_port_exit:   dc.b "[SPACJA / ESC] WYLOT NA ORBITE",0
        ELSE
gd_0: dc.b "1. FOOD RATIONS",0
gd_1: dc.b "2. METAL ORE",0
gd_2: dc.b "3. ELECTRONICS",0
gd_3: dc.b "4. MEDICINE",0
gd_4: dc.b "5. STAR FUEL",0
gd_5: dc.b "6. WEAPONS*",0
gd_6: dc.b "7. CONTRABAND*",0
gd_7: dc.b "8. AETHER RELICS",0
txt_dock_prompt: dc.b "[T] DOCK AT ORBITAL STATION",0
txt_gate_prompt: dc.b "[G] ENGAGE HYPERSPACE JUMP",0
txt_port_hdr:    dc.b "SPACEPORT TERMINAL //",0
txt_port_m1:     dc.b "[7/8] ITEM   [1] BUY  [2] SELL",0
txt_price_lbl:   dc.b "PRICE: ",0
txt_cr_sfx:      dc.b " CR",0
txt_port_m3_job: dc.b "[3] MISSION BOARD (ACCEPT CONTRACT):",0
txt_job_none:    dc.b "NO ACTIVE CONTRACT",0
txt_job_bounty:  dc.b "BOUNTY: PIRATES ",0
txt_job_b3:      dc.b "/3 (+900CR)",0
txt_job_cour:    dc.b "COURIER -> ",0
txt_job_smug:    dc.b "SMUGGLE* -> ",0
txt_port_m4_upg: dc.b "[4] SHIPYARD: UPGRADE SHIP (300CR)",0
txt_port_m5_srv: dc.b "[5] REFUEL + SAVE PILOT (40CR)",0
txt_port_m6_jmp: dc.b "[6] ENGAGE HYPERSPACE JUMP",0
txt_port_upg:    dc.b "VESSEL CLASS MK-",0
txt_port_exit:   dc.b "[SPACE / ESC] LAUNCH TO ORBIT",0
        ENDC
        even

station_mesh_v:
        dc.w 14
        dc.w   0,-22,  0,   0, 22,  0
        dc.w -18, -8,-18,  18, -8,-18,  18, -8, 18, -18, -8, 18
        dc.w -18,  8,-18,  18,  8,-18,  18,  8, 18, -18,  8, 18
        dc.w -30,  0,  0,  30,  0,  0,   0,  0,-30,   0,  0, 30
station_mesh_n:
        dc.w 14
        dc.w   0,-250,  0,   0, 250,  0
        dc.w -160,-80,-160, 160,-80,-160, 160,-80, 160, -160,-80, 160
        dc.w -160, 80,-160, 160, 80,-160, 160, 80, 160, -160, 80, 160
        dc.w -250,  0,  0, 250,  0,  0,   0,  0,-250,   0,  0, 250
station_mesh_t:
        dc.w 24
        dc.w 0,2,3,1, 0,3,4,2, 0,4,5,1, 0,5,2,2
        dc.w 2,6,7,2, 2,7,3,2, 3,7,8,0, 3,8,4,0
        dc.w 4,8,9,2, 4,9,5,2, 5,9,6,0, 5,6,2,0
        dc.w 1,7,6,1, 1,8,7,2, 1,9,8,1, 1,6,9,2
        dc.w 10,2,6,3, 10,6,2,3, 11,3,7,3, 11,7,3,3
        dc.w 12,2,3,1, 12,3,2,1, 13,4,5,1, 13,5,4,1

gate_mesh_v:
        dc.w 16
        dc.w -11,-26, 0,  11,-26, 0,  26,-11, 0,  26, 11, 0
        dc.w  11, 26, 0, -11, 26, 0, -26, 11, 0, -26,-11, 0
        dc.w  -7,-17, 5,   7,-17, 5,  17, -7, 5,  17,  7, 5
        dc.w   7, 17, 5,  -7, 17, 5, -17,  7, 5, -17, -7, 5
gate_mesh_n:
        dc.w 16
        dc.w -100,-220,-80, 100,-220,-80, 220,-100,-80, 220,100,-80
        dc.w  100, 220,-80,-100, 220,-80,-220, 100,-80,-220,-100,-80
        dc.w  -80,-160,180,  80,-160,180, 160, -80,180, 160, 80,180
        dc.w   80, 160,180, -80, 160,180,-160,  80,180,-160,-80,180
gate_mesh_t:
        dc.w 16
        dc.w 0,1,9,3, 0,9,8,3, 1,2,10,1, 1,10,9,1
        dc.w 2,3,11,3, 2,11,10,3, 3,4,12,1, 3,12,11,1
        dc.w 4,5,13,3, 4,13,12,3, 5,6,14,1, 5,14,13,1
        dc.w 6,7,15,3, 6,15,14,3, 7,0,8,1, 7,8,15,1

; ============================================================================
; Przerywnik Wektorowy IPC (EngineIPCBlock VECT) przed Skokiem Nadprzestrzennym
; ============================================================================
space_run_jump_gate_ipc:
        movem.l d0-d3/a0,-(sp)
        clr.b   kbd_held_raw
        moveq   #8,d2
.jipc_db:
        jsr     wait_vbl
        dbf     d2,.jipc_db
        lea     jump_ipc_block,a0
        move.l  #IPC_MAGIC_ID,IPC_MAGIC(a0)
        move.w  #IPC_MODE_COLOR,IPC_MODE(a0)
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),IPC_FLAGS(a0)
        move.l  #jump_eon_frames,IPC_SCENE_PTR(a0)
        move.w  #120,IPC_FRAME_CNT(a0)
        move.l  #jump_ipc_texts,IPC_TEXTS_PTR(a0)
        jsr     vec_play_ipc_cutscene
        clr.w   cine_bar_h
        lea     jump_ipc_block,a0
        cmp.w   #IPC_ST_CHOICE,IPC_STATUS_OUT(a0)
        bne.s   .jipc_ok
        cmp.w   #2,IPC_CHOICE_OUT(a0)
        bne.s   .jipc_ok
        add.l   #150,colony_credits
        addq.b  #1,current_system
        move.b  #10,shield_flash
        jsr     exo_play_sfx_beam
.jipc_ok:
        movem.l (sp)+,d0-d3/a0
        rts

        section fastram_data,data
        even
jump_ipc_block:
        dc.l    IPC_MAGIC_ID
        dc.w    IPC_MODE_COLOR
        dc.w    (IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP)
        dc.l    jump_eon_frames
        dc.w    120
        dc.l    0,0
        dc.w    0
        dc.l    0
        dc.l    jump_ipc_texts
        dc.l    0,0
        dcb.b   24,0

jump_ipc_texts:
        dc.l    jipc_l1,jipc_l2,jipc_l3

        IFD LANG_PL
jipc_l1: dc.b   "BRAMA SKOKOWA: ANALIZA TUNELU",0
jipc_l2: dc.b   "[1] BEZPIECZNY KORYTARZ (15 FUEL)",0
jipc_l3: dc.b   "[2] RYZYKOWNY SKROT (+150 CR)",0
        ELSE
jipc_l1: dc.b   "JUMP GATE: TUNNEL ANALYSIS",0
jipc_l2: dc.b   "[1] SAFE CORRIDOR (15 FUEL)",0
jipc_l3: dc.b   "[2] RISKY SHORTCUT (+150 CR)",0
        ENDC
        even

jump_eon_frames:
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7
        dc.l j_f0,j_f1,j_f2,j_f3,j_f4,j_f5,j_f6,j_f7

j_f0:   dc.w 128,4, 20,16, 300,16, 300,176, 20,176
        dc.w 130,8, 125,35, 195,35, 225,65, 225,115, 195,145, 125,145, 95,115, 95,65
        dc.w 158,8, 133,43, 187,43, 213,69, 213,111, 187,137, 133,137, 107,111, 107,69
        dc.w 132,8, 141,51, 179,51, 201,73, 201,107, 179,129, 141,129, 119,107, 119,73
        dc.w 159,4, 152,82, 168,82, 168,98, 152,98
        dc.w 154,3, 160,115, 196,148, 160,138
        dc.w 152,3, 160,115, 160,138, 124,148
        dc.w 190,3, 155,138, 165,138, 160,152, -1
j_f1:   dc.w 128,4, 20,16, 300,16, 300,176, 20,176
        dc.w 132,8, 120,30, 200,30, 232,62, 232,118, 200,150, 120,150, 88,118, 88,62
        dc.w 159,8, 129,39, 191,39, 219,67, 219,113, 191,141, 129,141, 101,113, 101,67
        dc.w 134,8, 138,48, 182,48, 206,72, 206,108, 182,132, 138,132, 114,108, 114,72
        dc.w 190,4, 148,78, 172,78, 172,102, 148,102
        dc.w 154,3, 160,108, 190,136, 160,128
        dc.w 152,3, 160,108, 160,128, 130,136
        dc.w 255,3, 156,128, 164,128, 160,140, -1
j_f2:   dc.w 128,4, 20,16, 300,16, 300,176, 20,176
        dc.w 134,8, 114,24, 206,24, 242,60, 242,120, 206,156, 114,156, 78,120, 78,60
        dc.w 158,8, 124,34, 196,34, 228,66, 228,114, 196,146, 124,146, 92,114, 92,66
        dc.w 152,8, 134,44, 186,44, 214,72, 214,108, 186,136, 134,136, 106,108, 106,72
        dc.w 255,4, 144,74, 176,74, 176,106, 144,106
        dc.w 154,3, 160,102, 184,124, 160,118
        dc.w 152,3, 160,102, 160,118, 136,124
        dc.w 190,3, 157,118, 163,118, 160,128, -1
j_f3:   dc.w 128,4, 20,16, 300,16, 300,176, 20,176
        dc.w 152,8, 106,18, 214,18, 254,58, 254,122, 214,162, 106,162, 66,122, 66,58
        dc.w 190,8, 118,28, 202,28, 238,64, 238,116, 202,152, 118,152, 82,116, 82,64
        dc.w 158,8, 130,38, 190,38, 222,70, 222,110, 190,142, 130,142, 98,110, 98,70
        dc.w 159,4, 140,70, 180,70, 180,110, 140,110
        dc.w 154,3, 160,96, 178,113, 160,108
        dc.w 152,3, 160,96, 160,108, 142,113
        dc.w 255,3, 158,108, 162,108, 160,116, -1
j_f4:   dc.w 128,4, 20,16, 300,16, 300,176, 20,176
        dc.w 154,8, 96,16, 224,16, 268,54, 268,126, 224,168, 96,168, 52,126, 52,54
        dc.w 255,8, 110,22, 210,22, 250,62, 250,118, 210,158, 110,158, 70,118, 70,62
        dc.w 159,8, 124,34, 196,34, 232,70, 232,110, 196,146, 124,146, 88,110, 88,70
        dc.w 190,4, 136,66, 184,66, 184,114, 136,114
        dc.w 154,3, 160,92, 172,104, 160,100
        dc.w 152,3, 160,92, 160,100, 148,104, -1
j_f5:   dc.w 128,4, 20,16, 300,16, 300,176, 20,176
        dc.w 158,8, 84,16, 236,16, 284,50, 284,130, 236,172, 84,172, 36,130, 36,50
        dc.w 190,8, 100,18, 220,18, 264,60, 264,120, 220,162, 100,162, 56,120, 56,60
        dc.w 158,8, 118,28, 202,28, 242,68, 242,112, 202,152, 118,152, 78,112, 78,68
        dc.w 255,4, 142,72, 178,72, 178,108, 142,108
        dc.w 255,3, 160,88, 167,96, 153,96, -1
j_f6:   dc.w 128,4, 20,16, 300,16, 300,176, 20,176
        dc.w 159,8, 70,16, 250,16, 296,46, 296,134, 250,174, 70,174, 24,134, 24,46
        dc.w 158,8, 90,16, 230,16, 278,56, 278,124, 230,166, 90,166, 42,124, 42,56
        dc.w 190,8, 110,22, 210,22, 254,64, 254,116, 210,158, 110,158, 66,116, 66,64
        dc.w 159,4, 148,78, 172,78, 172,102, 148,102, -1
j_f7:   dc.w 128,4, 20,16, 300,16, 300,176, 20,176
        dc.w 134,8, 56,16, 264,16, 300,42, 300,138, 264,174, 56,174, 20,138, 20,42
        dc.w 159,8, 78,16, 242,16, 290,52, 290,128, 242,170, 78,170, 30,128, 30,52
        dc.w 255,8, 102,18, 218,18, 266,60, 266,120, 218,162, 102,162, 54,120, 54,60
        dc.w 190,4, 152,82, 168,82, 168,98, 152,98, -1

        section code,code
