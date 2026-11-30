; ============================================================================
; GAME/RECRUIT_SCENE.I — Interaktywna rozmowa rekrutacyjna & pelna odprawa
; ============================================================================
        section code,code

recruit_run_dialogue:
        movem.l d0-d7/a0-a6,-(sp)
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
        clr.b   .stage
        move.b  #1,player_role

.lp:    jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals

        ; Tlo biura rekrutacyjnego (gleboki granat 128 + zloty horyzont)
        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
        move.l  #$80808080,d1
.bg:    move.l  d1,(a0)+
        dbf     d0,.bg

        ; Portret Oficera Werbunkowego (indeks 0 w assets/portraits.bin)
        lea     portraits_gfx,a0
        lea     chunky_buf+46*320+20,a1
        moveq   #47,d1
.py:    moveq   #47,d0
.px:    move.b  (a0)+,(a1)+
        dbf     d0,.px
        adda.w  #320-48,a1
        dbf     d1,.py

        lea     .t_hdr(pc),a2
        lea     chunky_buf+28*320+20,a3
        move.b  #60,d6
        jsr     ui_draw_str

        tst.b   .stage
        bne.w   .s1

        ; ETAP 0: Rozmowa z Oficerem — wybor zawodu z dialogu
        lea     .t_q1(pc),a2
        lea     chunky_buf+102*320+24,a3
        move.b  #255,d6
        jsr     ui_draw_str
        lea     .t_q2(pc),a2
        lea     chunky_buf+64*320+76,a3
        move.b  #156,d6
        jsr     ui_draw_str

        lea     .t_o1(pc),a2
        lea     chunky_buf+104*320+24,a3
        move.b  #62,d6
        jsr     ui_draw_str
        lea     .t_o2(pc),a2
        lea     chunky_buf+126*320+24,a3
        move.b  #188,d6
        jsr     ui_draw_str
        lea     .t_o3(pc),a2
        lea     chunky_buf+148*320+24,a3
        move.b  #92,d6
        jsr     ui_draw_str
        lea     .t_o4(pc),a2
        lea     chunky_buf+178*320+24,a3
        move.b  #154,d6
        jsr     ui_draw_str
        bra.w   .drw

.s1:    ; ETAP 1: Pelna odprawa wybranej profesji + portret pilota
        moveq   #0,d0
        move.b  player_role(pc),d0
        mulu.w  #2304,d0
        lea     portraits_gfx,a0
        add.l   d0,a0
        lea     chunky_buf+46*320+252,a1
        moveq   #47,d1
.hy:    moveq   #47,d0
.hx:    move.b  (a0)+,(a1)+
        dbf     d0,.hx
        adda.w  #320-48,a1
        dbf     d1,.hy

        move.b  player_role(pc),d0
        cmp.b   #2,d0
        beq.s   .b2
        cmp.b   #3,d0
        beq.s   .b3
        lea     .b1_1(pc),a2; lea chunky_buf+102*320+24,a3; move.b #62,d6; jsr ui_draw_str
        lea     .b1_2(pc),a2; lea chunky_buf+116*320+24,a3; move.b #255,d6; jsr ui_draw_str
        lea     .b1_3(pc),a2; lea chunky_buf+130*320+24,a3; move.b #158,d6; jsr ui_draw_str
        bra.s   .bgo
.b2:    lea     .b2_1(pc),a2; lea chunky_buf+102*320+24,a3; move.b #188,d6; jsr ui_draw_str
        lea     .b2_2(pc),a2; lea chunky_buf+116*320+24,a3; move.b #255,d6; jsr ui_draw_str
        lea     .b2_3(pc),a2; lea chunky_buf+130*320+24,a3; move.b #158,d6; jsr ui_draw_str
        bra.s   .bgo
.b3:    lea     .b3_1(pc),a2; lea chunky_buf+102*320+24,a3; move.b #92,d6; jsr ui_draw_str
        lea     .b3_2(pc),a2; lea chunky_buf+116*320+24,a3; move.b #255,d6; jsr ui_draw_str
        lea     .b3_3(pc),a2; lea chunky_buf+130*320+24,a3; move.b #158,d6; jsr ui_draw_str

.bgo:   lea     .t_go(pc),a2
        lea     chunky_buf+154*320+24,a3
        move.b  #62,d6
        jsr     ui_draw_str
        lea     .t_bk(pc),a2
        lea     chunky_buf+176*320+24,a3
        move.b  #152,d6
        jsr     ui_draw_str

.drw:   moveq   #20,d7
        jsr     ui_draw_letterbox
        move.b  #120,mouse_active
        jsr     thea1200_draw_mouse_cursor
        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga

        move.b  kbd_last_press(pc),d0
        cmp.b   #$ff,d0
        beq.w   .ms
        move.b  #$ff,kbd_last_press

        tst.b   .stage
        bne.s   .in1

        cmp.b   #$01,d0
        bne.s   .k2
        move.b  #1,player_role
        move.b  #1,.stage
        jsr     audio_sfx_ui
        bra.w   .lp
.k2:    cmp.b   #$02,d0
        bne.s   .k3
        move.b  #2,player_role
        move.b  #1,.stage
        jsr     audio_sfx_ui
        bra.w   .lp
.k3:    cmp.b   #$03,d0
        bne.s   .k4
        move.b  #3,player_role
        move.b  #1,.stage
        jsr     audio_sfx_ui
        bra.w   .lp
