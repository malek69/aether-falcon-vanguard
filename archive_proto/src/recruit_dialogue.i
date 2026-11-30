; ============================================================================
; INTERAKTYWNA ROZMOWA REKRUTACYJNA W PORCIE KOSMICZNYM & ODPRAWA POSTACI
; ============================================================================
        section code,code

recruit_run_interview:
        movem.l d0-d7/a0-a6,-(sp)
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
        clr.b   rec_stage               ; 0=Pytanie oficera (wybor zawodu), 1=Odprawa i akceptacja kontraktu
        move.b  #1,player_role

.ri_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals

        ; Tlo sali odpraw portu orbitalnego (granat + zloty horyzont)
        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
        move.l  #$80808080,d1
.ri_bg: move.l  d1,(a0)+
        dbf     d0,.ri_bg

        ; Portret Oficera Rekrutacyjnego po lewej (X=22, Y=42, 48x48)
        lea     exo_portrait_gfx,a0
        lea     chunky_buf+42*320+22,a1
        moveq   #47,d1
.ri_py: moveq   #47,d0
.ri_px: move.b  (a0)+,(a1)+
        dbf     d0,.ri_px
        adda.w  #320-48,a1
        dbf     d1,.ri_py

        ; Naglowek terminala rekrutacji (Y=16)
        lea     rec_hdr_txt(pc),a2
        lea     chunky_buf+16*320+22,a3
        jsr     exo_hud_str

        tst.b   rec_stage
        bne.w   .ri_s1

        ; --- ETAP 0: ROZMOWA REKRUTACYJNA (WYBOR ZAWODU Z DIALOGU) ---
        lea     rec_q1_txt(pc),a2
        lea     chunky_buf+46*320+82,a3
        jsr     exo_hud_str
        lea     rec_q2_txt(pc),a2
        lea     chunky_buf+60*320+82,a3
        jsr     exo_hud_str

        ; 3 kwestie dialogowe gracza (Y=106, 128, 150) + Wczytaj zapis (Y=176)
        lea     rec_opt1_txt(pc),a2
        lea     chunky_buf+106*320+26,a3
        jsr     exo_hud_str
        lea     rec_opt2_txt(pc),a2
        lea     chunky_buf+128*320+26,a3
        jsr     exo_hud_str
        lea     rec_opt3_txt(pc),a2
        lea     chunky_buf+150*320+26,a3
        jsr     exo_hud_str
        lea     rec_opt4_txt(pc),a2
        lea     chunky_buf+178*320+26,a3
        jsr     exo_hud_str
        bra.w   .ri_drw

.ri_s1:
        ; --- ETAP 1: PELNA ODPRAWA WYBRANEGO ZAWODU + PORTRET BOHATERA ---
        moveq   #0,d0
        move.b  player_role(pc),d0
        subq.w  #1,d0
        mulu.w  #2304,d0
        lea     exo_role_portraits,a0
        add.l   d0,a0
        lea     chunky_buf+42*320+250,a1
        moveq   #47,d1
.hp_y:  moveq   #47,d0
.hp_x:  move.b  (a0)+,(a1)+
        dbf     d0,.hp_x
        adda.w  #320-48,a1
        dbf     d1,.hp_y

        move.b  player_role(pc),d0
        cmp.b   #2,d0
        beq.s   .br_p2
        cmp.b   #3,d0
        beq.s   .br_p3
        lea     rec_b1_l1(pc),a2
        lea     chunky_buf+46*320+82,a3
        jsr     exo_hud_str
        lea     rec_b1_l2(pc),a2
        lea     chunky_buf+62*320+82,a3
        jsr     exo_hud_str
        lea     rec_b1_l3(pc),a2
        lea     chunky_buf+108*320+26,a3
        jsr     exo_hud_str
        bra.s   .br_go
.br_p2: lea     rec_b2_l1(pc),a2
        lea     chunky_buf+46*320+82,a3
        jsr     exo_hud_str
        lea     rec_b2_l2(pc),a2
        lea     chunky_buf+62*320+82,a3
        jsr     exo_hud_str
        lea     rec_b2_l3(pc),a2
        lea     chunky_buf+108*320+26,a3
        jsr     exo_hud_str
        bra.s   .br_go
