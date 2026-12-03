        section code,code
FS2_MAX_SHIPS   equ 8
FS2_SHIP_SIZE   equ 32
FS2_MAX_BOLTS   equ 16
FS2_BOLT_SIZE   equ 24

fs2_render_space_skybox:
        movem.l d0-d7/a0-a3,-(sp)
        move.l  af_sky360_ptr,d0
        beq.w   .sk_fb
        move.l  d0,a2
        lea     chunky_buf,a1
        move.w  cam_yaw,d4
        asl.w   #1,d4
        move.w  cam_pitch,d5
        asl.w   #1,d5
        moveq   #0,d6
.sk_y:  moveq   #0,d0
        move.w  d6,d0
        add.w   d5,d0
        and.w   #$ff,d0
        mulu.w  #320,d0
        lea     (a2,d0.l),a3
        move.w  d4,d1
        and.w   #319,d1
        moveq   #79,d2
.sk_x:  move.b  (a3,d1.w),d3
        addq.w  #1,d1
        cmp.w   #320,d1
        blt.s   .sx1
        sub.w   #320,d1
.sx1:   lsl.w   #8,d3
        move.b  (a3,d1.w),d3
        addq.w  #1,d1
        cmp.w   #320,d1
        blt.s   .sx2
        sub.w   #320,d1
.sx2:   swap    d3
        move.b  (a3,d1.w),d3
        addq.w  #1,d1
        cmp.w   #320,d1
        blt.s   .sx3
        sub.w   #320,d1
.sx3:   lsl.w   #8,d3
        move.b  (a3,d1.w),d3
        addq.w  #1,d1
        cmp.w   #320,d1
        blt.s   .sx4
        sub.w   #320,d1
.sx4:   move.l  d3,(a1)+
        dbf     d2,.sk_x
        addq.w  #1,d6
        cmp.w   #196,d6
        blt.s   .sk_y
        move.w  #5119,d0
        moveq   #0,d1
.sk_bt: move.l  d1,(a1)+
        dbf     d0,.sk_bt

        lea     fs2_star_seed,a0
        lea     chunky_buf,a1
        move.w  cam_yaw,d4
        asl.w   #2,d4
        move.w  cam_pitch,d5
        asl.w   #2,d5
        moveq   #127,d7
.st_lp: move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.b  (a0)+,d2
        move.b  (a0)+,d3
        move.w  d4,d6
        lsr.w   d3,d6
        sub.w   d6,d0
        and.w   #511,d0
        cmp.w   #320,d0
        bge.s   .st_nx
        move.w  d5,d6
        lsr.w   d3,d6
        sub.w   d6,d1
        and.w   #255,d1
        cmp.w   #244,d1
        bge.s   .st_nx
        mulu.w  #320,d1
        add.w   d0,d1
        move.b  d2,(a1,d1.l)
        tst.b   d3
        bne.s   .st_nx
        move.b  #156,1(a1,d1.l)
.st_nx: dbf     d7,.st_lp
        bsr.w   af_draw_frontier_planet
        movem.l (sp)+,d0-d7/a0-a3
        rts
.sk_fb: lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.sfb_l: move.l  d1,(a0)+
        dbf     d0,.sfb_l
        bsr.w   af_draw_frontier_planet
        movem.l (sp)+,d0-d7/a0-a3
        rts

; ============================================================================
; Cieniowany horyzont i krzywizna planety AGA (styl Frontier: Elite II)
; Kolor zalezy od wybranego ukladu af_sys_idx (Solis / Kharak-IV / Tartarus)
; ============================================================================
af_draw_frontier_planet:
        tst.b   af_planet_vis
        beq.w   .fp_done
        movem.l d0-d7/a0-a6,-(sp)
        move.l  af_voxel_ptr,d0
        beq.w   .fp_pop
        move.l  d0,a2
        move.l  d0,a3
        adda.l  #65536,a3
        lea     sin_tab_1024,a4

        ; Baza koloru terenu wg ukladu af_sys_idx (Solis=144 ocean, Kharak-IV=164 pustynia, Tartarus=112 lawa)
        move.b  #144,fs2_vox_tint
        move.b  af_sys_idx,d0
        cmp.b   #1,d0
        bne.s   .vp_s2
        move.b  #164,fs2_vox_tint
        bra.s   .vp_st
.vp_s2: cmp.b   #2,d0
        bne.s   .vp_st
        move.b  #112,fs2_vox_tint

.vp_st: move.w  #116,d0
        move.w  cam_pitch,d1
        sub.w   #112,d1
        asr.w   #1,d1
        sub.w   d1,d0
        move.w  d0,fs2_vox_horz

        moveq   #0,d5
.vx_col:move.w  d5,d0
        sub.w   #40,d0
        asl.w   #2,d0
        add.w   cam_yaw,d0
        and.w   #$3ff,d0
        move.w  (a4,d0.w*2),d1
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a4,d0.w*2),d2

        move.l  cam_x,d3
        asr.l   #6,d3
        move.l  cam_z,d4
        asr.l   #6,d4

        move.w  #184,a5
        moveq   #1,d6
.vx_ray:add.w   d1,d3
        add.w   d2,d4

        moveq   #0,d0
        move.w  d4,d0
        and.w   #$ff00,d0
        move.w  d3,d7
        lsr.w   #8,d7
        add.w   d7,d0

        moveq   #0,d7
        move.b  (a2,d0.l),d7
        move.b  (a3,d0.l),fs2_vox_col

        move.w  #145,d0
        sub.w   d7,d0
        muls.w  #26,d0
        move.w  d6,d7
        addq.w  #6,d7
        divs.w  d7,d0
        add.w   fs2_vox_horz,d0

        cmp.w   #88,d0
        bge.s   .vy_ok
        move.w  #88,d0
.vy_ok: cmp.w   a5,d0
        bge.s   .vx_nxt

        move.b  fs2_vox_col,d7
        and.b   #$0f,d7
        add.b   fs2_vox_tint,d7
        cmp.w   #26,d6
        blt.s   .vc_pk
        subq.b  #2,d7
