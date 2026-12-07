        section code,code
        even

; Zapisuje stan kampanii (32 B) do bufora w Fast RAM oraz na dysk (assets/vanguard.sav)
af_save_progress_disk:
        movem.l d0-d7/a0-a6,-(sp)
        lea     af_sav_buf,a0
        move.l  #$56475356,(a0)+        ; "VGSV"
        move.b  player_role,(a0)+
        move.b  af_sys_idx,(a0)+
        move.b  af_wpn_level,(a0)+
        clr.b   (a0)+
        move.w  af_max_shield,(a0)+
        move.w  fs2_kills,(a0)+
        move.w  af_world_seed,(a0)+
        move.w  af_liberated_cnt,(a0)+
        move.l  af_credits,(a0)+
        lea     af_sector_ctrl,a1
        move.b  (a1)+,(a0)+
        move.b  (a1)+,(a0)+
        move.b  (a1)+,(a0)+
        move.b  (a1)+,(a0)+
        move.b  (a1)+,(a0)+
        move.b  (a1)+,(a0)+
        clr.w   (a0)+
        move.b  #1,af_has_ram_save

        ; Probuj zapisac na dysk przez dos.library (AmigaDOS / FS-UAE)
        move.l  4.w,a6
        jsr     -138(a6)                ; Permit()
        move.w  #$c038,$dff09a          ; Wlacz przerwania systemowe dla handlera dysku
        lea     af_dos_name,a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        move.l  d0,a6
        tst.l   d0
        beq.s   .sv_sys

        move.l  #af_sav_path,d1
        move.l  #1006,d2                ; MODE_NEWFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d4
        beq.s   .sv_cls

        move.l  d4,d1
        move.l  #af_sav_buf,d2
        move.l  #32,d3
        jsr     -48(a6)                 ; Write()

        move.l  d4,d1
        jsr     -36(a6)                 ; Close()

.sv_cls:move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()

.sv_sys:move.w  #$3fdf,$dff09a          ; Przywroc wylaczne przejecie sprzetu poza VERTB
        move.w  #$8020,$dff09a
        move.l  4.w,a6
        jsr     -132(a6)                ; Forbid()
        move.b  #$ff,kbd_held_raw
        move.b  #1,af_sav_status
        movem.l (sp)+,d0-d7/a0-a6
        rts

; Wczytuje stan kampanii z dysku (assets/vanguard.sav) lub z bufora Fast RAM
af_load_progress_disk:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  4.w,a6
        jsr     -138(a6)                ; Permit()
        move.w  #$c038,$dff09a
        lea     af_dos_name,a1
        moveq   #0,d0
        jsr     -552(a6)
        move.l  d0,a6
        tst.l   d0
        beq.s   .ld_sys

        move.l  #af_sav_path,d1
        move.l  #1005,d2                ; MODE_OLDFILE
        jsr     -30(a6)
        move.l  d0,d4
        beq.s   .ld_cls

        move.l  d4,d1
        move.l  #af_sav_buf,d2
        move.l  #32,d3
        jsr     -42(a6)                 ; Read()
        move.l  d0,d5

        move.l  d4,d1
        jsr     -36(a6)                 ; Close()

        cmp.l   #32,d5
        bne.s   .ld_cls
        lea     af_sav_buf,a0
        cmp.l   #$56475356,(a0)
        bne.s   .ld_cls
        move.b  #1,af_has_ram_save

.ld_cls:move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)

.ld_sys:move.w  #$3fdf,$dff09a
        move.w  #$8020,$dff09a
        move.l  4.w,a6
        jsr     -132(a6)
        move.b  #$ff,kbd_held_raw

        tst.b   af_has_ram_save
        beq.s   .ld_none
        lea     af_sav_buf,a0
        cmp.l   #$56475356,(a0)+
        bne.s   .ld_none
        move.b  (a0)+,player_role
        move.b  (a0)+,af_sys_idx
        move.b  (a0)+,af_wpn_level
        addq.l  #1,a0
        move.w  (a0)+,af_max_shield
        move.w  (a0)+,fs2_kills
        move.w  (a0)+,af_world_seed
        move.w  (a0)+,af_liberated_cnt
        move.l  (a0)+,af_credits
        lea     af_sector_ctrl,a1
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.b  (a0)+,(a1)+
        move.w  af_max_shield,player_shield
        move.b  #2,af_sav_status
        bra.s   .ld_dn
.ld_none:
        move.b  #3,af_sav_status
.ld_dn: movem.l (sp)+,d0-d7/a0-a6
        rts

        section fastram_data,data
        even
af_dos_name:     dc.b "dos.library",0
af_sav_path:     dc.b "assets/vanguard.sav",0
af_has_ram_save: dc.b 0
af_sav_status:   dc.b 0
        even

        section fastram_bss,bss_p
        even
