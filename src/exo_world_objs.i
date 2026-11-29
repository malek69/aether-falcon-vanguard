        section code,code
exo_update_and_draw_world:
        movem.l d0-d7/a0-a5,-(sp)
        jsr     vec3d_clear_zbuf_fast
        clr.w   cam_ox
        clr.w   cam_oy
        move.w  #-150,cam_oz
        clr.w   cam_sin
        move.w  #256,cam_cos
        clr.b   cam_3d_active
        clr.b   dock_in_zone
        clr.b   target_locked
        move.w  #160,target_aim_x
        move.w  #124,target_aim_y
        tst.b   exo_drone_hit_cd
        beq.s   .no_hcd
        subq.b  #1,exo_drone_hit_cd
.no_hcd:tst.b   exo_drone_fire_cd
        beq.s   .no_fcd
        subq.b  #1,exo_drone_fire_cd
.no_fcd:tst.b   in_space_mode
        beq.s   .do_pln_b
        jsr     space_draw_orbital_objects
        bsr.w   exo_update_drones
        bsr.w   exo_draw_hud_and_radar
        movem.l (sp)+,d0-d7/a0-a5
        rts
.do_pln_b:
        lea     exo_bases(pc),a4
        moveq   #7,d7
.b_lp:  move.w  (a4),d0
        moveq   #0,d1
        move.b  cam_x+2(pc),d1
        sub.w   d1,d0
        ext.w   d0
        move.w  2(a4),d1
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        sub.w   d2,d1
        ext.w   d1
        ; Regeneracja tarcz nad dowolna baza przy niskim ciagu (<=1) oraz dokowanie Inzyniera
        move.w  d0,d2
        bpl.s   .dx_p
        neg.w   d2
.dx_p:  cmp.w   #13,d2
        bgt.w   .nd_chk
        move.w  d1,d3
        bpl.s   .dy_p
        neg.w   d3
.dy_p:  cmp.w   #13,d3
        bgt.w   .nd_chk
        cmp.b   #1,ship_throttle
        bgt.w   .nd_chk
        cmp.w   #100,player_shield
        bge.s   .sh_mx
        addq.w  #2,player_shield
        cmp.w   #100,player_shield
        ble.s   .sh_mx
        move.w  #100,player_shield
.sh_mx: cmp.b   #3,player_role
        bne.s   .dk_srv
        btst    #0,4(a4)
        bne.s   .dk_srv
        move.b  #1,dock_in_zone
        addq.w  #1,dock_progress
        cmp.w   #48,dock_progress
        blt.w   .nd_chk
        clr.w   dock_progress
        or.b    #3,4(a4)
        addq.w  #1,role_contracts_done
        add.w   #25,terraform_pct
        add.l   #180,colony_credits
        cmp.w   #100,terraform_pct
        ble.s   .dk_ok
        move.w  #100,terraform_pct
.dk_ok: movem.l d0-d4/a0/a4,-(sp)
        bsr.w   exo_build_base_tower
        jsr     exo_play_sfx_dock
        jsr     thea1200_trigger_shake
        jsr     thea1200_trigger_hit
        jsr     exo_advance_role_story
        jsr     exo_save_game
        movem.l (sp)+,d0-d4/a0/a4
        bra.s   .nd_chk
.dk_srv:btst    #1,4(a4)
        bne.s   .nd_chk
        move.b  #1,dock_in_zone
        addq.w  #1,dock_progress
        cmp.w   #48,dock_progress
        blt.s   .nd_chk
        clr.w   dock_progress
        bset    #1,4(a4)
        move.w  #100,player_shield
        add.l   #75,colony_credits
        movem.l d0-d4/a0/a4,-(sp)
        jsr     exo_play_sfx_dock
        jsr     exo_advance_role_story
        jsr     exo_save_game
        movem.l (sp)+,d0-d4/a0/a4
.nd_chk:lea     sin_tab,a0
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
        cmp.w   #26,d5
        blt.w   .b_nx
        cmp.w   #120,d5
        bgt.w   .b_nx
        muls.w  d3,d1
        muls.w  d4,d0
        sub.l   d0,d1
        asr.l   #8,d1
        cmp.w   #-120,d1
        blt.w   .b_nx
        cmp.w   #120,d1
        bgt.w   .b_nx
        asl.l   #7,d1
        divs.w  d5,d1
        add.w   #160,d1
        cmp.w   #16,d1
        blt.w   .b_nx
        cmp.w   #304,d1
        bgt.w   .b_nx
        cmp.b   #3,player_role
        bne.w   .no_act
        btst    #0,4(a4)
        bne.w   .no_act
        move.b  #190,d6
        bsr.w   exo_draw_target_box
        cmp.w   #62,d5
        bgt.w   .no_act
        cmp.w   #95,d1
        blt.w   .no_act
        cmp.w   #225,d1
        bgt.w   .no_act
        move.b  #1,target_locked
        move.w  d1,target_aim_x
        move.w  #148,target_aim_y
        tst.b   fire_held
        beq.w   .no_act
        or.b    #3,4(a4)
        addq.w  #1,role_contracts_done
        add.w   #25,terraform_pct
        add.l   #180,colony_credits
        cmp.w   #100,terraform_pct
        ble.s   .tf_b1
        move.w  #100,terraform_pct