.vc_pk: move.b  d7,fs2_vox_p4
        move.b  d7,fs2_vox_p4+1
        move.b  d7,fs2_vox_p4+2
        move.b  d7,fs2_vox_p4+3
        move.l  fs2_vox_p4,a6

        move.w  a5,d7
        sub.w   d0,d7
        move.w  d0,a5
        mulu.w  #320,d0
        move.w  d5,a1
        adda.w  a1,a1
        adda.w  a1,a1
        add.l   a1,d0
        lea     chunky_buf,a0
        adda.l  d0,a0
.vy_dr: move.l  a6,(a0)
        adda.w  #320,a0
        dbf     d7,.vy_dr

.vx_nxt:addq.w  #1,d6
        cmp.w   #40,d6
        blt.w   .vx_ray

        addq.w  #1,d5
        cmp.w   #80,d5
        blt.w   .vx_col
        addq.w  #1,af_scan_tick
        cmp.w   #90,af_scan_tick
        blt.s   .fp_pop
        clr.w   af_scan_tick
        addq.w  #1,af_cargo_tons
        cmp.b   #3,player_role
        bne.s   .sc_s
        addq.w  #1,af_cargo_tons
.sc_s:  moveq   #0,d1
        move.b  af_sys_idx,d1
        and.w   #5,d1
        lea     af_sector_ctrl,a0
        addq.b  #5,(a0,d1.w)
.fp_pop: movem.l (sp)+,d0-d7/a0-a6
.fp_done:
        rts

fs2_vox_horz:   dc.w 116
fs2_vox_col:    dc.b 0
fs2_vox_tint:   dc.b 144
        even
fs2_vox_p4:     dc.l 0

fs2_update_and_draw_world:
        movem.l d0-d7/a0-a5,-(sp)
        jsr     clear_zbuffer_v2
        clr.b   target_locked

        ; Klawisz P ($19) = przelacz widok horyzontu planety AGA (Frontier: Elite II)
        cmp.b   #$19,kbd_held_raw
        bne.s   .chk_sup
        move.b  #$ff,kbd_held_raw
        eor.b   #1,af_planet_vis
        moveq   #2,d0
        tst.b   af_planet_vis
        beq.s   .pm_sp
        moveq   #3,d0
.pm_sp: bsr.w   af_switch_music
        bra.w   .chk_e

        ; Klawisz V ($34) = wezwanie statku wsparcia TCS Support (tarcze + rakiety 100%)
.chk_sup:
        cmp.b   #$34,kbd_held_raw
        bne.s   .chk_jump
        move.b  #$ff,kbd_held_raw
        move.w  af_max_shield,player_shield
        move.w  #256,weapon_energy
        clr.w   fs2_msl_cd
        move.w  #1,fs2_msg_id
        move.w  #150,fs2_msg_timer
        jsr     fs2_play_laser_sfx
        bra.w   .chk_e

        ; Klawisz G ($24) = Komputer Skokow Bramy Nadprzestrzennej (wybor 6 ukladow + przerywnik!)
.chk_jump:
        cmp.b   #$24,kbd_held_raw
        bne.s   .chk_dock
        move.b  #$ff,kbd_held_raw
        bsr.w   af_jumpgate_computer
        bra.w   .chk_e

        ; Klawisz D ($22) = dokowanie w Stacji Orbitalnej Coriolis
.chk_dock:
        cmp.b   #$22,kbd_held_raw
        bne.s   .chk_e
        move.b  #$ff,kbd_held_raw
        bsr.w   af_dock_station_terminal

.chk_e:
        ; Klawisz E ($12) = auto-namierzanie najblizszego wroga
        cmp.b   #$12,kbd_held_raw
        bne.s   .chk_tk
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_target_nearest_enemy
        bra.s   .no_tgt

        ; Klawisz T ($14) = reczne przelaczanie wszystkich statkow
.chk_tk:cmp.b   #$14,kbd_held_raw
        bne.s   .chk_valid_t
        move.b  #$ff,kbd_held_raw
.nxt_t: subq.w  #1,fs2_locked_idx
        bpl.s   .chk_t
        move.w  #FS2_MAX_SHIPS-1,fs2_locked_idx
.chk_t: move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        tst.w   24(a0,d0.w)
        ble.s   .nxt_t
        bra.s   .no_tgt

        ; Jesli aktualny cel nie zyje, automatycznie namierz najblizszego wroga
.chk_valid_t:
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        tst.w   24(a0,d0.w)
        bgt.s   .no_tgt
        bsr.w   fs2_target_nearest_enemy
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
        move.w  12(a4),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #4,d0
        add.l   d0,(a4)
        move.w  14(a4),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #4,d0
        add.l   d0,4(a4)
        move.w  16(a4),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #4,d0
        add.l   d0,8(a4)

        move.w  user_yaw,-(sp)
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
        subq.w  #3,22(a4)               ; obrot pierścienia Bramy Skokowej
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
.m_fen: lea     fs2_fenris_verts,a0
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
        move.w  #1250,d1                ; duze okrety liniowe (Fenris/Lucifer) przycinane przy 1250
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

        move.l  d7,-(sp)
        move.w  d0,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        move.l  (sp)+,d7

        movem.l d7/a4,-(sp)
        move.l  a3,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        movem.l (sp)+,d7/a4

        cmp.w   fs2_locked_idx,d7
        bne.s   .sh_nx
        move.w  24(a4),fs2_tgt_hull
        move.b  28(a4),fs2_tgt_type
        move.l  8(a4),d0
        sub.l   cam_z,d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .dz_p
        neg.w   d0
.dz_p:  lsr.w   #2,d0
        move.w  d0,fs2_tgt_dist
        bsr.w   fs2_draw_target_and_lead

.sh_nx: lea     FS2_SHIP_SIZE(a4),a4
        dbf     d7,.sh_lp

        bsr.w   fs2_update_and_draw_bolts
        bsr.w   fs2_draw_explosion_3d
        bsr.w   fs2_mission_director
        tst.w   fs2_msg_timer
        ble.s   .no_rad_hd
        moveq   #0,d0
        lea     chunky_buf+34*320+14,a3
        jsr     af_draw_talking_head
