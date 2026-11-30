        .area   region1 (ABS)

;
;       Pizza Time Theatre
;       Main Stage Program - CEC "cyberstar all" (0572)
;       Version 017-0160-01, 4-13-92
;       Contains the strings "Cybervision program (c) 1988 by ShowBiz Pizza Time, Inc."
;       and "program by Dave Philipsen"
;
;       A different main program from the 03bb family: one continuous tape,
;         no directory, no track seeking, no show buttons
;       IRQ-driven 1ms timer (6532 U18)
;       PROG starts the tape (after a rewind); show data plays until the carrier drops,
;         then the next segment is awaited
;       Idle animations run whenever no show data has come in for 2s
;         (CFG_ANIM enables each board)
;       Channel 0x24 control letters:
;         'B' start of a B'DAY segment: played if the B'DAY light is on (pausing for
;             CHEER if that light is on too), else skipped and "S1" sent to the satellite
;         'E' end of the B'DAY segment, 'W' toggle SPEC light
;         'L' loop marker: after the 3rd, stop and wait for INTRO
;       Channel 0x38 'Z' restarts the program
;       DIAG within 2s of reset: test mode (SKIP = play tape data with transport
;         control released, NEXT = lamp test)
;       No AGC; the UART is only used to send "S1"
;       TAPECMD pulses every command for 1s (FFWD/REWIND are not held)
;       Settings block at 0x1000 has the afd8 layout, but only CFG_ANIM is used
;       Shares the command decoding (PROCCMD/CHNLTBL/CMDTBL), INITBRDS, BTNSCAN,
;         channel handlers and the animation player with the 03bb family
;
; Animation table pointers (2 bytes each)
APTR_B2         = 0x0040    ; board 2 animation table pointer
APTR_B5         = 0x0042    ; board 5 animation table pointer
APTR_B1         = 0x0044    ; board 1 animation table pointer
APTR_B4         = 0x0046    ; board 4 animation table pointer
APTR_B3         = 0x0048    ; board 3 animation table pointer
; Animation timers (0.1s, decremented by IRQ)
ATIMER_B1       = 0x004A    ; board 1 animation timer
ATIMER_B2       = 0x004B    ; board 2 animation timer
ATIMER_B5       = 0x004C    ; board 5 animation timer
ATIMER_B4       = 0x004D    ; board 4 animation timer
ATIMER_B3       = 0x004E    ; board 3 animation timer
AUTO_ON         = 0x004F    ; animations restarted since the tape data stopped
BDAY_MODE       = 0x0050    ; 0x00 normal, 0x42 'B' B'DAY segment playing, 0xFF skipping it
BTN_NEW         = 0x0051    ; buttons pushed (active high)
TEMP_6A         = 0x0052    ; board 6A value (temporary)
BLINK_5B        = 0x0054    ; board 5B shadow, bits 1-5 flash
SOL_MASK        = 0x0059    ; bitmask for solenoids
; IRQ timers
TIMER_1MS_A     = 0x005A    ; 1ms timer
TIMER_1MS_B     = 0x005B    ; 1ms timer
TIMER_1MS_C     = 0x005C    ; 1ms timer
TIMER_1MS_R     = 0x005D    ; 1ms timer, autoload to 100
TIMER_100MS_A   = 0x005E    ; 0.1s timer
TIMER_100MS_B   = 0x005F    ; 0.1s timer
TIMER_100MS_C   = 0x0060    ; 0.1s timer
TIMER_100MS_R   = 0x0061    ; 0.1s timer, autoload to 100
TIMER_10S       = 0x0062    ; 10s timer
BTN_STATE       = 0x0063    ; button debounce state (0x80/0x40/0x20/0)
BTN_PUSHED      = 0x0064    ; buttons pushed, kept until the caller clears it
UART_CNT        = 0x0067    ; UARTSEND repeat counter
CURR_CHANNEL    = 0x0068    ; current channel byte (0x22-0x3F)
TAPE_BYTE       = 0x0069    ; storage for incoming serial byte (& 0x7F)
CURR_PORT       = 0x006A    ; current channel port address (2 bytes)
CHNL_VEC        = 0x006C    ; channel handler address (2 bytes)
SAVE_6A         = 0x006E    ; saved board 6A value
SAVE_6B         = 0x006F    ; saved board 6B value
LOOP_CTR        = 0x0070    ; count of 'L' markers (channel 0x24)
TEST_MODE       = 0x0071    ; 1 = DIAG/SKIP tape test mode

        .include "../../include/ptt6502.def"

        .org    0x1000

;
;       Settings
;
CFG_LIGHT7A:
        .db     0xFC                                    ; not used in this version (same layout as afd8)
CFG_LIGHT7B:
        .db     0x1F
CFG_LIGHT8A:
        .db     0x1F
CFG_LIGHT8B:
        .db     0x00
CFG_SATLIGHT:
        .db     0x01
CFG_AUTORUN:
        .db     0x18
CFG_ANIM:
        .db     0x1F                                    ; animation enable bits: 1=B1 2=B2 4=B5 8=B4 0x10=B3
CFG_UNUSED:
        .db     0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 ; not used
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
        lda     #0x64                                   ; 100 - init 1 msec master counter
        sta     TIMER_1MS_R
