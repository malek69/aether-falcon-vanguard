; ============================================================================
; GAME/UI_TEXT.I — Renderer nowej czcionki 8x8 z pelnymi polskimi znakami AGA
; ============================================================================
        section code,code

; Rysuje znak d0 w (a3) kolorem d6 (nadpisuje a3 -> nastepny znak +8 px)
ui_draw_char:
        movem.l d0-d3/a0-a1,-(sp)
        and.w   #$007f,d0
        lsl.w   #3,d0
        lea     ui_font_data,a0
        add.w   d0,a0
        move.l  a3,a1
        moveq   #7,d1
.cy:    move.b  (a0)+,d2
        moveq   #7,d3
.cx:    btst    d3,d2
        beq.s   .cn
        move.b  d6,(a1)
.cn:    addq.l  #1,a1
        dbf     d3,.cx
        adda.w  #320-8,a1
        dbf     d1,.cy
        addq.l  #8,a3
        movem.l (sp)+,d0-d3/a0-a1
        rts

; Rysuje lancuch ASCIIZ (a2) w buforze chunky pod adresem (a3) kolorem d6
ui_draw_str:
        movem.l d0/a2,-(sp)
.sl:    move.b  (a2)+,d0
        beq.s   .sd
        bsr.s   ui_draw_char
        bra.s   .sl
.sd:    movem.l (sp)+,d0/a2
        rts

; Rysuje czarne kinowe pasy letterbox (wysokosc d7 u gory i u dolu ekranu)
ui_draw_letterbox:
        movem.l d0-d3/a0-a1,-(sp)
        tst.w   d7
        ble.s   .lb_end
        lea     chunky_buf,a0
        move.l  #chunky_buf+256*320,a1
        move.w  d7,d0
        mulu.w  #320,d0
        sub.l   d0,a1
        lsr.w   #2,d0
        subq.w  #1,d0
        move.l  #$e0e0e0e0,d1
.lb_lp: move.l  d1,(a0)+
        move.l  d1,(a1)+
        dbf     d0,.lb_lp
.lb_end:movem.l (sp)+,d0-d3/a0-a1
        rts

        section fastram_data,data
        even
ui_font_data:
        incbin  "../assets/font8x8.bin"
        section code,code
