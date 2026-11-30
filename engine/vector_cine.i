; ============================================================================
; ENGINE/VECTOR_CINE.I — Kinowy odtwarzacz scen fabularnych 3D + napisy z dysku
; ============================================================================
        section code,code

; Wejscie: a0 = sciezka ASCIIZ do pliku AFSC na dysku (czyta napisy i czas trwania aktow)
vcine_play_from_disk:
        movem.l d0-d7/a0-a6,-(sp)
        lea     vcine_stream_buf,a1
        move.l  #16384,d0
        jsr     disk_load_file
        tst.l   d0
        beq.w   .vc_exit

        lea     vcine_stream_buf,a4
        cmp.l   #$41465343,(a4)+        ; "AFSC"
        bne.w   .vc_exit
        move.w  (a4)+,d7                ; liczba aktow
        ble.w   .vc_exit
        adda.w  #64,a4                  ; pomin 16 kolorow 2D — uzywamy pelnej 24-bit palety 3D AGA!

        move.l  a4,vc_acts_ptr
        move.w  d7,vc_acts_cnt

        ; Oblicz sume klatek
        move.l  a4,a0
        move.w  d7,d1
        subq.w  #1,d1
        moveq   #0,d3
.sm_lp: moveq   #0,d0
        move.w  (a0)+,d0
        add.l   d0,d3
        addq.l  #2,a0
        move.w  (a0)+,d0
        add.w   d0,a0
        move.w  (a0)+,d2
        subq.w  #1,d2
        blt.s   .sm_nx
.sm_p:  moveq   #0,d0
        move.b  1(a0),d0
        addq.l  #2,a0
        lsl.w   #3,d0
        add.w   d0,a0
        dbf     d2,.sm_p
.sm_nx: dbf     d1,.sm_lp
        tst.l   d3
        ble.w   .vc_exit
        move.l  d3,vc_total_frames

        move.b  #$ff,kbd_last_press
        clr.b   mouse_lmb_click
        moveq   #0,d5

.vc_lp: move.l  d5,-(sp)
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        move.l  (sp)+,d5

        ; Wybierz aktualny tekst aktu z dysku
        move.l  vc_acts_ptr(pc),a4
        move.w  vc_acts_cnt(pc),d7
        move.l  d5,-(sp)
        bsr.w   vc_extract_act_text
        move.l  (sp)+,d5

        ; Wyrenderuj zywy krajobraz planety 3D w tle kinowym!
        clr.b   cam_3d_active
        move.w  d5,cam_yaw
        move.l  d5,d0
        lsl.l   #7,d0
        move.l  d0,cam_x
        move.w  #175,cam_alt
        move.w  #108,cam_pitch
        clr.b   in_space_mode
        jsr     render_voxel_3d

        lea     zbuf_3d,a0
        move.w  #(320*256/2)-1,d0
        move.l  #$7fff7fff,d1
.zb_lp: move.l  d1,(a0)+
        dbf     d0,.zb_lp

        ; Rysuj pole gwiazd 3D w tle kinowym
        lea     chunky_buf+26*320,a0
        move.w  d5,d4
        add.w   d4,d4
        moveq   #63,d3
.st_lp: move.w  d3,d0
        mulu.w  #37,d0
        add.w   d4,d0
        and.w   #255,d0
        add.w   #32,d0
        move.w  d3,d1
        mulu.w  #53,d1
        and.w   #127,d1
        addq.w  #8,d1
        mulu.w  #320,d1
        add.w   d0,d1
        move.b  #255,(a0,d1.l)
        dbf     d3,.st_lp

        ; Renderuj prawdziwy 576-trojkatowy statek 3D (Gouraud + EnvMap + Z-Buffer) w locie nad planeta!
        movem.l d5,-(sp)
        move.w  d5,d0
        and.w   #255,d0                 ; obrot Y
        moveq   #18,d1                  ; pochylenie X
        move.w  d5,d2
        asr.w   #2,d2
        and.w   #31,d2
        sub.w   #16,d2                  ; przechyl Z
        moveq   #0,d4                   ; X = srodek
        moveq   #-6,d5                  ; Y
        move.w  #115,d6                 ; Z = bliski kadr kinowy
        lea     exo_drone_mesh_v,a0
        lea     exo_drone_mesh_n,a2
        lea     exo_drone_mesh_t,a3
        moveq   #7,d7
        jsr     vec3d_draw_mesh_3d
        movem.l (sp)+,d5

        ; Kinowe pasy letterbox (24 px) + napisy fabularne z dysku
        moveq   #24,d7
        jsr     ui_draw_letterbox

        lea     vc_sub_line,a2
        lea     chunky_buf+216*320+16,a3
        move.b  #255,d6
        jsr     ui_draw_str

        clr.w   bbox_x1
        move.w  #319,bbox_x2
        clr.w   bbox_y1
        move.w  #255,bbox_y2
        jsr     c2p_160x128_to_aga

        addq.l  #1,d5
        cmp.l   vc_total_frames(pc),d5
        bge.s   .vc_done

        cmp.l   #24,d5
        blt.w   .vc_lp
        move.b  kbd_last_press(pc),d0
        cmp.b   #$40,d0
        beq.s   .vc_done
        cmp.b   #$44,d0
        beq.s   .vc_done
        cmp.b   #$45,d0
        beq.s   .vc_done
        tst.b   mouse_lmb_click
        bne.s   .vc_done
        bra.w   .vc_lp

.vc_done:
        move.b  #$ff,kbd_last_press
        move.b  #$ff,kbd_last_sdr
        clr.b   kbd_held_raw
        clr.b   mouse_lmb_click

.vc_exit:
        movem.l (sp)+,d0-d7/a0-a6
        rts

vc_extract_act_text:
.al:    moveq   #0,d6
        move.w  (a4)+,d6
        addq.l  #2,a4
        move.w  (a4)+,d4
        move.l  a4,a3
        add.w   d4,a4
        move.w  (a4)+,d1

        cmp.l   d6,d5
        blo.s   .found
        sub.l   d6,d5
        subq.w  #1,d1
        blt.s   .nxa
.skp:   moveq   #0,d0
        move.b  1(a4),d0
        addq.l  #2,a4
        lsl.w   #3,d0
        add.w   d0,a4
        dbf     d1,.skp
.nxa:   subq.w  #1,d7
        bgt.s   .al
        rts

.found: lea     vc_sub_line,a0
        move.w  d4,d0
        cmp.w   #36,d0
        ble.s   .s1
        moveq   #36,d0
.s1:    subq.w  #1,d0
        blt.s   .s2
.sc:    move.b  (a3)+,(a0)+
        dbf     d0,.sc
.s2:    clr.b   (a0)
        rts

        even
vc_acts_ptr:     dc.l 0
vc_total_frames: dc.l 0
vc_acts_cnt:     dc.w 0
vc_sub_line:     ds.b 48

        section fastram_bss,bss
        even
vcine_stream_buf: ds.b 16384
        section code,code
