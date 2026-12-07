        section code,code
; ============================================================================
; FREESPACE 2 (THEA1200) - STEROWANIE LOTEM, PRZEPUSTNICA I SYSTEMEM ETS
; ============================================================================
fs2_flight_update_360:
        movem.l d0-d5/a0,-(sp)
        tst.b   cine_active
        bne.w   .skip_ctrl

        ; 1. Odczyt klawiatury z kbd_held_raw (aktualizowanego przez fs2_input.i)
        move.b  kbd_held_raw,d0
        cmp.b   #$ff,d0
        beq.w   .kbd_done

        ; Przepustnica: Backspace ($41)=0%, \ ($0d)=100%, Q ($10)=++, A ($20)=--
        cmp.b   #$41,d0
        bne.s   .k_100
        clr.b   ship_throttle
        bra.w   .kbd_done
.k_100: cmp.b   #$0d,d0
        bne.s   .k_up
        move.b  #100,ship_throttle
        bra.w   .kbd_done
.k_up:  cmp.b   #$10,d0
        bne.s   .k_dn
        cmp.b   #100,ship_throttle
        bge.w   .kbd_done
        addq.b  #2,ship_throttle
        bra.w   .kbd_done
.k_dn:  cmp.b   #$20,d0
        bne.s   .k_ctr
        tst.b   ship_throttle
        beq.w   .kbd_done
        subq.b  #2,ship_throttle
        bra.w   .kbd_done
.k_ctr: cmp.b   #$33,d0                 ; C = centrowanie drazka
        bne.s   .k_ets1
        move.w  #160,mouse_x
        move.w  #116,mouse_y
        bra.w   .kbd_done

        ; ETS: 1 ($01)=Bron, 2 ($02)=Tarcze, 3 ($03)=Silniki, 4 ($04)=Reset
.k_ets1:cmp.b   #$01,d0
        bne.s   .k_ets2
        move.b  #2,ets_gun
        move.b  #1,ets_shd
        move.b  #1,ets_eng
        bra.w   .kbd_done
.k_ets2:cmp.b   #$02,d0
        bne.s   .k_ets3
        move.b  #1,ets_gun
        move.b  #2,ets_shd
        move.b  #1,ets_eng
        bra.w   .kbd_done
.k_ets3:cmp.b   #$03,d0
        bne.s   .k_ets4
        move.b  #1,ets_gun
        move.b  #1,ets_shd
        move.b  #2,ets_eng
        bra.w   .kbd_done
.k_ets4:cmp.b   #$04,d0
        bne.s   .kbd_done
        move.b  #1,ets_gun
        move.b  #1,ets_shd
        move.b  #1,ets_eng
.kbd_done:

        ; 2. Bezposrednie, precyzyjne celowanie mysza (1:1 z ruchem dloni, zero plywania po zatrzymaniu!)
        move.w  #160,mouse_x
        move.w  #116,mouse_y

        move.w  mouse_dx,d0
        beq.s   .m_noyaw
        asr.w   #1,d0
        bne.s   .m_yw_ok
        move.w  mouse_dx,d0
.m_yw_ok:
        cmp.w   #18,d0
        ble.s   .m_yw_hi
        move.w  #18,d0
.m_yw_hi:
        cmp.w   #-18,d0
        bge.s   .m_yw_lo
        move.w  #-18,d0
.m_yw_lo:
        add.w   d0,cam_yaw_10
        ; Plynny przechyl skrzydel przy skrecie
        cmp.w   ship_bank,d0
        beq.s   .do_pt
        blt.s   .bk_dec
        addq.w  #2,ship_bank
        cmp.w   #14,ship_bank
        ble.s   .do_pt
        move.w  #14,ship_bank
        bra.s   .do_pt
.bk_dec:subq.w  #2,ship_bank
        cmp.w   #-14,ship_bank
        bge.s   .do_pt
        move.w  #-14,ship_bank
        bra.s   .do_pt
.m_noyaw:
        clr.w   yaw_acc
        tst.w   ship_bank
        beq.s   .do_pt
        blt.s   .bk_inc
        subq.w  #2,ship_bank
        bpl.s   .do_pt
        clr.w   ship_bank
        bra.s   .do_pt
.bk_inc:addq.w  #2,ship_bank
        ble.s   .do_pt
        clr.w   ship_bank

.do_pt: move.w  mouse_dy,d0
        beq.s   .m_nopt
        asr.w   #1,d0
        bne.s   .m_pt_ok
        move.w  mouse_dy,d0
.m_pt_ok:
        cmp.w   #16,d0
        ble.s   .m_pt_hi
        move.w  #16,d0
.m_pt_hi:
        cmp.w   #-16,d0
        bge.s   .m_pt_lo
        move.w  #-16,d0
.m_pt_lo:
        add.w   d0,cam_pitch_10
        bra.s   .skip_ctrl
