        section code,code
FS2_MAX_SHIPS   equ 14
FS2_SHIP_SIZE   equ 32
FS2_MAX_BOLTS   equ 16
FS2_BOLT_SIZE   equ 24

fs2_render_space_skybox:
        movem.l d0-d7/a0-a2,-(sp)
        jsr     clear_chunky

        ; Oblicz predkosc lotu d5 (bazowa + przepustnica + dopalacz SPACE)
        moveq   #0,d5
        move.b  ship_throttle,d5
        lsr.w   #3,d5
        addq.w  #3,d5
        tst.b   boost_held
        beq.s   .no_bst
        add.w   #18,d5
.no_bst:
        ; Delta obrotu kamery (yaw/pitch) przesuwa pyl w przestrzeni
        move.w  cam_yaw_10,d4
        move.w  d4,d0
        sub.w   fs2_prev_yaw(pc),d4
        move.w  d0,fs2_prev_yaw
        asl.w   #3,d4

        move.w  cam_pitch,d6
        move.w  d6,d0
        sub.w   fs2_prev_pitch(pc),d6
        move.w  d0,fs2_prev_pitch
        asl.w   #3,d6

        lea     chunky_buf,a0
        lea     fs2_dust_pool(pc),a1
        moveq   #95,d7                  ; 96 czasteczek 3D w przestrzeni
.dp_lp: move.w  (a1),d0                 ; x (-512..511)
        move.w  2(a1),d1                ; y (-384..383)
        move.w  4(a1),d2                ; z (16..512)

        sub.w   d4,d0
        add.w   d6,d1
        sub.w   d5,d2
        cmp.w   #18,d2
        bgt.s   .dp_ok
        add.w   #490,d2
.dp_ok: move.w  d0,(a1)+
        move.w  d1,(a1)+
        move.w  d2,(a1)+

        ; Rzut perspektywiczny 3D na wizjer kokpitu (320, 155)
        ext.l   d0
        asl.l   #7,d0
        divs.w  d2,d0
        add.w   #320,d0
        bmi.s   .dp_nx
        cmp.w   #638,d0
        bge.s   .dp_nx

        ext.l   d1
        asl.l   #7,d1
        divs.w  d2,d1
        add.w   #155,d1
        bmi.s   .dp_nx
        cmp.w   #308,d1
        bge.s   .dp_nx

        mulu.w  #640,d1
        add.w   d0,d1
        cmp.w   #160,d2
        bgt.s   .dp_far
        move.b  #255,(a0,d1.l)          ; Bliska czasteczka + smuga predkosci
        move.b  #158,1(a0,d1.l)
        tst.b   boost_held
        beq.s   .dp_nx
        move.b  #158,640(a0,d1.l)
        bra.s   .dp_nx
.dp_far:move.b  #92,(a0,d1.l)
.dp_nx: dbf     d7,.dp_lp
        movem.l (sp)+,d0-d7/a0-a2
        rts

fs2_prev_yaw:   dc.w 0
fs2_prev_pitch: dc.w 0
fs2_dust_pool:
        dc.w    -453,-347,24
        dc.w    -280,-208,29
        dc.w    -107,-69,34
        dc.w    66,70,39
        dc.w    239,209,44
        dc.w    412,348,49
        dc.w    -439,-281,54
        dc.w    -266,-142,59
        dc.w    -93,-3,64
        dc.w    80,136,69
        dc.w    253,275,74
        dc.w    426,-354,79
        dc.w    -425,-215,84
        dc.w    -252,-76,89
        dc.w    -79,63,94
        dc.w    94,202,99
        dc.w    267,341,104
        dc.w    440,-288,109
        dc.w    -411,-149,114
        dc.w    -238,-10,119
        dc.w    -65,129,124
        dc.w    108,268,129
        dc.w    281,-361,134
        dc.w    454,-222,139
        dc.w    -397,-83,144
        dc.w    -224,56,149
        dc.w    -51,195,154
        dc.w    122,334,159
        dc.w    295,-295,164
        dc.w    468,-156,169
        dc.w    -383,-17,174
        dc.w    -210,122,179
        dc.w    -37,261,184
        dc.w    136,-368,189
        dc.w    309,-229,194
        dc.w    482,-90,199
        dc.w    -369,49,204
        dc.w    -196,188,209
        dc.w    -23,327,214
        dc.w    150,-302,219
        dc.w    323,-163,224
        dc.w    496,-24,229
        dc.w    -355,115,234
        dc.w    -182,254,239
        dc.w    -9,-375,244
        dc.w    164,-236,249
        dc.w    337,-97,254
        dc.w    510,42,259
        dc.w    -341,181,264
        dc.w    -168,320,269
        dc.w    5,-309,274
        dc.w    178,-170,279
        dc.w    351,-31,284
        dc.w    -500,108,289
        dc.w    -327,247,294
        dc.w    -154,-382,299
        dc.w    19,-243,304
        dc.w    192,-104,309
        dc.w    365,35,314
        dc.w    -486,174,319
        dc.w    -313,313,324
        dc.w    -140,-316,329
        dc.w    33,-177,334
        dc.w    206,-38,339
        dc.w    379,101,344
        dc.w    -472,240,349
        dc.w    -299,379,354
        dc.w    -126,-250,359
        dc.w    47,-111,364
        dc.w    220,28,369
        dc.w    393,167,374
        dc.w    -458,306,379
        dc.w    -285,-323,384
        dc.w    -112,-184,389
        dc.w    61,-45,394
        dc.w    234,94,399
        dc.w    407,233,404
        dc.w    -444,372,409
        dc.w    -271,-257,414
        dc.w    -98,-118,419
        dc.w    75,21,424
        dc.w    248,160,429
        dc.w    421,299,434
        dc.w    -430,-330,439
        dc.w    -257,-191,444
        dc.w    -84,-52,449
        dc.w    89,87,454
        dc.w    262,226,459
        dc.w    435,365,464
        dc.w    -416,-264,469
        dc.w    -243,-125,474
        dc.w    -70,14,479
        dc.w    103,153,484
        dc.w    276,292,489
        dc.w    449,-337,494
        dc.w    -402,-198,499
        even


fs2_update_and_draw_world:
        movem.l d0-d7/a0-a5,-(sp)
        jsr     clear_zbuffer_v2
        move.b  #1,vec_cockpit_mode
        clr.w   vec_cam_x
        clr.w   vec_cam_y
        clr.w   vec_cam_z
        move.w  #90,vec_light_x
        move.w  #140,vec_light_y
        move.w  #-240,vec_light_z
        move.w  #4,vec_light_boost
        clr.b   target_locked

        ; Klawisz V ($34) = wezwanie statku wsparcia TCS Support (tarcze + rakiety 100%)
.chk_sup:
        cmp.b   #$34,kbd_held_raw
        bne.s   .chk_pay
        move.b  #$ff,kbd_held_raw
        move.w  af_max_shield,player_shield
        move.w  #256,weapon_energy
        clr.w   fs2_msl_cd
        move.w  #1,fs2_msg_id
        move.w  #150,fs2_msg_timer
        jsr     fs2_play_laser_sfx
        bra.w   .chk_e
        ; Wyplata +150 CR za kazde nowe zestrzelenie wroga
.chk_pay:
        move.w  fs2_kills,d0
        sub.w   af_paid_kills,d0
        ble.s   .chk_auto_d
        add.w   d0,af_paid_kills
        mulu.w  #150,d0
        add.l   d0,af_credits

        ; Wyciszenie auto-doku po wyjsciu z terminala (zapobiega petli ponownego dokowania)
        tst.w   af_dock_cd
        beq.s   .chk_auto_d
        subq.w  #1,af_dock_cd
        bra.s   .chk_jump

        ; Automatyczne dokowanie po bliskim podlocie (< 620) do Stacji Coriolis (typ 4) lub Bramy (typ 5)
.chk_auto_d:
        moveq   #4,d0
        bsr.w   af_find_obj_by_type
        cmp.l   #620,d0
        bgt.s   .chk_auto_g
        move.w  #180,af_dock_cd
        jsr     af_dock_station_terminal
        bra.w   .chk_e
.chk_auto_g:
        moveq   #5,d0
        bsr.w   af_find_obj_by_type
        cmp.l   #620,d0
        bgt.s   .chk_jump
        move.w  #180,af_dock_cd
        jsr     af_jumpgate_computer
        bra.w   .chk_e

        ; Klawisz G ($24): 1. wcisniecie zaznacza Brame 3D; ponowne [G] lub podlot (< 1100) otwiera Komputer Skokow!
.chk_jump:
        cmp.b   #$24,kbd_held_raw
        bne.s   .chk_dock
        move.b  #$ff,kbd_held_raw
        moveq   #5,d0
        bsr.w   af_find_obj_by_type
        cmp.w   fs2_locked_idx,d1
        beq.s   .do_jump
        cmp.l   #1100,d0
        ble.s   .do_jump
        move.w  d1,fs2_locked_idx
        move.w  #12,fs2_msg_id
        move.w  #120,fs2_msg_timer
        bra.w   .no_tgt
.do_jump:
        move.w  d1,fs2_locked_idx
        move.w  #180,af_dock_cd
        jsr     af_jumpgate_computer
        bra.w   .chk_e

        ; Klawisz D ($22): 1. wcisniecie zaznacza Stacje Coriolis; ponowne [D] lub podlot (< 1100) otwiera Hangar!
.chk_dock:
        cmp.b   #$22,kbd_held_raw
        bne.s   .chk_e
        move.b  #$ff,kbd_held_raw
        moveq   #4,d0
        bsr.w   af_find_obj_by_type
        cmp.w   fs2_locked_idx,d1
        beq.s   .do_dock
        cmp.l   #1100,d0
        ble.s   .do_dock
        move.w  d1,fs2_locked_idx
        move.w  #11,fs2_msg_id
        move.w  #120,fs2_msg_timer
        bra.w   .no_tgt
.do_dock:
        move.w  d1,fs2_locked_idx
        move.w  #180,af_dock_cd
        jsr     af_dock_station_terminal

.chk_e:
        ; Klawisz E ($12) = auto-namierzanie najblizszego wroga
        cmp.b   #$12,kbd_held_raw
        bne.s   .chk_tk
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_target_nearest_enemy
        bra.s   .no_tgt

        ; Klawisz T ($14) = cykliczne przelaczanie WYLACZNIE zywych wrogow (FACTION == 1)
.chk_tk:cmp.b   #$14,kbd_held_raw
        bne.s   .chk_valid_t
        move.b  #$ff,kbd_held_raw
        moveq   #FS2_MAX_SHIPS-1,d7
.nxt_t: subq.w  #1,fs2_locked_idx
        bpl.s   .chk_t
        move.w  #FS2_MAX_SHIPS-1,fs2_locked_idx
.chk_t: move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        tst.w   24(a0,d0.w)
        ble.s   .t_step
        cmp.b   #4,28(a0,d0.w)          ; pomin Stacje Coriolis i Brame Skokowa
        bge.s   .t_step
        cmp.b   #1,29(a0,d0.w)          ; czy to wrog (FACTION == 1)?
        beq.s   .no_tgt
.t_step:dbf     d7,.nxt_t
        bra.s   .re_tgt

        ; Jesli aktualny cel nie zyje LUB jest sojusznikiem (type < 4 i team == 0), namierz najblizszego wroga!
.chk_valid_t:
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        tst.w   24(a0,d0.w)
        ble.s   .re_tgt
        cmp.b   #4,28(a0,d0.w)          ; Brama 3D (5) i Stacja Coriolis (4) zaznaczone recznie [G]/[D] pozostaja aktywne!
        bge.s   .no_tgt
        cmp.b   #1,29(a0,d0.w)          ; czy to wrog (FACTION == 1)?
        beq.s   .no_tgt