.no_rad_hd:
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
        move.w  fs2_locked_idx,d5       ; domyslnie zachowaj obecny indeks

.tn_lp: tst.w   24(a0)                  ; czy statek zyje?
        ble.s   .tn_nx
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
        neg.w   d1
.dy_p:  add.w   d1,d0
        move.l  8(a0),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bpl.s   .dz_p
        neg.w   d2
.dz_p:  add.w   d2,d0
        ext.l   d0

        cmp.l   d6,d0
        bge.s   .tn_nx
        move.l  d0,d6
        move.w  d7,d5                   ; zapisz indeks najblizszego wroga

.tn_nx: lea     FS2_SHIP_SIZE(a0),a0
        dbf     d7,.tn_lp

        move.w  d5,fs2_locked_idx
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
        asr.w   #3,d4
        move.w  d1,d5
        neg.w   d5
        asr.w   #3,d5
        btst    #1,d7
        beq.s   .orb_ok
        neg.w   d4
        neg.w   d5
        add.w   #180,d2                 ; drugi mysliwiec trzyma inny pulap Y
.orb_ok:

        ; Strefa bezpieczna < 650: natychmiastowe odepchniecie od kabiny!
        cmp.w   #650,d6
        bge.s   .dist_ok
        neg.w   d1
        neg.w   d2
        neg.w   d3
        asr.w   #2,d1
        asr.w   #2,d2
        asr.w   #2,d3
        add.w   d4,d1
        add.w   d5,d3
        bra.s   .clamp_v

.dist_ok:
        ; Strefa optymalna 650..1050: tylko plynny lot po orbicie (brak szarzowania na szybe!)
        cmp.w   #1050,d6
        bgt.s   .too_far
        move.w  d4,d1
        asr.w   #3,d2
        move.w  d5,d3
        bra.s   .clamp_v

.too_far:
        ; Daleko > 1050: spokojne zblizanie do strefy walki
        asr.w   #4,d1
        asr.w   #4,d2
        asr.w   #6,d3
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
        and.w   #63,d0
        cmp.w   #20,d0
        bne.s   .ai_dn
        bsr.w   fs2_spawn_enemy_bolt
.ai_dn: rts

fs2_spawn_player_bolts:
        movem.l d0-d6/a0-a1,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d1               ; domyslny kierunek przodu X
        move.w  14(a0),d4               ; domyslny kierunek przodu Y
        move.w  16(a0),d2               ; domyslny kierunek przodu Z
        asr.w   #1,d1
        asr.w   #1,d4
        asr.w   #1,d2

        ; Jesli namierzony wrog zyje i jest przed dziobem (rz > 120), skieruj wiazki prosto w niego
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a1
        adda.w  d0,a1
        tst.w   24(a1)
        ble.s   .aim_ok
        cmp.b   #1,29(a1)
        bne.s   .aim_ok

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

        move.w  d0,-(sp)
        move.w  d3,-(sp)
        move.w  d5,-(sp)
        muls.w  12(a0),d0
        muls.w  14(a0),d3
        add.l   d3,d0
        muls.w  16(a0),d5
        add.l   d5,d0
        asr.l   #8,d0                   ; rz
        move.w  (sp)+,d5
        move.w  (sp)+,d3
        cmp.w   #120,d0
        bge.s   .aim_tgt
        addq.l  #2,sp
        bra.s   .aim_ok

.aim_tgt:
        move.w  d0,-(sp)
        move.w  d3,d4
        ext.l   d4
        asl.l   #7,d4
        divs.w  (sp),d4
        move.w  d5,d2
        ext.l   d2
        asl.l   #7,d2
        divs.w  (sp),d2
        move.w  2(sp),d1
        ext.l   d1
        asl.l   #7,d1
        divs.w  (sp)+,d1
        addq.l  #2,sp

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
        move.w  #55,18(a1)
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
        move.w  #55,18(a1)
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
        cmp.b   #1,29(a2)
        bne.w   .ht_nx
        move.l  (a1),d0
        sub.l   (a2),d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .dxp
        neg.w   d0
.dxp:   cmp.w   #320,d0
        bgt.w   .ht_nx
        move.l  4(a1),d1
        sub.l   4(a2),d1
        asr.l   #8,d1
        asr.l   #6,d1
        bpl.s   .dyp
        neg.w   d1
.dyp:   cmp.w   #320,d1
        bgt.w   .ht_nx
        move.l  8(a1),d2
        sub.l   8(a2),d2
        asr.l   #8,d2
        asr.l   #6,d2
        bpl.s   .dzp
        neg.w   d2
.dzp:   cmp.w   #320,d2
        bgt.w   .ht_nx

        clr.w   18(a1)
        move.w  #6,hit_marker_timer
        cmp.b   #2,20(a1)
        bne.s   .no_mbm
        move.w  #10,fs2_boom_timer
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
        move.w  #12,fs2_boom_timer
        addq.w  #1,fs2_kills
        move.w  #3,fs2_msg_id
        jsr     fs2_play_voice_kill
        move.w  #140,fs2_msg_timer
        bsr.w   fs2_target_nearest_enemy
        jsr     fs2_play_boom_sfx
        move.l  (a2),fs2_boom_x
        move.l  4(a2),fs2_boom_y
        move.l  8(a2),fs2_boom_z
        clr.w   24(a2)
        bra.w   .bl_nx

.ht_nx: lea     FS2_SHIP_SIZE(a2),a2
        dbf     d6,.ht_lp
        bra.s   .proj_bolt

.chk_hit_pl:
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        bpl.s   .pxp
        neg.w   d0
.pxp:   cmp.w   #110,d0
        bgt.s   .proj_bolt
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        bpl.s   .pzp
        neg.w   d2
