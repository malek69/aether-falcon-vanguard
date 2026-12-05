; ============================================================================
; GAME/AF_VEC_BRIEFING.I — Wektorowa Odprawa Taktyczna 3D (IPC "VECT")
; ============================================================================
        include "engine_ipc.i"
        section code,code

vec_launch_external_v130:
        movem.l d1-d7/a1-a6,-(sp)
        bsr.w   vec_ipc_validate
        tst.l   d0
        bmi.s   .vle_done
        move.l  4.w,a6
        lea     .dos_lib(pc),a1
        moveq   #0,d0
        jsr     -552(a6)
        tst.l   d0
        beq.s   .vle_done
        move.l  d0,a6
        lea     .bin_path(pc),a1
        move.l  a1,d1
        jsr     -150(a6)                ; LoadSeg("cutscenes_vec3d/VectorCutscene3D")
        move.l  d0,d7
        beq.s   .vle_cls
        lsl.l   #2,d0
        addq.l  #4,d0
        move.l  d0,a1
        move.l  vec_ipc_active_ptr(pc),a0
        jsr     (a1)
        move.l  d7,d1
        jsr     -156(a6)                ; UnLoadSeg()
.vle_cls:
        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)
.vle_done:
        move.l  vec_ipc_active_ptr(pc),a0
        moveq   #0,d0
        move.w  IPC_STATUS_OUT(a0),d0
        movem.l (sp)+,d1-d7/a1-a6
        rts

.dos_lib:   dc.b "dos.library",0
.bin_path:  dc.b "cutscenes_vec3d/VectorCutscene3D",0
        even

af_run_vector_briefing_ipc:
        movem.l d0-d7/a0-a6,-(sp)
        lea     af_vec_ipc_blk,a0
        move.l  #IPC_MAGIC_ID,IPC_MAGIC(a0)
        move.w  #IPC_MODE_HI,IPC_MODE(a0)
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),IPC_FLAGS(a0)
        clr.l   IPC_SCENE_PTR(a0)
        move.w  #900,IPC_FRAME_CNT(a0)
        clr.l   IPC_PAL_PTR(a0)
        lea     pt_music,a1
        move.l  a1,IPC_AUDIO_PTR(a0)    ; Muzyka .MOD gra dalej podczas odprawy!
        clr.w   IPC_AUDIO_TYPE(a0)
        clr.l   IPC_SCRIPT_PTR(a0)
        lea     af_briefing_msg(pc),a1
        move.l  a1,IPC_TEXTS_PTR(a0)
        move.l  vbl_tick,IPC_SEED_IN(a0)
        clr.l   IPC_PARAM_IN(a0)
        clr.w   IPC_STATUS_OUT(a0)
        clr.w   IPC_CHOICE_OUT(a0)

        ; Wlacz system AmigaOS na czas LoadSeg + VectorCutscene3D
        move.l  4.w,a6
        jsr     -138(a6)                ; Permit()
        move.w  #$c038,$dff09a

        lea     af_vec_ipc_blk,a0
        bsr.w   vec_launch_external_v130

        ; Przywroc sprzet, Copperliste ($000a8000) i wektor VBL gry Aether Falcon!
        move.l  4.w,a6
        jsr     -132(a6)                ; Forbid()
        lea     $dff000,a5
        move.w  #$7fff,$09a(a5)
        move.w  #$7fff,$09c(a5)
        move.w  #$8240,$096(a5)
        jsr     build_copper
        move.l  #$000a8000,$080(a5)
        move.w  d0,$088(a5)
        move.w  #$83cf,$096(a5)
        lea     .get_vbr(pc),a5
        jsr     -30(a6)
        move.l  d0,a0
        move.l  #vbl_irq_handler,$6c(a0)
        lea     $dff000,a5
        move.w  #$c020,$09a(a5)

        lea     aga_pal256,a0
        jsr     load_aga_256_palette
        clr.b   mouse_lmb_click
        bsr.w   fs2_wait_release

        ; Zastosuj decyzje gracza [1] ASSAULT / [2] RECON
        lea     af_vec_ipc_blk,a0
        move.w  IPC_CHOICE_OUT(a0),d0
        cmp.w   #1,d0
        bne.s   .chk_opt2
        move.b  #2,af_wpn_level
        bra.s   .vb_done
.chk_opt2:
        cmp.w   #2,d0
        bne.s   .vb_done
        move.w  #180,af_max_shield
        move.w  #180,player_shield
.vb_done:
        movem.l (sp)+,d0-d7/a0-a6
        rts

.get_vbr:
        movec   vbr,d0
        rte

        even
af_briefing_msg: dc.b "CEL: PRZECHWYCIC OKRET KORSARZY VANE",0
        even

        section fastram_bss,bss_p
        even
af_vec_ipc_blk: ds.b 64
        section code,code
