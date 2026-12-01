        section code,code
; ============================================================================
; AETHER FALCON: VANGUARD - Wektorowy Odtwarzacz Przerywnikow Eon (AFSC)
; Pelna zgodnosc z silnikiem 3D AGA (-m68040), ciagla muzyka .MOD, 32-bit fill
; ============================================================================

AF_SCN_H        equ     256

af_play_vector_intro:
        lea     af_builtin_scene_intro,a0
        bra.w   af_play_scene_from_ptr

af_play_vector_jump:
        movem.l d0/a0-a1,-(sp)
        lea     af_disk_jump_path,a0
        lea     af_disk_scn_buf,a1
        move.l  #4096,d0
        jsr     disk_load_file
        movem.l (sp)+,d0/a0-a1
        lea     af_disk_scn_buf,a0
        cmp.l   #$41465343,(a0)
        beq.w   af_play_scene_from_ptr
        lea     af_builtin_scene_jump,a0
        bra.w   af_play_scene_from_ptr

; ============================================================================
; Trwaly zapis i odczyt postepu kampanii na dysk (data/vanguard.sav)
; ============================================================================
af_save_progress_disk:
        movem.l d0/a0-a1,-(sp)
        lea     af_sav_buf,a0
        move.l  #$56475356,(a0)+        ; "VGSV"
        move.b  player_role,(a0)+
        move.b  af_sys_idx,(a0)+
        move.b  af_wpn_level,(a0)+
        clr.b   (a0)+
        move.w  af_max_shield,(a0)+
        move.w  fs2_kills,(a0)+
        move.w  af_world_seed,(a0)+
        clr.w   (a0)+

        lea     af_sav_path,a0
        lea     af_sav_buf,a1
        moveq   #16,d0
        jsr     disk_save_file
        movem.l (sp)+,d0/a0-a1
        rts

af_load_progress_disk:
        movem.l d1/a0-a1,-(sp)
        lea     af_sav_path,a0
        lea     af_sav_buf,a1
        moveq   #16,d0
        jsr     disk_load_file
        cmp.l   #16,d0
        bne.s   .ld_fail
        lea     af_sav_buf,a0
        cmp.l   #$56475356,(a0)+
        bne.s   .ld_fail
        move.b  (a0)+,player_role
        move.b  (a0)+,af_sys_idx
        move.b  (a0)+,af_wpn_level
        addq.l  #1,a0
        move.w  (a0)+,af_max_shield
        move.w  (a0)+,fs2_kills
        move.w  (a0)+,af_world_seed
        moveq   #1,d0
        movem.l (sp)+,d1/a0-a1
        rts
.ld_fail:
        moveq   #0,d0
        movem.l (sp)+,d1/a0-a1
        rts

af_play_scene_from_ptr:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  a0,a4
        cmp.l   #$41465343,(a4)+        ; "AFSC"
        bne.w   .vi_done
        move.w  (a4)+,d7                ; num_acts
        ble.w   .vi_done

        ; Zachowaj kolory 240..255 z aga_pal256 przed nadpisaniem paleta sceny
        lea     aga_pal256+240*4,a0
        lea     af_pal_bak,a1
        moveq   #15,d0
.bk_lp: move.l  (a0),(a1)+
        move.l  (a4)+,(a0)+
        dbf     d0,.bk_lp
        lea     aga_pal256,a0
        jsr     load_aga_256_palette

        ; Policz calkowity czas trwania wszystkich aktow (d3)
        move.l  a4,af_acts_start
        move.w  d7,af_num_acts
        move.l  a4,a0
        move.w  d7,d1
        subq.w  #1,d1
        moveq   #0,d3
.sum_lp:
        moveq   #0,d0
        move.w  (a0)+,d0                ; dur
        add.l   d0,d3
        addq.l  #2,a0                   ; sky_top, sky_bot
        move.w  (a0)+,d0                ; sub_len
        add.w   d0,a0
        move.w  (a0)+,d2                ; num_polys
        subq.w  #1,d2
        blt.s   .sum_nx