.pzp:   cmp.w   #110,d2
        bgt.s   .proj_bolt
        clr.w   18(a1)
        subq.w  #8,player_shield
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
        add.w   #160,d3
        ext.l   d4
        asl.l   #8,d4
        divs.w  d5,d4
        add.w   #116,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx2
        move.w  d4,fs2_by2

        ; Rzutuj glowe (fs2_cam_x1, fs2_cam_y1, fs2_cam_z1) -> fs2_bx1, fs2_by1
        move.w  fs2_cam_x1,d3
        ext.l   d3
        asl.l   #8,d3
        divs.w  fs2_cam_z1,d3
        add.w   #160,d3
        move.w  fs2_cam_y1,d4
        ext.l   d4
        asl.l   #8,d4
        divs.w  fs2_cam_z1,d4
        add.w   #116,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx1
        move.w  d4,fs2_by1

                ; Rysuj ciagla, lita wiazke plazmowa (algorytm Bresenhama - zero przerw i kropek!)
        lea     chunky_buf,a0
        move.b  #159,d2                 ; Cyjanowy laser Subach HL-7
        tst.b   20(a1)
        beq.s   .sc_ok
        move.b  #190,d2                 ; Czerwony laser Shivan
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
        move.w  #320,d6                 ; sy = +320 bajtow
        sub.w   d1,d4                   ; d4 = y1 - y0
        bge.s   .dy_ok
        neg.w   d4
        move.w  #-320,d6                ; sy = -320 bajtow
.dy_ok: neg.w   d4                      ; d4 = -abs(dy)

        ; Oblicz startowy offset w chunky_buf: a2 = a0 + y0*320 + x0
        mulu.w  #320,d1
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

.br_lp: move.b  d2,(a2)
        move.b  d2,1(a2)
        move.b  #255,320(a2)            ; jasny rdzen wiazki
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
.cx1:   cmp.w   #303,d3
        ble.s   .cx2
        move.w  #303,d3
.cx2:   cmp.w   #12,d4
        bge.s   .cy1
        move.w  #12,d4
.cy1:   cmp.w   #188,d4
        ble.s   .cy2
        move.w  #188,d4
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
        cmp.w   #290,d3
        bgt.w   .tb_dn
        cmp.w   #26,d4
        blt.w   .tb_dn
        cmp.w   #178,d4
        bgt.w   .tb_dn
        lea     chunky_buf,a0
        sub.w   #14,d3
        sub.w   #11,d4
        mulu.w  #320,d4
        add.w   d3,d4
        move.b  #255,(a0,d4.l)
        move.b  #255,1(a0,d4.l)
        move.b  #255,2(a0,d4.l)
        move.b  #255,320(a0,d4.l)
        move.b  #255,640(a0,d4.l)
        move.b  #255,26(a0,d4.l)
        move.b  #255,27(a0,d4.l)
        move.b  #255,28(a0,d4.l)
        move.b  #255,348(a0,d4.l)
        move.b  #255,668(a0,d4.l)
        add.l   #22*320,d4
        move.b  #255,(a0,d4.l)
        move.b  #255,1(a0,d4.l)
        move.b  #255,2(a0,d4.l)
        move.b  #255,-320(a0,d4.l)
        move.b  #255,-640(a0,d4.l)
        move.b  #255,26(a0,d4.l)
        move.b  #255,27(a0,d4.l)
        move.b  #255,28(a0,d4.l)
        move.b  #255,-292(a0,d4.l)
        move.b  #255,-612(a0,d4.l)
.tb_dn: movem.l (sp)+,d0-d4/a0
        lea     fs2_proj_verts,a1
        move.w  (a1),d0
        move.w  2(a1),d1
        move.w  4(a1),d2

        cmp.w   #56,d2
        blt.w   .off_screen
        cmp.w   #56,d0
        blt.w   .off_screen
        cmp.w   #300,d0
        bgt.w   .off_screen
        cmp.w   #56,d1
        blt.w   .off_screen
        cmp.w   #185,d1
        bgt.w   .off_screen

        move.b  #1,target_locked
        move.w  d0,target_aim_x
        move.w  d1,target_aim_y

        lea     chunky_buf,a0
        move.b  #190,d3
        tst.b   29(a4)
        bne.s   .col_ok
        move.b  #158,d3
.col_ok:mulu.w  #320,d1
        add.w   d0,d1
        move.b  d3,-12*320-12(a0,d1.l)
        move.b  d3,-12*320+12(a0,d1.l)
        move.b  d3,12*320-12(a0,d1.l)
        move.b  d3,12*320+12(a0,d1.l)

        move.w  (a1),d0
        add.w   12(a4),d0
        move.w  2(a1),d1
        add.w   14(a4),d1
        cmp.w   #56,d0
        blt.w   .ld_end
        cmp.w   #300,d0
        bgt.w   .ld_end
        cmp.w   #56,d1
        blt.w   .ld_end
        cmp.w   #185,d1
        bgt.w   .ld_end
        mulu.w  #320,d1
        add.w   d0,d1
        move.b  #255,(a0,d1.l)
        move.b  #190,-2(a0,d1.l)
        move.b  #190,2(a0,d1.l)
        move.b  #190,-640(a0,d1.l)
        move.b  #190,640(a0,d1.l)
        bra.w   .ld_end

.off_screen:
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
        mulu.w  #320,d1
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
.rc_ok: mulu.w  #320,d2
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
fs2_tgt_type:   dc.b 0,0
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
        dc.w    0, 0, 0, 16, 0, 0, 150, 150
        dc.b    1, 0
        dc.w    0
        ; Statek 4: Shivan SD Lucifer (HP=0 na starcie -> wskakuje z nadprzestrzeni w Etapie 2!)
        dc.l    680<<16, -120<<16, 1850<<16
        dc.w    0, 0, 0, 192, 0, 0, 0, 220
        dc.b    3, 1
        dc.w    0
        dcb.b   3*FS2_SHIP_SIZE,0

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
        add.w   #160,d3
        ext.l   d4
        asl.l   #8,d4
        divs.w  d0,d4
        add.w   #116,d4

        cmp.w   #28,d3
        blt.w   .bm_pop
        cmp.w   #292,d3
        bgt.w   .bm_pop
        cmp.w   #56,d4
        blt.w   .bm_pop
        cmp.w   #178,d4
        bgt.w   .bm_pop

        lea     chunky_buf,a0
        mulu.w  #320,d4
        add.w   d3,d4
        move.w  #13,d5
        sub.w   fs2_boom_timer,d5       ; promien 1..12
        move.b  #255,(a0,d4.l)
        move.b  #190,-2(a0,d4.l)
        move.b  #190,2(a0,d4.l)
        move.b  #190,-640(a0,d4.l)
        move.b  #190,640(a0,d4.l)
        move.b  #255,-321(a0,d4.l)
        move.b  #255,-319(a0,d4.l)
        move.b  #255,319(a0,d4.l)
        move.b  #255,321(a0,d4.l)