.re_tgt:bsr.w   fs2_target_nearest_enemy
.no_tgt:

        tst.w   fs2_fire_cd
        beq.s   .chk_fr
        subq.w  #1,fs2_fire_cd
        bra.s   .cam_pos
.chk_fr:tst.w   fs2_msl_cd
        beq.s   .chk_msl
        subq.w  #1,fs2_msl_cd
        bra.s   .chk_pr
.chk_msl:
        cmp.b   #$13,kbd_held_raw
        bne.s   .chk_pr
        move.b  #$ff,kbd_held_raw
        move.w  #45,fs2_msl_cd
        bsr.w   fs2_spawn_missile
        move.w  #2,fs2_msg_id
        move.w  #120,fs2_msg_timer
        jsr     fs2_play_msl_sfx
.chk_pr:tst.b   fire_held
        bne.s   .do_fr
        cmp.b   #$40,kbd_held_raw
        bne.s   .cam_pos
.do_fr: cmp.w   #5,weapon_energy
        blt.s   .cam_pos
        subq.w  #4,weapon_energy
        move.w  #14,fs2_fire_cd
        bsr.w   fs2_spawn_player_bolts
        jsr     fs2_play_laser_sfx

.cam_pos:
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz

        lea     fs2_ships,a4
        moveq   #FS2_MAX_SHIPS-1,d7

.sh_lp: tst.w   24(a4)
        ble.w   .sh_nx

        addq.w  #1,30(a4)
        cmp.b   #2,28(a4)
        bge.s   .mv_ship
        bsr.w   fs2_update_shivan_ai

.mv_ship:
        cmp.b   #4,28(a4)               ; Stacja Coriolis i Brama Skokowa 3D sa zakotwiczone w przestrzeni!
        bge.s   .no_mv
        move.w  12(a4),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #3,d0
        add.l   d0,(a4)
        move.w  14(a4),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #3,d0
        add.l   d0,4(a4)
        move.w  16(a4),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #3,d0
        add.l   d0,8(a4)

.no_mv: move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  18(a4),d0
        move.w  20(a4),d1
        move.w  22(a4),d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        move.l  (a4),d4
        sub.l   cam_x,d4
        asr.l   #8,d4
        asr.l   #6,d4
        move.l  4(a4),d5
        sub.l   cam_y,d5
        asr.l   #8,d5
        asr.l   #6,d5
        move.l  8(a4),d6
        sub.l   cam_z,d6
        asr.l   #8,d6
        asr.l   #6,d6

        move.b  28(a4),d0
        cmp.b   #5,d0
        bne.s   .m_ngate
        lea     af_jumpgate_verts,a0
        move.w  #af_jumpgate_vert_count,d0
        lea     af_jumpgate_mesh,a3
        bra.s   .m_go
.m_ngate:cmp.b  #4,d0
        bne.s   .m_ncor
        addq.w  #2,22(a4)               ; powolny obrot osiowy stacji Coriolis
        lea     af_coriolis_verts,a0
        move.w  #af_coriolis_vert_count,d0
        lea     af_coriolis_mesh,a3
        bra.s   .m_go
.m_ncor:cmp.b   #3,d0
        beq.s   .m_cap
        cmp.b   #2,d0
        beq.s   .m_fen
        cmp.b   #1,d0
        beq.s   .m_herc
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d0
        lea     fs2_mara_mesh,a3
        bra.s   .m_go
.m_herc:lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d0
        lea     fs2_hercules_mesh,a3
        bra.s   .m_go
.m_fen: cmp.b   #1,29(a4)               ; wroga Korweta -> model Shivan (capital)
        beq.s   .m_cap
        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d0
        lea     fs2_fenris_mesh,a3
        bra.s   .m_go
.m_cap: lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d0
        lea     fs2_capital_mesh,a3

.m_go:  movem.l d0-d3/a2,-(sp)
        move.l  (a4),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a4),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a4),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        lea     cam_m00,a2
        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  #420,d1
        cmp.b   #2,28(a4)
        blt.s   .chk_rz
        cmp.b   #4,28(a4)
        bge.s   .chk_rz                 ; Stacja Coriolis (4) i Brama Skokowa (5) widoczne z bliska (Z >= 420)!
        move.w  #1500,d1                ; duze okrety liniowe (Fenris/Lucifer) przycinane przy 1250
.chk_rz:cmp.w   d1,d0
        blt.s   .rej_m

        ; Sprawdz stozek widzenia (Frustum Culling X): odrzuc bryly daleko z boku, ktorych wierzcholki przepełniaja divs.w!
        move.l  (a4),d1
        sub.l   cam_x,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  4(a4),d2
        sub.l   cam_y,d2
        asr.l   #8,d2
        asr.l   #6,d2
        move.l  8(a4),d3
        sub.l   cam_z,d3
        asr.l   #8,d3
        asr.l   #6,d3
        muls.w  (a2),d1
        muls.w  2(a2),d2
        add.l   d2,d1
        muls.w  4(a2),d3
        add.l   d3,d1
        asr.l   #8,d1                   ; d1 = rx
        bpl.s   .rx_abs
        neg.w   d1
.rx_abs:move.w  d0,d2
        add.w   d2,d2                   ; 2 * rz
        cmp.w   d2,d1
        bgt.s   .rej_m

        movem.l (sp)+,d0-d3/a2
        bra.s   .do_prj
.rej_m: movem.l (sp)+,d0-d3/a2
        bra.w   .sh_nx
.do_prj:

        ; Transformacja pozycji statku do przestrzeni kamery 360 (rx, ry, rz)
        movem.l d0-d7/a0-a3,-(sp)
        move.l  (a4),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a4),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a4),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2

        lea     cam_m00,a2
        move.w  d0,d4
        muls.w  (a2),d4
        move.w  d1,d3
        muls.w  2(a2),d3
        add.l   d3,d4
        move.w  d2,d3
        muls.w  4(a2),d3
        add.l   d3,d4
        asr.l   #8,d4                   ; d4 = rx

        move.w  d0,d5
        muls.w  6(a2),d5
        move.w  d1,d3
        muls.w  8(a2),d3
        add.l   d3,d5
        move.w  d2,d3
        muls.w  10(a2),d3
        add.l   d3,d5
        asr.l   #8,d5                   ; d5 = ry

        move.w  d0,d6
        muls.w  12(a2),d6
        move.w  d1,d3
        muls.w  14(a2),d3
        add.l   d3,d6
        move.w  d2,d3
        muls.w  16(a2),d3
        add.l   d3,d6
        asr.l   #8,d6                   ; d6 = rz

        ; Wybor modelu High-Poly Gourauda wg typu statku 28(a4)
        move.b  28(a4),d0
        cmp.b   #4,d0
        bge.w   .skip_gouraud
        cmp.b   #3,d0
        beq.s   .g_cap
        cmp.b   #2,d0
        beq.s   .g_fen
        cmp.b   #1,d0
        beq.s   .g_herc
        lea     g_fs2_mara_verts,a0
        move.w  #g_fs2_mara_vcount,d7
        lea     g_fs2_mara_tris,a3
        bra.s   .g_rdy
.g_herc:lea     g_fs2_hercules_verts,a0
        move.w  #g_fs2_hercules_vcount,d7
        lea     g_fs2_hercules_tris,a3
        bra.s   .g_rdy
.g_fen: cmp.b   #1,29(a4)
        beq.s   .g_cap
        lea     g_fs2_fenris_verts,a0
        move.w  #g_fs2_fenris_vcount,d7
        lea     g_fs2_fenris_tris,a3
        bra.s   .g_rdy
.g_cap: lea     g_fs2_capital_verts,a0
        move.w  #g_fs2_capital_vcount,d7
        lea     g_fs2_capital_tris,a3

.g_rdy: ; Oblicz macierz obrotu statku wzgledem kamery
        move.w  18(a4),d0
        sub.w   cam_yaw_10,d0
        move.w  20(a4),d1
        sub.w   cam_pitch,d1
        move.w  22(a4),d2
        bsr.w   vec_set_rot_xyz

        bsr.w   vec_transform_hp_mesh

        ; Zapisz 2D srodek bryly (z hp_proj_buf) dla ramki namierzania HUD
        lea     hp_proj_buf,a1
        move.w  (a1),d3
        move.w  2(a1),d4
        lea     fs2_proj_verts,a2
        move.w  d3,(a2)
        move.w  d4,2(a2)
        move.w  4(a1),4(a2)

        move.l  a3,a0
        move.b  #0,d5                   ; Jasna stal/tytan Terran (Bank 0)
        cmp.b   #1,29(a4)
        bne.s   .g_pal
        move.b  #160,d5                 ; Ognista czerwien/plazma Shivan (Bank 5)
.g_pal: bsr.w   vec_draw_gouraud_mesh
.skip_gouraud:
        movem.l (sp)+,d0-d7/a0-a3

        cmp.w   fs2_locked_idx,d7
        bne.s   .sh_nx
        move.w  24(a4),fs2_tgt_hull
        move.b  28(a4),fs2_tgt_type
        move.b  29(a4),fs2_tgt_team
        move.l  8(a4),d0
        sub.l   cam_z,d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .dz_p
        neg.w   d0
.dz_p:  lsr.w   #2,d0
        move.w  d0,fs2_tgt_dist
        lea     fs2_proj_verts,a1
        move.w  (a1),d3
        move.w  2(a1),d4
        bsr.w   fs2_draw_target_and_lead

.sh_nx: lea     FS2_SHIP_SIZE(a4),a4
        dbf     d7,.sh_lp

        bsr.w   fs2_draw_space_dust
        bsr.w   fs2_update_and_draw_bolts
        clr.b   vec_cockpit_mode
        bsr.w   fs2_draw_explosion_3d
        bsr.w   fs2_mission_director

        movem.l (sp)+,d0-d7/a0-a5
        rts


; ============================================================================
; Auto-namierzanie najblizszego zywego wroga (FACTION == 1) w przestrzeni 3D
; ============================================================================
fs2_target_nearest_enemy:
        movem.l d0-d7/a0,-(sp)
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d7
        move.l  #$7fffffff,d6           ; minimalny dystans 3D
        moveq   #-1,d5                  ; brak celu dopoki nie znajdziemy wroga

.tn_lp: tst.w   24(a0)                  ; czy statek zyje?
        ble.s   .tn_nx
        cmp.b   #4,28(a0)               ; pomin Stacje i Brame
        bge.s   .tn_nx
        cmp.b   #1,29(a0)               ; czy to wrog (Shivan)?
        bne.s   .tn_nx

        ; Oblicz dystans |dx| + |dy| + |dz| w >>14
        move.l  (a0),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .dx_p
        neg.w   d0
.dx_p:  move.l  4(a0),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        bpl.s   .dy_p
        neg.l   d1
.dy_p:  add.l   d1,d0
        move.l  8(a0),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bpl.s   .dz_p
        neg.l   d2
.dz_p:  add.l   d2,d0

        cmp.l   d6,d0
        bge.s   .tn_nx
        move.l  d0,d6
        move.w  d7,d5                   ; zapisz indeks najblizszego wroga

.tn_nx: lea     FS2_SHIP_SIZE(a0),a0
        dbf     d7,.tn_lp

        tst.w   d5
        bpl.s   .tn_ok
        moveq   #4,d0
        bsr.w   af_find_obj_by_type
        move.w  d1,d5
.tn_ok: move.w  d5,fs2_locked_idx
        movem.l (sp)+,d0-d7/a0
        rts