;
;       Restart
;
RESTART:
        lda     #0x00                                   ; Restart point (PROG during a wait, 'Z' on channel 0x38)
        sta     TEST_MODE                               ; leave test mode
        lda     #0x02
        sta     U19_PORTA                               ; turn on RESET light
        lda     #0x03
        sta     UART_02                                 ; 6850 Master Reset
        nop                                             ; Wait a bit
        lda     #0x09                                   ; 000 010 01 = div by 16, 7E1, no interrupts
        sta     UART_02                                 ; 6850 control
        cli
        sta     U18_1C                                  ; start 6532 timer (irq on); IRQ then reloads for 1ms
        jsr     INITBRDS                                ; init boards
        lda     #0x14                                   ; 2 seconds
        sta     TIMER_100MS_A
DIAGCHK:
        jsr     BTNSCAN                                 ; read and debounce buttons
        lda     BTN_PUSHED
        and     #0x10                                   ; DIAG pushed?
        beq     L10FD
        jmp     TESTMODE                                ; yes, test mode
;
L10FD:
        lda     TIMER_100MS_A
        bne     DIAGCHK                                 ; for 2 seconds
;
;       Tape start: wait for PROG, REWIND, wait for PROG, PLAY
;
TAPESTART:
        lda     #0x00
        sta     BTN_PUSHED
        jsr     AUTOINIT                                ; init animation tables and timers
        jsr     INITBRDS
        jsr     AUPDATE                                 ; run animations
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP tape
        jsr     INITBRDS
WAITPROG1:
        jsr     AUPDATE                                 ; run animations
        lda     U18_PORTA
        and     #0x80                                   ; PROG pushed?
        bne     WAITPROG1                               ; no, keep waiting
        lda     #TAPEMODE_REWIND
        jsr     TAPECMD                                 ; REWIND tape
WAITPROG2:
        jsr     AUPDATE                                 ; run animations
        lda     U18_PORTA
        and     #0x80                                   ; PROG pushed?
        bne     WAITPROG2                               ; no, keep waiting
        lda     #0x00
        sta     U19_PORTA                               ; turn off RESET light
        sta     BTN_PUSHED
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; STOP tape
        lda     LOOP_CTR                                ; stopped by 'L' markers?
        beq     STARTTAPE
        lda     #TAPEMODE_FFWD
        jsr     TAPECMD                                 ; yes, FFWD tape
        lda     #0x00
        sta     LOOP_CTR                                ; clear the count
PROGBLINK:
        lda     #0x04                                   ; 0.4 secs
        sta     TIMER_100MS_A
L114C:
        lda     U18_PORTA
        and     #0x80                                   ; PROG pushed?
        beq     TAPESTART                               ; yes, start over
        jsr     AUPDATE
        lda     TIMER_100MS_A
        bne     L114C
        lda     U18_PORTB
        eor     #0x80
        sta     U18_PORTB                               ; blink the PROG light
        jmp     PROGBLINK
;
STARTTAPE:
        lda     U18_PORTB                               ; keep the B'DAY light
        and     #0x02
        ora     #0x80                                   ; and turn on PROG
        sta     U18_PORTB
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY tape
        lda     board_6_periph$ddr_reg_a
        ora     #0x03                                   ; board 6A bits 0-1 on
        sta     board_6_periph$ddr_reg_a
        lda     #0x46                                   ; 7 seconds
        sta     TIMER_100MS_A
L117E:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_100MS_A
        bne     L117E                                   ; for 7 seconds
        jsr     INITBRDS                                ; init boards
;
;       Wait for show data (100 msec of carrier)
;       CHEER / B'DAY buttons toggle their lights, PROG restarts
;
WAITDATA:
        lda     board_6_periph$ddr_reg_a                ; Wait for show data: board 6A bits 0-1 off
        and     #0xFC
        sta     board_6_periph$ddr_reg_a
        jsr     AUTOINIT                                ; restart animations
        lda     #0x00
        sta     BTN_STATE
        sta     BTN_PUSHED                              ; forget button pushes
        sta     BDAY_MODE                               ; not in a B'DAY segment
        lda     #0x64                                   ; 100 msec
        sta     TIMER_1MS_A
L119D:
        lda     transport_periph$ddr_reg_b
        lsr     a
        bcs     L11AA                                   ; carrier (PB0)?
        lda     #0x64                                   ; no carrier: restart 100 msec
        sta     TIMER_1MS_A
        jsr     AUPDATE                                 ; run animations
L11AA:
        lda     TIMER_1MS_A
        beq     DATAFOUND                               ; 100 msec of carrier: data found
        jsr     BTNSCAN                                 ; read and debounce buttons
        lda     BTN_PUSHED
        ldx     #0x00
        stx     BTN_PUSHED                              ; clear the button pushes
        cmp     #0x01                                   ; CHEER?
        beq     L11BF
        cmp     #0x02                                   ; B'DAY?
        bne     L11C5
L11BF:
        eor     U18_PORTB                               ; toggle its light
        sta     U18_PORTB
L11C5:
        cmp     #0x80                                   ; PROG?
        bne     L119D
        jmp     RESTART                                 ; yes, restart
;
DATAFOUND:
        lda     U18_PORTB                               ; keep the CHEER and B'DAY lights
        and     #0x03
        ora     #0xA0                                   ; and turn on PROG and NEXT
        sta     U18_PORTB
        jmp     PLAYSHOW                                ; play the show data
;
;       Send Transport command for 1 sec (all commands are released afterwards)
;
TAPECMD:
        sta     transport_periph$ddr_reg_b              ; enable output line
        lda     #0x0A                                   ; 1 second
        sta     TIMER_100MS_A
L11E0:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_100MS_A
        bne     L11E0
        lda     #0x00                                   ; unassert the command (all modes)
        sta     transport_periph$ddr_reg_b
        rts
