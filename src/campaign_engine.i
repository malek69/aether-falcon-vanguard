; ============================================================================
; SILNIK KAMPANII DYSKOWEJ "OD 0 DO BOHATERA" (48 plikow misji data/m_pX_aY_*.bin)
; ============================================================================
        section code,code

camp_init_new_career:
        movem.l d0-d2/a0,-(sp)
        clr.l   colony_credits          ; Start OD ZERA: 0 CR!
        clr.w   role_contracts_done
        move.b  #1,camp_act_num
        move.b  #1,hero_rank_lvl

        move.b  player_role(pc),d0
        cmp.b   #2,d0
        beq.s   .ci_p2
        cmp.b   #3,d0
        beq.s   .ci_p3
        move.b  #2,current_system       ; Pioneer startuje na Vespers Belt (sys 2)
        move.w  #75,player_shield
        move.b  #10,cargo_cap
        bra.s   .ci_ld
.ci_p2: clr.b   current_system          ; Guardian startuje na Solis Prime (sys 0)
        move.w  #100,player_shield
        move.b  #4,cargo_cap
        bra.s   .ci_ld
.ci_p3: move.b  #1,current_system       ; Engineer startuje na Kharak-IV (sys 1)
        move.w  #125,player_shield
        move.b  #12,cargo_cap

.ci_ld: move.b  current_system(pc),nav_target_sys
        bsr.w   camp_load_mission_from_disk
        jsr     space_apply_system_palette
        movem.l (sp)+,d0-d2/a0
        rts

; Wczytuje z dysku plik biezacej misji data/m_p{role}_a{act}_{lang}.bin do story_buf
camp_load_mission_from_disk:
        movem.l d0-d7/a0-a6,-(sp)
        move.b  player_role(pc),d0
        add.b   #"0",d0
        move.b  d0,miss_disk_path+8
        move.b  camp_act_num(pc),d0
        add.b   #"0",d0
        move.b  d0,miss_disk_path+11

        jsr     exo_open_dos
        beq.w   .lm_end
        move.l  #miss_disk_path,d1
        move.l  #1005,d2
        jsr     -30(a6)
        move.l  d0,d4
        beq.s   .lm_cls
        move.l  d4,d1
        move.l  #story_buf,d2
        move.l  #2048,d3
        jsr     -42(a6)
        move.l  d4,d1
        jsr     -36(a6)
        bsr.w   camp_apply_loaded_mission
.lm_cls:jsr     exo_close_dos
.lm_end:movem.l (sp)+,d0-d7/a0-a6
        rts

; Rozpakowuje naglowek misji (256 B) ze story_buf: teksty, cel, bazy, krysztaly, drony i start na ladowisku!
camp_apply_loaded_mission:
        lea     story_buf,a0
        cmp.l   #"MISS",(a0)
        bne.w   .am_end

        move.l  4(a0),d0
        add.l   #story_buf,d0
        move.l  d0,cine_line1_ptr
        move.l  8(a0),d0
        add.l   #story_buf,d0
        move.l  d0,cine_line2_ptr
        move.l  12(a0),d0
        add.l   #story_buf,d0
        move.l  d0,cine_line3_ptr

        move.b  16(a0),camp_obj_type
        move.b  17(a0),camp_target_sys
        move.b  17(a0),nav_target_sys
        move.b  18(a0),camp_target_param
        move.w  20(a0),camp_reward_d10

        ; Skopiuj z dysku nowe rozmieszczenie 8 baz, 8 krysztalow i 8 statkow dla tej misji!
        lea     26(a0),a1
        lea     exo_bases,a2
        moveq   #11,d0
.cp_b:  move.l  (a1)+,(a2)+
        dbf     d0,.cp_b
        lea     exo_crystals,a2
        moveq   #11,d0
.cp_c:  move.l  (a1)+,(a2)+
        dbf     d0,.cp_c
        lea     exo_drones,a2
        moveq   #11,d0
.cp_d:  move.l  (a1)+,(a2)+
        dbf     d0,.cp_d

        lea     exo_drone_hp,a2
        moveq   #7,d0
.rs_hp: move.b  #3,(a2)+
        dbf     d0,.rs_hp

        ; Jesli start_on_planet == 1: postaw statek na plycie ladowiska bazy startowej!
        tst.b   19(a0)
        beq.s   .am_msg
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

.am_msg:move.b  #1,cine_active
        move.w  #1,cine_type_chars
.am_end:rts

