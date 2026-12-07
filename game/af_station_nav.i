af_draw_dec4:
        movem.l d0-d3/a0-a2,-(sp)
        cmp.l   #9999,d0
        ble.s   .dd_ok
        move.l  #9999,d0
.dd_ok: lea     af_dec_buf(pc),a0
        divu.w  #1000,d0
        move.b  d0,d1
        add.b   #"0",d1
        move.b  d1,(a0)
        swap    d0
        and.l   #$ffff,d0
        divu.w  #100,d0
        move.b  d0,d1
        add.b   #"0",d1
        move.b  d1,1(a0)
        swap    d0
        and.l   #$ffff,d0
        divu.w  #10,d0
        move.b  d0,d1
        add.b   #"0",d1
        move.b  d1,2(a0)
        swap    d0
        add.b   #"0",d0
        move.b  d0,3(a0)
        clr.b   4(a0)
        move.l  a0,a2
        jsr     fs2_draw_mini_text
        movem.l (sp)+,d0-d3/a0-a2
        rts
af_dec_buf: dc.b "0000",0,0

af_draw_term_bg:
        movem.l d0-d3/a0-a1,-(sp)
        addq.w  #2,af_hangar_rot
        move.w  af_hangar_rot,cam_yaw
        move.w  #10,cam_pitch
        jsr     fs2_update_camera_matrix
        jsr     fs2_render_space_skybox
        clr.w   cam_yaw
        clr.w   cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   user_yaw
        clr.w   user_pitch
        jsr     fs2_update_camera_matrix
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.zb:    move.l  d1,(a0)+
        dbf     d0,.zb
        move.w  af_hangar_rot,d0
        move.w  #20,d1
        moveq   #6,d2
        lea     rot_m00,a1
        jsr     build_rot_matrix_3d
        movem.l (sp)+,d0-d3/a0-a1
        rts

af_draw_term_box:
        movem.l d0-d1/a0,-(sp)
        lea     chunky_buf+110*320+16,a0
        move.w  #135,d1
.bg:    move.w  #287,d0
.bx:    move.b  #130,(a0,d0.w)
        dbf     d0,.bx
        adda.w  #320,a0
        dbf     d1,.bg
        lea     chunky_buf+110*320+16,a0
        move.w  #287,d0
.bh:    move.b  #158,(a0,d0.w)
        move.b  #158,135*320(a0,d0.w)
        move.b  #148,14*320(a0,d0.w)
        dbf     d0,.bh
        move.w  #135,d1
.bv:    move.b  #158,(a0)
        move.b  #158,287(a0)
        adda.w  #320,a0
        dbf     d1,.bv
        movem.l (sp)+,d0-d1/a0
        rts
af_dock_station_terminal:
        movem.l d0-d7/a0-a4,-(sp)
        clr.b   fire_held
        move.w  #$0008,$dff096
        move.l  #0,$dff0d0
        move.w  #1,$dff0d4
        clr.w   $dff0d8
        clr.w   fs2_sfx_timer
        move.w  cam_yaw,-(sp)
        move.w  cam_pitch,-(sp)
        ; Jesli wracasz po wykonaniu kontraktu (af_contract_state == 2) -> wyplata +450 CR!
        cmp.b   #2,af_contract_state
        bne.s   .dk_st0
        clr.b   af_contract_state
        add.l   #450,af_credits
        addq.w  #1,af_contracts_done
.dk_st0:
        clr.w   af_hangar_rot
