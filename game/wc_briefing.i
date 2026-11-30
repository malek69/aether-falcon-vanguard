; ============================================================================
; GAME/WC_BRIEFING.I — Pelny Prolog Fabularny 3D + Sala Odpraw z Postaciami
; ============================================================================
        section code,code

wc_play_intro_3d:
        movem.l d0-d7/a0-a6,-(sp)
        move.b  #$ff,kbd_last_press
        move.b  #$ff,kbd_last_sdr
        clr.b   kbd_held_raw
        clr.b   mouse_lmb_click
        moveq   #0,d5

.ilp:   move.l  d5,-(sp)
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        move.l  (sp)+,d5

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

        ; 1. Brama Podprzestrzenna Solis-0
        movem.l d5,-(sp)
        lea     mesh_gate_v,a0
        lea     mesh_gate_f,a1
        move.w  d5,d0
        asr.w   #1,d0
        moveq   #12,d1
        moveq   #52,d4
        moveq   #-16,d5
        move.w  #185,d6
        jsr     poly3d_render_mesh
        movem.l (sp)+,d5

        ; 2. Krazownik macierzysty TCS AETHER z 40 000 kolonistow
        movem.l d5,-(sp)
        lea     mesh_cruiser_v,a0
        lea     mesh_cruiser_f,a1
        move.w  d5,d0
        asr.w   #3,d0
        add.w   #45,d0
        moveq   #16,d1
        moveq   #-28,d4
        moveq   #10,d5
        move.w  #140,d6
        jsr     poly3d_render_mesh
        movem.l (sp)+,d5

        ; 3. Eskadra VANGUARD w locie patrolowym
        movem.l d5,-(sp)
        lea     mesh_vanguard_v,a0
        lea     mesh_vanguard_f,a1
        move.w  d5,d0
        asr.w   #1,d0
        add.w   #28,d0
        moveq   #12,d1
        move.w  d5,d4
        asr.w   #1,d4
        sub.w   #85,d4
        moveq   #-22,d5
        move.w  #100,d6
        jsr     poly3d_render_mesh
        movem.l (sp)+,d5

        ; 4. Korsarze Kaelena Vane'a po klatce 220
        cmp.w   #220,d5
        blt.s   .no_en
        movem.l d5,-(sp)
        lea     mesh_enemy_v,a0
        lea     mesh_enemy_f,a1
        move.w  d5,d0
        add.w   #160,d0
        moveq   #18,d1
        move.w  #310,d4
        sub.w   d5,d4
        moveq   #-18,d5
        move.w  #115,d6
        jsr     poly3d_render_mesh
        movem.l (sp)+,d5

.no_en: moveq   #24,d7
        jsr     ui_draw_letterbox

        lea     wcb_title(pc),a2
        lea     chunky_buf+28*320+44,a3
        move.b  #94,d6
        jsr     ui_draw_str

        ; 4-aktowy prolog fabularny (2 linie tekstu na akt, max 35 znakow/wiersz)
        lea     wcb_s1a(pc),a2
        lea     wcb_s1b(pc),a4
        cmp.w   #125,d5
        blt.s   .psub
        lea     wcb_s2a(pc),a2
        lea     wcb_s2b(pc),a4
        cmp.w   #250,d5
        blt.s   .psub
        lea     wcb_s3a(pc),a2
        lea     wcb_s3b(pc),a4
        cmp.w   #375,d5
        blt.s   .psub
        lea     wcb_s4a(pc),a2
        lea     wcb_s4b(pc),a4

.psub:  lea     chunky_buf+204*320+16,a3
        move.b  #255,d6
        jsr     ui_draw_str
        move.l  a4,a2
        lea     chunky_buf+218*320+16,a3
        move.b  #156,d6
        jsr     ui_draw_str

        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga

        addq.l  #1,d5
        cmp.l   #500,d5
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
wcb_s1a:   dc.b "ROK 2384. SEKTOR SOLIS ODCIETY.",0
wcb_s1b:   dc.b "TCS AETHER WIEZIE 40 000 LUDZI.",0
wcb_s2a:   dc.b "RENEGAT KAELEN VANE ZAJAL BRAMY",0
wcb_s2b:   dc.b "I POLUJE NA KONWOJE Z AETHEREM.",0
wcb_s3a:   dc.b "KMD. ELENA VANCE WZYWA ESKADRE",0
wcb_s3b:   dc.b "VANGUARD DO OBRONY OSTATNIEJ BAZY.",0
wcb_s4a:   dc.b "ALARM BOJOWY! RADAR WYKRYL WROGA!",0
wcb_s4b:   dc.b "PILOCI DO MASZYN! [SPACJA = DALEJ]",0
        ELSE
