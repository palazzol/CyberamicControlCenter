        .area   region1 (ABS)

;
;       Pizza Time Theatre
;       Main Stage Program - Sync version
;       Version 017-0120-01 "stg 3m dif live sync" (afd8)
;
;       Same program as the 03bb sync test version, plus:
;         settings block at 0x1000 (board 7/8 idle lights, satellite light option,
;           auto-run delay - 3 minutes in this image)
;         6850 master reset before setting the control register
;         INITBRDS loads boards 7/8 (lights) from the settings instead of clearing them
;         channel 0x3E letter 'A' also drives board 3B/4B bit 5 (CHNL_3E)
;         satellite start: main stage audio off and board 5B set as soon as "S1" is sent
;       IRQ-driven 1ms timer (6532 U18)
;       Tape directory on track 1: "$A(" + track count + track types "DRBCSIR)"
;         (if no directory is found, a fixed track layout is used)
;       PROG arms the stage; NEXT / SKIP / DIAG / CHEER / B'DAY / INTRO / SPEC select
;       Auto-run (next 'R' show) while the PROG light is on, delay from CFG_AUTORUN
;       Satellite stage (King/Beagles sync builds) on the 6850 UART:
;         sends "S1" start / "S2" lights on / "S3" lights off
;         receives "M1" playing / "M2" waiting
;         shows alternate between the main stage and the satellite
;       Idle animations on boards 1-5 (AUPDATE tables)
;       AGC mic logic (measured in the background while idle)
;       Serial protocol: channel bytes 0x22-0x3F, command letters 0x40-0x7F
;
; UART / satellite stage
UART_CNT        = 0x0030    ; UARTSEND repeat counter
SAT_TURN        = 0x0031    ; 0 = satellite plays next, else main stage
UART_RESULT     = 0x0032    ; UARTRECV result: 0 none, 1 "M1", 2 "M2"
UART_RBYTE      = 0x0033    ; UART routine recv byte (0 or 1)
; Animation table pointers (2 bytes each)
APTR_B2         = 0x0034    ; board 2 animation table pointer
APTR_B5         = 0x0036    ; board 5 animation table pointer
APTR_B1         = 0x0038    ; board 1 animation table pointer
APTR_B4         = 0x003A    ; board 4 animation table pointer
APTR_B3         = 0x003C    ; board 3 animation table pointer
; Animation timers (0.1s, decremented by IRQ)
ATIMER_B1       = 0x003E    ; board 1 animation timer
ATIMER_B2       = 0x003F    ; board 2 animation timer
ATIMER_B5       = 0x0040    ; board 5 animation timer
ATIMER_B4       = 0x0041    ; board 4 animation timer
ATIMER_B3       = 0x0042    ; board 3 animation timer
; Tape directory
DIRIDX_R        = 0x0044    ; last directory index used, 'R' shows
DIRIDX_B        = 0x0045    ; last directory index used, 'B' (B'DAY)
DIRIDX_C        = 0x0046    ; last directory index used, 'C' (CHEER)
DIRIDX_S        = 0x0047    ; last directory index used, 'S' (SPEC)
DIRIDX_I        = 0x0048    ; last directory index used, 'I' (INTRO)
DIR_STATE       = 0x0049    ; 0x00 ok, 0x80 one error, 0xFF failed, 0x0F none
DIR_TYPE        = 0x004A    ; track type to search for
; IRQ timers
TIMER_1MS_A     = 0x004B    ; 1ms timer
TIMER_1MS_B     = 0x004C    ; 1ms timer
TIMER_1MS_C     = 0x004D    ; 1ms timer
TIMER_1MS_R     = 0x004E    ; 1ms timer, autoload to 100
TIMER_100MS_A   = 0x004F    ; 0.1s timer
TIMER_100MS_B   = 0x0050    ; 0.1s timer
TIMER_100MS_C   = 0x0051    ; 0.1s timer
TIMER_100MS_R   = 0x0052    ; 0.1s timer, autoload to 100
TIMER_10S       = 0x0053    ; 10s timer
TRACK_CTR       = 0x0055    ; track counter (current tape position)
SEEK_TRK        = 0x0056    ; track to seek to / play
SEQ_TRK         = 0x0057    ; next show track (no directory)
BDAY_CTR        = 0x0058    ; B'DAY track rotation 0-2 (no directory)
ZEROCROSS_CTR   = 0x0059    ; zero crossing counter
BTN_STATE       = 0x005A    ; button debounce state (0x80/0x40/0x20/0)
BTN_NEW         = 0x005B    ; buttons pushed (active high)
LAMP_SAVE       = 0x005C    ; button lights when a special was selected
LAMP_BLINK      = 0x005D    ; special button light(s) to blink
AGC_LEVEL       = 0x005E    ; agc mic level
AGC_LAST        = 0x005F    ; previous agc mic level
AGC_SAMPLES     = 0x0060    ; agc mic sample counter
AGC_ACCUM       = 0x0061    ; agc mic level accumulator
AGC_GAIN        = 0x0062    ; agc calculated gain value
AGC_STATE       = 0x0063    ; agc measurement: 0 start, 0x7F busy, 0xFF done
CURR_CHANNEL    = 0x0064    ; current channel byte (0x22-0x3F)
TAPE_BYTE       = 0x0065    ; storage for incoming serial byte (& 0x7F)
CURR_PORT       = 0x0066    ; current channel port address (2 bytes)
SOL_MASK        = 0x0068    ; bitmask for solenoids
BLINK_5B        = 0x0069    ; board 5B shadow, bits 1-5 flash
PULSE_6A        = 0x006A    ; board 6A shadow, bit 2 pulsed
CUE_STATE       = 0x006B    ; 0 not cued, 3 cueing, 2 cue timeout, 0x80 cued
CHNL_VEC        = 0x006C    ; channel handler address (2 bytes)
DIR_TABLE       = 0x0070    ; [0] = track count, [n] = type of track n

        .include "../../include/ptt6502.def"

        .org    0x1000

;
;       Settings
;
CFG_LIGHT7A:
        .db     0xA8                                    ; board 7A idle lights
CFG_LIGHT7B:
        .db     0x14                                    ; board 7B idle lights
CFG_LIGHT8A:
        .db     0x1F                                    ; board 8A idle lights
CFG_LIGHT8B:
        .db     0x00                                    ; board 8B idle lights
CFG_SATLIGHT:
        .db     0x01                                    ; 0 = board 5B = 0x41 while the satellite plays
CFG_AUTORUN:
        .db     0x12                                    ; auto-run delay, x 10s (0x12 = 3 minutes)
CFG_UNUSED:
        .db     0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 ; not used
;
;       IRQ handler
;
IRQ:
        pha
        lda     U18_edge_detect_control_DI_pos          ; clear PA7 flag
        lda     U19_edge_detect_control_DI_pos          ; clear PA7 flag
        lda     #0x7D                                   ; expire every 125*8=1000us=1ms
        sta     U18_1D                                  ; div by 8, enable interrupt
        lda     TIMER_1MS_A                             ; decrement the 1ms timers (stop at 0)
        beq     L1022
        dec     TIMER_1MS_A
L1022:
        lda     TIMER_1MS_B
        beq     L1028
        dec     TIMER_1MS_B
L1028:
        lda     TIMER_1MS_C
        beq     L102E
        dec     TIMER_1MS_C
L102E:
        dec     TIMER_1MS_R                             ; 100 msec yet?
        bne     L1074
        lda     #0x64
        sta     TIMER_1MS_R
        lda     TIMER_100MS_A                           ; decrement the 0.1s timers (stop at 0)
        beq     L103C
        dec     TIMER_100MS_A
L103C:
        lda     TIMER_100MS_B
        beq     L1042
        dec     TIMER_100MS_B
L1042:
        lda     TIMER_100MS_C
        beq     L1048
        dec     TIMER_100MS_C
L1048:
        lda     ATIMER_B1                               ; decrement the animation timers (0.1s)
        beq     L104E
        dec     ATIMER_B1
L104E:
        lda     ATIMER_B2
        beq     L1054
        dec     ATIMER_B2
L1054:
        lda     ATIMER_B5
        beq     L105A
        dec     ATIMER_B5
L105A:
        lda     ATIMER_B4
        beq     L1060
        dec     ATIMER_B4
L1060:
        lda     ATIMER_B3
        beq     L1066
        dec     ATIMER_B3
L1066:
        dec     TIMER_100MS_R                           ; 10 secs yet?
        bne     L1074
        lda     #0x64
        sta     TIMER_100MS_R
        lda     TIMER_10S                               ; decrement the 10s timer (stop at 0)
        beq     L1074
        dec     TIMER_10S
L1074:
        pla
        rti
;
;       Main Program Start
;
RESET:
        cld                                             ; No decimal mode
        sei                                             ; Disable interrupts during init
        ldx     #0xF0                                   ; Stack is at 0x01F0
        txs
        lda     #0x00                                   ; Clear RAM
        ldx     #0x10                                   ; from 0x0010 to 0x007F
ZERORAM:
        sta     RAM_start,x
        inx
        cpx     #0x80
        bne     ZERORAM
        lda     #0x00                                   ; Initialize these registers to 0x00
        sta     transport_control_reg_a                 ; Clear transport control A, select DDRA
        sta     U18_PORTB                               ; All button lights off
        sta     audio_control_reg_a                     ; Clear audio control A, select DDRA
        sta     audio_control_reg_b                     ; Clear audio control B, select DDRB
        sta     U18_edge_detect_control_DI_pos          ; Detect PROG button release
        sta     U19_edge_detect_control_DI_pos          ; Detect AGC8 rising edge
        sta     U18_06                                  ; Enable PROG falling edge irq
        sta     U19_06                                  ; Enable AGC8 falling edge irq
        sta     transport_control_reg_b                 ; Clear transport control B, select DDRB
        sta     U18_DDRA                                ; Buttons are inputs
        lda     #0x02
        sta     U19_DDRA                                ; AGC and MIKESW are inputs, RESET Light output
        sta     U19_PORTA                               ; turn on RESET button light
        lda     #0xFF
        sta     audio_periph$ddr_reg_b                  ; DAC08 outputs
        sta     U18_DDRB                                ; Button lights are outputs
        sta     U19_DDRB                                ; CPU card lights are outputs
        lda     #0xFC
        sta     transport_periph$ddr_reg_b              ; transport control, chip control are outputs, PB1 & PB0 inputs
        lda     #0x2E
        sta     transport_control_reg_a                 ; transport CA2 is Read strobe (~DDR), set IRQA bit on ~DR low to high
        sta     transport_control_reg_b                 ; transport CB2 is Write strobe (~THRL), set IRQB bit on CB1 low to high
        lda     #0x3C
        sta     audio_control_reg_b                     ; CB2 high - Disable Tape Audio
        sta     audio_control_reg_a                     ; CA2 high - Disable BG Audio
        lda     #0x10
        sta     audio_periph$ddr_reg_b                  ; DAC08 (mic gain) initial value
        sta     U19_PORTB                               ; show it on CPU LEDs (LED 5)
        lda     #0x00
        sta     AGC_LEVEL                               ; AGC_LEVEL = 0
        lda     #0x64                                   ; 100 - init 1 msec master counter
        sta     TIMER_1MS_R
        cli
        sta     U18_1C                                  ; start 6532 timer (0x64 x 1us, irq on); IRQ then reloads for 1ms
        lda     #0x03
        sta     UART_02                                 ; 6850 Master Reset
        nop                                             ; Wait a bit
        lda     #0x09                                   ; 000 010 01 = div by 16, 7E1, no interrupts
        sta     UART_02                                 ; 6850 control (no master reset in this version)
        jsr     AUTOINIT                                ; init animation tables and timers
        jsr     INITBRDS                                ; init boards
        lda     #0x02
        sta     U19_PORTA                               ; turn on RESET light
        lda     #'3
        jsr     UARTSEND                                ; send "S3" (all lights off) to satellite
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP tape
        lda     #0x28                                   ; 4 seconds
        sta     TIMER_100MS_A
L1106:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_100MS_A
        bne     L1106                                   ; for 4 seconds
        jsr     INITBRDS                                ; init boards
        jsr     AUDIO_IDLE                              ; background audio on
        lda     U18_PORTA                               ; read buttons, active low
        eor     #0xFF                                   ; now active high
        cmp     #0x10                                   ; DIAG pushed?
        bne     REWIND                                  ; if not, jump ahead
        lda     #0xFF                                   ; DIAG pushed: all lights on
        sta     board_7_periph$ddr_reg_a                ; boards 7/8 (lights)
        sta     board_7_periph$ddr_reg_b
        sta     board_8_periph$ddr_reg_a
        sta     board_8_periph$ddr_reg_b
        sta     U18_PORTB                               ; and all button lights
;
;       DIAG held at power up: lights on, satellite lights on, forever
;
DIAGLOOP:
        lda     #'2
        jsr     UARTSEND                                ; send "S2" (all lights on) to satellite
        jmp     DIAGLOOP                                ; forever
;
;       Rewind and find the start of the tape
;
REWIND:
        lda     #TAPEMODE_REWIND
        jsr     TAPECMD                                 ; REWIND tape
        lda     TRACK_CTR                               ; (0 here)
        sta     U19_PORTB                               ; show track number on CPU LEDs
L113B:
        lda     #0x00
        sta     ZEROCROSS_CTR                           ; counter to zero
L113F:
        lda     transport_periph$ddr_reg_b              ; clear CB1 (tone edge) flag
        lda     #0x0A
        sta     TIMER_1MS_A                             ; set a 10ms timer
        inc     ZEROCROSS_CTR                           ; count transitions
        lda     ZEROCROSS_CTR
        cmp     #0x64
        bcs     FINDTRK                                 ; happened 100 times, tape is at the beginning, jump ahead
L114E:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_1MS_A
        beq     L113B                                   ; 10ms without an edge, start over
        lda     transport_control_reg_b                 ; transport CB1 rising edge?
        bpl     L114E                                   ; if not, keep waiting
        jmp     L113F
;
;       Find track 1 and read the tape directory
;
FINDTRK:
        lda     #TAPEMODE_FFWD
        jsr     TAPECMD                                 ; FFWD tape
        lda     #0x19                                   ; 2.5 secs
        sta     TIMER_100MS_A
L1166:
        jsr     AUPDATE
        lda     TIMER_100MS_A
        bne     L1166
        lda     #0x00
        sta     TRACK_CTR                               ; tape is before track 1
        lda     #0x01
        sta     SEEK_TRK                                ; seek track 1 (directory)
        sta     SEQ_TRK                                 ; first sequential track
        jsr     SEEKTRK                                 ; move to track 1
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY tape
        jsr     CUETRK                                  ; play until data carrier, then stop
        lda     #0x96                                   ; 15 seconds
        sta     TIMER_100MS_A                           ; timeout for the directory
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY tape
        jsr     TAPECMD                                 ; PLAY tape (again)
READDIR:
        jsr     GETDIRBYTE                              ; loop until '$' (0x24) received
        cmp     #'$
        bne     READDIR
L1195:
        jsr     GETDIRBYTE                              ; eat any additional '$' received
        cmp     #'$
        beq     L1195
        and     #0x3F                                   ; track letter -> track number
        cmp     SEEK_TRK                                ; is it track 1?
        beq     DIRSTART                                ; yes, read the directory
        jmp     RESET                                   ; else start over
;
        lda     #0x00                                   ; unreachable
        sta     DIR_STATE
DIRSTART:
        jsr     GETDIRBYTE                              ; eat chars until a '(' (0x28)
        cmp     #'(
        bne     DIRSTART
        jsr     GETDIRBYTE                              ; get the track count
        cmp     #0x47                                   ; 'G'-'Y' = 7-25 tracks
        bcc     DIRERR
        cmp     #0x5A
        bcs     DIRERR
        and     #0x1F                                   ; count = letter & 0x1F
        ldx     #0x00
        ldy     #0x00                                   ; y = index into DIRTYPES
; process 0x47 to 0x59 which is now 0x07 to 0x19
DIRLOOP:
        sta     DIR_TABLE,x                             ; DIR_TABLE[0] = count, DIR_TABLE[n] = type of track n
        inx
        jsr     GETDIRBYTE                              ; get the next track type
        cmp     DIRTYPES,y                              ; same type as the previous track?
        beq     DIRLOOP                                 ; yes, store it
        iny                                             ; else it must be the next type in DIRTYPES
        cmp     DIRTYPES,y
        bne     DIRERR                                  ; out of order, error
        cpy     #0x07                                   ; reached the ')' terminator?
        bne     DIRLOOP                                 ; no, store it
        dex
        cpx     DIR_TABLE                               ; number of entries == count?
        bne     DIRERR                                  ; no, error
        lda     #0x00
        sta     DIR_STATE                               ; directory OK
        jmp     READY
;
DIRERR:
        lda     DIR_STATE
        beq     DIRRETRY                                ; first error, retry
DIRFAIL:
        lda     #0xFF
        sta     DIR_STATE                               ; second error, give up
        sta     U18_PORTB                               ; all button lights on
        sta     U19_PORTB                               ; all CPU LEDs on
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP tape
        jmp     DIRFAIL                                 ; hang here forever
;
DIRRETRY:
        lda     #0x80
        sta     DIR_STATE                               ; remember one error
        jmp     DIRSTART                                ; look for the next '('
;
;       Track types, in the order they appear in the directory
;
DIRTYPES:
        .ascii  "DRBCSIR)"
;
;       Read a byte from the tape, with timeout
;
GETDIRBYTE:
        lda     TIMER_100MS_A
        beq     DIRTIMEOUT                              ; timed out?
        lda     transport_control_reg_a                 ; Wait for Transport Byte
        bpl     GETDIRBYTE
        lda     transport_periph$ddr_reg_a              ; Read Transport Byte
        and     #0x7F
        rts
;
DIRTIMEOUT:
        lda     DIR_STATE
        beq     L121D                                   ; no errors yet?
        jmp     DIRFAIL                                 ; else give up
;
L121D:
        lda     #0x0F
        sta     DIR_STATE                               ; no directory - use the fixed track layout
        lda     #0x02
        sta     SEQ_TRK                                 ; first show is track 2
        pla                                             ; discard GETDIRBYTE return address
        pla
;
;       Ready to run - wait on track 2
;
READY:
        jsr     AUTOINIT                                ; restart animations
        lda     #0x02
        sta     SEEK_TRK
        jsr     SEEKTRK                                 ; move to track 2
        lda     #0x00
        sta     U19_PORTA                               ; turn off RESET light
        lda     #0x00
        sta     AGC_STATE                               ; start an AGC mic measurement
;
;       Idle loop
;
IDLE:
        lda     CFG_AUTORUN                             ; auto-run delay from the settings
        sta     TIMER_10S                               ; start the auto-run timer
IDLE1S:
        lda     #0x0A                                   ; 1 second (not tested in this loop)
        sta     TIMER_100MS_A
IDLELOOP:
        jsr     AUPDATE                                 ; run animations
        lda     AGC_STATE
        bmi     CUECHK                                  ; AGC measurement done?
        jsr     AGCMICRD                                ; no, keep sampling the mic
CUECHK:
        lda     CUE_STATE
        bmi     BTNCHK                                  ; 0x80: tape is cued, check buttons
        bne     L1264                                   ; 0x02/0x03: cueing in progress / timed out
        lda     #0x64                                   ; 10 secs
        sta     TIMER_100MS_B                           ; 0x00: start cueing, with a timeout
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY tape
        lda     #0x03
        sta     CUE_STATE                               ; cueing
        lda     #0xA0                                   ; 160 ms
        sta     TIMER_1MS_B
L1264:
        lda     CUE_STATE
        ror     a
        bcc     L1274                                   ; not cueing
        lda     TIMER_100MS_B                           ; 10s timeout?
        bne     L1274
        lda     #0x02
        sta     CUE_STATE                               ; timed out, give up
        jmp     SELCLR
;
L1274:
        lda     transport_periph$ddr_reg_b
        ror     a                                       ; carrier (PB0)?
        bcs     L127E
        lda     #0xA0                                   ; no carrier: restart 160 ms
        sta     TIMER_1MS_B
L127E:
        lda     TIMER_1MS_B
        bne     L1293                                   ; 160 ms of carrier yet?
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP tape at the start of the data
        lda     #0x80
        sta     CUE_STATE                               ; cued
SELCLR:
        lda     #0x80
        and     U18_PORTB
        sta     U18_PORTB                               ; turn off all but PROG light
L1293:
        lda     CUE_STATE
        ror     a
        bcs     IDLELOOP                                ; still cueing, loop
BTNCHK:
        jsr     BTNSCAN                                 ; read and debounce buttons
        jsr     AGCUPD
        lda     BTN_STATE
        bne     IDLELOOP                                ; wait for debounce to finish
        lda     U18_PORTB
        bpl     IDLE                                    ; PROG light off: idle, hold the auto-run timer
        rol     a
        rol     a
        bcc     L12AE
        jmp     SKIPSHOW                                ; SKIP light on
;
L12AE:
        rol     a
        bcc     L12B4
        jmp     NEXTSHOW                                ; NEXT light on
;
L12B4:
        rol     a
        bcc     L12BA
        jmp     DIAGSHOW                                ; DIAG light on
;
L12BA:
        and     #0xF0                                   ; SPEC/INTRO/B'DAY/CHEER lights
        beq     NOSEL
        jmp     SPECSHOW                                ; one of them is on
;
NOSEL:
        jsr     UARTRECV                                ; listen to the satellite for 0.2s
        lda     UART_RESULT
        cmp     #0x01                                   ; satellite playing ("M1")?
        beq     L12D8
        jsr     AUDIO_IDLE                              ; background audio on
        lda     #0x40
        sta     board_5_periph$ddr_reg_b                ; board 5 PB6 on (idle)
        lda     TIMER_10S
        beq     NEXTSHOW                                ; auto-run timer expired: play the next show
        jmp     IDLELOOP
;
L12D8:
        jmp     IDLE                                    ; satellite playing: restart the auto-run timer
;
;       DIAG selected - play track 1
;
DIAGSHOW:
        lda     #0x01                                   ; DIAG: play track 1
        sta     SEEK_TRK
        jsr     SEEKTRK
        jsr     CUETRK                                  ; play until data carrier, then stop
        jsr     PLAYTRK                                 ; play it
        inc     SEEK_TRK
        jsr     SEEKFWD                                 ; then move to track 2
        jmp     IDLE
;
;       Start a show on the satellite stage
;
SATSHOW:
        inc     SAT_TURN                                ; main stage plays next time
        jsr     UARTRECV                                ; listen to the satellite for 0.2s
        lda     UART_RESULT
        cmp     #0x02                                   ; satellite waiting ("M2")?
        beq     SATSTART
        jmp     IDLELOOP                                ; no answer, try again later
;
SATSTART:
        lda     #'1
        jsr     UARTSEND                                ; send "S1" - start the satellite show
        jsr     AUDIO_OFF                               ; main stage audio off
        lda     CFG_SATLIGHT                            ; satellite light option
        bne     L130F
        lda     #0x41
        sta     board_5_periph$ddr_reg_b                ; board 5 PB6+PB0 on (satellite show)
L130F:
        lda     #0x28                                   ; 4 seconds
        sta     TIMER_100MS_A
L1313:
        jsr     AUPDATE
        lda     TIMER_100MS_A
        bne     L1313
        jsr     UARTRECV                                ; listen to the satellite for 0.2s
        lda     UART_RESULT
        cmp     #0x01                                   ; satellite playing ("M1")?
        beq     SATPLAYING
        jsr     AUDIO_IDLE                              ; background audio back on
        lda     #0x40
        sta     board_5_periph$ddr_reg_b                ; board 5 PB6 on (idle)
        jmp     IDLELOOP
;
SATPLAYING:
        lda     U18_PORTB
        and     #0x80
        sta     U18_PORTB                               ; turn off all but PROG light
        jmp     IDLE
;
;       NEXT selected (or auto-run) - play the next show
;
NEXTSHOW:
        lda     SAT_TURN
        beq     SATSHOW                                 ; satellite's turn?
        lda     DIR_STATE
        cmp     #0x0F
        beq     NEXTSEQ                                 ; no directory
        lda     #'R                                     ; find the next 'R' show
        sta     DIR_TYPE
        ldx     DIRIDX_R
        jsr     FINDTYPE
        stx     DIRIDX_R
        lda     #0xA0                                   ; PROG and NEXT lights on, others off
        sta     U18_PORTB
        jsr     SEEKTRK                                 ; seek to it
        jsr     CUETRK                                  ; play until data carrier, then stop
L1358:
        jsr     AUPDATE
        jsr     UARTRECV                                ; listen to the satellite for 0.2s
        lda     UART_RESULT
        cmp     #0x02                                   ; satellite waiting ("M2")?
        beq     L1368
        cmp     #0x01                                   ; satellite playing ("M1")? keep waiting
        beq     L1358
L1368:
        lda     #0x00
        sta     SAT_TURN                                ; satellite's turn next
        jsr     PLAYTRK                                 ; play the show
ADVTRK:
        lda     SEEK_TRK
        cmp     DIR_TABLE                               ; last track?
        bcs     WRAPTRK
        inc     SEEK_TRK
        jsr     SEEKFWD                                 ; cue up the next track
        jmp     IDLE
;
WRAPTRK:
        lda     #0x02                                   ; wrap to track 2
        sta     SEEK_TRK
        jsr     SEEKREV                                 ; rewind to it
        jmp     IDLE
;
SKIPSHOW:
        lda     DIR_STATE
        cmp     #0x0F
        beq     ADVSEQ
        jmp     ADVTRK                                  ; SKIP: just move to the next track
;
SPECSHOW:
        lda     DIR_STATE
        cmp     #0x0F
        beq     SPECSEQ
        jmp     SPECDIR
;
NEXTSEQ:
        lda     #0xA0
        sta     U18_PORTB                               ; PROG and NEXT lights on, others off
        lda     SEQ_TRK                                 ; next sequential show
        sta     SEEK_TRK
        jsr     SEEKTRK                                 ; seek to it
        jsr     CUETRK                                  ; play until data carrier, then stop
L13A8:
        jsr     AUPDATE
        jsr     UARTRECV                                ; listen to the satellite for 0.2s
        lda     UART_RESULT
        cmp     #0x02                                   ; satellite waiting ("M2")?
        beq     L13B8
        cmp     #0x01                                   ; satellite playing ("M1")? keep waiting
        beq     L13A8
L13B8:
        lda     #0x00
        sta     SAT_TURN                                ; satellite's turn next
        jsr     PLAYTRK                                 ; play the show
ADVSEQ:
        lda     SEQ_TRK
        cmp     SEEK_TRK
        bne     L13E6                                   ; played a special, not the next show
        inc     SEQ_TRK
        lda     SEQ_TRK
        cmp     #0x06                                   ; tracks 6-11 are specials, skip them
        beq     L13E1
        cmp     #0x10                                   ; tracks 16-21 are specials, skip them
        beq     L13E1
        cmp     #0x1A                                   ; past track 25?
        bne     L13E6
        lda     #0x02                                   ; wrap to track 2
        sta     SEQ_TRK
        lda     #0x02
        sta     U19_PORTA                               ; turn on RESET light
        jmp     READY
;
L13E1:
        clc
        adc     #0x06
        sta     SEQ_TRK
L13E6:
        inc     SEEK_TRK
        jsr     SEEKFWD                                 ; cue up the next track
        jmp     IDLE
;
;       Special selected, no directory: fixed track numbers
;
SPECSEQ:
        lda     U18_PORTB
        sta     LAMP_SAVE                               ; remember the lights
        and     #0x0F
        sta     LAMP_BLINK                              ; selected special light(s)
        ror     a
        bcc     L13FE                                   ; not CHEER
        lda     #0x09                                   ; CHEER = track 9
        bne     L141D
L13FE:
        ror     a
        bcc     L1414                                   ; not B'DAY
        clc
        lda     #0x06                                   ; B'DAY = tracks 6,7,8 in rotation
        adc     BDAY_CTR
        inc     BDAY_CTR
        ldx     BDAY_CTR
        cpx     #0x03
        bcc     L141D
        ldx     #0x00
        stx     BDAY_CTR
        beq     L141D
L1414:
        ror     a
        bcc     L141B                                   ; not INTRO
        lda     #0x0B                                   ; INTRO = track 11
        bne     L141D
L141B:
        lda     #0x0A                                   ; SPEC = track 10
L141D:
        ldx     SEQ_TRK
        cpx     #0x0E                                   ; in the second half of the tape?
        bcc     L1426
        clc
        adc     #0x0A                                   ; use tracks 16-21 instead
L1426:
        sta     SEEK_TRK
;
;       Cue up the special, wait for its button to be pushed again
;
SPECCUE:
        jsr     SEEKTRK                                 ; seek to the selected track
        jsr     CUETRK                                  ; play until data carrier, then stop
        jsr     AUDIO_IDLE                              ; background audio on
L1431:
        jsr     AUPDATE
        jsr     UARTRECV                                ; listen to the satellite for 0.2s
        lda     UART_RESULT
        cmp     #0x02                                   ; satellite waiting ("M2")?
        beq     SPECWAIT
        cmp     #0x01                                   ; satellite playing ("M1")? keep waiting
        beq     L1431
SPECWAIT:
        lda     #0x3C                                   ; 60 x 10s = 10 minutes
        sta     TIMER_10S                               ; start a 10 minute timeout
L1445:
        lda     #0xFA                                   ; 250ms
        sta     TIMER_1MS_B
L1449:
        jsr     BTNSCAN                                 ; Wait for the selected button to be pushed again
        lda     BTN_STATE
        bne     SPECBTN                                 ; button pushed
        lda     TIMER_10S
        beq     SPECABORT                               ; timed out, cancel
        jsr     AUPDATE
        lda     TIMER_1MS_B
        bne     L1449
        lda     U18_PORTB
        eor     LAMP_BLINK                              ; blink the selected light(s)
        sta     U18_PORTB
        bne     L1445                                   ; (always)
SPECBTN:
        jsr     AUPDATE
        jsr     BTNSCAN
        lda     BTN_STATE
        bne     SPECBTN                                 ; wait for debounce to finish
        lda     U18_PORTB
        cmp     LAMP_SAVE                               ; same lights as when selected?
        beq     SPECPLAY                                ; yes, play it
SPECABORT:
        jmp     IDLE1S                                  ; no (PROG or another button), cancel
;
SPECPLAY:
        jsr     PLAYTRK                                 ; play the show
        inc     SEEK_TRK
        jsr     SEEKFWD                                 ; cue up the next track
        jmp     IDLE
;
;       Special selected, with directory
;
SPECDIR:
        lda     U18_PORTB
        sta     LAMP_SAVE                               ; remember the lights
        and     #0x0F
        sta     LAMP_BLINK                              ; selected special light(s)
        ror     a
        bcc     L1493
        jmp     SEL_CHEER                               ; CHEER
;
L1493:
        ror     a
        bcc     L1499
        jmp     SEL_BDAY                                ; B'DAY
;
L1499:
        ror     a
        bcc     L149F
        jmp     SEL_INTRO                               ; INTRO
;
L149F:
        jmp     SEL_SPEC                                ; SPEC
;
SEL_BDAY:
        lda     #'B                                     ; find the next 'B' (B'DAY) track
        sta     DIR_TYPE
        ldx     DIRIDX_B
        jsr     FINDTYPE
        stx     DIRIDX_B
        jmp     SPECCUE
;
SEL_CHEER:
        lda     #'C                                     ; find the next 'C' (CHEER) track
        sta     DIR_TYPE
        ldx     DIRIDX_C
        jsr     FINDTYPE
        stx     DIRIDX_C
        jmp     SPECCUE
;
SEL_SPEC:
        lda     #'S                                     ; find the next 'S' (SPEC) track
        sta     DIR_TYPE
        ldx     DIRIDX_S
        jsr     FINDTYPE
        stx     DIRIDX_S
        jmp     SPECCUE
;
SEL_INTRO:
        lda     #'I                                     ; find the next 'I' (INTRO) track
        sta     DIR_TYPE
        ldx     DIRIDX_I
        jsr     FINDTYPE
        stx     DIRIDX_I
        jmp     SPECCUE
;
;       Find the next directory entry of type DIR_TYPE after x
;
FINDTYPE:
        inx                                             ; next directory entry
        cpx     #0x1F                                   ; past entry 30?
        bne     L14E1
        ldx     #0x02                                   ; wrap to track 2
L14E1:
        lda     DIR_TABLE,x                             ; DIR_TABLE,x - note: x >= 0x10 reaches I/O space (0x80+)
        cmp     DIR_TYPE                                ; the type we want?
        bne     FINDTYPE
        stx     SEEK_TRK                                ; found, seek to it
        rts
;
;       Seek the tape to track SEEK_TRK
;
SEEKTRK:
        lda     SEEK_TRK                                ; A = seek track
        cmp     TRACK_CTR
        bcc     L14F6                                   ; if seek track < last track, rewind
        beq     L14F5                                   ; if seek track = last track, return
        jsr     SEEKFWD                                 ; if seek track > last track, ffwd
L14F5:
        rts
;
L14F6:
        jsr     SEEKREV
        rts
;
SEEKFWD:
        lda     #TAPEMODE_FFWD
        jsr     TAPECMD                                 ; FFWD Tape
        jsr     WAITTONE                                ; wait for the next track marker
        inc     TRACK_CTR
        lda     TRACK_CTR
        sta     U19_PORTB                               ; show track number on CPU LEDs
        lda     SEEK_TRK
        cmp     TRACK_CTR
        bne     SEEKFWD
        jsr     ALIGNTRK                                ; back up to the start of the track
        rts
;
SEEKREV:
        inc     TRACK_CTR                               ; rewinding: the marker of the current track comes first
L1515:
        lda     #TAPEMODE_REWIND
        jsr     TAPECMD                                 ; REWIND Tape
        jsr     WAITTONE                                ; wait for the previous track marker
        dec     TRACK_CTR
        lda     TRACK_CTR
        sta     U19_PORTB                               ; show track number on CPU LEDs
        lda     SEEK_TRK
        cmp     TRACK_CTR
        bne     L1515
        jsr     ALIGNFWD                                ; forward to the start of the track
        rts
;
;       Back up to the start of the track marker
;
ALIGNTRK:
        lda     #TAPEMODE_REWIND
        jsr     TAPECMD                                 ; REWIND Tape
        jsr     WAITTONE                                ; back over the track marker
        lda     #0x03                                   ; 0.3 secs
        sta     TIMER_100MS_A
L153A:
        jsr     AUPDATE
        lda     TIMER_100MS_A
        bne     L153A
ALIGNFWD:
        lda     #TAPEMODE_FFWD
        jsr     TAPECMD                                 ; FFWD Tape
        jsr     WAITTONE                                ; forward to the track marker
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP Tape
        rts
;
;       Cue the tape: play until data carrier, then stop
;
CUETRK:
        lda     CUE_STATE                               ; already cued?
        bmi     L1586
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY Tape
        lda     #0xFA                                   ; 250 msec
        sta     TIMER_1MS_A
L155C:
        jsr     AUPDATE
        lda     TIMER_1MS_A
        bne     L155C                                   ; wait 250 msec
L1563:
        jsr     AUPDATE
        lda     transport_periph$ddr_reg_b              ; wait for carrier
        ror     a
        bcc     L1563
        lda     #0xA0                                   ; 160 msec
        sta     TIMER_1MS_A
L1570:
        lda     transport_periph$ddr_reg_b
        ror     a
        bcc     L155C                                   ; carrier lost, start over
        jsr     AUPDATE
        lda     TIMER_1MS_A
        bne     L1570                                   ; until 160 msec of consecutive carrier
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP tape at the start of the data
        lda     #0x80
        sta     CUE_STATE                               ; cued
L1586:
        rts
;
;       Wait for a track marker tone during FFWD/REWIND
;       (33 zero crossings, each within 20ms)
;
WAITTONE:
        lda     TRACK_CTR
        sta     U19_PORTB                               ; show track number on CPU LEDs
L158C:
        lda     #0x00
        sta     ZEROCROSS_CTR
L1590:
        lda     transport_periph$ddr_reg_b              ; clear CB1 (tone edge) flag
        lda     #0x14
        sta     TIMER_1MS_A                             ; set a 20ms timer
        inc     ZEROCROSS_CTR
        lda     ZEROCROSS_CTR
        cmp     #0x21                                   ; wait for 33 rising edges, each within 20ms window
        bcs     L15AE                                   ; found, exit
L159F:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_1MS_A
        beq     L158C                                   ; 20 msec without an edge, start over
        lda     transport_control_reg_b                 ; transport CB1 rising edge?
        bpl     L159F                                   ; if not, keep waiting
        jmp     L1590
;
L15AE:
        rts
;
;       Send Transport command for 0.250 sec
;       (Unified)
;
TAPECMD:
        sta     transport_periph$ddr_reg_b              ; enable output line
        lda     #0xFA
        sta     TIMER_1MS_A
L15B6:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_1MS_A
        bne     L15B6
        lda     transport_periph$ddr_reg_b
        and     #TAPEMODE_REWIND | #TAPEMODE_FFWD       ; Is it a REWIND or FFWD?
        bne     L15CB                                   ; Yes, go to exit
        lda     #0x00                                   ; else unassert STOP or PLAY
        sta     transport_periph$ddr_reg_b              ; and then exit
        sta     CUE_STATE                               ; STOP/PLAY: tape is no longer cued
L15CB:
        rts
;
;       Read and debounce the buttons
;
BTNSCAN:
        lda     BTN_STATE
        bne     L15F9                                   ; debounce in progress
        lda     U18_PORTA                               ; read buttons, active low
        eor     #0xFF                                   ; now active high
        beq     L15F8                                   ; nothing pushed, jump to exit
        sta     BTN_NEW                                 ; buffer buttons (active high) in BTN_NEW
        bpl     L15E4                                   ; PROG not pushed, jump
        eor     U18_PORTB                               ; PROG pushed: toggle the lights of all pushed buttons
        sta     U18_PORTB
        jmp     L15F0
;
L15E4:
        lda     U18_PORTB
        and     #0x80
        beq     L15F8                                   ; ignore other buttons unless the PROG light is on
        ora     BTN_NEW                                 ; light the pushed buttons
        sta     U18_PORTB
L15F0:
        lda     #0x80
        sta     BTN_STATE                               ; debounce state 0x80: pushed
        lda     #0x14                                   ; 20 msec
        sta     TIMER_1MS_A
L15F8:
        rts
;
L15F9:
        lda     BTN_STATE
        rol     a
        bcc     L1607                                   ; state 0x80?
        lda     TIMER_1MS_A                             ; 20 msec yet?
        bne     L1622
        lda     #0x40                                   ; state 0x40: wait for release
        sta     BTN_STATE
        rts
;
L1607:
        rol     a
        bcc     L161A                                   ; state 0x40?
        lda     U18_PORTA                               ; read buttons, active low
        eor     #0xFF                                   ; now active high
        bne     L1622                                   ; something pushed, exit
        lda     #0x20
        sta     BTN_STATE                               ; state 0x20: released
        lda     #0x14
        sta     TIMER_1MS_A                             ; 20 msec
        rts
;
L161A:
        lda     TIMER_1MS_A                             ; state 0x20: 20 msec yet?
        bne     L1622
        lda     #0x00
        sta     BTN_STATE                               ; state 0: done
L1622:
        rts
;
;        Do AGC Mic Logic
;
AGCUPD:
        lda     U19_PORTA                               ; read AGC knob
        eor     #0xFF                                   ; invert the bits
        lsr     a                                       ; get into lower nibble
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     AGC_LEVEL                               ; add audio level to it
        tax
        lda     AGCTABLE,x                              ; and get the table value
        sta     AGC_GAIN                                ; store this value in AGC_GAIN
        lda     TIMER_1MS_C                             ; 10ms timer expired?
        bne     L164F                                   ; no, just update CPU Leds
        lda     #0x0A
        sta     TIMER_1MS_C                             ; restart 10ms timer
        lda     AGC_GAIN                                ; every 10ms, adjust gain by 1 if needed
        cmp     audio_periph$ddr_reg_b                  ; compare with current value
        bcc     L164C
        beq     L164F
        inc     audio_periph$ddr_reg_b                  ; increase value
        jmp     L164F
;
L164C:
        dec     audio_periph$ddr_reg_b                  ; decrease value
L164F:
        lda     audio_periph$ddr_reg_b                  ; update CPU leds with value
        sta     U19_PORTB
        rts
;
;       Measure the AGC mic level in the background
;       Average of 8 samples, 1 per second, averaged with the previous level
;
AGCMICRD:
        lda     AGC_STATE                               ; measurement started?
        bne     L166F
        lda     #0x7F
        sta     AGC_STATE                               ; start: measuring
        jsr     AUDIO_OFF                               ; audio off while measuring
        lda     #0x0A
        sta     TIMER_100MS_C                           ; 1 second per sample
        lda     AGC_LEVEL
        sta     AGC_LAST                                ; keep the previous level
        lda     #0x00
        sta     AGC_ACCUM                               ; init agc accumulator
        sta     AGC_SAMPLES                             ; init agc sample counter
L166F:
        lda     TIMER_100MS_C
        bne     L168F                                   ; 1 second yet?
        lda     #0x0A
        sta     TIMER_100MS_C
        lda     AGC_SAMPLES
        cmp     #0x08                                   ; 8 samples?
        beq     L1690                                   ; yes - jump to final calculation
        inc     AGC_SAMPLES                             ; increment the sample counter
        ldx     #0x09
        sec
        lda     audio_periph$ddr_reg_a                  ; read the agc mic level
L1685:
        rol     a
        dex
        bcc     L1685
        clc
        txa                                             ; 8=high bit7, 0=no high bits
        adc     AGC_ACCUM                               ; add it into AGC_ACCUM (do this 8 times)
        sta     AGC_ACCUM
L168F:
        rts
;
L1690:
        lsr     AGC_ACCUM                               ; divide by 8 (average of 8 samples)
        lsr     AGC_ACCUM
        lsr     AGC_ACCUM
        lda     AGC_ACCUM
        clc
        adc     AGC_LAST
        lsr     a                                       ; average with the previous level
        sta     AGC_LEVEL                               ; store agc value in AGC_LEVEL
        lda     #0x00
        sta     AGC_ACCUM
        sta     AGC_SAMPLES
        lda     #0xFF
        sta     AGC_STATE                               ; measurement done
        jmp     AUDIO_IDLE                              ; background audio back on
;
;   AGC table
;
AGCTABLE:
        .db     0x03, 0x04, 0x06, 0x08
        .db     0x10, 0x16, 0x20, 0x2D
        .db     0x40, 0x5A, 0x80, 0xBF
        .db     0xFF, 0xFF, 0xFF, 0xFF
        .db     0xFF
;
;       Init boards
;
INITBRDS:
        ldx     #0x00
NEXTBRD:
        lda     #0x30
        sta     board_1_control_reg_a,x                 ; boardX CA2 low, DDR select
        sta     board_1_control_reg_b,x                 ; boardX CB2 low, DDR select
        lda     #0xFF
        sta     board_1_periph$ddr_reg_a,x              ; all A pins to outputs
        sta     board_1_periph$ddr_reg_b,x              ; all B pins to outputs
        lda     #0x34
        sta     board_1_control_reg_a,x                 ; A peripheral selected
        sta     board_1_control_reg_b,x                 ; B peripheral selected
        lda     #0x00
        sta     board_1_periph$ddr_reg_a,x              ; A solenoids off
        sta     board_1_periph$ddr_reg_b,x              ; B solenoids off
        inx
        inx
        inx
        inx
        cpx     #0x18                                   ; do for boards 1-6
        bcc     NEXTBRD
        lda     #0x30                                   ; boards 7/8: CA2/CB2 low, DDR select
        sta     board_7_control_reg_a
        sta     board_7_control_reg_b
        sta     board_8_control_reg_a
        sta     board_8_control_reg_b
        lda     #0xFF                                   ; all pins outputs
        sta     board_7_periph$ddr_reg_a
        sta     board_7_periph$ddr_reg_b
        sta     board_8_periph$ddr_reg_a
        sta     board_8_periph$ddr_reg_b
        lda     #0x34                                   ; peripheral selected
        sta     board_7_control_reg_a
        sta     board_7_control_reg_b
        sta     board_8_control_reg_a
        sta     board_8_control_reg_b
        lda     CFG_LIGHT7A                             ; boards 7/8 idle lights from the settings
        sta     board_7_periph$ddr_reg_a
        lda     CFG_LIGHT7B
        sta     board_7_periph$ddr_reg_b
        lda     CFG_LIGHT8A
        sta     board_8_periph$ddr_reg_a
        lda     CFG_LIGHT8B
        sta     board_8_periph$ddr_reg_b
        lda     #0x24
        sta     CURR_CHANNEL                            ; no channel selected (0x24 is ignored)
        lda     #0x00
        sta     CURR_PORT+1                             ; high byte of the port pointer
        sta     BLINK_5B                                ; clear the board 5B shadow
        sta     PULSE_6A                                ; clear the board 6A shadow
        lda     transport_periph$ddr_reg_a              ; Clear Transport Byte flag
        ldy     #0x00
        rts
;
;       Listen to the satellite for 0.2s: UART_RESULT = 1 for "M1", 2 for "M2"
;
UARTRECV:
        lda     #0x00
        sta     UART_RBYTE                              ; clear UART receive state
        lda     #0x02
        sta     TIMER_100MS_A                           ; listen for 0.2 secs
L172A:
        lda     UART_02                                 ; read 6850 status
        and     #0x05                                   ; status: bit 0 = RDRF (rcv data), bit 2 = DCD
        beq     L1750
        lda     UART_RBYTE
        bne     L1741
        lda     UART_01
        cmp     #'M                                     ; 'M' - 1st byte of a status?
        bne     L1750
        inc     UART_RBYTE
        jmp     L1750
;
L1741:
        lda     #0x00
        sta     UART_RBYTE
        lda     UART_01
        cmp     #'1                                     ; '1' - "M1" = satellite playing
        beq     L175C
        cmp     #'2                                     ; '2' - "M2" = satellite waiting
        beq     L1760
L1750:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_100MS_A
        bne     L172A
        lda     #0x00                                   ; no status received
L1759:
        sta     UART_RESULT                             ; UART_RESULT = 0, 1 or 2
        rts
;
L175C:
        lda     #0x01
        bne     L1759
L1760:
        lda     #0x02
        bne     L1759
;
;       Send "S" + A to the satellite, 4 times
;
UARTSEND:
        pha
        lda     #0x02
        sta     TIMER_100MS_A                           ; 0.2s timeout
        lda     #0x04
        sta     UART_CNT                                ; send 4 times
        pla
L176E:
        pha
        jsr     AUPDATE                                 ; run animations
        lda     #'S
        jsr     UARTPUTC
        pla
        jsr     UARTPUTC                                ; then the parameter
        dec     UART_CNT
        bne     L176E
        rts
;
UARTPUTC:
        pha
L1781:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_100MS_A
        beq     L178F                                   ; timed out, send anyway
        lda     UART_02                                 ; read 6850 status
        and     #0x02                                   ; status bit 1 = TDRE (transmit data register empty)
        beq     L1781
L178F:
        pla
        sta     UART_01                                 ; send it
        rts
;
;       Play a show
;
PLAYTRK:
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY tape
        jsr     TAPECMD                                 ; PLAY tape
L179C:
        lda     transport_control_reg_a                 ; Wait for '$' (0x24), the track header
        asl     a
        bcc     L179C
        lda     transport_periph$ddr_reg_a              ; Read Transport Byte
        and     #0x7F
        cmp     #'$
        bne     L179C
L17AB:
        lda     transport_control_reg_a                 ; eat any additional '$' received
        asl     a
        bcc     L17AB
        lda     transport_periph$ddr_reg_a              ; Read Transport Byte
        and     #0x7F
        cmp     #'$
        beq     L17AB
        and     #0x3F                                   ; ('A'-'Z')(0x41-0x5A) -> (0x01-0x1A)(1-26)
        cmp     SEEK_TRK                                ; is it the track we want?
        beq     STARTSHOW
        jmp     RESET                                   ; no, start over
;
STARTSHOW:
        jsr     INITBRDS                                ; init the boards
        jsr     AUDIO_SHOW                              ; tape audio on
        lda     #0x41
        sta     board_5_periph$ddr_reg_b                ; board 5 PB6+PB0 on (show running)
PLAYLOOP:
        lda     transport_control_reg_a                 ; Wait for Transport Byte
        asl     a
        bcc     L17E4
        lda     transport_periph$ddr_reg_a              ; Read Transport Byte
        and     #0x7F
        sta     TAPE_BYTE                               ; store byte in TAPE_BYTE
        cmp     #0x22
        bcc     PLAYLOOP                                ; ignore if < 0x22
        cmp     #0x40
        bcs     CMDDISP                                 ; jump if >= 0x40
        sta     CURR_CHANNEL                            ; it is a new channel (0x22-0x3F)
L17E4:
        jmp     PLAYCHK                                 ; check for 1ms tick
;
;       Command letter received - call the handler for the current channel
;
CMDDISP:
        lda     CURR_CHANNEL                            ; command letter (0x40-0x7F): use the current channel
        and     #0x7E
        sec
        sbc     #0x22
        tax                                             ; x = (CURR_CHANNEL & 0x7E) - 0x22
        lda     CHNLTBL,x                               ; look up its handler
        sta     CHNL_VEC
        lda     CHNLTBL+1,x
        sta     CHNL_VEC+1
        jsr     CHNLJMP                                 ; call the channel handler
        jmp     PLAYLOOP
;
CHNLJMP:
        jmp     [CHNL_VEC]                              ; INFO: indirect jump
;
;       Process the command letter in TAPE_BYTE for the channel in CURR_CHANNEL
;       (or, at PROCCMDA, for the channel row in A)
;       Looks the letter up in the channel's 8 CMDTBL entries to get a bit,
;       then sets/clears that bit at [CURR_PORT] per CURR_CHANNEL bit 0
;       Returns carry set if found, carry clear if not
;       Handles 0x26/0x27, 0x32/0x33, 0x3E/0x3F
;
PROCCMD:
        lda     CURR_CHANNEL                            ; read the current channel byte
PROCCMDA:
        sec
        sbc     #0x26                                   ; row = (channel - 0x26) / 2
        lsr     a
        tay                                             ; y = row
        lda     PORTTBL,y
        sta     CURR_PORT                               ; port address for this row, from PORTTBL
        tya
        asl     a
        asl     a
        asl     a
        tay                                             ; y = row * 8 (offset into CMDTBL)
        lda     #0x01
        sta     SOL_MASK                                ; start with bit 0 in SOL_MASK
        lda     TAPE_BYTE                               ; get the command letter
L1819:
        cmp     CMDTBL,y                                ; find it in this channel's 8 letters
        beq     SETSOL
        iny
        asl     SOL_MASK                                ; now SOL_MASK has the right bit
        bcc     L1819
        clc                                             ; code not found, return
        rts
;
SETSOL:
        ldy     #0x00                                   ; code found
        lda     CURR_CHANNEL                            ; channel byte
        lsr     a                                       ; get bottom bit on/off into carry
        lda     SOL_MASK                                ; get bitmask
        bcs     L1836                                   ; if on, jump ahead
        eor     #0xFF
        and     [CURR_PORT],y                           ; off: clear the bit
L1832:
        sta     [CURR_PORT],y                           ; set bit in [CURR_PORT]
        sec                                             ; code found
        rts
;
L1836:
        ora     [CURR_PORT],y                           ; on: set the bit
        jmp     L1832
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x28 (board 6B)
;
CHNL_3A:
        jsr     PROCCMD
        bcc     L1841
        rts
;
L1841:
        lda     #0x28
        jmp     PROCCMDA
;
;       Channel 0x22/0x23 - extended codes, one bit each
;
CHNL_22:
        lda     TAPE_BYTE
        cmp     #0x40
        bcc     L1862                                   ; < 0x40, ignore
        cmp     #0x60
        bcs     L1862                                   ; >= 0x60, ignore
        sec
        sbc     #0x40                                   ; range is 0x00 to 0x1f now
        asl     a
        tay
        lda     EXTTBL,y                                ; port address from EXTTBL
        sta     CURR_PORT
        lda     EXTTBL+1,y                              ; bit mask from EXTTBL
        sta     SOL_MASK
        jmp     SETSOL                                  ; set or clear it
;
L1862:
        rts
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x30 (board 5B flash)
;
CHNL_2A:
        jsr     PROCCMD
        bcs     L186D
        lda     #0x30
        jsr     PROCCMDA
L186D:
        rts
;
CHNL_38:
        rts
;
;       Housekeeping during the show (every 1ms tick)
;
PLAYCHK:
        lda     U18_edge_detect_control_DI_pos          ; 6532 interrupt flags: bit 7 = timer
        bmi     PLAYTICK                                ; polled-timer leftover, see notes
        jmp     PLAYLOOP
;
PLAYTICK:
        jsr     AGCUPD
        lda     transport_periph$ddr_reg_b
        lsr     a                                       ; carrier (PB0)?
        bcc     L1884
        lda     #0x06
        sta     TIMER_1MS_A                             ; carrier: restart 6 msec timeout
L1884:
        lda     TIMER_1MS_A
        beq     ENDSHOW                                 ; carrier lost: show is over
        lda     U18_PORTA                               ; read buttons, active low
        and     #0x40                                   ; SKIP button pushed?
        bne     PULSE6A                                 ; if not, jump ahead
ENDSHOW:
        jsr     INITBRDS                                ; End of show: init the boards
        jsr     AUTOINIT                                ; restart animations
        jsr     AUDIO_OFF                               ; audio off
        lda     #0x00
        sta     AGC_STATE                               ; measure the mic again
        rts
;
;       Pulse board 6A bit 2: 17ms on / 43ms off, 10s max
;
PULSE6A:
        lda     PULSE_6A
        tax
        and     #0x04                                   ; bit 2 commanded on?
        beq     L18B4
        lda     TIMER_1MS_B
        cmp     #0x2B                                   ; first 17 ms of the period: leave it
        bcs     L18BF
        cmp     #0x00                                   ; end of 60 ms period: restart
        beq     L18B8
        txa                                             ; rest of the period: bit 2 off
        and     #0xFB
        jmp     L18BD
;
L18B4:
        lda     #0x64                                   ; bit 2 off: re-arm the 10 s limit
        sta     TIMER_100MS_A
L18B8:
        lda     #0x3C                                   ; 60 ms period
        sta     TIMER_1MS_B
        txa
L18BD:
        sta     board_6_periph$ddr_reg_a                ; output to board 6A
L18BF:
        lda     PULSE_6A
        and     #0x04
        beq     BLINK5B
        lda     TIMER_100MS_A
        bne     BLINK5B                                 ; on for 10 secs?
        lda     PULSE_6A
        and     #0xFB
        sta     PULSE_6A                                ; yes, turn bit 2 off
;
;       Flash board 5B bits 1-5: 0.6s on / 0.6s off
;
BLINK5B:
        lda     BLINK_5B
        and     #0x3E                                   ; bits to flash
        sta     SOL_MASK
        bne     L18DB
L18D7:
        lda     #0x0C                                   ; 1.2 sec period
        sta     TIMER_100MS_B
L18DB:
        lda     TIMER_100MS_B
        cmp     #0x07
        bcs     L18E9                                   ; first 0.6 sec: on
        cmp     #0x00
        beq     L18D7                                   ; end of period: restart
        lda     #0x00
        sta     SOL_MASK                                ; last 0.6 sec: off
L18E9:
        lda     board_5_periph$ddr_reg_b
        and     #0xC1                                   ; keep bits 0, 6 and 7
        ora     SOL_MASK
        sta     board_5_periph$ddr_reg_b                ; output to board 5B
        jmp     PLAYLOOP
;
;       Audio modes
;       X = audio CRA, Y = audio CRB, A = boards 1-6 port B, stacked = boards 1-6 CRB
;
AUDIO_SHOW:
        lda     #0x34                                   ; boards 1-6 CB2 low
        pha
        lda     #0x40                                   ; boards 1-6 PB6 on
        ldy     #0x34                                   ; CB2 low - Enable Tape Audio
        ldx     #0x3C                                   ; CA2 high - Disable BG Audio
        bne     AUDIO_SET
AUDIO_IDLE:
        lda     #0x34                                   ; boards 1-6 CB2 low
        pha
        lda     #0x00                                   ; boards 1-6 port B off
        ldy     #0x3C                                   ; CB2 high - Disable Tape Audio
        ldx     #0x34                                   ; CA2 low - Enable BG Audio
        bne     AUDIO_SET
AUDIO_OFF:
        lda     #0x3C                                   ; boards 1-6 CB2 high
        pha
        lda     #0x00                                   ; boards 1-6 port B off
        ldy     #0x3C                                   ; CB2 high - Disable Tape Audio
        ldx     #0x3C                                   ; CA2 high - Disable BG Audio
AUDIO_SET:
        stx     audio_control_reg_a
        sty     audio_control_reg_b
        ldx     #0x00
        jsr     SETBRDB                                 ; boards 1-6 port B = A
        pla
        ldx     #0x01
        jsr     SETBRDB                                 ; boards 1-6 control B = stacked value
        rts
;
SETBRDB:
        sta     board_1_periph$ddr_reg_b,x
        inx
        inx
        inx
        inx
        cpx     #0x17                                   ; boards 1-6
        bcc     SETBRDB
        rts
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x2C (board 3B)
;
CHNL_34:
        jsr     PROCCMD
        bcc     L1936
        rts
;
L1936:
        lda     #0x2C
        jmp     PROCCMDA
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x2E (board 4B)
;
CHNL_3C:
        jsr     PROCCMD
        bcc     L1941
        rts
;
L1941:
        lda     #0x2E
        jmp     PROCCMDA
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x40 (board 2B)
;
CHNL_36:
        jsr     PROCCMD
        bcc     L194C
        rts
;
L194C:
        lda     #0x40
        jmp     PROCCMDA
;
;       Channel 0x3E/0x3F: board 1B, and letter 'A' also drives board 3B/4B bit 5
;
CHNL_3E:
        jsr     PROCCMD                                 ; Channel 0x3E/0x3F: board 1B
        lda     TAPE_BYTE
        cmp     #'A                                     ; letter 'A'?
        beq     L195B
        rts
;
L195B:
        lda     CURR_CHANNEL
        cmp     #0x3F                                   ; on?
        beq     L196E
        lda     board_3_periph$ddr_reg_b                ; 'A' off: clear bit 5 of boards 3B and 4B
        and     #0xDF
        sta     board_3_periph$ddr_reg_b
        lda     board_4_periph$ddr_reg_b
        and     #0xDF
        sta     board_4_periph$ddr_reg_b
        rts
;
L196E:
        lda     board_3_periph$ddr_reg_b                ; 'A' on: set bit 5 of boards 3B and 4B
        ora     #0x20
        sta     board_3_periph$ddr_reg_b
        lda     board_4_periph$ddr_reg_b
        ora     #0x20
        sta     board_4_periph$ddr_reg_b
        rts
;
;       Init the animation tables and timers
;
AUTOINIT:
        lda     #0xFA                                   ; board 1 timer: 25.0 secs
        sta     ATIMER_B1
        lda     #0xE6                                   ; board 2 timer: 23.0 secs
        sta     ATIMER_B2
        lda     #0xD2                                   ; board 5 timer: 21.0 secs
        sta     ATIMER_B5
        lda     #0xBE                                   ; board 4 timer: 19.0 secs
        sta     ATIMER_B4
        lda     #0xAA                                   ; board 3 timer: 17.0 secs
        sta     ATIMER_B3
        lda     #<ATABLE_B1
        sta     APTR_B1
        lda     #>ATABLE_B1
        sta     APTR_B1+1
        lda     #<ATABLE_B2
        sta     APTR_B2
        lda     #>ATABLE_B2
        sta     APTR_B2+1
        lda     #<ATABLE_B5
        sta     APTR_B5
        lda     #>ATABLE_B5
        sta     APTR_B5+1
        lda     #<ATABLE_B4
        sta     APTR_B4
        lda     #>ATABLE_B4
        sta     APTR_B4+1
        lda     #<ATABLE_B3
        sta     APTR_B3
        lda     #>ATABLE_B3
        sta     APTR_B3+1
        rts
;
;       Run the animations
;       Tables are (time, value) pairs, time in 0.1s counting down, 0xFF = end
;
AUPDATE:
        jsr     AUPD_B1                                 ; animate board 1
        jsr     AUPD_B2                                 ; animate board 2
        jsr     AUPD_B5                                 ; animate board 5
        jsr     AUPD_B4                                 ; animate board 4
        jsr     AUPD_B3                                 ; animate board 3
        rts
;
AUPD_B1:
        ldy     #0x00
        lda     [APTR_B1],y                             ; time of the next step
        cmp     #0xFF                                   ; end of table?
        beq     L19E7
        cmp     ATIMER_B1                               ; time reached?
        bne     L19E6                                   ; not yet
        iny
        lda     [APTR_B1],y                             ; value
        sta     board_1_periph$ddr_reg_a                ; output to board 1A
        clc                                             ; advance to the next step
        lda     APTR_B1
        adc     #0x02
        sta     APTR_B1
        lda     APTR_B1+1
        adc     #0x00
        sta     APTR_B1+1
L19E6:
        rts
;
L19E7:
        lda     #<ATABLE_B1                             ; end of table: start over
        sta     APTR_B1
        lda     #>ATABLE_B1
        sta     APTR_B1+1
        lda     #0xFA                                   ; 25.0 secs
        sta     ATIMER_B1
        jmp     L19E6
;
AUPD_B2:
        ldy     #0x00
        lda     [APTR_B2],y                             ; time of the next step
        cmp     #0xFF                                   ; end of table?
        beq     L1A15
        cmp     ATIMER_B2                               ; time reached?
        bne     L1A14                                   ; not yet
        iny
        lda     [APTR_B2],y                             ; value
        sta     board_2_periph$ddr_reg_a                ; output to board 2A
        clc                                             ; advance to the next step
        lda     APTR_B2
        adc     #0x02
        sta     APTR_B2
        lda     APTR_B2+1
        adc     #0x00
        sta     APTR_B2+1
L1A14:
        rts
;
L1A15:
        lda     #<ATABLE_B2                             ; end of table: start over
        sta     APTR_B2
        lda     #>ATABLE_B2
        sta     APTR_B2+1
        lda     #0xE6                                   ; 23.0 secs
        sta     ATIMER_B2
        jmp     L1A14
;
AUPD_B5:
        ldy     #0x00
        lda     [APTR_B5],y                             ; time of the next step
        cmp     #0xFF                                   ; end of table?
        beq     L1A43
        cmp     ATIMER_B5                               ; time reached?
        bne     L1A42                                   ; not yet
        iny
        lda     [APTR_B5],y                             ; value
        sta     board_5_periph$ddr_reg_a                ; output to board 5A
        clc                                             ; advance to the next step
        lda     APTR_B5
        adc     #0x02
        sta     APTR_B5
        lda     APTR_B5+1
        adc     #0x00
        sta     APTR_B5+1
L1A42:
        rts
;
L1A43:
        lda     #<ATABLE_B5                             ; end of table: start over
        sta     APTR_B5
        lda     #>ATABLE_B5
        sta     APTR_B5+1
        lda     #0xD2                                   ; 21.0 secs
        sta     ATIMER_B5
        jmp     L1A42
;
AUPD_B4:
        ldy     #0x00
        lda     [APTR_B4],y                             ; time of the next step
        cmp     #0xFF                                   ; end of table?
        beq     L1A71
        cmp     ATIMER_B4                               ; time reached?
        bne     L1A70                                   ; not yet
        iny
        lda     [APTR_B4],y                             ; value
        sta     board_4_periph$ddr_reg_a                ; output to board 4A
        clc                                             ; advance to the next step
        lda     APTR_B4
        adc     #0x02
        sta     APTR_B4
        lda     APTR_B4+1
        adc     #0x00
        sta     APTR_B4+1
L1A70:
        rts
;
L1A71:
        lda     #<ATABLE_B4                             ; end of table: start over
        sta     APTR_B4
        lda     #>ATABLE_B4
        sta     APTR_B4+1
        lda     #0xBE                                   ; 19.0 secs
        sta     ATIMER_B4
        jmp     L1A70
;
AUPD_B3:
        ldy     #0x00
        lda     [APTR_B3],y                             ; time of the next step
        cmp     #0xFF                                   ; end of table?
        beq     L1A9F
        cmp     ATIMER_B3                               ; time reached?
        bne     L1A9E                                   ; not yet
        iny
        lda     [APTR_B3],y                             ; value
        sta     board_3_periph$ddr_reg_a                ; output to board 3A
        clc                                             ; advance to the next step
        lda     APTR_B3
        adc     #0x02
        sta     APTR_B3
        lda     APTR_B3+1
        adc     #0x00
        sta     APTR_B3+1
L1A9E:
        rts
;
L1A9F:
        lda     #<ATABLE_B3                             ; end of table: start over
        sta     APTR_B3
        lda     #>ATABLE_B3
        sta     APTR_B3+1
        lda     #0xAA                                   ; 17.0 secs
        sta     ATIMER_B3
        jmp     L1A9E
;
;       Animation tables: (time, value) pairs, 0xFF = end
;
ATABLE_B1:
        .db     0xFA, 0x20
        .db     0xFA, 0x20
        .db     0xF6, 0x22
        .db     0xF5, 0x20
        .db     0xF5, 0x20
        .db     0xF3, 0x22
        .db     0xF2, 0x20
        .db     0xE5, 0x22
        .db     0xE5, 0x22
        .db     0xE2, 0x20
        .db     0xD2, 0x20
        .db     0xBE, 0x00
        .db     0xBC, 0x22
        .db     0xBB, 0x30
        .db     0xB9, 0x32
        .db     0xB9, 0x32
        .db     0xB7, 0x30
        .db     0xB6, 0x32
        .db     0xB5, 0x30
        .db     0xB4, 0x32
        .db     0xB4, 0x32
        .db     0xB3, 0x20
        .db     0xB3, 0x20
        .db     0xB1, 0xA0
        .db     0xB1, 0xA0
        .db     0xB0, 0xA2
        .db     0xAF, 0xA0
        .db     0xAF, 0xA6
        .db     0xAE, 0xA0
        .db     0xAE, 0xA6
        .db     0xAD, 0xA4
        .db     0xAC, 0xA0
        .db     0xAC, 0xA0
        .db     0xAB, 0xA0
        .db     0xAA, 0xA0
        .db     0xAA, 0xA0
        .db     0xA2, 0x80
        .db     0xA0, 0xA0
        .db     0xA0, 0xA0
        .db     0x8D, 0x80
        .db     0x8A, 0xA0
        .db     0x7E, 0x80
        .db     0x7B, 0xA0
        .db     0x79, 0xA4
        .db     0x78, 0xA0
        .db     0x77, 0xA4
        .db     0x76, 0xA0
        .db     0x75, 0xA4
        .db     0x74, 0xA0
        .db     0x73, 0xA4
        .db     0x72, 0xA0
        .db     0x71, 0xA4
        .db     0x70, 0xA0
        .db     0x6F, 0xA4
        .db     0x6E, 0xA0
        .db     0x6D, 0xA4
        .db     0x6C, 0xA0
        .db     0x69, 0x80
        .db     0x69, 0x80
        .db     0x67, 0xA0
        .db     0x5E, 0x20
        .db     0x58, 0x24
        .db     0x57, 0x20
        .db     0x57, 0x20
        .db     0x56, 0x24
        .db     0x55, 0x20
        .db     0x54, 0x24
        .db     0x54, 0x24
        .db     0x53, 0x20
        .db     0x52, 0x24
        .db     0x52, 0x24
        .db     0x50, 0x20
        .db     0x4F, 0x24
        .db     0x4E, 0x20
        .db     0x4D, 0x24
        .db     0x4C, 0x20
        .db     0x4C, 0x20
        .db     0x4B, 0x24
        .db     0x4A, 0x20
        .db     0x49, 0x20
        .db     0x49, 0x00
        .db     0x48, 0x20
        .db     0x47, 0x20
        .db     0x47, 0x20
        .db     0x46, 0x20
        .db     0x45, 0x24
        .db     0x45, 0x24
        .db     0x44, 0x20
        .db     0x42, 0x20
        .db     0x42, 0x20
        .db     0x37, 0x04
        .db     0x35, 0x20
        .db     0x2E, 0x04
        .db     0x2E, 0x04
        .db     0x2D, 0x20
        .db     0x23, 0x24
        .db     0x21, 0x20
        .db     0x17, 0x24
        .db     0x13, 0x00
        .db     0x11, 0x24
        .db     0x10, 0x30
        .db     0x07, 0x34
        .db     0x06, 0x30
        .db     0x05, 0x30
        .db     0xFF, 0xFF
;
ATABLE_B2:
        .db     0xD7, 0x22
        .db     0xD5, 0x20
        .db     0xC9, 0x22
        .db     0xC7, 0x20
        .db     0xC4, 0x24
        .db     0xC3, 0x20
        .db     0xC2, 0x24
        .db     0xC1, 0x20
        .db     0xBF, 0x24
        .db     0xBF, 0x24
        .db     0xBE, 0x20
        .db     0xBD, 0x24
        .db     0xBC, 0x20
        .db     0xBB, 0x24
        .db     0xBA, 0x20
        .db     0xB9, 0x20
        .db     0xB8, 0x24
        .db     0xB7, 0x20
        .db     0xB4, 0x00
        .db     0xB4, 0x00
        .db     0xB2, 0x20
        .db     0xA9, 0x20
        .db     0xA3, 0x20
        .db     0xA2, 0x20
        .db     0xA1, 0x20
        .db     0xA0, 0x20
        .db     0xA0, 0x20
        .db     0x9F, 0x20
        .db     0x9F, 0x20
        .db     0x9E, 0x20
        .db     0x9D, 0x24
        .db     0x9D, 0x24
        .db     0x9B, 0x20
        .db     0x9A, 0x24
        .db     0x99, 0x20
        .db     0x98, 0x20
        .db     0x97, 0x24
        .db     0x97, 0x24
        .db     0x95, 0x20
        .db     0x95, 0x20
        .db     0x94, 0x00
        .db     0x94, 0x00
        .db     0x93, 0x20
        .db     0x92, 0x00
        .db     0x92, 0x00
        .db     0x91, 0x20
        .db     0x90, 0x20
        .db     0x90, 0x20
        .db     0x8F, 0x20
        .db     0x8D, 0x20
        .db     0x8D, 0x20
        .db     0x81, 0x00
        .db     0x7F, 0x20
        .db     0x79, 0x00
        .db     0x79, 0x00
        .db     0x78, 0x20
        .db     0x76, 0x20
        .db     0x6B, 0x00
        .db     0x69, 0x20
        .db     0x5E, 0x00
        .db     0x5C, 0x20
        .db     0x5B, 0x30
        .db     0x52, 0x10
        .db     0x51, 0x30
        .db     0x50, 0x30
        .db     0x50, 0x30
        .db     0x4F, 0x20
        .db     0x4E, 0x20
        .db     0x4E, 0x20
        .db     0x4D, 0x20
        .db     0x46, 0xA0
        .db     0x45, 0xA0
        .db     0x3D, 0xA0
        .db     0x3D, 0xA0
        .db     0x39, 0x20
        .db     0x2A, 0x00
        .db     0x28, 0x20
        .db     0x1E, 0x00
        .db     0x1C, 0x22
        .db     0x1C, 0x22
        .db     0x1B, 0x20
        .db     0x1A, 0x22
        .db     0x19, 0x20
        .db     0x18, 0x22
        .db     0x18, 0x22
        .db     0x16, 0x20
        .db     0x15, 0x22
        .db     0x15, 0x22
        .db     0x14, 0xA0
        .db     0x13, 0xA2
        .db     0x11, 0xA0
        .db     0xFF, 0xFF
;
ATABLE_B5:
        .db     0xCD, 0x20
        .db     0xCC, 0x20
        .db     0xCB, 0x20
        .db     0xCB, 0x20
        .db     0xCA, 0x00
        .db     0xC9, 0x20
        .db     0xC9, 0x20
        .db     0xC8, 0x20
        .db     0xC1, 0xA0
        .db     0xC0, 0xA0
        .db     0xB8, 0xA0
        .db     0xB8, 0x20
        .db     0xB4, 0x20
        .db     0xA6, 0x00
        .db     0xA4, 0x20
        .db     0x99, 0x00
        .db     0x97, 0x22
        .db     0x97, 0x22
        .db     0x96, 0x20
        .db     0x95, 0x22
        .db     0x94, 0x20
        .db     0x93, 0x22
        .db     0x93, 0x22
        .db     0x91, 0x20
        .db     0x90, 0x20
        .db     0x90, 0x20
        .db     0x8D, 0xA0
        .db     0x8C, 0xA0
        .db     0x7D, 0xA2
        .db     0x7D, 0xA2
        .db     0x7B, 0xA0
        .db     0x7B, 0xA0
        .db     0x79, 0xA2
        .db     0x79, 0xA2
        .db     0x77, 0xA0
        .db     0x77, 0xA0
        .db     0x76, 0x80
        .db     0x75, 0xA0
        .db     0x6E, 0x20
        .db     0x67, 0x24
        .db     0x66, 0x20
        .db     0x65, 0x24
        .db     0x64, 0x20
        .db     0x63, 0x24
        .db     0x63, 0x24
        .db     0x61, 0x20
        .db     0x60, 0x24
        .db     0x5F, 0x20
        .db     0x5E, 0x20
        .db     0x5D, 0x24
        .db     0x5C, 0x20
        .db     0x5B, 0x24
        .db     0x5A, 0x20
        .db     0x59, 0x24
        .db     0x58, 0x20
        .db     0x56, 0x20
        .db     0x55, 0x04
        .db     0x54, 0x00
        .db     0x53, 0x24
        .db     0x52, 0x20
        .db     0x52, 0x20
        .db     0x4F, 0x24
        .db     0x4F, 0x24
        .db     0x4E, 0x30
        .db     0x4D, 0x30
        .db     0x47, 0x10
        .db     0x45, 0x30
        .db     0x35, 0x30
        .db     0x33, 0x10
        .db     0x31, 0x30
        .db     0x31, 0x30
        .db     0x1D, 0x20
        .db     0xFF, 0xFF
;
ATABLE_B4:
        .db     0xBE, 0x00
        .db     0xBC, 0x22
        .db     0xBB, 0x30
        .db     0xB9, 0x32
        .db     0xB9, 0x32
        .db     0xB7, 0x30
        .db     0xB6, 0x32
        .db     0xB5, 0x30
        .db     0xB4, 0x32
        .db     0xB4, 0x32
        .db     0xB3, 0x20
        .db     0xB3, 0x20
        .db     0xB1, 0xA0
        .db     0xB1, 0xA0
        .db     0xB0, 0xA2
        .db     0xAF, 0xA0
        .db     0xAF, 0xA6
        .db     0xAE, 0xA0
        .db     0xAE, 0xA6
        .db     0xAD, 0xA4
        .db     0xAC, 0xA0
        .db     0xAC, 0xA0
        .db     0xAB, 0xA0
        .db     0xAA, 0xA0
        .db     0xAA, 0xA0
        .db     0xA2, 0x80
        .db     0xA0, 0xA0
        .db     0xA0, 0xA0
        .db     0x8D, 0x80
        .db     0x8A, 0xA0
        .db     0x7E, 0x80
        .db     0x7B, 0xA0
        .db     0x79, 0xA4
        .db     0x78, 0xA0
        .db     0x77, 0xA4
        .db     0x76, 0xA0
        .db     0x75, 0xA4
        .db     0x74, 0xA0
        .db     0x73, 0xA4
        .db     0x72, 0xA0
        .db     0x71, 0xA4
        .db     0x70, 0xA0
        .db     0x6F, 0xA4
        .db     0x6E, 0xA0
        .db     0x6D, 0xA4
        .db     0x6C, 0xA0
        .db     0x69, 0x80
        .db     0x69, 0x80
        .db     0x67, 0xA0
        .db     0x5E, 0x20
        .db     0x58, 0x24
        .db     0x57, 0x20
        .db     0x57, 0x20
        .db     0x56, 0x24
        .db     0x55, 0x20
        .db     0x54, 0x24
        .db     0x54, 0x24
        .db     0x53, 0x20
        .db     0x52, 0x24
        .db     0x52, 0x24
        .db     0x50, 0x20
        .db     0x4F, 0x24
        .db     0x4E, 0x20
        .db     0x4D, 0x24
        .db     0x4C, 0x20
        .db     0x4C, 0x20
        .db     0x4B, 0x24
        .db     0x4A, 0x20
        .db     0x49, 0x20
        .db     0x49, 0x00
        .db     0x48, 0x20
        .db     0x47, 0x20
        .db     0x47, 0x20
        .db     0x46, 0x20
        .db     0x45, 0x24
        .db     0x45, 0x24
        .db     0x44, 0x20
        .db     0x42, 0x20
        .db     0x42, 0x20
        .db     0x37, 0x04
        .db     0x35, 0x20
        .db     0x2E, 0x04
        .db     0x2E, 0x04
        .db     0x2D, 0x20
        .db     0x23, 0x24
        .db     0x21, 0x20
        .db     0x17, 0x24
        .db     0x13, 0x00
        .db     0x11, 0x24
        .db     0x10, 0x30
        .db     0x07, 0x34
        .db     0x06, 0x30
        .db     0x05, 0x30
        .db     0xFF, 0xFF
;
ATABLE_B3:
        .db     0xA9, 0x20
        .db     0xA3, 0x20
        .db     0xA2, 0x20
        .db     0xA1, 0x20
        .db     0xA0, 0x20
        .db     0xA0, 0x20
        .db     0x9F, 0x20
        .db     0x9F, 0x20
        .db     0x9E, 0x20
        .db     0x9D, 0x24
        .db     0x9D, 0x24
        .db     0x9B, 0x20
        .db     0x9A, 0x24
        .db     0x99, 0x20
        .db     0x98, 0x20
        .db     0x97, 0x24
        .db     0x97, 0x24
        .db     0x95, 0x20
        .db     0x95, 0x20
        .db     0x94, 0x00
        .db     0x94, 0x00
        .db     0x93, 0x20
        .db     0x92, 0x00
        .db     0x92, 0x00
        .db     0x91, 0x20
        .db     0x90, 0x20
        .db     0x90, 0x20
        .db     0x8F, 0x20
        .db     0x8D, 0x20
        .db     0x8D, 0x20
        .db     0x81, 0x00
        .db     0x7F, 0x20
        .db     0x79, 0x00
        .db     0x79, 0x00
        .db     0x78, 0x20
        .db     0x76, 0x20
        .db     0x6B, 0x00
        .db     0x69, 0x20
        .db     0x5E, 0x00
        .db     0x5C, 0x20
        .db     0x5B, 0x30
        .db     0x52, 0x10
        .db     0x51, 0x30
        .db     0x50, 0x30
        .db     0x50, 0x30
        .db     0x4F, 0x20
        .db     0x4E, 0x20
        .db     0x4E, 0x20
        .db     0x4D, 0x20
        .db     0x46, 0xA0
        .db     0x45, 0xA0
        .db     0x3D, 0xA0
        .db     0x3D, 0xA0
        .db     0x39, 0x20
        .db     0x2A, 0x00
        .db     0x28, 0x20
        .db     0x1E, 0x00
        .db     0x1C, 0x22
        .db     0x1C, 0x22
        .db     0x1B, 0x20
        .db     0x1A, 0x22
        .db     0x19, 0x20
        .db     0x18, 0x22
        .db     0x18, 0x22
        .db     0x16, 0x20
        .db     0x15, 0x22
        .db     0x15, 0x22
        .db     0x14, 0xA0
        .db     0x13, 0xA2
        .db     0x11, 0xA0
        .db     0xFF, 0xFF
;
;       Jump Table - process command letters, by channel
;
CHNLTBL:
        .dw     CHNL_22                                 ; 0x22-23 extended codes: boards 7/8 lights, board 5B bit 0
        .dw     IGNORE                                  ; 0x24-25 ignored
        .dw     PROCCMD                                 ; 0x26-27 board 6A (bit 2 pulsed)
        .dw     IGNORE                                  ; 0x28-29 (row used as board 6B fallback)
        .dw     CHNL_2A                                 ; 0x2A-2B board 6B, else row 0x30 (board 5B flash)
        .dw     IGNORE                                  ; 0x2C-2D (row used as board 3B fallback)
        .dw     IGNORE                                  ; 0x2E-2F (row used as board 4B fallback)
        .dw     IGNORE                                  ; 0x30-31 (row used as board 5B flash fallback)
        .dw     PROCCMD                                 ; 0x32-33 board 1A
        .dw     CHNL_34                                 ; 0x34-35 board 3A, else row 0x2C (board 3B)
        .dw     CHNL_36                                 ; 0x36-37 board 2A, else row 0x40 (board 2B)
        .dw     CHNL_38                                 ; 0x38-39 ignored
        .dw     CHNL_3A                                 ; 0x3A-3B board 5A, else row 0x28 (board 6B)
        .dw     CHNL_3C                                 ; 0x3C-3D board 4A, else row 0x2E (board 4B)
        .dw     CHNL_3E                                 ; 0x3E-3F board 1B; letter 'A' also drives board 3B/4B bit 5
IGNORE:
        rts
;
;       Memory address codes
;
PORTTBL:
        .db     0x6A                                    ; 0x26 - board 6A via PULSE_6A
        .db     0x96                                    ; 0x28 - board 6B
        .db     0x96                                    ; 0x2A - board 6B
        .db     0x8A                                    ; 0x2C - board 3B
        .db     0x8E                                    ; 0x2E - board 4B
        .db     0x69                                    ; 0x30 - board 5B via BLINK_5B
        .db     0x80                                    ; 0x32 - board 1A
        .db     0x88                                    ; 0x34 - board 3A
        .db     0x84                                    ; 0x36 - board 2A
        .db     0x00                                    ; 0x38
        .db     0x90                                    ; 0x3A - board 5A
        .db     0x8C                                    ; 0x3C - board 4A
        .db     0x82                                    ; 0x3E - board 1B
        .db     0x86                                    ; 0x40 - board 2B
        .db     0x00                                    ; 0x42
        .db     0x00                                    ; 0x44
;
;       Extended codes for 0x22-0x23
;
EXTTBL:
        .db     0x9C, 0x01                              ; 0x40, board 8A
        .db     0x98, 0x02                              ; 0x41, board 7A
        .db     0x9C, 0x08                              ; 0x42, board 8A
        .db     0x9C, 0x04                              ; 0x43, board 8A
        .db     0x9C, 0x10                              ; 0x44, board 8A
        .db     0x98, 0x04                              ; 0x45, board 7A
        .db     0x98, 0x08                              ; 0x46, board 7A
        .db     0x9A, 0x20                              ; 0x47, board 7B
        .db     0x9A, 0x40                              ; 0x48, board 7B
        .db     0x9C, 0x20                              ; 0x49, board 8A
        .db     0x9C, 0x40                              ; 0x4A, board 8A
        .db     0x9C, 0x80                              ; 0x4B, board 8A
        .db     0x9A, 0x01                              ; 0x4C, board 7B
        .db     0x9A, 0x08                              ; 0x4D, board 7B
        .db     0x9A, 0x10                              ; 0x4E, board 7B
        .db     0x98, 0x40                              ; 0x4F, board 7A
        .db     0x98, 0x80                              ; 0x50, board 7A
        .db     0x9A, 0x02                              ; 0x51, board 7B
        .db     0x9A, 0x04                              ; 0x52, board 7B
        .db     0x98, 0x10                              ; 0x53, board 7A
        .db     0x98, 0x20                              ; 0x54, board 7A
        .db     0x9C, 0x02                              ; 0x55, board 8A
        .db     0x9E, 0x01                              ; 0x56, board 8B
        .db     0x9E, 0x08                              ; 0x57, board 8B
        .db     0x9E, 0x02                              ; 0x58, board 8B
        .db     0x98, 0x01                              ; 0x59, board 7A
        .db     0x00, 0x80                              ; 0x5A
        .db     0x9E, 0x04                              ; 0x5B, board 8B
        .db     0x9E, 0x10                              ; 0x5C, board 8B
        .db     0x9E, 0x20                              ; 0x5D, board 8B
        .db     0x9E, 0x40                              ; 0x5E, board 8B
        .db     0x92, 0x01                              ; 0x5F, board 5B
        .db     0x00, 0x00                              ; 0x60
;
;       8 bytes per command, starting with 0x26, 0x28...
;
CMDTBL:
        .db     'F,'E,'H,'A,'J,'L,'I,'B, 0, 0, 0,0x5C,'W,'X, 0, 0 ; 0x26, 0x28
        .db     'A,'F,'C, 0, 0, 0, 0, 0,'G,'B,'E,'F,'J,'K, 0, 0 ; 0x2A, 0x2C
        .db     'G,'B,'C,'E,'F,'J, 0, 0, 0,'J,'I,'M,'K,'L, 0, 0 ; 0x2E, 0x30
        .db     'A,'U,'C,'P,'I,'N,'T,'V,'A,'D,'C,'V,'I,'N,'H,'T ; 0x32, 0x34
        .db     'A,'H,'G,'P,'I,'N,'T,'V, 0, 0, 0, 0, 0, 0, 0, 0 ; 0x36, 0x38
        .db     'A,'D,'C,'P,'F,'N,'K,'L,'A,'H,'L,'D,'I,'N,'T,'V ; 0x3A, 0x3C
        .db     'A,'D,'C,'P,'I,'B, 0, 0,'B,'C,'D,'E,'F,'J, 0, 0 ; 0x3E, 0x40
;
;       Unused (zero filled)
;
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        .db     0x00,0x00,0x00,0x00,0x00

        .org    0x1FFA
        ;
        ; vectors
        ;
NMIVEC:
        .dw     0x0000
RESETVEC:
        .dw     RESET
IRQVEC:
        .dw     IRQ
