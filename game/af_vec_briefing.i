; ============================================================================
; GAME/AF_VEC_BRIEFING.I — Wektorowy Silnik Kinowy i Odprawa 3D (IPC "VECT")
; ============================================================================
        include "engine_ipc.i"
        section code,code

VEC_HUD_TOP_OFF     equ 532     ; max 32 znaki + 0
VEC_HUD_B1_OFF      equ 565     ; max 29 znakow + 0
VEC_HUD_B2_OFF      equ 595     ; max 37 znakow + 0
VEC_HUD_B3_OFF      equ 633     ; max 30 znakow + 0

af_copy_vec_mesh_to_active:
        movem.l d1-d7/a0-a4,-(sp)
        move.l  a1,d1
        beq.w   .cvm_done
        move.l  #1005,d2
        jsr     -30(a6)
        move.l  d0,d6
        beq.w   .cvm_done

        lea     .dst_path(pc),a0
        move.l  a0,d1
        move.l  #1006,d2
        jsr     -30(a6)
        move.l  d0,d7
        beq.s   .cvm_close_src

.cvm_loop:
        move.l  d6,d1
        lea     af_vec_copy_buf,a0
        move.l  a0,d2
        move.l  #1024,d3
        jsr     -42(a6)
        move.l  d0,d5
        ble.s   .cvm_close_both
        move.l  d7,d1
        lea     af_vec_copy_buf,a0
        move.l  a0,d2
        move.l  d5,d3
        jsr     -48(a6)
        bra.s   .cvm_loop

.cvm_close_both:
        move.l  d7,d1
        jsr     -36(a6)
.cvm_close_src:
        move.l  d6,d1
        jsr     -36(a6)
.cvm_done:
        movem.l (sp)+,d1-d7/a0-a4
        rts

.dst_path:  dc.b "cutscenes_vec3d/scene_mesh.vec",0
        even

af_patch_vec_hud_strings:
        movem.l d0-d1/a0-a3,-(sp)
        ; 1. Wylacz dodatkowy szescian ether_core_mesh oraz zsynchronizuj swap_buffers przed wait_vbl
        move.l  #$4e714e71,190(a1)
        move.l  #$61001b86,354(a1)      ; najpierw swap_buffers (bezpieczne w srodku ramki)
        move.l  #$61000616,358(a1)      ; potem wait_vbl (synchronizacja z wygaszaniem pionowym)

        ; 2. Wgraj spojna z gra palete AGA (turkusowy HUD + miedziano-zlote kadluby)
        lea     af_vec_game_pal(pc),a0
        lea     2052(a1),a3
        moveq   #15,d0
.cp_pal:move.l  (a0)+,(a3)+
        dbf     d0,.cp_pal

        move.l  af_vec_tunnel_z,d0
        beq.s   .no_tun_mode
        move.w  #$0000,246(a1)
        move.w  #$0000,250(a1)
        move.w  d0,254(a1)
        move.w  #$4e71,374(a1)
        move.l  #$4e714e71,376(a1)
        move.w  #$4e71,380(a1)
        move.l  #$4e714e71,382(a1)
        move.w  #$5c79,386(a1)
.no_tun_mode:

        ; 3. Zaktualizuj pasy kinowe w Hunk 1 (Copperlist -> gleboka czern + turkus HUD)
        move.l  -4(a1),d0               ; BPTR do Hunk 1
        beq.s   .no_h1
        lsl.l   #2,d0
        addq.l  #4,d0
        move.l  d0,a3
        move.w  #$0023,138(a3)          ; gorny pas kinowy: ciemny turkus kokpitu
        move.w  #$0045,146(a3)          ; linia ramki HUD: turkus
        move.w  #$0000,154(a3)          ; tlo kosmosu: czysta czern (zero fioletu!)
        move.w  #$0000,162(a3)
        move.w  #$0000,170(a3)
        move.w  #$0000,178(a3)
        move.w  #$0000,186(a3)
        move.w  #$0045,198(a3)          ; dolna linia ramki HUD: turkus
        move.w  #$0023,206(a3)          ; dolny pas kinowy: ciemny turkus kokpitu