.bm_pop:movem.l (sp)+,d0-d6/a0-a2
.bm_dn: rts

; ============================================================================
; REZYSER MISJI FABULARNEJ (ETAP 1: ZWIADOWCY -> ETAP 2: SKOK SD LUCIFER)
; ============================================================================
fs2_mission_director:
        movem.l d0-d2/a0,-(sp)
        lea     fs2_ships,a0

        ; Co 45 klatek wrogowie zadaja obrazenia krazownikowi GTC Fenris (slot 1), jesli jeszcze zyja!
        move.w  vbl_tick+2,d0
        and.w   #63,d0
        bne.s   .chk_fen_hp
        tst.w   24(a0)                  ; czy SF Mara #1 zyje?
        bgt.s   .hit_fen
        tst.w   2*FS2_SHIP_SIZE+24(a0)  ; czy SF Mara #2 zyje?
        bgt.s   .hit_fen
        tst.w   4*FS2_SHIP_SIZE+24(a0)  ; czy SD Lucifer zyje?
        ble.s   .chk_fen_hp
.hit_fen:
        subq.w  #8,1*FS2_SHIP_SIZE+24(a0) ; krazownik traci kadlub pod ostrzalem!

.chk_fen_hp:
        ; Jesli krazownik GTC Fenris (slot 1) zostal zniszczony -> porazka misji!
        tst.w   1*FS2_SHIP_SIZE+24(a0)
        bgt.s   .st_eval
        clr.w   player_shield           ; wyzwala ekran porazki misji!
        bra.w   .md_dn

.st_eval:
        move.w  fs2_stage,d0
        bne.w   .chk_st1

        ; ETAP 0: Sprawdz czy obaj zwiadowcy SF Mara (slot 0 i slot 2) zostali zniszczeni
        lea     fs2_ships,a0
        tst.w   24(a0)                  ; slot 0 HP
        bgt.w   .md_dn
        tst.w   2*FS2_SHIP_SIZE+24(a0)  ; slot 2 HP
        bgt.w   .md_dn

        ; Obaj zwiadowcy zniszczeni! Aktywuj Etap 1: Skok niszczyciela SD LUCIFER (slot 4)
        move.w  #1,fs2_stage
        move.w  #220,d1
        move.b  af_sys_idx,d0
        cmp.b   #1,d0
        bne.s   .bs_hp2
        move.w  #320,d1
        bra.s   .bs_set
.bs_hp2:cmp.b   #2,d0
        bne.s   .bs_set
        move.w  #450,d1
.bs_set:move.w  d1,4*FS2_SHIP_SIZE+24(a0)
        move.w  d1,4*FS2_SHIP_SIZE+26(a0)
        move.l  cam_x,d1
        add.l   #420<<16,d1
        move.l  d1,4*FS2_SHIP_SIZE(a0)
        move.l  cam_z,d1
        add.l   #1250<<16,d1
        move.l  d1,4*FS2_SHIP_SIZE+8(a0)
        move.w  #5,fs2_msg_id
        move.w  #220,fs2_msg_timer
        move.w  #18,fs2_boom_timer
        move.l  4*FS2_SHIP_SIZE(a0),fs2_boom_x
        move.l  4*FS2_SHIP_SIZE+4(a0),fs2_boom_y
        move.l  4*FS2_SHIP_SIZE+8(a0),fs2_boom_z
        jsr     fs2_play_boom_sfx
        bsr.w   fs2_target_nearest_enemy
        bra.s   .md_dn

.chk_st1:
        cmp.w   #1,d0
        bne.s   .md_dn
        ; ETAP 1: Sprawdz czy okret flagowy SD LUCIFER (slot 4) zostal zniszczony
        lea     fs2_ships,a0
        tst.w   4*FS2_SHIP_SIZE+24(a0)
        bgt.w   .md_dn
        move.w  #2,fs2_stage            ; Etap 2 -> wyzwala ekran zwyciestwa misji!
.md_dn: movem.l (sp)+,d0-d2/a0
        rts


; ============================================================================
; TERMINAL PORTU ORBITALNEGO CORIOLIS ([D]) — SERWIS & ULEPSZENIA
; ============================================================================
af_dock_station_terminal:
        movem.l d0-d7/a0-a3,-(sp)
        jsr     fs2_play_laser_sfx
        move.w  fs2_kills,d0
        sub.w   af_paid_kills,d0
        ble.s   .dk_lp
        move.w  fs2_kills,af_paid_kills
        move.w  #200,d1
        cmp.b   #1,player_role
        bne.s   .dk_bn
        move.w  #400,d1
.dk_bn: mulu.w  d1,d0
        add.l   d0,af_credits
        moveq   #0,d1
        move.b  af_sys_idx,d1
        and.w   #5,d1
        lea     af_sector_ctrl,a0
        add.b   #10,(a0,d1.w)
.dk_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.dk_cl: move.l  d1,(a0)+
        dbf     d0,.dk_cl

        addq.w  #1,cam_yaw
        jsr     fs2_render_space_skybox
        jsr     clear_zbuffer_v2
        move.w  cam_yaw,d0
        move.w  #24,d1
        moveq   #0,d2
        lea     rot_m00,a1
        jsr     build_rot_matrix_3d
        lea     af_coriolis_verts,a0
        move.w  #af_coriolis_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #180,d4
        move.w  #-40,d5
        move.w  #920,d6
        jsr     transform_and_project_verts
        lea     af_coriolis_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Ramka Terminala Coriolis (X=20..300, Y=36..210)
        lea     chunky_buf+36*320+20,a0
        move.w  #279,d0