.tf_b1: move.b  #190,d6
.r_ok:  bsr.w   exo_build_base_tower
        move.w  d1,d0
        moveq   #124,d1
        jsr     vec3d_spawn_particles
        jsr     exo_play_sfx_dock
        jsr     exo_advance_role_story
        jsr     exo_save_game
.no_act:
.b_nx:  addq.l  #6,a4
        dbf     d7,.b_lp
        tst.b   dock_in_zone
        bne.s   .dk_kp
        clr.w   dock_progress
.dk_kp: bsr.w   exo_update_crystals
        bsr.w   exo_update_anomalies
        bsr.w   exo_update_drones
        bsr.w   exo_draw_hud_and_radar
        movem.l (sp)+,d0-d7/a0-a5
        rts
exo_build_base_tower:
        lea     exo_voxel_data,a0
        moveq   #-2,d4
.tw_y:  moveq   #-2,d3
.tw_x:  move.w  2(a4),d2
        add.w   d4,d2
        and.w   #255,d2
        lsl.w   #8,d2
        move.w  (a4),d0
        add.w   d3,d0
        and.w   #255,d0
        or.w    d0,d2
        and.l   #$ffff,d2
        move.b  #38,(a0,d2.l)
        move.b  #190,65536(a0,d2.l)
        addq.w  #1,d3
        cmp.w   #2,d3
        ble.s   .tw_x
        addq.w  #1,d4
        cmp.w   #2,d4
        ble.s   .tw_y
        rts
exo_update_crystals:
        lea     exo_crystals(pc),a4
        moveq   #7,d7
.cr_lp: tst.b   4(a4)
        bne.w   .cr_nx
        move.w  (a4),d0
        moveq   #0,d1
        move.b  cam_x+2(pc),d1
        sub.w   d1,d0
        ext.w   d0
        move.w  2(a4),d1
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        sub.w   d2,d1
        ext.w   d1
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
        cmp.w   #14,d5
        blt.w   .cr_nx
        cmp.w   #90,d5
        bgt.w   .cr_nx
        muls.w  d3,d1
        muls.w  d4,d0
        sub.l   d0,d1
        asr.l   #8,d1
        cmp.w   #-110,d1
        blt.w   .cr_nx
        cmp.w   #110,d1
        bgt.w   .cr_nx
        asl.l   #7,d1
        divs.w  d5,d1
        add.w   #160,d1
        cmp.w   #20,d1
        blt.w   .cr_nx
        cmp.w   #300,d1
        bgt.w   .cr_nx
        ; Pionier (role=1) namierza i skanuje 8 krysztalow Aetheru wiazka F / LMB!
        cmp.b   #1,player_role
        bne.w   .cr_nx
        move.b  #159,d6
        bsr.w   exo_draw_target_box
        cmp.w   #62,d5
        bgt.w   .cr_nx
        cmp.w   #95,d1
        blt.w   .cr_nx
        cmp.w   #225,d1
        bgt.w   .cr_nx
        move.b  #1,target_locked
        move.w  d1,target_aim_x
        move.w  #148,target_aim_y
        tst.b   fire_held
        beq.w   .cr_nx
        move.b  #1,4(a4)
        addq.w  #1,role_contracts_done
        add.w   #13,terraform_pct
        cmp.w   #100,terraform_pct
        ble.s   .tf_c1
        move.w  #100,terraform_pct
.tf_c1: add.l   #200,colony_credits
        move.w  d1,d0
        move.w  target_aim_y(pc),d1
        move.b  #159,d6
        jsr     vec3d_spawn_particles
        jsr     exo_play_sfx_ping
        jsr     exo_advance_role_story
        jsr     exo_save_game
.cr_nx: addq.l  #6,a4
        dbf     d7,.cr_lp
        rts

exo_update_drones:
.do_drn:lea     exo_drones(pc),a4
        moveq   #7,d7
.dl_lp: tst.b   4(a4)
        bne.w   .dl_nx
        addq.b  #1,5(a4)
        move.b  5(a4),d0
        and.b   #3,d0
        bne.s   .dr_mv
        addq.w  #1,(a4)
        and.w   #255,(a4)
        btst    #6,5(a4)
        beq.s   .dr_y1
        addq.w  #1,2(a4)
        bra.s   .dr_y2