fs2_update_shivan_ai:
        ; Ustaw dziob statku (18(a4) = YAW 0..255) zgodnie z wektorem lotu (vx=12(a4), vz=16(a4))!
        move.w  12(a4),d0               ; vx
        move.w  16(a4),d1               ; vz
        moveq   #0,d2                   ; bazowy kat
        tst.w   d1
        bge.s   .z_pos
        move.w  #128,d2                 ; lot w strone -Z (180 st.)
        neg.w   d1
        neg.w   d0
.z_pos: cmp.w   #4,d1
        bge.s   .z_ok
        moveq   #4,d1
.z_ok:  ext.l   d0
        asl.l   #5,d0                   ; vx * 32
        divs.w  d1,d0                   ; przyblizony kat (-64..+64)
        cmp.w   #64,d0
        ble.s   .y_hi
        moveq   #64,d0
.y_hi:  cmp.w   #-64,d0
        bge.s   .y_lo
        moveq   #-64,d0
.y_lo:  add.w   d2,d0
        and.w   #255,d0
        move.w  d0,18(a4)               ; dziob skierowany w kierunku lotu!

        ; Lekki przechył skrzydel (ROLL 22(a4)) proporcjonalny do predkosci bocznej vx
        move.w  12(a4),d0
        neg.w   d0
        asr.w   #1,d0
        and.w   #255,d0
        move.w  d0,22(a4)
        move.w  30(a4),d0

        ; Wektor od statku do gracza (w jednostkach >>14)
        move.l  cam_x,d1
        sub.l   (a4),d1
        asr.l   #8,d1
        asr.l   #6,d1                   ; dx
        move.l  cam_y,d2
        sub.l   4(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2                   ; dy
        move.l  cam_z,d3
        sub.l   8(a4),d3
        asr.l   #8,d3
        asr.l   #6,d3                   ; dz

        ; Dystans 3D |dx| + |dy| + |dz|
        move.w  d1,d6
        bpl.s   .ax
        neg.w   d6
.ax:    move.w  d2,d0
        bpl.s   .ay
        neg.w   d0
.ay:    add.w   d0,d6
        move.w  d3,d0
        bpl.s   .az
        neg.w   d0
.az:    add.w   d0,d6                   ; dist3d

        ; Skladowa boczna (kazdy mysliwiec ma wlasny kierunek orbity wg slotu d7!)
        move.w  d3,d4
        asr.w   #2,d4
        move.w  d1,d5
        neg.w   d5
        asr.w   #2,d5
        btst    #1,d7
        beq.s   .orb_ok
        neg.w   d4
        neg.w   d5
        add.w   #180,d2                 ; drugi mysliwiec trzyma inny pulap Y
.orb_ok:

        ; Strefa mijania kabiny < 220: ostry unik po przelocie (fly-by!)
        cmp.w   #520,d6
        bge.s   .dist_ok
        neg.w   d1
        neg.w   d2
        neg.w   d3
        asr.w   #1,d1
        asr.w   #2,d2
        asr.w   #1,d3
        add.w   d4,d1
        add.w   d5,d3
        bra.s   .clamp_v

.dist_ok:
        ; Atak i szarza przelotowa 220..900: szybkie zblizanie z odchyleniem skrzydla
        cmp.w   #900,d6
        bgt.s   .too_far
        asr.w   #3,d1
        asr.w   #3,d2
        asr.w   #3,d3
        add.w   d4,d1
        add.w   d5,d3
        bra.s   .clamp_v

.too_far:
        ; Posicig > 900: szybki dolot na pelnym ciagu
        asr.w   #2,d1
        asr.w   #3,d2
        asr.w   #2,d3
        add.w   d4,d1
        add.w   d5,d3

.clamp_v:
        cmp.w   #TBL_MARA_MAX_VEL,d1
        ble.s   .vx1
        move.w  #TBL_MARA_MAX_VEL,d1
.vx1:   cmp.w   #-TBL_MARA_MAX_VEL,d1
        bge.s   .vx2
        move.w  #-TBL_MARA_MAX_VEL,d1
.vx2:   cmp.w   #32,d2
        ble.s   .vy1
        move.w  #32,d2
.vy1:   cmp.w   #-32,d2
        bge.s   .vy2
        move.w  #-32,d2
.vy2:   cmp.w   #TBL_MARA_MAX_VEL,d3
        ble.s   .vz1
        move.w  #TBL_MARA_MAX_VEL,d3
.vz1:   cmp.w   #-TBL_MARA_MAX_VEL,d3
        bge.s   .vz2
        move.w  #-TBL_MARA_MAX_VEL,d3
.vz2:   move.w  d1,12(a4)
        move.w  d2,14(a4)
        move.w  d3,16(a4)

        ; Ostrzal Shivan co ~1.3s z widocznymi wiazkami
        cmp.b   #1,29(a4)
        bne.s   .ai_dn
        move.w  30(a4),d0
        and.w   #127,d0
        cmp.w   #20,d0
        bne.s   .ai_dn
        bsr.w   fs2_spawn_enemy_bolt
.ai_dn: rts

fs2_spawn_player_bolts:
        movem.l d0-d6/a0-a1,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d1               ; kierunek celownika X
        move.w  14(a0),d4               ; kierunek celownika Y
        move.w  16(a0),d2               ; kierunek celownika Z
        asr.w   #1,d1
        asr.w   #1,d4
        asr.w   #1,d2

        ; Zbieznosc wiazek TYLKO gdy celownik jest bezposrednio na obrysie namierzonego wroga (|rx|,|ry| <= rz/18)
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a1
        adda.w  d0,a1
        tst.w   24(a1)
        ble.w   .aim_ok
        cmp.b   #4,28(a1)
        bge.w   .aim_ok
        cmp.b   #1,29(a1)
        bne.w   .aim_ok

        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0                   ; dx
        move.l  4(a1),d3
        sub.l   cam_y,d3
        asr.l   #8,d3
        asr.l   #6,d3                   ; dy
        move.l  8(a1),d5
        sub.l   cam_z,d5
        asr.l   #8,d5
        asr.l   #6,d5                   ; dz

        ; Wstepne rz do obliczenia czasu dolotu pocisku t_flight = rz / 128
        move.w  d0,d6
        muls.w  12(a0),d6
        move.w  d3,d1
        muls.w  14(a0),d1
        add.l   d1,d6
        move.w  d5,d1
        muls.w  16(a0),d1
        add.l   d1,d6
        asr.l   #8,d6                   ; d6 = rz
        cmp.w   #90,d6
        blt.w   .aim_restore

        ; Dodaj dokladne przesuniecie wyprzedzenia celu: P_lead = P_ship + ((V_ship * (rz >> 7)) >> 3)
        move.w  d6,d1
        lsr.w   #7,d1                   ; t_flight = rz / 128 klatek
        cmp.w   #40,d1
        ble.s   .atf_ok
        moveq   #40,d1
.atf_ok:move.w  12(a1),d2
        muls.w  d1,d2
        asr.l   #3,d2                   ; V_ship jest w skali <<11, a dx/dy/dz w >>14 (roznica >>3!)
        add.w   d2,d0                   ; dx_lead
        move.w  14(a1),d2
        muls.w  d1,d2
        asr.l   #3,d2
        add.w   d2,d3                   ; dy_lead
        move.w  16(a1),d2
        muls.w  d1,d2
        asr.l   #3,d2
        add.w   d2,d5                   ; dz_lead

        ; Przelicz rz_lead dla punktu wyprzedzenia
        move.w  d0,d6
        muls.w  12(a0),d6
        move.w  d3,d1
        muls.w  14(a0),d1
        add.l   d1,d6
        move.w  d5,d1
        muls.w  16(a0),d1
        add.l   d1,d6
        asr.l   #8,d6                   ; d6 = rz_lead
        cmp.w   #90,d6
        blt.w   .aim_restore

        ; Stozek zbieznosci wokol zoltego celownika wyprzedzenia (~rz / 10)
        move.w  d6,-(sp)                ; (sp) = rz_lead
        ext.l   d6
        divs.w  #7,d6                   ; d6 = rz_lead / 7

        ; Sprawdz |rx_lead| <= rz_lead / 10
        move.w  d0,d1
        muls.w  (a0),d1
        move.w  d3,d2
        muls.w  2(a0),d2
        add.l   d2,d1
        move.w  d5,d2
        muls.w  4(a0),d2
        add.l   d2,d1
        asr.l   #8,d1                   ; rx_lead
        bpl.s   .rx_p
        neg.w   d1
.rx_p:  cmp.w   d6,d1
        bgt.s   .aim_pop

        ; Sprawdz |ry_lead| <= rz_lead / 10
        move.w  d0,d1
        muls.w  6(a0),d1
        move.w  d3,d2
        muls.w  8(a0),d2
        add.l   d2,d1
        move.w  d5,d2
        muls.w  10(a0),d2
        add.l   d2,d1
        asr.l   #8,d1                   ; ry_lead
        bpl.s   .ry_p
        neg.w   d1
.ry_p:  cmp.w   d6,d1
        bgt.s   .aim_pop

        ; Celownik na zoltym punkcie wyprzedzenia -> skieruj wiazki w P_lead!
        move.w  d3,d4
        ext.l   d4
        asl.l   #7,d4
        divs.w  (sp),d4
        move.w  d5,d2
        ext.l   d2
        asl.l   #7,d2
        divs.w  (sp),d2
        move.w  d0,d1
        ext.l   d1
        asl.l   #7,d1
        divs.w  (sp)+,d1
        bra.s   .aim_ok

.aim_pop:
        addq.l  #2,sp
.aim_restore:
        move.w  12(a0),d1
        move.w  14(a0),d4
        move.w  16(a0),d2
        asr.w   #1,d1
        asr.w   #1,d4
        asr.w   #1,d2
.aim_ok:
        ; Wektor prawego skrzydla bezposrednio z 1. wiersza macierzy kamery (m00, m01, m02)
        lea     cam_m00,a0
        move.w  (a0),d3                 ; right X
        asr.w   #4,d3
        ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3                   ; wing_dx (16.16)

        move.w  2(a0),d5                ; right Y
        asr.w   #4,d5
        ext.l   d5
        asl.l   #8,d5
        asl.l   #6,d5                   ; wing_dy (16.16)

        move.w  4(a0),d6                ; right Z
        asr.w   #4,d6
        ext.l   d6
        asl.l   #8,d6
        asl.l   #6,d6                   ; wing_dz (16.16)

        ; Lewy laser (-wing)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d0
.sb1:   tst.w   18(a1)
        ble.s   .ok1
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d0,.sb1
        bra.w   .sb_dn
.ok1:   move.l  cam_x,(a1)
        sub.l   d3,(a1)
        move.l  cam_y,4(a1)
        sub.l   d5,4(a1)
        add.l   #18<<16,4(a1)
        move.l  cam_z,8(a1)
        sub.l   d6,8(a1)
        move.w  d1,12(a1)
        move.w  d4,14(a1)
        move.w  d2,16(a1)
        move.w  #75,18(a1)
        clr.b   20(a1)

        ; Prawy laser (+wing)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d0
.sb2:   tst.w   18(a1)
        ble.s   .ok2
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d0,.sb2
        bra.w   .sb_dn
.ok2:   move.l  cam_x,(a1)
        add.l   d3,(a1)
        move.l  cam_y,4(a1)
        add.l   d5,4(a1)
        add.l   #18<<16,4(a1)
        move.l  cam_z,8(a1)
        add.l   d6,8(a1)
        move.w  d1,12(a1)
        move.w  d4,14(a1)
        move.w  d2,16(a1)
        move.w  #75,18(a1)
        clr.b   20(a1)
.sb_dn: movem.l (sp)+,d0-d6/a0-a1
        rts

fs2_spawn_missile:
        movem.l d0-d5/a0-a1,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d1
        move.w  14(a0),d4
        move.w  16(a0),d2
        asr.w   #1,d1
        asr.w   #1,d4
        asr.w   #1,d2

        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d3
.ms_lp: tst.w   18(a1)
        ble.s   .ms_ok
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d3,.ms_lp
        bra.s   .ms_dn

.ms_ok: move.l  cam_x,(a1)
        move.l  cam_y,4(a1)
        add.l   #6<<16,4(a1)
        move.l  cam_z,8(a1)
        move.w  d1,12(a1)
        move.w  d4,14(a1)
        move.w  d2,16(a1)
        move.w  #95,18(a1)              ; dlugi zasieg rakiety (~2 sekundy)
        move.b  #2,20(a1)               ; OWNER = 2 (Rakieta naprowadzana MX-50)
.ms_dn: movem.l (sp)+,d0-d5/a0-a1
        rts

fs2_spawn_enemy_bolt:
        movem.l d0-d3/a1,-(sp)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d3
.eb_lp: tst.w   18(a1)
        ble.s   .eb_ok
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d3,.eb_lp
        bra.s   .eb_dn

.eb_ok: move.l  (a4),(a1)
        move.l  4(a4),4(a1)
        move.l  8(a4),8(a1)
        move.l  cam_x,d0
        sub.l   (a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #3,d0
        move.w  d0,12(a1)
        move.l  cam_y,d1
        sub.l   4(a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        asr.w   #3,d1
        move.w  d1,14(a1)
        move.l  cam_z,d2
        sub.l   8(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        asr.w   #3,d2
        move.w  d2,16(a1)
        move.w  #50,18(a1)
        move.b  #1,20(a1)
.eb_dn: movem.l (sp)+,d0-d3/a1
        rts

fs2_update_and_draw_bolts:
        movem.l d0-d7/a0-a3,-(sp)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d7

.bl_lp: tst.w   18(a1)
        ble.w   .bl_nx
        subq.w  #1,18(a1)

        ; Jesli rakieta naprowadzana (OWNER == 2), koryguj kurs na namierzony cel!
        cmp.b   #2,20(a1)
        bne.w   .bl_mv
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a2
        adda.w  d0,a2
        tst.w   24(a2)
        ble.w   .bl_mv
        move.l  (a2),d0
        sub.l   (a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #2,d0
        cmp.w   #96,d0
        ble.s   .mx_hi
        move.w  #96,d0
.mx_hi: cmp.w   #-96,d0
        bge.s   .mx_lo
        move.w  #-96,d0
.mx_lo: move.w  d0,12(a1)

        move.l  4(a2),d0
        sub.l   4(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #2,d0
        cmp.w   #96,d0
        ble.s   .my_hi
        move.w  #96,d0
.my_hi: cmp.w   #-96,d0
        bge.s   .my_lo
        move.w  #-96,d0
.my_lo: move.w  d0,14(a1)

        move.l  8(a2),d0
        sub.l   8(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #2,d0
        cmp.w   #96,d0
        ble.s   .mz_hi
        move.w  #96,d0
.mz_hi: cmp.w   #-96,d0
        bge.s   .mz_lo
        move.w  #-96,d0
.mz_lo: move.w  d0,16(a1)
.bl_mv:
        move.w  12(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,(a1)
        move.w  14(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,4(a1)
        move.w  16(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,8(a1)

        cmp.b   #1,20(a1)
        beq.w   .chk_hit_pl

        lea     fs2_ships,a2
        moveq   #FS2_MAX_SHIPS-1,d6
.ht_lp: tst.w   24(a2)
        ble.w   .ht_nx
        cmp.b   #4,28(a2)
        bge.w   .ht_nx
        cmp.b   #1,29(a2)               ; trafiaj WYLACZNIE wrogow (team == 1), nigdy sojusznikow!
        bne.w   .ht_nx
        move.w  #95,d3                  ; wywazony obrys mysliwca 3D
        cmp.b   #2,28(a2)
        blt.s   .hb_ok
        move.w  #165,d3                 ; obrys duzego okretu (SD Lucifer)
.hb_ok: move.l  (a1),d0
        sub.l   (a2),d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .dxp
        neg.w   d0
.dxp:   cmp.w   d3,d0
        bgt.w   .ht_nx
        move.l  4(a1),d1
        sub.l   4(a2),d1
        asr.l   #8,d1
        asr.l   #6,d1
        bpl.s   .dyp
        neg.w   d1
.dyp:   cmp.w   d3,d1
        bgt.w   .ht_nx
        move.l  8(a1),d2
        sub.l   8(a2),d2
        asr.l   #8,d2
        asr.l   #6,d2
        bpl.s   .dzp
        neg.w   d2
.dzp:   cmp.w   d3,d2
        bgt.w   .ht_nx

        clr.w   18(a1)
        move.w  #6,hit_marker_timer
        cmp.b   #2,20(a1)
        bne.s   .no_mbm
        move.w  #45,fs2_boom_timer
        move.w  #4,screen_shake_cnt
        move.w  #4,screen_shake_cnt
        move.l  (a2),fs2_boom_x
        move.l  4(a2),fs2_boom_y
        move.l  8(a2),fs2_boom_z
        jsr     fs2_play_boom_sfx
.no_mbm:
        bset    #7,30(a2)
        move.w  #TBL_SUBACH_DMG,d0
        cmp.b   #2,20(a1)
        bne.s   .ap_dmg
        moveq   #60,d0                  ; Rakieta MX-50 zadaje 45 obrazen!
.ap_dmg:sub.w   d0,24(a2)
        bgt.w   .bl_nx
        move.w  #75,fs2_boom_timer
        move.w  #6,screen_shake_cnt
        move.w  #6,screen_shake_cnt
        addq.w  #1,fs2_kills
        move.w  #3,fs2_msg_id
        jsr     fs2_play_voice_kill
        move.w  #140,fs2_msg_timer
        clr.w   24(a2)
        bsr.w   fs2_target_nearest_enemy
        jsr     fs2_play_boom_sfx
        move.l  (a2),fs2_boom_x
        move.l  4(a2),fs2_boom_y
        move.l  8(a2),fs2_boom_z
        bra.w   .bl_nx

.ht_nx: lea     FS2_SHIP_SIZE(a2),a2
        dbf     d6,.ht_lp
        bra.w   .proj_bolt

.chk_hit_pl:
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        bpl.s   .pxp
        neg.w   d0
.pxp:   cmp.w   #95,d0
        bgt.s   .proj_bolt
        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        bpl.s   .pyp
        neg.w   d1
.pyp:   cmp.w   #95,d1
        bgt.s   .proj_bolt
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        bpl.s   .pzp
        neg.w   d2
.pzp:   cmp.w   #95,d2
        bgt.s   .proj_bolt
        clr.w   18(a1)
        move.w  #8,screen_shake_cnt
        move.w  #10,hit_marker_timer
        jsr     fs2_play_laser_sfx
        subq.w  #6,player_shield
        bpl.w   .bl_nx
        clr.w   player_shield
        subq.w  #8,player_hull
        bpl.w   .bl_nx
        move.w  #100,player_hull
        move.w  #100,player_shield
        bra.w   .bl_nx

.proj_bolt:
        ; Glowa pocisku w ukladzie kamery (rx1, ry1, rz1)
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bsr.w   .to_cam_3d
        cmp.w   #44,d5
        blt.w   .bl_nx                  ; glowa za kamera -> nie rysuj
        move.w  d3,fs2_cam_x1
        move.w  d4,fs2_cam_y1
        move.w  d5,fs2_cam_z1

        ; Ogon pocisku w przestrzeni swiata (pos - vel) -> uklad kamery (rx2, ry2, rz2)
        move.w  12(a1),d6
        move.w  14(a1),d3
        move.w  16(a1),d4
        cmp.b   #2,20(a1)
        beq.s   .t_len
        asr.w   #1,d6
        asr.w   #1,d3
        asr.w   #1,d4
.t_len: move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        sub.w   d6,d0

        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        sub.w   d3,d1

        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        sub.w   d4,d2
        bsr.w   .to_cam_3d

        ; Przytnij ogon 3D do plaszczyzny bliskiej z_near = 44 (eliminuje linie na lewej krawedzi!)
        cmp.w   #44,d5
        bge.s   .t_ok
        move.w  fs2_cam_z1,d6
        sub.w   d5,d6                   ; denom = z1 - z2 (> 0)
        ble.w   .bl_nx
        move.w  fs2_cam_z1,d0
        sub.w   #44,d0                  ; num = z1 - 44 (>= 0)

        sub.w   fs2_cam_x1,d3
        ext.l   d3
        muls.w  d0,d3
        divs.w  d6,d3
        add.w   fs2_cam_x1,d3

        sub.w   fs2_cam_y1,d4
        ext.l   d4
        muls.w  d0,d4
        divs.w  d6,d4
        add.w   fs2_cam_y1,d4
        move.w  #44,d5

.t_ok:  ; Rzutuj ogon (d3, d4, d5) -> fs2_bx2, fs2_by2 oraz przytnij do okna szyby
        ext.l   d3
        asl.l   #8,d3
        divs.w  d5,d3
        add.w   #320,d3
        ext.l   d4
        asl.l   #8,d4
        divs.w  d5,d4
        add.w   #155,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx2
        move.w  d4,fs2_by2

        ; Rzutuj glowe (fs2_cam_x1, fs2_cam_y1, fs2_cam_z1) -> fs2_bx1, fs2_by1
        move.w  fs2_cam_x1,d3
        ext.l   d3
        asl.l   #8,d3
        divs.w  fs2_cam_z1,d3
        add.w   #320,d3
        move.w  fs2_cam_y1,d4
        ext.l   d4
        asl.l   #8,d4
        divs.w  fs2_cam_z1,d4
        add.w   #155,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx1
        move.w  d4,fs2_by1

                ; Rysuj ciagla, lita wiazke plazmowa (algorytm Bresenhama - zero przerw i kropek!)
        lea     chunky_buf,a0
        ; Jasna glowica plazmowa (3x3 px) przy czubku pocisku, zeby bylo widac strzaly z daleka
        move.w  fs2_by1,d0
        mulu.w  #640,d0
        add.w   fs2_bx1,d0
        move.b  #95,(a0,d0.l)
        move.b  #95,1(a0,d0.l)
        move.b  #95,640(a0,d0.l)
        move.b  #95,641(a0,d0.l)

        move.b  #159,d2                 ; Cyjanowy laser gracza
        tst.b   20(a1)
        beq.s   .sc_ok
        move.b  #124,d2           ; Jaskrawopomaranczowy laser wroga
        cmp.b   #2,20(a1)
        bne.s   .sc_ok
        move.b  #188,d2                 ; Ognista rakieta MX-50

.sc_ok: move.w  d7,-(sp)
        move.w  fs2_bx1,d0              ; x0
        move.w  fs2_by1,d1              ; y0
        move.w  fs2_bx2,d3              ; x1
        move.w  fs2_by2,d4              ; y1

        ; dx = abs(x1 - x0), sx = sign(x1 - x0)
        moveq   #1,d5                   ; sx = +1
        sub.w   d0,d3                   ; d3 = x1 - x0
        bge.s   .dx_ok
        neg.w   d3
        moveq   #-1,d5                  ; sx = -1
.dx_ok: ; dy = -abs(y1 - y0), sy = sign(y1 - y0)
        move.w  #640,d6                 ; sy = +640 bajtow
        sub.w   d1,d4                   ; d4 = y1 - y0
        bge.s   .dy_ok
        neg.w   d4
        move.w  #-640,d6                ; sy = -640 bajtow
.dy_ok: neg.w   d4                      ; d4 = -abs(dy)

        ; Oblicz startowy offset w chunky_buf: a2 = a0 + y0*320 + x0
        mulu.w  #640,d1
        add.w   d0,d1
        lea     (a0,d1.l),a2

        ; Licznik krokow max(dx, -dy) ograniczony do 180 px (bezpieczenstwo)
        move.w  d3,d7
        move.w  d4,d0
        neg.w   d0
        cmp.w   d0,d7
        bge.s   .cnt_ok
        move.w  d0,d7
.cnt_ok:cmp.w   #180,d7
        ble.s   .cnt_c
        move.w  #180,d7
.cnt_c: move.w  d3,d0
        add.w   d4,d0                   ; err = dx + (-dy)

.br_lp: move.b  d2,-1(a2)
        move.b  #255,(a2)
        move.b  #255,1(a2)
        move.b  d2,2(a2)
        move.b  #255,640(a2)
        move.b  #255,641(a2)            ; jasny rdzen wiazki
        cmp.b   #2,20(a1)
        bne.s   .br_st
        move.b  #190,-1(a2)             ; grubsza smuga spalinowa dla rakiety MX-50
        move.b  #190,2(a2)

.br_st: move.w  d0,d1
        add.w   d1,d1                   ; e2 = 2 * err
        cmp.w   d4,d1                   ; if e2 >= -dy
        blt.s   .br_y
        add.w   d4,d0                   ; err += -dy
        adda.w  d5,a2                   ; x += sx
.br_y:  cmp.w   d3,d1                   ; if e2 <= dx
        bgt.s   .br_nx
        add.w   d3,d0                   ; err += dx
        adda.w  d6,a2                   ; y += sy
.br_nx: dbf     d7,.br_lp
        move.w  (sp)+,d7
        bra.w   .bl_nx

.to_cam_3d:
        lea     cam_m00,a2
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3                   ; rx

        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4                   ; ry

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  d0,d5                   ; rz
        rts

.clamp_scr:
        cmp.w   #16,d3
        bge.s   .cx1
        move.w  #16,d3
.cx1:   cmp.w   #623,d3
        ble.s   .cx2
        move.w  #623,d3
.cx2:   cmp.w   #12,d4
        bge.s   .cy1
        move.w  #12,d4
.cy1:   cmp.w   #296,d4
        ble.s   .cy2
        move.w  #296,d4
.cy2:   rts

.bl_nx: lea     FS2_BOLT_SIZE(a1),a1
        dbf     d7,.bl_lp
        movem.l (sp)+,d0-d7/a0-a3
        rts

fs2_draw_target_and_lead:
        ; Narysuj wyrazne narozniki celownika [ ] (28x22 px) wokol namierzonego statku (d3=sx, d4=sy)
        movem.l d0-d4/a0,-(sp)
        cmp.w   #30,d3
        blt.w   .tb_dn
        cmp.w   #610,d3
        bgt.w   .tb_dn
        cmp.w   #26,d4
        blt.w   .tb_dn
        cmp.w   #286,d4
        bgt.w   .tb_dn
        lea     chunky_buf,a0
        sub.w   #14,d3
        sub.w   #11,d4
        mulu.w  #640,d4
        add.w   d3,d4
        move.b  #255,(a0,d4.l)
        move.b  #255,1(a0,d4.l)
        move.b  #255,2(a0,d4.l)
        move.b  #255,1280(a0,d4.l)
        move.b  #255,1280(a0,d4.l)
        move.b  #255,26(a0,d4.l)
        move.b  #255,27(a0,d4.l)
        move.b  #255,28(a0,d4.l)
        move.b  #255,1308(a0,d4.l)
        move.b  #255,1308(a0,d4.l)
        add.l   #22*640,d4
        move.b  #255,(a0,d4.l)
        move.b  #255,1(a0,d4.l)
        move.b  #255,2(a0,d4.l)
        move.b  #255,-1280(a0,d4.l)
        move.b  #255,-1280(a0,d4.l)
        move.b  #255,26(a0,d4.l)
        move.b  #255,27(a0,d4.l)
        move.b  #255,28(a0,d4.l)
        move.b  #255,-1252(a0,d4.l)
        move.b  #255,-1252(a0,d4.l)
.tb_dn: movem.l (sp)+,d0-d4/a0
        lea     fs2_proj_verts,a1
        move.w  (a1),d0
        move.w  2(a1),d1
        move.w  4(a1),d2

        cmp.w   #56,d2
        blt.w   .off_screen
        cmp.w   #56,d0
        blt.w   .off_screen
        cmp.w   #610,d0
        bgt.w   .off_screen
        cmp.w   #56,d1
        blt.w   .off_screen
        cmp.w   #290,d1
        bgt.w   .off_screen

        move.b  #1,target_locked
        move.w  d0,target_aim_x
        move.w  d1,target_aim_y

        lea     chunky_buf,a0
        move.b  #190,d3
        tst.b   29(a4)
        bne.s   .col_ok
        move.b  #158,d3
.col_ok:mulu.w  #640,d1
        add.w   d0,d1
        move.b  d3,-12*640-12(a0,d1.l)
        move.b  d3,-22*640+24(a0,d1.l)
        move.b  d3,12*640-12(a0,d1.l)
        move.b  d3,22*640+24(a0,d1.l)

        ; Prawdziwa projekcja 3D punktu wyprzedzenia: P_lead = P_ship + ((V_ship * (rz >> 7)) >> 3)
        movem.l d2-d7/a2,-(sp)
        move.l  (a4),d3
        sub.l   cam_x,d3
        asr.l   #8,d3
        asr.l   #6,d3                   ; dx

        move.l  4(a4),d4
        sub.l   cam_y,d4
        asr.l   #8,d4
        asr.l   #6,d4                   ; dy

        move.l  8(a4),d5
        sub.l   cam_z,d5
        asr.l   #8,d5
        asr.l   #6,d5                   ; dz

        ; Wylicz prawdziwe rz celu w ukladzie kamery
        lea     cam_m00,a2
        move.w  d3,d7
        muls.w  12(a2),d7
        move.w  d4,d0
        muls.w  14(a2),d0
        add.l   d0,d7
        move.w  d5,d0
        muls.w  16(a2),d0
        add.l   d0,d7
        asr.l   #8,d7                   ; d7 = rz
        cmp.w   #48,d7
        blt.w   .ld_pop

        lsr.w   #7,d7                   ; t_flight = rz / 128 klatek
        cmp.w   #40,d7
        ble.s   .tf_ok
        moveq   #40,d7
.tf_ok:
        move.w  12(a4),d0
        muls.w  d7,d0
        asr.l   #3,d0
        add.w   d0,d3                   ; dx_lead

        move.w  14(a4),d0
        muls.w  d7,d0
        asr.l   #3,d0
        add.w   d0,d4                   ; dy_lead

        move.w  16(a4),d0
        muls.w  d7,d0
        asr.l   #3,d0
        add.w   d0,d5                   ; dz_lead

        ; Obrot punktu wyprzedzenia przez pelna macierz kamery cam_m00..22
        lea     cam_m00,a2
        move.w  d3,d0
        muls.w  (a2),d0
        move.w  d4,d1
        muls.w  2(a2),d1
        add.l   d1,d0
        move.w  d5,d1
        muls.w  4(a2),d1
        add.l   d1,d0
        asr.l   #8,d0                   ; d0 = rx_lead

        move.w  d3,d1
        muls.w  6(a2),d1
        move.w  d4,d2
        muls.w  8(a2),d2
        add.l   d2,d1
        move.w  d5,d2
        muls.w  10(a2),d2
        add.l   d2,d1
        asr.l   #8,d1                   ; d1 = ry_lead

        muls.w  12(a2),d3
        muls.w  14(a2),d4
        add.l   d4,d3
        muls.w  16(a2),d5
        add.l   d5,d3
        asr.l   #8,d3                   ; d3 = rz_lead
        cmp.w   #48,d3
        blt.w   .ld_pop

        ; Rzut perspektywiczny punktu wyprzedzenia na ekran (160, 128)
        ext.l   d0
        asl.l   #8,d0
        divs.w  d3,d0
        add.w   #320,d0                 ; sx_lead

        ext.l   d1
        asl.l   #8,d1
        divs.w  d3,d1
        add.w   #155,d1                 ; sy_lead

        ; Zapisz wspolrzedne wyprzedzenia dla korekcji zbieznosci dzialek
        move.w  d0,target_aim_x
        move.w  d1,target_aim_y

        cmp.w   #32,d0
        blt.w   .ld_pop
        cmp.w   #608,d0
        bgt.w   .ld_pop
        cmp.w   #28,d1
        blt.w   .ld_pop
        cmp.w   #290,d1
        bgt.w   .ld_pop

        ; Rysuj lacznik (kropke posrednia) miedzy srodkiem statku a punktem wyprzedzenia
        move.w  (a1),d2
        add.w   d0,d2
        asr.w   #1,d2
        move.w  2(a1),d3
        add.w   d1,d3
        asr.w   #1,d3
        mulu.w  #640,d3
        add.w   d2,d3
        move.b  #95,(a0,d3.l)

        ; Rysuj wyrazny celownik wyprzedzenia (romb + krzyzyk w bieli #255 i zolci #95)
        mulu.w  #640,d1
        add.w   d0,d1
        move.b  #255,(a0,d1.l)
        move.b  #95,-2(a0,d1.l)
        move.b  #95,-3(a0,d1.l)
        move.b  #95,2(a0,d1.l)
        move.b  #95,3(a0,d1.l)
        move.b  #95,-640(a0,d1.l)
        move.b  #95,-960(a0,d1.l)
        move.b  #95,640(a0,d1.l)
        move.b  #95,960(a0,d1.l)
        ; Narożniki rombu wokól celownika wyprzedzenia (+-4, +-4)
        move.b  #255,-4*640-4(a0,d1.l)
        move.b  #255,-8*640+8(a0,d1.l)
        move.b  #255,4*640-4(a0,d1.l)
        move.b  #255,8*640+8(a0,d1.l)
.ld_pop:movem.l (sp)+,d2-d7/a2
        bra.w   .ld_end

.off_screen:
        ; Wylicz prawdziwy kierunek celu w ukladzie kamery (rx, ry), nawet gdy cel jest za kamera (rz <= 0)!
        movem.l d2-d6/a2,-(sp)
        move.l  (a4),d3
        sub.l   cam_x,d3
        asr.l   #8,d3
        asr.l   #6,d3
        move.l  4(a4),d4
        sub.l   cam_y,d4
        asr.l   #8,d4
        asr.l   #6,d4
        move.l  8(a4),d5
        sub.l   cam_z,d5
        asr.l   #8,d5
        asr.l   #6,d5
        lea     cam_m00,a2
        move.w  d3,d0
        muls.w  (a2),d0
        move.w  d4,d1
        muls.w  2(a2),d1
        add.l   d1,d0
        move.w  d5,d1
        muls.w  4(a2),d1
        add.l   d1,d0
        asr.l   #8,d0                   ; rx (+ prawo, - lewo)
        move.w  d3,d1
        muls.w  6(a2),d1
        move.w  d4,d2
        muls.w  8(a2),d2
        add.l   d2,d1
        move.w  d5,d2
        muls.w  10(a2),d2
        add.l   d2,d1
        asr.l   #8,d1                   ; ry (+ gora, - dol)
        neg.w   d1
        add.w   #160,d0
        add.w   #128,d1
        movem.l (sp)+,d2-d6/a2
        cmp.w   #24,d0
        bge.s   .ox1
        move.w  #24,d0
.ox1:   cmp.w   #296,d0
        ble.s   .ox2
        move.w  #296,d0
.ox2:   cmp.w   #18,d1
        bge.s   .oy1
        move.w  #18,d1
.oy1:   cmp.w   #184,d1
        ble.s   .oy2
        move.w  #184,d1
.oy2:   lea     chunky_buf,a0
        mulu.w  #640,d1
        add.w   d0,d1
        move.b  #190,(a0,d1.l)
        move.b  #255,-1(a0,d1.l)
        move.b  #255,1(a0,d1.l)
        move.b  #255,-320(a0,d1.l)
        move.b  #255,320(a0,d1.l)
.ld_end:rts

fs2_draw_live_radar:
        movem.l d0-d7/a0-a2,-(sp)
        lea     fs2_ships,a1
        lea     chunky_buf,a2
        moveq   #FS2_MAX_SHIPS-1,d7
.rd_lp: tst.w   24(a1)
        ble.w   .rd_nx

        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2

        lea     sin_tab,a0
        move.w  cam_yaw,d3
        and.w   #255,d3
        add.w   d3,d3
        move.w  (a0,d3.w),d4
        add.w   #128,d3
        and.w   #510,d3
        move.w  (a0,d3.w),d5

        move.w  d0,d6
        muls.w  d5,d6
        move.w  d2,d3
        muls.w  d4,d3
        sub.l   d3,d6
        asr.l   #8,d6

        muls.w  d4,d0
        muls.w  d5,d2
        add.l   d0,d2
        asr.l   #8,d2

        asr.w   #4,d6
        asr.w   #4,d2
        cmp.w   #-42,d6
        bge.s   .rx1
        move.w  #-42,d6
.rx1:   cmp.w   #42,d6
        ble.s   .rx2
        move.w  #42,d6
.rx2:   cmp.w   #-20,d2
        bge.s   .rz1
        move.w  #-20,d2
.rz1:   cmp.w   #20,d2
        ble.s   .rz2
        move.w  #20,d2
.rz2:   add.w   #160,d6
        neg.w   d2
        add.w   #226,d2

        move.b  #190,d3
        tst.b   29(a1)
        bne.s   .rc_ok
        move.b  #158,d3
.rc_ok: mulu.w  #640,d2
        add.w   d6,d2
        move.b  d3,(a2,d2.l)
        move.b  d3,1(a2,d2.l)
        tst.w   d1
        bpl.s   .r_dn
        move.b  #255,-320(a2,d2.l)
        bra.s   .rd_nx
.r_dn:  move.b  #255,320(a2,d2.l)

.rd_nx: lea     FS2_SHIP_SIZE(a1),a1
        dbf     d7,.rd_lp
        movem.l (sp)+,d0-d7/a0-a2
        rts

        section fs2_data,data_p
        even
fs2_locked_idx: dc.w FS2_MAX_SHIPS-1
fs2_fire_cd:    dc.w 0
fs2_msl_cd:     dc.w 0
fs2_bx1:        dc.w 0
fs2_cam_x1:     dc.w 0
fs2_cam_y1:     dc.w 0
fs2_cam_z1:     dc.w 0
fs2_by1:        dc.w 0
fs2_bx2:        dc.w 0
fs2_by2:        dc.w 0
fs2_msg_id:     dc.w 1
fs2_msg_timer:  dc.w 180
fs2_kills:      dc.w 0
fs2_stage:      dc.w 0
fs2_tgt_hull:   dc.w 100
fs2_tgt_dist:   dc.w 520
fs2_tgt_type:   dc.b 0
fs2_tgt_team:   dc.b 0
fs2_boom_timer: dc.w 0
fs2_boom_x:     dc.l 0
fs2_boom_y:     dc.l 0
fs2_boom_z:     dc.l 0

fs2_ships:
        ; Statek 0: Shivan SF Mara #1 (Etap 1 - zwiadowca)
        dc.l    50<<16, 15<<16, 760<<16
        dc.w    0, 0, 0, 128, 0, 0, 90, 90
        dc.b    0, 1
        dc.w    0
        ; Statek 1: GTVA GTC Fenris (sojuszniczy krazownik do obrony)
        dc.l    -1150<<16, -240<<16, 2500<<16
        dc.w    4, 0, -2, 64, 0, 0, 600, 600
        dc.b    2, 0
        dc.w    0
        ; Statek 2: Shivan SF Mara #2 (Etap 1 - drugi zwiadowca)
        dc.l    380<<16, 110<<16, 940<<16
        dc.w    0, 0, 0, 140, 0, 0, 90, 90
        dc.b    0, 1
        dc.w    0
        ; Statek 3: GTVA GTF Hercules (skrzydlowy Alpha 2)
        dc.l    -320<<16, 95<<16, 640<<16
        dc.w    0, 0, 0, 16, 0, 0, 110, 110
        dc.b    1, 0
        dc.w    0
        ; Statek 4: Shivan SD Lucifer (HP=0 na starcie -> wskakuje z nadprzestrzeni w Etapie 2!)
        dc.l    680<<16, -120<<16, 1850<<16
        dc.w    0, 0, 0, 192, 0, 0, 0, 220
        dc.b    3, 1
        dc.w    0
        dcb.b   9*FS2_SHIP_SIZE,0

fs2_star_seed:
        dc.w    374,84
        dc.b    255,0
        dc.w    340,196
        dc.b    158,1
        dc.w    368,157
        dc.b    146,2
        dc.w    400,104
        dc.b    255,0
        dc.w    373,55
        dc.b    158,1
        dc.w    435,204
        dc.b    146,2
        dc.w    66,178
        dc.b    255,0
        dc.w    413,206
        dc.b    158,1
        dc.w    318,9
        dc.b    146,2
        dc.w    361,60
        dc.b    255,0
        dc.w    471,126
        dc.b    158,1
        dc.w    175,160
        dc.b    146,2
        dc.w    468,135
        dc.b    255,0
        dc.w    205,34
        dc.b    158,1
        dc.w    44,36
        dc.b    146,2
        dc.w    417,27
        dc.b    255,0
        dc.w    17,100
        dc.b    158,1
        dc.w    201,53
        dc.b    146,2
        dc.w    291,100
        dc.b    255,0
        dc.w    463,160
        dc.b    158,1
        dc.w    12,170
        dc.b    146,2
        dc.w    442,117
        dc.b    255,0
        dc.w    46,157
        dc.b    158,1
        dc.w    218,92
        dc.b    146,2
        dc.w    189,25
        dc.b    255,0
        dc.w    506,233
        dc.b    158,1
        dc.w    25,249
        dc.b    146,2
        dc.w    361,131
        dc.b    255,0
        dc.w    268,34
        dc.b    158,1
        dc.w    133,30
        dc.b    146,2
        dc.w    174,161
        dc.b    255,0
        dc.w    80,98
        dc.b    158,1
        dc.w    450,129
        dc.b    146,2
        dc.w    54,76
        dc.b    255,0
        dc.w    437,178
        dc.b    158,1
        dc.w    43,220
        dc.b    146,2
        dc.w    294,79
        dc.b    255,0
        dc.w    57,236
        dc.b    158,1
        dc.w    355,194
        dc.b    146,2
        dc.w    70,106
        dc.b    255,0
        dc.w    360,134
        dc.b    158,1
        dc.w    218,98
        dc.b    146,2
        dc.w    139,247
        dc.b    255,0
        dc.w    401,219
        dc.b    158,1
        dc.w    258,81
        dc.b    146,2
        dc.w    226,170
        dc.b    255,0
        dc.w    402,99
        dc.b    158,1
        dc.w    427,81
        dc.b    146,2
        dc.w    480,164
        dc.b    255,0
        dc.w    40,15
        dc.b    158,1
        dc.w    196,223
        dc.b    146,2
        dc.w    314,161
        dc.b    255,0
        dc.w    412,183
        dc.b    158,1
        dc.w    230,156
        dc.b    146,2
        dc.w    450,194
        dc.b    255,0
        dc.w    389,73
        dc.b    158,1
        dc.w    282,121
        dc.b    146,2
        dc.w    394,43
        dc.b    255,0
        dc.w    471,1
        dc.b    158,1
        dc.w    350,43
        dc.b    146,2
        dc.w    281,251
        dc.b    255,0
        dc.w    398,71
        dc.b    158,1
        dc.w    38,193
        dc.b    146,2
        dc.w    200,227
        dc.b    255,0
        dc.w    116,124
        dc.b    158,1
        dc.w    308,26
        dc.b    146,2
        dc.w    503,108
        dc.b    255,0
        dc.w    364,168
        dc.b    158,1
        dc.w    283,52
        dc.b    146,2
        dc.w    156,22
        dc.b    255,0
        dc.w    508,151
        dc.b    158,1
        dc.w    16,76
        dc.b    146,2
        dc.w    151,238
        dc.b    255,0
        dc.w    82,250
        dc.b    158,1
        dc.w    468,10
        dc.b    146,2
        dc.w    179,98
        dc.b    255,0
        dc.w    166,121
        dc.b    158,1
        dc.w    228,21
        dc.b    146,2
        dc.w    451,236
        dc.b    255,0
        dc.w    415,157
        dc.b    158,1
        dc.w    320,12
        dc.b    146,2
        dc.w    436,180
        dc.b    255,0
        dc.w    104,86
        dc.b    158,1
        dc.w    83,7
        dc.b    146,2
        dc.w    306,99
        dc.b    255,0
        dc.w    160,100
        dc.b    158,1
        dc.w    109,40
        dc.b    146,2
        dc.w    163,207
        dc.b    255,0
        dc.w    251,30
        dc.b    158,1
        dc.w    440,116
        dc.b    146,2
        dc.w    425,168
        dc.b    255,0
        dc.w    472,242
        dc.b    158,1
        dc.w    198,37
        dc.b    146,2
        dc.w    75,34
        dc.b    255,0
        dc.w    139,184
        dc.b    158,1
        dc.w    279,193
        dc.b    146,2
        dc.w    28,0
        dc.b    255,0
        dc.w    250,30
        dc.b    158,1
        dc.w    117,203
        dc.b    146,2
        dc.w    285,146
        dc.b    255,0
        dc.w    159,3
        dc.b    158,1
        dc.w    424,153
        dc.b    146,2
        dc.w    497,190
        dc.b    255,0
        dc.w    39,165
        dc.b    158,1
        dc.w    13,28
        dc.b    146,2
        dc.w    91,27
        dc.b    255,0
        dc.w    383,223
        dc.b    158,1
        dc.w    431,203
        dc.b    146,2
        dc.w    484,88
        dc.b    255,0
        dc.w    12,254
        dc.b    158,1
        dc.w    188,97
        dc.b    146,2
        dc.w    75,217
        dc.b    255,0
        dc.w    193,45
        dc.b    158,1
        dc.w    161,213
        dc.b    146,2
        dc.w    227,41
        dc.b    255,0
        dc.w    228,95
        dc.b    158,1
        dc.w    447,10
        dc.b    146,2
        dc.w    435,156
        dc.b    255,0
        dc.w    106,164
        dc.b    158,1
        dc.w    288,26
        dc.b    146,2
        dc.w    502,187
        dc.b    255,0
        dc.w    333,12
        dc.b    158,1
        dc.w    369,169
        dc.b    146,2
        dc.w    221,52
        dc.b    255,0
        dc.w    27,31
        dc.b    158,1
        dc.w    411,203
        dc.b    146,2
        dc.w    39,204
        dc.b    255,0
        dc.w    0,20
        dc.b    158,1
        section fs2_bss,bss_p
        even
fs2_proj_verts: ds.w 2048
        section fs2_data,data_p
        even
fs2_bolts:      ds.b FS2_MAX_BOLTS*FS2_BOLT_SIZE

        section code,code
fs2_draw_explosion_3d:
        tst.w   fs2_boom_timer
        ble.w   .bm_dn
        subq.w  #1,fs2_boom_timer
        movem.l d0-d6/a0-a2,-(sp)
        move.l  fs2_boom_x,d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  fs2_boom_y,d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  fs2_boom_z,d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2

        lea     cam_m00,a2
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3

        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        cmp.w   #56,d0
        blt.w   .bm_pop

        ext.l   d3
        asl.l   #8,d3
        divs.w  d0,d3
        add.w   #320,d3
        ext.l   d4
        asl.l   #8,d4
        divs.w  d0,d4
        add.w   #128,d4

        cmp.w   #52,d3
        blt.w   .bm_pop
        cmp.w   #268,d3
        bgt.w   .bm_pop
        cmp.w   #64,d4
        blt.w   .bm_pop
        cmp.w   #168,d4
        bgt.w   .bm_pop

        ; Duzy, dynamiczny promien wybuchu R (10..34 px) rozlozony na 75 klatek
        move.w  #76,d5
        sub.w   fs2_boom_timer,d5       ; faza 1..75
        lsr.w   #1,d5                   ; 1..37
        move.l  #18000,d1
        divs.w  d0,d1
        cmp.w   #12,d1
        bge.s   .fb_p1
        moveq   #12,d1
.fb_p1: cmp.w   #30,d1
        ble.s   .fb_p2
        moveq   #30,d1
.fb_p2: mulu.w  d1,d5
        lsr.w   #4,d5                   ; R = 6..34 px!
        cmp.w   #8,d5
        bge.s   .fb_r1
        moveq   #8,d5
.fb_r1: cmp.w   #34,d5
        ble.s   .fb_r2
        moveq   #34,d5
.fb_r2:
        lea     chunky_buf,a0
        mulu.w  #640,d4
        add.w   d3,d4
        adda.l  d4,a0                   ; a0 = centrum eksplozji

        ; 1. Pelna, wielowarstwowa ognista kula (promien R1 = R * 2 / 3 -> 6..22 px)
        move.w  d5,d7
        mulu.w  #2,d7
        divu.w  #3,d7                   ; d7 = promien kuli ognia (max 22 px = 45x45 px srednicy!)
        move.w  d7,d6
        mulu.w  d6,d6                   ; R1^2
        move.w  d6,d1
        lsr.w   #1,d1                   ; granica strefy pomaranczowej
        move.w  d6,d2
        lsr.w   #2,d2                   ; granica zoltego jadra

        move.w  d7,d3
        neg.w   d3
.fb_ylp:move.w  d3,d4
        muls.w  #640,d4
        lea     (a0,d4.l),a1
        move.w  d3,d4
        muls.w  d4,d4

        move.w  d7,d0
        neg.w   d0
.fb_xlp:move.w  d0,d5
        muls.w  d5,d5
        add.w   d4,d5                   ; dx^2 + dy^2
        cmp.w   d6,d5
        bgt.s   .fb_xnx
        cmp.w   d2,d5
        bgt.s   .fb_mid
        move.b  #95,(a1,d0.w)
        cmp.w   #50,fs2_boom_timer
        blt.s   .fb_xnx
        move.b  #255,(a1,d0.w)
        bra.s   .fb_xnx
.fb_mid:cmp.w   d1,d5
        bgt.s   .fb_out
        move.b  #127,(a1,d0.w)
        bra.s   .fb_xnx
.fb_out:move.b  #127,(a1,d0.w)
.fb_xnx:addq.w  #1,d0
        cmp.w   d7,d0
        ble.s   .fb_xlp

        addq.w  #1,d3
        cmp.w   d7,d3
        ble.s   .fb_ylp

        ; 2. 12 asymetrycznych odlamkow 3x3 px rozlatujacych sie poza kule ognia (do 38 px)
        move.w  d7,d5
        addq.w  #6,d5                   ; odleglosc odlamkow = R1 + 6
        cmp.w   #38,d5
        ble.s   .fb_d1
        moveq   #38,d5
.fb_d1: move.w  d5,d6
        lsr.w   #1,d6                   ; polowa odleglosci do asymetrii wektorow

        ; Odlamki po skosach (nie krzyzyk!): (+d5, -d6), (-d5, +d6), (+d6, +d5), (-d6, -d5)
        move.w  d6,d4
        neg.w   d4
        muls.w  #640,d4
        add.w   d5,d4
        move.b  #95,(a0,d4.l)
        move.b  #127,1(a0,d4.l)
        move.b  #127,320(a0,d4.l)
        move.b  #127,321(a0,d4.l)

        move.w  d6,d4
        muls.w  #640,d4
        sub.w   d5,d4
        move.b  #95,(a0,d4.l)
        move.b  #127,-1(a0,d4.l)
        move.b  #127,320(a0,d4.l)
        move.b  #127,319(a0,d4.l)

        move.w  d5,d4
        muls.w  #640,d4
        add.w   d6,d4
        move.b  #95,(a0,d4.l)
        move.b  #127,1(a0,d4.l)
        move.b  #127,320(a0,d4.l)

        move.w  d5,d4
        neg.w   d4
        muls.w  #640,d4
        sub.w   d6,d4
        move.b  #95,(a0,d4.l)
        move.b  #127,-1(a0,d4.l)
        move.b  #127,-320(a0,d4.l)

        ; Druga para asymetrycznych odlamkow: (+d5, +d5-4), (-d5+3, -d5)
        move.w  d5,d4
        subq.w  #4,d4
        muls.w  #640,d4
        add.w   d5,d4
        move.b  #127,(a0,d4.l)
        move.b  #127,1(a0,d4.l)
        move.b  #127,320(a0,d4.l)

        move.w  d5,d4
        neg.w   d4
        muls.w  #640,d4
        sub.w   d5,d4
        addq.w  #5,d4
        move.b  #127,(a0,d4.l)
        move.b  #127,-1(a0,d4.l)
        move.b  #127,-320(a0,d4.l)
.bm_pop:movem.l (sp)+,d0-d6/a0-a2
.bm_dn: rts

; ============================================================================
; REZYSER MISJI FABULARNEJ (ETAP 1: ZWIADOWCY -> ETAP 2: SKOK SD LUCIFER)
; ============================================================================
fs2_mission_director:
        movem.l d0-d2/a0,-(sp)
        lea     fs2_ships,a0

        ; Krazownik AETHER nie wywoluje nagłego Game Over podczas swobodnego lotu i dokowania
        cmp.w   #100,1*FS2_SHIP_SIZE+24(a0)
        bge.s   .st_eval
        move.w  #100,1*FS2_SHIP_SIZE+24(a0)

.st_eval:
        move.w  fs2_stage,d0
        cmp.w   #2,d0
        bge.w   .md_dn

        ; Policz WSZYSTKICH zywych wrogow w sektorze (type < 4, team == 1, HP > 0)
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d1
        moveq   #0,d2
.md_cnt:tst.w   24(a0)
        ble.s   .md_cn1
        cmp.b   #4,28(a0)
        bge.s   .md_cn1
        cmp.b   #1,29(a0)
        bne.s   .md_cn1
        addq.w  #1,d2
.md_cn1:adda.w  #FS2_SHIP_SIZE,a0
        dbf     d1,.md_cnt

        tst.w   d2
        bgt.w   .md_dn                  ; dopoki zyje jakikolwiek wrog, czekaj

        tst.w   d0
        bne.w   .chk_st1

        ; ETAP 0 -> ETAP 1: Wszyscy zwiadowcy zniszczeni! Skok okretu flagowego SD LUCIFER (slot 4)
        lea     fs2_ships,a0
        move.b  #3,4*FS2_SHIP_SIZE+28(a0)
        move.b  #1,4*FS2_SHIP_SIZE+29(a0)
        move.w  #1,fs2_stage
        move.w  #220,d1
        move.b  af_sys_idx,d0
        and.w   #5,d0
        cmp.b   #5,d0
        bne.s   .bs_hp1
        move.w  #480,d1
.bs_hp1:cmp.b   #3,d0
        bne.s   .bs_hp2
        move.w  #420,d1
.bs_hp2:cmp.b   #2,d0
        bne.s   .bs_set
        move.w  #360,d1
.bs_set:move.w  d1,4*FS2_SHIP_SIZE+24(a0)
        move.w  d1,4*FS2_SHIP_SIZE+26(a0)
        move.l  cam_x,d1
        add.l   #420<<16,d1
        move.l  d1,4*FS2_SHIP_SIZE(a0)
        move.l  cam_y,d1
        sub.l   #80<<16,d1
        move.l  d1,4*FS2_SHIP_SIZE+4(a0)
        move.l  cam_z,d1
        add.l   #1550<<16,d1
        move.l  d1,4*FS2_SHIP_SIZE+8(a0)
        move.w  #2,fs2_msg_id
        move.w  #220,fs2_msg_timer
        bsr.w   fs2_target_nearest_enemy
        bra.w   .md_dn

.chk_st1:
        ; ETAP 1 -> SEKTOR WYZWOLONY: Okret flagowy SD LUCIFER i eskorta zniszczone!
        moveq   #0,d1
        move.b  af_sys_idx,d1
        and.w   #5,d1
        lea     af_sector_ctrl,a0
        tst.b   (a0,d1.w)
        beq.s   .sec_alr
        clr.b   (a0,d1.w)
        addq.w  #1,af_liberated_cnt
        add.l   #300,af_credits
.sec_alr:
        cmp.w   #6,af_liberated_cnt
        blt.s   .sec_clr
        move.w  #2,fs2_stage
        jsr     af_save_progress_disk
        bra.w   .md_dn
.sec_clr:
        move.w  #3,fs2_stage
        move.w  #1,fs2_msg_id
        move.w  #240,fs2_msg_timer
        jsr     af_save_progress_disk
.md_dn: movem.l (sp)+,d0-d2/a0
        rts


; ============================================================================
; TERMINAL PORTU ORBITALNEGO CORIOLIS ([D]) — SERWIS & ULEPSZENIA
; ============================================================================


; ============================================================================
; Znajdz obiekt typu d0.b (4=Coriolis, 5=Brama) w fs2_ships
; Zwraca: d0.l = dystans 3D (lub $7fffffff), d1.w = fs2_locked_idx
; ============================================================================
af_find_obj_by_type:
        movem.l d2-d5/a0,-(sp)
        move.b  d0,d4
        move.l  #$7fffffff,d0
        move.w  fs2_locked_idx,d1
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d5
.fo_lp: tst.w   24(a0)
        ble.s   .fo_nx
        cmp.b   28(a0),d4
        bne.s   .fo_nx
        move.l  (a0),d2
        sub.l   cam_x,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bpl.s   .fx_p
        neg.l   d2
.fx_p:  move.l  4(a0),d3
        sub.l   cam_y,d3
        asr.l   #8,d3
        asr.l   #6,d3
        bpl.s   .fy_p
        neg.l   d3
.fy_p:  add.l   d3,d2
        move.l  8(a0),d3
        sub.l   cam_z,d3
        asr.l   #8,d3
        asr.l   #6,d3
        bpl.s   .fz_p
        neg.l   d3
.fz_p:  add.l   d3,d2
        move.l  d2,d0
        move.w  d5,d1
        bra.s   .fo_dn
.fo_nx: adda.w  #32,a0
        dbf     d5,.fo_lp
.fo_dn: movem.l (sp)+,d2-d5/a0
        rts

        include "af_station_nav.i"
        section fastram_data,data
        even
af_max_shield:  dc.w 100
af_credits:     dc.l 800
af_cargo_tons:  dc.w 2
af_paid_kills:  dc.w 0
af_hangar_rot:  dc.w 0
af_liberated_cnt: dc.w 0
af_contracts_done: dc.w 0
af_contract_state: dc.b 0,0
af_scan_tick:   dc.w 0
af_dock_cd:     dc.w 0
af_sector_ctrl: dc.b 35,20,5,15,25,30
af_wpn_level:   dc.b 0,0
        section code,code
        even

; ============================================================================
; KOMPUTER SKOKOW BRAMY NADPRZESTRZENNEJ ([G]) — 6 UKLADOW GWIEZDNYCH
; ============================================================================
; ============================================================================
; Kinowy 45-klatkowy tunel skoku nadprzestrzennego (Brama Skokowa [G])
; ============================================================================
af_play_hyperspace_tunnel:
        jsr     vec_play_jump
        rts

; ============================================================================
; 6 unikalnych scenariuszy bojowo-taktycznych dla 6 ukladow (af_sys_idx 0..5)
; ============================================================================
af_setup_sector_encounter:
        movem.l d0-d4/a0-a1,-(sp)
        clr.w   fs2_stage
        lea     fs2_ships,a0
        moveq   #13,d0
.se_cl: cmp.w   #8,d0                   ; slot 5 = Stacja Orbitalna Coriolis 3D
        beq.s   .se_sk
        cmp.w   #7,d0                   ; slot 6 = Brama Skokowa 3D
        beq.s   .se_sk
        clr.w   24(a0)
        clr.w   26(a0)
.se_sk: adda.w  #32,a0
        dbf     d0,.se_cl

        moveq   #0,d0
        move.b  af_sys_idx,d0
        and.w   #5,d0
        lea     af_enc_tab(pc),a1
        move.l  (a1,d0.w*4),a1          ; tabela 5 statkow (5 x 6 slow = 60 B)

        lea     fs2_ships,a0
        moveq   #4,d1
.se_lp: move.w  (a1)+,d2                ; X relatywne
        ext.l   d2
        asl.l   #8,d2
        asl.l   #8,d2
        add.l   cam_x,d2
        move.l  d2,(a0)

        move.w  (a1)+,d2                ; Y relatywne
        ext.l   d2
        asl.l   #8,d2
        asl.l   #8,d2
        add.l   cam_y,d2
        move.l  d2,4(a0)

        move.w  (a1)+,d2                ; Z relatywne
        ext.l   d2
        asl.l   #8,d2
        asl.l   #8,d2
        add.l   cam_z,d2
        move.l  d2,8(a0)

        clr.l   12(a0)
        clr.w   16(a0)
        clr.l   18(a0)
        clr.w   22(a0)
        move.w  (a1)+,d2                ; HP
        move.w  d2,24(a0)
        move.w  d2,26(a0)
        move.w  (a1)+,28(a0)            ; type (byte 28) + team (byte 29)
        clr.w   30(a0)
        adda.w  #32,a0
        dbf     d1,.se_lp

        lea     fs2_ships,a0
        bsr.w   fs2_target_nearest_enemy
        movem.l (sp)+,d0-d4/a0-a1
        rts

af_enc_tab:     dc.l af_e0,af_e1,af_e2,af_e3,af_e4,af_e5
; Format wpisu: dx, dy, dz, hp, (type<<8)|team (team 1=wrog, 0=sojusznik)
; type: 0=Mara, 1=Hercules, 2=Fenris/Korweta, 3=Flagowiec/Boss
af_e0:  dc.w -180,80,740,90,$0001, -780,-120,1850,520,$0200, 210,-75,860,90,$0001, -120,-90,940,90,$0001, 0,0,0,0,0
af_e1:  dc.w -200,90,780,110,$0001, -780,-120,1850,520,$0200, 220,-85,900,110,$0001, -140,-95,980,240,$0201, 0,0,0,0,0
af_e2:  dc.w 150,70,960,380,$0301, -780,-120,1850,520,$0200, -210,95,800,120,$0001, 200,-90,920,260,$0201, 0,0,0,0,0
af_e3:  dc.w -210,95,780,125,$0001, -750,90,1850,520,$0200, 220,-90,880,125,$0001, -150,80,960,420,$0301, 0,0,0,0,0
af_e4:  dc.w -190,85,780,260,$0201, -760,-90,1850,520,$0200, 210,-85,890,130,$0001, 180,95,970,260,$0201, 0,0,0,0,0
af_e5:  dc.w -190,85,780,280,$0201, -780,-120,1850,520,$0200, 210,-85,890,280,$0201, 80,75,980,550,$0301, 0,0,0,0,0
af_wing_fleet:
        dc.w -420,110,820,110,$0101, 420,-100,880,110,$0101, -240,-95,960,110,$0101
        dc.w -480,160,1020,100,$0001, 480,-150,1080,100,$0001, -220,190,1140,100,$0001, 240,-180,1180,100,$0001

; ============================================================================
; Wyrazne ramki IFF wokol kazdego statku 3D: czerwona=wrog (1), zielona=sojusznik (0)
; ============================================================================
fs2_draw_iff_bracket:
        movem.l d0-d4/a0-a1,-(sp)
        lea     fs2_proj_verts,a1
        move.w  (a1),d0                 ; sx pierwszego wierzcholka
        move.w  2(a1),d1                ; sy
        cmp.w   #20,d0
        blt.w   .ib_dn
        cmp.w   #292,d0
        bgt.w   .ib_dn
        cmp.w   #20,d1
        blt.w   .ib_dn
        cmp.w   #290,d1
        bgt.w   .ib_dn

        ; Kolor IFF: wróg (team==1) -> jasnoczerwony (123), stacja/brama (type>=4) -> blekit (156), sojusznik (team==0) -> zielony (158)
        move.b  #156,d4
        cmp.b   #4,28(a4)
        bge.s   .ib_dr
        move.b  29(a4),d2
        cmp.b   #1,d2
        bne.s   .ib_al
        move.b  #123,d4
        bra.s   .ib_dr
.ib_al: tst.b   d2
        bne.s   .ib_dr
        move.b  #158,d4

.ib_dr: subq.w  #7,d0
        subq.w  #7,d1
        mulu.w  #640,d1
        add.w   d0,d1
        lea     chunky_buf,a0
        adda.l  d1,a0
        ; 4 narozniki ramki 15x15 px
        move.b  d4,(a0)
        move.b  d4,1(a0)
        move.b  d4,2(a0)
        move.b  d4,320(a0)
        move.b  d4,640(a0)

        move.b  d4,12(a0)
        move.b  d4,13(a0)
        move.b  d4,14(a0)
        move.b  d4,334(a0)
        move.b  d4,654(a0)

        move.b  d4,22*640(a0)
        move.b  d4,24*640(a0)
        move.b  d4,26*640(a0)
        move.b  d4,26*640+2(a0)
        move.b  d4,26*640+4(a0)

        move.b  d4,22*640+28(a0)
        move.b  d4,24*640+28(a0)
        move.b  d4,26*640+28(a0)
        move.b  d4,26*640+24(a0)
        move.b  d4,26*640+26(a0)
.ib_dn: movem.l (sp)+,d0-d4/a0-a1
        rts

; ============================================================================
; Pyl kosmiczny 3D wokol kokpitu: smugi predkosci reagujace na lot i dopalacz
; ============================================================================
fs2_draw_space_dust:
        movem.l d0-d7/a0-a2,-(sp)
        lea     af_dust_seeds(pc),a1
        lea     chunky_buf,a0
        moveq   #27,d7                  ; 28 drobinek pylu 3D

.ds_lp: ; Wylicz pozycje czasteczki wzgledem kamery zawinieta w szescian 512x512x512
        move.w  (a1)+,d0
        move.l  cam_x,d3
        asr.l   #8,d3
        asr.l   #6,d3
        sub.w   d3,d0
        and.w   #$1ff,d0
        sub.w   #256,d0                 ; dx (-256..+255)

        move.w  (a1)+,d1
        move.l  cam_y,d3
        asr.l   #8,d3
        asr.l   #6,d3
        sub.w   d3,d1
        and.w   #$1ff,d1
        sub.w   #256,d1                 ; dy (-256..+255)

        move.w  (a1)+,d2
        move.l  cam_z,d3
        asr.l   #8,d3
        asr.l   #6,d3
        sub.w   d3,d2
        and.w   #$1ff,d2
        sub.w   #256,d2                 ; dz (-256..+255)

        ; Obrot do ukladu kamery (cam_m00)
        lea     cam_m00,a2
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3                   ; rx

        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4                   ; ry

        move.w  d0,d5
        muls.w  12(a2),d5
        move.w  d1,d6
        muls.w  14(a2),d6
        add.l   d6,d5
        move.w  d2,d6
        muls.w  16(a2),d6
        add.l   d6,d5
        asr.l   #8,d5                   ; rz

        cmp.w   #36,d5
        blt.w   .ds_nx                  ; za kamera

        ; Rzut perspektywiczny glowy drobinki
        ext.l   d3
        asl.l   #8,d3
        divs.w  d5,d3
        add.w   #320,d3                 ; sx1

        ext.l   d4
        asl.l   #8,d4
        divs.w  d5,d4
        add.w   #155,d4                 ; sy1

        cmp.w   #26,d3
        blt.w   .ds_nx
        cmp.w   #292,d3
        bgt.w   .ds_nx
        cmp.w   #20,d4
        blt.w   .ds_nx
        cmp.w   #182,d4
        bgt.w   .ds_nx

        ; Rysuj glowe pylu (jasny punkt)
        move.w  d4,d0
        mulu.w  #640,d0
        add.w   d3,d0
        move.b  #254,(a0,d0.l)

        ; Smuga predkosci 3D (aktywna juz od normalnego ciagu ship_speed_val >= 2!)
        move.w  ship_speed_val,d6
        cmp.w   #2,d6
        blt.s   .ds_nx
        move.w  d3,d1
        sub.w   #160,d1
        asr.w   #3,d1
        add.w   d3,d1                   ; sx2 (rozciagniecie radialne)
        move.w  d4,d2
        sub.w   #116,d2
        asr.w   #3,d2
        add.w   d4,d2                   ; sy2
        cmp.w   #26,d1
        blt.s   .ds_nx
        cmp.w   #292,d1
        bgt.s   .ds_nx
        cmp.w   #20,d2
        blt.s   .ds_nx
        cmp.w   #182,d2
        bgt.s   .ds_nx
        mulu.w  #640,d2
        add.w   d1,d2
        move.b  #156,(a0,d2.l)
        tst.b   boost_held
        beq.s   .ds_nx
        move.b  #255,(a0,d2.l)          ; Na dopalaczu smugi swieca pelna biela!

.ds_nx: dbf     d7,.ds_lp
        movem.l (sp)+,d0-d7/a0-a2
        rts

af_dust_seeds:
        dc.w 45,112,78, -190,44,210, 130,-85,340, -65,190,415
        dc.w 220,-140,95, -240,-60,180, 18,75,290, -115,-195,460
        dc.w 175,215,150, -35,-110,375, 95,30,490, -210,145,60
        dc.w 155,-220,255, -80,85,310, 245,160,400, -150,-35,125
        dc.w 30,-175,220, -230,200,350, 110,135,440, -45,-240,85
        dc.w 200,-20,320, -170,65,475, 70,240,165, -125,-155,270
        dc.w 140,10,395, -25,170,110, 235,-95,430, -195,-125,205
