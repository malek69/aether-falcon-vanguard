; ============================================================================
; GAME/WC_BRIEFING.I — Kinowe Intro 3D Bitwy + Sala Odpraw (v0.4.0.0)
; ============================================================================
        section code,code

wc_play_intro_3d:
        movem.l d0-d7/a0-a6,-(sp)
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
        moveq   #0,d5

.ilp:   move.l  d5,-(sp)
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        move.l  (sp)+,d5

        ; Glebia kosmosu (0) + 96 gwiazd 3D z efektem lotu
        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
.iclr:  clr.l   (a0)+
        dbf     d0,.iclr

        lea     chunky_buf+26*320,a0
        move.w  d5,d4
        asl.w   #2,d4
        moveq   #95,d3
.ist:   move.w  d3,d0
        mulu.w  #41,d0
        add.w   d4,d0
        and.w   #255,d0
        add.w   #32,d0
        move.w  d3,d1
        mulu.w  #59,d1
        and.w   #127,d1
        addq.w  #4,d1
        mulu.w  #320,d1
        ext.l   d0
        add.l   d0,d1
        move.b  #255,(a0,d1.l)
        dbf     d3,.ist

        ; 1. Brama Podprzestrzenna w glebi kadru
        movem.l d5,-(sp)
        lea     mesh_gate_v,a0
        lea     mesh_gate_f,a1
        move.w  d5,d0
        asr.w   #1,d0
        moveq   #12,d1
        moveq   #48,d4
        moveq   #-16,d5
        move.w  #185,d6
        jsr     poly3d_render_mesh
        movem.l (sp)+,d5

        ; 2. Krazownik macierzysty TCS AETHER
        movem.l d5,-(sp)
        lea     mesh_cruiser_v,a0
        lea     mesh_cruiser_f,a1
        move.w  d5,d0
        asr.w   #3,d0
        add.w   #45,d0
        moveq   #16,d1
        moveq   #-28,d4
        moveq   #12,d5
        move.w  #140,d6
        jsr     poly3d_render_mesh
        movem.l (sp)+,d5

        ; 3. Formacja 3 mysliwcow VANGUARD w szyku bojowym V
        movem.l d5,-(sp)
        lea     mesh_vanguard_v,a0
        lea     mesh_vanguard_f,a1
        move.w  d5,d0
        asr.w   #1,d0
        add.w   #28,d0
        moveq   #12,d1
        move.w  d5,d4
        asr.w   #1,d4
        sub.w   #75,d4
        moveq   #-22,d5
        move.w  #98,d6
        jsr     poly3d_render_mesh
        movem.l (sp)+,d5

        movem.l d5,-(sp)
        lea     mesh_vanguard_v,a0
        lea     mesh_vanguard_f,a1
        move.w  d5,d0
        asr.w   #1,d0
        add.w   #28,d0
        moveq   #12,d1
        move.w  d5,d4
        asr.w   #1,d4
        sub.w   #108,d4
        moveq   #-10,d5
        move.w  #112,d6
        jsr     poly3d_render_mesh
        movem.l (sp)+,d5

        ; 4. Wrogie interceptory korsarzy nadlatujace z prawej po klatce 140
        cmp.w   #130,d5
        blt.s   .no_en
        movem.l d5,-(sp)
        lea     mesh_enemy_v,a0
        lea     mesh_enemy_f,a1
        move.w  d5,d0
        add.w   #160,d0
        moveq   #18,d1
        move.w  #220,d4
        sub.w   d5,d4
        moveq   #-18,d5
        move.w  #115,d6
        jsr     poly3d_render_mesh
        movem.l (sp)+,d5

.no_en: moveq   #24,d7
        jsr     ui_draw_letterbox

        ; Tytul gry u gory ekranu
        lea     wcb_title(pc),a2
        lea     chunky_buf+30*320+44,a3
        move.b  #94,d6
        jsr     ui_draw_str

        ; Napisy fabularne na dole kadru
        lea     wcb_sub1(pc),a2
        cmp.w   #115,d5
        blt.s   .psub
        lea     wcb_sub2(pc),a2
        cmp.w   #230,d5
        blt.s   .psub
        lea     wcb_sub3(pc),a2
.psub:  lea     chunky_buf+216*320+16,a3
        move.b  #255,d6
        jsr     ui_draw_str

        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga

        addq.l  #1,d5
        cmp.l   #345,d5
        bge.s   .idn
        cmp.l   #20,d5
        blt.w   .ilp
        move.b  kbd_last_press(pc),d0
        cmp.b   #$40,d0
        beq.s   .idn
        cmp.b   #$44,d0
        beq.s   .idn
        cmp.b   #$45,d0
        beq.s   .idn
        tst.b   mouse_lmb_click
        bne.s   .idn
        bra.w   .ilp

.idn:   move.b  #$ff,kbd_last_press
        move.b  #$ff,kbd_last_sdr
        clr.b   kbd_held_raw
        clr.b   mouse_lmb_click
        movem.l (sp)+,d0-d7/a0-a6
        rts

