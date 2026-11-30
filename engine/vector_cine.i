; ============================================================================
; ENGINE/VECTOR_CINE.I — Strumieniowy odtwarzacz filmow wektorowych AFSC z dysku
; ============================================================================
        section code,code

; Wejscie: a0 = sciezka ASCIIZ do pliku AFSC na dysku (np. "assets/cine_intro_pl.bin")
vcine_play_from_disk:
        movem.l d0-d7/a0-a6,-(sp)
        lea     vcine_stream_buf,a1
        move.l  #16384,d0
        jsr     disk_load_file
        tst.l   d0
        beq.w   .vc_exit

        lea     vcine_stream_buf,a4
        cmp.l   #$41465343,(a4)+        ; "AFSC"
        bne.w   .vc_exit
        move.w  (a4)+,d7                ; liczba aktow
        ble.w   .vc_exit

        ; Zachowaj kolory 240..255 palety gry i zaladuj 16 kolorow kinowych sceny
        lea     aga_pal256+240*4,a0
        lea     vc_pal_backup,a1
        moveq   #15,d0
.bk_lp: move.l  (a0),(a1)+
        move.l  (a4)+,(a0)+
        dbf     d0,.bk_lp
        lea     aga_pal256,a0
        jsr     load_aga_256_palette

        move.l  a4,vc_acts_ptr
        move.w  d7,vc_acts_cnt

        ; Oblicz sume klatek wszystkich aktow
        move.l  a4,a0
        move.w  d7,d1
        subq.w  #1,d1
        moveq   #0,d3
.sm_lp: moveq   #0,d0
        move.w  (a0)+,d0
        add.l   d0,d3
        addq.l  #2,a0
        move.w  (a0)+,d0
        add.w   d0,a0
        move.w  (a0)+,d2
        subq.w  #1,d2
        blt.s   .sm_nx
.sm_p:  moveq   #0,d0
        move.b  1(a0),d0
        addq.l  #2,a0
        lsl.w   #3,d0
        add.w   d0,a0
        dbf     d2,.sm_p
.sm_nx: dbf     d1,.sm_lp
        tst.l   d3
        ble.w   .vc_restore
        move.l  d3,vc_total_frames

        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
        moveq   #0,d5                   ; klatka 0..vc_total_frames-1

.vc_lp: move.l  d5,-(sp)
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        move.l  (sp)+,d5

        move.l  vc_acts_ptr(pc),a4
        move.w  vc_acts_cnt(pc),d7
        move.l  d5,-(sp)
        bsr.w   vc_render_act_frame
        move.l  (sp)+,d5

        moveq   #24,d7
        jsr     ui_draw_letterbox

        lea     vc_sub_line,a2
        lea     chunky_buf+216*320+16,a3
        move.b  #255,d6
        jsr     ui_draw_str

        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga

        addq.l  #1,d5
        cmp.l   vc_total_frames(pc),d5
        bge.s   .vc_restore

        cmp.l   #24,d5
        blt.s   .vc_lp
        move.b  kbd_last_press(pc),d0
        cmp.b   #$40,d0                 ; Spacja
        beq.s   .vc_restore
        cmp.b   #$44,d0                 ; Enter
        beq.s   .vc_restore
        cmp.b   #$45,d0                 ; ESC
        beq.s   .vc_restore
        tst.b   mouse_lmb_click
        bne.s   .vc_restore
        bra.w   .vc_lp

.vc_restore:
        lea     vc_pal_backup,a0
        lea     aga_pal256+240*4,a1
        moveq   #15,d0
.rs_lp: move.l  (a0)+,(a1)+
        dbf     d0,.rs_lp
        lea     aga_pal256,a0
        jsr     load_aga_256_palette
        move.b  #$ff,kbd_last_press
        move.b  #$ff,kbd_last_sdr
        clr.b   kbd_held_raw
        clr.b   mouse_lmb_click

.vc_exit:
        movem.l (sp)+,d0-d7/a0-a6
        rts

vc_render_act_frame:
.al:    moveq   #0,d6
        move.w  (a4)+,d6
        move.w  d6,vc_cur_dur
        moveq   #0,d2
        move.b  (a4)+,d2
        moveq   #0,d3
        move.b  (a4)+,d3
        move.w  (a4)+,d4
        move.l  a4,a3
        add.w   d4,a4
        move.w  (a4)+,d1

        cmp.l   d6,d5
        blo.s   .do_act
        sub.l   d6,d5
        subq.w  #1,d1
        blt.s   .nx_a
.sk_p:  moveq   #0,d0
        move.b  1(a4),d0
        addq.l  #2,a4
        lsl.w   #3,d0
        add.w   d0,a4
        dbf     d1,.sk_p
