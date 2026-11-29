; ============================================================================
; SILNIK KAMPANII FABULARNEJ "OD 0 DO BOHATERA" (8 Aktow z dysku per postac)
; ============================================================================
        section code,code

; Konfiguruje start nowej kampanii "Od 0" dla wybranej postaci (1=Pioneer, 2=Guardian, 3=Engineer)
camp_init_new_career:
        movem.l d0-d2/a0,-(sp)
        clr.l   colony_credits          ; Start OD ZERA: 0 CR!
        clr.w   role_contracts_done
        clr.w   story_step_off
        move.b  #1,hero_rank_lvl
        move.b  player_role(pc),d0
        cmp.b   #2,d0
        beq.s   .ci_p2
        cmp.b   #3,d0
        beq.s   .ci_p3

        ; 1. PIONEER: start w pasie asteroid Vespers Belt (sys 2), zwinny kadlub, mniejsza tarcza
        move.b  #2,current_system
        move.w  #70,player_shield
        move.b  #10,cargo_cap
        bra.s   .ci_done

.ci_p2: ; 2. GUARDIAN: kadet patrolu w Solis Prime (sys 0), mocne uzbrojenie, mala ladownia
        clr.b   current_system
        move.w  #100,player_shield
        move.b  #4,cargo_cap
        bra.s   .ci_done

.ci_p3: ; 3. ENGINEER: technik na Kharak-IV (sys 1), gruby pancerz, duza ladownia
        move.b  #1,current_system
        move.w  #125,player_shield
        move.b  #12,cargo_cap

.ci_done:
        jsr     space_apply_system_palette
        movem.l (sp)+,d0-d2/a0
        rts

; Sprawdza postep biezacego aktu kampanii (wywolywane co klatke w glownej petli gry)
camp_update_progress:
        movem.l d0-d3/a0,-(sp)
        lea     story_buf,a0
        move.w  story_step_off(pc),d1
        and.w   #$0070,d1
        cmp.w   #112,d1
        bgt.w   .cu_end

        moveq   #0,d0
        move.b  12(a0,d1.w),d0          ; obj_type (1..5)
        moveq   #0,d2
        move.b  13(a0,d1.w),d2          ; target_param
        cmp.b   #5,d0
        beq.w   .cu_end                 ; Final juz osiagniety

        cmp.b   #1,d0
        bne.s   .chk_t2
        ; Typ 1: Zestrzel okreslona liczbe piratow (role_contracts_done >= d2)
        cmp.w   role_contracts_done(pc),d2
        ble.s   .act_complete
        bra.w   .cu_end

.chk_t2:
        cmp.b   #2,d0
        bne.s   .chk_t3
        ; Typ 2: Skocz brama [G] do ukladu target_param (current_system == d2)
        cmp.b   current_system(pc),d2
        beq.s   .act_complete
        bra.w   .cu_end

.chk_t3:
        cmp.b   #3,d0
        bne.s   .chk_t4
        ; Typ 3: Zejdz na planete [P] i aktywuj d2 baz (terraform_pct >= d2*12)
        mulu.w  #12,d2
        cmp.w   terraform_pct(pc),d2
        ble.s   .act_complete
        bra.w   .cu_end

.chk_t4:
        cmp.b   #4,d0
        bne.w   .cu_end
        ; Typ 4: Zgromadz kredyty z handlu/zlecen (colony_credits >= d2*100)
        mulu.w  #100,d2
        cmp.l   colony_credits(pc),d2
        ble.s   .act_complete
        bra.w   .cu_end

.act_complete:
        ; Wyplac nagrode aktu (reward_div10 * 10)
        moveq   #0,d2
        move.w  14(a0,d1.w),d2
        mulu.w  #10,d2
        add.l   d2,colony_credits
        addq.b  #1,hero_rank_lvl
        cmp.b   #8,hero_rank_lvl
        ble.s   .rk_ok
        move.b  #8,hero_rank_lvl
.rk_ok:
        ; Przejdz do nastepnego aktu (+16 bajtow w story_buf)
        add.w   #16,story_step_off
        cmp.w   #112,story_step_off
        ble.s   .st_ok
        move.w  #112,story_step_off
.st_ok: jsr     exo_apply_story_step

        ; Odtworz przerywnik wektorowy IPC z nowa odprawa aktu!
        bsr.w   camp_play_act_cutscene
        jsr     exo_save_game

.cu_end:movem.l (sp)+,d0-d3/a0
        rts

; Przerywnik wektorowy IPC miedzy aktami kampanii (z muzyka .MOD w tle)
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
        move.w  #120,IPC_FRAME_CNT(a0)
        move.l  #camp_ipc_texts,IPC_TEXTS_PTR(a0)
        jsr     vec_play_ipc_cutscene
        clr.w   cine_bar_h
        move.b  #1,cine_active
        move.w  #1,cine_type_chars
        movem.l (sp)+,d0-d3/a0
        rts

        section fastram_data,data
        even
camp_ipc_block:
        dc.l    IPC_MAGIC_ID
        dc.w    IPC_MODE_COLOR
        dc.w    (IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP)
        dc.l    jump_eon_frames
        dc.w    120
        dc.l    0,0
        dc.w    0
        dc.l    0
        dc.l    camp_ipc_texts
        dc.l    0,0
        dcb.b   24,0

camp_ipc_texts:
        dc.l    0,0,0
hero_rank_lvl: dc.b 1,0
        section code,code
