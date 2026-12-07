; ============================================================================
; AF_HIRES_CUTSCENES.S — Pelny Wielobiektowy Silnik Filmowy 3D Hi-Res 640x256
; Bez migotania (swap_buffers + wait_vbl), bez szescianu, ciagle audio .MOD 50Hz
; ============================================================================
        machine 68020
        section code,code

start:
        movem.l d0-a6,-(sp)
        cmp.l   #IPC_MAGIC_ID,IPC_MAGIC(a0)
        bne.s   .standalone
        bsr.w   vec_ipc_validate
        bra.s   .try_disk
.standalone:
        clr.l   vec_ipc_active_ptr

.try_disk:
        clr.b   has_disk_mesh
        lea     disk_mesh_name(pc),a0
        lea     disk_mesh_buf,a1
        move.l  #16384,d2
        bsr.w   load_file_from_disk
        tst.l   d0
        beq.s   .init_hw
        move.b  #1,has_disk_mesh

.init_hw:
        bsr.w   sys_takeover
        tst.l   d0
        beq.w   exit_program

        ; Zastosuj spojna z gra palete AGA + wyczysc fioletowy pasek Coppera na czysta czern
        lea     af_custom_pal(pc),a0
        lea     aga_palette_24bit,a1
        moveq   #15,d0
.cp_p:  move.l  (a0)+,(a1)+
        dbf     d0,.cp_p
        bsr.w   load_aga_palette_256

        bsr.w   init_math3d
        bsr.w   init_starfield
        clr.l   vbl_tick
        clr.w   chosen_opt

        move.l  vec_ipc_active_ptr(pc),d0
        beq.s   .clr_buf
        move.l  d0,a0
        move.l  IPC_TEXTS_PTR(a0),d1
        beq.s   .clr_buf
        move.l  d1,a1
        move.l  0(a1),hud_top_ptr
        move.l  4(a1),hud_b1_ptr
        move.l  8(a1),hud_b2_ptr

.clr_buf:
        bsr.w   fast_clear_4planes

mainloop:
        bsr.w   dirty_reset_frame

        ; Ciagla muzyka .MOD z gry nadrzednej (50 Hz)
        move.l  vec_ipc_active_ptr(pc),d0
        beq.s   .no_ext_mod
        move.l  d0,a0
        btst    #1,IPC_FLAGS+1(a0)
        beq.s   .no_ext_mod
        move.l  IPC_AUDIO_PTR(a0),d0
        beq.s   .no_ext_mod
        move.l  d0,a2
        jsr     (a2)
.no_ext_mod:
        ; 1. Pole gwiazd 3D w tle
        bsr.w   draw_planar_stars_3d

        moveq   #0,d3
        move.l  vec_ipc_active_ptr(pc),d0
        beq.s   .got_mode
        move.l  d0,a0
        move.l  IPC_PARAM_IN(a0),d3
.got_mode:
        move.l  vbl_tick(pc),d7

        cmp.w   #4,d3
        beq.w   .scene_gate_entry
        cmp.w   #5,d3
        beq.w   .scene_gate_tunnel
        cmp.w   #6,d3
        beq.w   .scene_gate_exit

        ; ====================================================================
        ; REZYSEROWANY PRZELOT FORMACJI 3D (INTRO / OUTRO — BEZ SZESCIANU!)
        ; ====================================================================
        move.w  #22,d0
        move.w  d7,d1
        lsr.w   #1,d1
        add.w   #205,d1
        move.w  d7,d2
        lsr.w   #2,d2
        sub.w   #14,d2
        bsr.w   build_rot_matrix

        lea     vespera_mesh(pc),a0
        tst.b   has_disk_mesh
        beq.s   .fg_drw
        lea     disk_mesh_buf,a0
.fg_drw:
        move.w  d7,d4
        muls.w  #2,d4
        sub.w   #110,d4                 ; plynny przelot po skosie X: -110 -> +110
        move.w  d7,d5
        lsr.w   #2,d5
        neg.w   d5
        add.w   #16,d5
        move.w  d7,d6
        muls.w  #2,d6
        neg.w   d6
        add.w   #390,d6                 ; zblizanie z glebi Z: 390 -> 145
        cmp.w   #145,d6
        bge.s   .fg_z_ok
        move.w  #145,d6
.fg_z_ok:
        bsr.w   render_mesh_3d
        bra.w   .draw_hud

.scene_gate_entry:
        moveq   #0,d0
        moveq   #0,d1
        move.w  d7,d2
        muls.w  #3,d2
        bsr.w   build_rot_matrix
        lea     disk_mesh_buf,a0
        clr.w   d4
        clr.w   d5
        move.w  d7,d6
        muls.w  #2,d6
        neg.w   d6
        add.w   #330,d6
        cmp.w   #115,d6
        bge.s   .ge_ok
        move.w  #115,d6
.ge_ok: bsr.w   render_mesh_3d
        bra.w   .draw_hud

