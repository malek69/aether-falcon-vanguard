; ============================================================================
; GAME/GALAXY_NAV.I — Interaktywna Mapa Galaktyki [N] (nowy silnik UI + AGA)
; ============================================================================
        section code,code

galaxy_open_map:
        movem.l d0-d7/a0-a5,-(sp)
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
        jsr     audio_sfx_ui

.gm_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals

        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
        move.l  #$80808080,d1
.gm_bg: move.l  d1,(a0)+
        dbf     d0,.gm_bg

        lea     chunky_buf+26*320,a0
        moveq   #5,d7
.gm_gh: move.w  #303,d6
.gm_gx: move.b  #132,8(a0,d6.w)
        dbf     d6,.gm_gx
        adda.w  #32*320,a0
        dbf     d7,.gm_gh

        lea     gm_title_txt(pc),a2
        lea     chunky_buf+28*320+20,a3
        move.b  #60,d6
        jsr     ui_draw_str

        lea     gm_sys_coords(pc),a4
        moveq   #0,d7
.gm_sl: move.w  (a4)+,d4
        move.w  (a4)+,d5
        move.l  (a4)+,a2

        move.b  #156,d6
        cmp.b   current_system(pc),d7
        bne.s   .gm_c1
        move.b  #159,d6
.gm_c1: cmp.b   nav_target_sys(pc),d7
        bne.s   .gm_c2
        move.b  #62,d6
.gm_c2:
        move.w  d5,d0
        subq.w  #3,d0
        mulu.w  #320,d0
        add.w   d4,d0
        subq.w  #3,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        moveq   #6,d1
.gm_sq: move.b  d6,(a0)
        move.b  d6,1(a0)
        move.b  d6,2(a0)
        move.b  d6,3(a0)
        move.b  d6,4(a0)
        move.b  d6,5(a0)
        move.b  d6,6(a0)
        adda.w  #320,a0
        dbf     d1,.gm_sq

        move.w  d5,d0
        addq.w  #7,d0
        mulu.w  #320,d0
        add.w   d4,d0
        sub.w   #24,d0
        lea     chunky_buf,a3
        add.l   d0,a3
        move.b  #"1",d0
        add.b   d7,d0
        move.b  #255,d6
        jsr     ui_draw_char
        move.b  #":",d0
        jsr     ui_draw_char
        jsr     ui_draw_str

        cmp.b   camp_target_sys(pc),d7
        bne.s   .gm_nx
        move.w  d5,d0
        sub.w   #12,d0
        mulu.w  #320,d0
        add.w   d4,d0
        sub.w   #14,d0
        lea     chunky_buf,a3
        add.l   d0,a3
        lea     gm_goal_tag(pc),a2
        move.b  #188,d6
        jsr     ui_draw_str

.gm_nx: addq.w  #1,d7
        cmp.w   #6,d7
        blt.w   .gm_sl

        lea     gm_help_txt(pc),a2
        lea     chunky_buf+204*320+16,a3
        move.b  #156,d6
        jsr     ui_draw_str
        lea     gm_sel_lbl(pc),a2
        lea     chunky_buf+218*320+16,a3
        move.b  #255,d6
        jsr     ui_draw_str
        moveq   #0,d0
        move.b  nav_target_sys(pc),d0
        lsl.w   #2,d0
        lea     gm_sys_names(pc),a0
        move.l  (a0,d0.w),a2
        move.b  #62,d6
        jsr     ui_draw_str

        move.b  #120,mouse_active
        jsr     thea1200_draw_mouse_cursor
        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga

        move.b  kbd_last_press(pc),d0
        cmp.b   #$ff,d0
        beq.s   .gm_ms
        move.b  #$ff,kbd_last_press
        cmp.b   #$01,d0
        blt.s   .gm_ex
        cmp.b   #$06,d0
        bgt.s   .gm_ex
        subq.b  #1,d0
        move.b  d0,nav_target_sys
        jsr     audio_sfx_ui
        bra.w   .gm_lp

.gm_ex: cmp.b   #$44,d0
        beq.s   .gm_dn
        cmp.b   #$36,d0
        beq.s   .gm_dn
        cmp.b   #$45,d0
        beq.s   .gm_dn
.gm_ms: tst.b   mouse_lmb_click
        beq.w   .gm_lp
        clr.b   mouse_lmb_click

.gm_dn: jsr     audio_sfx_dock
        movem.l (sp)+,d0-d7/a0-a5
        rts

        even
nav_target_sys: dc.b 0,0
gm_sys_coords:
        dc.w  58, 56
        dc.l  gm_n0
        dc.w 160, 48
        dc.l  gm_n1
        dc.w 256, 68
        dc.l  gm_n2
        dc.w  68,144
        dc.l  gm_n3
        dc.w 166,158
        dc.l  gm_n4
        dc.w 252,140
        dc.l  gm_n5
gm_sys_names: dc.l gm_n0, gm_n1, gm_n2, gm_n3, gm_n4, gm_n5
gm_n0: dc.b "SOLIS",0
gm_n1: dc.b "KHARAK",0
gm_n2: dc.b "VESPERS",0
gm_n3: dc.b "GLACIES",0
gm_n4: dc.b "OCEAN",0
gm_n5: dc.b "TARTARUS",0
        IFD LANG_PL
gm_title_txt: dc.b "MAPA GALAKTYKI // KOMPUTER SKOKU",0
gm_goal_tag:  dc.b "[CEL]",0
gm_help_txt:  dc.b "[1-6] WYBIERZ UKLAD  [ENTER/N] ZATWIERDZ",0
gm_sel_lbl:   dc.b "WYZNACZONY KURS SKOKU: ",0
        ELSE
gm_title_txt: dc.b "GALAXY MAP // HYPERSPACE COMPUTER",0
gm_goal_tag:  dc.b "[GOAL]",0
gm_help_txt:  dc.b "[1-6] SELECT SYSTEM  [ENTER/N] LOCK COURSE",0
gm_sel_lbl:   dc.b "LOCKED JUMP COURSE: ",0
        ENDC
        even
