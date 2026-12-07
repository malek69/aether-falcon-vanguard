        section code,code
; ============================================================================
; PELNY PROLOG FABULARNY AETHER FALCON (3-AKTOWE INTRO WEKTOROWE HI-RES 3D)
; ============================================================================
fs2_run_full_prologue:
        movem.l d0-d7/a0-a4,-(sp)

        lea     af_vec_path_act1(pc),a1
        lea     fs2_intro_act1_texts(pc),a2
        move.w  #260,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        bsr.w   af_run_vec_scene_raw

        lea     af_vec_path_act2(pc),a1
        lea     fs2_intro_act2_texts(pc),a2
        move.w  #260,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        bsr.w   af_run_vec_scene_raw

        lea     af_vec_path_vespera(pc),a1
        lea     fs2_intro_act3_texts(pc),a2
        move.w  #260,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        bsr.w   af_run_vec_scene_raw

        bsr.w   fs2_stage_mis_briefing

        clr.w   user_zoom
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        clr.w   cam_yaw
        clr.w   cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        movem.l (sp)+,d0-d7/a0-a4
        rts

fs2_stage_mis_briefing:
        jsr     af_run_vector_briefing_ipc
        rts

fs2_intro_act1_texts:
        dc.l    af_in_a1_0,af_in_a1_1,af_in_a1_2,af_in_a1_3
fs2_intro_act2_texts:
        dc.l    af_in_a2_0,af_in_a2_1,af_in_a2_2,af_in_a2_3
fs2_intro_act3_texts:
        dc.l    af_in_a3_0,af_in_a3_1,af_in_a3_2,af_in_a3_3

        ifd LANG_PL
af_in_a1_0:  dc.b "ROK 2367 // SEKTOR SOLIS",0
af_in_a1_1:  dc.b "AKT I: WEZEL NADPRZESTRZENNY",0
af_in_a1_2:  dc.b "SYGNAL ALARMOWY Z RUBIEZY GTVA",0
af_in_a1_3:  dc.b "[OGIEN / LMB] DALEJ",0

af_in_a2_0:  dc.b "FLOTA KORSARZY // SD LUCIFER",0
af_in_a2_1:  dc.b "AKT II: UDERZENIE KAELENA VANE",0
af_in_a2_2:  dc.b "SZESC SEKTOROW POD BLOKADA WROGA",0
af_in_a2_3:  dc.b "[OGIEN / LMB] DALEJ",0

af_in_a3_0:  dc.b "LOTNISKOWIEC TCS AETHER",0
af_in_a3_1:  dc.b "AKT III: ESKADRA VANGUARD",0
af_in_a3_2:  dc.b "START MYSLIWCOW AETHER FALCON",0
af_in_a3_3:  dc.b "[OGIEN / LMB] ODPRAWA 3D",0
        else
af_in_a1_0:  dc.b "YEAR 2367 // SOLIS SECTOR",0
af_in_a1_1:  dc.b "ACT I: SUBSPACE JUMP NODE",0
af_in_a1_2:  dc.b "DISTRESS BEACON FROM GTVA RIM",0
af_in_a1_3:  dc.b "[FIRE / LMB] CONTINUE",0

af_in_a2_0:  dc.b "CORSAIR ARMADA // SD LUCIFER",0
af_in_a2_1:  dc.b "ACT II: KAELEN VANE STRIKE",0
af_in_a2_2:  dc.b "SIX SECTORS UNDER ENEMY SIEGE",0
af_in_a2_3:  dc.b "[FIRE / LMB] CONTINUE",0

af_in_a3_0:  dc.b "CARRIER TCS AETHER",0
af_in_a3_1:  dc.b "ACT III: VANGUARD SQUADRON",0
af_in_a3_2:  dc.b "SCRAMBLE AETHER FALCON FIGHTERS",0
af_in_a3_3:  dc.b "[FIRE / LMB] TACTICAL BRIEF",0
        endif
        even

fs2_wait_release:
        btst    #6,CIAAPRA
        beq.s   fs2_wait_release
        move.b  #$ff,kbd_held_raw
        rts

        section fastram_data,data
        even
af_sys_idx:     dc.b 0
af_planet_vis:  dc.b 1
af_world_seed:  dc.w 2384
        section code,code