.dr_y1: subq.w  #1,2(a4)
.dr_y2: and.w   #255,2(a4)
.dr_mv:
        move.w  (a4),d0
        moveq   #0,d1
        move.b  cam_x+2(pc),d1
        sub.w   d1,d0
        ext.w   d0
        move.w  2(a4),d1
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        sub.w   d2,d1
        ext.w   d1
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
        cmp.w   #10,d5
        blt.w   .dl_nx
        cmp.w   #110,d5
        bgt.w   .dl_nx
        muls.w  d3,d1
        muls.w  d4,d0
        sub.l   d0,d1
        asr.l   #8,d1
        cmp.w   #-120,d1
        blt.w   .dl_nx
        cmp.w   #120,d1
        bgt.w   .dl_nx
        asl.l   #7,d1
        divs.w  d5,d1
        add.w   #160,d1
        cmp.w   #20,d1
        blt.w   .dl_nx
        cmp.w   #300,d1
        bgt.w   .dl_nx
        nop
        move.b  #188,d6
        cmp.w   #78,d5
        bgt.s   .dr_bx
        cmp.w   #110,d1
        blt.s   .dr_bx
        cmp.w   #210,d1
        bgt.s   .dr_bx
        move.b  #1,target_locked
        move.w  d1,target_aim_x
        move.w  user_pitch(pc),d0
        add.w   d0,d0
        add.w   #104,d0
        cmp.w   #28,d0
        bge.s   .ay_1
        moveq   #28,d0
.ay_1:  cmp.w   #178,d0
        ble.s   .ay_2
        move.w  #178,d0
.ay_2:  move.w  d0,target_aim_y
        move.b  #188,d6
.dr_bx: bsr.w   exo_draw_target_box
        ; Rysuj 3-segmentowy pasek HP dokladnie nad dronem (target_aim_y - 14)
        lea     exo_drone_hp(pc),a0
        moveq   #0,d2
        move.b  (a0,d7.w),d2
        move.w  target_aim_y(pc),d0
        sub.w   #14,d0
        mulu.w  #320,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        add.w   d1,a0
        move.b  #128,-5(a0)
        move.b  #128,-4(a0)
        move.b  #128,-3(a0)
        move.b  #128,-2(a0)
        move.b  #128,-1(a0)
        move.b  #128,(a0)
        move.b  #128,1(a0)
        move.b  #128,2(a0)
        move.b  #128,3(a0)
        move.b  #128,4(a0)
        tst.b   d2
        ble.s   .dr_no_bx
        move.b  #188,-4(a0)
        move.b  #188,-3(a0)
        move.b  #188,316(a0)
        move.b  #188,317(a0)
        cmp.b   #2,d2
        blt.s   .dr_no_bx
        move.b  #190,-1(a0)
        move.b  #190,(a0)
        move.b  #190,319(a0)
        move.b  #190,320(a0)
        cmp.b   #3,d2
        blt.s   .dr_no_bx
        move.b  #156,2(a0)
        move.b  #156,3(a0)
        move.b  #156,322(a0)
        move.b  #156,323(a0)
.dr_no_bx:
        tst.b   fire_held
        beq.w   .dl_dr
        nop
        cmp.w   #96,d5
        bgt.w   .dl_dr
        cmp.w   #72,d1
        blt.w   .dl_dr
        cmp.w   #248,d1
        bgt.w   .dl_dr
        tst.b   exo_drone_hit_cd
        bne.w   .dl_dr
        move.b  #4,exo_drone_hit_cd
        lea     exo_drone_hp(pc),a0
        subq.b  #1,(a0,d7.w)
        bgt.s   .dr_hit
        move.b  #1,4(a4)
        addq.w  #1,role_contracts_done
        addq.b  #1,contract_kills
        move.b  cargo_used(pc),d0
        cmp.b   cargo_cap(pc),d0
        bge.s   .tf_d1
        addq.b  #1,cargo_used
.tf_d1: add.l   #250,colony_credits
        movem.l d0-d1/d6,-(sp)
        move.w  d1,d0
        move.w  target_aim_y(pc),d1
        move.b  #188,d6
        jsr     vec3d_spawn_particles
        moveq   #118,d1
        move.b  #190,d6
        jsr     vec3d_spawn_particles
        jsr     exo_play_sfx_dock
        jsr     exo_advance_role_story
        jsr     exo_save_game
        movem.l (sp)+,d0-d1/d6
        bra.w   .dl_nx
.dr_hit:
        movem.l d0-d1/d6,-(sp)
        move.w  d1,d0
        move.w  target_aim_y(pc),d1
        move.b  #255,d6
        jsr     vec3d_spawn_particles
        jsr     exo_play_sfx_ping
        jsr     thea1200_trigger_hit
        movem.l (sp)+,d0-d1/d6
.dl_dr: move.w  #140,d4
        divs.w  d5,d4
        cmp.w   #3,d4
        bge.s   .ds_ok
        moveq   #3,d4
.ds_ok: cmp.w   #14,d4
        ble.s   .ds_m
        moveq   #14,d4
.ds_m:  cmp.w   #48,d5
        ble.s   .ds_vis
        lea     vx_ybuf,a1
        move.w  d1,d2
        add.w   d2,d2
        move.w  (a1,d2.w),d0
        cmp.w   #110,d0
        blt.w   .dl_nx
