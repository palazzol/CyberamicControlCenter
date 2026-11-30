        .area   region1 (ABS)

;
;       Pizza Time Theatre
;       Main Stage Program
;       Version 017-0001-10 "flex stage 8 min" (f101)
;
;       Polled 1ms timer (TUPDATE / ADJTMR, no IRQ)
;       Same structure as 336b / 03bb / afd8, without the idle animations
;         or the satellite (UART) code
;       Tape directory on track 1: "$A(" + track count + track types "DRBCSIR)"
;         (if no directory is found, a fixed track layout is used)
;       PROG arms the stage; NEXT / SKIP / DIAG / CHEER / B'DAY / INTRO / SPEC select
;       Auto-run (next 'R' show) while the PROG light is on:
;         TIMER_10S = 0x24, runs when it goes negative (37 x 10s = 6m10s nominal;
;         the file name says 8 min)
;       No 10 minute timeout while waiting to confirm a special
;       AGC mic logic (measured in the background while idle)
;       Serial protocol: channel bytes 0x22-0x3F, command letters 0x40-0x7F
;
;       Code is at 0x1400-0x1C86; 0x1000 holds one 0xFF so the .s19 starts at 0x1000
;
; Tape directory
DIRIDX_R        = 0x0020    ; last directory index used, 'R' shows
DIRIDX_B        = 0x0021    ; last directory index used, 'B' (B'DAY)
DIRIDX_C        = 0x0022    ; last directory index used, 'C' (CHEER)
DIRIDX_S        = 0x0023    ; last directory index used, 'S' (SPEC)
DIRIDX_I        = 0x0024    ; last directory index used, 'I' (INTRO)
DIR_STATE       = 0x0025    ; 0x00 ok, 0x80 one error, 0xFF failed, 0x0F none
DIR_TYPE        = 0x0026    ; track type to search for
DIR_TABLE       = 0x0030    ; [0] = track count, [n] = type of track n
; Timers (polled, TUPDATE)
TIMER_1MS_A     = 0x0050    ; decremented every 1ms
TIMER_1MS_B     = 0x0051    ; decremented every 1ms
TIMER_1MS_C     = 0x0052    ; decremented every 1ms
TIMER_1MS_R     = 0x0053    ; decremented every 1ms, resets to 100
TIMER_100MS_A   = 0x0054    ; decremented every 0.1s
TIMER_100MS_B   = 0x0055    ; decremented every 0.1s
TIMER_100MS_C   = 0x0056    ; decremented every 0.1s
TIMER_100MS_R   = 0x0057    ; decremented every 0.1s, resets to 100
TIMER_10S       = 0x0058    ; decremented every 10s
TIMER_TMP1      = 0x0059    ; temp timer storage
TRACK_CTR       = 0x005A    ; track counter (current tape position)
SEEK_TRK        = 0x005B    ; track to seek to / play
SEQ_TRK         = 0x005C    ; next show track (no directory)
BDAY_CTR        = 0x005D    ; B'DAY track rotation 0-2 (no directory)
ZEROCROSS_CTR   = 0x005E    ; zero crossing counter
BTN_STATE       = 0x005F    ; button debounce state (0x80/0x40/0x20/0)
BTN_NEW         = 0x0060    ; buttons pushed (active high)
LAMP_SAVE       = 0x0061    ; button lights when a special was selected
LAMP_BLINK      = 0x0062    ; special button light(s) to blink
AGC_LEVEL       = 0x0063    ; agc mic level
AGC_LAST        = 0x0064    ; previous agc mic level
AGC_SAMPLES     = 0x0065    ; agc mic sample counter
AGC_ACCUM       = 0x0066    ; agc mic level accumulator
AGC_GAIN        = 0x0067    ; agc calculated gain value
AGC_STATE       = 0x0068    ; agc measurement: 0 start, 0x7F busy, 0xFF done
CURR_CHANNEL    = 0x0069    ; current channel byte (0x22-0x3F)
TAPE_BYTE       = 0x006A    ; storage for incoming serial byte (& 0x7F)
CURR_PORT       = 0x006B    ; current channel port address (2 bytes)
SOL_MASK        = 0x006D    ; bitmask for solenoids
CHNL_VEC        = 0x006E    ; channel handler address (2 bytes)
BLINK_5B        = 0x0072    ; board 5B shadow, bits 1-5 flash
PULSE_6A        = 0x0073    ; board 6A shadow, bit 2 pulsed
CUE_STATE       = 0x0074    ; 0 not cued, 3 cueing, 2 cue timeout, 0x80 cued

        .include "../../include/ptt6502.def"

        .org    0x1000

        .db     0xFF                                    ; Need this, or .s19 file wont start here

        .org    0x1400

;
;       Main Program Start
;
RESET:
        cld                                             ; No decimal mode
        sei                                             ; Interrupts are not used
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
        lda     #0x64                                   ; 100
        sta     TIMER_1MS_R                             ; init 1 msec master counter
        lda     #0x02
        sta     U19_PORTA                               ; turn on RESET light
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP tape
        lda     #0x28                                   ; 4 seconds
        sta     TIMER_100MS_A
L146D:
        jsr     TUPDATE                                 ; housekeeping
        lda     TIMER_100MS_A
        bne     L146D                                   ; for 4 seconds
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
DIAGLOOP:
        jmp     DIAGLOOP                                ; hang here forever
;
;       Rewind and find the start of the tape
;
REWIND:
        lda     #TAPEMODE_REWIND
        jsr     TAPECMD                                 ; REWIND tape
        lda     TRACK_CTR                               ; (0 here)
        sta     U19_PORTB                               ; show track number on CPU LEDs
L149D:
        lda     #0x00
        sta     ZEROCROSS_CTR                           ; counter to zero
L14A1:
        lda     transport_periph$ddr_reg_b              ; clear CB1 (tone edge) flag
        lda     #0x0A
        sta     TIMER_1MS_A                             ; set a 10ms timer
        inc     ZEROCROSS_CTR                           ; count transitions
        lda     ZEROCROSS_CTR
        cmp     #0x64
        bcs     FINDTRK                                 ; happened 100 times, tape is at the beginning, jump ahead
L14B0:
        jsr     TUPDATE
        lda     TIMER_1MS_A
        beq     L149D                                   ; 10ms without an edge, start over
        lda     transport_control_reg_b                 ; transport CB1 rising edge?
        bpl     L14B0                                   ; if not, keep waiting
        jmp     L14A1
;
;       Find track 1 and read the tape directory
;
FINDTRK:
        lda     #TAPEMODE_FFWD
        jsr     TAPECMD                                 ; FFWD tape
        lda     #0x19                                   ; 2.5 secs
        sta     TIMER_100MS_A
L14C8:
        jsr     TUPDATE
        lda     TIMER_100MS_A
        bne     L14C8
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
L14F7:
        jsr     GETDIRBYTE                              ; eat any additional '$' received
        cmp     #'$
        beq     L14F7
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
        jsr     TUPDATE
;
;       Read a byte from the tape, with timeout
;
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
        beq     L1582                                   ; no errors yet?
        jmp     DIRFAIL                                 ; else give up
;
L1582:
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
        lda     #0x24                                   ; 36 x 10s - runs when it goes negative (6m10s)
        sta     TIMER_10S                               ; start the auto-run timer
IDLE1S:
        lda     #0x0A                                   ; 1 second (not tested in this loop)
        sta     TIMER_100MS_A
IDLELOOP:
        jsr     TUPDATE
        lda     AGC_STATE
        bmi     CUECHK                                  ; AGC measurement done?
        jsr     AGCMICRD                                ; no, keep sampling the mic
CUECHK:
        lda     CUE_STATE
        bmi     BTNCHK                                  ; 0x80: tape is cued, check buttons
        bne     L15C5                                   ; 0x02/0x03: cueing in progress / timed out
        lda     #0x64                                   ; 10 secs
        sta     TIMER_100MS_B                           ; 0x00: start cueing, with a timeout
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY tape
        lda     #0x03
        sta     CUE_STATE                               ; cueing
        lda     #0xA0                                   ; 160 ms
        sta     TIMER_1MS_B
L15C5:
        lda     CUE_STATE
        ror     a
        bcc     L15D5                                   ; not cueing
        lda     TIMER_100MS_B                           ; 10s timeout?
        bne     L15D5
        lda     #0x02
        sta     CUE_STATE                               ; timed out, give up
        jmp     SELCLR
;
L15D5:
        lda     transport_periph$ddr_reg_b
        ror     a                                       ; carrier (PB0)?
        bcs     L15DF
        lda     #0xA0                                   ; no carrier: restart 160 ms
        sta     TIMER_1MS_B
L15DF:
        lda     TIMER_1MS_B
        bne     L15F4                                   ; 160 ms of carrier yet?
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP tape at the start of the data
        lda     #0x80
        sta     CUE_STATE                               ; cued
SELCLR:
        lda     #0x80
        and     U18_PORTB
        sta     U18_PORTB                               ; turn off all but PROG light
L15F4:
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
        bcc     L160F
        jmp     SKIPSHOW                                ; SKIP light on
;
L160F:
        rol     a
        bcc     L1615
        jmp     NEXTSHOW                                ; NEXT light on
;
L1615:
        rol     a
        bcc     L161B
        jmp     DIAGSHOW                                ; DIAG light on
;
L161B:
        and     #0xF0                                   ; SPEC/INTRO/B'DAY/CHEER lights
        beq     NOSEL
        jmp     SPECSHOW                                ; one of them is on
;
NOSEL:
        lda     TIMER_10S                               ; no show selected
        bmi     NEXTSHOW                                ; auto-run timer expired (negative): play the next show
        jmp     IDLELOOP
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
;       NEXT selected (or auto-run) - play the next show
;
NEXTSHOW:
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
        jsr     PLAYTRK                                 ; play the show
ADVSEQ:
        lda     SEQ_TRK
        cmp     SEEK_TRK
        bne     L16C0                                   ; played a special, not the next show
        inc     SEQ_TRK
        lda     SEQ_TRK
        cmp     #0x06                                   ; tracks 6-11 are specials, skip them
        beq     L16BB
        cmp     #0x10                                   ; tracks 16-21 are specials, skip them
        beq     L16BB
        cmp     #0x1A                                   ; past track 25?
        bne     L16C0
        lda     #0x02                                   ; wrap to track 2
        sta     SEQ_TRK
        lda     #0x02
        sta     U19_PORTA                               ; turn on RESET light
        jmp     READY
;
L16BB:
        clc
        adc     #0x06
        sta     SEQ_TRK
L16C0:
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
        bcc     L16D8                                   ; not CHEER
        lda     #0x09                                   ; CHEER = track 9
        bne     L16F7
L16D8:
        ror     a
        bcc     L16EE                                   ; not B'DAY
        clc
        lda     #0x06                                   ; B'DAY = tracks 6,7,8 in rotation
        adc     BDAY_CTR
        inc     BDAY_CTR
        ldx     BDAY_CTR
        cpx     #0x03
        bcc     L16F7
        ldx     #0x00
        stx     BDAY_CTR
        beq     L16F7
L16EE:
        ror     a
        bcc     L16F5                                   ; not INTRO
        lda     #0x0B                                   ; INTRO = track 11
        bne     L16F7
L16F5:
        lda     #0x0A                                   ; SPEC = track 10
L16F7:
        ldx     SEQ_TRK
        cpx     #0x0E                                   ; in the second half of the tape?
        bcc     L1700
        clc
        adc     #0x0A                                   ; use tracks 16-21 instead
L1700:
        sta     SEEK_TRK
;
;       Cue up the special, wait for its button to be pushed again
;
SPECCUE:
        jsr     SEEKTRK                                 ; seek to the selected track
        jsr     CUETRK                                  ; play until data carrier, then stop
        jsr     AUDIO_IDLE                              ; background audio on
SPECWAIT:
        lda     #0xFA                                   ; 250ms
        sta     TIMER_1MS_B
L170F:
        jsr     BTNSCAN                                 ; Wait for the selected button to be pushed again (no timeout)
        lda     BTN_STATE
        bne     SPECBTN                                 ; button pushed
        jsr     TUPDATE
        lda     TIMER_1MS_B
        bne     L170F
        lda     U18_PORTB
        eor     LAMP_BLINK                              ; blink the selected light(s)
        sta     U18_PORTB
        bne     SPECWAIT                                ; (always)
SPECBTN:
        jsr     TUPDATE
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
        bcc     L1755
        jmp     SEL_CHEER                               ; CHEER
;
L1755:
        ror     a
        bcc     L175B
        jmp     SEL_BDAY                                ; B'DAY
;
L175B:
        ror     a
        bcc     L1761
        jmp     SEL_INTRO                               ; INTRO
;
L1761:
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
        bne     L17A3
        ldx     #0x02                                   ; wrap to track 2
L17A3:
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
        bcc     L17B8                                   ; if seek track < last track, rewind
        beq     L17B7                                   ; if seek track = last track, return
        jsr     SEEKFWD                                 ; if seek track > last track, ffwd
L17B7:
        rts
;
L17B8:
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
L17D7:
        lda     #TAPEMODE_REWIND
        jsr     TAPECMD                                 ; REWIND Tape
        jsr     WAITTONE                                ; wait for the previous track marker
        dec     TRACK_CTR
        lda     TRACK_CTR
        sta     U19_PORTB                               ; show track number on CPU LEDs
        lda     SEEK_TRK
        cmp     TRACK_CTR
        bne     L17D7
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
L17FC:
        jsr     TUPDATE
        lda     TIMER_100MS_A
        bne     L17FC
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
        bmi     L1845
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY Tape
        lda     #0xFA                                   ; 250 msec
        sta     TIMER_1MS_A
L181E:
        jsr     TUPDATE
        lda     TIMER_1MS_A
        bne     L181E                                   ; wait 250 msec
L1825:
        lda     transport_periph$ddr_reg_b              ; wait for carrier
        ror     a
        bcc     L1825
        lda     #0xA0                                   ; 160 msec
        sta     TIMER_1MS_A
L182F:
        lda     transport_periph$ddr_reg_b
        ror     a
        bcc     L181E                                   ; carrier lost, start over
        jsr     TUPDATE
        lda     TIMER_1MS_A
        bne     L182F                                   ; until 160 msec of consecutive carrier
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP tape at the start of the data
        lda     #0x80
        sta     CUE_STATE                               ; cued
L1845:
        rts
;
;       Wait for a track marker tone during FFWD/REWIND
;       (33 zero crossings, each within 20ms)
;
WAITTONE:
        lda     TRACK_CTR
        sta     U19_PORTB                               ; show track number on CPU LEDs
L184B:
        lda     #0x00
        sta     ZEROCROSS_CTR
L184F:
        lda     transport_periph$ddr_reg_b              ; clear CB1 (tone edge) flag
        lda     #0x14
        sta     TIMER_1MS_A                             ; set a 20ms timer
        inc     ZEROCROSS_CTR
        lda     ZEROCROSS_CTR
        cmp     #0x21                                   ; wait for 33 rising edges, each within 20ms window
        bcs     L186D                                   ; found, exit
L185E:
        jsr     TUPDATE
        lda     TIMER_1MS_A
        beq     L184B                                   ; 20 msec without an edge, start over
        lda     transport_control_reg_b                 ; transport CB1 rising edge?
        bpl     L185E                                   ; if not, keep waiting
        jmp     L184F
;
L186D:
        rts
;
;       Send Transport command for 0.250 sec
;       (Unified)
;
TAPECMD:
        sta     transport_periph$ddr_reg_b              ; enable output line
        lda     #0xFA
        sta     TIMER_1MS_A
L1875:
        jsr     TUPDATE
        lda     TIMER_1MS_A
        bne     L1875
        lda     transport_periph$ddr_reg_b
        and     #TAPEMODE_REWIND | #TAPEMODE_FFWD       ; Is it a REWIND or FFWD?
        bne     L188A                                   ; Yes, go to exit
        lda     #0x00                                   ; else unassert STOP or PLAY
        sta     transport_periph$ddr_reg_b              ; and then exit
        sta     CUE_STATE                               ; STOP/PLAY: tape is no longer cued
L188A:
        rts
;
;       Update timers (polled - call often)
;       (same as TUPDATE/ADJTMR in the King/Beagles builds, without the PROG check)
;
TUPDATE:
        lda     U18_edge_detect_control_DI_pos          ; Did the timer expire?
        bpl     TEXIT                                   ; if timer not expired, return
        lda     U18_timer                               ; read timer in U18
        eor     #0xFF                                   ; flip the bits
        lsr     a                                       ; keep the top 5 bits
        lsr     a
        lsr     a
        sta     TIMER_TMP1                              ; store them
        bcc     L189E                                   ; bcc on timer bit D2
        inc     TIMER_TMP1                              ; round up?
L189E:
        lda     #0x7A                                   ; reset timer to expire every 0x7A*8 ~= 976 usec?
        sec                                             ; with programming delays, this is 1 msec
        sbc     TIMER_TMP1
        sta     U18_timer_8T_DI                         ; set timer
        dec     TIMER_1MS_A                             ; decrement these timers every timer reset (1ms)
        dec     TIMER_1MS_B
        dec     TIMER_1MS_C
        dec     TIMER_1MS_R
        bne     TEXIT                                   ; if timer TIMER_1MS_R expires, then wrap to 100
        lda     #0x64                                   ; 100
        sta     TIMER_1MS_R
        dec     TIMER_100MS_A                           ; decrement these timers every 0.1s
        dec     TIMER_100MS_B
        dec     TIMER_100MS_C
        dec     TIMER_100MS_R
        bne     TEXIT                                   ; if timer TIMER_100MS_R expires, then wrap to 100
        lda     #0x64                                   ; 100
        sta     TIMER_100MS_R
        dec     TIMER_10S                               ; decrement every 10s
TEXIT:
        rts
;
;       Read and debounce the buttons
;
BTNSCAN:
        lda     BTN_STATE
        bne     L18F2                                   ; debounce in progress
        lda     U18_PORTA                               ; read buttons, active low
        eor     #0xFF                                   ; now active high
        beq     L18F1                                   ; nothing pushed, jump to exit
        sta     BTN_NEW                                 ; buffer buttons (active high) in BTN_NEW
        bpl     L18DD                                   ; PROG not pushed, jump
        eor     U18_PORTB                               ; PROG pushed: toggle the lights of all pushed buttons
        sta     U18_PORTB
        jmp     L18E9
;
L18DD:
        lda     U18_PORTB
        and     #0x80
        beq     L18F1                                   ; ignore other buttons unless the PROG light is on
        ora     BTN_NEW                                 ; light the pushed buttons
        sta     U18_PORTB
L18E9:
        lda     #0x80
        sta     BTN_STATE                               ; debounce state 0x80: pushed
        lda     #0x14                                   ; 20 msec
        sta     TIMER_1MS_A
L18F1:
        rts
;
L18F2:
        lda     BTN_STATE
        rol     a
        bcc     L1900                                   ; state 0x80?
        lda     TIMER_1MS_A                             ; 20 msec yet?
        bne     L191B
        lda     #0x40                                   ; state 0x40: wait for release
        sta     BTN_STATE
        rts
;
L1900:
        rol     a
        bcc     L1913                                   ; state 0x40?
        lda     U18_PORTA                               ; read buttons, active low
        eor     #0xFF                                   ; now active high
        bne     L191B                                   ; something pushed, exit
        lda     #0x20
        sta     BTN_STATE                               ; state 0x20: released
        lda     #0x14
        sta     TIMER_1MS_A                             ; 20 msec
        rts
;
L1913:
        lda     TIMER_1MS_A                             ; state 0x20: 20 msec yet?
        bne     L191B
        lda     #0x00
        sta     BTN_STATE                               ; state 0: done
L191B:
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
        bne     L1948                                   ; no, just update CPU Leds
        lda     #0x0A
        sta     TIMER_1MS_C                             ; restart 10ms timer
        lda     AGC_GAIN                                ; every 10ms, adjust gain by 1 if needed
        cmp     audio_periph$ddr_reg_b                  ; compare with current value
        bcc     L1945
        beq     L1948
        inc     audio_periph$ddr_reg_b                  ; increase value
        jmp     L1948
;
L1945:
        dec     audio_periph$ddr_reg_b                  ; decrease value
L1948:
        lda     audio_periph$ddr_reg_b                  ; update CPU leds with value
        sta     U19_PORTB
        rts
;
;       Measure the AGC mic level in the background
;       Average of 8 samples, 1 per second, averaged with the previous level
;
AGCMICRD:
        lda     AGC_STATE                               ; measurement started?
        bne     L1968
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
L1968:
        lda     TIMER_100MS_C
        bne     L1988                                   ; 1 second yet?
        lda     #0x0A
        sta     TIMER_100MS_C
        lda     AGC_SAMPLES
        cmp     #0x08                                   ; 8 samples?
        beq     L1989                                   ; yes - jump to final calculation
        inc     AGC_SAMPLES                             ; increment the sample counter
        ldx     #0x09
        sec
        lda     audio_periph$ddr_reg_a                  ; read the agc mic level
L197E:
        rol     a
        dex
        bcc     L197E
        clc
        txa                                             ; 8=high bit7, 0=no high bits
        adc     AGC_ACCUM                               ; add it into AGC_ACCUM (do this 8 times)
        sta     AGC_ACCUM
L1988:
        rts
;
L1989:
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
        cpx     #0x20                                   ; do for boards 1-8
        bcc     NEXTBRD
        lda     #0x24
        sta     CURR_CHANNEL                            ; no channel selected (0x24 is ignored)
        lda     #0x00
        sta     CURR_PORT+1
        sta     BLINK_5B                                ; clear the board 5B shadow
        sta     PULSE_6A                                ; clear the board 6A shadow
        lda     transport_periph$ddr_reg_a              ; Clear Transport Byte flag
        ldy     #0x00
        rts
;
;       Play a show
;
PLAYTRK:
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY tape
        jsr     TAPECMD                                 ; PLAY tape
L19F1:
        lda     transport_control_reg_a                 ; Wait for '$' (0x24), the track header
        asl     a
        bcc     L19F1
        lda     transport_periph$ddr_reg_a              ; Read Transport Byte
        and     #0x7F
        cmp     #'$
        bne     L19F1
L1A00:
        lda     transport_control_reg_a                 ; eat any additional '$' received
        asl     a
        bcc     L1A00
        lda     transport_periph$ddr_reg_a              ; Read Transport Byte
        and     #0x7F
        cmp     #'$
        beq     L1A00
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
        bcc     L1A39
        lda     transport_periph$ddr_reg_a              ; Read Transport Byte
        and     #0x7F
        sta     TAPE_BYTE                               ; store byte in TAPE_BYTE
        cmp     #0x22
        bcc     PLAYLOOP                                ; ignore if < 0x22
        cmp     #0x40
        bcs     CMDDISP                                 ; jump if >= 0x40
        sta     CURR_CHANNEL                            ; it is a new channel (0x22-0x3F)
L1A39:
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
        jmp     [CHNL_VEC]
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
L1A6E:
        cmp     CMDTBL,y                                ; find it in this channel's 8 letters
        beq     SETSOL
        iny
        asl     SOL_MASK                                ; now SOL_MASK has the right bit
        bcc     L1A6E
        clc                                             ; code not found, return
        rts
;
SETSOL:
        ldy     #0x00                                   ; code found
        lda     CURR_CHANNEL                            ; channel byte
        lsr     a                                       ; get bottom bit on/off into carry
        lda     SOL_MASK                                ; get bitmask
        bcs     L1A8B                                   ; if on, jump ahead
        eor     #0xFF
        and     [CURR_PORT],y                           ; off: clear the bit
L1A87:
        sta     [CURR_PORT],y                           ; set bit in [CURR_PORT]
        sec                                             ; code found
        rts
;
L1A8B:
        ora     [CURR_PORT],y                           ; on: set the bit
        jmp     L1A87
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x28 (board 6B)
;
CHNL_3A:
        jsr     PROCCMD
        bcc     L1A96
        rts
;
L1A96:
        lda     #0x28
        jmp     PROCCMDA
;
;       Channel 0x22/0x23 - extended codes, one bit each
;
CHNL_22:
        lda     TAPE_BYTE
        cmp     #0x40
        bcc     L1AB7                                   ; < 0x40, ignore
        cmp     #0x60
        bcs     L1AB7                                   ; >= 0x60, ignore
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
L1AB7:
        rts
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x30 (board 5B flash)
;
CHNL_2A:
        jsr     PROCCMD
        bcs     L1AC2
        lda     #0x30
        jsr     PROCCMDA
L1AC2:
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
        jsr     TUPDATE
        jsr     AGCUPD
        lda     transport_periph$ddr_reg_b
        lsr     a                                       ; carrier (PB0)?
        bcc     L1ADC
        lda     #0x06
        sta     TIMER_1MS_A                             ; carrier: restart 6 msec timeout
L1ADC:
        lda     TIMER_1MS_A
        beq     ENDSHOW                                 ; carrier lost: show is over
        lda     U18_PORTA                               ; read buttons, active low
        and     #0x40                                   ; SKIP button pushed?
        bne     PULSE6A                                 ; if not, jump ahead
ENDSHOW:
        jsr     INITBRDS                                ; End of show: init the boards
        jsr     AUDIO_OFF
        lda     0x00                                    ; BUG? zero page 0x00, not #0x00 (03bb family: lda #0x00)
        sta     AGC_STATE                               ; measure the mic again
        rts
;
;       Pulse board 6A bit 2: 17ms on / 43ms off, 10s max
;
PULSE6A:
        lda     PULSE_6A
        tax
        and     #0x04                                   ; bit 2 commanded on?
        beq     L1B09
        lda     TIMER_1MS_B
        cmp     #0x2B                                   ; first 17 ms of the period: leave it
        bcs     L1B14
        cmp     #0x00                                   ; end of 60 ms period: restart
        beq     L1B0D
        txa                                             ; rest of the period: bit 2 off
        and     #0xFB
        jmp     L1B12
;
L1B09:
        lda     #0x64                                   ; bit 2 off: re-arm the 10 s limit
        sta     TIMER_100MS_A
L1B0D:
        lda     #0x3C                                   ; 60 ms period
        sta     TIMER_1MS_B
        txa
L1B12:
        sta     board_6_periph$ddr_reg_a                ; output to board 6A
L1B14:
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
        bne     L1B30
L1B2C:
        lda     #0x0C                                   ; 1.2 sec period
        sta     TIMER_100MS_B
L1B30:
        lda     TIMER_100MS_B
        cmp     #0x07
        bcs     L1B3E                                   ; first 0.6 sec: on
        cmp     #0x00
        beq     L1B2C                                   ; end of period: restart
        lda     #0x00
        sta     SOL_MASK                                ; last 0.6 sec: off
L1B3E:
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
        bcc     L1B8B
        rts
;
L1B8B:
        lda     #0x2C
        jmp     PROCCMDA
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x2E (board 4B)
;
CHNL_3C:
        jsr     PROCCMD
        bcc     L1B96
        rts
;
L1B96:
        lda     #0x2E
        jmp     PROCCMDA
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x40 (board 2B)
;
CHNL_36:
        jsr     PROCCMD
        bcc     L1BA1
        rts
;
L1BA1:
        lda     #0x40
        jmp     PROCCMDA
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
        .dw     PROCCMD                                 ; 0x3E-3F board 1B
IGNORE:
        rts
;
;       Memory address codes
;
PORTTBL:
        .db     0x73                                    ; 0x26 - board 6A via PULSE_6A
        .db     0x96                                    ; 0x28 - board 6B
        .db     0x96                                    ; 0x2A - board 6B
        .db     0x8A                                    ; 0x2C - board 3B
        .db     0x8E                                    ; 0x2E - board 4B
        .db     0x72                                    ; 0x30 - board 5B via BLINK_5B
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
;       Unused (not erased - 00/FF pattern)
;
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x08,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00
        .db     0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF
        .db     0x00,0x00,0xFF,0xFF,0x00,0x00,0xFF,0xFF,0x00,0x15,0x17,0xCB,0x10,0x1E,0xFF,0x6C
        .db     0xA6,0x52,0xEA

        .org    0x1FFA
        ;
        ; vectors
        ;
NMIVEC:
        .dw     0x4273                                  ; not used (no NMI handler)
RESETVEC:
        .dw     RESET
IRQVEC:
        .dw     0xFF3F                                  ; not used (no IRQ handler)
