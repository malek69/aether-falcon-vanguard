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
        ; Teksty, tryb sceny i klatki przekazywane sa teraz natywnie przez EngineIPCBlock!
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
        movem.l d0-d7/a0-a4,-(sp)
        clr.w   af_hangar_rot
        move.b  #$ff,kbd_held_raw

.br_aga_lp:
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        ; Tlo kosmosu i gwiazdy
        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.br_cl: move.l  d1,(a0)+
        dbf     d0,.br_cl
        jsr     fs2_render_space_skybox

        ; Wyczysc Z-bufor i wyrenderuj obracajacy sie model 3D mysliwca Aether Falcon
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.br_zb: move.l  d1,(a0)+
        dbf     d0,.br_zb

        addq.w  #3,af_hangar_rot
        lea     sin_tab_1024,a0
        move.w  af_hangar_rot,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1
        lea     rot_m00,a2
        move.w  d1,(a2)
        clr.w   2(a2)
        move.w  d3,4(a2)
        clr.w   6(a2)
        move.w  #256,8(a2)
        clr.w   10(a2)
        neg.w   d3
        move.w  d3,12(a2)
        clr.w   14(a2)
        move.w  d1,16(a2)

        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-150,d5
        move.w  #920,d6
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Ramka terminala taktycznego TCS AETHER (X=20..300, Y=136..238)
        lea     chunky_buf+136*320+20,a0
        move.w  #279,d0
.bh_lp: move.b  #158,(a0,d0.w)
        move.b  #158,102*320(a0,d0.w)
        move.b  #148,18*320(a0,d0.w)
        dbf     d0,.bh_lp
        move.w  #102,d1
.bv_lp: move.b  #158,(a0)
        move.b  #158,279(a0)
        adda.w  #320,a0
        dbf     d1,.bv_lp

        lea     af_tb_hdr(pc),a2
        lea     chunky_buf+143*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_tb_opt1(pc),a2
        lea     chunky_buf+162*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_tb_opt2(pc),a2
        lea     chunky_buf+176*320+32,a3
        jsr     fs2_draw_mini_text

        ; Pokaz aktywna konfiguracje
        cmp.b   #2,af_wpn_level
        bne.s   .tb_chk_shd
        lea     af_tb_act_wpn(pc),a2
        bra.s   .tb_drw_act
.tb_chk_shd:
        cmp.w   #180,af_max_shield
        bne.s   .tb_act_std
        lea     af_tb_act_shd(pc),a2
        bra.s   .tb_drw_act
.tb_act_std:
        lea     af_tb_act_def(pc),a2
.tb_drw_act:
        lea     chunky_buf+196*320+32,a3
        jsr     fs2_draw_mini_text

        lea     af_tb_go(pc),a2
        lea     chunky_buf+218*320+32,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        ; Obsluga wyboru [1] / [2] oraz startu [LMB / Spacja / Enter]
        move.b  kbd_held_raw,d0
        cmp.b   #$01,d0                 ; klawisz [1]
        bne.s   .tb_k2
        move.b  #$ff,kbd_held_raw
        move.b  #2,af_wpn_level
        move.w  #120,af_max_shield
        move.w  #120,player_shield
        bra.w   .br_aga_lp
.tb_k2: cmp.b   #$02,d0                 ; klawisz [2]
        bne.s   .tb_go
        move.b  #$ff,kbd_held_raw
        move.b  #1,af_wpn_level
        move.w  #180,af_max_shield
        move.w  #180,player_shield
        bra.w   .br_aga_lp

.tb_go: btst    #6,$bfe001
        beq.s   .tb_start
        cmp.b   #$40,d0                 ; Spacja
        beq.s   .tb_start
        cmp.b   #$44,d0                 ; Enter
        bne.w   .br_aga_lp

.tb_start:
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_wait_release
        movem.l (sp)+,d0-d7/a0-a4
        rts

        ifd LANG_PL
af_tb_hdr:      dc.b "TCS AETHER  ODPRAWA TAKTYCZNA MISJI",0
af_tb_opt1:     dc.b "1  SZTURM  PODWOJNE DZIALA SUBACH HL",0
af_tb_opt2:     dc.b "2  ZWIAD   WZMOCNIONE TARCZE 180 MJ",0
af_tb_act_def:  dc.b "AKTYWNY ZESTAW  STANDARD VANGUARD",0
af_tb_act_wpn:  dc.b "AKTYWNY ZESTAW  SZTURM DZIALA MK2",0
af_tb_act_shd:  dc.b "AKTYWNY ZESTAW  ZWIAD TARCZE 180 MJ",0
af_tb_go:       dc.b "OGIEN LUB SPACJA  START DO KOKPITU",0
        else
af_tb_hdr:      dc.b "TCS AETHER  TACTICAL MISSION BRIEFING",0
af_tb_opt1:     dc.b "1  ASSAULT  TWIN SUBACH HL CANNONS",0
af_tb_opt2:     dc.b "2  RECON    OVERCHARGED 180 MJ SHIELD",0
af_tb_act_def:  dc.b "ACTIVE LOADOUT  STANDARD VANGUARD",0
af_tb_act_wpn:  dc.b "ACTIVE LOADOUT  ASSAULT GUNS MK2",0
af_tb_act_shd:  dc.b "ACTIVE LOADOUT  RECON 180 MJ SHIELD",0
af_tb_go:       dc.b "FIRE OR SPACE  LAUNCH TO COCKPIT",0
        endif
        even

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