.ds_vis:movem.w d1/d5,-(sp)
        cmp.w   #48,d5
        bge.s   .ds_d5ok
        moveq   #48,d5
.ds_d5ok:
        move.w  d1,d4
        sub.w   #160,d4
        move.w  d5,d6
        asl.w   #2,d6
        muls.w  d6,d4
        asr.l   #8,d4
        move.w  user_pitch(pc),d5
        add.w   d5,d5
        subq.w  #4,d5
        muls.w  d6,d5
        asr.l   #7,d5
        move.w  d6,d0
        sub.w   #150,d6
        lsl.w   #2,d0
        move.w  d0,d1
        moveq   #18,d2
        lea     exo_drone_mesh_v(pc),a0
        lea     exo_drone_mesh_n(pc),a2
        lea     exo_drone_mesh_t(pc),a3
        jsr     vec3d_draw_ground_shadow
        move.w  d7,-(sp)
        moveq   #7,d7
        jsr     vec3d_draw_mesh_3d
        move.w  (sp)+,d7
        movem.w (sp)+,d1/d5
        ; Drony patrolowe ostrzeliwuja gracza, gdy jest w zasiegu (d5 <= 68, X=80..240)
        cmp.w   #68,d5
        bgt.s   .dl_nx
        cmp.w   #80,d1
        blt.s   .dl_nx
        cmp.w   #240,d1
        bgt.s   .dl_nx
        tst.b   exo_drone_fire_cd
        bne.s   .dl_nx
        move.b  #45,exo_drone_fire_cd
        bsr.w   exo_drone_shoot_player
.dl_nx: addq.l  #6,a4
        dbf     d7,.dl_lp
.dr_end:
        rts
exo_crystals:
        dc.w 246, 46,0,  214, 54,0,   82, 48,0,  168, 92,0
        dc.w 204,178,0,  132,224,0,   52,202,0,   74,118,0
exo_drones:
        dc.w  60, 55,0, 180, 75,0, 150,190,0,  55,185,0
        dc.w 115, 42,0, 215,120,0,  90,145,0, 175,220,0
exo_draw_hud_and_radar:
        lea     chunky_buf,a0
        ; Gorny kompas 360 st. (Y=4, X=112..208) - N / W / S / E
        lea     chunky_buf+3*320+112,a1
        moveq   #95,d6
.cp_bg: move.b  #128,(a1,d6.w)
        move.b  #128,320(a1,d6.w)
        move.b  #128,640(a1,d6.w)
        dbf     d6,.cp_bg
        move.b  #255,chunky_buf+2*320+160
        move.b  #190,chunky_buf+6*320+160
        lea     .cp_dirs(pc),a2
        moveq   #3,d7
.cp_lp: move.w  (a2)+,d0
        sub.w   cam_yaw(pc),d0
        ext.w   d0
        cmp.w   #-128,d0
        bge.s   .cp_w1
        add.w   #256,d0
.cp_w1: cmp.w   #128,d0
        ble.s   .cp_w2
        sub.w   #256,d0
.cp_w2: cmp.w   #-44,d0
        blt.s   .cp_sk
        cmp.w   #44,d0
        bgt.s   .cp_sk
        add.w   #158,d0
        lea     chunky_buf+1*320,a3
        add.w   d0,a3
        move.b  (a2),d0
        bsr.w   exo_hud_chr
        bra.s   .cp_nx
.cp_sk: addq.l  #1,a2
        bra.s   .cp_n2
.cp_nx: addq.l  #1,a2
.cp_n2: dbf     d7,.cp_lp

        ; Gorny lewy pasek: Kredyty CR:XXXX oraz Sektor S:XXX/YYY
        lea     chunky_buf+10*320+12,a3
        lea     exo_lbl_cr(pc),a2
        bsr.w   exo_hud_str
        move.l  colony_credits(pc),d2
        cmp.l   #9999,d2
        ble.s   .cr_ok
        move.l  #9999,d2
.cr_ok: divu.w  #1000,d2
        move.b  d2,d0
        add.b   #"0",d0
        bsr.w   exo_hud_chr
        swap    d2
        and.l   #$ffff,d2
        divu.w  #100,d2
        move.b  d2,d0
        add.b   #"0",d0
        bsr.w   exo_hud_chr
        swap    d2
        and.l   #$ffff,d2
        divu.w  #10,d2
        move.b  d2,d0
        add.b   #"0",d0
        bsr.w   exo_hud_chr
        swap    d2
        move.b  d2,d0
        add.b   #"0",d0
        bsr.w   exo_hud_chr
        addq.l  #6,a3
        lea     .lbl_xy(pc),a2
        bsr.w   exo_hud_str
        moveq   #0,d2
        move.b  cam_x+2(pc),d2
        bsr.s   .hud_3d
        move.b  #"/",d0
        bsr.w   exo_hud_chr
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        bsr.s   .hud_3d
        rts
