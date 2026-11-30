; ============================================================================
; GAME/MISSION_DIRECTOR.I — Dyrektor Kampanii & Streaming Misji/Muzyki z dysku
; ============================================================================
        section code,code

mission_start_career:
        movem.l d0-d2/a0,-(sp)
        clr.l   colony_credits          ; Start OD ZERA: 0 CR!
        clr.w   role_contracts_done
        clr.w   terraform_pct
        move.b  #1,camp_act_num
        move.b  #1,hero_rank_lvl
        move.b  #1,briefing_visible

        move.b  player_role(pc),d0
        cmp.b   #2,d0
        beq.s   .ms_p2
        cmp.b   #3,d0
        beq.s   .ms_p3
        move.b  #2,current_system       ; Pioneer startuje na Vespers Belt
        move.w  #75,player_shield
        move.b  #10,cargo_cap
        bra.s   .ms_ld
.ms_p2: clr.b   current_system          ; Guardian startuje na Solis Prime
        move.w  #100,player_shield
        move.b  #4,cargo_cap
        bra.s   .ms_ld
.ms_p3: move.b  #1,current_system       ; Engineer startuje na Kharak-IV
        move.w  #125,player_shield
        move.b  #12,cargo_cap

.ms_ld: move.b  current_system(pc),nav_target_sys
        bsr.w   mission_load_from_disk
        jsr     world_apply_system_palette
        movem.l (sp)+,d0-d2/a0
        rts

mission_load_role_music:
        movem.l d0-d2/a0-a1,-(sp)
        lea     mod_path_p1(pc),a0
        move.b  player_role(pc),d0
        cmp.b   #2,d0
        bne.s   .mm3
        lea     mod_path_p2(pc),a0
        bra.s   .mmg
.mm3:   cmp.b   #3,d0
        bne.s   .mmg
        lea     mod_path_p3(pc),a0
.mmg:   move.w  #30000,pt_speed
        move.w  #$000f,$dff096
        lea     mod_data,a1
        move.l  #16000,d0
        jsr     disk_load_file
        tst.l   d0
        beq.s   .mme
        move.w  #$000f,$dff096
        jsr     pt_init
.mme:   movem.l (sp)+,d0-d2/a0-a1
        rts

mission_play_act_cine:
        movem.l d0-d1/a0,-(sp)
        move.b  player_role(pc),d0
        add.b   #"0",d0
        move.b  d0,cine_act_path+13
        move.b  camp_act_num(pc),d0
        add.b   #"0",d0
        move.b  d0,cine_act_path+16
        lea     cine_act_path(pc),a0
        jsr     vcine_play_from_disk
        bsr.w   mission_load_from_disk
        move.b  #1,briefing_visible
        movem.l (sp)+,d0-d1/a0
        rts

mission_load_from_disk:
        movem.l d0-d7/a0-a6,-(sp)
        move.b  player_role(pc),d0
        add.b   #"0",d0
        move.b  d0,mis_disk_path+12
        move.b  camp_act_num(pc),d0
        add.b   #"0",d0
        move.b  d0,mis_disk_path+15

        lea     mis_disk_path(pc),a0
        lea     mission_buf,a1
        move.l  #2048,d0
        jsr     disk_load_file
        tst.l   d0
        beq.w   .ml_end

        lea     mission_buf,a0
        cmp.l   #"MISS",(a0)
        bne.w   .ml_end

        move.l  4(a0),d0
        add.l   #mission_buf,d0
        move.l  d0,mis_line1_ptr
        move.l  8(a0),d0
        add.l   #mission_buf,d0
        move.l  d0,mis_line2_ptr
        move.l  12(a0),d0
        add.l   #mission_buf,d0
        move.l  d0,mis_line3_ptr

        move.b  16(a0),camp_obj_type
        move.b  17(a0),camp_target_sys
        move.b  17(a0),nav_target_sys
        move.b  18(a0),camp_target_param
        move.w  20(a0),camp_reward_d10

        lea     26(a0),a1
        lea     exo_bases,a2
        moveq   #11,d0
.cb:    move.l  (a1)+,(a2)+
        dbf     d0,.cb
        lea     exo_crystals,a2
        moveq   #11,d0
.cc:    move.l  (a1)+,(a2)+
        dbf     d0,.cc
        lea     exo_drones,a2
        moveq   #11,d0
.cd:    move.l  (a1)+,(a2)+
        dbf     d0,.cd

        lea     exo_drone_hp,a2
        moveq   #7,d0
.rh:    move.b  #3,(a2)+
        dbf     d0,.rh

        ; Jesli start_on_planet == 1: postaw statek na plycie ladowiska bazy!
        tst.b   19(a0)
        beq.s   .ml_end
        clr.b   in_space_mode
        clr.b   ship_throttle
        moveq   #0,d0
        move.w  22(a0),d0
        lsl.l   #8,d0
        move.l  d0,cam_x
        move.w  24(a0),d0
        lsl.l   #8,d0
        move.l  d0,cam_y
        move.w  #136,cam_alt
        clr.w   user_pitch

