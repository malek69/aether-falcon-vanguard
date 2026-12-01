; ============================================================================
; ENGINE/POLY3D_FAST.I — Szybki, 100% stabilny rasteryzer poligonowy 3D AGA
; Obcinanie bliskiej plaszczyzny Z >= 28, cieniowanie kierunkowe, 0 crashy!
; ============================================================================
        section code,code

; Rysuje model poligonowy 3D:
; a0 = ptr do mesh_v (dc.w num_v, x,y,z...), a1 = ptr do mesh_f (dc.w num_f, i0,i1,i2,col...)
; d0 = rot_y (0..255), d1 = rot_x (0..255), d4 = cam_x, d5 = cam_y, d6 = cam_z (>0)
poly3d_render_mesh:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  a1,p3d_faces_ptr
        move.w  d4,p3d_ox
        move.w  d5,p3d_oy
        move.w  d6,p3d_oz

        ; Pobierz sin/cos dla rot_y (d0) i rot_x (d1)
        lea     sin_tab,a2
        and.w   #255,d0
        add.w   d0,d0
        move.w  (a2,d0.w),p3d_sy
        sub.w   #128,d0
        and.w   #510,d0
        move.w  (a2,d0.w),p3d_cy

        and.w   #255,d1
        add.w   d1,d1
        move.w  (a2,d1.w),p3d_sx
        sub.w   #128,d1
        and.w   #510,d1
        move.w  (a2,d1.w),p3d_cx

        move.w  (a0)+,d7                ; num_verts
        cmp.w   #64,d7
        ble.s   .vok
        moveq   #64,d7
.vok:   subq.w  #1,d7
        blt.w   .p3_end
        lea     p3d_proj_verts,a3

.vlp:   move.w  (a0)+,d0                ; x
        move.w  (a0)+,d1                ; y
        move.w  (a0)+,d2                ; z

        ; Obrot wokol osi Y: x' = x*cy + z*sy, z' = -x*sy + z*cy
        move.w  d0,d3
        muls.w  p3d_cy,d3
        move.w  d2,d4
        muls.w  p3d_sy,d4
        add.l   d4,d3
        asr.l   #8,d3                   ; d3 = x'

        move.w  d2,d4
        muls.w  p3d_cy,d4
        move.w  d0,d5
        muls.w  p3d_sy,d5
        sub.l   d5,d4
        asr.l   #8,d4                   ; d4 = z'

        ; Obrot wokol osi X: y'' = y*cx - z'*sx, z'' = y*sx + z'*cx
        move.w  d1,d5
        muls.w  p3d_cx,d5
        move.w  d4,d6
        muls.w  p3d_sx,d6
        sub.l   d6,d5
        asr.l   #8,d5                   ; d5 = y''

        move.w  d1,d6
        muls.w  p3d_sx,d6
        move.w  d4,d0
        muls.w  p3d_cx,d0
        add.l   d0,d6
        asr.l   #8,d6                   ; d6 = z''

        add.w   p3d_ox,d3
        add.w   p3d_oy,d5
        add.w   p3d_oz,d6

        ; Bezpieczny near-plane clamp (Z >= 28 — zero dzielenia przez zero i zero rozciagnietych trojkatow!)
        cmp.w   #28,d6
        bge.s   .zok
        moveq   #28,d6
.zok:   ext.l   d6
        ext.l   d3
        asl.l   #8,d3
        divs.l  d6,d3
        add.l   #160,d3
        cmp.l   #-512,d3
        bge.s   .xcl1
        move.l  #-512,d3
.xcl1:  cmp.l   #832,d3
        ble.s   .xcl2
        move.l  #832,d3
.xcl2:
        ext.l   d5
        asl.l   #8,d5
        divs.l  d6,d5
        add.l   #104,d5
        cmp.l   #-512,d5
        bge.s   .ycl1
        move.l  #-512,d5
.ycl1:  cmp.l   #832,d5
        ble.s   .ycl2
        move.l  #832,d5
.ycl2:

        move.w  d3,(a3)+                ; sx
        move.w  d5,(a3)+                ; sy
        move.w  d6,(a3)+                ; sz
        dbf     d7,.vlp

        ; Rysuj wszystkie trojkaty modelu
        move.l  p3d_faces_ptr,a0
        move.w  (a0)+,d7
        subq.w  #1,d7
        blt.w   .p3_end
        lea     p3d_proj_verts,a3