.no_h1:
        move.l  a2,d0
        beq.s   .pvs_done

        move.l  0(a2),a0
        lea     VEC_HUD_TOP_OFF(a1),a3
        moveq   #31,d0
        bsr.s   .copy_str

        move.l  4(a2),a0
        lea     VEC_HUD_B1_OFF(a1),a3
        moveq   #28,d0
        bsr.s   .copy_str

        move.l  8(a2),a0
        lea     VEC_HUD_B2_OFF(a1),a3
        moveq   #36,d0
        bsr.s   .copy_str

        move.l  12(a2),a0
        lea     VEC_HUD_B3_OFF(a1),a3
        moveq   #29,d0
        bsr.s   .copy_str

.pvs_done:
        movem.l (sp)+,d0-d1/a0-a3
        rts

.copy_str:
        move.l  a0,d1
        beq.s   .cs_zero
.cs_lp: move.b  (a0)+,d1
        beq.s   .cs_pad
        move.b  d1,(a3)+
        dbf     d0,.cs_lp
        clr.b   (a3)
        rts
.cs_pad:
        clr.b   (a3)+
        dbf     d0,.cs_pad
.cs_zero:
        clr.b   (a3)
        rts

vec_launch_external_v130:
        movem.l d1-d7/a1-a6,-(sp)
        move.l  a1,d5
        move.l  a2,d6
        bsr.w   vec_ipc_validate
        tst.l   d0
        bmi.w   .vle_done

        move.l  4.w,a6
        lea     .dos_lib(pc),a1
        moveq   #0,d0
        jsr     -552(a6)
        tst.l   d0
        beq.s   .vle_done
        move.l  d0,a6

        move.l  d5,a1
        bsr.w   af_copy_vec_mesh_to_active

        lea     .bin_path(pc),a1
        move.l  a1,d1
        jsr     -150(a6)
        move.l  d0,d7
        beq.s   .vle_cls
        lsl.l   #2,d0
        addq.l  #4,d0
        move.l  d0,a1

        move.l  d6,a2
        bsr.w   af_patch_vec_hud_strings

        move.l  vec_ipc_active_ptr(pc),a0
        jsr     (a1)
        move.l  d7,d1
        jsr     -156(a6)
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

af_restore_aga_aura_display:
        movem.l d0-d1/a0/a5-a6,-(sp)
        move.l  4.w,a6
        jsr     -132(a6)

        lea     $dff000,a5
        move.w  #$7fff,$09a(a5)
        move.w  #$7fff,$09c(a5)
        move.w  #$0180,$096(a5)
        move.w  #$0000,$1fc(a5)         ; FMODE = 0
        move.w  #$0210,$100(a5)         ; BPLCON0 = 8 bitplanow AGA
        move.w  #$0000,$102(a5)         ; BPLCON1 = 0
        move.w  #$0024,$104(a5)         ; BPLCON2 = $0024
        move.w  #$0c00,$106(a5)         ; BPLCON3 = $0c00
        move.w  #$0011,$10c(a5)         ; BPLCON4 = $0011
        move.w  #$2c81,$08e(a5)         ; DIWSTRT
        move.w  #$2cc1,$090(a5)         ; DIWSTOP
        move.w  #$0038,$092(a5)         ; DDFSTRT
        move.w  #$00d0,$094(a5)         ; DDFSTOP
        move.w  #$0000,$108(a5)         ; BPL1MOD
        move.w  #$0000,$10a(a5)         ; BPL2MOD

        jsr     build_copper
        lea     $dff000,a5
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
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_wait_release

        movem.l (sp)+,d0-d1/a0/a5-a6
        rts

.get_vbr:
        movec   vbr,d0
        rte