.hud_3d:divu.w  #100,d2
        move.b  d2,d0
        add.b   #"0",d0
        bsr.w   exo_hud_chr
        swap    d2
        and.l   #$ffff,d2
        divu.w  #10,d2
        move.b  d2,d0
        add.b   #"0",d0
        bsr.w   exo_hud_chr
        swap    d2
        move.b  d2,d0
        add.b   #"0",d0
        bra.w   exo_hud_chr
.lbl_xy:  dc.b "S:",0
.cp_dirs: dc.w 0
          dc.b "N"
          dc.w 64
          dc.b "W"
          dc.w 128
          dc.b "S"
          dc.w 192
          dc.b "E"
          even
exo_hud_str:
        moveq   #0,d0
        move.b  (a2)+,d0
        beq.s   .hs_end
        bsr.s   exo_hud_chr
        bra.s   exo_hud_str
.hs_end:rts
exo_hud_chr:
        and.l   #$000000ff,d0
        cmp.w   #10,d0
        bge.s   .hc_as
        subq.w  #1,d0
        lsl.w   #3,d0
        lea     exo_pl_glyphs,a4
        bra.s   .hc_ad
.hc_as: sub.w   #32,d0
        lsl.w   #3,d0
        lea     hud_ascii_5x7,a4
.hc_ad: add.l   d0,a4
        move.l  a3,a5
        moveq   #6,d3
.hc_y:  move.b  (a4)+,d4
        btst    #4,d4
        beq.s   .hc3
        move.b  #255,(a5)
.hc3:   btst    #3,d4
        beq.s   .hc2
        move.b  #255,1(a5)
.hc2:   btst    #2,d4
        beq.s   .hc1
        move.b  #255,2(a5)
.hc1:   btst    #1,d4
        beq.s   .hc0
        move.b  #255,3(a5)
.hc0:   btst    #0,d4
        beq.s   .hcnx
        move.b  #255,4(a5)
.hcnx:  adda.w  #320,a5
        dbf     d3,.hc_y
        addq.l  #6,a3
        rts

; Dziennik Pokladowy z mapa taktyczna sektora (M / J / F1 / Tab)
exo_draw_logbook_overlay:
        movem.l d0-d7/a0-a5,-(sp)
.lb_chk:tst.b   logbook_open
        beq.w   .lb_end
        ; Panel Dziennika (X=36..284, Y=34..172)
        lea     chunky_buf+34*320+36,a0
        move.w  #137,d7
.lb_bg: move.w  #247,d6
.lb_bx: move.b  #128,(a0,d6.w)
        dbf     d6,.lb_bx
        adda.w  #320,a0
        dbf     d7,.lb_bg
        lea     chunky_buf+34*320+36,a0
        move.w  #247,d6
.lb_bd: move.b  #156,(a0,d6.w)
        move.b  #156,137*320(a0,d6.w)
        dbf     d6,.lb_bd
        ; Miniatura prawdziwej mapy terenu 64x64 z exo_voxel_data (X=48..111, Y=54..117)
        lea     chunky_buf+54*320+48,a0
        lea     exo_voxel_data+65536,a1
        moveq   #63,d7
.mp_y:  moveq   #63,d6
.mp_x:  move.w  d6,d0
        lsl.w   #2,d0
        move.b  (a1,d0.w),(a0,d6.w)
        dbf     d6,.mp_x
        adda.w  #1024,a1
        adda.w  #320,a0
        dbf     d7,.mp_y
        lea     chunky_buf,a0
        lea     exo_bases(pc),a2
        moveq   #7,d7
.mb_lp: move.w  (a2),d0
        and.w   #255,d0
        lsr.w   #2,d0
        move.w  2(a2),d1
        and.w   #255,d1
        lsr.w   #2,d1
        add.w   #54,d1
        mulu.w  #320,d1
        add.w   #48,d0
        add.w   d0,d1
        move.b  #158,d2
        tst.b   4(a2)
        beq.s   .mb_c
        move.b  #190,d2
.mb_c:  move.b  d2,(a0,d1.l)
        move.b  d2,1(a0,d1.l)
        addq.l  #6,a2
        dbf     d7,.mb_lp
        ; Pozycja gracza na mapie dziennika
        moveq   #0,d0
        move.b  cam_x+2(pc),d0
        lsr.w   #2,d0
        moveq   #0,d1
        move.b  cam_y+2(pc),d1
        lsr.w   #2,d1
        add.w   #54,d1
        mulu.w  #320,d1
        add.w   #48,d0
        add.w   d0,d1
        move.b  #255,(a0,d1.l)
        move.b  #255,320(a0,d1.l)
        ; Opisy tekstowe po prawej stronie dziennika
        lea     .lb_hdr(pc),a2
        lea     chunky_buf+42*320+48,a3
        bsr.w   exo_hud_str
        lea     .lb_obj1(pc),a2
        cmp.b   #2,player_role
        bne.s   .lo3
        lea     .lb_obj2(pc),a2
        bra.s   .lo_p