wcb_s1a:   dc.b "YEAR 2384. SOLIS SECTOR CUT OFF.",0
wcb_s1b:   dc.b "TCS AETHER CARRIES 40,000 SOULS.",0
wcb_s2a:   dc.b "RENEGADE KAELEN VANE TOOK GATES",0
wcb_s2b:   dc.b "AND HUNTS EVERY AETHER CONVOY.",0
wcb_s3a:   dc.b "CDR. ELENA VANCE RALLIES VANGUARD",0
wcb_s3b:   dc.b "SQUADRON TO DEFEND OUR LAST HOPE.",0
wcb_s4a:   dc.b "RED ALERT! ENEMY SIGNATURES NEAR!",0
wcb_s4b:   dc.b "SCRAMBLE PILOTS! [SPACE = NEXT]",0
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

        ; Portret Kmd. Eleny Vance po lewej (X=20, Y=42)
        lea     portraits_gfx+2304,a0
        lea     chunky_buf+42*320+20,a1
        moveq   #47,d1
.bpy:   moveq   #47,d0
.bpx:   move.b  (a0)+,(a1)+
        dbf     d0,.bpx
        adda.w  #320-48,a1
        dbf     d1,.bpy

        lea     wcb_bhdr(pc),a2
        lea     chunky_buf+26*320+20,a3
        move.b  #92,d6
        jsr     ui_draw_str

        ; Dialog fabularny Dowodcy + Skrzydlowego
        lea     wcb_bcmd1(pc),a2
        lea     chunky_buf+44*320+76,a3
        move.b  #94,d6
        jsr     ui_draw_str
        lea     wcb_bcmd2(pc),a2
        lea     chunky_buf+58*320+76,a3
        move.b  #255,d6
        jsr     ui_draw_str
        lea     wcb_bcmd3(pc),a2
        lea     chunky_buf+72*320+76,a3
        move.b  #156,d6
        jsr     ui_draw_str

        ; Meldunek taktyczny z dysku
        move.l  wc_m_title_ptr(pc),d0
        beq.s   .bopts
        move.l  d0,a2
        lea     chunky_buf+100*320+20,a3
        move.b  #94,d6
        jsr     ui_draw_str

        move.l  wc_m_desc_ptr(pc),a2
        lea     chunky_buf+114*320+20,a3
        move.b  #255,d6
        jsr     ui_draw_str

        move.l  wc_m_goal_ptr(pc),a2
        lea     chunky_buf+128*320+20,a3
        move.b  #124,d6
        jsr     ui_draw_str

.bopts: lea     wcb_bopt1(pc),a2
        move.b  #156,d6
        cmp.b   #1,wc_ship_class
        bne.s   .bo1
        move.b  #94,d6
.bo1:   lea     chunky_buf+152*320+20,a3
        jsr     ui_draw_str

        lea     wcb_bopt2(pc),a2
        move.b  #156,d6
        cmp.b   #2,wc_ship_class
        bne.s   .bo2
        move.b  #94,d6
.bo2:   lea     chunky_buf+166*320+20,a3
        jsr     ui_draw_str

        lea     wcb_bgo(pc),a2
        lea     chunky_buf+190*320+20,a3
        move.b  #94,d6
        jsr     ui_draw_str

        lea     wcb_bld(pc),a2
        lea     chunky_buf+208*320+20,a3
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
        cmp.w   #164,d1
        bge.s   .bm2
        move.b  #1,wc_ship_class
        jsr     audio_sfx_ui
        bra.w   .blp
.bm2:   cmp.w   #184,d1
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
        movem.l d0-d1/a0,-(sp)
        moveq   #0,d0
        move.b  wc_mission_num(pc),d0
        subq.w  #1,d0
        bge.s   .m0
        moveq   #0,d0
.m0:    cmp.w   #5,d0
        ble.s   .m1
        moveq   #5,d0
.m1:    mulu.w  #18,d0
        lea     wc_rom_missions(pc),a0
        add.l   d0,a0
        move.l  (a0)+,wc_m_title_ptr
        move.l  (a0)+,wc_m_desc_ptr
        move.l  (a0)+,wc_m_goal_ptr
        move.b  (a0)+,wc_enemies_req
        move.b  (a0)+,wc_ally_type
        move.b  (a0)+,wc_obj_mode
        addq.l  #1,a0
        move.w  (a0)+,wc_reward_pts
        movem.l (sp)+,d0-d1/a0
        rts

        even
wc_rom_missions:
        dc.l wcm1_t, wcm1_d, wcm1_g
        dc.b 3, 0, 1, 0
        dc.w 250
        dc.l wcm2_t, wcm2_d, wcm2_g
        dc.b 4, 1, 1, 0
        dc.w 400
        dc.l wcm3_t, wcm3_d, wcm3_g
        dc.b 3, 0, 2, 0
        dc.w 550
        dc.l wcm4_t, wcm4_d, wcm4_g
        dc.b 5, 1, 1, 0
        dc.w 750
        dc.l wcm5_t, wcm5_d, wcm5_g
        dc.b 4, 2, 1, 0
        dc.w 1000
        dc.l wcm6_t, wcm6_d, wcm6_g
        dc.b 6, 2, 1, 0
        dc.w 1500

        IFD LANG_PL