.nx_a:  subq.w  #1,d7
        bgt.s   .al
        rts

.do_act:
        lea     vc_sub_line,a0
        move.w  d4,d0
        cmp.w   #37,d0
        ble.s   .sb1
        moveq   #37,d0
.sb1:   subq.w  #1,d0
        blt.s   .sb2
.sbc:   move.b  (a3)+,(a0)+
        dbf     d0,.sbc
.sb2:   clr.b   (a0)

        lea     chunky_buf,a0
        sub.w   d2,d3
        moveq   #0,d6
        move.w  #255,d0
.sky_y: move.w  d6,d4
        muls.w  d3,d4
        divs.w  #256,d4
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

        subq.w  #1,d1
        blt.s   .rf_dn
.pl_lp: move.b  (a4)+,d6
        moveq   #0,d7
        move.b  (a4)+,d7
        lea     vc_poly_pts,a0
        move.w  d7,(a0)+
        move.w  d7,d0
        lsl.w   #2,d0
        lea     (a4,d0.w),a2
        subq.w  #1,d7
.vlp:   move.w  (a4)+,d2
        move.w  (a2)+,d3
        sub.w   d2,d3
        muls.w  d5,d3
        divs.w  vc_cur_dur,d3
        add.w   d2,d3
        move.w  d3,(a0)+

        move.w  (a4)+,d2
        move.w  (a2)+,d3
        sub.w   d2,d3
        muls.w  d5,d3
        divs.w  vc_cur_dur,d3
        add.w   d2,d3
        move.w  d3,(a0)+
        dbf     d7,.vlp
        move.l  a2,a4
        lea     vc_poly_pts,a0
        bsr.s   vc_fill_ngon
        dbf     d1,.pl_lp
.rf_dn: rts

vc_fill_ngon:
        movem.l d0-d7/a0-a1,-(sp)
        move.w  (a0)+,d7
        subq.w  #3,d7
        blt.s   .nd
        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.l  a0,a1
.nl:    move.w  (a1),d2
        move.w  2(a1),d3
        move.w  4(a1),d4
        move.w  6(a1),d5
        bsr.s   vc_fill_tri
        addq.l  #4,a1
        dbf     d7,.nl
.nd:    movem.l (sp)+,d0-d7/a0-a1
        rts

vc_fill_tri:
        movem.l d0-d7/a0-a4,-(sp)
        move.b  d6,vc_tri_c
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
.s3:    swap    d0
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
        beq.w   .te
        tst.w   d6
        bge.s   .y0
        moveq   #0,d6
.y0:    cmp.w   #255,d7
        ble.s   .y1
        move.w  #255,d7
.y1:    cmp.w   d7,d6
        bgt.w   .te
.yl:    move.w  a2,d3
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
        bge.s   .bh
        sub.w   a0,d3
        beq.s   .x0
        move.l  a1,d5
        swap    d5
        sub.w   d0,d5
        muls.w  d2,d5
        divs.w  d3,d5
        add.w   d0,d5
        bra.s   .sp
.x0:    move.w  d0,d5
        bra.s   .sp
.bh:    move.w  a2,d2
        sub.w   d3,d2
        beq.s   .x1
        move.l  a1,d0
        swap    d0
        move.l  a2,d5
        swap    d5
        sub.w   d0,d5
        move.w  d6,d1
        sub.w   a1,d1
        muls.w  d1,d5
        divs.w  d2,d5
        add.w   d0,d5
        bra.s   .sp
.x1:    move.l  a1,d5
        swap    d5
.sp:    cmp.w   d5,d4
        ble.s   .xo
        exg     d4,d5
.xo:    tst.w   d4
        bge.s   .xl
        moveq   #0,d4
.xl:    cmp.w   #319,d5
        ble.s   .xr
        move.w  #319,d5
.xr:    sub.w   d4,d5
        blt.s   .yn
        lea     chunky_buf,a3
        move.w  d6,d0
        mulu.w  #320,d0
        add.w   d4,d0
        add.l   d0,a3
        move.b  vc_tri_c(pc),d1
.fl:    move.b  d1,(a3)+
        dbf     d5,.fl
.yn:    addq.w  #1,d6
        cmp.w   d7,d6
        ble.w   .yl
.te:    movem.l (sp)+,d0-d7/a0-a4
        rts

        even
vc_acts_ptr:     dc.l 0
vc_total_frames: dc.l 0
vc_acts_cnt:     dc.w 0
vc_cur_dur:      dc.w 1
vc_tri_c:        dc.b 0,0
vc_pal_backup:   ds.l 16
vc_poly_pts:     ds.w 34
vc_sub_line:     ds.b 48

        section fastram_bss,bss
        even
vcine_stream_buf: ds.b 16384
        section code,code
