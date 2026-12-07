        section code,code
; ============================================================================
; PELNY PROLOG FABULARNY AETHER FALCON (3-AKTOWE INTRO HI-RES 640x256 3D)
; Wykorzystuje natywnie skompilowany VectorCutscene3D (EngineIPCBlock "VECT")
; ============================================================================
fs2_run_full_prologue:
        movem.l d0-d7/a0-a4,-(sp)

        ; AKT 1: WEZEL NADPRZESTRZENNY GTVA — SEKTOR SOLIS
        lea     af_vec_path_act1(pc),a1
        lea     fs2_intro_act1_texts(pc),a2
        move.w  #140,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        move.l  #1,d2
        jsr     af_run_vec_tunnel_phase

        ; AKT 2: INWAZJA FLOTY KORSARZY KAELENA VANE (SD LUCIFER)
        lea     af_vec_path_act2(pc),a1
        lea     fs2_intro_act2_texts(pc),a2
        move.w  #140,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        move.l  #2,d2
        jsr     af_run_vec_tunnel_phase

        ; AKT 3: START ESKADRY VANGUARD Z LOTNISKOWCA TCS AETHER
        lea     af_vec_path_vespera(pc),a1
        lea     fs2_intro_act3_texts(pc),a2
        move.w  #140,d0
        move.w  #(IPC_F_KEEP_AUDIO|IPC_F_ALLOW_SKIP),d1
        move.l  #3,d2
        jsr     af_run_vec_tunnel_phase

        ; Przywroc AGA i otworz czysta Odprave Taktyczna Hangaru TCS AETHER
        jsr     af_restore_aga_aura_display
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

fs2_wait_release:
        btst    #6,CIAAPRA
        beq.s   fs2_wait_release
        move.b  #$ff,kbd_held_raw
        rts

fs2_intro_act1_texts: dc.l af_in_a1_0,af_in_a1_1,af_in_a1_2,af_in_a1_3
fs2_intro_act2_texts: dc.l af_in_a2_0,af_in_a2_1,af_in_a2_2,af_in_a2_3
fs2_intro_act3_texts: dc.l af_in_a3_0,af_in_a3_1,af_in_a3_2,af_in_a3_3

        ifd LANG_PL
af_in_a1_0: dc.b "ROK 2384 // SEKTOR SOLIS",0
af_in_a1_1: dc.b "AKT I: WEZEL NADPRZESTRZENNY GTVA",0
af_in_a1_2: dc.b "TRANSMISJA ALARMOWA Z RUBIEZY",0
af_in_a1_3: dc.b "",0
af_in_a2_0: dc.b "FLOTA KORSARZY // SD LUCIFER",0
af_in_a2_1: dc.b "AKT II: UDERZENIE KAELENA VANE",0
af_in_a2_2: dc.b "SZESC SEKTOROW POD BLOKADA WROGA",0
af_in_a2_3: dc.b "",0
af_in_a3_0: dc.b "LOTNISKOWIEC TCS AETHER",0
af_in_a3_1: dc.b "AKT III: ESKADRA VANGUARD DO BOJU",0
af_in_a3_2: dc.b "PRZYGOTOWAC MYSLIWCE DO STARTU",0
af_in_a3_3: dc.b "",0
        else
af_in_a1_0: dc.b "YEAR 2384 // SOLIS SECTOR",0
af_in_a1_1: dc.b "ACT I: GTVA SUBSPACE JUMP NODE",0
af_in_a1_2: dc.b "DISTRESS BEACON FROM OUTER RIM",0
af_in_a1_3: dc.b "",0
af_in_a2_0: dc.b "CORSAIR ARMADA // SD LUCIFER",0
af_in_a2_1: dc.b "ACT II: KAELEN VANE STRIKE",0
af_in_a2_2: dc.b "SIX SECTORS UNDER ENEMY SIEGE",0
af_in_a2_3: dc.b "",0
af_in_a3_0: dc.b "CARRIER TCS AETHER",0
af_in_a3_1: dc.b "ACT III: VANGUARD WING SCRAMBLE",0
af_in_a3_2: dc.b "LAUNCHING INTERCEPTOR SQUADRON",0
af_in_a3_3: dc.b "",0
        endif
        even

        section fastram_data,data
        even
fs2_pr_timer:   dc.w 0
af_sys_idx:     dc.b 0
af_planet_vis:  dc.b 1
af_world_seed:  dc.w 2384
        section code,code