;
;       Read and debounce the buttons
;
BTNSCAN:
        lda     BTN_STATE
        bne     L1205                                   ; debounce in progress
        lda     U18_PORTA                               ; read buttons, active low
        eor     #0xFF                                   ; now active high
        beq     L1204                                   ; nothing pushed, jump to exit
        sta     BTN_PUSHED                              ; buttons pushed, for the caller
        sta     BTN_NEW                                 ; buttons pushed, for the DIAG check
        lda     #0x80
        sta     BTN_STATE
        lda     #0x14
        sta     TIMER_1MS_C                             ; 20 msec
L1204:
        rts
;
L1205:
        lda     BTN_STATE
        rol     a
        bcc     L1213
        lda     TIMER_1MS_C                             ; 20 msec yet?
        bne     L1237
        lda     #0x40                                   ; state 0x40: wait for release
        sta     BTN_STATE
        rts
;
L1213:
        rol     a
        bcc     L1226                                   ; state 0x40?
        lda     U18_PORTA                               ; read buttons, active low
        eor     #0xFF                                   ; now active high
        bne     L1237                                   ; something pushed, exit
        lda     #0x20
        sta     BTN_STATE                               ; state 0x20: released
        lda     #0x14
        sta     TIMER_1MS_C                             ; 20 msec
        rts
;
L1226:
        lda     TIMER_1MS_C                             ; state 0x20: 20 msec yet?
        bne     L1237
        lda     #0x00
        sta     BTN_STATE
        lda     BTN_NEW                                 ; was it DIAG?
        and     #0x10
        beq     L1237
        jmp     DIAGSTOP                                ; yes, stop the show
;
L1237:
        rts
;
;       DIAG pushed: stop the show, FFWD, wait for PROG
;
DIAGSTOP:
        lda     #TAPEMODE_STOP                          ; DIAG: STOP tape
        jsr     TAPECMD
        lda     #0x10                                   ; DIAG light on, others off
        sta     U18_PORTB
        jsr     INITBRDS                                ; init boards
        lda     #TAPEMODE_FFWD
        jsr     TAPECMD                                 ; FFWD tape
        jmp     WAITPROG1                               ; and wait for PROG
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
        sta     BLINK_5B
        lda     transport_periph$ddr_reg_a
        ldy     #0x00
        rts
;
;       Play the show data
;
PLAYSHOW:
        jsr     INITBRDS                                ; init boards
        lda     board_6_periph$ddr_reg_a                ; board 6A bits 0-1 off
        and     #0xFC
        sta     board_6_periph$ddr_reg_a
PLAYLOOP:
        lda     transport_control_reg_a                 ; Wait for Transport Byte
        asl     a
        bcc     PLAYIDLE
        lda     transport_periph$ddr_reg_a              ; Read Transport Byte
PLAYBYTE:
        and     #0x7F                                   ; insure data is ASCII
        jsr     HOOK_BYTE                               ; expansion hook (just rts)
        sta     TAPE_BYTE                               ; store byte in TAPE_BYTE
        cmp     #0x22
        bcc     PLAYLOOP                                ; ignore if < 0x22
        cmp     #0x40
        bcs     CMDDISP                                 ; jump if >= 0x40
        sta     CURR_CHANNEL                            ; it is a new channel (0x22-0x3F)
PLAYIDLE:
        jsr     HOOK_IDLE                               ; expansion hook: carry set = byte in A (just rts)
        bcs     PLAYBYTE
        lda     TIMER_100MS_A                           ; 2s since the last show data?
        beq     L12AE
        jmp     PLAYCHK                                 ; no
;
L12AE:
        lda     AUTO_ON                                 ; yes: idle, restart the animations once
        bne     L12B7
        jsr     AUTOINIT
        inc     AUTO_ON
L12B7:
        jsr     AUPDATE                                 ; run animations
        jmp     PLAYCHK
;
;       Command letter received - call the handler for the current channel
;
CMDDISP:
        lda     BDAY_MODE                               ; skipping a B'DAY segment?
        cmp     #0xFF
        bne     L12C9
        lda     CURR_CHANNEL                            ; then only channel 0x24 counts
        cmp     #0x24
        bne     PLAYLOOP
L12C9:
        lda     CURR_CHANNEL                            ; command letter (0x40-0x7F): use the current channel
        and     #0x7E
        sec
        sbc     #0x22                                   ; x = (CURR_CHANNEL & 0x7E) - 0x22
        cmp     #0x02                                   ; channel 0x24?
        beq     L12E2
        cmp     #0x16                                   ; channel 0x38?
        beq     L12E2
        pha
        lda     #0x14                                   ; other channels are show data: 2 secs
        sta     TIMER_100MS_A
        lda     #0x00                                   ; animations stop
        sta     AUTO_ON
        pla
L12E2:
        tax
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
;       Send "S" + A to the satellite, 4 times
;
UARTSEND:
        pha
        lda     #0x02
        sta     TIMER_100MS_A                           ; 0.2s timeout
        lda     #0x04
        sta     UART_CNT                                ; send 4 times
        pla
L1300:
        pha
        jsr     AUPDATE                                 ; run animations
        lda     #'S                                     ; 'S'
        jsr     UARTPUTC
        pla
        jsr     UARTPUTC                                ; then the parameter
        dec     UART_CNT
        bne     L1300
        rts
;
UARTPUTC:
        pha
L1313:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_100MS_A
        beq     L1321                                   ; timed out, send anyway
        lda     UART_02                                 ; read 6850 status
        and     #0x02                                   ; status bit 1 = TDRE (transmit data register empty)
        beq     L1313
