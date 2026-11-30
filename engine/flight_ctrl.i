        section code,code
flight_update_360:
        movem.l d0-d5/a0,-(sp)
        tst.b   cine_active
        bne.w   .skip_m

        ; Plynne celowanie mysza z akumulatorem ulamkowym (precyzja przy wolnym ruchu, brak szarpania)
        move.w  mouse_dx(pc),d0
        add.w   mouse_acc_x(pc),d0
        move.w  d0,d1
        asr.w   #3,d0
        and.w   #7,d1
        move.w  d1,mouse_acc_x
        tst.w   d0
        beq.s   .chk_my
        cmp.w   #-2,d0
        bge.s   .mx_lo
        moveq   #-2,d0
.mx_lo: cmp.w   #2,d0
        ble.s   .mx_ok
        moveq   #2,d0
.mx_ok: sub.w   d0,user_yaw
        move.w  #160,d1
        add.w   d0,d1
        add.w   d0,d1
        move.w  d1,mouse_x

.chk_my:move.w  mouse_dy(pc),d0
        add.w   mouse_acc_y(pc),d0
        move.w  d0,d1
        asr.w   #2,d0
        and.w   #3,d1
        move.w  d1,mouse_acc_y
        tst.w   d0
        beq.s   .ret_c
        cmp.w   #-4,d0
        bge.s   .my_lo
        moveq   #-4,d0
.my_lo: cmp.w   #4,d0
        ble.s   .my_ok
        moveq   #4,d0
.my_ok: sub.w   d0,user_pitch
        move.w  #116,d1
        add.w   d0,d1
        add.w   d0,d1
        move.w  d1,mouse_y
        bra.s   .skip_m

.ret_c: move.w  #160,mouse_x
        move.w  #116,mouse_y

.skip_m: clr.w  mouse_dx
        clr.w   mouse_dy
        move.w  user_yaw(pc),d0
        and.w   #255,d0
        move.w  d0,user_yaw
        move.w  d0,cam_yaw

        move.w  user_pitch(pc),d0
        cmp.w   #-72,d0
        bge.s   .pt1
        move.w  #-72,d0
.pt1:   cmp.w   #72,d0
        ble.s   .pt2
        move.w  #72,d0
.pt2:   move.w  d0,user_pitch
        move.w  #112,d1
        sub.w   d0,d1
        move.w  d1,cam_pitch

        lea     sin_tab,a0
        move.w  cam_yaw(pc),d0
        and.w   #255,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        sub.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d2

        move.w  user_pitch(pc),d4
        asl.w   #2,d4

        moveq   #0,d3
        move.b  ship_throttle(pc),d3
        tst.b   boost_held
        beq.s   .sp_ok
        addq.w  #4,d3
.sp_ok: move.w  d3,ship_speed_val
        beq.s   .no_mv

        muls.w  d3,d1
        muls.w  d3,d2
        muls.w  d3,d4
        asr.l   #3,d1
        asr.l   #3,d2
        asr.l   #3,d4
        add.l   d1,cam_x
        add.l   d2,cam_y
        add.l   d4,cam_z
        cmp.l   #-12000,cam_z
        bge.s   .cz1
        move.l  #-12000,cam_z
.cz1:   cmp.l   #22000,cam_z
        ble.s   .cz2
        move.l  #22000,cam_z
.cz2:

.no_mv: tst.b   in_space_mode
        bne.s   .fl_dn
        move.l  cam_z(pc),d1
        asr.l   #8,d1
        add.w   #130,d1
        move.b  cam_y+2(pc),d2
        and.w   #255,d2
        lsl.w   #8,d2
        move.b  cam_x+2(pc),d0
        and.w   #255,d0
        or.w    d0,d2
        and.l   #$ffff,d2
        lea     exo_voxel_data,a0
        moveq   #0,d0
        move.b  (a0,d2.l),d0
        add.w   #16,d0
        cmp.w   d0,d1
        bge.s   .al_ok
        move.w  d0,d1
.al_ok: cmp.w   #220,d1
        ble.s   .al_hi
        move.w  #220,d1
.al_hi: move.w  d1,cam_alt

.fl_dn: movem.l (sp)+,d0-d5/a0
        rts

        even
cam_z:          dc.l 0
ship_speed_val: dc.w 0
mouse_acc_x:    dc.w 0
mouse_acc_y:    dc.w 0
intro_turn_done:dc.b 1,0