.scene_gate_tunnel:
        moveq   #0,d0
        moveq   #0,d1
        move.w  d7,d2
        muls.w  #6,d2
        bsr.w   build_rot_matrix
        lea     disk_mesh_buf,a0
        clr.w   d4
        clr.w   d5
        move.w  d7,d6
        and.w   #$3f,d6
        neg.w   d6
        add.w   #185,d6
        bsr.w   render_mesh_3d
        bra.w   .draw_hud

.scene_gate_exit:
        moveq   #0,d0
        moveq   #0,d1
        move.w  d7,d2
        muls.w  #2,d2
        bsr.w   build_rot_matrix
        lea     disk_mesh_buf,a0
        clr.w   d4
        clr.w   d5
        move.w  d7,d6
        muls.w  #2,d6
        add.w   #125,d6
        bsr.w   render_mesh_3d

.draw_hud:
        move.l  hud_top_ptr(pc),a0
        moveq   #3,d0
        moveq   #8,d1
        moveq   #15,d6
        bsr.w   draw_hud_string

        move.l  hud_b1_ptr(pc),a0
        moveq   #2,d0
        move.w  #218,d1
        moveq   #14,d6
        bsr.w   draw_hud_string

        move.l  hud_b2_ptr(pc),a0
        moveq   #2,d0
        move.w  #238,d1
        moveq   #10,d6
        bsr.w   draw_hud_string

        ; Pelna synchronizacja podwojnego buforowania AGA (zero migotania!)
        bsr.w   copy_fast_to_chip
        bsr.w   wait_vbl
        bsr.w   fast_clear_4planes

        move.l  vec_ipc_active_ptr(pc),d0
        beq.s   .chk_input
        move.l  d0,a0
        moveq   #0,d1
        move.w  IPC_FRAME_CNT(a0),d1
        beq.s   .chk_input
        cmp.l   d1,d7
        bge.s   .time_done

.chk_input:
        cmp.l   #18,d7
        blt.w   mainloop
        move.b  $bfec01,d0
        not.b   d0
        ror.b   #1,d0
        cmp.b   #$45,d0
        beq.s   .user_skip
        cmp.b   #$40,d0
        beq.s   .user_skip
        btst    #6,CIAAPRA
        beq.s   .user_skip
        bra.w   mainloop

.time_done:
        moveq   #IPC_ST_OK,d0
        moveq   #0,d1
        bra.s   .commit_exit
.user_skip:
        moveq   #IPC_ST_SKIPPED,d0
        moveq   #0,d1
.commit_exit:
        move.w  vbl_tick+2(pc),d2
        bsr.w   vec_ipc_commit_out
        bsr.w   sys_restore
exit_program:
        movem.l (sp)+,d0-a6
        moveq   #0,d0
        rts

        even
chosen_opt:     dc.w 0
has_disk_mesh:  dc.b 0,0
disk_mesh_name: dc.b "cutscenes_vec3d/scene_mesh.vec",0
disk_mesh_fb:   dc.b "scene_mesh.vec",0
hud_top_ptr:    dc.l hud_top_str
hud_b1_ptr:     dc.l hud_bot_str1
hud_b2_ptr:     dc.l hud_bot_str2
hud_top_str:    dc.b "AETHER FALCON // VANGUARD",0
hud_bot_str1:   dc.b "SEKTOR SOLIS // TRANSMISJA GTVA",0
hud_bot_str2:   dc.b "",0
        even

af_custom_pal:
        dc.w    $0000,$0000,$0023,$0023,$0310,$0310,$0510,$0510
        dc.w    $0720,$0720,$0931,$0931,$0b41,$0b41,$0d62,$0d62
        dc.w    $0e82,$0e82,$0fa3,$0fa3,$0fc5,$0fc5,$0fe8,$0fe8
        dc.w    $0078,$0078,$00ab,$00ab,$02ef,$02ef,$0dff,$0dff
        even

disp_bpl1:  dc.l 0
disp_bpl2:  dc.l 0
disp_bpl3:  dc.l 0
disp_bpl4:  dc.l 0
disp_bpl5:  dc.l 0
disp_bpl6:  dc.l 0
disp_bpl7:  dc.l 0
disp_bpl8:  dc.l 0
draw_bpl1:  dc.l 0
draw_bpl2:  dc.l 0
draw_bpl3:  dc.l 0
draw_bpl4:  dc.l 0
draw_bpl5:  dc.l 0
draw_bpl6:  dc.l 0
draw_bpl7:  dc.l 0
draw_bpl8:  dc.l 0

        include "vespera_mesh.i"
        include "engine_ipc.i"
        include "disk_loader.i"
        include "gfx_engine.i"
        include "math3d.i"
        include "starfield3d.i"
        include "planar_stars.i"
        include "hud_text.i"
        include "depth_sort.i"
        include "clipper3d.i"
        include "lighting3d.i"
        include "dirty_c2p.i"
        include "mesh_renderer.i"
        include "fast_planar.i"

        section vec_fast,bss_p
        even
disk_mesh_buf:  ds.b 16384
poly_scratch:   ds.w 36
zbuf_3d:        ds.b 4
chunky_buf:     ds.b 4