.lo3:   cmp.b   #3,player_role
        bne.s   .lo_p
        lea     .lb_obj3(pc),a2
.lo_p:  lea     chunky_buf+60*320+122,a3
        bsr.w   exo_hud_str
        lea     .lb_ctl(pc),a2
        lea     chunky_buf+82*320+122,a3
        bsr.w   exo_hud_str
        lea     .lb_ctl2(pc),a2
        lea     chunky_buf+94*320+122,a3
        bsr.w   exo_hud_str
        lea     .lb_cls(pc),a2
        lea     chunky_buf+154*320+48,a3
        bsr.w   exo_hud_str
.lb_end:movem.l (sp)+,d0-d7/a0-a5
        rts
        IFD LANG_PL
.lb_hdr:  dc.b "DZIENNIK SEKTORA AETHER-IV",0
.lb_obj1: dc.b "PIO: SKANUJ 8 KRYSZTA",4,6,"W",0
.lb_obj2: dc.b "GRD: ZNISZCZ 8 DRON",6,"W",0
.lb_obj3: dc.b "ENG: ODBUDUJ 8 BAZ KOLONII",0
.lb_ctl:  dc.b "E/Q:CI",1,"G  X:ZAWIS",0
.lb_ctl2: dc.b "F/LMB:WI",1,"ZKA  N:PORA DNIA",0
.lb_cls:  dc.b "[M/J/F1] ZAMKNIJ  [F5] ZAPIS",0
        ELSE
.lb_hdr:  dc.b "AETHER-IV SECTOR LOGBOOK",0
.lb_obj1: dc.b "PIO: SCAN 8 AETHER CRYSTALS",0
.lb_obj2: dc.b "GRD: CLEAR 8 PATROL DRONES",0
.lb_obj3: dc.b "ENG: REBUILD 8 COLONY BASES",0
.lb_ctl:  dc.b "E/Q:THRUST  X:HOVER",0
.lb_ctl2: dc.b "F/LMB:BEAM  N:DAYTIME",0
.lb_cls:  dc.b "[M/J/F1] CLOSE    [F5] SAVE",0
        ENDC
exo_pl_glyphs:
        dc.b $0E,$11,$11,$1F,$11,$11,$02,$00 ; 1: A ogonek
        dc.b $02,$0E,$11,$10,$10,$11,$0E,$00 ; 2: C kreska
        dc.b $1F,$10,$10,$1E,$10,$10,$1F,$02 ; 3: E ogonek
        dc.b $10,$10,$14,$18,$10,$10,$1F,$00 ; 4: L kreska
        dc.b $02,$11,$19,$15,$13,$11,$11,$00 ; 5: N kreska
        dc.b $02,$0E,$11,$11,$11,$11,$0E,$00 ; 6: O kreska
        dc.b $02,$0F,$10,$0E,$01,$01,$1E,$00 ; 7: S kreska
        dc.b $02,$1F,$01,$02,$04,$08,$1F,$00 ; 8: Z kreska
        dc.b $04,$1F,$01,$02,$04,$08,$1F,$00 ; 9: Z kropka
exo_lbl_pio: dc.b "PIO",0
exo_lbl_grd: dc.b "GRD",0
exo_lbl_eng: dc.b "ENG",0
exo_lbl_cr:   dc.b "CR:",0
        even

        even
terraform_pct:     dc.w 0
dock_progress:     dc.w 0
nearest_base_dist: dc.w 0
nearest_base_rx:   dc.w 0
nearest_base_ry:   dc.w 0
dock_in_zone:      dc.b 0
logbook_open:      dc.b 0
target_locked:     dc.b 0
exo_drone_hit_cd:  dc.b 0
exo_drone_fire_cd: dc.b 0
shield_flash:      dc.b 0
player_shield:     dc.w 100
target_aim_x:      dc.w 160
target_aim_y:      dc.w 124
exo_drone_hp:      dc.b 3,3,3,3,3,3,3,3
        even
exo_anomalies:
        ; x, y, (type<<8 | anim_timer): type 0=Wir Eteru (159), 1=Burza EMP (190), 2=Gejzer Plazmy (188)
        dc.w  88, 96,$0000, 198, 82,$0100, 164,168,$0200,  64,210,$0100
        even

; Dron strzela czerwona wiazka plazmy w gracza (d1 = X ekranowe drona)
exo_drone_shoot_player:
        movem.l d0-d5/a0,-(sp)
        move.w  d1,d4
        moveq   #11,d3
.ds_lp: move.w  #12,d0
        sub.w   d3,d0
        move.w  #172-122,d2
        muls.w  d0,d2
        divs.w  #12,d2
        add.w   #122,d2
        mulu.w  #320,d2
        lea     chunky_buf,a0
        add.l   d2,a0
        move.w  #160,d2
        sub.w   d4,d2
        muls.w  d0,d2
        divs.w  #12,d2
        add.w   d4,d2
        move.b  #188,-1(a0,d2.w)
        move.b  #255,(a0,d2.w)
        move.b  #188,1(a0,d2.w)
        dbf     d3,.ds_lp
        moveq   #12,d0
        tst.b   boost_held
        beq.s   .ds_dm
        moveq   #4,d0