af_run_vec_tunnel_phase:
        move.l  d2,af_vec_tunnel_z
        bsr.s   af_run_vec_scene_raw
        clr.l   af_vec_tunnel_z
        rts

af_run_vec_scene_raw:
        movem.l d2-d7/a0-a6,-(sp)
        move.l  a1,d4
        move.l  a2,d5
        move.w  d0,d6
        move.w  d1,d7

        lea     af_vec_ipc_blk,a0
        move.l  #IPC_MAGIC_ID,IPC_MAGIC(a0)
        move.w  #IPC_MODE_HI,IPC_MODE(a0)
        move.w  d7,IPC_FLAGS(a0)
        clr.l   IPC_SCENE_PTR(a0)
        move.w  d6,IPC_FRAME_CNT(a0)
        clr.l   IPC_PAL_PTR(a0)
        lea     pt_music,a3
        move.l  a3,IPC_AUDIO_PTR(a0)
        clr.w   IPC_AUDIO_TYPE(a0)
        clr.l   IPC_SCRIPT_PTR(a0)
        move.l  d5,IPC_TEXTS_PTR(a0)
        move.l  vbl_tick,IPC_SEED_IN(a0)
        move.l  af_vec_tunnel_z,IPC_PARAM_IN(a0)
        clr.w   IPC_STATUS_OUT(a0)
        clr.w   IPC_CHOICE_OUT(a0)

        move.l  4.w,a6
        jsr     -138(a6)
        move.w  #$c038,$dff09a

        lea     af_vec_ipc_blk,a0
        move.l  d4,a1
        move.l  d5,a2
        bsr.w   vec_launch_external_v130

        ; Odczekaj na zwolnienie LMB / Fire i klawiszy (brak przypadkowego przeklikania kolejnego ekranu!)
.rel_lmb:
        btst    #6,$bfe001
        beq.s   .rel_lmb



        lea     af_vec_ipc_blk,a0
        move.w  IPC_STATUS_OUT(a0),d0
        move.w  IPC_CHOICE_OUT(a0),d1
        movem.l (sp)+,d2-d7/a0-a6
        rts

af_run_vec_cutscene:
        bsr.w   af_run_vec_scene_raw
        bsr.w   af_restore_aga_aura_display
        rts

af_run_vector_briefing_ipc:
        movem.l d0-d7/a0-a6,-(sp)

.br_loop:
        cmp.b   #2,af_wpn_level
        beq.s   .br_sel_assault
        cmp.w   #180,af_max_shield
        beq.s   .br_sel_recon

        lea     af_vec_path_vespera(pc),a1
        lea     af_br_texts_default(pc),a2
        bra.s   .br_launch

.br_sel_assault:
        lea     af_vec_path_assault(pc),a1
        lea     af_br_texts_assault(pc),a2
        bra.s   .br_launch

.br_sel_recon:
        lea     af_vec_path_recon(pc),a1
        lea     af_br_texts_recon(pc),a2

.br_launch:
        move.w  #1500,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        bsr.w   af_run_vec_scene_raw

        cmp.w   #1,d1
        bne.s   .chk_opt2
        move.b  #2,af_wpn_level
        move.w  #120,af_max_shield
        move.w  #120,player_shield
        bra.w   .br_loop

.chk_opt2:
        cmp.w   #2,d1
        bne.s   .vb_done
        move.b  #1,af_wpn_level
        move.w  #180,af_max_shield
        move.w  #180,player_shield
        bra.w   .br_loop

.vb_done:
        bsr.w   af_restore_aga_aura_display
        movem.l (sp)+,d0-d7/a0-a6
        rts

