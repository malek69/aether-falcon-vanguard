; ============================================================================
; ENGINE/DISK_STREAM.I — Bezpieczny loader i zapis (z ochrona po przejeciu HW)
; ============================================================================
        section code,code

; Wczytuje plik z dysku tylko przed przejeciem sprzetu (gdy ds_sys_taken == 0)
disk_load_file:
        tst.b   ds_sys_taken
        bne.s   .dl_skip
        movem.l d1-d7/a0-a6,-(sp)
        move.l  a0,d6
        move.l  a1,d7
        move.l  d0,d5
        moveq   #0,d4

        move.l  4.w,a6
        lea     ds_dos_lib,a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        move.l  d0,a6
        tst.l   d0
        beq.s   .dl_end

        move.l  d6,d1
        move.l  #1005,d2
        jsr     -30(a6)                 ; Open()
        move.l  d0,d3
        beq.s   .dl_cls

        move.l  d3,d1
        move.l  d7,d2
        move.l  d5,d3
        move.l  d0,-(sp)
        jsr     -42(a6)                 ; Read()
        move.l  d0,d4
        move.l  (sp)+,d1
        jsr     -36(a6)                 ; Close()

.dl_cls:move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()

.dl_end:move.l  d4,d0
        movem.l (sp)+,d1-d7/a0-a6
        rts
.dl_skip:
        moveq   #0,d0
        rts

; Zapisuje stan gry do trwalego bufora w Fast RAM (oraz na dysk tylko przed przejeciem HW)
disk_save_file:
        tst.b   ds_sys_taken
        bne.s   .ds_ram_only
        movem.l d1-d7/a0-a6,-(sp)
        move.l  a0,d6
        move.l  a1,d7
        move.l  d0,d5
        moveq   #0,d4

        move.l  4.w,a6
        lea     ds_dos_lib,a1
        moveq   #0,d0
        jsr     -552(a6)
        move.l  d0,a6
        tst.l   d0
        beq.s   .ds_end

        move.l  d6,d1
        move.l  #1006,d2
        jsr     -30(a6)
        move.l  d0,d3
        beq.s   .ds_cls

        move.l  d3,d1
        move.l  d7,d2
        move.l  d5,d3
        move.l  d0,-(sp)
        jsr     -48(a6)                 ; Write()
        move.l  d0,d4
        move.l  (sp)+,d1
        jsr     -36(a6)

.ds_cls:move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)

.ds_end:move.l  d4,d0
        movem.l (sp)+,d1-d7/a0-a6
        rts
.ds_ram_only:
        move.l  d0,d0
        rts

ds_dos_lib:     dc.b "dos.library",0
ds_sys_taken:   dc.b 1
        even