.ds_dm: sub.w   d0,player_shield
        move.b  #6,shield_flash
        jsr     exo_play_sfx_beam
        tst.w   player_shield
        bgt.s   .ds_ok
        ; Awaryjny powrot do bazy przy rozbiciu tarczy
        move.w  #100,player_shield
        move.b  #12,shield_flash
        cmp.l   #50,colony_credits
        blt.s   .ds_zcr
        sub.l   #50,colony_credits
        bra.s   .ds_tp
.ds_zcr:clr.l   colony_credits
.ds_tp: move.l  #$00002800,cam_x
        move.l  #$00002800,cam_y
        jsr     exo_play_sfx_dock
.ds_ok: movem.l (sp)+,d0-d5/a0
        rts

; 4 Anomalie Eterowe na planecie (wirujace czasteczki; przelot z dopalaczem/skanerem daje +100 CR i +25 SHD)
exo_update_anomalies:
        movem.l d0-d7/a0/a4,-(sp)
        lea     exo_anomalies(pc),a4
        moveq   #3,d7
.an_lp: addq.b  #1,5(a4)
        ; Burza EMP (typ 1) dryfuje powoli po sektorze
        cmp.b   #1,4(a4)
        bne.s   .an_ndf
        move.b  5(a4),d0
        and.b   #7,d0
        bne.s   .an_ndf
        addq.w  #1,(a4)
        and.w   #255,(a4)
.an_ndf:move.w  (a4),d0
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
        bpl.s   .ax_p
        neg.w   d2
.ax_p:  cmp.w   #7,d2
        bgt.w   .an_3d
        move.w  d1,d3
        bpl.s   .ay_p
        neg.w   d3
.ay_p:  cmp.w   #7,d3
        bgt.w   .an_3d
        ; Interakcja z anomalia wg jej typu (0=Wir Eteru, 1=Burza EMP, 2=Gejzer Plazmy)
        move.b  4(a4),d4
        beq.s   .an_t0
        cmp.b   #1,d4
        beq.s   .an_t1
        ; Typ 2: Gejzer Plazmy - Inzynier stabilizuje wiazka (+200 CR, +5% TF), inni otrzymuja -18 SHD
        cmp.b   #3,player_role
        bne.s   .an_dm2
        tst.b   fire_held
        beq.s   .an_dm2
        add.l   #200,colony_credits
        add.w   #5,terraform_pct
        cmp.w   #100,terraform_pct
        ble.s   .an_rel
        move.w  #100,terraform_pct
        bra.s   .an_rel
.an_dm2:moveq   #18,d4
        bra.w   .an_dmg
.an_t1: ; Typ 1: Burza EMP - Straznik rozprasza dzialkiem (+150 CR, +15 SHD), inni traca ciag i -12 SHD
        cmp.b   #2,player_role
        bne.s   .an_dm1
        tst.b   fire_held
        beq.s   .an_dm1
        add.l   #150,colony_credits
        add.w   #15,player_shield
        bra.s   .an_shc
.an_dm1:clr.b   ship_throttle
        moveq   #12,d4
        bra.s   .an_dmg
.an_t0: ; Typ 0: Wir Eteru - dopalacz lub skaner Pioniera laduje tarcze (+120 CR, +30 SHD)
        tst.b   boost_held
        bne.s   .an_ok0
        cmp.b   #1,player_role
        bne.s   .an_dm0
        tst.b   fire_held
        beq.s   .an_dm0
.an_ok0:add.l   #120,colony_credits
        add.w   #30,player_shield
.an_shc:cmp.w   #100,player_shield
        ble.s   .an_rel
        move.w  #100,player_shield
.an_rel:add.w   #64,(a4)
        and.w   #255,(a4)
        add.w   #48,2(a4)
        and.w   #255,2(a4)
        jsr     exo_play_sfx_ping
        bra.w   .an_nx
.an_dm0:moveq   #8,d4
.an_dmg:tst.b   exo_drone_fire_cd
        bne.s   .an_3d
        move.b  #30,exo_drone_fire_cd
        sub.w   d4,player_shield
        move.b  #6,shield_flash
        jsr     exo_play_sfx_beam
        tst.w   player_shield
        bgt.s   .an_3d
        move.w  #100,player_shield