.sum_p: moveq   #0,d0
        move.b  1(a0),d0                ; num_verts
        addq.l  #2,a0
        lsl.w   #3,d0                   ; verts_start + verts_end (8B/vert)
        add.w   d0,a0
        dbf     d2,.sum_p
.sum_nx:dbf     d1,.sum_lp
        tst.l   d3
        ble.w   .vi_rest
        move.l  d3,af_total_dur

        move.b  #$ff,kbd_held_raw
        moveq   #0,d5                   ; biezaca klatka sceny

.vi_lp: move.l  d5,-(sp)
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        move.l  (sp)+,d5

        move.l  af_acts_start,a4
        move.w  af_num_acts,d7
        move.l  d5,-(sp)
        bsr.w   af_render_frame
        move.l  (sp)+,d5

        ; Rysuj gorny i dolny pas kinowy letterbox (Y=0..25 oraz Y=228..255)
        lea     chunky_buf,a0
        move.w  #25*80-1,d0
        moveq   #0,d1
.lb_t:  move.l  d1,(a0)+
        dbf     d0,.lb_t
        lea     chunky_buf+228*320,a0
        move.w  #28*80-1,d0
.lb_b:  move.l  d1,(a0)+
        dbf     d0,.lb_b

        ; Wyrysuj napis narratora w dolnym pasie kinowym (Y=238)
        lea     af_sub_buf,a2
        lea     chunky_buf+238*320+16,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        addq.l  #1,d5
        cmp.l   af_total_dur,d5
        bge.s   .vi_rest

        ; Po pierwszych 20 klatkach pozwol pominac Spacja/Enter/ESC/LMB
        cmp.l   #20,d5
        blt.s   .vi_lp
        btst    #6,CIAAPRA
        beq.s   .vi_rest
        cmp.b   #$40,kbd_held_raw
        beq.s   .vi_rest
        cmp.b   #$44,kbd_held_raw
        beq.s   .vi_rest
        cmp.b   #$45,kbd_held_raw
        beq.s   .vi_rest
        bra.w   .vi_lp

.vi_rest:
        ; Przywroc oryginalne kolory 240..255 gry i zaladuj palete AGA
        lea     af_pal_bak,a0
        lea     aga_pal256+240*4,a1
        moveq   #15,d0
.rs_lp: move.l  (a0)+,(a1)+
        dbf     d0,.rs_lp
        lea     aga_pal256,a0
        jsr     load_aga_256_palette
        move.b  #$ff,kbd_held_raw
.vi_rel:btst    #6,CIAAPRA
        beq.s   .vi_rel
.vi_done:
        movem.l (sp)+,d0-d7/a0-a6
        rts

; Renderuje klatke o czasie d5 ze strumienia aktow a4 (d7 aktow)
af_render_frame:
.act_lp:
        moveq   #0,d6
        move.w  (a4)+,d6                ; dur
        move.w  d6,af_scn_cur_dur
        moveq   #0,d2
        move.b  (a4)+,d2                ; sky_top
        moveq   #0,d3
        move.b  (a4)+,d3                ; sky_bot
        move.w  (a4)+,d4                ; sub_len
        move.l  a4,a3                   ; sub ptr
        add.w   d4,a4
        move.w  (a4)+,d1                ; num_polys

        cmp.l   d6,d5
        blo.s   .render_act
        sub.l   d6,d5
        subq.w  #1,d1
        blt.s   .next_act
.sk_p:  moveq   #0,d0
        move.b  1(a4),d0
        addq.l  #2,a4
        lsl.w   #3,d0
        add.w   d0,a4
        dbf     d1,.sk_p
.next_act:
        subq.w  #1,d7
        bgt.s   .act_lp
        rts

.render_act:
        lea     af_sub_buf,a0
        move.w  d4,d0
        cmp.w   #50,d0
        ble.s   .sb_ok
        moveq   #50,d0