camp_update_progress:
        movem.l d0-d3/a0,-(sp)
        move.b  camp_obj_type(pc),d0
        moveq   #0,d2
        move.b  camp_target_param(pc),d2
        cmp.b   #5,d0
        beq.w   .cu_end

        cmp.b   #1,d0
        bne.s   .chk_t2
        ; Typ 1: Zestrzel d2 piratow na orbicie
        cmp.w   role_contracts_done(pc),d2
        ble.s   .act_complete
        bra.w   .cu_end

.chk_t2:
        cmp.b   #2,d0
        bne.s   .chk_t3
        ; Typ 2: Dolec do docelowego ukladu (camp_target_sys), zejdz na planete (in_space_mode=0) i wyladuj w bazie (dock_in_zone=1)!
        move.b  camp_target_sys(pc),d1
        cmp.b   current_system(pc),d1
        bne.w   .cu_end
        tst.b   in_space_mode
        bne.w   .cu_end
        tst.b   dock_in_zone
        bne.s   .act_complete
        bra.w   .cu_end

.chk_t3:
        cmp.b   #3,d0
        bne.s   .chk_t4
        ; Typ 3: Aktywuj d2 baz na planecie
        mulu.w  #12,d2
        cmp.w   terraform_pct(pc),d2
        ble.s   .act_complete
        bra.w   .cu_end

.chk_t4:
        cmp.b   #4,d0
        bne.w   .cu_end
        ; Typ 4: Zgromadz d2*100 kredytow
        mulu.w  #100,d2
        cmp.l   colony_credits(pc),d2
        ble.s   .act_complete
        bra.w   .cu_end

.act_complete:
        moveq   #0,d2
        move.w  camp_reward_d10(pc),d2
        mulu.w  #10,d2
        add.l   d2,colony_credits
        addq.b  #1,hero_rank_lvl
        cmp.b   #8,hero_rank_lvl
        ble.s   .rk_ok
        move.b  #8,hero_rank_lvl
.rk_ok: addq.b  #1,camp_act_num
        cmp.b   #8,camp_act_num
        ble.s   .ac_ok
        move.b  #8,camp_act_num
.ac_ok: bsr.w   camp_load_mission_from_disk
        bsr.w   camp_play_act_cutscene
        jsr     exo_save_game

.cu_end:movem.l (sp)+,d0-d3/a0
        rts

; Wielokadrowa scenka wektorowa IPC miedzy misjami (z muzyka .MOD w tle)
camp_play_act_cutscene:
        movem.l d0-d3/a0,-(sp)
        clr.b   kbd_held_raw
        lea     camp_ipc_texts,a0
        move.l  cine_line1_ptr(pc),(a0)
        move.l  cine_line2_ptr(pc),4(a0)
        move.l  cine_line3_ptr(pc),8(a0)

        lea     camp_ipc_block,a0
        move.l  #IPC_MAGIC_ID,IPC_MAGIC(a0)
        move.w  #IPC_MODE_COLOR,IPC_MODE(a0)
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),IPC_FLAGS(a0)
        move.l  #jump_eon_frames,IPC_SCENE_PTR(a0)
        move.w  #180,IPC_FRAME_CNT(a0)
        move.l  #camp_ipc_texts,IPC_TEXTS_PTR(a0)
        jsr     vec_play_ipc_cutscene
        clr.w   cine_bar_h
        move.b  #1,cine_active
        move.w  #1,cine_type_chars
        movem.l (sp)+,d0-d3/a0
        rts

        IFD LANG_PL
miss_disk_path: dc.b "data/m_p1_a1_pl.bin",0
        ELSE
miss_disk_path: dc.b "data/m_p1_a1_en.bin",0
        ENDC
        even
camp_act_num:      dc.b 1
hero_rank_lvl:     dc.b 1
camp_obj_type:     dc.b 1
camp_target_sys:   dc.b 0
camp_target_param: dc.b 2,0
camp_reward_d10:   dc.w 15

        section fastram_data,data
        even
camp_ipc_block:
        dc.l    IPC_MAGIC_ID
        dc.w    IPC_MODE_COLOR
        dc.w    (IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP)
        dc.l    jump_eon_frames
        dc.w    180
        dc.l    0,0
        dc.w    0
        dc.l    0
        dc.l    camp_ipc_texts
        dc.l    0,0
        dcb.b   24,0

camp_ipc_texts:
        dc.l    0,0,0
        section code,code