wcm1_t: dc.b "MISJA 1: PATROL PASA SOLIS",0
wcm1_d: dc.b "ZWIADOWCY PIRATOW ATAKUJA STACJE.",0
wcm1_g: dc.b "CEL: ZESTRZEL 3 WROGIE MYSLIWCE",0
wcm2_t: dc.b "MISJA 2: ESKORTA KONWOJU CERES",0
wcm2_d: dc.b "KONWOJ CERES WIEZIE OGNIWA AETHERU.",0
wcm2_g: dc.b "CEL: ZNISZCZ 4 MYSLIWCE PIRATOW",0
wcm3_t: dc.b "MISJA 3: BRAMA SKOKOWA KHARAK",0
wcm3_d: dc.b "OCZYSC BRAME SKOKOWA I SKOCZ [G].",0
wcm3_g: dc.b "CEL: ZESTRZEL 3 PIRATOW I SKOCZ [G]",0
wcm4_t: dc.b "MISJA 4: ZASADZKA W VESPERS",0
wcm4_d: dc.b "ESKADRA PIRATOW BLOKUJE SZLAK.",0
wcm4_g: dc.b "CEL: ZNISZCZ 5 MYSLIWCOW KORSARZY",0
wcm5_t: dc.b "MISJA 5: KRAZOWNIK BLOODCLAW",0
wcm5_d: dc.b "KRAZOWNIK WROGA PRZELAMUJE LINIE.",0
wcm5_g: dc.b "CEL: ZNISZCZ ESKORTE WROGA (4)",0
wcm6_t: dc.b "MISJA 6: BITWA O TARTARUS",0
wcm6_d: dc.b "FINALNA BITWA O SEKTOR SOLIS!",0
wcm6_g: dc.b "CEL: ROZBIJ ARMADE WROGA (6 CELOW)",0
        ELSE
wcm1_t: dc.b "MISSION 1: SOLIS BELT PATROL",0
wcm1_d: dc.b "CORSAIR SCOUTS ATTACKING STATION.",0
wcm1_g: dc.b "GOAL: DESTROY 3 ENEMY INTERCEPTORS",0
wcm2_t: dc.b "MISSION 2: CONVOY CERES ESCORT",0
wcm2_d: dc.b "CONVOY CERES CARRIES AETHER CELLS.",0
wcm2_g: dc.b "GOAL: DESTROY 4 RAIDING FIGHTERS",0
wcm3_t: dc.b "MISSION 3: KHARAK JUMP GATE",0
wcm3_d: dc.b "CLEAR JUMP GATE AND JUMP [G].",0
wcm3_g: dc.b "GOAL: DESTROY 3 PIRATES & JUMP [G]",0
wcm4_t: dc.b "MISSION 4: VESPERS AMBUSH",0
wcm4_d: dc.b "HEAVY SQUADRON BLOCKS SUPPLY LINE.",0
wcm4_g: dc.b "GOAL: DESTROY 5 CORSAIR FIGHTERS",0
wcm5_t: dc.b "MISSION 5: CRUISER BLOODCLAW",0
wcm5_d: dc.b "ENEMY CRUISER BREAKING PERIMETER.",0
wcm5_g: dc.b "GOAL: DESTROY ENEMY ESCORT (4)",0
wcm6_t: dc.b "MISSION 6: BATTLE OF TARTARUS",0
wcm6_d: dc.b "FINAL BATTLE FOR SOLIS SECTOR!",0
wcm6_g: dc.b "GOAL: CRUSH ENEMY ARMADA (6 TARGETS)",0
        ENDC
        even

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
wcb_bhdr:  dc.b "TCS AETHER // SALA ODPRAW VANGUARD",0
wcb_bcmd1: dc.b "KMD. VANCE: ZOSTALISMY SAMI.",0
wcb_bcmd2: dc.b "VANE ATAKUJE NASZ REAKTOR.",0
wcb_bcmd3: dc.b "JASTRZAB: LECIMY Z TOBA!",0
wcb_bopt1: dc.b "1. MYSLIWIEC VANGUARD (4 RAKIETY)",0
wcb_bopt2: dc.b "2. CIEZKI BOMBER (PANCERZ+, 8 RAK.)",0
wcb_bgo:   dc.b "[SPACJA / ENTER] START Z KATAPULTY",0
wcb_bld:   dc.b "3. WCZYTAJ POSTEP KAMPANII Z DYSKU",0
wc_mis_path: dc.b "assets/wc_m1_pl.bin",0
        ELSE
wcb_bhdr:  dc.b "TCS AETHER // VANGUARD BRIEFING",0
wcb_bcmd1: dc.b "CDR. VANCE: WE ARE ALL ALONE NOW.",0
wcb_bcmd2:   dc.b "VANE IS STRIKING OUR MAIN REACTOR.",0
wcb_bcmd3: dc.b "HAWK: I HAVE YOUR WING, LEADER!",0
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