.dk_bh: move.b  #190,(a0,d0.w)
        move.b  #190,174*320(a0,d0.w)
        move.b  #186,24*320(a0,d0.w)
        dbf     d0,.dk_bh
        move.w  #174,d1
.dk_bv: move.b  #190,(a0)
        move.b  #190,279(a0)
        adda.w  #320,a0
        dbf     d1,.dk_bv

        lea     af_dk_hdr,a2
        lea     chunky_buf+46*320+52,a3
        jsr     fs2_draw_mini_text

        lea     af_dk_opt1,a2
        lea     chunky_buf+74*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_dk_opt2,a2
        lea     chunky_buf+96*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_dk_opt3,a2
        lea     chunky_buf+118*320+32,a3
        jsr     fs2_draw_mini_text
        bsr.w   af_fmt_econ
        lea     af_dk_eco,a2
        lea     chunky_buf+58*320+32,a3
        jsr     fs2_draw_mini_text
        lea     af_dk_o4b,a2
        tst.w   af_cargo_tons
        beq.s   .do4
        lea     af_dk_o4s,a2
.do4:   lea     chunky_buf+134*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_dk_stat,a2
        tst.b   af_wpn_level
        beq.s   .dk_st
        lea     af_dk_stat2,a2
.dk_st: lea     chunky_buf+148*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_dk_exit,a2
        lea     chunky_buf+184*320+44,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        ; [1] ($01) = Pelny serwis (tarcze + bron + rakiety)
        cmp.b   #$01,kbd_held_raw
        bne.s   .dk_k2
        move.b  #$ff,kbd_held_raw
        move.w  af_max_shield,player_shield
        move.w  #256,weapon_energy
        clr.w   fs2_msl_cd
        jsr     fs2_play_laser_sfx
        bra.w   .dk_lp

        ; [2] ($02) = Ulepszenie dzialek Pulse Mk-IV
.dk_k2: cmp.b   #$02,kbd_held_raw
        bne.s   .dk_k3
        move.b  #$ff,kbd_held_raw
        move.b  #1,af_wpn_level
        move.w  #256,weapon_energy
        jsr     fs2_play_laser_sfx
        bra.w   .dk_lp

        ; [3] ($03) = Wzmocnienie tarcz do 160
.dk_k3: cmp.b   #$03,kbd_held_raw
        bne.w   .dk_kex
        move.b  #$ff,kbd_held_raw
        move.w  #160,af_max_shield
        move.w  #160,player_shield
        jsr     fs2_play_laser_sfx
        bra.w   .dk_lp

.dk_k4: cmp.b   #$04,kbd_held_raw
        bne.w   .dk_kex
        move.b  #$ff,kbd_held_raw
        tst.w   af_cargo_tons
        bne.s   .dk_sl
        cmp.l   #200,af_credits
        blt.w   .dk_lp
        sub.l   #200,af_credits
        move.w  #2,af_cargo_tons
        jsr     fs2_play_laser_sfx
        bra.w   .dk_lp
.dk_sl: move.w  af_cargo_tons,d0
        clr.w   af_cargo_tons
        move.w  #250,d1
        cmp.b   #2,player_role
        bne.s   .dk_s2
        move.w  #350,d1
.dk_s2: mulu.w  d1,d0
        add.l   d0,af_credits
        jsr     fs2_play_laser_sfx
        bra.w   .dk_lp
.dk_kex:btst    #6,CIAAPRA
        beq.s   .dk_out
        cmp.b   #$40,kbd_held_raw
        beq.s   .dk_out
        cmp.b   #$44,kbd_held_raw
        beq.s   .dk_out
        cmp.b   #$45,kbd_held_raw
        bne.w   .dk_lp

.dk_out:jsr     af_save_progress_disk
        move.b  #$ff,kbd_held_raw
.dk_rel:btst    #6,CIAAPRA
        beq.s   .dk_rel
        movem.l (sp)+,d0-d7/a0-a3
        rts

        section fastram_data,data
        even
af_max_shield:  dc.w 100
af_credits:     dc.l 800
af_cargo_tons:  dc.w 2
af_paid_kills:  dc.w 0
af_scan_tick:   dc.w 0
af_sector_ctrl: dc.b 35,20,5,15,25,30
af_dk_eco:      dc.b "CR 0800  CARGO 02T  SEC 035 PCT",0
        even
        section code,code
af_fmt_econ:
        movem.l d0-d2/a0-a1,-(sp)
        lea     af_dk_eco+3,a0
        move.l  af_credits,d0
        divu.w  #1000,d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        clr.w   d0
        swap    d0
        divu.w  #100,d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        clr.w   d0
        swap    d0
        divu.w  #10,d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        swap    d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        lea     af_dk_eco+15,a0
        move.w  af_cargo_tons,d0
        divu.w  #10,d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        swap    d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        lea     af_dk_eco+24,a0
        moveq   #0,d1
        move.b  af_sys_idx,d1
        and.w   #5,d1
        lea     af_sector_ctrl,a1
        moveq   #0,d0
        move.b  (a1,d1.w),d0
        divu.w  #100,d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        clr.w   d0
        swap    d0
        divu.w  #10,d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        swap    d0
        add.b   #'0',d0
        move.b  d0,(a0)+
        movem.l (sp)+,d0-d2/a0-a1
        rts
        section fastram_data,data
af_wpn_level:   dc.b 0,0
        IFD LANG_PL