.dk_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick
        bsr.w   af_draw_term_bg
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-540,d5
        move.w  #2500,d6
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        bsr.w   af_draw_term_box
        lea     af_dk_hdr(pc),a2
        lea     chunky_buf+115*320+24,a3
        jsr     fs2_draw_mini_text
        move.w  af_liberated_cnt,d0
        add.b   #'0',d0
        move.b  d0,af_dk_sec_num
        lea     af_dk_sec(pc),a2
        lea     chunky_buf+115*320+252,a3
        jsr     fs2_draw_mini_text
        lea     af_dk_st1(pc),a2
        lea     chunky_buf+130*320+24,a3
        jsr     fs2_draw_mini_text
        move.l  af_credits,d0
        lea     chunky_buf+130*320+52,a3
        bsr.w   af_draw_dec4
        lea     af_dk_st2(pc),a2
        lea     chunky_buf+130*320+104,a3
        jsr     fs2_draw_mini_text
        moveq   #0,d0
        move.w  af_cargo_tons,d0
        lea     chunky_buf+130*320+144,a3
        bsr.w   af_draw_dec4
        lea     af_dk_st3(pc),a2
        lea     chunky_buf+130*320+196,a3
        jsr     fs2_draw_mini_text
        moveq   #0,d0
        move.w  player_shield,d0
        lea     chunky_buf+130*320+240,a3
        bsr.w   af_draw_dec4
        lea     af_dk_o1(pc),a2
        lea     chunky_buf+146*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_dk_o2(pc),a2
        lea     chunky_buf+160*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_dk_o3(pc),a2
        lea     chunky_buf+174*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_dk_o4(pc),a2
        lea     chunky_buf+188*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_dk_o5(pc),a2
        lea     chunky_buf+202*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_dk_o6(pc),a2
        lea     chunky_buf+224*320+24,a3
        jsr     fs2_draw_mini_text
        jsr     c2p_160x128_to_aga
        move.b  kbd_held_raw,d0
        cmp.b   #$ff,d0
        beq.w   .dk_lp
        move.b  #$ff,kbd_held_raw
        cmp.b   #$01,d0
        bne.s   .dk_c2
        move.w  player_shield,d1
        cmp.w   af_max_shield,d1
        bge.w   .dk_lp
        cmp.l   #100,af_credits
        blt.w   .dk_lp
        sub.l   #100,af_credits
        move.w  af_max_shield,player_shield
        move.w  #256,weapon_energy
        clr.w   fs2_msl_cd
        bra.w   .dk_lp
.dk_c2: cmp.b   #$02,d0
        bne.s   .dk_c3
        cmp.w   #8,af_cargo_tons
        bge.w   .dk_lp
        cmp.l   #150,af_credits
        blt.w   .dk_lp
        sub.l   #150,af_credits
        addq.w  #1,af_cargo_tons
        move.b  af_cargo_tons+1,cargo_used
        bra.w   .dk_lp
.dk_c3: cmp.b   #$03,d0
        bne.s   .dk_c4
        tst.w   af_cargo_tons
        ble.w   .dk_lp
        subq.w  #1,af_cargo_tons
        move.b  af_cargo_tons+1,cargo_used
        moveq   #0,d1
        move.b  af_sys_idx,d1
        mulu.w  #30,d1
        add.l   #180,d1
        add.l   d1,af_credits
        bra.w   .dk_lp
.dk_c4: cmp.b   #$04,d0
        bne.s   .dk_c5
        tst.b   af_wpn_level
        bne.w   .dk_lp
        cmp.l   #600,af_credits
        blt.w   .dk_lp
        sub.l   #600,af_credits
        move.b  #1,af_wpn_level
        bra.w   .dk_lp
.dk_c5: cmp.b   #$05,d0
        bne.s   .dk_c6
        cmp.w   #180,af_max_shield
        bge.w   .dk_lp
        cmp.l   #500,af_credits
        blt.w   .dk_lp
        sub.l   #500,af_credits
        move.w  #180,af_max_shield
        move.w  #180,player_shield
        bra.w   .dk_lp
.dk_c6: cmp.b   #$06,d0
        beq.s   .dk_ex
        cmp.b   #$45,d0
        bne.w   .dk_lp
.dk_ex: move.b  #33,ship_throttle
        sub.l   #950<<16,cam_z          ; bezpieczne oddokowanie poza strefe automatycznego wciagania (420)
        ; Jesli gracz nie ma aktywnego kontraktu, przydziel nowe zlecenie transportowo-bojowe (+450 CR)
        tst.b   af_contract_state
        bne.s   .dk_c_ok
        move.b  #1,af_contract_state
