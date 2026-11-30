; ============================================================================
; ENGINE/DISK_STREAM.I — Strumieniowy loader i zapis zasobow z dysku (dos.library)
; ============================================================================
        section code,code

; Wczytuje plik z dysku do bufora w RAM
; Wejscie: a0 = wskaznik na sciezke ASCIIZ, a1 = adres docelowy bufora, d0 = max bajtow
; Wyjscie: d0 = liczba wczytanych bajtow (0 = blad)
disk_load_file:
        movem.l d1-d7/a0-a6,-(sp)
        move.l  a0,d6                   ; path
        move.l  a1,d7                   ; dest buf
        move.l  d0,d5                   ; max len
        moveq   #0,d4                   ; bytes read

        move.l  4.w,a6
        jsr     -138(a6)                ; Permit()
        move.w  #$c038,$dff09a          ; Wlacz przerwania dla handlera dysku
        lea     ds_dos_lib(pc),a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        move.l  d0,a6
        tst.l   d0
        beq.s   .dl_sys

        move.l  d6,d1
        move.l  #1005,d2                ; MODE_OLDFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d3
        beq.s   .dl_cls_lib

        move.l  d3,d1
        move.l  d7,d2
        move.l  d5,d3
        move.l  d0,-(sp)
        jsr     -42(a6)                 ; Read()
        move.l  d0,d4
        move.l  (sp)+,d1
        jsr     -36(a6)                 ; Close()

.dl_cls_lib:
        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()

.dl_sys:
        move.w  #$3fdf,$dff09a          ; Przywroc wylaczne przejecie sprzetu poza VERTB
        move.w  #$8020,$dff09a
        move.l  4.w,a6
        jsr     -132(a6)                ; Forbid()
        move.b  #$ff,kbd_last_sdr
        move.l  d4,d0
        movem.l (sp)+,d1-d7/a0-a6
        rts

; Zapisuje bufor z RAM na dysk
; Wejscie: a0 = wskaznik na sciezke ASCIIZ, a1 = bufor zrodlowy, d0 = rozmiar w bajtach
; Wyjscie: d0 = liczba zapisanych bajtow (0 = blad)
disk_save_file:
        movem.l d1-d7/a0-a6,-(sp)
        move.l  a0,d6
        move.l  a1,d7
        move.l  d0,d5
        moveq   #0,d4

        move.l  4.w,a6
        jsr     -138(a6)
        move.w  #$c038,$dff09a
        lea     ds_dos_lib(pc),a1
        moveq   #0,d0
        jsr     -552(a6)
        move.l  d0,a6
        tst.l   d0
        beq.s   .ds_sys

        move.l  d6,d1
        move.l  #1006,d2                ; MODE_NEWFILE
        jsr     -30(a6)
        move.l  d0,d3
        beq.s   .ds_cls_lib

        move.l  d3,d1
        move.l  d7,d2
        move.l  d5,d3
        move.l  d0,-(sp)
        jsr     -48(a6)                 ; Write()
        move.l  d0,d4
        move.l  (sp)+,d1
        jsr     -36(a6)                 ; Close()

.ds_cls_lib:
        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)

.ds_sys:
        move.w  #$3fdf,$dff09a
        move.w  #$8020,$dff09a
        move.l  4.w,a6
        jsr     -132(a6)
        move.b  #$ff,kbd_last_sdr
        move.l  d4,d0
        movem.l (sp)+,d1-d7/a0-a6
        rts

ds_dos_lib: dc.b "dos.library",0
        even