af_sav_buf:      ds.b 32
af_sky360_ptr:   ds.l 1
af_voxel_ptr:    ds.l 1
af_bg_hall_ptr:  ds.l 1
af_bg_cmd_ptr:   ds.l 1
af_bg_brief_ptr: ds.l 1

        section code,code
        even

af_load_world_assets:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  4.w,a6
        move.l  #2070592,d0              ; 81920 (sky) + 131072 (vox) + 1611840 (4x MOD)
        move.l  #$10001,d1              ; MEMF_PUBLIC | MEMF_CLEAR
        jsr     -198(a6)                ; AllocMem()
        tst.l   d0
        beq.w   .wa_dn
        move.l  d0,af_sky360_ptr
        add.l   #81920,d0
        move.l  d0,af_voxel_ptr
        add.l   #131072,d0
        move.l  d0,af_bg_hall_ptr
        add.l   #81920,d0
        move.l  d0,af_bg_cmd_ptr
        add.l   #81920,d0
        move.l  d0,af_bg_brief_ptr
        add.l   #81920,d0
        move.l  d0,af_music_ptr

        move.l  #af_dos_name,a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        tst.l   d0
        beq.w   .wa_dn
        move.l  d0,a6

        move.l  #af_sky_fn,a0
        move.l  af_sky360_ptr,a1
        move.l  #81920,d5
        bsr.w   .wa_rd

        move.l  #af_vox_fn,a0
        move.l  af_voxel_ptr,a1
        move.l  #131072,d5
        bsr.w   .wa_rd
        move.l  #af_bgh_fn,a0
        move.l  af_bg_hall_ptr,a1
        move.l  #81920,d5
        bsr.w   .wa_rd
        move.l  #af_bgc_fn,a0
        move.l  af_bg_cmd_ptr,a1
        move.l  #81920,d5
        bsr.w   .wa_rd
        move.l  #af_bgb_fn,a0
        move.l  af_bg_brief_ptr,a1
        move.l  #81920,d5
        bsr.w   .wa_rd

        move.l  af_music_ptr,a2
        moveq   #0,d6
.wa_mlp:lea     af_mod_tab(pc),a0
        move.l  (a0,d6.w*4),a0
        move.l  a2,a1
        move.l  #402960,d5
        bsr.w   .wa_rd
        adda.l  #402960,a2
        addq.w  #1,d6
        cmp.w   #4,d6
        blt.s   .wa_mlp

        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()
.wa_dn: movem.l (sp)+,d0-d7/a0-a6
        rts

.wa_rd: movem.l d1-d4/a0-a1,-(sp)
        move.l  a1,d4
        move.l  a0,d1
        move.l  #1005,d2                ; MODE_OLDFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d3
        beq.s   .wr_ex
        move.l  d3,d1
        move.l  d4,d2
        move.l  d5,d3
        move.l  d0,-(sp)
        jsr     -42(a6)                 ; Read()
        move.l  (sp)+,d1
        jsr     -36(a6)                 ; Close()
.wr_ex: movem.l (sp)+,d1-d4/a0-a1
        rts

af_sky_fn:      dc.b "assets/sky360.bin",0
af_vox_fn:      dc.b "assets/planet_voxel.bin",0
af_bgh_fn:      dc.b "assets/bg_hall.raw",0
af_bgc_fn:      dc.b "assets/bg_cmd.raw",0
af_bgb_fn:      dc.b "assets/bg_brief.raw",0
        even

af_music_ptr:   ds.l 1
af_cur_track:   dc.b 0
        even

; Przelacza utwor ProTrackera z Fast RAM do Chip RAM (0=intro, 1=pioneer, 2=battle, 3=engineer)
af_switch_music:
        movem.l d0-d3/a0-a1,-(sp)
        cmp.b   af_cur_track,d0
        beq.s   .sm_done
        move.l  af_music_ptr,d1
        beq.s   .sm_done
        move.b  d0,af_cur_track
        and.w   #3,d0
        mulu.l  #402960,d0
        move.l  d1,a0
        adda.l  d0,a0                   ; zrodlo w Fast RAM
        lea     mod_data,a1             ; cel w Chip RAM
        move.w  #$000f,$dff096          ; wycisz kanaly Paula
        move.l  #100739,d2
.sm_cp: move.l  (a0)+,(a1)+
        subq.l  #1,d2
        bpl.s   .sm_cp
        jsr     pt_init
.sm_done:
        movem.l (sp)+,d0-d3/a0-a1
        rts

af_mod_tab:     dc.l af_m0_fn,af_m1_fn,af_m2_fn,af_m3_fn
af_m0_fn:       dc.b "assets/mod_intro.mod",0
af_m1_fn:       dc.b "assets/mod_pioneer.mod",0
af_m2_fn:       dc.b "assets/mod_battle.mod",0
af_m3_fn:       dc.b "assets/mod_engineer.mod",0
        even