.m_nopt:clr.w   pitch_acc

.skip_ctrl:
        clr.w   mouse_dx
        clr.w   mouse_dy

        move.w  cam_yaw_10,d0
        and.w   #$3ff,d0
        move.w  d0,cam_yaw_10
        lsr.w   #2,d0
        move.w  d0,user_yaw
        move.w  d0,cam_yaw

        ; 4. Wstrzas kamery (screen_shake_cnt przy trafieniach/wybuchach + wibracja dopalacza)
        tst.w   screen_shake_cnt
        ble.s   .chk_ab_vib
        subq.w  #1,screen_shake_cnt
        move.w  screen_shake_cnt,d0
        move.w  d0,d1
        asl.w   #1,d1                   ; amplituda malejaca (16..2 jednostek)
        btst    #0,d0
        bne.s   .shk_neg
        add.w   d1,cam_pitch_10
        sub.w   d0,cam_yaw_10
        bra.s   .shk_wrap
.shk_neg:
        sub.w   d1,cam_pitch_10
        add.w   d0,cam_yaw_10
.shk_wrap:
        and.w   #$3ff,cam_yaw_10
        bra.s   .shk_done
.chk_ab_vib:
        tst.b   boost_held
        beq.s   .shk_done
        eor.b   #1,ab_vib_flip
        beq.s   .ab_v2
        addq.w  #2,cam_pitch_10
        bra.s   .shk_done
.ab_v2: subq.w  #2,cam_pitch_10
.shk_done:

        ; Ogranicz pochylenie gora/dol do -160..+160 (+-56 st.), aby uniknac przewrotu przez zenit!
        move.w  cam_pitch_10,d0
        cmp.w   #512,d0
        blt.s   .pt_s
        sub.w   #1024,d0
.pt_s:  cmp.w   #160,d0
        ble.s   .pt_hi
        move.w  #160,d0
.pt_hi: cmp.w   #-160,d0
        bge.s   .pt_lo
        move.w  #-160,d0
.pt_lo: and.w   #$3ff,d0
        move.w  d0,cam_pitch_10
        lsr.w   #2,d0
        move.w  d0,user_pitch
        move.w  d0,cam_pitch

        ; 3. Afterburner (Tab $42 lub PPM)
        clr.b   boost_held
        cmp.b   #$42,kbd_held_raw
        beq.s   .try_ab
        btst    #2,$dff016
        bne.s   .ab_regen
.try_ab:cmp.w   #4,eng_energy
        ble.s   .ab_regen
        move.b  #1,boost_held
        subq.w  #1,eng_energy
        bra.s   .ets_regen
.ab_regen:
        moveq   #0,d0
        move.b  ets_eng,d0
        add.w   d0,eng_energy
        cmp.w   #100,eng_energy
        ble.s   .ets_regen
        move.w  #100,eng_energy

.ets_regen:
        moveq   #0,d0
        move.b  ets_gun,d0
        add.w   d0,weapon_energy
        cmp.w   #100,weapon_energy
        ble.s   .shd_rg
        move.w  #100,weapon_energy
.shd_rg:moveq   #0,d0
        move.b  ets_shd,d0
        add.w   d0,player_shield
        cmp.w   #100,player_shield
        ble.s   .calc_vec
        move.w  #100,player_shield

.calc_vec:
        lea     sin_tab,a0
        move.w  cam_pitch,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d4
        neg.w   d4
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d5

        move.w  cam_yaw,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d2

        muls.w  d5,d1
        asr.l   #8,d1
        muls.w  d5,d2
        asr.l   #8,d2

        moveq   #0,d3
        move.b  ship_throttle,d3
        lsr.w   #3,d3
        tst.b   boost_held
        beq.s   .sp_ok
        addq.w  #8,d3
.sp_ok: move.w  d3,ship_speed_val
        beq.s   .fl_dn

        muls.w  d3,d1
        muls.w  d3,d4
        muls.w  d3,d2
        asl.l   #7,d1
        asl.l   #7,d4
        asl.l   #7,d2
        add.l   d1,cam_x
        add.l   d4,cam_y
        add.l   d2,cam_z

.fl_dn: movem.l (sp)+,d0-d5/a0
        rts

        even
cam_x:              dc.l 0
cam_y:              dc.l 0
cam_z:              dc.l 0
cam_pitch:          dc.w 0
ship_bank:          dc.w 0
ship_speed_val:     dc.w 0
yaw_acc:            dc.w 0
pitch_acc:          dc.w 0
eng_energy:         dc.w 100
ets_gun:            dc.b 1
ets_shd:            dc.b 1
ets_eng:            dc.b 1
fs2_target_speed:   dc.b 40

cam_yaw_10:         dc.w 0
cam_pitch_10:       dc.w 0

ab_vib_flip: dc.b 0
        even