af_vec_path_vespera:    dc.b "cutscenes_vec3d/vespera.vec",0
af_vec_path_assault:    dc.b "cutscenes_vec3d/vespera_assault.vec",0
af_vec_path_recon:      dc.b "cutscenes_vec3d/vespera_recon.vec",0
af_vec_path_act1:       dc.b "cutscenes_vec3d/intro_act1_station.vec",0
af_vec_path_act2:       dc.b "cutscenes_vec3d/intro_act2_cruiser.vec",0
af_vec_path_gate:       dc.b "cutscenes_vec3d/jumpgate_ring.vec",0
af_vec_path_jg_entry:   dc.b "cutscenes_vec3d/jumpgate_entry.vec",0
af_vec_path_jg_tunnel:  dc.b "cutscenes_vec3d/jumpgate_tunnel.vec",0
af_vec_path_jg_exit:    dc.b "cutscenes_vec3d/jumpgate_exit.vec",0
af_vec_path_victory:    dc.b "cutscenes_vec3d/victory_flagship.vec",0
        even

af_vec_game_pal:
        dc.w    $0000,$0000             ; 0: czern kosmosu
        dc.w    $0023,$0023             ; 1: ciemny turkus HUD
        dc.w    $0310,$0310             ; 2: ciemny braz pancerza
        dc.w    $0510,$0510             ; 3: miedziany cien
        dc.w    $0720,$0720             ; 4: rdzawo-miedziany
        dc.w    $0931,$0931             ; 5: pancerz korsarzy Vane
        dc.w    $0b41,$0b41             ; 6: ciemny pomarancz
        dc.w    $0d62,$0d62             ; 7: pomarancz kadluba
        dc.w    $0e82,$0e82             ; 8: jasny pomarancz
        dc.w    $0fa3,$0fa3             ; 9: bursztynowe zloto
        dc.w    $0fc5,$0fc5             ; 10: jasne zloto
        dc.w    $0fe8,$0fe8             ; 11: rozblysk sloneczny
        dc.w    $0078,$0078             ; 12: turkus siatki GTVA
        dc.w    $00ab,$00ab             ; 13: jasny turkus kokpitu
        dc.w    $02ef,$02ef             ; 14: cyjan krawedzi wektorowych
        dc.w    $0dff,$0dff             ; 15: ostre napisy HUD i gwiazdy

af_br_texts_default:
        dc.l    af_br_t0,af_br_t1,af_br_t2,af_br_t3
af_br_texts_assault:
        dc.l    af_br_t0,af_br_t1_a,af_br_t2,af_br_t3
af_br_texts_recon:
        dc.l    af_br_t0,af_br_t1_r,af_br_t2,af_br_t3

        ifd LANG_PL
af_br_t0:    dc.b "TCS AETHER // HOLOGRAM TAKTYCZNY",0
af_br_t1:    dc.b "SEKTOR SOLIS: PRZECHWYCIC VANE",0
af_br_t1_a:  dc.b "TRYB SZTURM: PODWOJNE DZIALA HL",0
af_br_t1_r:  dc.b "TRYB ZWIAD: TARCZE MOCY 180 MJ",0
af_br_t2:    dc.b "[1] SZTURM: DZIALA  [2] ZWIAD: TARCZE",0
af_br_t3:    dc.b "[LMB / OGIEN] START DO KOKPITU",0
        else
af_br_t0:    dc.b "TCS AETHER // TACTICAL HOLOGRAM",0
af_br_t1:    dc.b "SOLIS SECTOR: INTERCEPT VANE",0
af_br_t1_a:  dc.b "ASSAULT: TWIN SUBACH HL CANNONS",0
af_br_t1_r:  dc.b "RECON: OVERCHARGED 180 MJ SHIELD",0
af_br_t2:    dc.b "[1] ASSAULT: GUNS   [2] RECON: SHIELDS",0
af_br_t3:    dc.b "[LMB / FIRE] LAUNCH TO COCKPIT",0
        endif
        even

        section fastram_bss,bss_p
        even
af_vec_ipc_blk:     ds.b 64
af_vec_copy_buf:    ds.b 1024
af_vec_tunnel_z:    ds.l 1
        section code,code
