        section code,code
; ============================================================================
; AETHER FALCON: VANGUARD - Wektorowy Odtwarzacz Intra Cel-Shaded (AFSC)
; ============================================================================

AF_SCN_H        equ     256

af_play_vector_intro:
        movem.l d0-d7/a0-a6,-(sp)
        lea     af_builtin_scene_intro,a4
        cmp.l   #$41465343,(a4)+        ; "AFSC"
        bne.w   .vi_done
        move.w  (a4)+,d7                ; num_acts
        ble.w   .vi_done

        ; Zachowaj oryginalne 16 kolorow (240..255) z aga_pal256 przed nadpisaniem paleta sceny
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

        move.w  #28,cine_bar_h
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
        moveq   #0,d5                   ; biezaca klatka intra

.vi_lp: move.l  d5,-(sp)
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        move.l  (sp)+,d5

        move.l  af_acts_start(pc),a4
        move.w  af_num_acts(pc),d7
        move.l  d5,-(sp)
        bsr.w   af_render_frame
        move.l  (sp)+,d5

        jsr     cine_draw_letterbox

        ; Wyrysuj napis aktu w dolnym pasie kinowym (Y=237)
        lea     af_sub_buf,a2
        lea     chunky_buf+237*320+16,a3
        jsr     exo_hud_str

        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga

        addq.l  #1,d5
        cmp.l   af_total_dur(pc),d5
        bge.s   .vi_rest

        ; Po pierwszych 25 klatkach (0.5s) pozwol pominac intro Spacja/Enter/ESC/LMB
        cmp.l   #25,d5
        blt.s   .vi_lp
        bne.s   .vi_chk
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
.vi_chk:move.b  kbd_last_press(pc),d0
        cmp.b   #$40,d0                 ; Spacja
        beq.s   .vi_rest
        cmp.b   #$44,d0                 ; Enter
        beq.s   .vi_rest
        cmp.b   #$45,d0                 ; ESC
        beq.s   .vi_rest
        tst.b   mouse_lmb_click
        bne.s   .vi_rest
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
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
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
        ; Skopiuj napis aktu do bufora z terminatorem NUL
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
        move.l  a0,d0
        swap    d0
        move.l  a2,d4
        swap    d4
        sub.w   d0,d4
        move.w  d6,d2
        sub.w   a0,d2
        muls.w  d2,d4
        divs.w  d3,d4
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
        divs.w  d3,d5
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
        divs.w  d2,d5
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
        add.w   d4,d0
        lea     chunky_buf,a3
        add.l   d0,a3
        move.b  af_tri_col(pc),d0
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

        section fastram_bss,bss
        even
af_pal_bak:      ds.l 16
af_scn_poly_tmp: ds.w 40
af_sub_buf:      ds.b 64

        section fastram_data,data
        even
af_builtin_scene_intro: incbin "../data/scene_intro.bin"
        section code,code

; ============================================================================
; Wczytuje z dysku dowolny film wektorowy AFSC (sciezka w a0) do story_buf i odtwarza
; ============================================================================
af_play_disk_cutscene:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  a0,d1
        jsr     exo_open_dos
        beq.w   .dc_end
        move.l  #1005,d2
        jsr     -30(a6)
        move.l  d0,d4
        beq.s   .dc_cls
        move.l  d4,d1
        move.l  #story_buf,d2
        move.l  #2048,d3
        jsr     -42(a6)
        move.l  d4,d1
        jsr     -36(a6)
.dc_cls:jsr     exo_close_dos
        lea     story_buf,a0
        cmp.l   #$41465343,(a0)
        bne.s   .dc_end
        bsr.w   af_play_scene_from_ptr
.dc_end:movem.l (sp)+,d0-d7/a0-a6
        rts

af_play_scene_from_ptr:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  a0,a4
        cmp.l   #$41465343,(a4)+
        bne.w   .sp_done
        move.w  (a4)+,d7
        ble.w   .sp_done
        lea     aga_pal256+240*4,a0
        lea     af_pal_bak,a1
        moveq   #15,d0
.bk2:   move.l  (a0),(a1)+
        move.l  (a4)+,(a0)+
        dbf     d0,.bk2
        lea     aga_pal256,a0
        jsr     load_aga_256_palette
        move.l  a4,af_acts_start
        move.w  d7,af_num_acts
        move.l  a4,a0
        move.w  d7,d1
        subq.w  #1,d1
        moveq   #0,d3
.sm2:   moveq   #0,d0
        move.w  (a0)+,d0
        add.l   d0,d3
        addq.l  #2,a0
        move.w  (a0)+,d0
        add.w   d0,a0
        move.w  (a0)+,d2
        subq.w  #1,d2
        blt.s   .sn2
.sp2:   moveq   #0,d0
        move.b  1(a0),d0
        addq.l  #2,a0
        lsl.w   #3,d0
        add.w   d0,a0
        dbf     d2,.sp2
.sn2:   dbf     d1,.sm2
        tst.l   d3
        ble.w   .rs2
        move.l  d3,af_total_dur
        move.w  #28,cine_bar_h
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
        moveq   #0,d5
.lp2:   move.l  d5,-(sp)
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        move.l  (sp)+,d5
        move.l  af_acts_start(pc),a4
        move.w  af_num_acts(pc),d7
        move.l  d5,-(sp)
        bsr.w   af_render_frame
        move.l  (sp)+,d5
        jsr     cine_draw_letterbox
        lea     af_sub_buf,a2
        lea     chunky_buf+237*320+16,a3
        jsr     exo_hud_str
        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga
        addq.l  #1,d5
        cmp.l   af_total_dur(pc),d5
        bge.s   .rs2
        cmp.l   #20,d5
        blt.s   .lp2
        move.b  kbd_last_press(pc),d0
        cmp.b   #$40,d0
        beq.s   .rs2
        cmp.b   #$44,d0
        beq.s   .rs2
        cmp.b   #$45,d0
        beq.s   .rs2
        tst.b   mouse_lmb_click
        bne.s   .rs2
        bra.w   .lp2
.rs2:   lea     af_pal_bak,a0
        lea     aga_pal256+240*4,a1
        moveq   #15,d0
.rl2:   move.l  (a0)+,(a1)+
        dbf     d0,.rl2
        lea     aga_pal256,a0
        jsr     load_aga_256_palette
        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
.sp_done:
        movem.l (sp)+,d0-d7/a0-a6
        rts