.sb_ok: subq.w  #1,d0
        blt.s   .sb_end
.sb_cp: move.b  (a3)+,(a0)+
        dbf     d0,.sb_cp
.sb_end:clr.b   (a0)

        ; Wypelnij tlo gradientem sky_top -> sky_bot
        lea     chunky_buf,a0
        sub.w   d2,d3
        moveq   #0,d6
        move.w  #AF_SCN_H-1,d0
.sky_y: move.w  d6,d4
        muls.w  d3,d4
        divs.w  #AF_SCN_H,d4
        add.w   d2,d4
        move.b  d4,d7
        lsl.w   #8,d7
        move.b  d4,d7
        move.w  d7,d4
        swap    d7
        move.w  d4,d7
        moveq   #79,d4
.sky_x: move.l  d7,(a0)+
        dbf     d4,.sky_x
        addq.w  #1,d6
        dbf     d0,.sky_y

        ; Rysuj i interpoluj wszystkie wielokaty aktu
        subq.w  #1,d1
        blt.s   .rf_end
.poly_lp:
        move.b  (a4)+,d6                ; color_idx
        moveq   #0,d7
        move.b  (a4)+,d7                ; num_verts
        lea     af_scn_poly_tmp,a0
        move.w  d7,(a0)+
        move.w  d7,d0
        lsl.w   #2,d0
        lea     (a4,d0.w),a2            ; verts_end
        subq.w  #1,d7
.v_lp:  move.w  (a4)+,d2
        move.w  (a2)+,d3
        sub.w   d2,d3
        muls.w  d5,d3
        divs.w  af_scn_cur_dur,d3
        add.w   d2,d3
        move.w  d3,(a0)+

        move.w  (a4)+,d2
        move.w  (a2)+,d3
        sub.w   d2,d3
        muls.w  d5,d3
        divs.w  af_scn_cur_dur,d3
        add.w   d2,d3
        move.w  d3,(a0)+
        dbf     d7,.v_lp
        move.l  a2,a4
        lea     af_scn_poly_tmp,a0
        bsr.s   af_aw_fill_ngon
        dbf     d1,.poly_lp
.rf_end:rts

af_aw_fill_ngon:
        movem.l d0-d7/a0-a1,-(sp)
        move.w  (a0)+,d7
        subq.w  #3,d7
        blt.s   .ng_done
        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.l  a0,a1
.ng_lp: move.w  (a1),d2
        move.w  2(a1),d3
        move.w  4(a1),d4
        move.w  6(a1),d5
        bsr.s   af_aw_fill_tri
        addq.l  #4,a1
        dbf     d7,.ng_lp
.ng_done:
        movem.l (sp)+,d0-d7/a0-a1
        rts

af_aw_fill_tri:
        movem.l d0-d7/a0-a4,-(sp)
        move.b  d6,af_tri_col
        cmp.w   d3,d1
        ble.s   .s1
        exg     d0,d2
        exg     d1,d3
.s1:    cmp.w   d5,d1
        ble.s   .s2
        exg     d0,d4
        exg     d1,d5
.s2:    cmp.w   d5,d3
        ble.s   .s3
        exg     d2,d4
        exg     d3,d5
.s3:
        swap    d0
        move.w  d1,d0
        move.l  d0,a0
        swap    d2
        move.w  d3,d2
        move.l  d2,a1
        swap    d4
        move.w  d5,d4
        move.l  d4,a2

        move.w  a0,d6
        move.w  a2,d7
        cmp.w   d7,d6
        beq.w   .tr_end

        tst.w   d6
        bge.s   .ymin_ok
        moveq   #0,d6
.ymin_ok:
        cmp.w   #AF_SCN_H-1,d7
        ble.s   .ymax_ok
        move.w  #AF_SCN_H-1,d7
.ymax_ok:
        cmp.w   d7,d6
        bgt.w   .tr_end