L1321:
        pla
        sta     UART_01                                 ; send it
        rts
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
L133D:
        cmp     CMDTBL,y                                ; find it in this channel's 8 letters
        beq     SETSOL
        iny
        asl     SOL_MASK                                ; now SOL_MASK has the right bit
        bcc     L133D
        clc                                             ; code not found, return
        rts
;
SETSOL:
        ldy     #0x00                                   ; code found
        lda     CURR_CHANNEL                            ; channel byte
        lsr     a                                       ; get bottom bit on/off into carry
        lda     SOL_MASK                                ; get bitmask
        bcs     L135A                                   ; if on, jump ahead
        eor     #0xFF
        and     [CURR_PORT],y                           ; off: clear the bit
L1356:
        sta     [CURR_PORT],y                           ; set bit in [CURR_PORT]
        sec                                             ; code found
        rts
;
L135A:
        ora     [CURR_PORT],y                           ; on: set the bit
        jmp     L1356
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x28 (board 6B)
;
CHNL_3A:
        jsr     PROCCMD
        bcc     L1365
        rts
;
L1365:
        lda     #0x28
        jmp     PROCCMDA
;
;       Channel 0x22/0x23 - extended codes, one bit each
;
CHNL_22:
        lda     TAPE_BYTE
        cmp     #0x40
        bcc     L1386                                   ; < 0x40, ignore
        cmp     #0x60
        bcs     L1386                                   ; >= 0x60, ignore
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
L1386:
        rts
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x30 (board 5B flash)
;
CHNL_2A:
        jsr     PROCCMD
        bcs     L1391
        lda     #0x30
        jsr     PROCCMDA
L1391:
        rts
;
;       Channel 0x24/0x25 - control letters 'L', 'B', 'E', 'W'
;
CHNL_24:
        lda     TAPE_BYTE                               ; Channel 0x24/0x25 - control letters
        cmp     #'L                                     ; 'L' - loop marker?
        bne     NOTLOOP
        inc     LOOP_CTR                                ; count it
        lda     LOOP_CTR
        cmp     #0x03                                   ; 3rd one?
        bcc     L13EF
        lda     #TAPEMODE_STOP
        jsr     TAPECMD                                 ; yes, STOP tape
        jsr     AUTOINIT                                ; restart animations
LOOPWAIT:
        lda     #0x06                                   ; 0.6 secs
        sta     TIMER_100MS_A
L13AC:
        jsr     AUPDATE                                 ; run animations
        lda     U18_PORTA
        and     #0x04                                   ; INTRO pushed?
        beq     L13C5                                   ; yes, go on
        lda     TIMER_100MS_A
        bne     L13AC
        lda     U18_PORTB
        eor     #0x04
        sta     U18_PORTB                               ; blink the INTRO light
        jmp     LOOPWAIT
;
L13C5:
        lda     U18_PORTB
        and     #0xFB                                   ; INTRO light off
        sta     U18_PORTB
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY tape
        lda     #0x32                                   ; 5 seconds
        sta     TIMER_100MS_A
L13D6:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_100MS_A
        bne     L13D6
        jmp     L13EF
;
NOTLOOP:
        lda     BDAY_MODE                               ; skipping a B'DAY segment?
        cmp     #0xFF
        bne     L13F0
        lda     TAPE_BYTE
        cmp     #'E                                     ; 'E' - end of it?
        bne     L13EF
        jmp     CMD_E
;
L13EF:
        rts
;
L13F0:
        lda     TAPE_BYTE
        cmp     #'B                                     ; 'B' - start of a B'DAY segment?
        beq     BDAYSEG
        jmp     CMD_E
;
BDAYSEG:
        lda     U18_PORTB
        and     #0x02                                   ; B'DAY light on?
        beq     BDAYSKIP                                ; no, skip the segment
        lda     #'B                                     ; 'B'
        sta     BDAY_MODE                               ; playing a B'DAY segment
        lda     board_6_periph$ddr_reg_a
        ora     #0x02                                   ; board 6A bit 1 on, bit 0 off
        and     #0xFE
        sta     board_6_periph$ddr_reg_a
        lda     U18_PORTB
        and     #0x01                                   ; CHEER light on?
        bne     CHEERWAIT
        jmp     BDAYPLAY
;
CHEERWAIT:
        lda     #TAPEMODE_STOP                          ; STOP tape
        jsr     TAPECMD
        lda     #0x18                                   ; 24 x 10s = 4 minutes
        sta     TIMER_10S                               ; timeout
L141F:
        lda     #0x0A                                   ; 1 second
        sta     TIMER_100MS_A
L1423:
        jsr     AUPDATE                                 ; run animations
        lda     TIMER_100MS_A
        beq     L143A
        lda     U18_PORTA
        eor     #0xFF
        and     #0x01
        bne     L1445                                   ; CHEER pushed?
        lda     TIMER_10S
        beq     L1445                                   ; timed out?
        jmp     L1423
;
L143A:
        lda     U18_PORTB
        eor     #0x01                                   ; blink the CHEER light
        sta     U18_PORTB
        jmp     L141F
;
L1445:
        lda     #TAPEMODE_PLAY
        jsr     TAPECMD                                 ; PLAY tape
BDAYPLAY:
        lda     #0xAA                                   ; PROG, NEXT, SPEC and B'DAY lights
        sta     U18_PORTB
L144F:
        jsr     AUPDATE                                 ; run animations
        lda     transport_periph$ddr_reg_b
        lsr     a                                       ; carrier (PB0)?
        bcc     L144F
        lda     #0x05                                   ; 0.5 secs
        sta     TIMER_100MS_A