af_dk_hdr:      dc.b "STACJA ORBITALNA CORIOLIS  PORT",0
af_dk_opt1:     dc.b "1  SERWIS TARCZE BRON RAKIETY 100",0
af_dk_opt2:     dc.b "2  STOCZNIA DZIALKA PULSE MK4",0
af_dk_opt3:     dc.b "3  GENERATOR TARCZ WZMOCNIONY 160",0
af_dk_stat:     dc.b "STAN  UZBROJENIE STANDARD MK2",0
af_dk_stat2:    dc.b "STAN  DZIALKA PULSE MK4 AKTYWNE",0
af_dk_o4b:      dc.b "4  GIELDA KUP LADUNEK 200 CR",0
af_dk_o4s:      dc.b "4  GIELDA SPRZEDAJ LADUNEK",0
af_dk_exit:     dc.b "OGIEN LUB SPACJA  ODLOT ZE STACJI",0
        ELSE
af_dk_hdr:      dc.b "CORIOLIS ORBITAL STATION  DOCK",0
af_dk_opt1:     dc.b "1  FULL SERVICE SHIELDS AND AMMO",0
af_dk_opt2:     dc.b "2  SHIPYARD UPGRADE PULSE MK4",0
af_dk_opt3:     dc.b "3  SHIELD BOOSTER CAPACITY 160",0
af_dk_stat:     dc.b "STATUS  STANDARD PULSE MK2 GUNS",0
af_dk_stat2:    dc.b "STATUS  HEAVY PULSE MK4 ONLINE",0
af_dk_o4b:      dc.b "4  MARKET BUY CARGO 200 CR",0
af_dk_o4s:      dc.b "4  MARKET SELL CARGO PROFIT",0
af_dk_exit:     dc.b "FIRE OR SPACE  LAUNCH FROM DOCK",0
        ENDC
        section code,code
        even


; ============================================================================
; KOMPUTER SKOKOW BRAMY NADPRZESTRZENNEJ ([G]) — 6 UKLADOW GWIEZDNYCH
; ============================================================================
af_jumpgate_computer:
        movem.l d0-d7/a0-a3,-(sp)
        jsr     fs2_play_laser_sfx
.jg_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.jg_cl: move.l  d1,(a0)+
        dbf     d0,.jg_cl

        addq.w  #1,cam_yaw
        jsr     fs2_render_space_skybox

        ; Ramka Komputera Skokow (X=20..300, Y=28..224)
        lea     chunky_buf+28*320+20,a0
        move.w  #279,d0
.jg_bh: move.b  #158,(a0,d0.w)
        move.b  #158,196*320(a0,d0.w)
        move.b  #148,22*320(a0,d0.w)
        dbf     d0,.jg_bh
        move.w  #196,d1
.jg_bv: move.b  #158,(a0)
        move.b  #158,279(a0)
        adda.w  #320,a0
        dbf     d1,.jg_bv

        lea     af_jg_hdr,a2
        lea     chunky_buf+36*320+46,a3
        jsr     fs2_draw_mini_text

        lea     af_jg_s1,a2
        lea     chunky_buf+60*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_jg_s2,a2
        lea     chunky_buf+78*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_jg_s3,a2
        lea     chunky_buf+96*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_jg_s4,a2
        lea     chunky_buf+114*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_jg_s5,a2
        lea     chunky_buf+132*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_jg_s6,a2
        lea     chunky_buf+150*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_jg_exit,a2
        lea     chunky_buf+198*320+52,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        moveq   #0,d0
        move.b  kbd_held_raw,d0
        cmp.b   #$01,d0
        blo.w   .jg_chk_ex
        cmp.b   #$06,d0
        bhi.w   .jg_chk_ex

        ; Wybrano uklad 1..6 ($01..$06)!
        subq.b  #1,d0
        move.b  d0,af_sys_idx
        move.b  #$ff,kbd_held_raw
        bsr.w   af_play_hyperspace_tunnel

        ; Odswiez eskadre korsarzy oraz ustaw Brame i Stacje na nowej orbicie przed graczem!
        lea     fs2_ships,a0
        move.w  #120,24(a0)
        move.w  #120,2*32+24(a0)
        move.l  cam_x,d1
        sub.l   #420<<16,d1
        move.l  d1,5*32(a0)
        move.l  cam_z,d1
        add.l   #1100<<16,d1
        move.l  d1,5*32+8(a0)
        move.l  cam_x,d1
        add.l   #460<<16,d1
        move.l  d1,6*32(a0)
        move.l  cam_z,d1
        add.l   #1250<<16,d1
        move.l  d1,6*32+8(a0)
        clr.w   fs2_stage
        bsr.w   af_setup_sector_encounter
        move.w  #1,fs2_msg_id
        move.w  #200,fs2_msg_timer
        bra.w   .jg_done

.jg_chk_ex:
        btst    #6,CIAAPRA
        beq.s   .jg_out
        cmp.b   #$40,kbd_held_raw
        beq.s   .jg_out
        cmp.b   #$44,kbd_held_raw
        beq.s   .jg_out
        cmp.b   #$45,kbd_held_raw
        bne.w   .jg_lp

.jg_out:move.b  #$ff,kbd_held_raw
.jg_rel:btst    #6,CIAAPRA
        beq.s   .jg_rel
.jg_done:
        movem.l (sp)+,d0-d7/a0-a3
        rts

        section fastram_data,data
        even
        IFD LANG_PL
af_jg_hdr:      dc.b "BRAMA SKOKOWA  WYBIERZ CEL SKOKU",0
af_jg_s1:       dc.b "1  SOLIS PRIME  ORBITA TCS AETHER",0
af_jg_s2:       dc.b "2  KHARAK IV  WEZEL GORNICZY",0
af_jg_s3:       dc.b "3  VESPERS BELT  PAS ASTEROID",0
af_jg_s4:       dc.b "4  GLACIES 9  LODOWY KSIEZYC",0
af_jg_s5:       dc.b "5  AETHER OCEAN  KOLONIA WODNA",0
af_jg_s6:       dc.b "6  TARTARUS  TWIERDZA KAELENA VANE",0
af_jg_exit:     dc.b "OGIEN LUB ESC  ANULUJ SKOK",0
        ELSE