.ml_end:movem.l (sp)+,d0-d7/a0-a6
        rts

mission_tick_update:
        movem.l d0-d3/a0,-(sp)
        move.b  camp_obj_type(pc),d0
        moveq   #0,d2
        move.b  camp_target_param(pc),d2
        cmp.b   #5,d0
        beq.w   .mt_end

        cmp.b   #1,d0
        bne.s   .t2
        cmp.w   role_contracts_done(pc),d2
        ble.s   .next_act
        bra.w   .mt_end

.t2:    cmp.b   #2,d0
        bne.s   .t3
        move.b  camp_target_sys(pc),d1
        cmp.b   current_system(pc),d1
        bne.w   .mt_end
        tst.b   in_space_mode
        bne.w   .mt_end
        tst.b   dock_in_zone
        bne.s   .next_act
        bra.w   .mt_end

.t3:    cmp.b   #3,d0
        bne.s   .t4
        mulu.w  #12,d2
        cmp.w   terraform_pct(pc),d2
        ble.s   .next_act
        bra.w   .mt_end

.t4:    cmp.b   #4,d0
        bne.w   .mt_end
        mulu.w  #100,d2
        cmp.l   colony_credits(pc),d2
        ble.s   .next_act
        bra.w   .mt_end

.next_act:
        moveq   #0,d2
        move.w  camp_reward_d10(pc),d2
        mulu.w  #10,d2
        add.l   d2,colony_credits
        addq.b  #1,hero_rank_lvl
        cmp.b   #8,hero_rank_lvl
        ble.s   .rk
        move.b  #8,hero_rank_lvl
.rk:    addq.b  #1,camp_act_num
        cmp.b   #8,camp_act_num
        ble.s   .ac
        move.b  #8,camp_act_num
.ac:    jsr     audio_sfx_dock
        bsr.w   mission_play_act_cine
        bsr.w   mission_save_game

.mt_end:movem.l (sp)+,d0-d3/a0
        rts

mission_save_game:
        movem.l d0-d1/a0-a1,-(sp)
        lea     save_buf,a0
        move.l  #"SOLS",(a0)+
        move.b  player_role,(a0)+
        move.b  camp_act_num,(a0)+
        move.b  hero_rank_lvl,(a0)+
        move.b  current_system,(a0)+
        move.w  terraform_pct,(a0)+
        move.l  cam_x,(a0)+
        move.l  cam_y,(a0)+
        move.w  cam_yaw,(a0)+
        move.l  colony_credits,(a0)+
        move.w  role_contracts_done,(a0)+
        lea     save_file_path(pc),a0
        lea     save_buf,a1
        moveq   #28,d0
        jsr     disk_save_file
        movem.l (sp)+,d0-d1/a0-a1
        rts

mission_load_savegame:
        movem.l d1-d2/a0-a1,-(sp)
        lea     save_file_path(pc),a0
        lea     save_buf,a1
        moveq   #28,d0
        jsr     disk_load_file
        cmp.l   #28,d0
        bne.s   .ls_no
        lea     save_buf,a0
        cmp.l   #"SOLS",(a0)+
        bne.s   .ls_no
        move.b  (a0)+,player_role
        move.b  (a0)+,camp_act_num
        move.b  (a0)+,hero_rank_lvl
        move.b  (a0)+,current_system
        move.w  (a0)+,terraform_pct
        move.l  (a0)+,cam_x
        move.l  (a0)+,cam_y
        move.w  (a0)+,cam_yaw
        move.l  (a0)+,colony_credits
        move.w  (a0)+,role_contracts_done
        bsr.w   mission_load_from_disk
        jsr     world_apply_system_palette
        moveq   #1,d0
        movem.l (sp)+,d1-d2/a0-a1
        rts
.ls_no: moveq   #0,d0
        movem.l (sp)+,d1-d2/a0-a1
        rts

mod_path_p1:    dc.b "assets/mod_pioneer.mod",0
mod_path_p2:    dc.b "assets/mod_guardian.mod",0
mod_path_p3:    dc.b "assets/mod_engineer.mod",0
save_file_path: dc.b "assets/career.sav",0
        IFD LANG_PL
cine_act_path:  dc.b "assets/cine_p1_a1_pl.bin",0
mis_disk_path:  dc.b "assets/mis_p1_a1_pl.bin",0
        ELSE
cine_act_path:  dc.b "assets/cine_p1_a1_en.bin",0
mis_disk_path:  dc.b "assets/mis_p1_a1_en.bin",0
        ENDC
        even
camp_act_num:      dc.b 1
hero_rank_lvl:     dc.b 1
camp_obj_type:     dc.b 1
camp_target_sys:   dc.b 0
camp_target_param: dc.b 2
briefing_visible:  dc.b 1
camp_reward_d10:   dc.w 20
mis_line1_ptr:     dc.l 0
mis_line2_ptr:     dc.l 0
mis_line3_ptr:     dc.l 0
save_buf:          ds.b 32

        section fastram_bss,bss
        even
mission_buf:       ds.b 2048
        section code,code