.dk_c_ok:
        move.w  (sp)+,cam_pitch
        move.w  (sp)+,cam_yaw
        jsr     fs2_update_camera_matrix
        move.w  #1,fs2_msg_id
        move.w  #180,fs2_msg_timer
        jsr     af_save_progress_disk
        movem.l (sp)+,d0-d7/a0-a4
        rts
af_jumpgate_computer:
        movem.l d0-d7/a0-a4,-(sp)
        clr.b   fire_held
        move.w  #$0008,$dff096
        move.l  #0,$dff0d0
        move.w  #1,$dff0d4
        clr.w   $dff0d8
        clr.w   fs2_sfx_timer
        move.w  cam_yaw,-(sp)
        move.w  cam_pitch,-(sp)
        clr.w   af_hangar_rot
.jg_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick
        bsr.w   af_draw_term_bg
        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-560,d5
        move.w  #3200,d6
        jsr     transform_and_project_verts
        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        bsr.w   af_draw_term_box
        lea     af_jg_hdr(pc),a2
        lea     chunky_buf+115*320+40,a3
        jsr     fs2_draw_mini_text
        lea     af_jg_s1(pc),a2
        lea     chunky_buf+132*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_jg_s2(pc),a2
        lea     chunky_buf+146*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_jg_s3(pc),a2
        lea     chunky_buf+160*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_jg_s4(pc),a2
        lea     chunky_buf+174*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_jg_s5(pc),a2
        lea     chunky_buf+188*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_jg_s6(pc),a2
        lea     chunky_buf+202*320+24,a3
        jsr     fs2_draw_mini_text
        lea     af_sector_ctrl,a0
        lea     chunky_buf+132*320+276,a1
        moveq   #0,d6
.jg_okl:tst.b   (a0,d6.w)
        bne.s   .jg_okn
        movem.l d6/a0-a1,-(sp)
        lea     af_jg_ok_tag(pc),a2
        move.l  a1,a3
        jsr     fs2_draw_mini_text
        movem.l (sp)+,d6/a0-a1
.jg_okn:adda.w  #14*320,a1
        addq.w  #1,d6
        cmp.w   #6,d6
        blt.s   .jg_okl

        lea     af_jg_ex(pc),a2
        lea     chunky_buf+224*320+24,a3
        jsr     fs2_draw_mini_text
        jsr     c2p_160x128_to_aga
        move.b  kbd_held_raw,d0
        cmp.b   #$ff,d0
        beq.w   .jg_lp
        move.b  #$ff,kbd_held_raw
        cmp.b   #$45,d0
        beq.w   .jg_ab
        cmp.b   #$01,d0
        blt.w   .jg_lp
        cmp.b   #$06,d0
        bgt.w   .jg_lp
        subq.b  #1,d0
        move.b  d0,af_sys_idx
.jg_go: move.b  #33,ship_throttle
        ; Jesli gracz lecial z aktywnym kontraktem (1) -> zalicz realizacje celu w nowym ukladzie (2 -> odbior 450 CR w porcie!)
        cmp.b   #1,af_contract_state
        bne.s   .jg_tn
        move.b  #2,af_contract_state
.jg_tn: bsr.w   af_play_hyperspace_tunnel
        clr.w   cam_yaw
        clr.w   cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        jsr     fs2_update_camera_matrix
        lea     fs2_ships,a0
        move.l  cam_x,d1
        sub.l   #650<<16,d1
        move.l  d1,5*32(a0)
        move.l  cam_y,5*32+4(a0)
        move.l  cam_z,d1
        add.l   #1150<<16,d1
        move.l  d1,5*32+8(a0)
        clr.l   5*32+12(a0)
        clr.w   5*32+16(a0)
        move.l  cam_x,d1
        add.l   #850<<16,d1
        move.l  d1,6*32(a0)
        move.l  cam_y,6*32+4(a0)
        move.l  cam_z,d1
        add.l   #1650<<16,d1
        move.l  d1,6*32+8(a0)
        clr.l   6*32+12(a0)
        clr.w   6*32+16(a0)
        clr.w   fs2_stage
        bsr.w   af_setup_sector_encounter
        move.w  #1,fs2_msg_id
        move.w  #200,fs2_msg_timer