.k4:    cmp.b   #$04,d0
        bne.w   .lp
        jsr     mission_load_savegame
        tst.l   d0
        beq.w   .lp
        bra.w   .done

.in1:   cmp.b   #$41,d0
        bne.s   .ok1
        clr.b   .stage
        bra.w   .lp
.ok1:   cmp.b   #$40,d0
        beq.w   .new
        cmp.b   #$44,d0
        beq.w   .new
        bra.w   .lp

.ms:    tst.b   mouse_lmb_click
        beq.w   .lp
        clr.b   mouse_lmb_click
        tst.b   .stage
        bne.s   .new
        move.w  mouse_y(pc),d1
        cmp.w   #122,d1
        bge.s   .m2
        move.b  #1,player_role
        move.b  #1,.stage
        bra.w   .lp
.m2:    cmp.w   #144,d1
        bge.s   .m3
        move.b  #2,player_role
        move.b  #1,.stage
        bra.w   .lp
.m3:    cmp.w   #170,d1
        bge.s   .m4
        move.b  #3,player_role
        move.b  #1,.stage
        bra.w   .lp
.m4:    jsr     mission_load_savegame
        tst.l   d0
        beq.w   .lp
        bra.s   .done

.new:   jsr     mission_start_career
.done:  jsr     mission_load_role_music
        jsr     mission_play_act_cine
        move.w  #160,mouse_x
        move.w  #116,mouse_y
        move.w  $dff00a,mouse_prev_xy
        clr.w   mouse_dx
        clr.w   mouse_dy
        move.b  #$ff,kbd_last_press
        move.b  #$ff,kbd_last_sdr
        clr.b   kbd_held_raw
        clr.b   fire_held
        clr.w   ship_bank
        movem.l (sp)+,d0-d7/a0-a6
        rts

        even
.stage: dc.b 0,0
        IFD LANG_PL
.t_hdr: dc.b "PORT SOLIS // BIURO WERBUNKU",0
.t_q1:  dc.b "OFICER: MASZ 0 CR NA START.",0
.t_q2:  dc.b "WYBIERZ SWOJA DROGE:",0
.t_o1:  dc.b "1. ZNAM SZLAKI PRZEMYTU (PIONEER)",0
.t_o2:  dc.b "2. WALCZE W ESKADRZE (GUARDIAN)",0
.t_o3:  dc.b "3. NAPRAWIAM REAKTORY (ENGINEER)",0
.t_o4:  dc.b "4. WCZYTAJ ZAPIS Z DYSKU",0
.b1_1:  dc.b "ODPRAWA PIONEERA",0
.b1_2:  dc.b "BAZA: VESPERS (0 CR)",0
.b1_3:  dc.b "CEL: WYSTARTUJ [E], WEJDZ NA ORBITE [P].",0
.b2_1:  dc.b "ODPRAWA GUARDIANA",0
.b2_2:  dc.b "BAZA: SOLIS (0 CR)",0
.b2_3:  dc.b "CEL: WYSTARTUJ [E] I ZESTRZEL 2 PIRATOW.",0
.b3_1:  dc.b "ODPRAWA ENGINEERA",0
.b3_2:  dc.b "BAZA: KHARAK (0 CR)",0
.b3_3:  dc.b "CEL: WYSTARTUJ [E] I AKTYWUJ 2 BAZY.",0
.t_go:  dc.b "[ENTER / SPACJA] PODPISZ KONTRAKT",0
.t_bk:  dc.b "[BACKSPACE] ZMIEN DECYZJE W ROZMOWIE",0
        ELSE
.t_hdr: dc.b "SOLIS ORBITAL PORT // RECRUITMENT OFFICE",0
.t_q1:  dc.b "OFFICER: YOU START WITH 0 CR.",0
.t_q2:  dc.b "CHOOSE YOUR PATH ON THE FRONTIER:",0
.t_o1:  dc.b "1. SMUGGLER ROUTES (PIONEER)",0
.t_o2:  dc.b "2. COMBAT INTERCEPT (GUARDIAN)",0
.t_o3:  dc.b "3. COLONY REACTORS (ENGINEER)",0
.t_o4:  dc.b "4. LOAD SAVED GAME FROM DISK",0
.b1_1:  dc.b "PIONEER BRIEFING // VESPERS BELT",0
.b1_2:  dc.b "YOUR SCOUT SITS ON PAD 1 WITH 0 CR.",0
.b1_3:  dc.b "GOAL: LAUNCH [E], ASCEND TO ORBIT [P].",0
.b2_1:  dc.b "GUARDIAN BRIEFING // SOLIS PRIME",0
.b2_2:  dc.b "ASSIGNED TO FRONTIER PATROL WING.",0
.b2_3:  dc.b "GOAL: LAUNCH [E] AND DESTROY 2 PIRATES.",0
.b3_1:  dc.b "ENGINEER BRIEFING // KHARAK-IV",0
.b3_2:  dc.b "COLONY REACTORS NEED FIELD ACTIVATION.",0
.b3_3:  dc.b "GOAL: LAUNCH [E] AND POWER UP 2 BASES.",0
.t_go:  dc.b "[ENTER / SPACE] SIGN CONTRACT",0
.t_bk:  dc.b "[BACKSPACE] CHANGE DIALOGUE CHOICE",0
        ENDC
        even