L145C:
        lda     transport_periph$ddr_reg_b
        lsr     a
        bcc     L144F                                   ; carrier lost, start over
        lda     TIMER_100MS_A
        bne     L145C                                   ; until 0.5 secs of carrier
        rts
;
BDAYSKIP:
        lda     #0xFF                                   ; B'DAY light off: skip the segment
        sta     BDAY_MODE
        lda     board_6_periph$ddr_reg_a
        ora     #0x01
        and     #0xFD                                   ; board 6A bit 0 on, bit 1 off
        sta     TEMP_6A
        lda     board_6_periph$ddr_reg_b
        sta     SAVE_6B                                 ; save board 6B
        jsr     INITBRDS                                ; init boards
        lda     SAVE_6B
        sta     board_6_periph$ddr_reg_b                ; restore board 6B
        lda     TEMP_6A
        sta     board_6_periph$ddr_reg_a                ; board 6A bits
        lda     #0xC0                                   ; PROG and SKIP lights
        sta     U18_PORTB
        lda     #'1                                     ; '1'
        jsr     UARTSEND                                ; send "S1" - start the satellite show
CMD_E:
        cmp     #'E                                     ; 'E' - end of the B'DAY segment?
        bne     CMD_W
        lda     #0x00
        sta     BDAY_MODE                               ; back to normal
        lda     #0x80                                   ; PROG light only
        sta     U18_PORTB
        lda     board_6_periph$ddr_reg_a
        and     #0xFC                                   ; board 6A bits 0-1 off
        sta     board_6_periph$ddr_reg_a
        rts
;
CMD_W:
        cmp     #'W                                     ; 'W'?
        bne     L14AC
        lda     U18_PORTB
        eor     #0x08                                   ; toggle the SPEC light
        sta     U18_PORTB
L14AC:
        rts
;
;       Channel 0x38/0x39 - board 6A, 'Z' restarts
;
CHNL_38:
        jsr     CHKRESTART                              ; Channel 0x38/0x39: 'Z' restarts
        jsr     CHNL_38XY                               ; 'X'/'Y' handler (disabled)
        lda     TAPE_BYTE
        cmp     #'N                                     ; letters below 'N' are ignored
        bcs     L14BA
        rts
;
L14BA:
        jsr     PROCCMD                                 ; board 6A row
        bcc     L14C0
        rts
;
L14C0:
        lda     #0x2B                                   ; 0x2B
        jmp     PROCCMDA                                ; else try the row for channel 0x2A (board 6B)
;
CHKRESTART:
        lda     TEST_MODE                               ; not in test mode
        bne     L14CF
        lda     TAPE_BYTE
        cmp     #'Z                                     ; 'Z'?
        beq     L14D0
L14CF:
        rts
;
L14D0:
        pla                                             ; drop the CHNL_38 and CHNLJMP returns
        pla
        pla
        pla
        jsr     INITBRDS                                ; init boards
        lda     board_6_periph$ddr_reg_a
        ora     #0x03                                   ; board 6A bits 0-1 on
        sta     board_6_periph$ddr_reg_a
        jmp     RESTART                                 ; and restart
;
;       Init the animation tables and timers
;
AUTOINIT:
        lda     #0xFA
        sta     ATIMER_B1
        lda     #0xE6
        sta     ATIMER_B2
        lda     #0xD2
        sta     ATIMER_B5
        lda     #0xBE
        sta     ATIMER_B4
        lda     #0xAA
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
;       Run the animations enabled in CFG_ANIM
;       Tables are (time, value) pairs, time in 0.1s counting down, 0xFF = end
;
AUPDATE:
        lda     CFG_ANIM                                ; board 1 animation enabled?
        and     #0x01
        beq     L1527
        jsr     AUPD_B1                                 ; animate board 1
L1527:
        lda     CFG_ANIM                                ; board 2 animation enabled?
        and     #0x02
        beq     L1531
        jsr     AUPD_B2                                 ; animate board 2
L1531:
        lda     CFG_ANIM                                ; board 5 animation enabled?
        and     #0x04
        beq     L153B
        jsr     AUPD_B5                                 ; animate board 5
L153B:
        lda     CFG_ANIM                                ; board 4 animation enabled?
        and     #0x08
        beq     L1545
        jsr     AUPD_B4                                 ; animate board 4
L1545:
        lda     CFG_ANIM                                ; board 3 animation enabled?
        and     #0x10
        beq     L154F
        jsr     AUPD_B3                                 ; animate board 3
L154F:
        rts
;
AUPD_B1:
        ldy     #0x00
        lda     [APTR_B1],y
        cmp     #0xFF
        beq     L156F
        cmp     ATIMER_B1
        bcc     L156E
        iny
        lda     [APTR_B1],y
        sta     board_1_periph$ddr_reg_a
        clc
        lda     APTR_B1
        adc     #0x02
        sta     APTR_B1
        lda     APTR_B1+1
        adc     #0x00
        sta     APTR_B1+1
L156E:
        rts
;
L156F:
        lda     #<ATABLE_B1                             ; end of table: start over
        sta     APTR_B1
        lda     #>ATABLE_B1
        sta     APTR_B1+1
        lda     #0xFA
        sta     ATIMER_B1
        jmp     L156E
;
AUPD_B2:
        ldy     #0x00
        lda     [APTR_B2],y
        cmp     #0xFF
        beq     L159D
        cmp     ATIMER_B2
        bcc     L159C
        iny
        lda     [APTR_B2],y
        sta     board_2_periph$ddr_reg_a
        clc
        lda     APTR_B2
        adc     #0x02
        sta     APTR_B2
        lda     APTR_B2+1
        adc     #0x00
        sta     APTR_B2+1