.jg_ab: sub.l   #950<<16,cam_z          ; odsun statek poza strefe auto-skoku po anulowaniu
        move.w  (sp)+,cam_pitch
        move.w  (sp)+,cam_yaw
        jsr     fs2_update_camera_matrix
        movem.l (sp)+,d0-d7/a0-a4
        rts

af_jg_ok_tag: dc.b "OK",0
af_dk_sec:    dc.b "SEC " 
af_dk_sec_num:dc.b "0/6",0
        IFD LANG_PL
af_dk_hdr: dc.b "TERMINAL PORTU ORBITALNEGO CORIOLIS",0
af_dk_st1: dc.b "CR:",0
af_dk_st2: dc.b "LAD:",0
af_dk_st3: dc.b "TAR:",0
af_dk_o1:  dc.b "1 NAPRAWA TARCZ I ENERGII   100 CR",0
af_dk_o2:  dc.b "2 GIELDA KUP LADUNEK 1T     150 CR",0
af_dk_o3:  dc.b "3 GIELDA SPRZEDAJ 1T    180-330 CR",0
af_dk_o4:  dc.b "4 DZIALA PLAZMOWE MK II     600 CR",0
af_dk_o5:  dc.b "5 GENERATOR TARCZ MK II     500 CR",0
af_dk_o6:  dc.b "6 LUB ESC  ZAPIS I START Z HANGARU",0
af_jg_hdr: dc.b "BRAMA GWIEZDNA  WYZWOL 6 SEKTOROW",0
af_jg_s1:  dc.b "1 SEKTOR AETHER   BEZPIECZNY 180CR",0
af_jg_s2:  dc.b "2 PAS VEGA        PATROL     210CR",0
af_jg_s3:  dc.b "3 RUBIEZ KRYON    PIRACI     240CR",0
af_jg_s4:  dc.b "4 MGLAWICA ORION  KONWOJ     270CR",0
af_jg_s5:  dc.b "5 TWIERDZA DRACO  FRONT      300CR",0
af_jg_s6:  dc.b "6 STREFA ZERO     ELITA      330CR",0
af_jg_ex:  dc.b "WYBIERZ 1-6 LUB ESC ABY ANULOWAC",0
        ELSE
af_dk_hdr: dc.b "CORIOLIS ORBITAL HANGAR TERMINAL",0
af_dk_st1: dc.b "CR:",0
af_dk_st2: dc.b "CAR:",0
af_dk_st3: dc.b "SHD:",0
af_dk_o1:  dc.b "1 REPAIR SHIELDS AND POWER  100 CR",0
af_dk_o2:  dc.b "2 MARKET BUY CARGO 1T       150 CR",0
af_dk_o3:  dc.b "3 MARKET SELL CARGO 1T  180-330 CR",0
af_dk_o4:  dc.b "4 PLASMA CANNONS MK II      600 CR",0
af_dk_o5:  dc.b "5 SHIELD GENERATOR MK II    500 CR",0
af_dk_o6:  dc.b "6 OR ESC   SAVE AND LAUNCH FIGHTER",0
af_jg_hdr: dc.b "JUMPGATE  LIBERATE ALL 6 SECTORS",0
af_jg_s1:  dc.b "1 AETHER SECTOR   SAFE       180CR",0
af_jg_s2:  dc.b "2 VEGA BELT       PATROL     210CR",0
af_jg_s3:  dc.b "3 KRYON FRONTIER  PIRATES    240CR",0
af_jg_s4:  dc.b "4 ORION NEBULA    CONVOY     270CR",0
af_jg_s5:  dc.b "5 DRACO CITADEL   FRONTLINE  300CR",0
af_jg_s6:  dc.b "6 ZERO ZONE       ELITE      330CR",0
af_jg_ex:  dc.b "PRESS 1-6 TO JUMP OR ESC TO CANCEL",0
        ENDC
        even