.an_3d: lea     sin_tab,a0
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
        blt.s   .an_nx
        cmp.w   #95,d5
        bgt.s   .an_nx
        muls.w  d3,d1
        muls.w  d4,d0
        sub.l   d0,d1
        asr.l   #8,d1
        cmp.w   #-110,d1
        blt.s   .an_nx
        cmp.w   #110,d1
        bgt.s   .an_nx
        asl.l   #7,d1
        divs.w  d5,d1
        add.w   #160,d1
        cmp.w   #20,d1
        blt.s   .an_nx
        cmp.w   #300,d1
        bgt.s   .an_nx
        move.b  5(a4),d0
        and.b   #7,d0
        bne.s   .an_nx
        move.b  #159,d6
        cmp.b   #1,4(a4)
        bne.s   .an_c2
        move.b  #190,d6
        bra.s   .an_spw
.an_c2: cmp.b   #2,4(a4)
        bne.s   .an_spw
        move.b  #188,d6
.an_spw:move.w  d1,d0
        move.w  #132,d1
        jsr     vec3d_spawn_particles
        cmp.b   #2,4(a4)
        bne.s   .an_nx
        move.w  #118,d1
        jsr     vec3d_spawn_particles
.an_nx: addq.l  #6,a4
        dbf     d7,.an_lp
        movem.l (sp)+,d0-d7/a0/a4
        rts

; Rysuje ramke namierzania na ekranie w kolumnie d1 (X=20..300), kolor d6
exo_draw_target_box:
        movem.l d0-d3/a0,-(sp)
        cmp.w   #20,d1
        blt.s   .tb_dn
        cmp.w   #300,d1
        bgt.s   .tb_dn
        move.w  target_aim_y(pc),d0
        subq.w  #7,d0
        cmp.w   #18,d0
        bge.s   .tby1
        moveq   #18,d0
.tby1:  cmp.w   #176,d0
        ble.s   .tby2
        move.w  #176,d0
.tby2:  mulu.w  #320,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        add.w   d1,a0
        move.b  d6,-8(a0)
        move.b  d6,-7(a0)
        move.b  d6,-6(a0)
        move.b  d6,312(a0)
        move.b  d6,632(a0)
        move.b  d6,6(a0)
        move.b  d6,7(a0)
        move.b  d6,8(a0)
        move.b  d6,328(a0)
        move.b  d6,648(a0)
        move.b  d6,12*320-8(a0)
        move.b  d6,13*320-8(a0)
        move.b  d6,14*320-8(a0)
        move.b  d6,14*320-7(a0)
        move.b  d6,14*320-6(a0)
        move.b  d6,12*320+8(a0)
        move.b  d6,13*320+8(a0)
        move.b  d6,14*320+8(a0)
        move.b  d6,14*320+7(a0)
        move.b  d6,14*320+6(a0)
.tb_dn: movem.l (sp)+,d0-d3/a0
        rts
exo_bases:
        dc.w  40, 40,0,  110, 65,0,  190, 50,0,  220,130,0
        dc.w 175,205,0,   95,215,0,   35,170,0,  130,130,0

        even
exo_drone_mesh_v:
        dc.w 14
        dc.w   0,  0, 26                        ; 0: dziob mysliwca
        dc.w  -4, -4,  8,   4, -4,  8           ; 1,2: gora kabiny
        dc.w  -5,  3,  6,   5,  3,  6           ; 3,4: dol kadluba
        dc.w  -6, -5,-12,   6, -5,-12           ; 5,6: tyl kadluba gora
        dc.w  -6,  4,-14,   6,  4,-14           ; 7,8: tyl kadluba dol
        dc.w -26,  2,-12,  26,  2,-12           ; 9,10: koncowki skrzydel delta
        dc.w -11,-12,-14,  11,-12,-14           ; 11,12: podwojne stateczniki pionowe
        dc.w   0,  0,-18                        ; 13: dysze silnikow plazmowych
exo_drone_mesh_n:
        dc.w 14
        dc.w   0,  0,250
        dc.w -90,-220, 80,  90,-220, 80
        dc.w -120,210, 60, 120, 210, 60
        dc.w -100,-200,-90, 100,-200,-90
        dc.w -110,200,-90, 110, 200,-90
        dc.w -240, 20,-40, 240,  20,-40
        dc.w -140,-210,-50, 140,-210,-50
        dc.w   0,  0,-250
exo_drone_mesh_t:
        dc.w 22
        dc.w 0,1,2,3, 0,2,1,3                   ; przeszklona kabina (turkus)
        dc.w 0,3,1,0, 0,1,3,0, 0,2,4,0, 0,4,2,0 ; boczne oslony dziobu (tytan)
        dc.w 0,4,3,2, 0,3,4,2                   ; spod kadluba
        dc.w 1,5,6,0, 1,6,2,0                   ; grzbiet kadluba
        dc.w 3,7,8,2, 3,8,4,2                   ; brzuch kadluba
        dc.w 1,9,5,1, 1,5,9,1, 2,6,10,1, 2,10,6,1 ; zlote skrzydla delta
        dc.w 5,11,7,2, 5,7,11,2, 6,8,12,2, 6,12,8,2 ; stateczniki pionowe
        dc.w 5,13,6,3, 7,8,13,3                 ; swiecace dysze plazmowe

        even
