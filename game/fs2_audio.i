        section code,code
fs2_audio_init:
        clr.w   fs2_sfx_timer
        move.w  #$0008,$dff096
        rts

; Czeka 2 linie rastra na zatrzasniecie rejestrow DMA AUD3 przez Paule
fs2_paula_latch_wait:
        move.b  $dff006,d0
.pw1:   cmp.b   $dff006,d0
        beq.s   .pw1
        move.b  $dff006,d0
.pw2:   cmp.b   $dff006,d0
        beq.s   .pw2
        rts

fs2_play_laser_sfx:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_laser,$d0(a6)
        move.w  #3600,$d4(a6)
        move.w  #161,$d6(a6)
        move.w  #64,$d8(a6)
        move.w  #$8008,$96(a6)
        move.w  #16,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_msl_sfx:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_msl,$d0(a6)
        move.w  #5400,$d4(a6)
        move.w  #161,$d6(a6)
        move.w  #64,$d8(a6)
        move.w  #$8008,$96(a6)
        move.w  #24,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_boom_sfx:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_boom,$d0(a6)
        move.w  #7500,$d4(a6)
        move.w  #161,$d6(a6)
        move.w  #64,$d8(a6)
        move.w  #$8008,$96(a6)
        move.w  #34,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_voice_engage:
        bra.w   fs2_play_laser_sfx

fs2_play_voice_kill:
        bra.w   fs2_play_boom_sfx

fs2_audio_tick:
        tst.w   fs2_sfx_timer
        ble.s   .au_dn
        subq.w  #1,fs2_sfx_timer
        bne.s   .au_dn
        move.w  #$0008,$dff096
        clr.w   $dff0d8
.au_dn: rts

        even
fs2_sfx_timer:  dc.w 0

        section fs2_sfx_c,data_c
        even
fs2_sfx_laser:  incbin "sfx_laser.pcm"
        even
fs2_sfx_msl:    incbin "sfx_msl.pcm"
        even
fs2_sfx_boom:   incbin "sfx_boom.pcm"