L159C:
        rts
;
L159D:
        lda     #<ATABLE_B2                             ; end of table: start over
        sta     APTR_B2
        lda     #>ATABLE_B2
        sta     APTR_B2+1
        lda     #0xE6
        sta     ATIMER_B2
        jmp     L159C
;
AUPD_B5:
        ldy     #0x00
        lda     [APTR_B5],y
        cmp     #0xFF
        beq     L15CB
        cmp     ATIMER_B5
        bcc     L15CA
        iny
        lda     [APTR_B5],y
        sta     board_5_periph$ddr_reg_a
        clc
        lda     APTR_B5
        adc     #0x02
        sta     APTR_B5
        lda     APTR_B5+1
        adc     #0x00
        sta     APTR_B5+1
L15CA:
        rts
;
L15CB:
        lda     #<ATABLE_B5                             ; end of table: start over
        sta     APTR_B5
        lda     #>ATABLE_B5
        sta     APTR_B5+1
        lda     #0xD2
        sta     ATIMER_B5
        jmp     L15CA
;
AUPD_B4:
        ldy     #0x00
        lda     [APTR_B4],y
        cmp     #0xFF
        beq     L15F9
        cmp     ATIMER_B4
        bcc     L15F8
        iny
        lda     [APTR_B4],y
        sta     board_4_periph$ddr_reg_a
        clc
        lda     APTR_B4
        adc     #0x02
        sta     APTR_B4
        lda     APTR_B4+1
        adc     #0x00
        sta     APTR_B4+1
L15F8:
        rts
;
L15F9:
        lda     #<ATABLE_B4                             ; end of table: start over
        sta     APTR_B4
        lda     #>ATABLE_B4
        sta     APTR_B4+1
        lda     #0xBE
        sta     ATIMER_B4
        jmp     L15F8
;
AUPD_B3:
        ldy     #0x00
        lda     [APTR_B3],y
        cmp     #0xFF
        beq     L1627
        cmp     ATIMER_B3
        bcc     L1626
        iny
        lda     [APTR_B3],y
        sta     board_3_periph$ddr_reg_a
        clc
        lda     APTR_B3
        adc     #0x02
        sta     APTR_B3
        lda     APTR_B3+1
        adc     #0x00
        sta     APTR_B3+1
L1626:
        rts
;
L1627:
        lda     #<ATABLE_B3                             ; end of table: start over
        sta     APTR_B3
        lda     #>ATABLE_B3
        sta     APTR_B3+1
        lda     #0xAA
        sta     ATIMER_B3
        jmp     L1626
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
;       Housekeeping during the show (every 1ms tick)
;
PLAYCHK:
        lda     U18_edge_detect_control_DI_pos          ; 6532 interrupt flags: bit 7 = timer
        bmi     PLAYTICK                                ; polled-timer leftover, see notes
        jmp     PLAYLOOP
;
PLAYTICK:
        jsr     BTNSCAN                                 ; read and debounce buttons
        lda     BTN_PUSHED
        cmp     #0x01                                   ; CHEER?
        beq     L19B1
        cmp     #0x02                                   ; B'DAY?
        bne     L19B7
L19B1:
        eor     U18_PORTB                               ; toggle its light
        sta     U18_PORTB
L19B7:
        lda     #0x00                                   ; clear the button pushes
        sta     BTN_PUSHED
        lda     transport_periph$ddr_reg_b
        lsr     a                                       ; carrier (PB0)?
        bcc     L19C5
        lda     #0x64                                   ; 100 msec
        sta     TIMER_1MS_A                             ; carrier: restart the timeout
L19C5:
        lda     TIMER_1MS_A
        bne     BLINK5B                                 ; carrier lost for 100 msec?
        lda     BDAY_MODE                               ; in a B'DAY segment?
        beq     ENDSEG
        lda     #0x80
        sta     U18_PORTB                               ; PROG light only
ENDSEG:
        jsr     INITBRDS                                ; End of segment: init boards
        jmp     WAITDATA                                ; wait for the next segment
;
;       Flash board 5B bits 1-5: 0.6s on / 0.6s off
;
BLINK5B:
        lda     BLINK_5B
        and     #0x3E                                   ; bits to flash
        sta     SOL_MASK
        bne     L19E4
L19E0:
        lda     #0x0C                                   ; 1.2 sec period
        sta     TIMER_100MS_B
L19E4:
        lda     TIMER_100MS_B
        cmp     #0x07
        bcs     L19F2                                   ; first 0.6 sec: on
        cmp     #0x00
        beq     L19E0                                   ; end of period: restart
        lda     #0x00
        sta     SOL_MASK                                ; last 0.6 sec: off
L19F2:
        lda     board_5_periph$ddr_reg_b
        and     #0xC1                                   ; keep bits 0, 6 and 7
        ora     SOL_MASK
        sta     board_5_periph$ddr_reg_b                ; output to board 5B
        jmp     PLAYLOOP
;
;       Audio modes (not called in this version)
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
        bcc     L1A3F
        rts
;
L1A3F:
        lda     #0x2C
        jmp     PROCCMDA
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x2E (board 4B)
;
CHNL_3C:
        jsr     PROCCMD
        bcc     L1A4A
        rts
;
L1A4A:
        lda     #0x2E
        jmp     PROCCMDA
;
;       Like PROCCMD, but if the letter is not found, try the row for channel 0x40 (board 2B)
;
CHNL_36:
        jsr     PROCCMD
        bcc     L1A55
        rts
;
L1A55:
        lda     #0x40
        jmp     PROCCMDA
