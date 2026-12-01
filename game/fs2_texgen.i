        section code,code
; ============================================================================
; WIELOKOLOROWE TEKSTURY 3D AGA 64x64 Z ILUMINATORAMI (z wydania v0.3.2.0)
; Slot 0: Tytanowy pancerz z iluminatorami (TCS Aether)
; Slot 1: Zlote ogniwa solarne i detale kadluba (Vanguard Mk-II)
; Slot 2: Czerwone oslony termiczne z iluminatorami (Korsarze Kaelena Vane)
; Slot 3: Turkusowe pierscienie plazmowe i reaktory (Okręt Flagowy / Brama)
; ============================================================================
fs2_build_ship_textures:
        movem.l d0/a0-a1,-(sp)
        lea     af_rich_textures,a0
        lea     uv_tex_bank,a1
        move.w  #4095,d0                ; 4 x 64x64 = 16384 bajty (4096 longwordow)
.cp_tx: move.l  (a0)+,(a1)+
        dbf     d0,.cp_tx
        movem.l (sp)+,d0/a0-a1
        rts

        section fastram_data,data
        even
af_rich_textures:
        incbin  "../archive_proto/data/exo_textures.bin"
        section code,code