.flp:   move.w  (a0)+,d0                ; i0
        move.w  (a0)+,d1                ; i1
        move.w  (a0)+,d2                ; i2
        move.w  (a0)+,d6                ; base_col

        mulu.w  #6,d0
        mulu.w  #6,d1
        mulu.w  #6,d2
        lea     (a3,d0.w),a1
        lea     (a3,d1.w),a2
        lea     (a3,d2.w),a4

        ; Near-plane reject jesli caly trojkat za blisko
        cmp.w   #30,4(a1)
        blt.s   .fnx
        cmp.w   #30,4(a2)
        blt.s   .fnx
        cmp.w   #30,4(a4)
        blt.s   .fnx

        ; Backface culling + kierunkowe cieniowanie sciany
        move.w  (a2),d0
        sub.w   (a1),d0                 ; dx1
        move.w  2(a4),d1
        sub.w   2(a1),d1                ; dy2
        muls.w  d1,d0
        move.w  2(a2),d2
        sub.w   2(a1),d2                ; dy1
        move.w  (a4),d3
        sub.w   (a1),d3                 ; dx2
        muls.w  d3,d2
        sub.l   d2,d0                   ; iloczyn wektorowy (pole na ekranie)
        ble.s   .fnx

        ; Modulacja jasnosci w ramach 32-kolorowej rampy AGA na podstawie nachylenia
        asr.l   #7,d0
        cmp.w   #12,d0
        ble.s   .sh1
        moveq   #12,d0
.sh1:   add.w   d0,d6

        movem.l d7/a0/a3,-(sp)
        move.w  (a1),d0
        move.w  2(a1),d1
        move.w  (a2),d2
        move.w  2(a2),d3
        move.w  (a4),d4
        move.w  2(a4),d5
        bsr.s   p3d_fill_flat_tri
        movem.l (sp)+,d7/a0/a3

.fnx:   dbf     d7,.flp

.p3_end:movem.l (sp)+,d0-d7/a0-a6
        rts

; Szybki rasteryzer plaskiego trojkata (d0,d1)-(d2,d3)-(d4,d5), kolor d6, ekran 320x256
p3d_fill_flat_tri:
        movem.l d0-d7/a0-a4,-(sp)
        move.b  d6,p3d_tcol
        cmp.w   d3,d1
        ble.s   .s1
        exg     d0,d2
        exg     d1,d3
.s1:    cmp.w   d5,d1
        ble.s   .s2
        exg     d0,d4
        exg     d1,d5
.s2:    cmp.w   d5,d3
        ble.s   .s3
        exg     d2,d4
        exg     d3,d5
.s3:    swap    d0
        move.w  d1,d0
        move.l  d0,a0
        swap    d2
        move.w  d3,d2
        move.l  d2,a1
        swap    d4
        move.w  d5,d4
        move.l  d4,a2

        move.w  a0,d6
        move.w  a2,d7
        cmp.w   d7,d6
        beq.w   .te
        tst.w   d6
        bge.s   .y0
        moveq   #0,d6
.y0:    cmp.w   #255,d7
        ble.s   .y1
        move.w  #255,d7
.y1:    cmp.w   d7,d6
        bgt.w   .te

.yl:    move.w  a2,d3
        sub.w   a0,d3
        move.l  a0,d0
        swap    d0
        move.l  a2,d4
        swap    d4
        sub.w   d0,d4
        move.w  d6,d2
        sub.w   a0,d2
        muls.w  d2,d4
        ext.l   d3
        divs.l  d3,d4
        add.w   d0,d4

        move.w  a1,d3
        cmp.w   d3,d6
        bge.s   .bh
        sub.w   a0,d3
        beq.s   .x0
        move.l  a1,d5
        swap    d5
        sub.w   d0,d5
        muls.w  d2,d5
        ext.l   d3
        divs.l  d3,d5
        add.w   d0,d5
        bra.s   .sp
.x0:    move.w  d0,d5
        bra.s   .sp

.bh:    move.w  a2,d2
        sub.w   d3,d2
        beq.s   .x1
        move.l  a1,d0
        swap    d0
        move.l  a2,d5
        swap    d5
        sub.w   d0,d5
        move.w  d6,d1
        sub.w   a1,d1
        muls.w  d1,d5
        ext.l   d2
        divs.l  d2,d5
        add.w   d0,d5
        bra.s   .sp
.x1:    move.l  a1,d5
        swap    d5

.sp:    cmp.w   d5,d4
        ble.s   .xo
        exg     d4,d5
.xo:    tst.w   d4
        bge.s   .xl
        moveq   #0,d4
.xl:    cmp.w   #319,d5
        ble.s   .xr
        move.w  #319,d5
.xr:    sub.w   d4,d5
        blt.s   .yn
        lea     chunky_buf,a3
        move.w  d6,d0
        mulu.w  #320,d0
        ext.l   d4
        add.l   d4,d0
        add.l   d0,a3
        move.b  p3d_tcol,d1
.fl:    move.b  d1,(a3)+
        dbf     d5,.fl
.yn:    addq.w  #1,d6
        cmp.w   d7,d6
        ble.w   .yl
.te:    movem.l (sp)+,d0-d7/a0-a4
        rts

        even
p3d_faces_ptr:  dc.l 0
p3d_ox:         dc.w 0
p3d_oy:         dc.w 0
p3d_oz:         dc.w 120
p3d_sy:         dc.w 0
p3d_cy:         dc.w 256
p3d_sx:         dc.w 0
p3d_cx:         dc.w 256
p3d_tcol:       dc.b 0,0
p3d_proj_verts: ds.w 64*3