wcb_title: dc.b "AETHER FALCON: VANGUARD",0
        IFD LANG_PL
wcb_sub1:  dc.b "ROK 2384. KRAZOWNIK TCS AETHER.",0
wcb_sub2:  dc.b "KORSARZE BLOKUJA BRAMY SEKTORA.",0
wcb_sub3:  dc.b "ESKADRA VANGUARD RUSZA DO BOJU!",0
        ELSE
wcb_sub1:  dc.b "YEAR 2384. CARRIER TCS AETHER.",0
wcb_sub2:  dc.b "CORSAIRS BLOCKADE SECTOR GATES.",0
wcb_sub3:  dc.b "VANGUARD SQUADRON ENGAGES NOW!",0
        ENDC
        even

wc_run_briefing_room:
        movem.l d0-d7/a0-a6,-(sp)
        bsr.w   wc_load_mission_disk
        move.b  #$ff,kbd_last_press
        move.b  #$ff,kbd_last_sdr
        clr.b   kbd_held_raw
        clr.b   mouse_lmb_click

.blp:   jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals

        lea     chunky_buf,a0
        move.w  #(320*256/4)-1,d0
        move.l  #$21212121,d1
.bbg:   move.l  d1,(a0)+
        dbf     d0,.bbg

        lea     portraits_gfx,a0
        lea     chunky_buf+44*320+20,a1
        moveq   #47,d1
.bpy:   moveq   #47,d0
.bpx:   move.b  (a0)+,(a1)+
        dbf     d0,.bpx
        adda.w  #320-48,a1
        dbf     d1,.bpy

        lea     wcb_bhdr(pc),a2
        lea     chunky_buf+28*320+20,a3
        move.b  #92,d6
        jsr     ui_draw_str

        lea     wcb_bcmd1(pc),a2
        lea     chunky_buf+48*320+76,a3
        move.b  #255,d6
        jsr     ui_draw_str
        lea     wcb_bcmd2(pc),a2
        lea     chunky_buf+62*320+76,a3
        move.b  #156,d6
        jsr     ui_draw_str

        move.l  wc_m_title_ptr(pc),d0
        beq.s   .bopts
        move.l  d0,a2
        lea     chunky_buf+104*320+20,a3
        move.b  #94,d6
        jsr     ui_draw_str

        move.l  wc_m_desc_ptr(pc),a2
        lea     chunky_buf+118*320+20,a3
        move.b  #255,d6
        jsr     ui_draw_str

        move.l  wc_m_goal_ptr(pc),a2
        lea     chunky_buf+134*320+20,a3
        move.b  #124,d6
        jsr     ui_draw_str

.bopts: lea     wcb_bopt1(pc),a2
        move.b  #156,d6
        cmp.b   #1,wc_ship_class
        bne.s   .bo1
        move.b  #94,d6
.bo1:   lea     chunky_buf+158*320+20,a3
        jsr     ui_draw_str

        lea     wcb_bopt2(pc),a2
        move.b  #156,d6
        cmp.b   #2,wc_ship_class
        bne.s   .bo2
        move.b  #94,d6
.bo2:   lea     chunky_buf+172*320+20,a3
        jsr     ui_draw_str

        lea     wcb_bgo(pc),a2
        lea     chunky_buf+196*320+20,a3
        move.b  #94,d6
        jsr     ui_draw_str

        lea     wcb_bld(pc),a2
        lea     chunky_buf+212*320+20,a3
        move.b  #152,d6
        jsr     ui_draw_str

        moveq   #22,d7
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
        beq.s   .bms
        move.b  #$ff,kbd_last_press

        cmp.b   #$01,d0
        bne.s   .bk2
        move.b  #1,wc_ship_class
        jsr     audio_sfx_ui
        bra.w   .blp
.bk2:   cmp.b   #$02,d0
        bne.s   .bk3
        move.b  #2,wc_ship_class
        jsr     audio_sfx_ui
        bra.w   .blp
.bk3:   cmp.b   #$03,d0
        bne.s   .bkgo
        bsr.w   wc_load_save_disk
        bsr.w   wc_load_mission_disk
        jsr     audio_sfx_dock
        bra.w   .blp
.bkgo:  cmp.b   #$40,d0
        beq.s   .bstart
        cmp.b   #$44,d0
        beq.s   .bstart
        bra.w   .blp

.bms:   tst.b   mouse_lmb_click
        beq.w   .blp
        clr.b   mouse_lmb_click
        move.w  mouse_y(pc),d1
        cmp.w   #170,d1
        bge.s   .bm2
        move.b  #1,wc_ship_class
        jsr     audio_sfx_ui
        bra.w   .blp
.bm2:   cmp.w   #190,d1
        bge.s   .bstart
        move.b  #2,wc_ship_class
        jsr     audio_sfx_ui
        bra.w   .blp