;
;       Channel 0x3E/0x3F: board 1B, and letter 'A' also drives board 3B/4B bit 5
;
CHNL_3E:
        jsr     PROCCMD                                 ; Channel 0x3E/0x3F: board 1B
        lda     TAPE_BYTE
        cmp     #'A                                     ; letter 'A'?
        beq     L1A64
        rts
;
L1A64:
        lda     CURR_CHANNEL
        cmp     #0x3F                                   ; on?
        beq     L1A77
        lda     board_3_periph$ddr_reg_b                ; 'A' off: clear bit 5 of boards 3B and 4B
        and     #0xDF
        sta     board_3_periph$ddr_reg_b
        lda     board_4_periph$ddr_reg_b
        and     #0xDF
        sta     board_4_periph$ddr_reg_b
        rts
;
L1A77:
        lda     board_3_periph$ddr_reg_b                ; 'A' on: set bit 5 of boards 3B and 4B
        ora     #0x20
        sta     board_3_periph$ddr_reg_b
        lda     board_4_periph$ddr_reg_b
        ora     #0x20
        sta     board_4_periph$ddr_reg_b
        rts
;
;       Channel 0x38 'X'/'Y': force / restore board 6A bits 0-1 (disabled by the rts below)
;
CHNL_38XY:
        lda     CURR_CHANNEL
        cmp     #0x38                                   ; channel 0x38 (off)?
        beq     L1A95
        lda     TAPE_BYTE
        rts                                             ; returns here - the 'X'/'Y' code below is unreachable
;
        cmp     #'X                                     ; 'X'?
        beq     CMD_X
        cmp     #'Y                                     ; 'Y'?
        beq     CMD_Y
L1A95:
        rts
;
CMD_X:
        lda     board_6_periph$ddr_reg_a                ; board 6A bits 0-1
        and     #0x03
        cmp     #0x03
        beq     L1A95                                   ; already both on?
        sta     SAVE_6A                                 ; save them
        lda     board_6_periph$ddr_reg_a
        ora     #0x03                                   ; and turn both on
        sta     board_6_periph$ddr_reg_a
        rts
;
CMD_Y:
        lda     board_6_periph$ddr_reg_a
        ora     #0x03                                   ; restore board 6A bits 0-1
        and     SAVE_6A
        sta     board_6_periph$ddr_reg_a
        rts
;
;       Jump Table - process command letters, by channel
;
CHNLTBL:
        .dw     CHNL_22                                 ; 0x22-23 extended codes: boards 7/8 lights, board 5B bit 0
        .dw     CHNL_24                                 ; 0x24-25 control letters 'L', 'B', 'E', 'W' (see CHNL_24)
        .dw     IGNORE                                  ; 0x26-27 ignored
        .dw     IGNORE                                  ; 0x28-29 (row used as board 6B fallback)
        .dw     CHNL_2A                                 ; 0x2A-2B board 6B, else row 0x30 (board 5B flash)
        .dw     IGNORE                                  ; 0x2C-2D (row used as board 3B fallback)
        .dw     IGNORE                                  ; 0x2E-2F (row used as board 4B fallback)
        .dw     IGNORE                                  ; 0x30-31 (row used as board 5B flash fallback)
        .dw     PROCCMD                                 ; 0x32-33 board 1A
        .dw     CHNL_34                                 ; 0x34-35 board 3A, else row 0x2C (board 3B)
        .dw     CHNL_36                                 ; 0x36-37 board 2A, else row 0x40 (board 2B)
        .dw     CHNL_38                                 ; 0x38-39 board 6A ('Z' = restart, see CHNL_38)
        .dw     CHNL_3A                                 ; 0x3A-3B board 5A, else row 0x28 (board 6B)
        .dw     CHNL_3C                                 ; 0x3C-3D board 4A, else row 0x2E (board 4B)
        .dw     CHNL_3E                                 ; 0x3E-3F board 1B; letter 'A' also drives board 3B/4B bit 5
IGNORE:
        rts
;
;       Memory address codes
;
PORTTBL:
        .db     0x94                                    ; 0x26 - board 6A
        .db     0x96                                    ; 0x28 - board 6B
        .db     0x96                                    ; 0x2A - board 6B
        .db     0x8A                                    ; 0x2C - board 3B
        .db     0x8E                                    ; 0x2E - board 4B
        .db     0x54                                    ; 0x30 - board 5B via BLINK_5B
        .db     0x80                                    ; 0x32 - board 1A
        .db     0x88                                    ; 0x34 - board 3A
        .db     0x84                                    ; 0x36 - board 2A
        .db     0x94                                    ; 0x38 - board 6A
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
        .db      0, 0,'H,'A,'J,'L,'I,'B, 0, 0, 0,0x5C,'W,'X, 0, 0 ; 0x26, 0x28
        .db     'U,'V,'W, 0, 0, 0, 0, 0,'G,'B,'E,'F,'J,'K, 0, 0 ; 0x2A, 0x2C
        .db     'G,'B,'C,'E,'F,'J, 0, 0, 0,'J,'I,'M,'K,'L, 0, 0 ; 0x2E, 0x30
        .db     'A,'U,'C,'P,'I,'N,'T,'V,'A,'D,'C,'V,'I,'N,'H,'T ; 0x32, 0x34
        .db     'A,'H,'G,'P,'I,'N,'T,'V, 0, 0,'O,'P,'Q,'R,'S,'T ; 0x36, 0x38
        .db     'A,'D,'C,'P,'F,'N,'K,'L,'A,'H,'L,'D,'I,'N,'T,'V ; 0x3A, 0x3C
        .db     'A,'D,'C,'P,'I,'B, 0, 0,'B,'C,'D,'E,'F,'J, 0, 0 ; 0x3E, 0x40