af_jg_hdr:      dc.b "JUMP GATE COMPUTER  SELECT SECTOR",0
af_jg_s1:       dc.b "1  SOLIS PRIME  TCS AETHER ORBIT",0
af_jg_s2:       dc.b "2  KHARAK IV  MINING OUTPOST",0
af_jg_s3:       dc.b "3  VESPERS BELT  ASTEROID FIELD",0
af_jg_s4:       dc.b "4  GLACIES 9  FROZEN MOON",0
af_jg_s5:       dc.b "5  AETHER OCEAN  WATER COLONY",0
af_jg_s6:       dc.b "6  TARTARUS  KAELEN VANE FORTRESS",0
af_jg_exit:     dc.b "FIRE OR ESC  ABORT JUMP",0
        ENDC
        section code,code
        even


; ============================================================================
; Kinowy 45-klatkowy tunel skoku nadprzestrzennego (Brama Skokowa [G])
; ============================================================================
af_play_hyperspace_tunnel:
        ; Najpierw odtworz pelny filmik wektorowy skoku Eon (AFSC)!
        jsr     af_play_vector_jump
        movem.l d0-d7/a0-a3,-(sp)
        jsr     fs2_play_laser_sfx
        moveq   #44,d7
.ht_lp: movem.l d7,-(sp)
        jsr     wait_vbl
        jsr     pt_music
        movem.l (sp)+,d7

        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.ht_cl: move.l  d1,(a0)+
        dbf     d0,.ht_cl

        ; Rysuj koncentryczne pierscienie skoku i pedzace smugi gwiazd
        move.w  #45,d5
        sub.w   d7,d5                   ; klatka 1..45
        moveq   #15,d6
.ht_st: move.w  d6,d0
        mulu.w  #23,d0
        add.w   d5,d0
        and.w   #63,d0
        addq.w  #4,d0                   ; promien 4..67
        move.w  #160,d1
        move.w  #128,d2
        btst    #0,d6
        beq.s   .ht_rx
        add.w   d0,d1
        bra.s   .ht_ry
.ht_rx: sub.w   d0,d1
.ht_ry: btst    #1,d6
        beq.s   .ht_ry2
        add.w   d0,d2
        bra.s   .ht_px
.ht_ry2:sub.w   d0,d2
.ht_px: cmp.w   #2,d1
        blt.s   .ht_nx
        cmp.w   #316,d1
        bge.s   .ht_nx
        cmp.w   #2,d2
        blt.s   .ht_nx
        cmp.w   #252,d2
        bge.s   .ht_nx
        mulu.w  #320,d2
        add.w   d1,d2
        lea     chunky_buf,a0
        move.b  #159,(a0,d2.l)
        move.b  #255,1(a0,d2.l)
        move.b  #159,320(a0,d2.l)
.ht_nx: dbf     d6,.ht_st

        ; Zblizajaca sie 3D Brama Skokowa z wirujacym pierscieniem plazmowym (Z: 1350 -> 270)!
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.ht_zb: move.l  d1,(a0)+
        dbf     d0,.ht_zb

        lea     sin_tab_1024,a0
        move.w  d5,d0
        lsl.w   #4,d0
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

        move.w  d5,d6
        muls.w  #24,d6
        neg.w   d6
        add.w   #1350,d6                ; Z: 1350 -> 270 (przelot przez portal!)
        movem.l d7,-(sp)
        lea     af_jumpgate_verts,a0
        move.w  #af_jumpgate_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        clr.w   d5
        jsr     transform_and_project_verts
        movem.l (sp)+,d7

        lea     af_jumpgate_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        lea     af_ht_txt,a2
        lea     chunky_buf+206*320+74,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        dbf     d7,.ht_lp
        movem.l (sp)+,d0-d7/a0-a3
        rts

        section fastram_data,data
        even
        IFD LANG_PL
af_ht_txt:      dc.b "SKOK NADPRZESTRZENNY AKTYWNY",0
        ELSE
af_ht_txt:      dc.b "HYPERSPACE JUMP ENGAGED",0
        ENDC
        section code,code
        even

; ============================================================================
; 6 unikalnych scenariuszy bojowo-taktycznych dla 6 ukladow (af_sys_idx 0..5)
; ============================================================================
af_setup_sector_encounter:
        movem.l d0-d4/a0-a1,-(sp)
        lea     fs2_ships,a0
        ; Wyzeruj sloty 0..4 (zostaw 5=Coriolis, 6=JumpGate)
        moveq   #4,d0
.se_cl: clr.w   24(a0)
        clr.w   26(a0)
        adda.w  #32,a0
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

        ; W ukladzie 5 (AETHER-OCEAN) automatycznie aktywuj zblizenie planety Voxel Space
        clr.b   af_planet_vis
        cmp.b   #5,af_sys_idx
        bne.s   .se_dn
        move.b  #1,af_planet_vis
.se_dn: movem.l (sp)+,d0-d4/a0-a1
        rts

af_enc_tab:     dc.l af_e0,af_e1,af_e2,af_e3,af_e4,af_e5
; Format wpisu: dx, dy, dz, hp, (type<<8)|team (team 0=wrog, 1=sojusznik)
af_e0:  dc.w -180,40,950,80,$0000, 190,-30,1050,80,$0000, 0,120,1150,80,$0000, -320,-40,1250,140,$0201, 0,0,0,0,0
af_e1:  dc.w -220,50,1000,140,$0100, 220,-40,1050,140,$0100, 0,20,1350,280,$0300, 0,0,0,0,0, 0,0,0,0,0
af_e2:  dc.w 0,30,1400,450,$0300, -260,70,1100,160,$0100, 260,70,1100,160,$0100, 0,-90,1150,160,$0100, 0,0,0,0,0
af_e3:  dc.w -340,80,980,110,$0000, 340,-70,1020,110,$0000, -160,-90,1180,110,$0100, 160,90,1220,110,$0100, 0,0,0,0,0
af_e4:  dc.w 0,-20,1150,220,$0201, -240,60,1050,130,$0100, 240,60,1080,130,$0100, 0,110,1250,130,$0100, 0,0,0,0,0
af_e5:  dc.w -200,50,1050,120,$0100, 200,-40,1120,120,$0100, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0