.bstart:
        jsr     audio_sfx_thrust
        jsr     wc_setup_mission_entities
        move.b  #$ff,kbd_last_press
        move.b  #$ff,kbd_last_sdr
        clr.b   kbd_held_raw
        clr.b   mouse_lmb_click
        clr.b   mouse_lmb_prev
        clr.b   fire_held
        move.w  #160,mouse_x
        move.w  #116,mouse_y
        move.w  $dff00a,mouse_prev_xy
        clr.w   mouse_dx
        clr.w   mouse_dy
        movem.l (sp)+,d0-d7/a0-a6
        rts

wc_load_mission_disk:
        movem.l d0-d2/a0-a1,-(sp)
        move.b  wc_mission_num(pc),d0
        add.b   #"0",d0
        move.b  d0,wc_mis_path+11
        lea     wc_mis_path(pc),a0
        lea     wc_mis_buf,a1
        move.l  #1024,d0
        jsr     disk_load_file
        tst.l   d0
        beq.s   .lme
        lea     wc_mis_buf,a0
        cmp.l   #"WCMN",(a0)
        bne.s   .lme
        move.l  4(a0),d0
        add.l   #wc_mis_buf,d0
        move.l  d0,wc_m_title_ptr
        move.l  8(a0),d0
        add.l   #wc_mis_buf,d0
        move.l  d0,wc_m_desc_ptr
        move.l  12(a0),d0
        add.l   #wc_mis_buf,d0
        move.l  d0,wc_m_goal_ptr
        move.b  17(a0),wc_enemies_req
        move.b  18(a0),wc_ally_type
        move.b  19(a0),wc_obj_mode
        move.w  20(a0),wc_reward_pts
.lme:   movem.l (sp)+,d0-d2/a0-a1
        rts

wc_save_disk:
        movem.l d0-d1/a0-a1,-(sp)
        lea     wc_sav_buf,a0
        move.l  #"WCSV",(a0)+
        move.b  wc_mission_num,(a0)+
        move.b  wc_ship_class,(a0)+
        move.w  wc_kills_total,(a0)+
        move.l  wc_score,(a0)+
        lea     wc_sav_path(pc),a0
        lea     wc_sav_buf,a1
        moveq   #12,d0
        jsr     disk_save_file
        movem.l (sp)+,d0-d1/a0-a1
        rts

wc_load_save_disk:
        movem.l d0-d1/a0-a1,-(sp)
        lea     wc_sav_path(pc),a0
        lea     wc_sav_buf,a1
        moveq   #12,d0
        jsr     disk_load_file
        cmp.l   #12,d0
        bne.s   .lse
        lea     wc_sav_buf,a0
        cmp.l   #"WCSV",(a0)+
        bne.s   .lse
        move.b  (a0)+,wc_mission_num
        move.b  (a0)+,wc_ship_class
        move.w  (a0)+,wc_kills_total
        move.l  (a0)+,wc_score
.lse:   movem.l (sp)+,d0-d1/a0-a1
        rts

        IFD LANG_PL
wcb_bhdr:  dc.b "TCS AETHER // SALA ODPRAW ESKADRY",0
wcb_bcmd1: dc.b "DOWODCA: ODPRAWA TAKTYCZNA.",0
wcb_bcmd2: dc.b "WYBIERZ MASZYNE I WYLATUJ!",0
wcb_bopt1: dc.b "1. MYSLIWIEC VANGUARD (4 RAKIETY)",0
wcb_bopt2: dc.b "2. CIEZKI BOMBER (PANCERZ+, 8 RAK.)",0
wcb_bgo:   dc.b "[SPACJA / ENTER] START Z KATAPULTY",0
wcb_bld:   dc.b "3. WCZYTAJ POSTEP KAMPANII Z DYSKU",0
wc_mis_path: dc.b "assets/wc_m1_pl.bin",0
        ELSE
wcb_bhdr:  dc.b "TCS AETHER // SQUADRON BRIEFING",0
wcb_bcmd1: dc.b "COMMANDER: TACTICAL BRIEFING.",0
wcb_bcmd2: dc.b "SELECT FIGHTER AND LAUNCH!",0
wcb_bopt1: dc.b "1. VANGUARD FIGHTER (4 MISSILES)",0
wcb_bopt2: dc.b "2. HEAVY BOMBER (ARMOR+, 8 MIS.)",0
wcb_bgo:   dc.b "[SPACE / ENTER] LAUNCH FROM DECK",0
wcb_bld:   dc.b "3. LOAD CAMPAIGN PROGRESS FROM DISK",0
wc_mis_path: dc.b "assets/wc_m1_en.bin",0
        ENDC
wc_sav_path: dc.b "assets/wc_career.sav",0
        even
wc_mission_num: dc.b 1
wc_ship_class:  dc.b 1
wc_enemies_req: dc.b 3
wc_ally_type:   dc.b 0
wc_obj_mode:    dc.b 1
wc_brief_open:  dc.b 1
wc_reward_pts:  dc.w 250
wc_kills_total: dc.w 0
wc_score:       dc.l 0
wc_m_title_ptr: dc.l 0
wc_m_desc_ptr:  dc.l 0
wc_m_goal_ptr:  dc.l 0
wc_sav_buf:     ds.b 16

        section fastram_bss,bss
        even
wc_mis_buf:     ds.b 1024
        section code,code