.ylp:   move.w  a2,d3
        sub.w   a0,d3
        beq.w   .nxt_y
        move.l  a0,d0
        swap    d0
        move.l  a2,d4
        swap    d4
        sub.w   d0,d4
        move.w  d6,d2
        sub.w   a0,d2
        muls.w  d2,d4
        ext.l   d3
        divs.l  d3,d4
        add.w   d0,d4

        move.w  a1,d3
        cmp.w   d3,d6
        bge.s   .bot_h

        sub.w   a0,d3
        beq.s   .xb_eq0
        move.l  a1,d5
        swap    d5
        sub.w   d0,d5
        muls.w  d2,d5
        ext.l   d3
        divs.l  d3,d5
        add.w   d0,d5
        bra.s   .span
.xb_eq0:move.w  d0,d5
        bra.s   .span

.bot_h: move.w  a2,d2
        sub.w   d3,d2
        beq.s   .xb_eq1
        move.l  a1,d0
        swap    d0
        move.l  a2,d5
        swap    d5
        sub.w   d0,d5
        move.w  d6,d1
        sub.w   d3,d1
        muls.w  d1,d5
        ext.l   d2
        divs.l  d2,d5
        add.w   d0,d5
        bra.s   .span
.xb_eq1:move.l  a1,d5
        swap    d5

.span:  cmp.w   d5,d4
        ble.s   .ord
        exg     d4,d5
.ord:   tst.w   d4
        bge.s   .cl_l
        moveq   #0,d4
.cl_l:  cmp.w   #319,d5
        ble.s   .cl_r
        move.w  #319,d5
.cl_r:  sub.w   d4,d5
        blt.s   .nxt_y
        move.w  d6,d0
        mulu.w  #320,d0
        ext.l   d4
        add.l   d4,d0
        lea     chunky_buf,a3
        add.l   d0,a3
        move.b  af_tri_col,d0
        move.b  d0,d1
        lsl.w   #8,d0
        move.b  d1,d0
        move.w  d0,d1
        swap    d0
        move.w  d1,d0
        addq.w  #1,d5
        move.w  d5,d1
        lsr.w   #2,d1
        subq.w  #1,d1
        blt.s   .hrem
.hl4:   move.l  d0,(a3)+
        dbf     d1,.hl4
.hrem:  and.w   #3,d5
        subq.w  #1,d5
        blt.s   .nxt_y
.hlp:   move.b  d0,(a3)+
        dbf     d5,.hlp
.nxt_y: addq.w  #1,d6
        cmp.w   d7,d6
        ble.w   .ylp
.tr_end:movem.l (sp)+,d0-d7/a0-a4
        rts

af_tri_col:     dc.b 0
        even
af_acts_start:  dc.l 0
af_total_dur:   dc.l 0
af_num_acts:    dc.w 0
af_scn_cur_dur: dc.w 0

        section fastram_bss,bss_p
        even
af_pal_bak:      ds.l 16
af_scn_poly_tmp: ds.w 40
af_sub_buf:      ds.b 64

        section fastram_data,data
        even
        IFD LANG_PL
af_builtin_scene_intro: incbin "../archive_proto/data/scene_intro.bin"
        even
af_builtin_scene_jump:  incbin "../assets/af_jump_gate_pl.bin"
        ELSE
af_builtin_scene_intro: incbin "../archive_proto/data/scene_intro.bin"
        even
af_builtin_scene_jump:  incbin "../assets/af_jump_gate_en.bin"
        ENDC
        section code,code
        even


        section fastram_bss,bss_p
        even
af_disk_scn_buf: ds.b 4096
af_sav_buf:      ds.b 32

        section fastram_data,data
        even
af_sav_path:     dc.b "data/vanguard.sav",0
        IFD LANG_PL
af_disk_jump_path: dc.b "data/af_jump_gate_pl.bin",0
        ELSE
af_disk_jump_path: dc.b "data/af_jump_gate_en.bin",0
        ENDC
        section code,code
        even