;
;       Copyright / author strings (not referenced)
;
COPYRIGHT:
        .ascii  "Cybervision program (c) 1988 by ShowBiz Pizza Time, Inc."
        .ascii  "program by Dave Philipsen"
;
;       Test mode (DIAG pushed within 2s of reset)
;       SKIP = play tape data, NEXT = lamp test
;
TESTMODE:
        lda     #0x00                                   ; no debounce in test mode
        sta     BTN_STATE
        lda     #0x50                                   ; SKIP and DIAG lights
        sta     U18_PORTB
TESTBLINK:
        lda     #0x03                                   ; 0.3 secs
        sta     TIMER_100MS_A
        lda     U18_PORTB
        eor     #0x60                                   ; blink NEXT and SKIP
        sta     U18_PORTB
TESTBTN:
        lda     #0x00                                   ; no debounce in test mode
        sta     BTN_STATE
        jsr     BTNSCAN                                 ; read buttons
        lda     BTN_PUSHED
        sta     U19_PORTB                               ; show them on the CPU LEDs
        and     #0x40                                   ; SKIP?
        bne     TESTPLAY                                ; yes, play tape data
        lda     BTN_PUSHED
        sta     U19_PORTB
        and     #0x20                                   ; NEXT?
        beq     L1C13
        jmp     LAMPTEST                                ; yes, lamp test
;
L1C13:
        lda     TIMER_100MS_A
        bne     TESTBTN
        jmp     TESTBLINK
;
;       Test play: process tape data with the transport released (PROG = all off)
;
TESTPLAY:
        lda     #0x01                                   ; test play mode
        sta     TEST_MODE
        lda     #0x40                                   ; SKIP light
        sta     U18_PORTB
        lda     #0x00
        sta     transport_periph$ddr_reg_b              ; release the transport lines
        jsr     INITBRDS                                ; init boards
        lda     board_6_periph$ddr_reg_a
        ora     #0x82                                   ; board 6A bits 1 and 7 on, bit 0 off
        and     #0xFE
        sta     board_6_periph$ddr_reg_a
        sta     SAVE_6A                                 ; save it
        lda     #0x01                                   ; 1
        sta     board_6_periph$ddr_reg_b                ; board 6B = 0x01
TESTLOOP:
        lda     U18_PORTA
        and     #0x80                                   ; PROG pushed?
        bne     TESTBYTE                                ; no, process tape data
        jsr     INITBRDS                                ; yes, everything off
L1C43:
        lda     U18_PORTA
        and     #0x80                                   ; wait for release
        beq     L1C43
        lda     #0x05                                   ; 0.5 secs
        sta     TIMER_100MS_A
L1C4E:
        lda     U18_PORTA
        and     #0x80                                   ; released for 0.5 secs?
        beq     L1C43
        lda     TIMER_100MS_A
        bne     L1C4E
        lda     SAVE_6A                                 ; restore board 6A
        sta     board_6_periph$ddr_reg_a
        lda     #0x01
        sta     board_6_periph$ddr_reg_b                ; and board 6B
TESTBYTE:
        lda     transport_control_reg_a                 ; Wait for Transport Byte
        asl     a
        bcc     TESTLOOP
        lda     transport_periph$ddr_reg_a              ; Read Transport Byte
        and     #0x7F                                   ; insure data is ASCII
        jsr     HOOK_BYTE                               ; expansion hook (just rts)
        sta     TAPE_BYTE
        cmp     #0x22
        bcc     TESTLOOP                                ; ignore if < 0x22
        cmp     #0x40
        bcs     L1C7B
        sta     CURR_CHANNEL                            ; new channel (0x22-0x3F)
L1C7B:
        lda     CURR_CHANNEL
        and     #0x7E
        sec
        sbc     #0x22
        cmp     #0x02
        beq     L1C94
        cmp     #0x16
        beq     L1C94
        pha
        lda     #0x14                                   ; show data: 2 secs
        sta     TIMER_100MS_A
        lda     #0x00                                   ; animations stop
        sta     AUTO_ON
        pla
L1C94:
        tax
        lda     CHNLTBL,x                               ; look up the channel handler
        sta     CHNL_VEC
        lda     CHNLTBL+1,x
        sta     CHNL_VEC+1
        jsr     TESTJMP                                 ; call it
        jmp     TESTLOOP
;
TESTJMP:
        jmp     [CHNL_VEC]                              ; INFO: indirect jump
;
;       Lamp test
;
LAMPTEST:
        lda     #0xFF                                   ; NEXT: lamp test, all lights on
        sta     board_7_periph$ddr_reg_a
        sta     board_7_periph$ddr_reg_b
        sta     board_8_periph$ddr_reg_a
        sta     board_8_periph$ddr_reg_b
        sta     U18_PORTB                               ; and all button lights
LAMPHANG:
        jmp     LAMPHANG                                ; hang here forever
;
;       Expansion hooks
;
HOOK_IDLE:
        rts                                             ; Expansion hook: carry set = A holds a byte to process
;
        rts                                             ; unused
;
HOOK_BYTE:
        rts                                             ; Expansion hook: filter each tape byte in A
;
        rts                                             ; unused
;
        rts                                             ; unused
;
;       Gap filled with 0xff here
;

        .org    0x1FFA
        ;
        ; vectors
        ;
NMIVEC:
        .dw     0xFFFF
RESETVEC:
        .dw     RESET
IRQVEC:
        .dw     IRQ
