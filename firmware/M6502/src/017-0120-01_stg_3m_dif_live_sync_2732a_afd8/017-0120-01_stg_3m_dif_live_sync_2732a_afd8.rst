                              1         .area   region1 (ABS)
                              2 
                              3 ;
                              4 ;       Pizza Time Theatre
                              5 ;       Main Stage Program - Sync version
                              6 ;       Version 017-0120-01 "stg 3m dif live sync" (afd8)
                              7 ;
                              8 ;       Same program as the 03bb sync test version, plus:
                              9 ;         settings block at 0x1000 (board 7/8 idle lights, satellite light option,
                             10 ;           auto-run delay - 3 minutes in this image)
                             11 ;         6850 master reset before setting the control register
                             12 ;         INITBRDS loads boards 7/8 (lights) from the settings instead of clearing them
                             13 ;         channel 0x3E letter 'A' also drives board 3B/4B bit 5 (CHNL_3E)
                             14 ;         satellite start: main stage audio off and board 5B set as soon as "S1" is sent
                             15 ;       IRQ-driven 1ms timer (6532 U18)
                             16 ;       Tape directory on track 1: "$A(" + track count + track types "DRBCSIR)"
                             17 ;         (if no directory is found, a fixed track layout is used)
                             18 ;       PROG arms the stage; NEXT / SKIP / DIAG / CHEER / B'DAY / INTRO / SPEC select
                             19 ;       Auto-run (next 'R' show) while the PROG light is on, delay from CFG_AUTORUN
                             20 ;       Satellite stage (King/Beagles sync builds) on the 6850 UART:
                             21 ;         sends "S1" start / "S2" lights on / "S3" lights off
                             22 ;         receives "M1" playing / "M2" waiting
                             23 ;         shows alternate between the main stage and the satellite
                             24 ;       Idle animations on boards 1-5 (AUPDATE tables)
                             25 ;       AGC mic logic (measured in the background while idle)
                             26 ;       Serial protocol: channel bytes 0x22-0x3F, command letters 0x40-0x7F
                             27 ;
                             28 ; UART / satellite stage
                     0030    29 UART_CNT        = 0x0030    ; UARTSEND repeat counter
                     0031    30 SAT_TURN        = 0x0031    ; 0 = satellite plays next, else main stage
                     0032    31 UART_RESULT     = 0x0032    ; UARTRECV result: 0 none, 1 "M1", 2 "M2"
                     0033    32 UART_RBYTE      = 0x0033    ; UART routine recv byte (0 or 1)
                             33 ; Animation table pointers (2 bytes each)
                     0034    34 APTR_B2         = 0x0034    ; board 2 animation table pointer
                     0036    35 APTR_B5         = 0x0036    ; board 5 animation table pointer
                     0038    36 APTR_B1         = 0x0038    ; board 1 animation table pointer
                     003A    37 APTR_B4         = 0x003A    ; board 4 animation table pointer
                     003C    38 APTR_B3         = 0x003C    ; board 3 animation table pointer
                             39 ; Animation timers (0.1s, decremented by IRQ)
                     003E    40 ATIMER_B1       = 0x003E    ; board 1 animation timer
                     003F    41 ATIMER_B2       = 0x003F    ; board 2 animation timer
                     0040    42 ATIMER_B5       = 0x0040    ; board 5 animation timer
                     0041    43 ATIMER_B4       = 0x0041    ; board 4 animation timer
                     0042    44 ATIMER_B3       = 0x0042    ; board 3 animation timer
                             45 ; Tape directory
                     0044    46 DIRIDX_R        = 0x0044    ; last directory index used, 'R' shows
                     0045    47 DIRIDX_B        = 0x0045    ; last directory index used, 'B' (B'DAY)
                     0046    48 DIRIDX_C        = 0x0046    ; last directory index used, 'C' (CHEER)
                     0047    49 DIRIDX_S        = 0x0047    ; last directory index used, 'S' (SPEC)
                     0048    50 DIRIDX_I        = 0x0048    ; last directory index used, 'I' (INTRO)
                     0049    51 DIR_STATE       = 0x0049    ; 0x00 ok, 0x80 one error, 0xFF failed, 0x0F none
                     004A    52 DIR_TYPE        = 0x004A    ; track type to search for
                             53 ; IRQ timers
                     004B    54 TIMER_1MS_A     = 0x004B    ; 1ms timer
                     004C    55 TIMER_1MS_B     = 0x004C    ; 1ms timer
                     004D    56 TIMER_1MS_C     = 0x004D    ; 1ms timer
                     004E    57 TIMER_1MS_R     = 0x004E    ; 1ms timer, autoload to 100
                     004F    58 TIMER_100MS_A   = 0x004F    ; 0.1s timer
                     0050    59 TIMER_100MS_B   = 0x0050    ; 0.1s timer
                     0051    60 TIMER_100MS_C   = 0x0051    ; 0.1s timer
                     0052    61 TIMER_100MS_R   = 0x0052    ; 0.1s timer, autoload to 100
                     0053    62 TIMER_10S       = 0x0053    ; 10s timer
                     0055    63 TRACK_CTR       = 0x0055    ; track counter (current tape position)
                     0056    64 SEEK_TRK        = 0x0056    ; track to seek to / play
                     0057    65 SEQ_TRK         = 0x0057    ; next show track (no directory)
                     0058    66 BDAY_CTR        = 0x0058    ; B'DAY track rotation 0-2 (no directory)
                     0059    67 ZEROCROSS_CTR   = 0x0059    ; zero crossing counter
                     005A    68 BTN_STATE       = 0x005A    ; button debounce state (0x80/0x40/0x20/0)
                     005B    69 BTN_NEW         = 0x005B    ; buttons pushed (active high)
                     005C    70 LAMP_SAVE       = 0x005C    ; button lights when a special was selected
                     005D    71 LAMP_BLINK      = 0x005D    ; special button light(s) to blink
                     005E    72 AGC_LEVEL       = 0x005E    ; agc mic level
                     005F    73 AGC_LAST        = 0x005F    ; previous agc mic level
                     0060    74 AGC_SAMPLES     = 0x0060    ; agc mic sample counter
                     0061    75 AGC_ACCUM       = 0x0061    ; agc mic level accumulator
                     0062    76 AGC_GAIN        = 0x0062    ; agc calculated gain value
                     0063    77 AGC_STATE       = 0x0063    ; agc measurement: 0 start, 0x7F busy, 0xFF done
                     0064    78 CURR_CHANNEL    = 0x0064    ; current channel byte (0x22-0x3F)
                     0065    79 TAPE_BYTE       = 0x0065    ; storage for incoming serial byte (& 0x7F)
                     0066    80 CURR_PORT       = 0x0066    ; current channel port address (2 bytes)
                     0068    81 SOL_MASK        = 0x0068    ; bitmask for solenoids
                     0069    82 BLINK_5B        = 0x0069    ; board 5B shadow, bits 1-5 flash
                     006A    83 PULSE_6A        = 0x006A    ; board 6A shadow, bit 2 pulsed
                     006B    84 CUE_STATE       = 0x006B    ; 0 not cued, 3 cueing, 2 cue timeout, 0x80 cued
                     006C    85 CHNL_VEC        = 0x006C    ; channel handler address (2 bytes)
                     0070    86 DIR_TABLE       = 0x0070    ; [0] = track count, [n] = type of track n
                             87 
                             88         .include "../../include/ptt6502.def"
                              1 
                              2 ;
                              3 ; Peripheral Addresses for PTT 6502 system
                              4 ;
                              5 
                     0000     6 RAM_start                       = 0x0000
                              7 
                              8 ; Board Select 1
                     0080     9 board_1_periph$ddr_reg_a        = 0x0080
                     0081    10 board_1_control_reg_a           = 0x0081
                     0082    11 board_1_periph$ddr_reg_b        = 0x0082
                     0083    12 board_1_control_reg_b           = 0x0083
                             13 
                             14 ; Board Select 2
                     0084    15 board_2_periph$ddr_reg_a        = 0x0084
                     0086    16 board_2_periph$ddr_reg_b        = 0x0086
                             17 
                             18 ; Board Select 3
                     0088    19 board_3_periph$ddr_reg_a        = 0x0088
                     008A    20 board_3_periph$ddr_reg_b        = 0x008A
                             21 
                             22 ; Board Select 4
                     008C    23 board_4_periph$ddr_reg_a        = 0x008C
                     008E    24 board_4_periph$ddr_reg_b        = 0x008E
                             25 
                             26 ; Board Select 5
                     0090    27 board_5_periph$ddr_reg_a        = 0x0090
                     0092    28 board_5_periph$ddr_reg_b        = 0x0092
                             29 
                             30 ; Board Select 6
                     0094    31 board_6_periph$ddr_reg_a        = 0x0094
                     0096    32 board_6_periph$ddr_reg_b        = 0x0096
                             33 
                             34 ; Board Select 7
                     0098    35 board_7_periph$ddr_reg_a        = 0x0098
                     0099    36 board_7_control_reg_a           = 0x0099
                     009A    37 board_7_periph$ddr_reg_b        = 0x009A
                     009B    38 board_7_control_reg_b           = 0x009B
                             39 
                             40 ; Board Select 8
                     009C    41 board_8_periph$ddr_reg_a        = 0x009C
                     009D    42 board_8_control_reg_a           = 0x009D
                     009E    43 board_8_periph$ddr_reg_b        = 0x009E
                     009F    44 board_8_control_reg_b           = 0x009F
                             45 
                             46 ; UART / Board Select 11 - 6850?
                     0101    47 UART_01                         = 0x0101    ; 6850 Data Register (read RX / write TX)
                     0102    48 UART_02                         = 0x0102    ; 6850 Control (write) / Status (read) Register
                             49 
                             50 ; 1st 6532 on CPU board
                     0200    51 U18_PORTA                       = 0x0200
                     0201    52 U18_DDRA                        = 0x0201
                     0202    53 U18_PORTB                       = 0x0202
                     0203    54 U18_DDRB                        = 0x0203
                     0204    55 U18_timer                       = 0x0204
                     0205    56 U18_edge_detect_control_DI_pos  = 0x0205
                     0206    57 U18_06                          = 0x0206    
                     0215    58 U18_timer_8T_DI                 = 0x0215
                     0217    59 U18_17                          = 0x0217    ; timer div by 1024, disable interrupt
                     021C    60 U18_1C                          = 0x021C    ; timer div by 1, enable interrupt
                     021D    61 U18_1D                          = 0x021D    ; timer div by 8, enable interrupt
                             62 
                             63 ; 2nd 6532 on CPU board
                     0280    64 U19_PORTA                       = 0x0280
                     0281    65 U19_DDRA                        = 0x0281
                     0282    66 U19_PORTB                       = 0x0282
                     0283    67 U19_DDRB                        = 0x0283
                     0285    68 U19_edge_detect_control_DI_pos  = 0x0285
                     0286    69 U19_06                          = 0x0286
                             70 
                             71 ; XPRT / Board Select 12
                     0300    72 transport_periph$ddr_reg_a      = 0x0300
                     0301    73 transport_control_reg_a         = 0x0301
                     0302    74 transport_periph$ddr_reg_b      = 0x0302
                     0303    75 transport_control_reg_b         = 0x0303
                             76 
                             77 ; AUDIO / Board Select 13
                     0380    78 audio_periph$ddr_reg_a          = 0x0380
                     0381    79 audio_control_reg_a             = 0x0381
                     0382    80 audio_periph$ddr_reg_b          = 0x0382
                     0383    81 audio_control_reg_b             = 0x0383
                             82 
                             83 ; Tape Commands
                     0010    84 TAPEMODE_STOP                   = 0x10
                     0020    85 TAPEMODE_FFWD                   = 0x20
                     0040    86 TAPEMODE_REWIND                 = 0x40
                     0080    87 TAPEMODE_PLAY                   = 0x80
                             88 
                             89 
                             90 
                             91 
                             92 
                             93 
                             89 
   1000                      90         .org    0x1000
                             91 
                             92 ;
                             93 ;       Settings
                             94 ;
   1000                      95 CFG_LIGHT7A:
   1000 A8                   96         .db     0xA8                                    ; board 7A idle lights
   1001                      97 CFG_LIGHT7B:
   1001 14                   98         .db     0x14                                    ; board 7B idle lights
   1002                      99 CFG_LIGHT8A:
   1002 1F                  100         .db     0x1F                                    ; board 8A idle lights
   1003                     101 CFG_LIGHT8B:
   1003 00                  102         .db     0x00                                    ; board 8B idle lights
   1004                     103 CFG_SATLIGHT:
   1004 01                  104         .db     0x01                                    ; 0 = board 5B = 0x41 while the satellite plays
   1005                     105 CFG_AUTORUN:
   1005 12                  106         .db     0x12                                    ; auto-run delay, x 10s (0x12 = 3 minutes)
   1006                     107 CFG_UNUSED:
   1006 00 00 00 00 00 00   108         .db     0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 ; not used
        00 00 00 00
                            109 ;
                            110 ;       IRQ handler
                            111 ;
   1010                     112 IRQ:
   1010 48            [ 3]  113         pha
   1011 AD 05 02      [ 4]  114         lda     U18_edge_detect_control_DI_pos          ; clear PA7 flag
   1014 AD 85 02      [ 4]  115         lda     U19_edge_detect_control_DI_pos          ; clear PA7 flag
   1017 A9 7D         [ 2]  116         lda     #0x7D                                   ; expire every 125*8=1000us=1ms
   1019 8D 1D 02      [ 4]  117         sta     U18_1D                                  ; div by 8, enable interrupt
   101C A5 4B         [ 3]  118         lda     TIMER_1MS_A                             ; decrement the 1ms timers (stop at 0)
   101E F0 02         [ 4]  119         beq     L1022
   1020 C6 4B         [ 5]  120         dec     TIMER_1MS_A
   1022                     121 L1022:
   1022 A5 4C         [ 3]  122         lda     TIMER_1MS_B
   1024 F0 02         [ 4]  123         beq     L1028
   1026 C6 4C         [ 5]  124         dec     TIMER_1MS_B
   1028                     125 L1028:
   1028 A5 4D         [ 3]  126         lda     TIMER_1MS_C
   102A F0 02         [ 4]  127         beq     L102E
   102C C6 4D         [ 5]  128         dec     TIMER_1MS_C
   102E                     129 L102E:
   102E C6 4E         [ 5]  130         dec     TIMER_1MS_R                             ; 100 msec yet?
   1030 D0 42         [ 4]  131         bne     L1074
   1032 A9 64         [ 2]  132         lda     #0x64
   1034 85 4E         [ 3]  133         sta     TIMER_1MS_R
   1036 A5 4F         [ 3]  134         lda     TIMER_100MS_A                           ; decrement the 0.1s timers (stop at 0)
   1038 F0 02         [ 4]  135         beq     L103C
   103A C6 4F         [ 5]  136         dec     TIMER_100MS_A
   103C                     137 L103C:
   103C A5 50         [ 3]  138         lda     TIMER_100MS_B
   103E F0 02         [ 4]  139         beq     L1042
   1040 C6 50         [ 5]  140         dec     TIMER_100MS_B
   1042                     141 L1042:
   1042 A5 51         [ 3]  142         lda     TIMER_100MS_C
   1044 F0 02         [ 4]  143         beq     L1048
   1046 C6 51         [ 5]  144         dec     TIMER_100MS_C
   1048                     145 L1048:
   1048 A5 3E         [ 3]  146         lda     ATIMER_B1                               ; decrement the animation timers (0.1s)
   104A F0 02         [ 4]  147         beq     L104E
   104C C6 3E         [ 5]  148         dec     ATIMER_B1
   104E                     149 L104E:
   104E A5 3F         [ 3]  150         lda     ATIMER_B2
   1050 F0 02         [ 4]  151         beq     L1054
   1052 C6 3F         [ 5]  152         dec     ATIMER_B2
   1054                     153 L1054:
   1054 A5 40         [ 3]  154         lda     ATIMER_B5
   1056 F0 02         [ 4]  155         beq     L105A
   1058 C6 40         [ 5]  156         dec     ATIMER_B5
   105A                     157 L105A:
   105A A5 41         [ 3]  158         lda     ATIMER_B4
   105C F0 02         [ 4]  159         beq     L1060
   105E C6 41         [ 5]  160         dec     ATIMER_B4
   1060                     161 L1060:
   1060 A5 42         [ 3]  162         lda     ATIMER_B3
   1062 F0 02         [ 4]  163         beq     L1066
   1064 C6 42         [ 5]  164         dec     ATIMER_B3
   1066                     165 L1066:
   1066 C6 52         [ 5]  166         dec     TIMER_100MS_R                           ; 10 secs yet?
   1068 D0 0A         [ 4]  167         bne     L1074
   106A A9 64         [ 2]  168         lda     #0x64
   106C 85 52         [ 3]  169         sta     TIMER_100MS_R
   106E A5 53         [ 3]  170         lda     TIMER_10S                               ; decrement the 10s timer (stop at 0)
   1070 F0 02         [ 4]  171         beq     L1074
   1072 C6 53         [ 5]  172         dec     TIMER_10S
   1074                     173 L1074:
   1074 68            [ 4]  174         pla
   1075 40            [ 6]  175         rti
                            176 ;
                            177 ;       Main Program Start
                            178 ;
   1076                     179 RESET:
   1076 D8            [ 2]  180         cld                                             ; No decimal mode
   1077 78            [ 2]  181         sei                                             ; Disable interrupts during init
   1078 A2 F0         [ 2]  182         ldx     #0xF0                                   ; Stack is at 0x01F0
   107A 9A            [ 2]  183         txs
   107B A9 00         [ 2]  184         lda     #0x00                                   ; Clear RAM
   107D A2 10         [ 2]  185         ldx     #0x10                                   ; from 0x0010 to 0x007F
   107F                     186 ZERORAM:
   107F 95 00         [ 4]  187         sta     RAM_start,x
   1081 E8            [ 2]  188         inx
   1082 E0 80         [ 2]  189         cpx     #0x80
   1084 D0 F9         [ 4]  190         bne     ZERORAM
   1086 A9 00         [ 2]  191         lda     #0x00                                   ; Initialize these registers to 0x00
   1088 8D 01 03      [ 4]  192         sta     transport_control_reg_a                 ; Clear transport control A, select DDRA
   108B 8D 02 02      [ 4]  193         sta     U18_PORTB                               ; All button lights off
   108E 8D 81 03      [ 4]  194         sta     audio_control_reg_a                     ; Clear audio control A, select DDRA
   1091 8D 83 03      [ 4]  195         sta     audio_control_reg_b                     ; Clear audio control B, select DDRB
   1094 8D 05 02      [ 4]  196         sta     U18_edge_detect_control_DI_pos          ; Detect PROG button release
   1097 8D 85 02      [ 4]  197         sta     U19_edge_detect_control_DI_pos          ; Detect AGC8 rising edge
   109A 8D 06 02      [ 4]  198         sta     U18_06                                  ; Enable PROG falling edge irq
   109D 8D 86 02      [ 4]  199         sta     U19_06                                  ; Enable AGC8 falling edge irq
   10A0 8D 03 03      [ 4]  200         sta     transport_control_reg_b                 ; Clear transport control B, select DDRB
   10A3 8D 01 02      [ 4]  201         sta     U18_DDRA                                ; Buttons are inputs
   10A6 A9 02         [ 2]  202         lda     #0x02
   10A8 8D 81 02      [ 4]  203         sta     U19_DDRA                                ; AGC and MIKESW are inputs, RESET Light output
   10AB 8D 80 02      [ 4]  204         sta     U19_PORTA                               ; turn on RESET button light
   10AE A9 FF         [ 2]  205         lda     #0xFF
   10B0 8D 82 03      [ 4]  206         sta     audio_periph$ddr_reg_b                  ; DAC08 outputs
   10B3 8D 03 02      [ 4]  207         sta     U18_DDRB                                ; Button lights are outputs
   10B6 8D 83 02      [ 4]  208         sta     U19_DDRB                                ; CPU card lights are outputs
   10B9 A9 FC         [ 2]  209         lda     #0xFC
   10BB 8D 02 03      [ 4]  210         sta     transport_periph$ddr_reg_b              ; transport control, chip control are outputs, PB1 & PB0 inputs
   10BE A9 2E         [ 2]  211         lda     #0x2E
   10C0 8D 01 03      [ 4]  212         sta     transport_control_reg_a                 ; transport CA2 is Read strobe (~DDR), set IRQA bit on ~DR low to high
   10C3 8D 03 03      [ 4]  213         sta     transport_control_reg_b                 ; transport CB2 is Write strobe (~THRL), set IRQB bit on CB1 low to high
   10C6 A9 3C         [ 2]  214         lda     #0x3C
   10C8 8D 83 03      [ 4]  215         sta     audio_control_reg_b                     ; CB2 high - Disable Tape Audio
   10CB 8D 81 03      [ 4]  216         sta     audio_control_reg_a                     ; CA2 high - Disable BG Audio
   10CE A9 10         [ 2]  217         lda     #0x10
   10D0 8D 82 03      [ 4]  218         sta     audio_periph$ddr_reg_b                  ; DAC08 (mic gain) initial value
   10D3 8D 82 02      [ 4]  219         sta     U19_PORTB                               ; show it on CPU LEDs (LED 5)
   10D6 A9 00         [ 2]  220         lda     #0x00
   10D8 85 5E         [ 3]  221         sta     AGC_LEVEL                               ; AGC_LEVEL = 0
   10DA A9 64         [ 2]  222         lda     #0x64                                   ; 100 - init 1 msec master counter
   10DC 85 4E         [ 3]  223         sta     TIMER_1MS_R
   10DE 58            [ 2]  224         cli
   10DF 8D 1C 02      [ 4]  225         sta     U18_1C                                  ; start 6532 timer (0x64 x 1us, irq on); IRQ then reloads for 1ms
   10E2 A9 03         [ 2]  226         lda     #0x03
   10E4 8D 02 01      [ 4]  227         sta     UART_02                                 ; 6850 Master Reset
   10E7 EA            [ 2]  228         nop                                             ; Wait a bit
   10E8 A9 09         [ 2]  229         lda     #0x09                                   ; 000 010 01 = div by 16, 7E1, no interrupts
   10EA 8D 02 01      [ 4]  230         sta     UART_02                                 ; 6850 control (no master reset in this version)
   10ED 20 7B 19      [ 6]  231         jsr     AUTOINIT                                ; init animation tables and timers
   10F0 20 BC 16      [ 6]  232         jsr     INITBRDS                                ; init boards
   10F3 A9 02         [ 2]  233         lda     #0x02
   10F5 8D 80 02      [ 4]  234         sta     U19_PORTA                               ; turn on RESET light
   10F8 A9 33         [ 2]  235         lda     #'3
   10FA 20 64 17      [ 6]  236         jsr     UARTSEND                                ; send "S3" (all lights off) to satellite
   10FD A9 10         [ 2]  237         lda     #TAPEMODE_STOP
   10FF 20 AF 15      [ 6]  238         jsr     TAPECMD                                 ; STOP tape
   1102 A9 28         [ 2]  239         lda     #0x28                                   ; 4 seconds
   1104 85 4F         [ 3]  240         sta     TIMER_100MS_A
   1106                     241 L1106:
   1106 20 B8 19      [ 6]  242         jsr     AUPDATE                                 ; run animations
   1109 A5 4F         [ 3]  243         lda     TIMER_100MS_A
   110B D0 F9         [ 4]  244         bne     L1106                                   ; for 4 seconds
   110D 20 BC 16      [ 6]  245         jsr     INITBRDS                                ; init boards
   1110 20 FF 18      [ 6]  246         jsr     AUDIO_IDLE                              ; background audio on
   1113 AD 00 02      [ 4]  247         lda     U18_PORTA                               ; read buttons, active low
   1116 49 FF         [ 2]  248         eor     #0xFF                                   ; now active high
   1118 C9 10         [ 2]  249         cmp     #0x10                                   ; DIAG pushed?
   111A D0 15         [ 4]  250         bne     REWIND                                  ; if not, jump ahead
   111C A9 FF         [ 2]  251         lda     #0xFF                                   ; DIAG pushed: all lights on
   111E 85 98         [ 3]  252         sta     board_7_periph$ddr_reg_a                ; boards 7/8 (lights)
   1120 85 9A         [ 3]  253         sta     board_7_periph$ddr_reg_b
   1122 85 9C         [ 3]  254         sta     board_8_periph$ddr_reg_a
   1124 85 9E         [ 3]  255         sta     board_8_periph$ddr_reg_b
   1126 8D 02 02      [ 4]  256         sta     U18_PORTB                               ; and all button lights
                            257 ;
                            258 ;       DIAG held at power up: lights on, satellite lights on, forever
                            259 ;
   1129                     260 DIAGLOOP:
   1129 A9 32         [ 2]  261         lda     #'2
   112B 20 64 17      [ 6]  262         jsr     UARTSEND                                ; send "S2" (all lights on) to satellite
   112E 4C 29 11      [ 3]  263         jmp     DIAGLOOP                                ; forever
                            264 ;
                            265 ;       Rewind and find the start of the tape
                            266 ;
   1131                     267 REWIND:
   1131 A9 40         [ 2]  268         lda     #TAPEMODE_REWIND
   1133 20 AF 15      [ 6]  269         jsr     TAPECMD                                 ; REWIND tape
   1136 A5 55         [ 3]  270         lda     TRACK_CTR                               ; (0 here)
   1138 8D 82 02      [ 4]  271         sta     U19_PORTB                               ; show track number on CPU LEDs
   113B                     272 L113B:
   113B A9 00         [ 2]  273         lda     #0x00
   113D 85 59         [ 3]  274         sta     ZEROCROSS_CTR                           ; counter to zero
   113F                     275 L113F:
   113F AD 02 03      [ 4]  276         lda     transport_periph$ddr_reg_b              ; clear CB1 (tone edge) flag
   1142 A9 0A         [ 2]  277         lda     #0x0A
   1144 85 4B         [ 3]  278         sta     TIMER_1MS_A                             ; set a 10ms timer
   1146 E6 59         [ 5]  279         inc     ZEROCROSS_CTR                           ; count transitions
   1148 A5 59         [ 3]  280         lda     ZEROCROSS_CTR
   114A C9 64         [ 2]  281         cmp     #0x64
   114C B0 0F         [ 4]  282         bcs     FINDTRK                                 ; happened 100 times, tape is at the beginning, jump ahead
   114E                     283 L114E:
   114E 20 B8 19      [ 6]  284         jsr     AUPDATE                                 ; run animations
   1151 A5 4B         [ 3]  285         lda     TIMER_1MS_A
   1153 F0 E6         [ 4]  286         beq     L113B                                   ; 10ms without an edge, start over
   1155 AD 03 03      [ 4]  287         lda     transport_control_reg_b                 ; transport CB1 rising edge?
   1158 10 F4         [ 4]  288         bpl     L114E                                   ; if not, keep waiting
   115A 4C 3F 11      [ 3]  289         jmp     L113F
                            290 ;
                            291 ;       Find track 1 and read the tape directory
                            292 ;
   115D                     293 FINDTRK:
   115D A9 20         [ 2]  294         lda     #TAPEMODE_FFWD
   115F 20 AF 15      [ 6]  295         jsr     TAPECMD                                 ; FFWD tape
   1162 A9 19         [ 2]  296         lda     #0x19                                   ; 2.5 secs
   1164 85 4F         [ 3]  297         sta     TIMER_100MS_A
   1166                     298 L1166:
   1166 20 B8 19      [ 6]  299         jsr     AUPDATE
   1169 A5 4F         [ 3]  300         lda     TIMER_100MS_A
   116B D0 F9         [ 4]  301         bne     L1166
   116D A9 00         [ 2]  302         lda     #0x00
   116F 85 55         [ 3]  303         sta     TRACK_CTR                               ; tape is before track 1
   1171 A9 01         [ 2]  304         lda     #0x01
   1173 85 56         [ 3]  305         sta     SEEK_TRK                                ; seek track 1 (directory)
   1175 85 57         [ 3]  306         sta     SEQ_TRK                                 ; first sequential track
   1177 20 EA 14      [ 6]  307         jsr     SEEKTRK                                 ; move to track 1
   117A A9 80         [ 2]  308         lda     #TAPEMODE_PLAY
   117C 20 AF 15      [ 6]  309         jsr     TAPECMD                                 ; PLAY tape
   117F 20 4F 15      [ 6]  310         jsr     CUETRK                                  ; play until data carrier, then stop
   1182 A9 96         [ 2]  311         lda     #0x96                                   ; 15 seconds
   1184 85 4F         [ 3]  312         sta     TIMER_100MS_A                           ; timeout for the directory
   1186 A9 80         [ 2]  313         lda     #TAPEMODE_PLAY
   1188 20 AF 15      [ 6]  314         jsr     TAPECMD                                 ; PLAY tape
   118B 20 AF 15      [ 6]  315         jsr     TAPECMD                                 ; PLAY tape (again)
   118E                     316 READDIR:
   118E 20 07 12      [ 6]  317         jsr     GETDIRBYTE                              ; loop until '$' (0x24) received
   1191 C9 24         [ 2]  318         cmp     #'$
   1193 D0 F9         [ 4]  319         bne     READDIR
   1195                     320 L1195:
   1195 20 07 12      [ 6]  321         jsr     GETDIRBYTE                              ; eat any additional '$' received
   1198 C9 24         [ 2]  322         cmp     #'$
   119A F0 F9         [ 4]  323         beq     L1195
   119C 29 3F         [ 2]  324         and     #0x3F                                   ; track letter -> track number
   119E C5 56         [ 3]  325         cmp     SEEK_TRK                                ; is it track 1?
   11A0 F0 07         [ 4]  326         beq     DIRSTART                                ; yes, read the directory
   11A2 4C 76 10      [ 3]  327         jmp     RESET                                   ; else start over
                            328 ;
   11A5 A9 00         [ 2]  329         lda     #0x00                                   ; unreachable
   11A7 85 49         [ 3]  330         sta     DIR_STATE
   11A9                     331 DIRSTART:
   11A9 20 07 12      [ 6]  332         jsr     GETDIRBYTE                              ; eat chars until a '(' (0x28)
   11AC C9 28         [ 2]  333         cmp     #'(
   11AE D0 F9         [ 4]  334         bne     DIRSTART
   11B0 20 07 12      [ 6]  335         jsr     GETDIRBYTE                              ; get the track count
   11B3 C9 47         [ 2]  336         cmp     #0x47                                   ; 'G'-'Y' = 7-25 tracks
   11B5 90 2B         [ 4]  337         bcc     DIRERR
   11B7 C9 5A         [ 2]  338         cmp     #0x5A
   11B9 B0 27         [ 4]  339         bcs     DIRERR
   11BB 29 1F         [ 2]  340         and     #0x1F                                   ; count = letter & 0x1F
   11BD A2 00         [ 2]  341         ldx     #0x00
   11BF A0 00         [ 2]  342         ldy     #0x00                                   ; y = index into DIRTYPES
                            343 ; process 0x47 to 0x59 which is now 0x07 to 0x19
   11C1                     344 DIRLOOP:
   11C1 95 70         [ 4]  345         sta     DIR_TABLE,x                             ; DIR_TABLE[0] = count, DIR_TABLE[n] = type of track n
   11C3 E8            [ 2]  346         inx
   11C4 20 07 12      [ 6]  347         jsr     GETDIRBYTE                              ; get the next track type
   11C7 D9 FF 11      [ 5]  348         cmp     DIRTYPES,y                              ; same type as the previous track?
   11CA F0 F5         [ 4]  349         beq     DIRLOOP                                 ; yes, store it
   11CC C8            [ 2]  350         iny                                             ; else it must be the next type in DIRTYPES
   11CD D9 FF 11      [ 5]  351         cmp     DIRTYPES,y
   11D0 D0 10         [ 4]  352         bne     DIRERR                                  ; out of order, error
   11D2 C0 07         [ 2]  353         cpy     #0x07                                   ; reached the ')' terminator?
   11D4 D0 EB         [ 4]  354         bne     DIRLOOP                                 ; no, store it
   11D6 CA            [ 2]  355         dex
   11D7 E4 70         [ 3]  356         cpx     DIR_TABLE                               ; number of entries == count?
   11D9 D0 07         [ 4]  357         bne     DIRERR                                  ; no, error
   11DB A9 00         [ 2]  358         lda     #0x00
   11DD 85 49         [ 3]  359         sta     DIR_STATE                               ; directory OK
   11DF 4C 27 12      [ 3]  360         jmp     READY
                            361 ;
   11E2                     362 DIRERR:
   11E2 A5 49         [ 3]  363         lda     DIR_STATE
   11E4 F0 12         [ 4]  364         beq     DIRRETRY                                ; first error, retry
   11E6                     365 DIRFAIL:
   11E6 A9 FF         [ 2]  366         lda     #0xFF
   11E8 85 49         [ 3]  367         sta     DIR_STATE                               ; second error, give up
   11EA 8D 02 02      [ 4]  368         sta     U18_PORTB                               ; all button lights on
   11ED 8D 82 02      [ 4]  369         sta     U19_PORTB                               ; all CPU LEDs on
   11F0 A9 10         [ 2]  370         lda     #TAPEMODE_STOP
   11F2 20 AF 15      [ 6]  371         jsr     TAPECMD                                 ; STOP tape
   11F5 4C E6 11      [ 3]  372         jmp     DIRFAIL                                 ; hang here forever
                            373 ;
   11F8                     374 DIRRETRY:
   11F8 A9 80         [ 2]  375         lda     #0x80
   11FA 85 49         [ 3]  376         sta     DIR_STATE                               ; remember one error
   11FC 4C A9 11      [ 3]  377         jmp     DIRSTART                                ; look for the next '('
                            378 ;
                            379 ;       Track types, in the order they appear in the directory
                            380 ;
   11FF                     381 DIRTYPES:
   11FF 44 52 42 43 53 49   382         .ascii  "DRBCSIR)"
        52 29
                            383 ;
                            384 ;       Read a byte from the tape, with timeout
                            385 ;
   1207                     386 GETDIRBYTE:
   1207 A5 4F         [ 3]  387         lda     TIMER_100MS_A
   1209 F0 0B         [ 4]  388         beq     DIRTIMEOUT                              ; timed out?
   120B AD 01 03      [ 4]  389         lda     transport_control_reg_a                 ; Wait for Transport Byte
   120E 10 F7         [ 4]  390         bpl     GETDIRBYTE
   1210 AD 00 03      [ 4]  391         lda     transport_periph$ddr_reg_a              ; Read Transport Byte
   1213 29 7F         [ 2]  392         and     #0x7F
   1215 60            [ 6]  393         rts
                            394 ;
   1216                     395 DIRTIMEOUT:
   1216 A5 49         [ 3]  396         lda     DIR_STATE
   1218 F0 03         [ 4]  397         beq     L121D                                   ; no errors yet?
   121A 4C E6 11      [ 3]  398         jmp     DIRFAIL                                 ; else give up
                            399 ;
   121D                     400 L121D:
   121D A9 0F         [ 2]  401         lda     #0x0F
   121F 85 49         [ 3]  402         sta     DIR_STATE                               ; no directory - use the fixed track layout
   1221 A9 02         [ 2]  403         lda     #0x02
   1223 85 57         [ 3]  404         sta     SEQ_TRK                                 ; first show is track 2
   1225 68            [ 4]  405         pla                                             ; discard GETDIRBYTE return address
   1226 68            [ 4]  406         pla
                            407 ;
                            408 ;       Ready to run - wait on track 2
                            409 ;
   1227                     410 READY:
   1227 20 7B 19      [ 6]  411         jsr     AUTOINIT                                ; restart animations
   122A A9 02         [ 2]  412         lda     #0x02
   122C 85 56         [ 3]  413         sta     SEEK_TRK
   122E 20 EA 14      [ 6]  414         jsr     SEEKTRK                                 ; move to track 2
   1231 A9 00         [ 2]  415         lda     #0x00
   1233 8D 80 02      [ 4]  416         sta     U19_PORTA                               ; turn off RESET light
   1236 A9 00         [ 2]  417         lda     #0x00
   1238 85 63         [ 3]  418         sta     AGC_STATE                               ; start an AGC mic measurement
                            419 ;
                            420 ;       Idle loop
                            421 ;
   123A                     422 IDLE:
   123A AD 05 10      [ 4]  423         lda     CFG_AUTORUN                             ; auto-run delay from the settings
   123D 85 53         [ 3]  424         sta     TIMER_10S                               ; start the auto-run timer
   123F                     425 IDLE1S:
   123F A9 0A         [ 2]  426         lda     #0x0A                                   ; 1 second (not tested in this loop)
   1241 85 4F         [ 3]  427         sta     TIMER_100MS_A
   1243                     428 IDLELOOP:
   1243 20 B8 19      [ 6]  429         jsr     AUPDATE                                 ; run animations
   1246 A5 63         [ 3]  430         lda     AGC_STATE
   1248 30 03         [ 4]  431         bmi     CUECHK                                  ; AGC measurement done?
   124A 20 56 16      [ 6]  432         jsr     AGCMICRD                                ; no, keep sampling the mic
   124D                     433 CUECHK:
   124D A5 6B         [ 3]  434         lda     CUE_STATE
   124F 30 47         [ 4]  435         bmi     BTNCHK                                  ; 0x80: tape is cued, check buttons
   1251 D0 11         [ 4]  436         bne     L1264                                   ; 0x02/0x03: cueing in progress / timed out
   1253 A9 64         [ 2]  437         lda     #0x64                                   ; 10 secs
   1255 85 50         [ 3]  438         sta     TIMER_100MS_B                           ; 0x00: start cueing, with a timeout
   1257 A9 80         [ 2]  439         lda     #TAPEMODE_PLAY
   1259 20 AF 15      [ 6]  440         jsr     TAPECMD                                 ; PLAY tape
   125C A9 03         [ 2]  441         lda     #0x03
   125E 85 6B         [ 3]  442         sta     CUE_STATE                               ; cueing
   1260 A9 A0         [ 2]  443         lda     #0xA0                                   ; 160 ms
   1262 85 4C         [ 3]  444         sta     TIMER_1MS_B
   1264                     445 L1264:
   1264 A5 6B         [ 3]  446         lda     CUE_STATE
   1266 6A            [ 2]  447         ror     a
   1267 90 0B         [ 4]  448         bcc     L1274                                   ; not cueing
   1269 A5 50         [ 3]  449         lda     TIMER_100MS_B                           ; 10s timeout?
   126B D0 07         [ 4]  450         bne     L1274
   126D A9 02         [ 2]  451         lda     #0x02
   126F 85 6B         [ 3]  452         sta     CUE_STATE                               ; timed out, give up
   1271 4C 8B 12      [ 3]  453         jmp     SELCLR
                            454 ;
   1274                     455 L1274:
   1274 AD 02 03      [ 4]  456         lda     transport_periph$ddr_reg_b
   1277 6A            [ 2]  457         ror     a                                       ; carrier (PB0)?
   1278 B0 04         [ 4]  458         bcs     L127E
   127A A9 A0         [ 2]  459         lda     #0xA0                                   ; no carrier: restart 160 ms
   127C 85 4C         [ 3]  460         sta     TIMER_1MS_B
   127E                     461 L127E:
   127E A5 4C         [ 3]  462         lda     TIMER_1MS_B
   1280 D0 11         [ 4]  463         bne     L1293                                   ; 160 ms of carrier yet?
   1282 A9 10         [ 2]  464         lda     #TAPEMODE_STOP
   1284 20 AF 15      [ 6]  465         jsr     TAPECMD                                 ; STOP tape at the start of the data
   1287 A9 80         [ 2]  466         lda     #0x80
   1289 85 6B         [ 3]  467         sta     CUE_STATE                               ; cued
   128B                     468 SELCLR:
   128B A9 80         [ 2]  469         lda     #0x80
   128D 2D 02 02      [ 4]  470         and     U18_PORTB
   1290 8D 02 02      [ 4]  471         sta     U18_PORTB                               ; turn off all but PROG light
   1293                     472 L1293:
   1293 A5 6B         [ 3]  473         lda     CUE_STATE
   1295 6A            [ 2]  474         ror     a
   1296 B0 AB         [ 4]  475         bcs     IDLELOOP                                ; still cueing, loop
   1298                     476 BTNCHK:
   1298 20 CC 15      [ 6]  477         jsr     BTNSCAN                                 ; read and debounce buttons
   129B 20 23 16      [ 6]  478         jsr     AGCUPD
   129E A5 5A         [ 3]  479         lda     BTN_STATE
   12A0 D0 A1         [ 4]  480         bne     IDLELOOP                                ; wait for debounce to finish
   12A2 AD 02 02      [ 4]  481         lda     U18_PORTB
   12A5 10 93         [ 4]  482         bpl     IDLE                                    ; PROG light off: idle, hold the auto-run timer
   12A7 2A            [ 2]  483         rol     a
   12A8 2A            [ 2]  484         rol     a
   12A9 90 03         [ 4]  485         bcc     L12AE
   12AB 4C 87 13      [ 3]  486         jmp     SKIPSHOW                                ; SKIP light on
                            487 ;
   12AE                     488 L12AE:
   12AE 2A            [ 2]  489         rol     a
   12AF 90 03         [ 4]  490         bcc     L12B4
   12B1 4C 38 13      [ 3]  491         jmp     NEXTSHOW                                ; NEXT light on
                            492 ;
   12B4                     493 L12B4:
   12B4 2A            [ 2]  494         rol     a
   12B5 90 03         [ 4]  495         bcc     L12BA
   12B7 4C DB 12      [ 3]  496         jmp     DIAGSHOW                                ; DIAG light on
                            497 ;
   12BA                     498 L12BA:
   12BA 29 F0         [ 2]  499         and     #0xF0                                   ; SPEC/INTRO/B'DAY/CHEER lights
   12BC F0 03         [ 4]  500         beq     NOSEL
   12BE 4C 90 13      [ 3]  501         jmp     SPECSHOW                                ; one of them is on
                            502 ;
   12C1                     503 NOSEL:
   12C1 20 22 17      [ 6]  504         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   12C4 A5 32         [ 3]  505         lda     UART_RESULT
   12C6 C9 01         [ 2]  506         cmp     #0x01                                   ; satellite playing ("M1")?
   12C8 F0 0E         [ 4]  507         beq     L12D8
   12CA 20 FF 18      [ 6]  508         jsr     AUDIO_IDLE                              ; background audio on
   12CD A9 40         [ 2]  509         lda     #0x40
   12CF 85 92         [ 3]  510         sta     board_5_periph$ddr_reg_b                ; board 5 PB6 on (idle)
   12D1 A5 53         [ 3]  511         lda     TIMER_10S
   12D3 F0 63         [ 4]  512         beq     NEXTSHOW                                ; auto-run timer expired: play the next show
   12D5 4C 43 12      [ 3]  513         jmp     IDLELOOP
                            514 ;
   12D8                     515 L12D8:
   12D8 4C 3A 12      [ 3]  516         jmp     IDLE                                    ; satellite playing: restart the auto-run timer
                            517 ;
                            518 ;       DIAG selected - play track 1
                            519 ;
   12DB                     520 DIAGSHOW:
   12DB A9 01         [ 2]  521         lda     #0x01                                   ; DIAG: play track 1
   12DD 85 56         [ 3]  522         sta     SEEK_TRK
   12DF 20 EA 14      [ 6]  523         jsr     SEEKTRK
   12E2 20 4F 15      [ 6]  524         jsr     CUETRK                                  ; play until data carrier, then stop
   12E5 20 94 17      [ 6]  525         jsr     PLAYTRK                                 ; play it
   12E8 E6 56         [ 5]  526         inc     SEEK_TRK
   12EA 20 FA 14      [ 6]  527         jsr     SEEKFWD                                 ; then move to track 2
   12ED 4C 3A 12      [ 3]  528         jmp     IDLE
                            529 ;
                            530 ;       Start a show on the satellite stage
                            531 ;
   12F0                     532 SATSHOW:
   12F0 E6 31         [ 5]  533         inc     SAT_TURN                                ; main stage plays next time
   12F2 20 22 17      [ 6]  534         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   12F5 A5 32         [ 3]  535         lda     UART_RESULT
   12F7 C9 02         [ 2]  536         cmp     #0x02                                   ; satellite waiting ("M2")?
   12F9 F0 03         [ 4]  537         beq     SATSTART
   12FB 4C 43 12      [ 3]  538         jmp     IDLELOOP                                ; no answer, try again later
                            539 ;
   12FE                     540 SATSTART:
   12FE A9 31         [ 2]  541         lda     #'1
   1300 20 64 17      [ 6]  542         jsr     UARTSEND                                ; send "S1" - start the satellite show
   1303 20 0A 19      [ 6]  543         jsr     AUDIO_OFF                               ; main stage audio off
   1306 AD 04 10      [ 4]  544         lda     CFG_SATLIGHT                            ; satellite light option
   1309 D0 04         [ 4]  545         bne     L130F
   130B A9 41         [ 2]  546         lda     #0x41
   130D 85 92         [ 3]  547         sta     board_5_periph$ddr_reg_b                ; board 5 PB6+PB0 on (satellite show)
   130F                     548 L130F:
   130F A9 28         [ 2]  549         lda     #0x28                                   ; 4 seconds
   1311 85 4F         [ 3]  550         sta     TIMER_100MS_A
   1313                     551 L1313:
   1313 20 B8 19      [ 6]  552         jsr     AUPDATE
   1316 A5 4F         [ 3]  553         lda     TIMER_100MS_A
   1318 D0 F9         [ 4]  554         bne     L1313
   131A 20 22 17      [ 6]  555         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   131D A5 32         [ 3]  556         lda     UART_RESULT
   131F C9 01         [ 2]  557         cmp     #0x01                                   ; satellite playing ("M1")?
   1321 F0 0A         [ 4]  558         beq     SATPLAYING
   1323 20 FF 18      [ 6]  559         jsr     AUDIO_IDLE                              ; background audio back on
   1326 A9 40         [ 2]  560         lda     #0x40
   1328 85 92         [ 3]  561         sta     board_5_periph$ddr_reg_b                ; board 5 PB6 on (idle)
   132A 4C 43 12      [ 3]  562         jmp     IDLELOOP
                            563 ;
   132D                     564 SATPLAYING:
   132D AD 02 02      [ 4]  565         lda     U18_PORTB
   1330 29 80         [ 2]  566         and     #0x80
   1332 8D 02 02      [ 4]  567         sta     U18_PORTB                               ; turn off all but PROG light
   1335 4C 3A 12      [ 3]  568         jmp     IDLE
                            569 ;
                            570 ;       NEXT selected (or auto-run) - play the next show
                            571 ;
   1338                     572 NEXTSHOW:
   1338 A5 31         [ 3]  573         lda     SAT_TURN
   133A F0 B4         [ 4]  574         beq     SATSHOW                                 ; satellite's turn?
   133C A5 49         [ 3]  575         lda     DIR_STATE
   133E C9 0F         [ 2]  576         cmp     #0x0F
   1340 F0 57         [ 4]  577         beq     NEXTSEQ                                 ; no directory
   1342 A9 52         [ 2]  578         lda     #'R                                     ; find the next 'R' show
   1344 85 4A         [ 3]  579         sta     DIR_TYPE
   1346 A6 44         [ 3]  580         ldx     DIRIDX_R
   1348 20 DA 14      [ 6]  581         jsr     FINDTYPE
   134B 86 44         [ 3]  582         stx     DIRIDX_R
   134D A9 A0         [ 2]  583         lda     #0xA0                                   ; PROG and NEXT lights on, others off
   134F 8D 02 02      [ 4]  584         sta     U18_PORTB
   1352 20 EA 14      [ 6]  585         jsr     SEEKTRK                                 ; seek to it
   1355 20 4F 15      [ 6]  586         jsr     CUETRK                                  ; play until data carrier, then stop
   1358                     587 L1358:
   1358 20 B8 19      [ 6]  588         jsr     AUPDATE
   135B 20 22 17      [ 6]  589         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   135E A5 32         [ 3]  590         lda     UART_RESULT
   1360 C9 02         [ 2]  591         cmp     #0x02                                   ; satellite waiting ("M2")?
   1362 F0 04         [ 4]  592         beq     L1368
   1364 C9 01         [ 2]  593         cmp     #0x01                                   ; satellite playing ("M1")? keep waiting
   1366 F0 F0         [ 4]  594         beq     L1358
   1368                     595 L1368:
   1368 A9 00         [ 2]  596         lda     #0x00
   136A 85 31         [ 3]  597         sta     SAT_TURN                                ; satellite's turn next
   136C 20 94 17      [ 6]  598         jsr     PLAYTRK                                 ; play the show
   136F                     599 ADVTRK:
   136F A5 56         [ 3]  600         lda     SEEK_TRK
   1371 C5 70         [ 3]  601         cmp     DIR_TABLE                               ; last track?
   1373 B0 08         [ 4]  602         bcs     WRAPTRK
   1375 E6 56         [ 5]  603         inc     SEEK_TRK
   1377 20 FA 14      [ 6]  604         jsr     SEEKFWD                                 ; cue up the next track
   137A 4C 3A 12      [ 3]  605         jmp     IDLE
                            606 ;
   137D                     607 WRAPTRK:
   137D A9 02         [ 2]  608         lda     #0x02                                   ; wrap to track 2
   137F 85 56         [ 3]  609         sta     SEEK_TRK
   1381 20 13 15      [ 6]  610         jsr     SEEKREV                                 ; rewind to it
   1384 4C 3A 12      [ 3]  611         jmp     IDLE
                            612 ;
   1387                     613 SKIPSHOW:
   1387 A5 49         [ 3]  614         lda     DIR_STATE
   1389 C9 0F         [ 2]  615         cmp     #0x0F
   138B F0 32         [ 4]  616         beq     ADVSEQ
   138D 4C 6F 13      [ 3]  617         jmp     ADVTRK                                  ; SKIP: just move to the next track
                            618 ;
   1390                     619 SPECSHOW:
   1390 A5 49         [ 3]  620         lda     DIR_STATE
   1392 C9 0F         [ 2]  621         cmp     #0x0F
   1394 F0 58         [ 4]  622         beq     SPECSEQ
   1396 4C 84 14      [ 3]  623         jmp     SPECDIR
                            624 ;
   1399                     625 NEXTSEQ:
   1399 A9 A0         [ 2]  626         lda     #0xA0
   139B 8D 02 02      [ 4]  627         sta     U18_PORTB                               ; PROG and NEXT lights on, others off
   139E A5 57         [ 3]  628         lda     SEQ_TRK                                 ; next sequential show
   13A0 85 56         [ 3]  629         sta     SEEK_TRK
   13A2 20 EA 14      [ 6]  630         jsr     SEEKTRK                                 ; seek to it
   13A5 20 4F 15      [ 6]  631         jsr     CUETRK                                  ; play until data carrier, then stop
   13A8                     632 L13A8:
   13A8 20 B8 19      [ 6]  633         jsr     AUPDATE
   13AB 20 22 17      [ 6]  634         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   13AE A5 32         [ 3]  635         lda     UART_RESULT
   13B0 C9 02         [ 2]  636         cmp     #0x02                                   ; satellite waiting ("M2")?
   13B2 F0 04         [ 4]  637         beq     L13B8
   13B4 C9 01         [ 2]  638         cmp     #0x01                                   ; satellite playing ("M1")? keep waiting
   13B6 F0 F0         [ 4]  639         beq     L13A8
   13B8                     640 L13B8:
   13B8 A9 00         [ 2]  641         lda     #0x00
   13BA 85 31         [ 3]  642         sta     SAT_TURN                                ; satellite's turn next
   13BC 20 94 17      [ 6]  643         jsr     PLAYTRK                                 ; play the show
   13BF                     644 ADVSEQ:
   13BF A5 57         [ 3]  645         lda     SEQ_TRK
   13C1 C5 56         [ 3]  646         cmp     SEEK_TRK
   13C3 D0 21         [ 4]  647         bne     L13E6                                   ; played a special, not the next show
   13C5 E6 57         [ 5]  648         inc     SEQ_TRK
   13C7 A5 57         [ 3]  649         lda     SEQ_TRK
   13C9 C9 06         [ 2]  650         cmp     #0x06                                   ; tracks 6-11 are specials, skip them
   13CB F0 14         [ 4]  651         beq     L13E1
   13CD C9 10         [ 2]  652         cmp     #0x10                                   ; tracks 16-21 are specials, skip them
   13CF F0 10         [ 4]  653         beq     L13E1
   13D1 C9 1A         [ 2]  654         cmp     #0x1A                                   ; past track 25?
   13D3 D0 11         [ 4]  655         bne     L13E6
   13D5 A9 02         [ 2]  656         lda     #0x02                                   ; wrap to track 2
   13D7 85 57         [ 3]  657         sta     SEQ_TRK
   13D9 A9 02         [ 2]  658         lda     #0x02
   13DB 8D 80 02      [ 4]  659         sta     U19_PORTA                               ; turn on RESET light
   13DE 4C 27 12      [ 3]  660         jmp     READY
                            661 ;
   13E1                     662 L13E1:
   13E1 18            [ 2]  663         clc
   13E2 69 06         [ 2]  664         adc     #0x06
   13E4 85 57         [ 3]  665         sta     SEQ_TRK
   13E6                     666 L13E6:
   13E6 E6 56         [ 5]  667         inc     SEEK_TRK
   13E8 20 FA 14      [ 6]  668         jsr     SEEKFWD                                 ; cue up the next track
   13EB 4C 3A 12      [ 3]  669         jmp     IDLE
                            670 ;
                            671 ;       Special selected, no directory: fixed track numbers
                            672 ;
   13EE                     673 SPECSEQ:
   13EE AD 02 02      [ 4]  674         lda     U18_PORTB
   13F1 85 5C         [ 3]  675         sta     LAMP_SAVE                               ; remember the lights
   13F3 29 0F         [ 2]  676         and     #0x0F
   13F5 85 5D         [ 3]  677         sta     LAMP_BLINK                              ; selected special light(s)
   13F7 6A            [ 2]  678         ror     a
   13F8 90 04         [ 4]  679         bcc     L13FE                                   ; not CHEER
   13FA A9 09         [ 2]  680         lda     #0x09                                   ; CHEER = track 9
   13FC D0 1F         [ 4]  681         bne     L141D
   13FE                     682 L13FE:
   13FE 6A            [ 2]  683         ror     a
   13FF 90 13         [ 4]  684         bcc     L1414                                   ; not B'DAY
   1401 18            [ 2]  685         clc
   1402 A9 06         [ 2]  686         lda     #0x06                                   ; B'DAY = tracks 6,7,8 in rotation
   1404 65 58         [ 3]  687         adc     BDAY_CTR
   1406 E6 58         [ 5]  688         inc     BDAY_CTR
   1408 A6 58         [ 3]  689         ldx     BDAY_CTR
   140A E0 03         [ 2]  690         cpx     #0x03
   140C 90 0F         [ 4]  691         bcc     L141D
   140E A2 00         [ 2]  692         ldx     #0x00
   1410 86 58         [ 3]  693         stx     BDAY_CTR
   1412 F0 09         [ 4]  694         beq     L141D
   1414                     695 L1414:
   1414 6A            [ 2]  696         ror     a
   1415 90 04         [ 4]  697         bcc     L141B                                   ; not INTRO
   1417 A9 0B         [ 2]  698         lda     #0x0B                                   ; INTRO = track 11
   1419 D0 02         [ 4]  699         bne     L141D
   141B                     700 L141B:
   141B A9 0A         [ 2]  701         lda     #0x0A                                   ; SPEC = track 10
   141D                     702 L141D:
   141D A6 57         [ 3]  703         ldx     SEQ_TRK
   141F E0 0E         [ 2]  704         cpx     #0x0E                                   ; in the second half of the tape?
   1421 90 03         [ 4]  705         bcc     L1426
   1423 18            [ 2]  706         clc
   1424 69 0A         [ 2]  707         adc     #0x0A                                   ; use tracks 16-21 instead
   1426                     708 L1426:
   1426 85 56         [ 3]  709         sta     SEEK_TRK
                            710 ;
                            711 ;       Cue up the special, wait for its button to be pushed again
                            712 ;
   1428                     713 SPECCUE:
   1428 20 EA 14      [ 6]  714         jsr     SEEKTRK                                 ; seek to the selected track
   142B 20 4F 15      [ 6]  715         jsr     CUETRK                                  ; play until data carrier, then stop
   142E 20 FF 18      [ 6]  716         jsr     AUDIO_IDLE                              ; background audio on
   1431                     717 L1431:
   1431 20 B8 19      [ 6]  718         jsr     AUPDATE
   1434 20 22 17      [ 6]  719         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   1437 A5 32         [ 3]  720         lda     UART_RESULT
   1439 C9 02         [ 2]  721         cmp     #0x02                                   ; satellite waiting ("M2")?
   143B F0 04         [ 4]  722         beq     SPECWAIT
   143D C9 01         [ 2]  723         cmp     #0x01                                   ; satellite playing ("M1")? keep waiting
   143F F0 F0         [ 4]  724         beq     L1431
   1441                     725 SPECWAIT:
   1441 A9 3C         [ 2]  726         lda     #0x3C                                   ; 60 x 10s = 10 minutes
   1443 85 53         [ 3]  727         sta     TIMER_10S                               ; start a 10 minute timeout
   1445                     728 L1445:
   1445 A9 FA         [ 2]  729         lda     #0xFA                                   ; 250ms
   1447 85 4C         [ 3]  730         sta     TIMER_1MS_B
   1449                     731 L1449:
   1449 20 CC 15      [ 6]  732         jsr     BTNSCAN                                 ; Wait for the selected button to be pushed again
   144C A5 5A         [ 3]  733         lda     BTN_STATE
   144E D0 15         [ 4]  734         bne     SPECBTN                                 ; button pushed
   1450 A5 53         [ 3]  735         lda     TIMER_10S
   1452 F0 22         [ 4]  736         beq     SPECABORT                               ; timed out, cancel
   1454 20 B8 19      [ 6]  737         jsr     AUPDATE
   1457 A5 4C         [ 3]  738         lda     TIMER_1MS_B
   1459 D0 EE         [ 4]  739         bne     L1449
   145B AD 02 02      [ 4]  740         lda     U18_PORTB
   145E 45 5D         [ 3]  741         eor     LAMP_BLINK                              ; blink the selected light(s)
   1460 8D 02 02      [ 4]  742         sta     U18_PORTB
   1463 D0 E0         [ 4]  743         bne     L1445                                   ; (always)
   1465                     744 SPECBTN:
   1465 20 B8 19      [ 6]  745         jsr     AUPDATE
   1468 20 CC 15      [ 6]  746         jsr     BTNSCAN
   146B A5 5A         [ 3]  747         lda     BTN_STATE
   146D D0 F6         [ 4]  748         bne     SPECBTN                                 ; wait for debounce to finish
   146F AD 02 02      [ 4]  749         lda     U18_PORTB
   1472 C5 5C         [ 3]  750         cmp     LAMP_SAVE                               ; same lights as when selected?
   1474 F0 03         [ 4]  751         beq     SPECPLAY                                ; yes, play it
   1476                     752 SPECABORT:
   1476 4C 3F 12      [ 3]  753         jmp     IDLE1S                                  ; no (PROG or another button), cancel
                            754 ;
   1479                     755 SPECPLAY:
   1479 20 94 17      [ 6]  756         jsr     PLAYTRK                                 ; play the show
   147C E6 56         [ 5]  757         inc     SEEK_TRK
   147E 20 FA 14      [ 6]  758         jsr     SEEKFWD                                 ; cue up the next track
   1481 4C 3A 12      [ 3]  759         jmp     IDLE
                            760 ;
                            761 ;       Special selected, with directory
                            762 ;
   1484                     763 SPECDIR:
   1484 AD 02 02      [ 4]  764         lda     U18_PORTB
   1487 85 5C         [ 3]  765         sta     LAMP_SAVE                               ; remember the lights
   1489 29 0F         [ 2]  766         and     #0x0F
   148B 85 5D         [ 3]  767         sta     LAMP_BLINK                              ; selected special light(s)
   148D 6A            [ 2]  768         ror     a
   148E 90 03         [ 4]  769         bcc     L1493
   1490 4C B0 14      [ 3]  770         jmp     SEL_CHEER                               ; CHEER
                            771 ;
   1493                     772 L1493:
   1493 6A            [ 2]  773         ror     a
   1494 90 03         [ 4]  774         bcc     L1499
   1496 4C A2 14      [ 3]  775         jmp     SEL_BDAY                                ; B'DAY
                            776 ;
   1499                     777 L1499:
   1499 6A            [ 2]  778         ror     a
   149A 90 03         [ 4]  779         bcc     L149F
   149C 4C CC 14      [ 3]  780         jmp     SEL_INTRO                               ; INTRO
                            781 ;
   149F                     782 L149F:
   149F 4C BE 14      [ 3]  783         jmp     SEL_SPEC                                ; SPEC
                            784 ;
   14A2                     785 SEL_BDAY:
   14A2 A9 42         [ 2]  786         lda     #'B                                     ; find the next 'B' (B'DAY) track
   14A4 85 4A         [ 3]  787         sta     DIR_TYPE
   14A6 A6 45         [ 3]  788         ldx     DIRIDX_B
   14A8 20 DA 14      [ 6]  789         jsr     FINDTYPE
   14AB 86 45         [ 3]  790         stx     DIRIDX_B
   14AD 4C 28 14      [ 3]  791         jmp     SPECCUE
                            792 ;
   14B0                     793 SEL_CHEER:
   14B0 A9 43         [ 2]  794         lda     #'C                                     ; find the next 'C' (CHEER) track
   14B2 85 4A         [ 3]  795         sta     DIR_TYPE
   14B4 A6 46         [ 3]  796         ldx     DIRIDX_C
   14B6 20 DA 14      [ 6]  797         jsr     FINDTYPE
   14B9 86 46         [ 3]  798         stx     DIRIDX_C
   14BB 4C 28 14      [ 3]  799         jmp     SPECCUE
                            800 ;
   14BE                     801 SEL_SPEC:
   14BE A9 53         [ 2]  802         lda     #'S                                     ; find the next 'S' (SPEC) track
   14C0 85 4A         [ 3]  803         sta     DIR_TYPE
   14C2 A6 47         [ 3]  804         ldx     DIRIDX_S
   14C4 20 DA 14      [ 6]  805         jsr     FINDTYPE
   14C7 86 47         [ 3]  806         stx     DIRIDX_S
   14C9 4C 28 14      [ 3]  807         jmp     SPECCUE
                            808 ;
   14CC                     809 SEL_INTRO:
   14CC A9 49         [ 2]  810         lda     #'I                                     ; find the next 'I' (INTRO) track
   14CE 85 4A         [ 3]  811         sta     DIR_TYPE
   14D0 A6 48         [ 3]  812         ldx     DIRIDX_I
   14D2 20 DA 14      [ 6]  813         jsr     FINDTYPE
   14D5 86 48         [ 3]  814         stx     DIRIDX_I
   14D7 4C 28 14      [ 3]  815         jmp     SPECCUE
                            816 ;
                            817 ;       Find the next directory entry of type DIR_TYPE after x
                            818 ;
   14DA                     819 FINDTYPE:
   14DA E8            [ 2]  820         inx                                             ; next directory entry
   14DB E0 1F         [ 2]  821         cpx     #0x1F                                   ; past entry 30?
   14DD D0 02         [ 4]  822         bne     L14E1
   14DF A2 02         [ 2]  823         ldx     #0x02                                   ; wrap to track 2
   14E1                     824 L14E1:
   14E1 B5 70         [ 4]  825         lda     DIR_TABLE,x                             ; DIR_TABLE,x - note: x >= 0x10 reaches I/O space (0x80+)
   14E3 C5 4A         [ 3]  826         cmp     DIR_TYPE                                ; the type we want?
   14E5 D0 F3         [ 4]  827         bne     FINDTYPE
   14E7 86 56         [ 3]  828         stx     SEEK_TRK                                ; found, seek to it
   14E9 60            [ 6]  829         rts
                            830 ;
                            831 ;       Seek the tape to track SEEK_TRK
                            832 ;
   14EA                     833 SEEKTRK:
   14EA A5 56         [ 3]  834         lda     SEEK_TRK                                ; A = seek track
   14EC C5 55         [ 3]  835         cmp     TRACK_CTR
   14EE 90 06         [ 4]  836         bcc     L14F6                                   ; if seek track < last track, rewind
   14F0 F0 03         [ 4]  837         beq     L14F5                                   ; if seek track = last track, return
   14F2 20 FA 14      [ 6]  838         jsr     SEEKFWD                                 ; if seek track > last track, ffwd
   14F5                     839 L14F5:
   14F5 60            [ 6]  840         rts
                            841 ;
   14F6                     842 L14F6:
   14F6 20 13 15      [ 6]  843         jsr     SEEKREV
   14F9 60            [ 6]  844         rts
                            845 ;
   14FA                     846 SEEKFWD:
   14FA A9 20         [ 2]  847         lda     #TAPEMODE_FFWD
   14FC 20 AF 15      [ 6]  848         jsr     TAPECMD                                 ; FFWD Tape
   14FF 20 87 15      [ 6]  849         jsr     WAITTONE                                ; wait for the next track marker
   1502 E6 55         [ 5]  850         inc     TRACK_CTR
   1504 A5 55         [ 3]  851         lda     TRACK_CTR
   1506 8D 82 02      [ 4]  852         sta     U19_PORTB                               ; show track number on CPU LEDs
   1509 A5 56         [ 3]  853         lda     SEEK_TRK
   150B C5 55         [ 3]  854         cmp     TRACK_CTR
   150D D0 EB         [ 4]  855         bne     SEEKFWD
   150F 20 2E 15      [ 6]  856         jsr     ALIGNTRK                                ; back up to the start of the track
   1512 60            [ 6]  857         rts
                            858 ;
   1513                     859 SEEKREV:
   1513 E6 55         [ 5]  860         inc     TRACK_CTR                               ; rewinding: the marker of the current track comes first
   1515                     861 L1515:
   1515 A9 40         [ 2]  862         lda     #TAPEMODE_REWIND
   1517 20 AF 15      [ 6]  863         jsr     TAPECMD                                 ; REWIND Tape
   151A 20 87 15      [ 6]  864         jsr     WAITTONE                                ; wait for the previous track marker
   151D C6 55         [ 5]  865         dec     TRACK_CTR
   151F A5 55         [ 3]  866         lda     TRACK_CTR
   1521 8D 82 02      [ 4]  867         sta     U19_PORTB                               ; show track number on CPU LEDs
   1524 A5 56         [ 3]  868         lda     SEEK_TRK
   1526 C5 55         [ 3]  869         cmp     TRACK_CTR
   1528 D0 EB         [ 4]  870         bne     L1515
   152A 20 41 15      [ 6]  871         jsr     ALIGNFWD                                ; forward to the start of the track
   152D 60            [ 6]  872         rts
                            873 ;
                            874 ;       Back up to the start of the track marker
                            875 ;
   152E                     876 ALIGNTRK:
   152E A9 40         [ 2]  877         lda     #TAPEMODE_REWIND
   1530 20 AF 15      [ 6]  878         jsr     TAPECMD                                 ; REWIND Tape
   1533 20 87 15      [ 6]  879         jsr     WAITTONE                                ; back over the track marker
   1536 A9 03         [ 2]  880         lda     #0x03                                   ; 0.3 secs
   1538 85 4F         [ 3]  881         sta     TIMER_100MS_A
   153A                     882 L153A:
   153A 20 B8 19      [ 6]  883         jsr     AUPDATE
   153D A5 4F         [ 3]  884         lda     TIMER_100MS_A
   153F D0 F9         [ 4]  885         bne     L153A
   1541                     886 ALIGNFWD:
   1541 A9 20         [ 2]  887         lda     #TAPEMODE_FFWD
   1543 20 AF 15      [ 6]  888         jsr     TAPECMD                                 ; FFWD Tape
   1546 20 87 15      [ 6]  889         jsr     WAITTONE                                ; forward to the track marker
   1549 A9 10         [ 2]  890         lda     #TAPEMODE_STOP
   154B 20 AF 15      [ 6]  891         jsr     TAPECMD                                 ; STOP Tape
   154E 60            [ 6]  892         rts
                            893 ;
                            894 ;       Cue the tape: play until data carrier, then stop
                            895 ;
   154F                     896 CUETRK:
   154F A5 6B         [ 3]  897         lda     CUE_STATE                               ; already cued?
   1551 30 33         [ 4]  898         bmi     L1586
   1553 A9 80         [ 2]  899         lda     #TAPEMODE_PLAY
   1555 20 AF 15      [ 6]  900         jsr     TAPECMD                                 ; PLAY Tape
   1558 A9 FA         [ 2]  901         lda     #0xFA                                   ; 250 msec
   155A 85 4B         [ 3]  902         sta     TIMER_1MS_A
   155C                     903 L155C:
   155C 20 B8 19      [ 6]  904         jsr     AUPDATE
   155F A5 4B         [ 3]  905         lda     TIMER_1MS_A
   1561 D0 F9         [ 4]  906         bne     L155C                                   ; wait 250 msec
   1563                     907 L1563:
   1563 20 B8 19      [ 6]  908         jsr     AUPDATE
   1566 AD 02 03      [ 4]  909         lda     transport_periph$ddr_reg_b              ; wait for carrier
   1569 6A            [ 2]  910         ror     a
   156A 90 F7         [ 4]  911         bcc     L1563
   156C A9 A0         [ 2]  912         lda     #0xA0                                   ; 160 msec
   156E 85 4B         [ 3]  913         sta     TIMER_1MS_A
   1570                     914 L1570:
   1570 AD 02 03      [ 4]  915         lda     transport_periph$ddr_reg_b
   1573 6A            [ 2]  916         ror     a
   1574 90 E6         [ 4]  917         bcc     L155C                                   ; carrier lost, start over
   1576 20 B8 19      [ 6]  918         jsr     AUPDATE
   1579 A5 4B         [ 3]  919         lda     TIMER_1MS_A
   157B D0 F3         [ 4]  920         bne     L1570                                   ; until 160 msec of consecutive carrier
   157D A9 10         [ 2]  921         lda     #TAPEMODE_STOP
   157F 20 AF 15      [ 6]  922         jsr     TAPECMD                                 ; STOP tape at the start of the data
   1582 A9 80         [ 2]  923         lda     #0x80
   1584 85 6B         [ 3]  924         sta     CUE_STATE                               ; cued
   1586                     925 L1586:
   1586 60            [ 6]  926         rts
                            927 ;
                            928 ;       Wait for a track marker tone during FFWD/REWIND
                            929 ;       (33 zero crossings, each within 20ms)
                            930 ;
   1587                     931 WAITTONE:
   1587 A5 55         [ 3]  932         lda     TRACK_CTR
   1589 8D 82 02      [ 4]  933         sta     U19_PORTB                               ; show track number on CPU LEDs
   158C                     934 L158C:
   158C A9 00         [ 2]  935         lda     #0x00
   158E 85 59         [ 3]  936         sta     ZEROCROSS_CTR
   1590                     937 L1590:
   1590 AD 02 03      [ 4]  938         lda     transport_periph$ddr_reg_b              ; clear CB1 (tone edge) flag
   1593 A9 14         [ 2]  939         lda     #0x14
   1595 85 4B         [ 3]  940         sta     TIMER_1MS_A                             ; set a 20ms timer
   1597 E6 59         [ 5]  941         inc     ZEROCROSS_CTR
   1599 A5 59         [ 3]  942         lda     ZEROCROSS_CTR
   159B C9 21         [ 2]  943         cmp     #0x21                                   ; wait for 33 rising edges, each within 20ms window
   159D B0 0F         [ 4]  944         bcs     L15AE                                   ; found, exit
   159F                     945 L159F:
   159F 20 B8 19      [ 6]  946         jsr     AUPDATE                                 ; run animations
   15A2 A5 4B         [ 3]  947         lda     TIMER_1MS_A
   15A4 F0 E6         [ 4]  948         beq     L158C                                   ; 20 msec without an edge, start over
   15A6 AD 03 03      [ 4]  949         lda     transport_control_reg_b                 ; transport CB1 rising edge?
   15A9 10 F4         [ 4]  950         bpl     L159F                                   ; if not, keep waiting
   15AB 4C 90 15      [ 3]  951         jmp     L1590
                            952 ;
   15AE                     953 L15AE:
   15AE 60            [ 6]  954         rts
                            955 ;
                            956 ;       Send Transport command for 0.250 sec
                            957 ;       (Unified)
                            958 ;
   15AF                     959 TAPECMD:
   15AF 8D 02 03      [ 4]  960         sta     transport_periph$ddr_reg_b              ; enable output line
   15B2 A9 FA         [ 2]  961         lda     #0xFA
   15B4 85 4B         [ 3]  962         sta     TIMER_1MS_A
   15B6                     963 L15B6:
   15B6 20 B8 19      [ 6]  964         jsr     AUPDATE                                 ; run animations
   15B9 A5 4B         [ 3]  965         lda     TIMER_1MS_A
   15BB D0 F9         [ 4]  966         bne     L15B6
   15BD AD 02 03      [ 4]  967         lda     transport_periph$ddr_reg_b
   15C0 29 60         [ 2]  968         and     #TAPEMODE_REWIND | #TAPEMODE_FFWD       ; Is it a REWIND or FFWD?
   15C2 D0 07         [ 4]  969         bne     L15CB                                   ; Yes, go to exit
   15C4 A9 00         [ 2]  970         lda     #0x00                                   ; else unassert STOP or PLAY
   15C6 8D 02 03      [ 4]  971         sta     transport_periph$ddr_reg_b              ; and then exit
   15C9 85 6B         [ 3]  972         sta     CUE_STATE                               ; STOP/PLAY: tape is no longer cued
   15CB                     973 L15CB:
   15CB 60            [ 6]  974         rts
                            975 ;
                            976 ;       Read and debounce the buttons
                            977 ;
   15CC                     978 BTNSCAN:
   15CC A5 5A         [ 3]  979         lda     BTN_STATE
   15CE D0 29         [ 4]  980         bne     L15F9                                   ; debounce in progress
   15D0 AD 00 02      [ 4]  981         lda     U18_PORTA                               ; read buttons, active low
   15D3 49 FF         [ 2]  982         eor     #0xFF                                   ; now active high
   15D5 F0 21         [ 4]  983         beq     L15F8                                   ; nothing pushed, jump to exit
   15D7 85 5B         [ 3]  984         sta     BTN_NEW                                 ; buffer buttons (active high) in BTN_NEW
   15D9 10 09         [ 4]  985         bpl     L15E4                                   ; PROG not pushed, jump
   15DB 4D 02 02      [ 4]  986         eor     U18_PORTB                               ; PROG pushed: toggle the lights of all pushed buttons
   15DE 8D 02 02      [ 4]  987         sta     U18_PORTB
   15E1 4C F0 15      [ 3]  988         jmp     L15F0
                            989 ;
   15E4                     990 L15E4:
   15E4 AD 02 02      [ 4]  991         lda     U18_PORTB
   15E7 29 80         [ 2]  992         and     #0x80
   15E9 F0 0D         [ 4]  993         beq     L15F8                                   ; ignore other buttons unless the PROG light is on
   15EB 05 5B         [ 3]  994         ora     BTN_NEW                                 ; light the pushed buttons
   15ED 8D 02 02      [ 4]  995         sta     U18_PORTB
   15F0                     996 L15F0:
   15F0 A9 80         [ 2]  997         lda     #0x80
   15F2 85 5A         [ 3]  998         sta     BTN_STATE                               ; debounce state 0x80: pushed
   15F4 A9 14         [ 2]  999         lda     #0x14                                   ; 20 msec
   15F6 85 4B         [ 3] 1000         sta     TIMER_1MS_A
   15F8                    1001 L15F8:
   15F8 60            [ 6] 1002         rts
                           1003 ;
   15F9                    1004 L15F9:
   15F9 A5 5A         [ 3] 1005         lda     BTN_STATE
   15FB 2A            [ 2] 1006         rol     a
   15FC 90 09         [ 4] 1007         bcc     L1607                                   ; state 0x80?
   15FE A5 4B         [ 3] 1008         lda     TIMER_1MS_A                             ; 20 msec yet?
   1600 D0 20         [ 4] 1009         bne     L1622
   1602 A9 40         [ 2] 1010         lda     #0x40                                   ; state 0x40: wait for release
   1604 85 5A         [ 3] 1011         sta     BTN_STATE
   1606 60            [ 6] 1012         rts
                           1013 ;
   1607                    1014 L1607:
   1607 2A            [ 2] 1015         rol     a
   1608 90 10         [ 4] 1016         bcc     L161A                                   ; state 0x40?
   160A AD 00 02      [ 4] 1017         lda     U18_PORTA                               ; read buttons, active low
   160D 49 FF         [ 2] 1018         eor     #0xFF                                   ; now active high
   160F D0 11         [ 4] 1019         bne     L1622                                   ; something pushed, exit
   1611 A9 20         [ 2] 1020         lda     #0x20
   1613 85 5A         [ 3] 1021         sta     BTN_STATE                               ; state 0x20: released
   1615 A9 14         [ 2] 1022         lda     #0x14
   1617 85 4B         [ 3] 1023         sta     TIMER_1MS_A                             ; 20 msec
   1619 60            [ 6] 1024         rts
                           1025 ;
   161A                    1026 L161A:
   161A A5 4B         [ 3] 1027         lda     TIMER_1MS_A                             ; state 0x20: 20 msec yet?
   161C D0 04         [ 4] 1028         bne     L1622
   161E A9 00         [ 2] 1029         lda     #0x00
   1620 85 5A         [ 3] 1030         sta     BTN_STATE                               ; state 0: done
   1622                    1031 L1622:
   1622 60            [ 6] 1032         rts
                           1033 ;
                           1034 ;        Do AGC Mic Logic
                           1035 ;
   1623                    1036 AGCUPD:
   1623 AD 80 02      [ 4] 1037         lda     U19_PORTA                               ; read AGC knob
   1626 49 FF         [ 2] 1038         eor     #0xFF                                   ; invert the bits
   1628 4A            [ 2] 1039         lsr     a                                       ; get into lower nibble
   1629 4A            [ 2] 1040         lsr     a
   162A 4A            [ 2] 1041         lsr     a
   162B 4A            [ 2] 1042         lsr     a
   162C 18            [ 2] 1043         clc
   162D 65 5E         [ 3] 1044         adc     AGC_LEVEL                               ; add audio level to it
   162F AA            [ 2] 1045         tax
   1630 BD AB 16      [ 5] 1046         lda     AGCTABLE,x                              ; and get the table value
   1633 85 62         [ 3] 1047         sta     AGC_GAIN                                ; store this value in AGC_GAIN
   1635 A5 4D         [ 3] 1048         lda     TIMER_1MS_C                             ; 10ms timer expired?
   1637 D0 16         [ 4] 1049         bne     L164F                                   ; no, just update CPU Leds
   1639 A9 0A         [ 2] 1050         lda     #0x0A
   163B 85 4D         [ 3] 1051         sta     TIMER_1MS_C                             ; restart 10ms timer
   163D A5 62         [ 3] 1052         lda     AGC_GAIN                                ; every 10ms, adjust gain by 1 if needed
   163F CD 82 03      [ 4] 1053         cmp     audio_periph$ddr_reg_b                  ; compare with current value
   1642 90 08         [ 4] 1054         bcc     L164C
   1644 F0 09         [ 4] 1055         beq     L164F
   1646 EE 82 03      [ 6] 1056         inc     audio_periph$ddr_reg_b                  ; increase value
   1649 4C 4F 16      [ 3] 1057         jmp     L164F
                           1058 ;
   164C                    1059 L164C:
   164C CE 82 03      [ 6] 1060         dec     audio_periph$ddr_reg_b                  ; decrease value
   164F                    1061 L164F:
   164F AD 82 03      [ 4] 1062         lda     audio_periph$ddr_reg_b                  ; update CPU leds with value
   1652 8D 82 02      [ 4] 1063         sta     U19_PORTB
   1655 60            [ 6] 1064         rts
                           1065 ;
                           1066 ;       Measure the AGC mic level in the background
                           1067 ;       Average of 8 samples, 1 per second, averaged with the previous level
                           1068 ;
   1656                    1069 AGCMICRD:
   1656 A5 63         [ 3] 1070         lda     AGC_STATE                               ; measurement started?
   1658 D0 15         [ 4] 1071         bne     L166F
   165A A9 7F         [ 2] 1072         lda     #0x7F
   165C 85 63         [ 3] 1073         sta     AGC_STATE                               ; start: measuring
   165E 20 0A 19      [ 6] 1074         jsr     AUDIO_OFF                               ; audio off while measuring
   1661 A9 0A         [ 2] 1075         lda     #0x0A
   1663 85 51         [ 3] 1076         sta     TIMER_100MS_C                           ; 1 second per sample
   1665 A5 5E         [ 3] 1077         lda     AGC_LEVEL
   1667 85 5F         [ 3] 1078         sta     AGC_LAST                                ; keep the previous level
   1669 A9 00         [ 2] 1079         lda     #0x00
   166B 85 61         [ 3] 1080         sta     AGC_ACCUM                               ; init agc accumulator
   166D 85 60         [ 3] 1081         sta     AGC_SAMPLES                             ; init agc sample counter
   166F                    1082 L166F:
   166F A5 51         [ 3] 1083         lda     TIMER_100MS_C
   1671 D0 1C         [ 4] 1084         bne     L168F                                   ; 1 second yet?
   1673 A9 0A         [ 2] 1085         lda     #0x0A
   1675 85 51         [ 3] 1086         sta     TIMER_100MS_C
   1677 A5 60         [ 3] 1087         lda     AGC_SAMPLES
   1679 C9 08         [ 2] 1088         cmp     #0x08                                   ; 8 samples?
   167B F0 13         [ 4] 1089         beq     L1690                                   ; yes - jump to final calculation
   167D E6 60         [ 5] 1090         inc     AGC_SAMPLES                             ; increment the sample counter
   167F A2 09         [ 2] 1091         ldx     #0x09
   1681 38            [ 2] 1092         sec
   1682 AD 80 03      [ 4] 1093         lda     audio_periph$ddr_reg_a                  ; read the agc mic level
   1685                    1094 L1685:
   1685 2A            [ 2] 1095         rol     a
   1686 CA            [ 2] 1096         dex
   1687 90 FC         [ 4] 1097         bcc     L1685
   1689 18            [ 2] 1098         clc
   168A 8A            [ 2] 1099         txa                                             ; 8=high bit7, 0=no high bits
   168B 65 61         [ 3] 1100         adc     AGC_ACCUM                               ; add it into AGC_ACCUM (do this 8 times)
   168D 85 61         [ 3] 1101         sta     AGC_ACCUM
   168F                    1102 L168F:
   168F 60            [ 6] 1103         rts
                           1104 ;
   1690                    1105 L1690:
   1690 46 61         [ 5] 1106         lsr     AGC_ACCUM                               ; divide by 8 (average of 8 samples)
   1692 46 61         [ 5] 1107         lsr     AGC_ACCUM
   1694 46 61         [ 5] 1108         lsr     AGC_ACCUM
   1696 A5 61         [ 3] 1109         lda     AGC_ACCUM
   1698 18            [ 2] 1110         clc
   1699 65 5F         [ 3] 1111         adc     AGC_LAST
   169B 4A            [ 2] 1112         lsr     a                                       ; average with the previous level
   169C 85 5E         [ 3] 1113         sta     AGC_LEVEL                               ; store agc value in AGC_LEVEL
   169E A9 00         [ 2] 1114         lda     #0x00
   16A0 85 61         [ 3] 1115         sta     AGC_ACCUM
   16A2 85 60         [ 3] 1116         sta     AGC_SAMPLES
   16A4 A9 FF         [ 2] 1117         lda     #0xFF
   16A6 85 63         [ 3] 1118         sta     AGC_STATE                               ; measurement done
   16A8 4C FF 18      [ 3] 1119         jmp     AUDIO_IDLE                              ; background audio back on
                           1120 ;
                           1121 ;   AGC table
                           1122 ;
   16AB                    1123 AGCTABLE:
   16AB 03 04 06 08        1124         .db     0x03, 0x04, 0x06, 0x08
   16AF 10 16 20 2D        1125         .db     0x10, 0x16, 0x20, 0x2D
   16B3 40 5A 80 BF        1126         .db     0x40, 0x5A, 0x80, 0xBF
   16B7 FF FF FF FF        1127         .db     0xFF, 0xFF, 0xFF, 0xFF
   16BB FF                 1128         .db     0xFF
                           1129 ;
                           1130 ;       Init boards
                           1131 ;
   16BC                    1132 INITBRDS:
   16BC A2 00         [ 2] 1133         ldx     #0x00
   16BE                    1134 NEXTBRD:
   16BE A9 30         [ 2] 1135         lda     #0x30
   16C0 95 81         [ 4] 1136         sta     board_1_control_reg_a,x                 ; boardX CA2 low, DDR select
   16C2 95 83         [ 4] 1137         sta     board_1_control_reg_b,x                 ; boardX CB2 low, DDR select
   16C4 A9 FF         [ 2] 1138         lda     #0xFF
   16C6 95 80         [ 4] 1139         sta     board_1_periph$ddr_reg_a,x              ; all A pins to outputs
   16C8 95 82         [ 4] 1140         sta     board_1_periph$ddr_reg_b,x              ; all B pins to outputs
   16CA A9 34         [ 2] 1141         lda     #0x34
   16CC 95 81         [ 4] 1142         sta     board_1_control_reg_a,x                 ; A peripheral selected
   16CE 95 83         [ 4] 1143         sta     board_1_control_reg_b,x                 ; B peripheral selected
   16D0 A9 00         [ 2] 1144         lda     #0x00
   16D2 95 80         [ 4] 1145         sta     board_1_periph$ddr_reg_a,x              ; A solenoids off
   16D4 95 82         [ 4] 1146         sta     board_1_periph$ddr_reg_b,x              ; B solenoids off
   16D6 E8            [ 2] 1147         inx
   16D7 E8            [ 2] 1148         inx
   16D8 E8            [ 2] 1149         inx
   16D9 E8            [ 2] 1150         inx
   16DA E0 18         [ 2] 1151         cpx     #0x18                                   ; do for boards 1-6
   16DC 90 E0         [ 4] 1152         bcc     NEXTBRD
   16DE A9 30         [ 2] 1153         lda     #0x30                                   ; boards 7/8: CA2/CB2 low, DDR select
   16E0 85 99         [ 3] 1154         sta     board_7_control_reg_a
   16E2 85 9B         [ 3] 1155         sta     board_7_control_reg_b
   16E4 85 9D         [ 3] 1156         sta     board_8_control_reg_a
   16E6 85 9F         [ 3] 1157         sta     board_8_control_reg_b
   16E8 A9 FF         [ 2] 1158         lda     #0xFF                                   ; all pins outputs
   16EA 85 98         [ 3] 1159         sta     board_7_periph$ddr_reg_a
   16EC 85 9A         [ 3] 1160         sta     board_7_periph$ddr_reg_b
   16EE 85 9C         [ 3] 1161         sta     board_8_periph$ddr_reg_a
   16F0 85 9E         [ 3] 1162         sta     board_8_periph$ddr_reg_b
   16F2 A9 34         [ 2] 1163         lda     #0x34                                   ; peripheral selected
   16F4 85 99         [ 3] 1164         sta     board_7_control_reg_a
   16F6 85 9B         [ 3] 1165         sta     board_7_control_reg_b
   16F8 85 9D         [ 3] 1166         sta     board_8_control_reg_a
   16FA 85 9F         [ 3] 1167         sta     board_8_control_reg_b
   16FC AD 00 10      [ 4] 1168         lda     CFG_LIGHT7A                             ; boards 7/8 idle lights from the settings
   16FF 85 98         [ 3] 1169         sta     board_7_periph$ddr_reg_a
   1701 AD 01 10      [ 4] 1170         lda     CFG_LIGHT7B
   1704 85 9A         [ 3] 1171         sta     board_7_periph$ddr_reg_b
   1706 AD 02 10      [ 4] 1172         lda     CFG_LIGHT8A
   1709 85 9C         [ 3] 1173         sta     board_8_periph$ddr_reg_a
   170B AD 03 10      [ 4] 1174         lda     CFG_LIGHT8B
   170E 85 9E         [ 3] 1175         sta     board_8_periph$ddr_reg_b
   1710 A9 24         [ 2] 1176         lda     #0x24
   1712 85 64         [ 3] 1177         sta     CURR_CHANNEL                            ; no channel selected (0x24 is ignored)
   1714 A9 00         [ 2] 1178         lda     #0x00
   1716 85 67         [ 3] 1179         sta     CURR_PORT+1                             ; high byte of the port pointer
   1718 85 69         [ 3] 1180         sta     BLINK_5B                                ; clear the board 5B shadow
   171A 85 6A         [ 3] 1181         sta     PULSE_6A                                ; clear the board 6A shadow
   171C AD 00 03      [ 4] 1182         lda     transport_periph$ddr_reg_a              ; Clear Transport Byte flag
   171F A0 00         [ 2] 1183         ldy     #0x00
   1721 60            [ 6] 1184         rts
                           1185 ;
                           1186 ;       Listen to the satellite for 0.2s: UART_RESULT = 1 for "M1", 2 for "M2"
                           1187 ;
   1722                    1188 UARTRECV:
   1722 A9 00         [ 2] 1189         lda     #0x00
   1724 85 33         [ 3] 1190         sta     UART_RBYTE                              ; clear UART receive state
   1726 A9 02         [ 2] 1191         lda     #0x02
   1728 85 4F         [ 3] 1192         sta     TIMER_100MS_A                           ; listen for 0.2 secs
   172A                    1193 L172A:
   172A AD 02 01      [ 4] 1194         lda     UART_02                                 ; read 6850 status
   172D 29 05         [ 2] 1195         and     #0x05                                   ; status: bit 0 = RDRF (rcv data), bit 2 = DCD
   172F F0 1F         [ 4] 1196         beq     L1750
   1731 A5 33         [ 3] 1197         lda     UART_RBYTE
   1733 D0 0C         [ 4] 1198         bne     L1741
   1735 AD 01 01      [ 4] 1199         lda     UART_01
   1738 C9 4D         [ 2] 1200         cmp     #'M                                     ; 'M' - 1st byte of a status?
   173A D0 14         [ 4] 1201         bne     L1750
   173C E6 33         [ 5] 1202         inc     UART_RBYTE
   173E 4C 50 17      [ 3] 1203         jmp     L1750
                           1204 ;
   1741                    1205 L1741:
   1741 A9 00         [ 2] 1206         lda     #0x00
   1743 85 33         [ 3] 1207         sta     UART_RBYTE
   1745 AD 01 01      [ 4] 1208         lda     UART_01
   1748 C9 31         [ 2] 1209         cmp     #'1                                     ; '1' - "M1" = satellite playing
   174A F0 10         [ 4] 1210         beq     L175C
   174C C9 32         [ 2] 1211         cmp     #'2                                     ; '2' - "M2" = satellite waiting
   174E F0 10         [ 4] 1212         beq     L1760
   1750                    1213 L1750:
   1750 20 B8 19      [ 6] 1214         jsr     AUPDATE                                 ; run animations
   1753 A5 4F         [ 3] 1215         lda     TIMER_100MS_A
   1755 D0 D3         [ 4] 1216         bne     L172A
   1757 A9 00         [ 2] 1217         lda     #0x00                                   ; no status received
   1759                    1218 L1759:
   1759 85 32         [ 3] 1219         sta     UART_RESULT                             ; UART_RESULT = 0, 1 or 2
   175B 60            [ 6] 1220         rts
                           1221 ;
   175C                    1222 L175C:
   175C A9 01         [ 2] 1223         lda     #0x01
   175E D0 F9         [ 4] 1224         bne     L1759
   1760                    1225 L1760:
   1760 A9 02         [ 2] 1226         lda     #0x02
   1762 D0 F5         [ 4] 1227         bne     L1759
                           1228 ;
                           1229 ;       Send "S" + A to the satellite, 4 times
                           1230 ;
   1764                    1231 UARTSEND:
   1764 48            [ 3] 1232         pha
   1765 A9 02         [ 2] 1233         lda     #0x02
   1767 85 4F         [ 3] 1234         sta     TIMER_100MS_A                           ; 0.2s timeout
   1769 A9 04         [ 2] 1235         lda     #0x04
   176B 85 30         [ 3] 1236         sta     UART_CNT                                ; send 4 times
   176D 68            [ 4] 1237         pla
   176E                    1238 L176E:
   176E 48            [ 3] 1239         pha
   176F 20 B8 19      [ 6] 1240         jsr     AUPDATE                                 ; run animations
   1772 A9 53         [ 2] 1241         lda     #'S
   1774 20 80 17      [ 6] 1242         jsr     UARTPUTC
   1777 68            [ 4] 1243         pla
   1778 20 80 17      [ 6] 1244         jsr     UARTPUTC                                ; then the parameter
   177B C6 30         [ 5] 1245         dec     UART_CNT
   177D D0 EF         [ 4] 1246         bne     L176E
   177F 60            [ 6] 1247         rts
                           1248 ;
   1780                    1249 UARTPUTC:
   1780 48            [ 3] 1250         pha
   1781                    1251 L1781:
   1781 20 B8 19      [ 6] 1252         jsr     AUPDATE                                 ; run animations
   1784 A5 4F         [ 3] 1253         lda     TIMER_100MS_A
   1786 F0 07         [ 4] 1254         beq     L178F                                   ; timed out, send anyway
   1788 AD 02 01      [ 4] 1255         lda     UART_02                                 ; read 6850 status
   178B 29 02         [ 2] 1256         and     #0x02                                   ; status bit 1 = TDRE (transmit data register empty)
   178D F0 F2         [ 4] 1257         beq     L1781
   178F                    1258 L178F:
   178F 68            [ 4] 1259         pla
   1790 8D 01 01      [ 4] 1260         sta     UART_01                                 ; send it
   1793 60            [ 6] 1261         rts
                           1262 ;
                           1263 ;       Play a show
                           1264 ;
   1794                    1265 PLAYTRK:
   1794 A9 80         [ 2] 1266         lda     #TAPEMODE_PLAY
   1796 20 AF 15      [ 6] 1267         jsr     TAPECMD                                 ; PLAY tape
   1799 20 AF 15      [ 6] 1268         jsr     TAPECMD                                 ; PLAY tape
   179C                    1269 L179C:
   179C AD 01 03      [ 4] 1270         lda     transport_control_reg_a                 ; Wait for '$' (0x24), the track header
   179F 0A            [ 2] 1271         asl     a
   17A0 90 FA         [ 4] 1272         bcc     L179C
   17A2 AD 00 03      [ 4] 1273         lda     transport_periph$ddr_reg_a              ; Read Transport Byte
   17A5 29 7F         [ 2] 1274         and     #0x7F
   17A7 C9 24         [ 2] 1275         cmp     #'$
   17A9 D0 F1         [ 4] 1276         bne     L179C
   17AB                    1277 L17AB:
   17AB AD 01 03      [ 4] 1278         lda     transport_control_reg_a                 ; eat any additional '$' received
   17AE 0A            [ 2] 1279         asl     a
   17AF 90 FA         [ 4] 1280         bcc     L17AB
   17B1 AD 00 03      [ 4] 1281         lda     transport_periph$ddr_reg_a              ; Read Transport Byte
   17B4 29 7F         [ 2] 1282         and     #0x7F
   17B6 C9 24         [ 2] 1283         cmp     #'$
   17B8 F0 F1         [ 4] 1284         beq     L17AB
   17BA 29 3F         [ 2] 1285         and     #0x3F                                   ; ('A'-'Z')(0x41-0x5A) -> (0x01-0x1A)(1-26)
   17BC C5 56         [ 3] 1286         cmp     SEEK_TRK                                ; is it the track we want?
   17BE F0 03         [ 4] 1287         beq     STARTSHOW
   17C0 4C 76 10      [ 3] 1288         jmp     RESET                                   ; no, start over
                           1289 ;
   17C3                    1290 STARTSHOW:
   17C3 20 BC 16      [ 6] 1291         jsr     INITBRDS                                ; init the boards
   17C6 20 F4 18      [ 6] 1292         jsr     AUDIO_SHOW                              ; tape audio on
   17C9 A9 41         [ 2] 1293         lda     #0x41
   17CB 85 92         [ 3] 1294         sta     board_5_periph$ddr_reg_b                ; board 5 PB6+PB0 on (show running)
   17CD                    1295 PLAYLOOP:
   17CD AD 01 03      [ 4] 1296         lda     transport_control_reg_a                 ; Wait for Transport Byte
   17D0 0A            [ 2] 1297         asl     a
   17D1 90 11         [ 4] 1298         bcc     L17E4
   17D3 AD 00 03      [ 4] 1299         lda     transport_periph$ddr_reg_a              ; Read Transport Byte
   17D6 29 7F         [ 2] 1300         and     #0x7F
   17D8 85 65         [ 3] 1301         sta     TAPE_BYTE                               ; store byte in TAPE_BYTE
   17DA C9 22         [ 2] 1302         cmp     #0x22
   17DC 90 EF         [ 4] 1303         bcc     PLAYLOOP                                ; ignore if < 0x22
   17DE C9 40         [ 2] 1304         cmp     #0x40
   17E0 B0 05         [ 4] 1305         bcs     CMDDISP                                 ; jump if >= 0x40
   17E2 85 64         [ 3] 1306         sta     CURR_CHANNEL                            ; it is a new channel (0x22-0x3F)
   17E4                    1307 L17E4:
   17E4 4C 6F 18      [ 3] 1308         jmp     PLAYCHK                                 ; check for 1ms tick
                           1309 ;
                           1310 ;       Command letter received - call the handler for the current channel
                           1311 ;
   17E7                    1312 CMDDISP:
   17E7 A5 64         [ 3] 1313         lda     CURR_CHANNEL                            ; command letter (0x40-0x7F): use the current channel
   17E9 29 7E         [ 2] 1314         and     #0x7E
   17EB 38            [ 2] 1315         sec
   17EC E9 22         [ 2] 1316         sbc     #0x22
   17EE AA            [ 2] 1317         tax                                             ; x = (CURR_CHANNEL & 0x7E) - 0x22
   17EF BD 14 1E      [ 5] 1318         lda     CHNLTBL,x                               ; look up its handler
   17F2 85 6C         [ 3] 1319         sta     CHNL_VEC
   17F4 BD 15 1E      [ 5] 1320         lda     CHNLTBL+1,x
   17F7 85 6D         [ 3] 1321         sta     CHNL_VEC+1
   17F9 20 FF 17      [ 6] 1322         jsr     CHNLJMP                                 ; call the channel handler
   17FC 4C CD 17      [ 3] 1323         jmp     PLAYLOOP
                           1324 ;
   17FF                    1325 CHNLJMP:
   17FF 6C 6C 00      [ 5] 1326         jmp     [CHNL_VEC]                              ; INFO: indirect jump
                           1327 ;
                           1328 ;       Process the command letter in TAPE_BYTE for the channel in CURR_CHANNEL
                           1329 ;       (or, at PROCCMDA, for the channel row in A)
                           1330 ;       Looks the letter up in the channel's 8 CMDTBL entries to get a bit,
                           1331 ;       then sets/clears that bit at [CURR_PORT] per CURR_CHANNEL bit 0
                           1332 ;       Returns carry set if found, carry clear if not
                           1333 ;       Handles 0x26/0x27, 0x32/0x33, 0x3E/0x3F
                           1334 ;
   1802                    1335 PROCCMD:
   1802 A5 64         [ 3] 1336         lda     CURR_CHANNEL                            ; read the current channel byte
   1804                    1337 PROCCMDA:
   1804 38            [ 2] 1338         sec
   1805 E9 26         [ 2] 1339         sbc     #0x26                                   ; row = (channel - 0x26) / 2
   1807 4A            [ 2] 1340         lsr     a
   1808 A8            [ 2] 1341         tay                                             ; y = row
   1809 B9 33 1E      [ 5] 1342         lda     PORTTBL,y
   180C 85 66         [ 3] 1343         sta     CURR_PORT                               ; port address for this row, from PORTTBL
   180E 98            [ 2] 1344         tya
   180F 0A            [ 2] 1345         asl     a
   1810 0A            [ 2] 1346         asl     a
   1811 0A            [ 2] 1347         asl     a
   1812 A8            [ 2] 1348         tay                                             ; y = row * 8 (offset into CMDTBL)
   1813 A9 01         [ 2] 1349         lda     #0x01
   1815 85 68         [ 3] 1350         sta     SOL_MASK                                ; start with bit 0 in SOL_MASK
   1817 A5 65         [ 3] 1351         lda     TAPE_BYTE                               ; get the command letter
   1819                    1352 L1819:
   1819 D9 85 1E      [ 5] 1353         cmp     CMDTBL,y                                ; find it in this channel's 8 letters
   181C F0 07         [ 4] 1354         beq     SETSOL
   181E C8            [ 2] 1355         iny
   181F 06 68         [ 5] 1356         asl     SOL_MASK                                ; now SOL_MASK has the right bit
   1821 90 F6         [ 4] 1357         bcc     L1819
   1823 18            [ 2] 1358         clc                                             ; code not found, return
   1824 60            [ 6] 1359         rts
                           1360 ;
   1825                    1361 SETSOL:
   1825 A0 00         [ 2] 1362         ldy     #0x00                                   ; code found
   1827 A5 64         [ 3] 1363         lda     CURR_CHANNEL                            ; channel byte
   1829 4A            [ 2] 1364         lsr     a                                       ; get bottom bit on/off into carry
   182A A5 68         [ 3] 1365         lda     SOL_MASK                                ; get bitmask
   182C B0 08         [ 4] 1366         bcs     L1836                                   ; if on, jump ahead
   182E 49 FF         [ 2] 1367         eor     #0xFF
   1830 31 66         [ 6] 1368         and     [CURR_PORT],y                           ; off: clear the bit
   1832                    1369 L1832:
   1832 91 66         [ 6] 1370         sta     [CURR_PORT],y                           ; set bit in [CURR_PORT]
   1834 38            [ 2] 1371         sec                                             ; code found
   1835 60            [ 6] 1372         rts
                           1373 ;
   1836                    1374 L1836:
   1836 11 66         [ 6] 1375         ora     [CURR_PORT],y                           ; on: set the bit
   1838 4C 32 18      [ 3] 1376         jmp     L1832
                           1377 ;
                           1378 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x28 (board 6B)
                           1379 ;
   183B                    1380 CHNL_3A:
   183B 20 02 18      [ 6] 1381         jsr     PROCCMD
   183E 90 01         [ 4] 1382         bcc     L1841
   1840 60            [ 6] 1383         rts
                           1384 ;
   1841                    1385 L1841:
   1841 A9 28         [ 2] 1386         lda     #0x28
   1843 4C 04 18      [ 3] 1387         jmp     PROCCMDA
                           1388 ;
                           1389 ;       Channel 0x22/0x23 - extended codes, one bit each
                           1390 ;
   1846                    1391 CHNL_22:
   1846 A5 65         [ 3] 1392         lda     TAPE_BYTE
   1848 C9 40         [ 2] 1393         cmp     #0x40
   184A 90 16         [ 4] 1394         bcc     L1862                                   ; < 0x40, ignore
   184C C9 60         [ 2] 1395         cmp     #0x60
   184E B0 12         [ 4] 1396         bcs     L1862                                   ; >= 0x60, ignore
   1850 38            [ 2] 1397         sec
   1851 E9 40         [ 2] 1398         sbc     #0x40                                   ; range is 0x00 to 0x1f now
   1853 0A            [ 2] 1399         asl     a
   1854 A8            [ 2] 1400         tay
   1855 B9 43 1E      [ 5] 1401         lda     EXTTBL,y                                ; port address from EXTTBL
   1858 85 66         [ 3] 1402         sta     CURR_PORT
   185A B9 44 1E      [ 5] 1403         lda     EXTTBL+1,y                              ; bit mask from EXTTBL
   185D 85 68         [ 3] 1404         sta     SOL_MASK
   185F 4C 25 18      [ 3] 1405         jmp     SETSOL                                  ; set or clear it
                           1406 ;
   1862                    1407 L1862:
   1862 60            [ 6] 1408         rts
                           1409 ;
                           1410 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x30 (board 5B flash)
                           1411 ;
   1863                    1412 CHNL_2A:
   1863 20 02 18      [ 6] 1413         jsr     PROCCMD
   1866 B0 05         [ 4] 1414         bcs     L186D
   1868 A9 30         [ 2] 1415         lda     #0x30
   186A 20 04 18      [ 6] 1416         jsr     PROCCMDA
   186D                    1417 L186D:
   186D 60            [ 6] 1418         rts
                           1419 ;
   186E                    1420 CHNL_38:
   186E 60            [ 6] 1421         rts
                           1422 ;
                           1423 ;       Housekeeping during the show (every 1ms tick)
                           1424 ;
   186F                    1425 PLAYCHK:
   186F AD 05 02      [ 4] 1426         lda     U18_edge_detect_control_DI_pos          ; 6532 interrupt flags: bit 7 = timer
   1872 30 03         [ 4] 1427         bmi     PLAYTICK                                ; polled-timer leftover, see notes
   1874 4C CD 17      [ 3] 1428         jmp     PLAYLOOP
                           1429 ;
   1877                    1430 PLAYTICK:
   1877 20 23 16      [ 6] 1431         jsr     AGCUPD
   187A AD 02 03      [ 4] 1432         lda     transport_periph$ddr_reg_b
   187D 4A            [ 2] 1433         lsr     a                                       ; carrier (PB0)?
   187E 90 04         [ 4] 1434         bcc     L1884
   1880 A9 06         [ 2] 1435         lda     #0x06
   1882 85 4B         [ 3] 1436         sta     TIMER_1MS_A                             ; carrier: restart 6 msec timeout
   1884                    1437 L1884:
   1884 A5 4B         [ 3] 1438         lda     TIMER_1MS_A
   1886 F0 07         [ 4] 1439         beq     ENDSHOW                                 ; carrier lost: show is over
   1888 AD 00 02      [ 4] 1440         lda     U18_PORTA                               ; read buttons, active low
   188B 29 40         [ 2] 1441         and     #0x40                                   ; SKIP button pushed?
   188D D0 0E         [ 4] 1442         bne     PULSE6A                                 ; if not, jump ahead
   188F                    1443 ENDSHOW:
   188F 20 BC 16      [ 6] 1444         jsr     INITBRDS                                ; End of show: init the boards
   1892 20 7B 19      [ 6] 1445         jsr     AUTOINIT                                ; restart animations
   1895 20 0A 19      [ 6] 1446         jsr     AUDIO_OFF                               ; audio off
   1898 A9 00         [ 2] 1447         lda     #0x00
   189A 85 63         [ 3] 1448         sta     AGC_STATE                               ; measure the mic again
   189C 60            [ 6] 1449         rts
                           1450 ;
                           1451 ;       Pulse board 6A bit 2: 17ms on / 43ms off, 10s max
                           1452 ;
   189D                    1453 PULSE6A:
   189D A5 6A         [ 3] 1454         lda     PULSE_6A
   189F AA            [ 2] 1455         tax
   18A0 29 04         [ 2] 1456         and     #0x04                                   ; bit 2 commanded on?
   18A2 F0 10         [ 4] 1457         beq     L18B4
   18A4 A5 4C         [ 3] 1458         lda     TIMER_1MS_B
   18A6 C9 2B         [ 2] 1459         cmp     #0x2B                                   ; first 17 ms of the period: leave it
   18A8 B0 15         [ 4] 1460         bcs     L18BF
   18AA C9 00         [ 2] 1461         cmp     #0x00                                   ; end of 60 ms period: restart
   18AC F0 0A         [ 4] 1462         beq     L18B8
   18AE 8A            [ 2] 1463         txa                                             ; rest of the period: bit 2 off
   18AF 29 FB         [ 2] 1464         and     #0xFB
   18B1 4C BD 18      [ 3] 1465         jmp     L18BD
                           1466 ;
   18B4                    1467 L18B4:
   18B4 A9 64         [ 2] 1468         lda     #0x64                                   ; bit 2 off: re-arm the 10 s limit
   18B6 85 4F         [ 3] 1469         sta     TIMER_100MS_A
   18B8                    1470 L18B8:
   18B8 A9 3C         [ 2] 1471         lda     #0x3C                                   ; 60 ms period
   18BA 85 4C         [ 3] 1472         sta     TIMER_1MS_B
   18BC 8A            [ 2] 1473         txa
   18BD                    1474 L18BD:
   18BD 85 94         [ 3] 1475         sta     board_6_periph$ddr_reg_a                ; output to board 6A
   18BF                    1476 L18BF:
   18BF A5 6A         [ 3] 1477         lda     PULSE_6A
   18C1 29 04         [ 2] 1478         and     #0x04
   18C3 F0 0A         [ 4] 1479         beq     BLINK5B
   18C5 A5 4F         [ 3] 1480         lda     TIMER_100MS_A
   18C7 D0 06         [ 4] 1481         bne     BLINK5B                                 ; on for 10 secs?
   18C9 A5 6A         [ 3] 1482         lda     PULSE_6A
   18CB 29 FB         [ 2] 1483         and     #0xFB
   18CD 85 6A         [ 3] 1484         sta     PULSE_6A                                ; yes, turn bit 2 off
                           1485 ;
                           1486 ;       Flash board 5B bits 1-5: 0.6s on / 0.6s off
                           1487 ;
   18CF                    1488 BLINK5B:
   18CF A5 69         [ 3] 1489         lda     BLINK_5B
   18D1 29 3E         [ 2] 1490         and     #0x3E                                   ; bits to flash
   18D3 85 68         [ 3] 1491         sta     SOL_MASK
   18D5 D0 04         [ 4] 1492         bne     L18DB
   18D7                    1493 L18D7:
   18D7 A9 0C         [ 2] 1494         lda     #0x0C                                   ; 1.2 sec period
   18D9 85 50         [ 3] 1495         sta     TIMER_100MS_B
   18DB                    1496 L18DB:
   18DB A5 50         [ 3] 1497         lda     TIMER_100MS_B
   18DD C9 07         [ 2] 1498         cmp     #0x07
   18DF B0 08         [ 4] 1499         bcs     L18E9                                   ; first 0.6 sec: on
   18E1 C9 00         [ 2] 1500         cmp     #0x00
   18E3 F0 F2         [ 4] 1501         beq     L18D7                                   ; end of period: restart
   18E5 A9 00         [ 2] 1502         lda     #0x00
   18E7 85 68         [ 3] 1503         sta     SOL_MASK                                ; last 0.6 sec: off
   18E9                    1504 L18E9:
   18E9 A5 92         [ 3] 1505         lda     board_5_periph$ddr_reg_b
   18EB 29 C1         [ 2] 1506         and     #0xC1                                   ; keep bits 0, 6 and 7
   18ED 05 68         [ 3] 1507         ora     SOL_MASK
   18EF 85 92         [ 3] 1508         sta     board_5_periph$ddr_reg_b                ; output to board 5B
   18F1 4C CD 17      [ 3] 1509         jmp     PLAYLOOP
                           1510 ;
                           1511 ;       Audio modes
                           1512 ;       X = audio CRA, Y = audio CRB, A = boards 1-6 port B, stacked = boards 1-6 CRB
                           1513 ;
   18F4                    1514 AUDIO_SHOW:
   18F4 A9 34         [ 2] 1515         lda     #0x34                                   ; boards 1-6 CB2 low
   18F6 48            [ 3] 1516         pha
   18F7 A9 40         [ 2] 1517         lda     #0x40                                   ; boards 1-6 PB6 on
   18F9 A0 34         [ 2] 1518         ldy     #0x34                                   ; CB2 low - Enable Tape Audio
   18FB A2 3C         [ 2] 1519         ldx     #0x3C                                   ; CA2 high - Disable BG Audio
   18FD D0 14         [ 4] 1520         bne     AUDIO_SET
   18FF                    1521 AUDIO_IDLE:
   18FF A9 34         [ 2] 1522         lda     #0x34                                   ; boards 1-6 CB2 low
   1901 48            [ 3] 1523         pha
   1902 A9 00         [ 2] 1524         lda     #0x00                                   ; boards 1-6 port B off
   1904 A0 3C         [ 2] 1525         ldy     #0x3C                                   ; CB2 high - Disable Tape Audio
   1906 A2 34         [ 2] 1526         ldx     #0x34                                   ; CA2 low - Enable BG Audio
   1908 D0 09         [ 4] 1527         bne     AUDIO_SET
   190A                    1528 AUDIO_OFF:
   190A A9 3C         [ 2] 1529         lda     #0x3C                                   ; boards 1-6 CB2 high
   190C 48            [ 3] 1530         pha
   190D A9 00         [ 2] 1531         lda     #0x00                                   ; boards 1-6 port B off
   190F A0 3C         [ 2] 1532         ldy     #0x3C                                   ; CB2 high - Disable Tape Audio
   1911 A2 3C         [ 2] 1533         ldx     #0x3C                                   ; CA2 high - Disable BG Audio
   1913                    1534 AUDIO_SET:
   1913 8E 81 03      [ 4] 1535         stx     audio_control_reg_a
   1916 8C 83 03      [ 4] 1536         sty     audio_control_reg_b
   1919 A2 00         [ 2] 1537         ldx     #0x00
   191B 20 25 19      [ 6] 1538         jsr     SETBRDB                                 ; boards 1-6 port B = A
   191E 68            [ 4] 1539         pla
   191F A2 01         [ 2] 1540         ldx     #0x01
   1921 20 25 19      [ 6] 1541         jsr     SETBRDB                                 ; boards 1-6 control B = stacked value
   1924 60            [ 6] 1542         rts
                           1543 ;
   1925                    1544 SETBRDB:
   1925 95 82         [ 4] 1545         sta     board_1_periph$ddr_reg_b,x
   1927 E8            [ 2] 1546         inx
   1928 E8            [ 2] 1547         inx
   1929 E8            [ 2] 1548         inx
   192A E8            [ 2] 1549         inx
   192B E0 17         [ 2] 1550         cpx     #0x17                                   ; boards 1-6
   192D 90 F6         [ 4] 1551         bcc     SETBRDB
   192F 60            [ 6] 1552         rts
                           1553 ;
                           1554 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x2C (board 3B)
                           1555 ;
   1930                    1556 CHNL_34:
   1930 20 02 18      [ 6] 1557         jsr     PROCCMD
   1933 90 01         [ 4] 1558         bcc     L1936
   1935 60            [ 6] 1559         rts
                           1560 ;
   1936                    1561 L1936:
   1936 A9 2C         [ 2] 1562         lda     #0x2C
   1938 4C 04 18      [ 3] 1563         jmp     PROCCMDA
                           1564 ;
                           1565 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x2E (board 4B)
                           1566 ;
   193B                    1567 CHNL_3C:
   193B 20 02 18      [ 6] 1568         jsr     PROCCMD
   193E 90 01         [ 4] 1569         bcc     L1941
   1940 60            [ 6] 1570         rts
                           1571 ;
   1941                    1572 L1941:
   1941 A9 2E         [ 2] 1573         lda     #0x2E
   1943 4C 04 18      [ 3] 1574         jmp     PROCCMDA
                           1575 ;
                           1576 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x40 (board 2B)
                           1577 ;
   1946                    1578 CHNL_36:
   1946 20 02 18      [ 6] 1579         jsr     PROCCMD
   1949 90 01         [ 4] 1580         bcc     L194C
   194B 60            [ 6] 1581         rts
                           1582 ;
   194C                    1583 L194C:
   194C A9 40         [ 2] 1584         lda     #0x40
   194E 4C 04 18      [ 3] 1585         jmp     PROCCMDA
                           1586 ;
                           1587 ;       Channel 0x3E/0x3F: board 1B, and letter 'A' also drives board 3B/4B bit 5
                           1588 ;
   1951                    1589 CHNL_3E:
   1951 20 02 18      [ 6] 1590         jsr     PROCCMD                                 ; Channel 0x3E/0x3F: board 1B
   1954 A5 65         [ 3] 1591         lda     TAPE_BYTE
   1956 C9 41         [ 2] 1592         cmp     #'A                                     ; letter 'A'?
   1958 F0 01         [ 4] 1593         beq     L195B
   195A 60            [ 6] 1594         rts
                           1595 ;
   195B                    1596 L195B:
   195B A5 64         [ 3] 1597         lda     CURR_CHANNEL
   195D C9 3F         [ 2] 1598         cmp     #0x3F                                   ; on?
   195F F0 0D         [ 4] 1599         beq     L196E
   1961 A5 8A         [ 3] 1600         lda     board_3_periph$ddr_reg_b                ; 'A' off: clear bit 5 of boards 3B and 4B
   1963 29 DF         [ 2] 1601         and     #0xDF
   1965 85 8A         [ 3] 1602         sta     board_3_periph$ddr_reg_b
   1967 A5 8E         [ 3] 1603         lda     board_4_periph$ddr_reg_b
   1969 29 DF         [ 2] 1604         and     #0xDF
   196B 85 8E         [ 3] 1605         sta     board_4_periph$ddr_reg_b
   196D 60            [ 6] 1606         rts
                           1607 ;
   196E                    1608 L196E:
   196E A5 8A         [ 3] 1609         lda     board_3_periph$ddr_reg_b                ; 'A' on: set bit 5 of boards 3B and 4B
   1970 09 20         [ 2] 1610         ora     #0x20
   1972 85 8A         [ 3] 1611         sta     board_3_periph$ddr_reg_b
   1974 A5 8E         [ 3] 1612         lda     board_4_periph$ddr_reg_b
   1976 09 20         [ 2] 1613         ora     #0x20
   1978 85 8E         [ 3] 1614         sta     board_4_periph$ddr_reg_b
   197A 60            [ 6] 1615         rts
                           1616 ;
                           1617 ;       Init the animation tables and timers
                           1618 ;
   197B                    1619 AUTOINIT:
   197B A9 FA         [ 2] 1620         lda     #0xFA                                   ; board 1 timer: 25.0 secs
   197D 85 3E         [ 3] 1621         sta     ATIMER_B1
   197F A9 E6         [ 2] 1622         lda     #0xE6                                   ; board 2 timer: 23.0 secs
   1981 85 3F         [ 3] 1623         sta     ATIMER_B2
   1983 A9 D2         [ 2] 1624         lda     #0xD2                                   ; board 5 timer: 21.0 secs
   1985 85 40         [ 3] 1625         sta     ATIMER_B5
   1987 A9 BE         [ 2] 1626         lda     #0xBE                                   ; board 4 timer: 19.0 secs
   1989 85 41         [ 3] 1627         sta     ATIMER_B4
   198B A9 AA         [ 2] 1628         lda     #0xAA                                   ; board 3 timer: 17.0 secs
   198D 85 42         [ 3] 1629         sta     ATIMER_B3
   198F A9 AE         [ 2] 1630         lda     #<ATABLE_B1
   1991 85 38         [ 3] 1631         sta     APTR_B1
   1993 A9 1A         [ 2] 1632         lda     #>ATABLE_B1
   1995 85 39         [ 3] 1633         sta     APTR_B1+1
   1997 A9 80         [ 2] 1634         lda     #<ATABLE_B2
   1999 85 34         [ 3] 1635         sta     APTR_B2
   199B A9 1B         [ 2] 1636         lda     #>ATABLE_B2
   199D 85 35         [ 3] 1637         sta     APTR_B2+1
   199F A9 38         [ 2] 1638         lda     #<ATABLE_B5
   19A1 85 36         [ 3] 1639         sta     APTR_B5
   19A3 A9 1C         [ 2] 1640         lda     #>ATABLE_B5
   19A5 85 37         [ 3] 1641         sta     APTR_B5+1
   19A7 A9 CA         [ 2] 1642         lda     #<ATABLE_B4
   19A9 85 3A         [ 3] 1643         sta     APTR_B4
   19AB A9 1C         [ 2] 1644         lda     #>ATABLE_B4
   19AD 85 3B         [ 3] 1645         sta     APTR_B4+1
   19AF A9 86         [ 2] 1646         lda     #<ATABLE_B3
   19B1 85 3C         [ 3] 1647         sta     APTR_B3
   19B3 A9 1D         [ 2] 1648         lda     #>ATABLE_B3
   19B5 85 3D         [ 3] 1649         sta     APTR_B3+1
   19B7 60            [ 6] 1650         rts
                           1651 ;
                           1652 ;       Run the animations
                           1653 ;       Tables are (time, value) pairs, time in 0.1s counting down, 0xFF = end
                           1654 ;
   19B8                    1655 AUPDATE:
   19B8 20 C8 19      [ 6] 1656         jsr     AUPD_B1                                 ; animate board 1
   19BB 20 F6 19      [ 6] 1657         jsr     AUPD_B2                                 ; animate board 2
   19BE 20 24 1A      [ 6] 1658         jsr     AUPD_B5                                 ; animate board 5
   19C1 20 52 1A      [ 6] 1659         jsr     AUPD_B4                                 ; animate board 4
   19C4 20 80 1A      [ 6] 1660         jsr     AUPD_B3                                 ; animate board 3
   19C7 60            [ 6] 1661         rts
                           1662 ;
   19C8                    1663 AUPD_B1:
   19C8 A0 00         [ 2] 1664         ldy     #0x00
   19CA B1 38         [ 6] 1665         lda     [APTR_B1],y                             ; time of the next step
   19CC C9 FF         [ 2] 1666         cmp     #0xFF                                   ; end of table?
   19CE F0 17         [ 4] 1667         beq     L19E7
   19D0 C5 3E         [ 3] 1668         cmp     ATIMER_B1                               ; time reached?
   19D2 D0 12         [ 4] 1669         bne     L19E6                                   ; not yet
   19D4 C8            [ 2] 1670         iny
   19D5 B1 38         [ 6] 1671         lda     [APTR_B1],y                             ; value
   19D7 85 80         [ 3] 1672         sta     board_1_periph$ddr_reg_a                ; output to board 1A
   19D9 18            [ 2] 1673         clc                                             ; advance to the next step
   19DA A5 38         [ 3] 1674         lda     APTR_B1
   19DC 69 02         [ 2] 1675         adc     #0x02
   19DE 85 38         [ 3] 1676         sta     APTR_B1
   19E0 A5 39         [ 3] 1677         lda     APTR_B1+1
   19E2 69 00         [ 2] 1678         adc     #0x00
   19E4 85 39         [ 3] 1679         sta     APTR_B1+1
   19E6                    1680 L19E6:
   19E6 60            [ 6] 1681         rts
                           1682 ;
   19E7                    1683 L19E7:
   19E7 A9 AE         [ 2] 1684         lda     #<ATABLE_B1                             ; end of table: start over
   19E9 85 38         [ 3] 1685         sta     APTR_B1
   19EB A9 1A         [ 2] 1686         lda     #>ATABLE_B1
   19ED 85 39         [ 3] 1687         sta     APTR_B1+1
   19EF A9 FA         [ 2] 1688         lda     #0xFA                                   ; 25.0 secs
   19F1 85 3E         [ 3] 1689         sta     ATIMER_B1
   19F3 4C E6 19      [ 3] 1690         jmp     L19E6
                           1691 ;
   19F6                    1692 AUPD_B2:
   19F6 A0 00         [ 2] 1693         ldy     #0x00
   19F8 B1 34         [ 6] 1694         lda     [APTR_B2],y                             ; time of the next step
   19FA C9 FF         [ 2] 1695         cmp     #0xFF                                   ; end of table?
   19FC F0 17         [ 4] 1696         beq     L1A15
   19FE C5 3F         [ 3] 1697         cmp     ATIMER_B2                               ; time reached?
   1A00 D0 12         [ 4] 1698         bne     L1A14                                   ; not yet
   1A02 C8            [ 2] 1699         iny
   1A03 B1 34         [ 6] 1700         lda     [APTR_B2],y                             ; value
   1A05 85 84         [ 3] 1701         sta     board_2_periph$ddr_reg_a                ; output to board 2A
   1A07 18            [ 2] 1702         clc                                             ; advance to the next step
   1A08 A5 34         [ 3] 1703         lda     APTR_B2
   1A0A 69 02         [ 2] 1704         adc     #0x02
   1A0C 85 34         [ 3] 1705         sta     APTR_B2
   1A0E A5 35         [ 3] 1706         lda     APTR_B2+1
   1A10 69 00         [ 2] 1707         adc     #0x00
   1A12 85 35         [ 3] 1708         sta     APTR_B2+1
   1A14                    1709 L1A14:
   1A14 60            [ 6] 1710         rts
                           1711 ;
   1A15                    1712 L1A15:
   1A15 A9 80         [ 2] 1713         lda     #<ATABLE_B2                             ; end of table: start over
   1A17 85 34         [ 3] 1714         sta     APTR_B2
   1A19 A9 1B         [ 2] 1715         lda     #>ATABLE_B2
   1A1B 85 35         [ 3] 1716         sta     APTR_B2+1
   1A1D A9 E6         [ 2] 1717         lda     #0xE6                                   ; 23.0 secs
   1A1F 85 3F         [ 3] 1718         sta     ATIMER_B2
   1A21 4C 14 1A      [ 3] 1719         jmp     L1A14
                           1720 ;
   1A24                    1721 AUPD_B5:
   1A24 A0 00         [ 2] 1722         ldy     #0x00
   1A26 B1 36         [ 6] 1723         lda     [APTR_B5],y                             ; time of the next step
   1A28 C9 FF         [ 2] 1724         cmp     #0xFF                                   ; end of table?
   1A2A F0 17         [ 4] 1725         beq     L1A43
   1A2C C5 40         [ 3] 1726         cmp     ATIMER_B5                               ; time reached?
   1A2E D0 12         [ 4] 1727         bne     L1A42                                   ; not yet
   1A30 C8            [ 2] 1728         iny
   1A31 B1 36         [ 6] 1729         lda     [APTR_B5],y                             ; value
   1A33 85 90         [ 3] 1730         sta     board_5_periph$ddr_reg_a                ; output to board 5A
   1A35 18            [ 2] 1731         clc                                             ; advance to the next step
   1A36 A5 36         [ 3] 1732         lda     APTR_B5
   1A38 69 02         [ 2] 1733         adc     #0x02
   1A3A 85 36         [ 3] 1734         sta     APTR_B5
   1A3C A5 37         [ 3] 1735         lda     APTR_B5+1
   1A3E 69 00         [ 2] 1736         adc     #0x00
   1A40 85 37         [ 3] 1737         sta     APTR_B5+1
   1A42                    1738 L1A42:
   1A42 60            [ 6] 1739         rts
                           1740 ;
   1A43                    1741 L1A43:
   1A43 A9 38         [ 2] 1742         lda     #<ATABLE_B5                             ; end of table: start over
   1A45 85 36         [ 3] 1743         sta     APTR_B5
   1A47 A9 1C         [ 2] 1744         lda     #>ATABLE_B5
   1A49 85 37         [ 3] 1745         sta     APTR_B5+1
   1A4B A9 D2         [ 2] 1746         lda     #0xD2                                   ; 21.0 secs
   1A4D 85 40         [ 3] 1747         sta     ATIMER_B5
   1A4F 4C 42 1A      [ 3] 1748         jmp     L1A42
                           1749 ;
   1A52                    1750 AUPD_B4:
   1A52 A0 00         [ 2] 1751         ldy     #0x00
   1A54 B1 3A         [ 6] 1752         lda     [APTR_B4],y                             ; time of the next step
   1A56 C9 FF         [ 2] 1753         cmp     #0xFF                                   ; end of table?
   1A58 F0 17         [ 4] 1754         beq     L1A71
   1A5A C5 41         [ 3] 1755         cmp     ATIMER_B4                               ; time reached?
   1A5C D0 12         [ 4] 1756         bne     L1A70                                   ; not yet
   1A5E C8            [ 2] 1757         iny
   1A5F B1 3A         [ 6] 1758         lda     [APTR_B4],y                             ; value
   1A61 85 8C         [ 3] 1759         sta     board_4_periph$ddr_reg_a                ; output to board 4A
   1A63 18            [ 2] 1760         clc                                             ; advance to the next step
   1A64 A5 3A         [ 3] 1761         lda     APTR_B4
   1A66 69 02         [ 2] 1762         adc     #0x02
   1A68 85 3A         [ 3] 1763         sta     APTR_B4
   1A6A A5 3B         [ 3] 1764         lda     APTR_B4+1
   1A6C 69 00         [ 2] 1765         adc     #0x00
   1A6E 85 3B         [ 3] 1766         sta     APTR_B4+1
   1A70                    1767 L1A70:
   1A70 60            [ 6] 1768         rts
                           1769 ;
   1A71                    1770 L1A71:
   1A71 A9 CA         [ 2] 1771         lda     #<ATABLE_B4                             ; end of table: start over
   1A73 85 3A         [ 3] 1772         sta     APTR_B4
   1A75 A9 1C         [ 2] 1773         lda     #>ATABLE_B4
   1A77 85 3B         [ 3] 1774         sta     APTR_B4+1
   1A79 A9 BE         [ 2] 1775         lda     #0xBE                                   ; 19.0 secs
   1A7B 85 41         [ 3] 1776         sta     ATIMER_B4
   1A7D 4C 70 1A      [ 3] 1777         jmp     L1A70
                           1778 ;
   1A80                    1779 AUPD_B3:
   1A80 A0 00         [ 2] 1780         ldy     #0x00
   1A82 B1 3C         [ 6] 1781         lda     [APTR_B3],y                             ; time of the next step
   1A84 C9 FF         [ 2] 1782         cmp     #0xFF                                   ; end of table?
   1A86 F0 17         [ 4] 1783         beq     L1A9F
   1A88 C5 42         [ 3] 1784         cmp     ATIMER_B3                               ; time reached?
   1A8A D0 12         [ 4] 1785         bne     L1A9E                                   ; not yet
   1A8C C8            [ 2] 1786         iny
   1A8D B1 3C         [ 6] 1787         lda     [APTR_B3],y                             ; value
   1A8F 85 88         [ 3] 1788         sta     board_3_periph$ddr_reg_a                ; output to board 3A
   1A91 18            [ 2] 1789         clc                                             ; advance to the next step
   1A92 A5 3C         [ 3] 1790         lda     APTR_B3
   1A94 69 02         [ 2] 1791         adc     #0x02
   1A96 85 3C         [ 3] 1792         sta     APTR_B3
   1A98 A5 3D         [ 3] 1793         lda     APTR_B3+1
   1A9A 69 00         [ 2] 1794         adc     #0x00
   1A9C 85 3D         [ 3] 1795         sta     APTR_B3+1
   1A9E                    1796 L1A9E:
   1A9E 60            [ 6] 1797         rts
                           1798 ;
   1A9F                    1799 L1A9F:
   1A9F A9 86         [ 2] 1800         lda     #<ATABLE_B3                             ; end of table: start over
   1AA1 85 3C         [ 3] 1801         sta     APTR_B3
   1AA3 A9 1D         [ 2] 1802         lda     #>ATABLE_B3
   1AA5 85 3D         [ 3] 1803         sta     APTR_B3+1
   1AA7 A9 AA         [ 2] 1804         lda     #0xAA                                   ; 17.0 secs
   1AA9 85 42         [ 3] 1805         sta     ATIMER_B3
   1AAB 4C 9E 1A      [ 3] 1806         jmp     L1A9E
                           1807 ;
                           1808 ;       Animation tables: (time, value) pairs, 0xFF = end
                           1809 ;
   1AAE                    1810 ATABLE_B1:
   1AAE FA 20              1811         .db     0xFA, 0x20
   1AB0 FA 20              1812         .db     0xFA, 0x20
   1AB2 F6 22              1813         .db     0xF6, 0x22
   1AB4 F5 20              1814         .db     0xF5, 0x20
   1AB6 F5 20              1815         .db     0xF5, 0x20
   1AB8 F3 22              1816         .db     0xF3, 0x22
   1ABA F2 20              1817         .db     0xF2, 0x20
   1ABC E5 22              1818         .db     0xE5, 0x22
   1ABE E5 22              1819         .db     0xE5, 0x22
   1AC0 E2 20              1820         .db     0xE2, 0x20
   1AC2 D2 20              1821         .db     0xD2, 0x20
   1AC4 BE 00              1822         .db     0xBE, 0x00
   1AC6 BC 22              1823         .db     0xBC, 0x22
   1AC8 BB 30              1824         .db     0xBB, 0x30
   1ACA B9 32              1825         .db     0xB9, 0x32
   1ACC B9 32              1826         .db     0xB9, 0x32
   1ACE B7 30              1827         .db     0xB7, 0x30
   1AD0 B6 32              1828         .db     0xB6, 0x32
   1AD2 B5 30              1829         .db     0xB5, 0x30
   1AD4 B4 32              1830         .db     0xB4, 0x32
   1AD6 B4 32              1831         .db     0xB4, 0x32
   1AD8 B3 20              1832         .db     0xB3, 0x20
   1ADA B3 20              1833         .db     0xB3, 0x20
   1ADC B1 A0              1834         .db     0xB1, 0xA0
   1ADE B1 A0              1835         .db     0xB1, 0xA0
   1AE0 B0 A2              1836         .db     0xB0, 0xA2
   1AE2 AF A0              1837         .db     0xAF, 0xA0
   1AE4 AF A6              1838         .db     0xAF, 0xA6
   1AE6 AE A0              1839         .db     0xAE, 0xA0
   1AE8 AE A6              1840         .db     0xAE, 0xA6
   1AEA AD A4              1841         .db     0xAD, 0xA4
   1AEC AC A0              1842         .db     0xAC, 0xA0
   1AEE AC A0              1843         .db     0xAC, 0xA0
   1AF0 AB A0              1844         .db     0xAB, 0xA0
   1AF2 AA A0              1845         .db     0xAA, 0xA0
   1AF4 AA A0              1846         .db     0xAA, 0xA0
   1AF6 A2 80              1847         .db     0xA2, 0x80
   1AF8 A0 A0              1848         .db     0xA0, 0xA0
   1AFA A0 A0              1849         .db     0xA0, 0xA0
   1AFC 8D 80              1850         .db     0x8D, 0x80
   1AFE 8A A0              1851         .db     0x8A, 0xA0
   1B00 7E 80              1852         .db     0x7E, 0x80
   1B02 7B A0              1853         .db     0x7B, 0xA0
   1B04 79 A4              1854         .db     0x79, 0xA4
   1B06 78 A0              1855         .db     0x78, 0xA0
   1B08 77 A4              1856         .db     0x77, 0xA4
   1B0A 76 A0              1857         .db     0x76, 0xA0
   1B0C 75 A4              1858         .db     0x75, 0xA4
   1B0E 74 A0              1859         .db     0x74, 0xA0
   1B10 73 A4              1860         .db     0x73, 0xA4
   1B12 72 A0              1861         .db     0x72, 0xA0
   1B14 71 A4              1862         .db     0x71, 0xA4
   1B16 70 A0              1863         .db     0x70, 0xA0
   1B18 6F A4              1864         .db     0x6F, 0xA4
   1B1A 6E A0              1865         .db     0x6E, 0xA0
   1B1C 6D A4              1866         .db     0x6D, 0xA4
   1B1E 6C A0              1867         .db     0x6C, 0xA0
   1B20 69 80              1868         .db     0x69, 0x80
   1B22 69 80              1869         .db     0x69, 0x80
   1B24 67 A0              1870         .db     0x67, 0xA0
   1B26 5E 20              1871         .db     0x5E, 0x20
   1B28 58 24              1872         .db     0x58, 0x24
   1B2A 57 20              1873         .db     0x57, 0x20
   1B2C 57 20              1874         .db     0x57, 0x20
   1B2E 56 24              1875         .db     0x56, 0x24
   1B30 55 20              1876         .db     0x55, 0x20
   1B32 54 24              1877         .db     0x54, 0x24
   1B34 54 24              1878         .db     0x54, 0x24
   1B36 53 20              1879         .db     0x53, 0x20
   1B38 52 24              1880         .db     0x52, 0x24
   1B3A 52 24              1881         .db     0x52, 0x24
   1B3C 50 20              1882         .db     0x50, 0x20
   1B3E 4F 24              1883         .db     0x4F, 0x24
   1B40 4E 20              1884         .db     0x4E, 0x20
   1B42 4D 24              1885         .db     0x4D, 0x24
   1B44 4C 20              1886         .db     0x4C, 0x20
   1B46 4C 20              1887         .db     0x4C, 0x20
   1B48 4B 24              1888         .db     0x4B, 0x24
   1B4A 4A 20              1889         .db     0x4A, 0x20
   1B4C 49 20              1890         .db     0x49, 0x20
   1B4E 49 00              1891         .db     0x49, 0x00
   1B50 48 20              1892         .db     0x48, 0x20
   1B52 47 20              1893         .db     0x47, 0x20
   1B54 47 20              1894         .db     0x47, 0x20
   1B56 46 20              1895         .db     0x46, 0x20
   1B58 45 24              1896         .db     0x45, 0x24
   1B5A 45 24              1897         .db     0x45, 0x24
   1B5C 44 20              1898         .db     0x44, 0x20
   1B5E 42 20              1899         .db     0x42, 0x20
   1B60 42 20              1900         .db     0x42, 0x20
   1B62 37 04              1901         .db     0x37, 0x04
   1B64 35 20              1902         .db     0x35, 0x20
   1B66 2E 04              1903         .db     0x2E, 0x04
   1B68 2E 04              1904         .db     0x2E, 0x04
   1B6A 2D 20              1905         .db     0x2D, 0x20
   1B6C 23 24              1906         .db     0x23, 0x24
   1B6E 21 20              1907         .db     0x21, 0x20
   1B70 17 24              1908         .db     0x17, 0x24
   1B72 13 00              1909         .db     0x13, 0x00
   1B74 11 24              1910         .db     0x11, 0x24
   1B76 10 30              1911         .db     0x10, 0x30
   1B78 07 34              1912         .db     0x07, 0x34
   1B7A 06 30              1913         .db     0x06, 0x30
   1B7C 05 30              1914         .db     0x05, 0x30
   1B7E FF FF              1915         .db     0xFF, 0xFF
                           1916 ;
   1B80                    1917 ATABLE_B2:
   1B80 D7 22              1918         .db     0xD7, 0x22
   1B82 D5 20              1919         .db     0xD5, 0x20
   1B84 C9 22              1920         .db     0xC9, 0x22
   1B86 C7 20              1921         .db     0xC7, 0x20
   1B88 C4 24              1922         .db     0xC4, 0x24
   1B8A C3 20              1923         .db     0xC3, 0x20
   1B8C C2 24              1924         .db     0xC2, 0x24
   1B8E C1 20              1925         .db     0xC1, 0x20
   1B90 BF 24              1926         .db     0xBF, 0x24
   1B92 BF 24              1927         .db     0xBF, 0x24
   1B94 BE 20              1928         .db     0xBE, 0x20
   1B96 BD 24              1929         .db     0xBD, 0x24
   1B98 BC 20              1930         .db     0xBC, 0x20
   1B9A BB 24              1931         .db     0xBB, 0x24
   1B9C BA 20              1932         .db     0xBA, 0x20
   1B9E B9 20              1933         .db     0xB9, 0x20
   1BA0 B8 24              1934         .db     0xB8, 0x24
   1BA2 B7 20              1935         .db     0xB7, 0x20
   1BA4 B4 00              1936         .db     0xB4, 0x00
   1BA6 B4 00              1937         .db     0xB4, 0x00
   1BA8 B2 20              1938         .db     0xB2, 0x20
   1BAA A9 20              1939         .db     0xA9, 0x20
   1BAC A3 20              1940         .db     0xA3, 0x20
   1BAE A2 20              1941         .db     0xA2, 0x20
   1BB0 A1 20              1942         .db     0xA1, 0x20
   1BB2 A0 20              1943         .db     0xA0, 0x20
   1BB4 A0 20              1944         .db     0xA0, 0x20
   1BB6 9F 20              1945         .db     0x9F, 0x20
   1BB8 9F 20              1946         .db     0x9F, 0x20
   1BBA 9E 20              1947         .db     0x9E, 0x20
   1BBC 9D 24              1948         .db     0x9D, 0x24
   1BBE 9D 24              1949         .db     0x9D, 0x24
   1BC0 9B 20              1950         .db     0x9B, 0x20
   1BC2 9A 24              1951         .db     0x9A, 0x24
   1BC4 99 20              1952         .db     0x99, 0x20
   1BC6 98 20              1953         .db     0x98, 0x20
   1BC8 97 24              1954         .db     0x97, 0x24
   1BCA 97 24              1955         .db     0x97, 0x24
   1BCC 95 20              1956         .db     0x95, 0x20
   1BCE 95 20              1957         .db     0x95, 0x20
   1BD0 94 00              1958         .db     0x94, 0x00
   1BD2 94 00              1959         .db     0x94, 0x00
   1BD4 93 20              1960         .db     0x93, 0x20
   1BD6 92 00              1961         .db     0x92, 0x00
   1BD8 92 00              1962         .db     0x92, 0x00
   1BDA 91 20              1963         .db     0x91, 0x20
   1BDC 90 20              1964         .db     0x90, 0x20
   1BDE 90 20              1965         .db     0x90, 0x20
   1BE0 8F 20              1966         .db     0x8F, 0x20
   1BE2 8D 20              1967         .db     0x8D, 0x20
   1BE4 8D 20              1968         .db     0x8D, 0x20
   1BE6 81 00              1969         .db     0x81, 0x00
   1BE8 7F 20              1970         .db     0x7F, 0x20
   1BEA 79 00              1971         .db     0x79, 0x00
   1BEC 79 00              1972         .db     0x79, 0x00
   1BEE 78 20              1973         .db     0x78, 0x20
   1BF0 76 20              1974         .db     0x76, 0x20
   1BF2 6B 00              1975         .db     0x6B, 0x00
   1BF4 69 20              1976         .db     0x69, 0x20
   1BF6 5E 00              1977         .db     0x5E, 0x00
   1BF8 5C 20              1978         .db     0x5C, 0x20
   1BFA 5B 30              1979         .db     0x5B, 0x30
   1BFC 52 10              1980         .db     0x52, 0x10
   1BFE 51 30              1981         .db     0x51, 0x30
   1C00 50 30              1982         .db     0x50, 0x30
   1C02 50 30              1983         .db     0x50, 0x30
   1C04 4F 20              1984         .db     0x4F, 0x20
   1C06 4E 20              1985         .db     0x4E, 0x20
   1C08 4E 20              1986         .db     0x4E, 0x20
   1C0A 4D 20              1987         .db     0x4D, 0x20
   1C0C 46 A0              1988         .db     0x46, 0xA0
   1C0E 45 A0              1989         .db     0x45, 0xA0
   1C10 3D A0              1990         .db     0x3D, 0xA0
   1C12 3D A0              1991         .db     0x3D, 0xA0
   1C14 39 20              1992         .db     0x39, 0x20
   1C16 2A 00              1993         .db     0x2A, 0x00
   1C18 28 20              1994         .db     0x28, 0x20
   1C1A 1E 00              1995         .db     0x1E, 0x00
   1C1C 1C 22              1996         .db     0x1C, 0x22
   1C1E 1C 22              1997         .db     0x1C, 0x22
   1C20 1B 20              1998         .db     0x1B, 0x20
   1C22 1A 22              1999         .db     0x1A, 0x22
   1C24 19 20              2000         .db     0x19, 0x20
   1C26 18 22              2001         .db     0x18, 0x22
   1C28 18 22              2002         .db     0x18, 0x22
   1C2A 16 20              2003         .db     0x16, 0x20
   1C2C 15 22              2004         .db     0x15, 0x22
   1C2E 15 22              2005         .db     0x15, 0x22
   1C30 14 A0              2006         .db     0x14, 0xA0
   1C32 13 A2              2007         .db     0x13, 0xA2
   1C34 11 A0              2008         .db     0x11, 0xA0
   1C36 FF FF              2009         .db     0xFF, 0xFF
                           2010 ;
   1C38                    2011 ATABLE_B5:
   1C38 CD 20              2012         .db     0xCD, 0x20
   1C3A CC 20              2013         .db     0xCC, 0x20
   1C3C CB 20              2014         .db     0xCB, 0x20
   1C3E CB 20              2015         .db     0xCB, 0x20
   1C40 CA 00              2016         .db     0xCA, 0x00
   1C42 C9 20              2017         .db     0xC9, 0x20
   1C44 C9 20              2018         .db     0xC9, 0x20
   1C46 C8 20              2019         .db     0xC8, 0x20
   1C48 C1 A0              2020         .db     0xC1, 0xA0
   1C4A C0 A0              2021         .db     0xC0, 0xA0
   1C4C B8 A0              2022         .db     0xB8, 0xA0
   1C4E B8 20              2023         .db     0xB8, 0x20
   1C50 B4 20              2024         .db     0xB4, 0x20
   1C52 A6 00              2025         .db     0xA6, 0x00
   1C54 A4 20              2026         .db     0xA4, 0x20
   1C56 99 00              2027         .db     0x99, 0x00
   1C58 97 22              2028         .db     0x97, 0x22
   1C5A 97 22              2029         .db     0x97, 0x22
   1C5C 96 20              2030         .db     0x96, 0x20
   1C5E 95 22              2031         .db     0x95, 0x22
   1C60 94 20              2032         .db     0x94, 0x20
   1C62 93 22              2033         .db     0x93, 0x22
   1C64 93 22              2034         .db     0x93, 0x22
   1C66 91 20              2035         .db     0x91, 0x20
   1C68 90 20              2036         .db     0x90, 0x20
   1C6A 90 20              2037         .db     0x90, 0x20
   1C6C 8D A0              2038         .db     0x8D, 0xA0
   1C6E 8C A0              2039         .db     0x8C, 0xA0
   1C70 7D A2              2040         .db     0x7D, 0xA2
   1C72 7D A2              2041         .db     0x7D, 0xA2
   1C74 7B A0              2042         .db     0x7B, 0xA0
   1C76 7B A0              2043         .db     0x7B, 0xA0
   1C78 79 A2              2044         .db     0x79, 0xA2
   1C7A 79 A2              2045         .db     0x79, 0xA2
   1C7C 77 A0              2046         .db     0x77, 0xA0
   1C7E 77 A0              2047         .db     0x77, 0xA0
   1C80 76 80              2048         .db     0x76, 0x80
   1C82 75 A0              2049         .db     0x75, 0xA0
   1C84 6E 20              2050         .db     0x6E, 0x20
   1C86 67 24              2051         .db     0x67, 0x24
   1C88 66 20              2052         .db     0x66, 0x20
   1C8A 65 24              2053         .db     0x65, 0x24
   1C8C 64 20              2054         .db     0x64, 0x20
   1C8E 63 24              2055         .db     0x63, 0x24
   1C90 63 24              2056         .db     0x63, 0x24
   1C92 61 20              2057         .db     0x61, 0x20
   1C94 60 24              2058         .db     0x60, 0x24
   1C96 5F 20              2059         .db     0x5F, 0x20
   1C98 5E 20              2060         .db     0x5E, 0x20
   1C9A 5D 24              2061         .db     0x5D, 0x24
   1C9C 5C 20              2062         .db     0x5C, 0x20
   1C9E 5B 24              2063         .db     0x5B, 0x24
   1CA0 5A 20              2064         .db     0x5A, 0x20
   1CA2 59 24              2065         .db     0x59, 0x24
   1CA4 58 20              2066         .db     0x58, 0x20
   1CA6 56 20              2067         .db     0x56, 0x20
   1CA8 55 04              2068         .db     0x55, 0x04
   1CAA 54 00              2069         .db     0x54, 0x00
   1CAC 53 24              2070         .db     0x53, 0x24
   1CAE 52 20              2071         .db     0x52, 0x20
   1CB0 52 20              2072         .db     0x52, 0x20
   1CB2 4F 24              2073         .db     0x4F, 0x24
   1CB4 4F 24              2074         .db     0x4F, 0x24
   1CB6 4E 30              2075         .db     0x4E, 0x30
   1CB8 4D 30              2076         .db     0x4D, 0x30
   1CBA 47 10              2077         .db     0x47, 0x10
   1CBC 45 30              2078         .db     0x45, 0x30
   1CBE 35 30              2079         .db     0x35, 0x30
   1CC0 33 10              2080         .db     0x33, 0x10
   1CC2 31 30              2081         .db     0x31, 0x30
   1CC4 31 30              2082         .db     0x31, 0x30
   1CC6 1D 20              2083         .db     0x1D, 0x20
   1CC8 FF FF              2084         .db     0xFF, 0xFF
                           2085 ;
   1CCA                    2086 ATABLE_B4:
   1CCA BE 00              2087         .db     0xBE, 0x00
   1CCC BC 22              2088         .db     0xBC, 0x22
   1CCE BB 30              2089         .db     0xBB, 0x30
   1CD0 B9 32              2090         .db     0xB9, 0x32
   1CD2 B9 32              2091         .db     0xB9, 0x32
   1CD4 B7 30              2092         .db     0xB7, 0x30
   1CD6 B6 32              2093         .db     0xB6, 0x32
   1CD8 B5 30              2094         .db     0xB5, 0x30
   1CDA B4 32              2095         .db     0xB4, 0x32
   1CDC B4 32              2096         .db     0xB4, 0x32
   1CDE B3 20              2097         .db     0xB3, 0x20
   1CE0 B3 20              2098         .db     0xB3, 0x20
   1CE2 B1 A0              2099         .db     0xB1, 0xA0
   1CE4 B1 A0              2100         .db     0xB1, 0xA0
   1CE6 B0 A2              2101         .db     0xB0, 0xA2
   1CE8 AF A0              2102         .db     0xAF, 0xA0
   1CEA AF A6              2103         .db     0xAF, 0xA6
   1CEC AE A0              2104         .db     0xAE, 0xA0
   1CEE AE A6              2105         .db     0xAE, 0xA6
   1CF0 AD A4              2106         .db     0xAD, 0xA4
   1CF2 AC A0              2107         .db     0xAC, 0xA0
   1CF4 AC A0              2108         .db     0xAC, 0xA0
   1CF6 AB A0              2109         .db     0xAB, 0xA0
   1CF8 AA A0              2110         .db     0xAA, 0xA0
   1CFA AA A0              2111         .db     0xAA, 0xA0
   1CFC A2 80              2112         .db     0xA2, 0x80
   1CFE A0 A0              2113         .db     0xA0, 0xA0
   1D00 A0 A0              2114         .db     0xA0, 0xA0
   1D02 8D 80              2115         .db     0x8D, 0x80
   1D04 8A A0              2116         .db     0x8A, 0xA0
   1D06 7E 80              2117         .db     0x7E, 0x80
   1D08 7B A0              2118         .db     0x7B, 0xA0
   1D0A 79 A4              2119         .db     0x79, 0xA4
   1D0C 78 A0              2120         .db     0x78, 0xA0
   1D0E 77 A4              2121         .db     0x77, 0xA4
   1D10 76 A0              2122         .db     0x76, 0xA0
   1D12 75 A4              2123         .db     0x75, 0xA4
   1D14 74 A0              2124         .db     0x74, 0xA0
   1D16 73 A4              2125         .db     0x73, 0xA4
   1D18 72 A0              2126         .db     0x72, 0xA0
   1D1A 71 A4              2127         .db     0x71, 0xA4
   1D1C 70 A0              2128         .db     0x70, 0xA0
   1D1E 6F A4              2129         .db     0x6F, 0xA4
   1D20 6E A0              2130         .db     0x6E, 0xA0
   1D22 6D A4              2131         .db     0x6D, 0xA4
   1D24 6C A0              2132         .db     0x6C, 0xA0
   1D26 69 80              2133         .db     0x69, 0x80
   1D28 69 80              2134         .db     0x69, 0x80
   1D2A 67 A0              2135         .db     0x67, 0xA0
   1D2C 5E 20              2136         .db     0x5E, 0x20
   1D2E 58 24              2137         .db     0x58, 0x24
   1D30 57 20              2138         .db     0x57, 0x20
   1D32 57 20              2139         .db     0x57, 0x20
   1D34 56 24              2140         .db     0x56, 0x24
   1D36 55 20              2141         .db     0x55, 0x20
   1D38 54 24              2142         .db     0x54, 0x24
   1D3A 54 24              2143         .db     0x54, 0x24
   1D3C 53 20              2144         .db     0x53, 0x20
   1D3E 52 24              2145         .db     0x52, 0x24
   1D40 52 24              2146         .db     0x52, 0x24
   1D42 50 20              2147         .db     0x50, 0x20
   1D44 4F 24              2148         .db     0x4F, 0x24
   1D46 4E 20              2149         .db     0x4E, 0x20
   1D48 4D 24              2150         .db     0x4D, 0x24
   1D4A 4C 20              2151         .db     0x4C, 0x20
   1D4C 4C 20              2152         .db     0x4C, 0x20
   1D4E 4B 24              2153         .db     0x4B, 0x24
   1D50 4A 20              2154         .db     0x4A, 0x20
   1D52 49 20              2155         .db     0x49, 0x20
   1D54 49 00              2156         .db     0x49, 0x00
   1D56 48 20              2157         .db     0x48, 0x20
   1D58 47 20              2158         .db     0x47, 0x20
   1D5A 47 20              2159         .db     0x47, 0x20
   1D5C 46 20              2160         .db     0x46, 0x20
   1D5E 45 24              2161         .db     0x45, 0x24
   1D60 45 24              2162         .db     0x45, 0x24
   1D62 44 20              2163         .db     0x44, 0x20
   1D64 42 20              2164         .db     0x42, 0x20
   1D66 42 20              2165         .db     0x42, 0x20
   1D68 37 04              2166         .db     0x37, 0x04
   1D6A 35 20              2167         .db     0x35, 0x20
   1D6C 2E 04              2168         .db     0x2E, 0x04
   1D6E 2E 04              2169         .db     0x2E, 0x04
   1D70 2D 20              2170         .db     0x2D, 0x20
   1D72 23 24              2171         .db     0x23, 0x24
   1D74 21 20              2172         .db     0x21, 0x20
   1D76 17 24              2173         .db     0x17, 0x24
   1D78 13 00              2174         .db     0x13, 0x00
   1D7A 11 24              2175         .db     0x11, 0x24
   1D7C 10 30              2176         .db     0x10, 0x30
   1D7E 07 34              2177         .db     0x07, 0x34
   1D80 06 30              2178         .db     0x06, 0x30
   1D82 05 30              2179         .db     0x05, 0x30
   1D84 FF FF              2180         .db     0xFF, 0xFF
                           2181 ;
   1D86                    2182 ATABLE_B3:
   1D86 A9 20              2183         .db     0xA9, 0x20
   1D88 A3 20              2184         .db     0xA3, 0x20
   1D8A A2 20              2185         .db     0xA2, 0x20
   1D8C A1 20              2186         .db     0xA1, 0x20
   1D8E A0 20              2187         .db     0xA0, 0x20
   1D90 A0 20              2188         .db     0xA0, 0x20
   1D92 9F 20              2189         .db     0x9F, 0x20
   1D94 9F 20              2190         .db     0x9F, 0x20
   1D96 9E 20              2191         .db     0x9E, 0x20
   1D98 9D 24              2192         .db     0x9D, 0x24
   1D9A 9D 24              2193         .db     0x9D, 0x24
   1D9C 9B 20              2194         .db     0x9B, 0x20
   1D9E 9A 24              2195         .db     0x9A, 0x24
   1DA0 99 20              2196         .db     0x99, 0x20
   1DA2 98 20              2197         .db     0x98, 0x20
   1DA4 97 24              2198         .db     0x97, 0x24
   1DA6 97 24              2199         .db     0x97, 0x24
   1DA8 95 20              2200         .db     0x95, 0x20
   1DAA 95 20              2201         .db     0x95, 0x20
   1DAC 94 00              2202         .db     0x94, 0x00
   1DAE 94 00              2203         .db     0x94, 0x00
   1DB0 93 20              2204         .db     0x93, 0x20
   1DB2 92 00              2205         .db     0x92, 0x00
   1DB4 92 00              2206         .db     0x92, 0x00
   1DB6 91 20              2207         .db     0x91, 0x20
   1DB8 90 20              2208         .db     0x90, 0x20
   1DBA 90 20              2209         .db     0x90, 0x20
   1DBC 8F 20              2210         .db     0x8F, 0x20
   1DBE 8D 20              2211         .db     0x8D, 0x20
   1DC0 8D 20              2212         .db     0x8D, 0x20
   1DC2 81 00              2213         .db     0x81, 0x00
   1DC4 7F 20              2214         .db     0x7F, 0x20
   1DC6 79 00              2215         .db     0x79, 0x00
   1DC8 79 00              2216         .db     0x79, 0x00
   1DCA 78 20              2217         .db     0x78, 0x20
   1DCC 76 20              2218         .db     0x76, 0x20
   1DCE 6B 00              2219         .db     0x6B, 0x00
   1DD0 69 20              2220         .db     0x69, 0x20
   1DD2 5E 00              2221         .db     0x5E, 0x00
   1DD4 5C 20              2222         .db     0x5C, 0x20
   1DD6 5B 30              2223         .db     0x5B, 0x30
   1DD8 52 10              2224         .db     0x52, 0x10
   1DDA 51 30              2225         .db     0x51, 0x30
   1DDC 50 30              2226         .db     0x50, 0x30
   1DDE 50 30              2227         .db     0x50, 0x30
   1DE0 4F 20              2228         .db     0x4F, 0x20
   1DE2 4E 20              2229         .db     0x4E, 0x20
   1DE4 4E 20              2230         .db     0x4E, 0x20
   1DE6 4D 20              2231         .db     0x4D, 0x20
   1DE8 46 A0              2232         .db     0x46, 0xA0
   1DEA 45 A0              2233         .db     0x45, 0xA0
   1DEC 3D A0              2234         .db     0x3D, 0xA0
   1DEE 3D A0              2235         .db     0x3D, 0xA0
   1DF0 39 20              2236         .db     0x39, 0x20
   1DF2 2A 00              2237         .db     0x2A, 0x00
   1DF4 28 20              2238         .db     0x28, 0x20
   1DF6 1E 00              2239         .db     0x1E, 0x00
   1DF8 1C 22              2240         .db     0x1C, 0x22
   1DFA 1C 22              2241         .db     0x1C, 0x22
   1DFC 1B 20              2242         .db     0x1B, 0x20
   1DFE 1A 22              2243         .db     0x1A, 0x22
   1E00 19 20              2244         .db     0x19, 0x20
   1E02 18 22              2245         .db     0x18, 0x22
   1E04 18 22              2246         .db     0x18, 0x22
   1E06 16 20              2247         .db     0x16, 0x20
   1E08 15 22              2248         .db     0x15, 0x22
   1E0A 15 22              2249         .db     0x15, 0x22
   1E0C 14 A0              2250         .db     0x14, 0xA0
   1E0E 13 A2              2251         .db     0x13, 0xA2
   1E10 11 A0              2252         .db     0x11, 0xA0
   1E12 FF FF              2253         .db     0xFF, 0xFF
                           2254 ;
                           2255 ;       Jump Table - process command letters, by channel
                           2256 ;
   1E14                    2257 CHNLTBL:
   1E14 46 18              2258         .dw     CHNL_22                                 ; 0x22-23 extended codes: boards 7/8 lights, board 5B bit 0
   1E16 32 1E              2259         .dw     IGNORE                                  ; 0x24-25 ignored
   1E18 02 18              2260         .dw     PROCCMD                                 ; 0x26-27 board 6A (bit 2 pulsed)
   1E1A 32 1E              2261         .dw     IGNORE                                  ; 0x28-29 (row used as board 6B fallback)
   1E1C 63 18              2262         .dw     CHNL_2A                                 ; 0x2A-2B board 6B, else row 0x30 (board 5B flash)
   1E1E 32 1E              2263         .dw     IGNORE                                  ; 0x2C-2D (row used as board 3B fallback)
   1E20 32 1E              2264         .dw     IGNORE                                  ; 0x2E-2F (row used as board 4B fallback)
   1E22 32 1E              2265         .dw     IGNORE                                  ; 0x30-31 (row used as board 5B flash fallback)
   1E24 02 18              2266         .dw     PROCCMD                                 ; 0x32-33 board 1A
   1E26 30 19              2267         .dw     CHNL_34                                 ; 0x34-35 board 3A, else row 0x2C (board 3B)
   1E28 46 19              2268         .dw     CHNL_36                                 ; 0x36-37 board 2A, else row 0x40 (board 2B)
   1E2A 6E 18              2269         .dw     CHNL_38                                 ; 0x38-39 ignored
   1E2C 3B 18              2270         .dw     CHNL_3A                                 ; 0x3A-3B board 5A, else row 0x28 (board 6B)
   1E2E 3B 19              2271         .dw     CHNL_3C                                 ; 0x3C-3D board 4A, else row 0x2E (board 4B)
   1E30 51 19              2272         .dw     CHNL_3E                                 ; 0x3E-3F board 1B; letter 'A' also drives board 3B/4B bit 5
   1E32                    2273 IGNORE:
   1E32 60            [ 6] 2274         rts
                           2275 ;
                           2276 ;       Memory address codes
                           2277 ;
   1E33                    2278 PORTTBL:
   1E33 6A                 2279         .db     0x6A                                    ; 0x26 - board 6A via PULSE_6A
   1E34 96                 2280         .db     0x96                                    ; 0x28 - board 6B
   1E35 96                 2281         .db     0x96                                    ; 0x2A - board 6B
   1E36 8A                 2282         .db     0x8A                                    ; 0x2C - board 3B
   1E37 8E                 2283         .db     0x8E                                    ; 0x2E - board 4B
   1E38 69                 2284         .db     0x69                                    ; 0x30 - board 5B via BLINK_5B
   1E39 80                 2285         .db     0x80                                    ; 0x32 - board 1A
   1E3A 88                 2286         .db     0x88                                    ; 0x34 - board 3A
   1E3B 84                 2287         .db     0x84                                    ; 0x36 - board 2A
   1E3C 00                 2288         .db     0x00                                    ; 0x38
   1E3D 90                 2289         .db     0x90                                    ; 0x3A - board 5A
   1E3E 8C                 2290         .db     0x8C                                    ; 0x3C - board 4A
   1E3F 82                 2291         .db     0x82                                    ; 0x3E - board 1B
   1E40 86                 2292         .db     0x86                                    ; 0x40 - board 2B
   1E41 00                 2293         .db     0x00                                    ; 0x42
   1E42 00                 2294         .db     0x00                                    ; 0x44
                           2295 ;
                           2296 ;       Extended codes for 0x22-0x23
                           2297 ;
   1E43                    2298 EXTTBL:
   1E43 9C 01              2299         .db     0x9C, 0x01                              ; 0x40, board 8A
   1E45 98 02              2300         .db     0x98, 0x02                              ; 0x41, board 7A
   1E47 9C 08              2301         .db     0x9C, 0x08                              ; 0x42, board 8A
   1E49 9C 04              2302         .db     0x9C, 0x04                              ; 0x43, board 8A
   1E4B 9C 10              2303         .db     0x9C, 0x10                              ; 0x44, board 8A
   1E4D 98 04              2304         .db     0x98, 0x04                              ; 0x45, board 7A
   1E4F 98 08              2305         .db     0x98, 0x08                              ; 0x46, board 7A
   1E51 9A 20              2306         .db     0x9A, 0x20                              ; 0x47, board 7B
   1E53 9A 40              2307         .db     0x9A, 0x40                              ; 0x48, board 7B
   1E55 9C 20              2308         .db     0x9C, 0x20                              ; 0x49, board 8A
   1E57 9C 40              2309         .db     0x9C, 0x40                              ; 0x4A, board 8A
   1E59 9C 80              2310         .db     0x9C, 0x80                              ; 0x4B, board 8A
   1E5B 9A 01              2311         .db     0x9A, 0x01                              ; 0x4C, board 7B
   1E5D 9A 08              2312         .db     0x9A, 0x08                              ; 0x4D, board 7B
   1E5F 9A 10              2313         .db     0x9A, 0x10                              ; 0x4E, board 7B
   1E61 98 40              2314         .db     0x98, 0x40                              ; 0x4F, board 7A
   1E63 98 80              2315         .db     0x98, 0x80                              ; 0x50, board 7A
   1E65 9A 02              2316         .db     0x9A, 0x02                              ; 0x51, board 7B
   1E67 9A 04              2317         .db     0x9A, 0x04                              ; 0x52, board 7B
   1E69 98 10              2318         .db     0x98, 0x10                              ; 0x53, board 7A
   1E6B 98 20              2319         .db     0x98, 0x20                              ; 0x54, board 7A
   1E6D 9C 02              2320         .db     0x9C, 0x02                              ; 0x55, board 8A
   1E6F 9E 01              2321         .db     0x9E, 0x01                              ; 0x56, board 8B
   1E71 9E 08              2322         .db     0x9E, 0x08                              ; 0x57, board 8B
   1E73 9E 02              2323         .db     0x9E, 0x02                              ; 0x58, board 8B
   1E75 98 01              2324         .db     0x98, 0x01                              ; 0x59, board 7A
   1E77 00 80              2325         .db     0x00, 0x80                              ; 0x5A
   1E79 9E 04              2326         .db     0x9E, 0x04                              ; 0x5B, board 8B
   1E7B 9E 10              2327         .db     0x9E, 0x10                              ; 0x5C, board 8B
   1E7D 9E 20              2328         .db     0x9E, 0x20                              ; 0x5D, board 8B
   1E7F 9E 40              2329         .db     0x9E, 0x40                              ; 0x5E, board 8B
   1E81 92 01              2330         .db     0x92, 0x01                              ; 0x5F, board 5B
   1E83 00 00              2331         .db     0x00, 0x00                              ; 0x60
                           2332 ;
                           2333 ;       8 bytes per command, starting with 0x26, 0x28...
                           2334 ;
   1E85                    2335 CMDTBL:
   1E85 46 45 48 41 4A 4C  2336         .db     'F,'E,'H,'A,'J,'L,'I,'B, 0, 0, 0,0x5C,'W,'X, 0, 0 ; 0x26, 0x28
        49 42 00 00 00 5C
        57 58 00 00
   1E95 41 46 43 00 00 00  2337         .db     'A,'F,'C, 0, 0, 0, 0, 0,'G,'B,'E,'F,'J,'K, 0, 0 ; 0x2A, 0x2C
        00 00 47 42 45 46
        4A 4B 00 00
   1EA5 47 42 43 45 46 4A  2338         .db     'G,'B,'C,'E,'F,'J, 0, 0, 0,'J,'I,'M,'K,'L, 0, 0 ; 0x2E, 0x30
        00 00 00 4A 49 4D
        4B 4C 00 00
   1EB5 41 55 43 50 49 4E  2339         .db     'A,'U,'C,'P,'I,'N,'T,'V,'A,'D,'C,'V,'I,'N,'H,'T ; 0x32, 0x34
        54 56 41 44 43 56
        49 4E 48 54
   1EC5 41 48 47 50 49 4E  2340         .db     'A,'H,'G,'P,'I,'N,'T,'V, 0, 0, 0, 0, 0, 0, 0, 0 ; 0x36, 0x38
        54 56 00 00 00 00
        00 00 00 00
   1ED5 41 44 43 50 46 4E  2341         .db     'A,'D,'C,'P,'F,'N,'K,'L,'A,'H,'L,'D,'I,'N,'T,'V ; 0x3A, 0x3C
        4B 4C 41 48 4C 44
        49 4E 54 56
   1EE5 41 44 43 50 49 42  2342         .db     'A,'D,'C,'P,'I,'B, 0, 0,'B,'C,'D,'E,'F,'J, 0, 0 ; 0x3E, 0x40
        00 00 42 43 44 45
        46 4A 00 00
                           2343 ;
                           2344 ;       Unused (zero filled)
                           2345 ;
   1EF5 00 00 00 00 00 00  2346         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F05 00 00 00 00 00 00  2347         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F15 00 00 00 00 00 00  2348         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F25 00 00 00 00 00 00  2349         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F35 00 00 00 00 00 00  2350         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F45 00 00 00 00 00 00  2351         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F55 00 00 00 00 00 00  2352         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F65 00 00 00 00 00 00  2353         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F75 00 00 00 00 00 00  2354         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F85 00 00 00 00 00 00  2355         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F95 00 00 00 00 00 00  2356         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FA5 00 00 00 00 00 00  2357         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FB5 00 00 00 00 00 00  2358         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FC5 00 00 00 00 00 00  2359         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FD5 00 00 00 00 00 00  2360         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FE5 00 00 00 00 00 00  2361         .db     0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FF5 00 00 00 00 00     2362         .db     0x00,0x00,0x00,0x00,0x00
                           2363 
   1FFA                    2364         .org    0x1FFA
                           2365         ;
                           2366         ; vectors
                           2367         ;
   1FFA                    2368 NMIVEC:
   1FFA 00 00              2369         .dw     0x0000
   1FFC                    2370 RESETVEC:
   1FFC 76 10              2371         .dw     RESET
   1FFE                    2372 IRQVEC:
   1FFE 10 10              2373         .dw     IRQ