.br_p3: lea     rec_b3_l1(pc),a2
        lea     chunky_buf+46*320+82,a3
        jsr     exo_hud_str
        lea     rec_b3_l2(pc),a2
        lea     chunky_buf+62*320+82,a3
        jsr     exo_hud_str
        lea     rec_b3_l3(pc),a2
        lea     chunky_buf+108*320+26,a3
        jsr     exo_hud_str

.br_go: lea     rec_go_txt(pc),a2
        lea     chunky_buf+154*320+26,a3
        jsr     exo_hud_str
        lea     rec_bk_txt(pc),a2
        lea     chunky_buf+176*320+26,a3
        jsr     exo_hud_str

.ri_drw:
        move.w  #20,cine_bar_h
        jsr     cine_draw_letterbox
        jsr     thea1200_draw_mouse_cursor
        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga

        move.b  kbd_last_press(pc),d0
        cmp.b   #$ff,d0
        beq.w   .ri_ms
        move.b  #$ff,kbd_last_press

        tst.b   rec_stage
        bne.s   .in_s1

        cmp.b   #$01,d0
        bne.s   .k2
        move.b  #1,player_role
        move.b  #1,rec_stage
        jsr     exo_play_sfx_ping
        bra.w   .ri_lp
.k2:    cmp.b   #$02,d0
        bne.s   .k3
        move.b  #2,player_role
        move.b  #1,rec_stage
        jsr     exo_play_sfx_ping
        bra.w   .ri_lp
.k3:    cmp.b   #$03,d0
        bne.s   .k4
        move.b  #3,player_role
        move.b  #1,rec_stage
        jsr     exo_play_sfx_ping
        bra.w   .ri_lp
.k4:    cmp.b   #$04,d0
        bne.w   .ri_lp
        jsr     exo_load_game
        tst.l   d0
        beq.w   .ri_lp
        bra.w   .ri_launch

.in_s1: cmp.b   #$41,d0                 ; Backspace = wroc do rozmowy
        bne.s   .s1_ok
        clr.b   rec_stage
        bra.w   .ri_lp
.s1_ok: cmp.b   #$40,d0                 ; Spacja lub Enter = start odprawy filmowej!
        beq.w   .ri_new
        cmp.b   #$44,d0
        beq.w   .ri_new
        bra.w   .ri_lp

.ri_ms: tst.b   mouse_lmb_click
        beq.w   .ri_lp
        clr.b   mouse_lmb_click
        tst.b   rec_stage
        bne.s   .ri_new
        move.w  mouse_y(pc),d1
        cmp.w   #122,d1
        bge.s   .m2
        move.b  #1,player_role
        move.b  #1,rec_stage
        bra.w   .ri_lp
.m2:    cmp.w   #144,d1
        bge.s   .m3
        move.b  #2,player_role
        move.b  #1,rec_stage
        bra.w   .ri_lp
.m3:    cmp.w   #170,d1
        bge.s   .m4
        move.b  #3,player_role
        move.b  #1,rec_stage
        bra.w   .ri_lp
.m4:    jsr     exo_load_game
        tst.l   d0
        beq.w   .ri_lp
        bra.s   .ri_launch

.ri_new:
        jsr     camp_init_new_career
.ri_launch:
        clr.b   in_title_menu
        move.w  #160,mouse_x
        move.w  #116,mouse_y
        move.w  $dff00a,mouse_prev_xy
        clr.w   mouse_dx
        clr.w   mouse_dy
        jsr     exo_load_role_assets
        jsr     camp_play_act_cutscene
        clr.b   fire_held
        clr.w   ship_bank
        move.b  #1,intro_turn_done
        movem.l (sp)+,d0-d7/a0-a6
        rts

        even
rec_stage: dc.b 0,0
        IFD LANG_PL
rec_hdr_txt:  dc.b "PORT ORBITALNY SOLIS // BIURO WERBUNKU",0
rec_q1_txt:   dc.b "OFICER: MASZ 0 CR I STARY KADLUB.",0
rec_q2_txt:   dc.b "KIM CHCESZ BYC NA POGRANICZU?",0
rec_opt1_txt: dc.b "[1] ZNAM SZLAKI PRZEMYTu (PIONEER)",0
rec_opt2_txt: dc.b "[2] UMIEM WALCZYC W ESKADRZE (GUARDIAN)",0
rec_opt3_txt: dc.b "[3] NAPRAWIE REAKTORY KOLONII (ENGINEER)",0
rec_opt4_txt: dc.b "[4] WCZYTAJ ZAPISANA KAMPANIE Z DYSKU",0
rec_b1_l1:    dc.b "ODPRAWA PIONEERA // VESPERS BELT",0
rec_b1_l2:    dc.b "TWOJ WRAK STOI W BAZIE. MASZ 0 CR.",0
rec_b1_l3:    dc.b "CEL: WYSTARTUJ [E], WEJDZ NA ORBITE [P].",0
rec_b2_l1:    dc.b "ODPRAWA GUARDIANA // SOLIS PRIME",0
rec_b2_l2:    dc.b "PRZYDZIELONO CI MYSLIWIEC PATROLOWY.",0
rec_b2_l3:    dc.b "CEL: WYSTARTUJ [E] I ZESTRZEL 2 PIRATOW.",0
rec_b3_l1:    dc.b "ODPRAWA ENGINEERA // KHARAK-IV",0
rec_b3_l2:    dc.b "REAKTORY KOLONII WYMAGAJĄ ROZRUCHU.",0
rec_b3_l3:    dc.b "CEL: WYSTARTUJ [E] I AKTYWUJ 2 BAZY.",0
rec_go_txt:   dc.b "[ENTER / SPACJA] PODPISZ I WEJDZ DO HANGARU",0
rec_bk_txt:   dc.b "[BACKSPACE] ZMIEN DECYZJE W ROZMOWIE",0
        ELSE
rec_hdr_txt:  dc.b "SOLIS ORBITAL PORT // RECRUITMENT OFFICE",0
rec_q1_txt:   dc.b "OFFICER: YOU HAVE 0 CR AND AN OLD HULL.",0
rec_q2_txt:   dc.b "WHAT IS YOUR PATH ON THE FRONTIER?",0
rec_opt1_txt: dc.b "[1] I KNOW SMUGGLER ROUTES (PIONEER)",0
rec_opt2_txt: dc.b "[2] I FLY COMBAT INTERCEPT (GUARDIAN)",0
rec_opt3_txt: dc.b "[3] I FIX COLONY REACTORS (ENGINEER)",0
rec_opt4_txt: dc.b "[4] LOAD SAVED CAMPAIGN FROM DISK",0
rec_b1_l1:    dc.b "PIONEER BRIEFING // VESPERS BELT",0
rec_b1_l2:    dc.b "YOUR SCOUT SITS ON PAD 1 WITH 0 CR.",0
rec_b1_l3:    dc.b "GOAL: LAUNCH [E], ASCEND TO ORBIT [P].",0
rec_b2_l1:    dc.b "GUARDIAN BRIEFING // SOLIS PRIME",0
rec_b2_l2:    dc.b "ASSIGNED TO FRONTIER PATROL WING.",0
rec_b2_l3:    dc.b "GOAL: LAUNCH [E] AND DESTROY 2 PIRATES.",0
rec_b3_l1:    dc.b "ENGINEER BRIEFING // KHARAK-IV",0
rec_b3_l2:    dc.b "COLONY REACTORS NEED FIELD ACTIVATION.",0
rec_b3_l3:    dc.b "GOAL: LAUNCH [E] AND POWER UP 2 BASES.",0
rec_go_txt:   dc.b "[ENTER / SPACE] SIGN CONTRACT & LAUNCH",0
rec_bk_txt:   dc.b "[BACKSPACE] CHANGE DIALOGUE CHOICE",0
        ENDC
        even
