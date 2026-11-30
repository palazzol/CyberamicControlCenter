                              1 
                              2         .area   region1 (ABS)
                              3 
                              4 ;
                              5 ;       Pizza Time Theatre
                              6 ;       Main Stage Program - Sync version (test)
                              7 ;       "stage flex sync rnd test version 5-26-88" (03bb)
                              8 ;
                              9 ;       IRQ-driven 1ms timer (6532 U18)
                             10 ;       Tape directory on track 1: "$A(" + track count + track types "DRBCSIR)"
                             11 ;         (if no directory is found, a fixed track layout is used)
                             12 ;       PROG arms the stage; NEXT / SKIP / DIAG / CHEER / B'DAY / INTRO / SPEC select
                             13 ;       4 minute auto-run (next 'R' show) while the PROG light is on
                             14 ;       Satellite stage (King/Beagles sync builds) on the 6850 UART:
                             15 ;         sends "S1" start / "S2" lights on / "S3" lights off
                             16 ;         receives "M1" playing / "M2" waiting
                             17 ;         shows alternate between the main stage and the satellite
                             18 ;       Idle animations on boards 1-5 (AUPDATE tables)
                             19 ;       AGC mic logic (measured in the background while idle)
                             20 ;       Serial protocol: channel bytes 0x22-0x3F, command letters 0x40-0x7F
                             21 ;
                             22 ;       This image was recovered from an unmarked 2732
                             23 ;
                             24 
                             25 ; UART / satellite stage
                     0030    26 UART_CNT        = 0x0030    ; UARTSEND repeat counter
                     0031    27 SAT_TURN        = 0x0031    ; 0 = satellite plays next, else main stage
                     0032    28 UART_RESULT     = 0x0032    ; UARTRECV result: 0 none, 1 "M1", 2 "M2"
                     0033    29 UART_RBYTE      = 0x0033    ; UART routine recv byte (0 or 1)
                             30 ; Animation table pointers (2 bytes each)
                     0034    31 APTR_B2         = 0x0034    ; board 2 animation table pointer
                     0036    32 APTR_B5         = 0x0036    ; board 5 animation table pointer
                     0038    33 APTR_B1         = 0x0038    ; board 1 animation table pointer
                     003A    34 APTR_B4         = 0x003A    ; board 4 animation table pointer
                     003C    35 APTR_B3         = 0x003C    ; board 3 animation table pointer
                             36 ; Animation timers (0.1s, decremented by IRQ)
                     003E    37 ATIMER_B1       = 0x003E    ; board 1 animation timer
                     003F    38 ATIMER_B2       = 0x003F    ; board 2 animation timer
                     0040    39 ATIMER_B5       = 0x0040    ; board 5 animation timer
                     0041    40 ATIMER_B4       = 0x0041    ; board 4 animation timer
                     0042    41 ATIMER_B3       = 0x0042    ; board 3 animation timer
                             42 ; Tape directory
                     0044    43 DIRIDX_R        = 0x0044    ; last directory index used, 'R' shows
                     0045    44 DIRIDX_B        = 0x0045    ; last directory index used, 'B' (B'DAY)
                     0046    45 DIRIDX_C        = 0x0046    ; last directory index used, 'C' (CHEER)
                     0047    46 DIRIDX_S        = 0x0047    ; last directory index used, 'S' (SPEC)
                     0048    47 DIRIDX_I        = 0x0048    ; last directory index used, 'I' (INTRO)
                     0049    48 DIR_STATE       = 0x0049    ; 0x00 ok, 0x80 one error, 0xFF failed, 0x0F none
                     004A    49 DIR_TYPE        = 0x004A    ; track type to search for
                             50 ; IRQ timers
                     004B    51 TIMER_1MS_A     = 0x004B    ; 1ms timer
                     004C    52 TIMER_1MS_B     = 0x004C    ; 1ms timer
                     004D    53 TIMER_1MS_C     = 0x004D    ; 1ms timer
                     004E    54 TIMER_1MS_R     = 0x004E    ; 1ms timer, autoload to 100
                     004F    55 TIMER_100MS_A   = 0x004F    ; 0.1s timer
                     0050    56 TIMER_100MS_B   = 0x0050    ; 0.1s timer
                     0051    57 TIMER_100MS_C   = 0x0051    ; 0.1s timer
                     0052    58 TIMER_100MS_R   = 0x0052    ; 0.1s timer, autoload to 100
                     0053    59 TIMER_10S       = 0x0053    ; 10s timer
                             60 
                     0055    61 TRACK_CTR       = 0x0055    ; track counter (current tape position)
                     0056    62 SEEK_TRK        = 0x0056    ; track to seek to / play
                     0057    63 SEQ_TRK         = 0x0057    ; next show track (no directory)
                     0058    64 BDAY_CTR        = 0x0058    ; B'DAY track rotation 0-2 (no directory)
                     0059    65 ZEROCROSS_CTR   = 0x0059    ; zero crossing counter
                     005A    66 BTN_STATE       = 0x005A    ; button debounce state (0x80/0x40/0x20/0)
                     005B    67 BTN_NEW         = 0x005B    ; buttons pushed (active high)
                     005C    68 LAMP_SAVE       = 0x005C    ; button lights when a special was selected
                     005D    69 LAMP_BLINK      = 0x005D    ; special button light(s) to blink
                     005E    70 AGC_LEVEL       = 0x005E    ; agc mic level
                     005F    71 AGC_LAST        = 0x005F    ; previous agc mic level
                     0060    72 AGC_SAMPLES     = 0x0060    ; agc mic sample counter
                     0061    73 AGC_ACCUM       = 0x0061    ; agc mic level accumulator
                     0062    74 AGC_GAIN        = 0x0062    ; agc calculated gain value
                     0063    75 AGC_STATE       = 0x0063    ; agc measurement: 0 start, 0x7F busy, 0xFF done
                     0064    76 CURR_CHANNEL    = 0x0064    ; current channel byte (0x22-0x3F)
                     0065    77 TAPE_BYTE       = 0x0065    ; storage for incoming serial byte (& 0x7F)
                     0066    78 CURR_PORT       = 0x0066    ; current channel port address (2 bytes)
                     0068    79 SOL_MASK        = 0x0068    ; bitmask for solenoids
                     0069    80 BLINK_5B        = 0x0069    ; board 5B shadow, bits 1-5 flash
                     006A    81 PULSE_6A        = 0x006A    ; board 6A shadow, bit 2 pulsed
                     006B    82 CUE_STATE       = 0x006B    ; 0 not cued, 3 cueing, 2 cue timeout, 0x80 cued
                     006C    83 CHNL_VEC        = 0x006C    ; channel handler address (2 bytes)
                             84 
                     0070    85 DIR_TABLE       = 0x0070    ; [0] = track count, [n] = type of track n
                             86 
                             87         .include "../../include/ptt6502.def"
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
                             88 
   1000                      89         .org    0x1000
                             90 ;
                             91 ;       IRQ handler
                             92 ;
   1000                      93 IRQ:
   1000 48            [ 3]   94         pha
   1001 AD 05 02      [ 4]   95         lda     U18_edge_detect_control_DI_pos          ; clear PA7 flag
   1004 AD 85 02      [ 4]   96         lda     U19_edge_detect_control_DI_pos          ; clear PA7 flag
   1007 A9 7D         [ 2]   97         lda     #0x7D                                   ; expire every 125*8=1000us=1ms
   1009 8D 1D 02      [ 4]   98         sta     U18_1D                                  ; div by 8, enable interrupt
   100C A5 4B         [ 3]   99         lda     TIMER_1MS_A                             ; decrement the 1ms timers (stop at 0)
   100E F0 02         [ 4]  100         beq     L1012
   1010 C6 4B         [ 5]  101         dec     TIMER_1MS_A
   1012                     102 L1012:
   1012 A5 4C         [ 3]  103         lda     TIMER_1MS_B
   1014 F0 02         [ 4]  104         beq     L1018
   1016 C6 4C         [ 5]  105         dec     TIMER_1MS_B
   1018                     106 L1018:
   1018 A5 4D         [ 3]  107         lda     TIMER_1MS_C
   101A F0 02         [ 4]  108         beq     L101E
   101C C6 4D         [ 5]  109         dec     TIMER_1MS_C
   101E                     110 L101E:
   101E C6 4E         [ 5]  111         dec     TIMER_1MS_R                             ; 100 msec yet?
   1020 D0 42         [ 4]  112         bne     L1064
   1022 A9 64         [ 2]  113         lda     #0x64
   1024 85 4E         [ 3]  114         sta     TIMER_1MS_R
   1026 A5 4F         [ 3]  115         lda     TIMER_100MS_A                           ; decrement the 0.1s timers (stop at 0)
   1028 F0 02         [ 4]  116         beq     L102C
   102A C6 4F         [ 5]  117         dec     TIMER_100MS_A
   102C                     118 L102C:
   102C A5 50         [ 3]  119         lda     TIMER_100MS_B
   102E F0 02         [ 4]  120         beq     L1032
   1030 C6 50         [ 5]  121         dec     TIMER_100MS_B
   1032                     122 L1032:
   1032 A5 51         [ 3]  123         lda     TIMER_100MS_C
   1034 F0 02         [ 4]  124         beq     L1038
   1036 C6 51         [ 5]  125         dec     TIMER_100MS_C
   1038                     126 L1038:
   1038 A5 3E         [ 3]  127         lda     ATIMER_B1                               ; decrement the animation timers (0.1s)
   103A F0 02         [ 4]  128         beq     L103E
   103C C6 3E         [ 5]  129         dec     ATIMER_B1
   103E                     130 L103E:
   103E A5 3F         [ 3]  131         lda     ATIMER_B2
   1040 F0 02         [ 4]  132         beq     L1044
   1042 C6 3F         [ 5]  133         dec     ATIMER_B2
   1044                     134 L1044:
   1044 A5 40         [ 3]  135         lda     ATIMER_B5
   1046 F0 02         [ 4]  136         beq     L104A
   1048 C6 40         [ 5]  137         dec     ATIMER_B5
   104A                     138 L104A:
   104A A5 41         [ 3]  139         lda     ATIMER_B4
   104C F0 02         [ 4]  140         beq     L1050
   104E C6 41         [ 5]  141         dec     ATIMER_B4
   1050                     142 L1050:
   1050 A5 42         [ 3]  143         lda     ATIMER_B3
   1052 F0 02         [ 4]  144         beq     L1056
   1054 C6 42         [ 5]  145         dec     ATIMER_B3
   1056                     146 L1056:
   1056 C6 52         [ 5]  147         dec     TIMER_100MS_R                           ; 10 secs yet?
   1058 D0 0A         [ 4]  148         bne     L1064
   105A A9 64         [ 2]  149         lda     #0x64
   105C 85 52         [ 3]  150         sta     TIMER_100MS_R
   105E A5 53         [ 3]  151         lda     TIMER_10S                               ; decrement the 10s timer (stop at 0)
   1060 F0 02         [ 4]  152         beq     L1064
   1062 C6 53         [ 5]  153         dec     TIMER_10S
   1064                     154 L1064:
   1064 68            [ 4]  155         pla
   1065 40            [ 6]  156         rti
                            157 ;
                            158 ;       Main Program Start
                            159 ;
   1066                     160 RESET:
   1066 D8            [ 2]  161         cld                                             ; No decimal mode
   1067 78            [ 2]  162         sei                                             ; Disable interrupts during init
   1068 A2 F0         [ 2]  163         ldx     #0xF0                                   ; Stack is at 0x01F0
   106A 9A            [ 2]  164         txs
   106B A9 00         [ 2]  165         lda     #0x00                                   ; Clear RAM
   106D A2 10         [ 2]  166         ldx     #0x10                                   ; from 0x0010 to 0x007F
   106F                     167 ZERORAM:
   106F 95 00         [ 4]  168         sta     RAM_start,x
   1071 E8            [ 2]  169         inx
   1072 E0 80         [ 2]  170         cpx     #0x80
   1074 D0 F9         [ 4]  171         bne     ZERORAM
   1076 A9 00         [ 2]  172         lda     #0x00                                   ; Initialize these registers to 0x00
   1078 8D 01 03      [ 4]  173         sta     transport_control_reg_a                 ; Clear transport control A, select DDRA
   107B 8D 02 02      [ 4]  174         sta     U18_PORTB                               ; All button lights off
   107E 8D 81 03      [ 4]  175         sta     audio_control_reg_a                     ; Clear audio control A, select DDRA
   1081 8D 83 03      [ 4]  176         sta     audio_control_reg_b                     ; Clear audio control B, select DDRB
   1084 8D 05 02      [ 4]  177         sta     U18_edge_detect_control_DI_pos          ; Detect PROG button release
   1087 8D 85 02      [ 4]  178         sta     U19_edge_detect_control_DI_pos          ; Detect AGC8 rising edge
   108A 8D 06 02      [ 4]  179         sta     U18_06                                  ; Enable PROG falling edge irq
   108D 8D 86 02      [ 4]  180         sta     U19_06                                  ; Enable AGC8 falling edge irq
   1090 8D 03 03      [ 4]  181         sta     transport_control_reg_b                 ; Clear transport control B, select DDRB
   1093 8D 01 02      [ 4]  182         sta     U18_DDRA                                ; Buttons are inputs
   1096 A9 02         [ 2]  183         lda     #0x02
   1098 8D 81 02      [ 4]  184         sta     U19_DDRA                                ; AGC and MIKESW are inputs, RESET Light output
   109B 8D 80 02      [ 4]  185         sta     U19_PORTA                               ; turn on RESET button light
   109E A9 FF         [ 2]  186         lda     #0xFF
   10A0 8D 82 03      [ 4]  187         sta     audio_periph$ddr_reg_b                  ; DAC08 outputs
   10A3 8D 03 02      [ 4]  188         sta     U18_DDRB                                ; Button lights are outputs
   10A6 8D 83 02      [ 4]  189         sta     U19_DDRB                                ; CPU card lights are outputs
   10A9 A9 FC         [ 2]  190         lda     #0xFC
   10AB 8D 02 03      [ 4]  191         sta     transport_periph$ddr_reg_b              ; transport control, chip control are outputs, PB1 & PB0 inputs
   10AE A9 2E         [ 2]  192         lda     #0x2E
   10B0 8D 01 03      [ 4]  193         sta     transport_control_reg_a                 ; transport CA2 is Read strobe (~DDR), set IRQA bit on ~DR low to high
   10B3 8D 03 03      [ 4]  194         sta     transport_control_reg_b                 ; transport CB2 is Write strobe (~THRL), set IRQB bit on CB1 low to high
   10B6 A9 3C         [ 2]  195         lda     #0x3C
   10B8 8D 83 03      [ 4]  196         sta     audio_control_reg_b                     ; CB2 high - Disable Tape Audio
   10BB 8D 81 03      [ 4]  197         sta     audio_control_reg_a                     ; CA2 high - Disable BG Audio
   10BE A9 10         [ 2]  198         lda     #0x10
   10C0 8D 82 03      [ 4]  199         sta     audio_periph$ddr_reg_b                  ; DAC08 (mic gain) initial value
   10C3 8D 82 02      [ 4]  200         sta     U19_PORTB                               ; show it on CPU LEDs (LED 5)
   10C6 A9 00         [ 2]  201         lda     #0x00
   10C8 85 5E         [ 3]  202         sta     AGC_LEVEL                               ; AGC_LEVEL = 0
   10CA A9 64         [ 2]  203         lda     #0x64                                   ; 100 - init 1 msec master counter
   10CC 85 4E         [ 3]  204         sta     TIMER_1MS_R
   10CE 58            [ 2]  205         cli
   10CF 8D 1C 02      [ 4]  206         sta     U18_1C                                  ; start 6532 timer (0x64 x 1us, irq on); IRQ then reloads for 1ms
   10D2 A9 09         [ 2]  207         lda     #0x09                                   ; 000 010 01 = div by 16, 7E1, no interrupts
   10D4 8D 02 01      [ 4]  208         sta     UART_02                                 ; 6850 control (no master reset in this version)
   10D7 20 FC 18      [ 6]  209         jsr     AUTOINIT                                ; init animation tables and timers
   10DA 20 99 16      [ 6]  210         jsr     INITBRDS                                ; init boards
   10DD A9 02         [ 2]  211         lda     #0x02
   10DF 8D 80 02      [ 4]  212         sta     U19_PORTA                               ; turn on RESET light
   10E2 A9 33         [ 2]  213         lda     #'3
   10E4 20 0F 17      [ 6]  214         jsr     UARTSEND                                ; send "S3" (all lights off) to satellite
   10E7 A9 10         [ 2]  215         lda     #TAPEMODE_STOP
   10E9 20 8C 15      [ 6]  216         jsr     TAPECMD                                 ; STOP tape
   10EC A9 28         [ 2]  217         lda     #0x28                                   ; 4 seconds
   10EE 85 4F         [ 3]  218         sta     TIMER_100MS_A
   10F0                     219 L10F0:
   10F0 20 39 19      [ 6]  220         jsr     AUPDATE                                 ; run animations
   10F3 A5 4F         [ 3]  221         lda     TIMER_100MS_A
   10F5 D0 F9         [ 4]  222         bne     L10F0                                   ; for 4 seconds
   10F7 20 99 16      [ 6]  223         jsr     INITBRDS                                ; init boards
   10FA 20 AA 18      [ 6]  224         jsr     AUDIO_IDLE                              ; background audio on
   10FD AD 00 02      [ 4]  225         lda     U18_PORTA                               ; read buttons, active low
   1100 49 FF         [ 2]  226         eor     #0xFF                                   ; now active high
   1102 C9 10         [ 2]  227         cmp     #0x10                                   ; DIAG pushed?
   1104 D0 15         [ 4]  228         bne     REWIND                                  ; if not, jump ahead
   1106 A9 FF         [ 2]  229         lda     #0xFF                                   ; DIAG pushed: all lights on
   1108 85 98         [ 3]  230         sta     board_7_periph$ddr_reg_a                ; boards 7/8 (lights)
   110A 85 9A         [ 3]  231         sta     board_7_periph$ddr_reg_b
   110C 85 9C         [ 3]  232         sta     board_8_periph$ddr_reg_a
   110E 85 9E         [ 3]  233         sta     board_8_periph$ddr_reg_b
   1110 8D 02 02      [ 4]  234         sta     U18_PORTB                               ; and all button lights
                            235 ;
                            236 ;       DIAG held at power up: lights on, satellite lights on, forever
                            237 ;
   1113                     238 DIAGLOOP:
   1113 A9 32         [ 2]  239         lda     #'2
   1115 20 0F 17      [ 6]  240         jsr     UARTSEND                                ; send "S2" (all lights on) to satellite
   1118 4C 13 11      [ 3]  241         jmp     DIAGLOOP                                ; forever
                            242 ;
                            243 ;       Rewind and find the start of the tape
                            244 ;
   111B                     245 REWIND:
   111B A9 40         [ 2]  246         lda     #TAPEMODE_REWIND
   111D 20 8C 15      [ 6]  247         jsr     TAPECMD                                 ; REWIND tape
   1120 A5 55         [ 3]  248         lda     TRACK_CTR                               ; (0 here)
   1122 8D 82 02      [ 4]  249         sta     U19_PORTB                               ; show track number on CPU LEDs
   1125                     250 L1125:
   1125 A9 00         [ 2]  251         lda     #0x00
   1127 85 59         [ 3]  252         sta     ZEROCROSS_CTR                           ; counter to zero
   1129                     253 L1129:
   1129 AD 02 03      [ 4]  254         lda     transport_periph$ddr_reg_b              ; clear CB1 (tone edge) flag
   112C A9 0A         [ 2]  255         lda     #0x0A
   112E 85 4B         [ 3]  256         sta     TIMER_1MS_A                             ; set a 10ms timer
   1130 E6 59         [ 5]  257         inc     ZEROCROSS_CTR                           ; count transitions
   1132 A5 59         [ 3]  258         lda     ZEROCROSS_CTR
   1134 C9 64         [ 2]  259         cmp     #0x64
   1136 B0 0F         [ 4]  260         bcs     FINDTRK                                 ; happened 100 times, tape is at the beginning, jump ahead
   1138                     261 L1138:
   1138 20 39 19      [ 6]  262         jsr     AUPDATE                                 ; run animations
   113B A5 4B         [ 3]  263         lda     TIMER_1MS_A
   113D F0 E6         [ 4]  264         beq     L1125                                   ; 10ms without an edge, start over
   113F AD 03 03      [ 4]  265         lda     transport_control_reg_b                 ; transport CB1 rising edge?
   1142 10 F4         [ 4]  266         bpl     L1138                                   ; if not, keep waiting
   1144 4C 29 11      [ 3]  267         jmp     L1129                                   ; else count it
                            268 ;
                            269 ;       Find track 1 and read the tape directory
                            270 ;
   1147                     271 FINDTRK:
   1147 A9 20         [ 2]  272         lda     #TAPEMODE_FFWD
   1149 20 8C 15      [ 6]  273         jsr     TAPECMD                                 ; FFWD tape
   114C A9 19         [ 2]  274         lda     #0x19                                   ; 2.5 secs
   114E 85 4F         [ 3]  275         sta     TIMER_100MS_A
   1150                     276 L1150:
   1150 20 39 19      [ 6]  277         jsr     AUPDATE
   1153 A5 4F         [ 3]  278         lda     TIMER_100MS_A
   1155 D0 F9         [ 4]  279         bne     L1150
   1157 A9 00         [ 2]  280         lda     #0x00
   1159 85 55         [ 3]  281         sta     TRACK_CTR                               ; tape is before track 1
   115B A9 01         [ 2]  282         lda     #0x01
   115D 85 56         [ 3]  283         sta     SEEK_TRK                                ; seek track 1 (directory)
   115F 85 57         [ 3]  284         sta     SEQ_TRK                                 ; first sequential track
   1161 20 C7 14      [ 6]  285         jsr     SEEKTRK                                 ; move to track 1
   1164 A9 80         [ 2]  286         lda     #TAPEMODE_PLAY
   1166 20 8C 15      [ 6]  287         jsr     TAPECMD                                 ; PLAY tape
   1169 20 2C 15      [ 6]  288         jsr     CUETRK                                  ; play until data carrier, then stop
   116C A9 96         [ 2]  289         lda     #0x96                                   ; 15 seconds
   116E 85 4F         [ 3]  290         sta     TIMER_100MS_A                           ; timeout for the directory
   1170 A9 80         [ 2]  291         lda     #TAPEMODE_PLAY
   1172 20 8C 15      [ 6]  292         jsr     TAPECMD                                 ; PLAY tape
   1175 20 8C 15      [ 6]  293         jsr     TAPECMD                                 ; PLAY tape (again)
   1178                     294 READDIR:
   1178 20 F1 11      [ 6]  295         jsr     GETDIRBYTE                              ; loop until '$' (0x24) received
   117B C9 24         [ 2]  296         cmp     #'$
   117D D0 F9         [ 4]  297         bne     READDIR
   117F                     298 L117F:
   117F 20 F1 11      [ 6]  299         jsr     GETDIRBYTE                              ; eat any additional '$' received
   1182 C9 24         [ 2]  300         cmp     #'$
   1184 F0 F9         [ 4]  301         beq     L117F
   1186 29 3F         [ 2]  302         and     #0x3F                                   ; track letter -> track number
   1188 C5 56         [ 3]  303         cmp     SEEK_TRK                                ; is it track 1?
   118A F0 07         [ 4]  304         beq     DIRSTART                                ; yes, read the directory
   118C 4C 66 10      [ 3]  305         jmp     RESET                                   ; else start over
                            306 ;
   118F A9 00         [ 2]  307         lda     #0x00                                   ; unreachable
   1191 85 49         [ 3]  308         sta     DIR_STATE
   1193                     309 DIRSTART:
   1193 20 F1 11      [ 6]  310         jsr     GETDIRBYTE                              ; eat chars until a '(' (0x28)
   1196 C9 28         [ 2]  311         cmp     #'(
   1198 D0 F9         [ 4]  312         bne     DIRSTART
   119A 20 F1 11      [ 6]  313         jsr     GETDIRBYTE                              ; get the track count
   119D C9 47         [ 2]  314         cmp     #0x47                                   ; 'G'-'Y' = 7-25 tracks
   119F 90 2B         [ 4]  315         bcc     DIRERR
   11A1 C9 5A         [ 2]  316         cmp     #0x5A
   11A3 B0 27         [ 4]  317         bcs     DIRERR
   11A5 29 1F         [ 2]  318         and     #0x1F                                   ; count = letter & 0x1F
   11A7 A2 00         [ 2]  319         ldx     #0x00
   11A9 A0 00         [ 2]  320         ldy     #0x00                                   ; y = index into DIRTYPES
                            321 ; process 0x47 to 0x59 which is now 0x07 to 0x19
   11AB                     322 DIRLOOP:
   11AB 95 70         [ 4]  323         sta     DIR_TABLE,x                             ; DIR_TABLE[0] = count, DIR_TABLE[n] = type of track n
   11AD E8            [ 2]  324         inx
   11AE 20 F1 11      [ 6]  325         jsr     GETDIRBYTE                              ; get the next track type
   11B1 D9 E9 11      [ 5]  326         cmp     DIRTYPES,y                              ; same type as the previous track?
   11B4 F0 F5         [ 4]  327         beq     DIRLOOP                                 ; yes, store it
   11B6 C8            [ 2]  328         iny                                             ; else it must be the next type in DIRTYPES
   11B7 D9 E9 11      [ 5]  329         cmp     DIRTYPES,y
   11BA D0 10         [ 4]  330         bne     DIRERR                                  ; out of order, error
   11BC C0 07         [ 2]  331         cpy     #0x07                                   ; reached the ')' terminator?
   11BE D0 EB         [ 4]  332         bne     DIRLOOP                                 ; no, store it
   11C0 CA            [ 2]  333         dex
   11C1 E4 70         [ 3]  334         cpx     DIR_TABLE                               ; number of entries == count?
   11C3 D0 07         [ 4]  335         bne     DIRERR                                  ; no, error
   11C5 A9 00         [ 2]  336         lda     #0x00
   11C7 85 49         [ 3]  337         sta     DIR_STATE                               ; directory OK
   11C9 4C 11 12      [ 3]  338         jmp     READY
                            339 ;
   11CC                     340 DIRERR:
   11CC A5 49         [ 3]  341         lda     DIR_STATE
   11CE F0 12         [ 4]  342         beq     DIRRETRY                                ; first error, retry
   11D0                     343 DIRFAIL:
   11D0 A9 FF         [ 2]  344         lda     #0xFF
   11D2 85 49         [ 3]  345         sta     DIR_STATE                               ; second error, give up
   11D4 8D 02 02      [ 4]  346         sta     U18_PORTB                               ; all button lights on
   11D7 8D 82 02      [ 4]  347         sta     U19_PORTB                               ; all CPU LEDs on
   11DA A9 10         [ 2]  348         lda     #TAPEMODE_STOP
   11DC 20 8C 15      [ 6]  349         jsr     TAPECMD                                 ; STOP tape
   11DF 4C D0 11      [ 3]  350         jmp     DIRFAIL                                 ; hang here forever
                            351 ;
   11E2                     352 DIRRETRY:
   11E2 A9 80         [ 2]  353         lda     #0x80
   11E4 85 49         [ 3]  354         sta     DIR_STATE                               ; remember one error
   11E6 4C 93 11      [ 3]  355         jmp     DIRSTART                                ; look for the next '('
                            356 ;
                            357 ;       Track types, in the order they appear in the directory
                            358 ;
   11E9                     359 DIRTYPES:
   11E9 44 52 42 43 53 49   360         .ascii  "DRBCSIR)"
        52 29
                            361 ;
                            362 ;       Read a byte from the tape, with timeout
                            363 ;
   11F1                     364 GETDIRBYTE:
   11F1 A5 4F         [ 3]  365         lda     TIMER_100MS_A
   11F3 F0 0B         [ 4]  366         beq     DIRTIMEOUT                              ; timed out?
   11F5 AD 01 03      [ 4]  367         lda     transport_control_reg_a                 ; Wait for Transport Byte
   11F8 10 F7         [ 4]  368         bpl     GETDIRBYTE
   11FA AD 00 03      [ 4]  369         lda     transport_periph$ddr_reg_a              ; Read Transport Byte
   11FD 29 7F         [ 2]  370         and     #0x7F
   11FF 60            [ 6]  371         rts
                            372 ;
   1200                     373 DIRTIMEOUT:
   1200 A5 49         [ 3]  374         lda     DIR_STATE
   1202 F0 03         [ 4]  375         beq     L1207                                   ; no errors yet?
   1204 4C D0 11      [ 3]  376         jmp     DIRFAIL                                 ; else give up
                            377 ;
   1207                     378 L1207:
   1207 A9 0F         [ 2]  379         lda     #0x0F
   1209 85 49         [ 3]  380         sta     DIR_STATE                               ; no directory - use the fixed track layout
   120B A9 02         [ 2]  381         lda     #0x02
   120D 85 57         [ 3]  382         sta     SEQ_TRK                                 ; first show is track 2
   120F 68            [ 4]  383         pla                                             ; discard GETDIRBYTE return address
   1210 68            [ 4]  384         pla
                            385 ;
                            386 ;       Ready to run - wait on track 2
                            387 ;
   1211                     388 READY:
   1211 20 FC 18      [ 6]  389         jsr     AUTOINIT                                ; restart animations
   1214 A9 02         [ 2]  390         lda     #0x02
   1216 85 56         [ 3]  391         sta     SEEK_TRK
   1218 20 C7 14      [ 6]  392         jsr     SEEKTRK                                 ; move to track 2
   121B A9 00         [ 2]  393         lda     #0x00
   121D 8D 80 02      [ 4]  394         sta     U19_PORTA                               ; turn off RESET light
   1220 A9 00         [ 2]  395         lda     #0x00
   1222 85 63         [ 3]  396         sta     AGC_STATE                               ; start an AGC mic measurement
                            397 ;
                            398 ;       Idle loop
                            399 ;
   1224                     400 IDLE:
   1224 A9 18         [ 2]  401         lda     #0x18                                   ; 24 x 10s = 4 minutes
   1226 85 53         [ 3]  402         sta     TIMER_10S                               ; start the auto-run timer
   1228                     403 IDLE1S:
   1228 A9 0A         [ 2]  404         lda     #0x0A                                   ; 1 second (not tested in this loop)
   122A 85 4F         [ 3]  405         sta     TIMER_100MS_A
   122C                     406 IDLELOOP:
   122C 20 39 19      [ 6]  407         jsr     AUPDATE                                 ; run animations
   122F A5 63         [ 3]  408         lda     AGC_STATE
   1231 30 03         [ 4]  409         bmi     CUECHK                                  ; AGC measurement done?
   1233 20 33 16      [ 6]  410         jsr     AGCMICRD                                ; no, keep sampling the mic
   1236                     411 CUECHK:
   1236 A5 6B         [ 3]  412         lda     CUE_STATE
   1238 30 47         [ 4]  413         bmi     BTNCHK                                  ; 0x80: tape is cued, check buttons
   123A D0 11         [ 4]  414         bne     L124D                                   ; 0x02/0x03: cueing in progress / timed out
   123C A9 64         [ 2]  415         lda     #0x64                                   ; 10 secs
   123E 85 50         [ 3]  416         sta     TIMER_100MS_B                           ; 0x00: start cueing, with a timeout
   1240 A9 80         [ 2]  417         lda     #TAPEMODE_PLAY
   1242 20 8C 15      [ 6]  418         jsr     TAPECMD                                 ; PLAY tape
   1245 A9 03         [ 2]  419         lda     #0x03
   1247 85 6B         [ 3]  420         sta     CUE_STATE                               ; cueing
   1249 A9 A0         [ 2]  421         lda     #0xA0                                   ; 160 ms
   124B 85 4C         [ 3]  422         sta     TIMER_1MS_B
   124D                     423 L124D:
   124D A5 6B         [ 3]  424         lda     CUE_STATE
   124F 6A            [ 2]  425         ror     a
   1250 90 0B         [ 4]  426         bcc     L125D                                   ; not cueing
   1252 A5 50         [ 3]  427         lda     TIMER_100MS_B                           ; 10s timeout?
   1254 D0 07         [ 4]  428         bne     L125D
   1256 A9 02         [ 2]  429         lda     #0x02
   1258 85 6B         [ 3]  430         sta     CUE_STATE                               ; timed out, give up
   125A 4C 74 12      [ 3]  431         jmp     SELCLR
                            432 ;
   125D                     433 L125D:
   125D AD 02 03      [ 4]  434         lda     transport_periph$ddr_reg_b
   1260 6A            [ 2]  435         ror     a                                       ; carrier (PB0)?
   1261 B0 04         [ 4]  436         bcs     L1267
   1263 A9 A0         [ 2]  437         lda     #0xA0                                   ; no carrier: restart 160 ms
   1265 85 4C         [ 3]  438         sta     TIMER_1MS_B
   1267                     439 L1267:
   1267 A5 4C         [ 3]  440         lda     TIMER_1MS_B
   1269 D0 11         [ 4]  441         bne     L127C                                   ; 160 ms of carrier yet?
   126B A9 10         [ 2]  442         lda     #TAPEMODE_STOP
   126D 20 8C 15      [ 6]  443         jsr     TAPECMD                                 ; STOP tape at the start of the data
   1270 A9 80         [ 2]  444         lda     #0x80
   1272 85 6B         [ 3]  445         sta     CUE_STATE                               ; cued
   1274                     446 SELCLR:
   1274 A9 80         [ 2]  447         lda     #0x80
   1276 2D 02 02      [ 4]  448         and     U18_PORTB
   1279 8D 02 02      [ 4]  449         sta     U18_PORTB                               ; turn off all but PROG light
   127C                     450 L127C:
   127C A5 6B         [ 3]  451         lda     CUE_STATE
   127E 6A            [ 2]  452         ror     a
   127F B0 AB         [ 4]  453         bcs     IDLELOOP                                ; still cueing, loop
   1281                     454 BTNCHK:
   1281 20 A9 15      [ 6]  455         jsr     BTNSCAN                                 ; read and debounce buttons
   1284 20 00 16      [ 6]  456         jsr     AGCUPD
   1287 A5 5A         [ 3]  457         lda     BTN_STATE
   1289 D0 A1         [ 4]  458         bne     IDLELOOP                                ; wait for debounce to finish
   128B AD 02 02      [ 4]  459         lda     U18_PORTB
   128E 10 94         [ 4]  460         bpl     IDLE                                    ; PROG light off: idle, hold the auto-run timer
   1290 2A            [ 2]  461         rol     a
   1291 2A            [ 2]  462         rol     a
   1292 90 03         [ 4]  463         bcc     L1297
   1294 4C 64 13      [ 3]  464         jmp     SKIPSHOW                                ; SKIP light on
                            465 ;
   1297                     466 L1297:
   1297 2A            [ 2]  467         rol     a
   1298 90 03         [ 4]  468         bcc     L129D
   129A 4C 15 13      [ 3]  469         jmp     NEXTSHOW                                ; NEXT light on
                            470 ;
   129D                     471 L129D:
   129D 2A            [ 2]  472         rol     a
   129E 90 03         [ 4]  473         bcc     L12A3
   12A0 4C C4 12      [ 3]  474         jmp     DIAGSHOW                                ; DIAG light on
                            475 ;
   12A3                     476 L12A3:
   12A3 29 F0         [ 2]  477         and     #0xF0                                   ; SPEC/INTRO/B'DAY/CHEER lights
   12A5 F0 03         [ 4]  478         beq     NOSEL
   12A7 4C 6D 13      [ 3]  479         jmp     SPECSHOW                                ; one of them is on
                            480 ;
   12AA                     481 NOSEL:
   12AA 20 CD 16      [ 6]  482         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   12AD A5 32         [ 3]  483         lda     UART_RESULT
   12AF C9 01         [ 2]  484         cmp     #0x01                                   ; satellite playing ("M1")?
   12B1 F0 0E         [ 4]  485         beq     L12C1
   12B3 20 AA 18      [ 6]  486         jsr     AUDIO_IDLE                              ; background audio on
   12B6 A9 40         [ 2]  487         lda     #0x40
   12B8 85 92         [ 3]  488         sta     board_5_periph$ddr_reg_b                ; board 5 PB6 on (idle)
   12BA A5 53         [ 3]  489         lda     TIMER_10S
   12BC F0 57         [ 4]  490         beq     NEXTSHOW                                ; auto-run timer expired: play the next show
   12BE 4C 2C 12      [ 3]  491         jmp     IDLELOOP
   12C1                     492 L12C1:
   12C1 4C 24 12      [ 3]  493         jmp     IDLE                                    ; satellite playing: restart the auto-run timer
                            494 ;
                            495 ;       DIAG selected - play track 1
                            496 ;
   12C4                     497 DIAGSHOW:
   12C4 A9 01         [ 2]  498         lda     #0x01                                   ; DIAG: play track 1
   12C6 85 56         [ 3]  499         sta     SEEK_TRK
   12C8 20 C7 14      [ 6]  500         jsr     SEEKTRK
   12CB 20 2C 15      [ 6]  501         jsr     CUETRK                                  ; play until data carrier, then stop
   12CE 20 3F 17      [ 6]  502         jsr     PLAYTRK                                 ; play it
   12D1 E6 56         [ 5]  503         inc     SEEK_TRK
   12D3 20 D7 14      [ 6]  504         jsr     SEEKFWD                                 ; then move to track 2
   12D6 4C 24 12      [ 3]  505         jmp     IDLE
                            506 ;
                            507 ;       Start a show on the satellite stage
                            508 ;
   12D9                     509 SATSHOW:
   12D9 E6 31         [ 5]  510         inc     SAT_TURN                                ; main stage plays next time
   12DB 20 CD 16      [ 6]  511         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   12DE A5 32         [ 3]  512         lda     UART_RESULT
   12E0 C9 02         [ 2]  513         cmp     #0x02                                   ; satellite waiting ("M2")?
   12E2 F0 03         [ 4]  514         beq     SATSTART
   12E4 4C 2C 12      [ 3]  515         jmp     IDLELOOP                                ; no answer, try again later
                            516 ;
   12E7                     517 SATSTART:
   12E7 A9 31         [ 2]  518         lda     #'1
   12E9 20 0F 17      [ 6]  519         jsr     UARTSEND                                ; send "S1" - start the satellite show
   12EC A9 28         [ 2]  520         lda     #0x28                                   ; 4 seconds
   12EE 85 4F         [ 3]  521         sta     TIMER_100MS_A
   12F0                     522 L12F0:
   12F0 20 39 19      [ 6]  523         jsr     AUPDATE
   12F3 A5 4F         [ 3]  524         lda     TIMER_100MS_A
   12F5 D0 F9         [ 4]  525         bne     L12F0
   12F7 20 CD 16      [ 6]  526         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   12FA A5 32         [ 3]  527         lda     UART_RESULT
   12FC C9 01         [ 2]  528         cmp     #0x01                                   ; satellite playing ("M1")?
   12FE F0 03         [ 4]  529         beq     SATPLAYING
   1300 4C 2C 12      [ 3]  530         jmp     IDLELOOP
                            531 ;
   1303                     532 SATPLAYING:
   1303 AD 02 02      [ 4]  533         lda     U18_PORTB
   1306 29 80         [ 2]  534         and     #0x80
   1308 8D 02 02      [ 4]  535         sta     U18_PORTB                               ; turn off all but PROG light
   130B 20 B5 18      [ 6]  536         jsr     AUDIO_OFF                               ; main stage audio off
   130E A9 41         [ 2]  537         lda     #0x41
   1310 85 92         [ 3]  538         sta     board_5_periph$ddr_reg_b                ; board 5 PB6+PB0 on (satellite show)
   1312 4C 24 12      [ 3]  539         jmp     IDLE
                            540 ;
                            541 ;       NEXT selected (or auto-run) - play the next show
                            542 ;
   1315                     543 NEXTSHOW:
   1315 A5 31         [ 3]  544         lda     SAT_TURN
   1317 F0 C0         [ 4]  545         beq     SATSHOW                                 ; satellite's turn?
   1319 A5 49         [ 3]  546         lda     DIR_STATE
   131B C9 0F         [ 2]  547         cmp     #0x0F
   131D F0 57         [ 4]  548         beq     NEXTSEQ                                 ; no directory
   131F A9 52         [ 2]  549         lda     #'R                                     ; find the next 'R' show
   1321 85 4A         [ 3]  550         sta     DIR_TYPE
   1323 A6 44         [ 3]  551         ldx     DIRIDX_R
   1325 20 B7 14      [ 6]  552         jsr     FINDTYPE
   1328 86 44         [ 3]  553         stx     DIRIDX_R
   132A A9 A0         [ 2]  554         lda     #0xA0                                   ; PROG and NEXT lights on, others off
   132C 8D 02 02      [ 4]  555         sta     U18_PORTB
   132F 20 C7 14      [ 6]  556         jsr     SEEKTRK                                 ; seek to it
   1332 20 2C 15      [ 6]  557         jsr     CUETRK                                  ; play until data carrier, then stop
   1335                     558 L1335:
   1335 20 39 19      [ 6]  559         jsr     AUPDATE
   1338 20 CD 16      [ 6]  560         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   133B A5 32         [ 3]  561         lda     UART_RESULT
   133D C9 02         [ 2]  562         cmp     #0x02                                   ; satellite waiting ("M2")?
   133F F0 04         [ 4]  563         beq     L1345
   1341 C9 01         [ 2]  564         cmp     #0x01                                   ; satellite playing ("M1")? keep waiting
   1343 F0 F0         [ 4]  565         beq     L1335
   1345                     566 L1345:
   1345 A9 00         [ 2]  567         lda     #0x00
   1347 85 31         [ 3]  568         sta     SAT_TURN                                ; satellite's turn next
   1349 20 3F 17      [ 6]  569         jsr     PLAYTRK                                 ; play the show
   134C                     570 ADVTRK:
   134C A5 56         [ 3]  571         lda     SEEK_TRK
   134E C5 70         [ 3]  572         cmp     DIR_TABLE                               ; last track?
   1350 B0 08         [ 4]  573         bcs     WRAPTRK
   1352 E6 56         [ 5]  574         inc     SEEK_TRK
   1354 20 D7 14      [ 6]  575         jsr     SEEKFWD                                 ; cue up the next track
   1357 4C 24 12      [ 3]  576         jmp     IDLE
                            577 ;
   135A                     578 WRAPTRK:
   135A A9 02         [ 2]  579         lda     #0x02                                   ; wrap to track 2
   135C 85 56         [ 3]  580         sta     SEEK_TRK
   135E 20 F0 14      [ 6]  581         jsr     SEEKREV                                 ; rewind to it
   1361 4C 24 12      [ 3]  582         jmp     IDLE
                            583 ;
   1364                     584 SKIPSHOW:
   1364 A5 49         [ 3]  585         lda     DIR_STATE
   1366 C9 0F         [ 2]  586         cmp     #0x0F
   1368 F0 32         [ 4]  587         beq     ADVSEQ
   136A 4C 4C 13      [ 3]  588         jmp     ADVTRK                                  ; SKIP: just move to the next track
                            589 ;
   136D                     590 SPECSHOW:
   136D A5 49         [ 3]  591         lda     DIR_STATE
   136F C9 0F         [ 2]  592         cmp     #0x0F
   1371 F0 58         [ 4]  593         beq     SPECSEQ
   1373 4C 61 14      [ 3]  594         jmp     SPECDIR
                            595 ;
   1376                     596 NEXTSEQ:
   1376 A9 A0         [ 2]  597         lda     #0xA0
   1378 8D 02 02      [ 4]  598         sta     U18_PORTB                               ; PROG and NEXT lights on, others off
   137B A5 57         [ 3]  599         lda     SEQ_TRK                                 ; next sequential show
   137D 85 56         [ 3]  600         sta     SEEK_TRK
   137F 20 C7 14      [ 6]  601         jsr     SEEKTRK                                 ; seek to it
   1382 20 2C 15      [ 6]  602         jsr     CUETRK                                  ; play until data carrier, then stop
   1385                     603 L1385:
   1385 20 39 19      [ 6]  604         jsr     AUPDATE
   1388 20 CD 16      [ 6]  605         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   138B A5 32         [ 3]  606         lda     UART_RESULT
   138D C9 02         [ 2]  607         cmp     #0x02                                   ; satellite waiting ("M2")?
   138F F0 04         [ 4]  608         beq     L1395
   1391 C9 01         [ 2]  609         cmp     #0x01                                   ; satellite playing ("M1")? keep waiting
   1393 F0 F0         [ 4]  610         beq     L1385
   1395                     611 L1395:
   1395 A9 00         [ 2]  612         lda     #0x00
   1397 85 31         [ 3]  613         sta     SAT_TURN                                ; satellite's turn next
   1399 20 3F 17      [ 6]  614         jsr     PLAYTRK                                 ; play the show
   139C                     615 ADVSEQ:
   139C A5 57         [ 3]  616         lda     SEQ_TRK
   139E C5 56         [ 3]  617         cmp     SEEK_TRK
   13A0 D0 21         [ 4]  618         bne     L13C3                                   ; played a special, not the next show
   13A2 E6 57         [ 5]  619         inc     SEQ_TRK
   13A4 A5 57         [ 3]  620         lda     SEQ_TRK
   13A6 C9 06         [ 2]  621         cmp     #0x06                                   ; tracks 6-11 are specials, skip them
   13A8 F0 14         [ 4]  622         beq     L13BE
   13AA C9 10         [ 2]  623         cmp     #0x10                                   ; tracks 16-21 are specials, skip them
   13AC F0 10         [ 4]  624         beq     L13BE
   13AE C9 1A         [ 2]  625         cmp     #0x1A                                   ; past track 25?
   13B0 D0 11         [ 4]  626         bne     L13C3
   13B2 A9 02         [ 2]  627         lda     #0x02                                   ; wrap to track 2
   13B4 85 57         [ 3]  628         sta     SEQ_TRK
   13B6 A9 02         [ 2]  629         lda     #0x02
   13B8 8D 80 02      [ 4]  630         sta     U19_PORTA                               ; turn on RESET light
   13BB 4C 11 12      [ 3]  631         jmp     READY
                            632 ;
   13BE                     633 L13BE:
   13BE 18            [ 2]  634         clc
   13BF 69 06         [ 2]  635         adc     #0x06
   13C1 85 57         [ 3]  636         sta     SEQ_TRK
   13C3                     637 L13C3:
   13C3 E6 56         [ 5]  638         inc     SEEK_TRK
   13C5 20 D7 14      [ 6]  639         jsr     SEEKFWD                                 ; cue up the next track
   13C8 4C 24 12      [ 3]  640         jmp     IDLE
                            641 ;
                            642 ;       Special selected, no directory: fixed track numbers
                            643 ;
   13CB                     644 SPECSEQ:
   13CB AD 02 02      [ 4]  645         lda     U18_PORTB
   13CE 85 5C         [ 3]  646         sta     LAMP_SAVE                               ; remember the lights
   13D0 29 0F         [ 2]  647         and     #0x0F
   13D2 85 5D         [ 3]  648         sta     LAMP_BLINK                              ; selected special light(s)
   13D4 6A            [ 2]  649         ror     a
   13D5 90 04         [ 4]  650         bcc     L13DB                                   ; not CHEER
   13D7 A9 09         [ 2]  651         lda     #0x09                                   ; CHEER = track 9
   13D9 D0 1F         [ 4]  652         bne     L13FA
   13DB                     653 L13DB:
   13DB 6A            [ 2]  654         ror     a
   13DC 90 13         [ 4]  655         bcc     L13F1                                   ; not B'DAY
   13DE 18            [ 2]  656         clc
   13DF A9 06         [ 2]  657         lda     #0x06                                   ; B'DAY = tracks 6,7,8 in rotation
   13E1 65 58         [ 3]  658         adc     BDAY_CTR
   13E3 E6 58         [ 5]  659         inc     BDAY_CTR
   13E5 A6 58         [ 3]  660         ldx     BDAY_CTR
   13E7 E0 03         [ 2]  661         cpx     #0x03
   13E9 90 0F         [ 4]  662         bcc     L13FA
   13EB A2 00         [ 2]  663         ldx     #0x00
   13ED 86 58         [ 3]  664         stx     BDAY_CTR
   13EF F0 09         [ 4]  665         beq     L13FA
   13F1                     666 L13F1:
   13F1 6A            [ 2]  667         ror     a
   13F2 90 04         [ 4]  668         bcc     L13F8                                   ; not INTRO
   13F4 A9 0B         [ 2]  669         lda     #0x0B                                   ; INTRO = track 11
   13F6 D0 02         [ 4]  670         bne     L13FA
   13F8                     671 L13F8:
   13F8 A9 0A         [ 2]  672         lda     #0x0A                                   ; SPEC = track 10
   13FA                     673 L13FA:
   13FA A6 57         [ 3]  674         ldx     SEQ_TRK
   13FC E0 0E         [ 2]  675         cpx     #0x0E                                   ; in the second half of the tape?
   13FE 90 03         [ 4]  676         bcc     L1403
   1400 18            [ 2]  677         clc
   1401 69 0A         [ 2]  678         adc     #0x0A                                   ; use tracks 16-21 instead
   1403                     679 L1403:
   1403 85 56         [ 3]  680         sta     SEEK_TRK
                            681 ;
                            682 ;       Cue up the special, wait for its button to be pushed again
                            683 ;
   1405                     684 SPECCUE:
   1405 20 C7 14      [ 6]  685         jsr     SEEKTRK                                 ; seek to the selected track
   1408 20 2C 15      [ 6]  686         jsr     CUETRK                                  ; play until data carrier, then stop
   140B 20 AA 18      [ 6]  687         jsr     AUDIO_IDLE                              ; background audio on
   140E                     688 L140E:
   140E 20 39 19      [ 6]  689         jsr     AUPDATE
   1411 20 CD 16      [ 6]  690         jsr     UARTRECV                                ; listen to the satellite for 0.2s
   1414 A5 32         [ 3]  691         lda     UART_RESULT
   1416 C9 02         [ 2]  692         cmp     #0x02                                   ; satellite waiting ("M2")?
   1418 F0 04         [ 4]  693         beq     SPECWAIT
   141A C9 01         [ 2]  694         cmp     #0x01                                   ; satellite playing ("M1")? keep waiting
   141C F0 F0         [ 4]  695         beq     L140E
   141E                     696 SPECWAIT:
   141E A9 3C         [ 2]  697         lda     #0x3C                                   ; 60 x 10s = 10 minutes
   1420 85 53         [ 3]  698         sta     TIMER_10S                               ; start a 10 minute timeout
   1422                     699 L1422:
   1422 A9 FA         [ 2]  700         lda     #0xFA                                   ; 250ms
   1424 85 4C         [ 3]  701         sta     TIMER_1MS_B
   1426                     702 L1426:
   1426 20 A9 15      [ 6]  703         jsr     BTNSCAN                                 ; Wait for the selected button to be pushed again
   1429 A5 5A         [ 3]  704         lda     BTN_STATE
   142B D0 15         [ 4]  705         bne     SPECBTN                                 ; button pushed
   142D A5 53         [ 3]  706         lda     TIMER_10S
   142F F0 22         [ 4]  707         beq     SPECABORT                               ; timed out, cancel
   1431 20 39 19      [ 6]  708         jsr     AUPDATE
   1434 A5 4C         [ 3]  709         lda     TIMER_1MS_B
   1436 D0 EE         [ 4]  710         bne     L1426
   1438 AD 02 02      [ 4]  711         lda     U18_PORTB
   143B 45 5D         [ 3]  712         eor     LAMP_BLINK                              ; blink the selected light(s)
   143D 8D 02 02      [ 4]  713         sta     U18_PORTB
   1440 D0 E0         [ 4]  714         bne     L1422                                   ; (always)
   1442                     715 SPECBTN:
   1442 20 39 19      [ 6]  716         jsr     AUPDATE
   1445 20 A9 15      [ 6]  717         jsr     BTNSCAN
   1448 A5 5A         [ 3]  718         lda     BTN_STATE
   144A D0 F6         [ 4]  719         bne     SPECBTN                                 ; wait for debounce to finish
   144C AD 02 02      [ 4]  720         lda     U18_PORTB
   144F C5 5C         [ 3]  721         cmp     LAMP_SAVE                               ; same lights as when selected?
   1451 F0 03         [ 4]  722         beq     SPECPLAY                                ; yes, play it
   1453                     723 SPECABORT:
   1453 4C 28 12      [ 3]  724         jmp     IDLE1S                                  ; no (PROG or another button), cancel
                            725 ;
   1456                     726 SPECPLAY:
   1456 20 3F 17      [ 6]  727         jsr     PLAYTRK                                 ; play the show
   1459 E6 56         [ 5]  728         inc     SEEK_TRK
   145B 20 D7 14      [ 6]  729         jsr     SEEKFWD                                 ; cue up the next track
   145E 4C 24 12      [ 3]  730         jmp     IDLE
                            731 ;
                            732 ;       Special selected, with directory
                            733 ;
   1461                     734 SPECDIR:
   1461 AD 02 02      [ 4]  735         lda     U18_PORTB
   1464 85 5C         [ 3]  736         sta     LAMP_SAVE                               ; remember the lights
   1466 29 0F         [ 2]  737         and     #0x0F
   1468 85 5D         [ 3]  738         sta     LAMP_BLINK                              ; selected special light(s)
   146A 6A            [ 2]  739         ror     a
   146B 90 03         [ 4]  740         bcc     L1470
   146D 4C 8D 14      [ 3]  741         jmp     SEL_CHEER                               ; CHEER
                            742 ;
   1470                     743 L1470:
   1470 6A            [ 2]  744         ror     a
   1471 90 03         [ 4]  745         bcc     L1476
   1473 4C 7F 14      [ 3]  746         jmp     SEL_BDAY                                ; B'DAY
                            747 ;
   1476                     748 L1476:
   1476 6A            [ 2]  749         ror     a
   1477 90 03         [ 4]  750         bcc     L147C
   1479 4C A9 14      [ 3]  751         jmp     SEL_INTRO                               ; INTRO
   147C                     752 L147C:
   147C 4C 9B 14      [ 3]  753         jmp     SEL_SPEC                                ; SPEC
                            754 ;
   147F                     755 SEL_BDAY:
   147F A9 42         [ 2]  756         lda     #'B                                     ; find the next 'B' (B'DAY) track
   1481 85 4A         [ 3]  757         sta     DIR_TYPE
   1483 A6 45         [ 3]  758         ldx     DIRIDX_B
   1485 20 B7 14      [ 6]  759         jsr     FINDTYPE
   1488 86 45         [ 3]  760         stx     DIRIDX_B
   148A 4C 05 14      [ 3]  761         jmp     SPECCUE
                            762 ;
   148D                     763 SEL_CHEER:
   148D A9 43         [ 2]  764         lda     #'C                                     ; find the next 'C' (CHEER) track
   148F 85 4A         [ 3]  765         sta     DIR_TYPE
   1491 A6 46         [ 3]  766         ldx     DIRIDX_C
   1493 20 B7 14      [ 6]  767         jsr     FINDTYPE
   1496 86 46         [ 3]  768         stx     DIRIDX_C
   1498 4C 05 14      [ 3]  769         jmp     SPECCUE
                            770 ;
   149B                     771 SEL_SPEC:
   149B A9 53         [ 2]  772         lda     #'S                                     ; find the next 'S' (SPEC) track
   149D 85 4A         [ 3]  773         sta     DIR_TYPE
   149F A6 47         [ 3]  774         ldx     DIRIDX_S
   14A1 20 B7 14      [ 6]  775         jsr     FINDTYPE
   14A4 86 47         [ 3]  776         stx     DIRIDX_S
   14A6 4C 05 14      [ 3]  777         jmp     SPECCUE
                            778 ;
   14A9                     779 SEL_INTRO:
   14A9 A9 49         [ 2]  780         lda     #'I                                     ; find the next 'I' (INTRO) track
   14AB 85 4A         [ 3]  781         sta     DIR_TYPE
   14AD A6 48         [ 3]  782         ldx     DIRIDX_I
   14AF 20 B7 14      [ 6]  783         jsr     FINDTYPE
   14B2 86 48         [ 3]  784         stx     DIRIDX_I
   14B4 4C 05 14      [ 3]  785         jmp     SPECCUE
                            786 ;
                            787 ;       Find the next directory entry of type DIR_TYPE after x
                            788 ;
   14B7                     789 FINDTYPE:
   14B7 E8            [ 2]  790         inx                                             ; next directory entry
   14B8 E0 1F         [ 2]  791         cpx     #0x1F                                   ; past entry 30?
   14BA D0 02         [ 4]  792         bne     L14BE
   14BC A2 02         [ 2]  793         ldx     #0x02                                   ; wrap to track 2
   14BE                     794 L14BE:
   14BE B5 70         [ 4]  795         lda     DIR_TABLE,x                             ; DIR_TABLE,x - note: x >= 0x10 reaches I/O space (0x80+)
   14C0 C5 4A         [ 3]  796         cmp     DIR_TYPE                                ; the type we want?
   14C2 D0 F3         [ 4]  797         bne     FINDTYPE
   14C4 86 56         [ 3]  798         stx     SEEK_TRK                                ; found, seek to it
   14C6 60            [ 6]  799         rts
                            800 ;
                            801 ;       Seek the tape to track SEEK_TRK
                            802 ;
   14C7                     803 SEEKTRK:
   14C7 A5 56         [ 3]  804         lda     SEEK_TRK                                ; A = seek track
   14C9 C5 55         [ 3]  805         cmp     TRACK_CTR
   14CB 90 06         [ 4]  806         bcc     L14D3                                   ; if seek track < last track, rewind
   14CD F0 03         [ 4]  807         beq     L14D2                                   ; if seek track = last track, return
   14CF 20 D7 14      [ 6]  808         jsr     SEEKFWD                                 ; if seek track > last track, ffwd
   14D2                     809 L14D2:
   14D2 60            [ 6]  810         rts
                            811 ;
   14D3                     812 L14D3:
   14D3 20 F0 14      [ 6]  813         jsr     SEEKREV
   14D6 60            [ 6]  814         rts
                            815 ;
   14D7                     816 SEEKFWD:
   14D7 A9 20         [ 2]  817         lda     #TAPEMODE_FFWD
   14D9 20 8C 15      [ 6]  818         jsr     TAPECMD                                 ; FFWD Tape
   14DC 20 64 15      [ 6]  819         jsr     WAITTONE                                ; wait for the next track marker
   14DF E6 55         [ 5]  820         inc     TRACK_CTR
   14E1 A5 55         [ 3]  821         lda     TRACK_CTR
   14E3 8D 82 02      [ 4]  822         sta     U19_PORTB                               ; show track number on CPU LEDs
   14E6 A5 56         [ 3]  823         lda     SEEK_TRK
   14E8 C5 55         [ 3]  824         cmp     TRACK_CTR
   14EA D0 EB         [ 4]  825         bne     SEEKFWD
   14EC 20 0B 15      [ 6]  826         jsr     ALIGNTRK                                ; back up to the start of the track
   14EF 60            [ 6]  827         rts
                            828 ;
   14F0                     829 SEEKREV:
   14F0 E6 55         [ 5]  830         inc     TRACK_CTR                               ; rewinding: the marker of the current track comes first
   14F2                     831 L14F2:
   14F2 A9 40         [ 2]  832         lda     #TAPEMODE_REWIND
   14F4 20 8C 15      [ 6]  833         jsr     TAPECMD                                 ; REWIND Tape
   14F7 20 64 15      [ 6]  834         jsr     WAITTONE                                ; wait for the previous track marker
   14FA C6 55         [ 5]  835         dec     TRACK_CTR
   14FC A5 55         [ 3]  836         lda     TRACK_CTR
   14FE 8D 82 02      [ 4]  837         sta     U19_PORTB                               ; show track number on CPU LEDs
   1501 A5 56         [ 3]  838         lda     SEEK_TRK
   1503 C5 55         [ 3]  839         cmp     TRACK_CTR
   1505 D0 EB         [ 4]  840         bne     L14F2
   1507 20 1E 15      [ 6]  841         jsr     ALIGNFWD                                ; forward to the start of the track
   150A 60            [ 6]  842         rts
                            843 ;
                            844 ;       Back up to the start of the track marker
                            845 ;
   150B                     846 ALIGNTRK:
   150B A9 40         [ 2]  847         lda     #TAPEMODE_REWIND
   150D 20 8C 15      [ 6]  848         jsr     TAPECMD                                 ; REWIND Tape
   1510 20 64 15      [ 6]  849         jsr     WAITTONE                                ; back over the track marker
   1513 A9 03         [ 2]  850         lda     #0x03                                   ; 0.3 secs
   1515 85 4F         [ 3]  851         sta     TIMER_100MS_A
   1517                     852 L1517:
   1517 20 39 19      [ 6]  853         jsr     AUPDATE
   151A A5 4F         [ 3]  854         lda     TIMER_100MS_A
   151C D0 F9         [ 4]  855         bne     L1517
   151E                     856 ALIGNFWD:
   151E A9 20         [ 2]  857         lda     #TAPEMODE_FFWD
   1520 20 8C 15      [ 6]  858         jsr     TAPECMD                                 ; FFWD Tape
   1523 20 64 15      [ 6]  859         jsr     WAITTONE                                ; forward to the track marker
   1526 A9 10         [ 2]  860         lda     #TAPEMODE_STOP
   1528 20 8C 15      [ 6]  861         jsr     TAPECMD                                 ; STOP Tape
   152B 60            [ 6]  862         rts
                            863 ;
                            864 ;       Cue the tape: play until data carrier, then stop
                            865 ;
   152C                     866 CUETRK:
   152C A5 6B         [ 3]  867         lda     CUE_STATE                               ; already cued?
   152E 30 33         [ 4]  868         bmi     L1563
   1530 A9 80         [ 2]  869         lda     #TAPEMODE_PLAY
   1532 20 8C 15      [ 6]  870         jsr     TAPECMD                                 ; PLAY Tape
   1535 A9 FA         [ 2]  871         lda     #0xFA                                   ; 250 msec
   1537 85 4B         [ 3]  872         sta     TIMER_1MS_A
   1539                     873 L1539:
   1539 20 39 19      [ 6]  874         jsr     AUPDATE
   153C A5 4B         [ 3]  875         lda     TIMER_1MS_A
   153E D0 F9         [ 4]  876         bne     L1539                                   ; wait 250 msec
   1540                     877 L1540:
   1540 20 39 19      [ 6]  878         jsr     AUPDATE
   1543 AD 02 03      [ 4]  879         lda     transport_periph$ddr_reg_b              ; wait for carrier
   1546 6A            [ 2]  880         ror     a
   1547 90 F7         [ 4]  881         bcc     L1540
   1549 A9 A0         [ 2]  882         lda     #0xA0                                   ; 160 msec
   154B 85 4B         [ 3]  883         sta     TIMER_1MS_A
   154D                     884 L154D:
   154D AD 02 03      [ 4]  885         lda     transport_periph$ddr_reg_b
   1550 6A            [ 2]  886         ror     a
   1551 90 E6         [ 4]  887         bcc     L1539                                   ; carrier lost, start over
   1553 20 39 19      [ 6]  888         jsr     AUPDATE
   1556 A5 4B         [ 3]  889         lda     TIMER_1MS_A
   1558 D0 F3         [ 4]  890         bne     L154D                                   ; until 160 msec of consecutive carrier
   155A A9 10         [ 2]  891         lda     #TAPEMODE_STOP
   155C 20 8C 15      [ 6]  892         jsr     TAPECMD                                 ; STOP tape at the start of the data
   155F A9 80         [ 2]  893         lda     #0x80
   1561 85 6B         [ 3]  894         sta     CUE_STATE                               ; cued
   1563                     895 L1563:
   1563 60            [ 6]  896         rts
                            897 ;
                            898 ;       Wait for a track marker tone during FFWD/REWIND
                            899 ;       (33 zero crossings, each within 20ms)
                            900 ;
   1564                     901 WAITTONE:
   1564 A5 55         [ 3]  902         lda     TRACK_CTR
   1566 8D 82 02      [ 4]  903         sta     U19_PORTB                               ; show track number on CPU LEDs
   1569                     904 L1569:
   1569 A9 00         [ 2]  905         lda     #0x00
   156B 85 59         [ 3]  906         sta     ZEROCROSS_CTR
   156D                     907 L156D:
   156D AD 02 03      [ 4]  908         lda     transport_periph$ddr_reg_b              ; clear CB1 (tone edge) flag
   1570 A9 14         [ 2]  909         lda     #0x14
   1572 85 4B         [ 3]  910         sta     TIMER_1MS_A                             ; set a 20ms timer
   1574 E6 59         [ 5]  911         inc     ZEROCROSS_CTR
   1576 A5 59         [ 3]  912         lda     ZEROCROSS_CTR
   1578 C9 21         [ 2]  913         cmp     #0x21                                   ; wait for 33 rising edges, each within 20ms window
   157A B0 0F         [ 4]  914         bcs     L158B                                   ; found, exit
   157C                     915 L157C:
   157C 20 39 19      [ 6]  916         jsr     AUPDATE                                 ; run animations
   157F A5 4B         [ 3]  917         lda     TIMER_1MS_A
   1581 F0 E6         [ 4]  918         beq     L1569                                   ; 20 msec without an edge, start over
   1583 AD 03 03      [ 4]  919         lda     transport_control_reg_b                 ; transport CB1 rising edge?
   1586 10 F4         [ 4]  920         bpl     L157C                                   ; if not, keep waiting
   1588 4C 6D 15      [ 3]  921         jmp     L156D                                   ; else count it
   158B                     922 L158B:
   158B 60            [ 6]  923         rts
                            924 ;
                            925 ;       Send Transport command for 0.250 sec
                            926 ;       (Unified)
                            927 ;
   158C                     928 TAPECMD:
   158C 8D 02 03      [ 4]  929         sta     transport_periph$ddr_reg_b              ; enable output line
   158F A9 FA         [ 2]  930         lda     #0xFA
   1591 85 4B         [ 3]  931         sta     TIMER_1MS_A
   1593                     932 L1593:
   1593 20 39 19      [ 6]  933         jsr     AUPDATE                                 ; run animations
   1596 A5 4B         [ 3]  934         lda     TIMER_1MS_A
   1598 D0 F9         [ 4]  935         bne     L1593
   159A AD 02 03      [ 4]  936         lda     transport_periph$ddr_reg_b
   159D 29 60         [ 2]  937         and     #TAPEMODE_REWIND | #TAPEMODE_FFWD       ; Is it a REWIND or FFWD?
   159F D0 07         [ 4]  938         bne     L15A8                                   ; Yes, go to exit
   15A1 A9 00         [ 2]  939         lda     #0x00                                   ; else unassert STOP or PLAY
   15A3 8D 02 03      [ 4]  940         sta     transport_periph$ddr_reg_b              ; and then exit
   15A6 85 6B         [ 3]  941         sta     CUE_STATE                               ; STOP/PLAY: tape is no longer cued
   15A8                     942 L15A8:
   15A8 60            [ 6]  943         rts
                            944 ;
                            945 ;       Read and debounce the buttons
                            946 ;
   15A9                     947 BTNSCAN:
   15A9 A5 5A         [ 3]  948         lda     BTN_STATE
   15AB D0 29         [ 4]  949         bne     L15D6                                   ; debounce in progress
   15AD AD 00 02      [ 4]  950         lda     U18_PORTA                               ; read buttons, active low
   15B0 49 FF         [ 2]  951         eor     #0xFF                                   ; now active high
   15B2 F0 21         [ 4]  952         beq     L15D5                                   ; nothing pushed, jump to exit
   15B4 85 5B         [ 3]  953         sta     BTN_NEW                                 ; buffer buttons (active high) in BTN_NEW
   15B6 10 09         [ 4]  954         bpl     L15C1                                   ; PROG not pushed, jump
   15B8 4D 02 02      [ 4]  955         eor     U18_PORTB                               ; PROG pushed: toggle the lights of all pushed buttons
   15BB 8D 02 02      [ 4]  956         sta     U18_PORTB
   15BE 4C CD 15      [ 3]  957         jmp     L15CD
                            958 ;
   15C1                     959 L15C1:
   15C1 AD 02 02      [ 4]  960         lda     U18_PORTB
   15C4 29 80         [ 2]  961         and     #0x80
   15C6 F0 0D         [ 4]  962         beq     L15D5                                   ; ignore other buttons unless the PROG light is on
   15C8 05 5B         [ 3]  963         ora     BTN_NEW                                 ; light the pushed buttons
   15CA 8D 02 02      [ 4]  964         sta     U18_PORTB
   15CD                     965 L15CD:
   15CD A9 80         [ 2]  966         lda     #0x80
   15CF 85 5A         [ 3]  967         sta     BTN_STATE                               ; debounce state 0x80: pushed
   15D1 A9 14         [ 2]  968         lda     #0x14                                   ; 20 msec
   15D3 85 4B         [ 3]  969         sta     TIMER_1MS_A
   15D5                     970 L15D5:
   15D5 60            [ 6]  971         rts
                            972 ;
   15D6                     973 L15D6:
   15D6 A5 5A         [ 3]  974         lda     BTN_STATE
   15D8 2A            [ 2]  975         rol     a
   15D9 90 09         [ 4]  976         bcc     L15E4                                   ; state 0x80?
   15DB A5 4B         [ 3]  977         lda     TIMER_1MS_A                             ; 20 msec yet?
   15DD D0 20         [ 4]  978         bne     L15FF
   15DF A9 40         [ 2]  979         lda     #0x40                                   ; state 0x40: wait for release
   15E1 85 5A         [ 3]  980         sta     BTN_STATE
   15E3 60            [ 6]  981         rts
                            982 ;
   15E4                     983 L15E4:
   15E4 2A            [ 2]  984         rol     a
   15E5 90 10         [ 4]  985         bcc     L15F7                                   ; state 0x40?
   15E7 AD 00 02      [ 4]  986         lda     U18_PORTA                               ; read buttons, active low
   15EA 49 FF         [ 2]  987         eor     #0xFF                                   ; now active high
   15EC D0 11         [ 4]  988         bne     L15FF                                   ; something pushed, exit
   15EE A9 20         [ 2]  989         lda     #0x20
   15F0 85 5A         [ 3]  990         sta     BTN_STATE                               ; state 0x20: released
   15F2 A9 14         [ 2]  991         lda     #0x14
   15F4 85 4B         [ 3]  992         sta     TIMER_1MS_A                             ; 20 msec
   15F6 60            [ 6]  993         rts
                            994 ;
   15F7                     995 L15F7:
   15F7 A5 4B         [ 3]  996         lda     TIMER_1MS_A                             ; state 0x20: 20 msec yet?
   15F9 D0 04         [ 4]  997         bne     L15FF
   15FB A9 00         [ 2]  998         lda     #0x00
   15FD 85 5A         [ 3]  999         sta     BTN_STATE                               ; state 0: done
   15FF                    1000 L15FF:
   15FF 60            [ 6] 1001         rts
                           1002 ;
                           1003 ;        Do AGC Mic Logic
                           1004 ;
   1600                    1005 AGCUPD:
   1600 AD 80 02      [ 4] 1006         lda     U19_PORTA                               ; read AGC knob
   1603 49 FF         [ 2] 1007         eor     #0xFF                                   ; invert the bits
   1605 4A            [ 2] 1008         lsr     a                                       ; get into lower nibble
   1606 4A            [ 2] 1009         lsr     a
   1607 4A            [ 2] 1010         lsr     a
   1608 4A            [ 2] 1011         lsr     a
   1609 18            [ 2] 1012         clc
   160A 65 5E         [ 3] 1013         adc     AGC_LEVEL                               ; add audio level to it
   160C AA            [ 2] 1014         tax
   160D BD 88 16      [ 5] 1015         lda     AGCTABLE,x                              ; and get the table value
   1610 85 62         [ 3] 1016         sta     AGC_GAIN                                ; store this value in AGC_GAIN
   1612 A5 4D         [ 3] 1017         lda     TIMER_1MS_C                             ; 10ms timer expired?
   1614 D0 16         [ 4] 1018         bne     $26                                     ; no, just update CPU Leds
   1616 A9 0A         [ 2] 1019         lda     #0x0A
   1618 85 4D         [ 3] 1020         sta     TIMER_1MS_C                             ; restart 10ms timer
   161A A5 62         [ 3] 1021         lda     AGC_GAIN                                ; every 10ms, adjust gain by 1 if needed
   161C CD 82 03      [ 4] 1022         cmp     audio_periph$ddr_reg_b                  ; compare with current value
   161F 90 08         [ 4] 1023         bcc     $25
   1621 F0 09         [ 4] 1024         beq     $26
   1623 EE 82 03      [ 6] 1025         inc     audio_periph$ddr_reg_b                  ; increase value
   1626 4C 2C 16      [ 3] 1026         jmp     $26
                           1027 ;
   1629                    1028 $25:
   1629 CE 82 03      [ 6] 1029         dec     audio_periph$ddr_reg_b                  ; decrease value
   162C                    1030 $26:
   162C AD 82 03      [ 4] 1031         lda     audio_periph$ddr_reg_b                  ; update CPU leds with value
   162F 8D 82 02      [ 4] 1032         sta     U19_PORTB
   1632 60            [ 6] 1033         rts
                           1034 ;
                           1035 ;       Measure the AGC mic level in the background
                           1036 ;       Average of 8 samples, 1 per second, averaged with the previous level
                           1037 ;
   1633                    1038 AGCMICRD:
   1633 A5 63         [ 3] 1039         lda     AGC_STATE                               ; measurement started?
   1635 D0 15         [ 4] 1040         bne     L164C
   1637 A9 7F         [ 2] 1041         lda     #0x7F
   1639 85 63         [ 3] 1042         sta     AGC_STATE                               ; start: measuring
   163B 20 B5 18      [ 6] 1043         jsr     AUDIO_OFF                               ; audio off while measuring
   163E A9 0A         [ 2] 1044         lda     #0x0A
   1640 85 51         [ 3] 1045         sta     TIMER_100MS_C                           ; 1 second per sample
   1642 A5 5E         [ 3] 1046         lda     AGC_LEVEL
   1644 85 5F         [ 3] 1047         sta     AGC_LAST                                ; keep the previous level
   1646 A9 00         [ 2] 1048         lda     #0x00
   1648 85 61         [ 3] 1049         sta     AGC_ACCUM                               ; init agc accumulator
   164A 85 60         [ 3] 1050         sta     AGC_SAMPLES                             ; init agc sample counter
   164C                    1051 L164C:
   164C A5 51         [ 3] 1052         lda     TIMER_100MS_C
   164E D0 1C         [ 4] 1053         bne     L166C                                   ; 1 second yet?
   1650 A9 0A         [ 2] 1054         lda     #0x0A
   1652 85 51         [ 3] 1055         sta     TIMER_100MS_C
   1654 A5 60         [ 3] 1056         lda     AGC_SAMPLES
   1656 C9 08         [ 2] 1057         cmp     #0x08                                   ; 8 samples?
   1658 F0 13         [ 4] 1058         beq     $27                                     ; yes - jump to final calculation
   165A E6 60         [ 5] 1059         inc     AGC_SAMPLES                             ; increment the sample counter
   165C A2 09         [ 2] 1060         ldx     #0x09
   165E 38            [ 2] 1061         sec
   165F AD 80 03      [ 4] 1062         lda     audio_periph$ddr_reg_a                  ; read the agc mic level
   1662                    1063 L1662:                                                  ; read the most significant high bit
   1662 2A            [ 2] 1064         rol     a
   1663 CA            [ 2] 1065         dex
   1664 90 FC         [ 4] 1066         bcc     L1662
   1666 18            [ 2] 1067         clc
   1667 8A            [ 2] 1068         txa                                             ; 8=high bit7, 0=no high bits
   1668 65 61         [ 3] 1069         adc     AGC_ACCUM                               ; add it into AGC_ACCUM (do this 8 times)
   166A 85 61         [ 3] 1070         sta     AGC_ACCUM
   166C                    1071 L166C:
   166C 60            [ 6] 1072         rts
                           1073 ;
   166D                    1074 $27:
   166D 46 61         [ 5] 1075         lsr     AGC_ACCUM                               ; divide by 8 (average of 8 samples)
   166F 46 61         [ 5] 1076         lsr     AGC_ACCUM
   1671 46 61         [ 5] 1077         lsr     AGC_ACCUM
   1673 A5 61         [ 3] 1078         lda     AGC_ACCUM
   1675 18            [ 2] 1079         clc
   1676 65 5F         [ 3] 1080         adc     AGC_LAST
   1678 4A            [ 2] 1081         lsr     a                                       ; average with the previous level
   1679 85 5E         [ 3] 1082         sta     AGC_LEVEL                               ; store agc value in AGC_LEVEL
   167B A9 00         [ 2] 1083         lda     #0x00
   167D 85 61         [ 3] 1084         sta     AGC_ACCUM
   167F 85 60         [ 3] 1085         sta     AGC_SAMPLES
   1681 A9 FF         [ 2] 1086         lda     #0xFF
   1683 85 63         [ 3] 1087         sta     AGC_STATE                               ; measurement done
   1685 4C AA 18      [ 3] 1088         jmp     AUDIO_IDLE                              ; background audio back on
                           1089 ;
                           1090 ;   AGC table
                           1091 ;
   1688                    1092 AGCTABLE:
   1688 03 04 06 08        1093         .db     0x03, 0x04, 0x06, 0x08
   168C 10 16 20 2D        1094         .db     0x10, 0x16, 0x20, 0x2D
   1690 40 5A 80 BF        1095         .db     0x40, 0x5A, 0x80, 0xBF
   1694 FF FF FF FF        1096         .db     0xFF, 0xFF, 0xFF, 0xFF
   1698 FF                 1097         .db     0xFF
                           1098 ;
                           1099 ;       Init boards
                           1100 ;
   1699                    1101 INITBRDS:
   1699 A2 00         [ 2] 1102         ldx     #0x00
   169B                    1103 NEXTBRD:
   169B A9 30         [ 2] 1104         lda     #0x30
   169D 95 81         [ 4] 1105         sta     board_1_control_reg_a,x                 ; boardX CA2 low, DDR select
   169F 95 83         [ 4] 1106         sta     board_1_control_reg_b,x                 ; boardX CB2 low, DDR select
   16A1 A9 FF         [ 2] 1107         lda     #0xFF
   16A3 95 80         [ 4] 1108         sta     board_1_periph$ddr_reg_a,x              ; all A pins to outputs
   16A5 95 82         [ 4] 1109         sta     board_1_periph$ddr_reg_b,x              ; all B pins to outputs
   16A7 A9 34         [ 2] 1110         lda     #0x34
   16A9 95 81         [ 4] 1111         sta     board_1_control_reg_a,x                 ; A peripheral selected
   16AB 95 83         [ 4] 1112         sta     board_1_control_reg_b,x                 ; B peripheral selected
   16AD A9 00         [ 2] 1113         lda     #0x00
   16AF 95 80         [ 4] 1114         sta     board_1_periph$ddr_reg_a,x              ; A solenoids off
   16B1 95 82         [ 4] 1115         sta     board_1_periph$ddr_reg_b,x              ; B solenoids off
   16B3 E8            [ 2] 1116         inx
   16B4 E8            [ 2] 1117         inx
   16B5 E8            [ 2] 1118         inx
   16B6 E8            [ 2] 1119         inx
   16B7 E0 20         [ 2] 1120         cpx     #0x20                                   ; do for boards 1-8
   16B9 90 E0         [ 4] 1121         bcc     NEXTBRD
   16BB A9 24         [ 2] 1122         lda     #0x24
   16BD 85 64         [ 3] 1123         sta     CURR_CHANNEL                            ; no channel selected (0x24 is ignored)
   16BF A9 00         [ 2] 1124         lda     #0x00
   16C1 85 67         [ 3] 1125         sta     CURR_PORT+1                             ; high byte of the port pointer
   16C3 85 69         [ 3] 1126         sta     BLINK_5B                                ; clear the board 5B shadow
   16C5 85 6A         [ 3] 1127         sta     PULSE_6A                                ; clear the board 6A shadow
   16C7 AD 00 03      [ 4] 1128         lda     transport_periph$ddr_reg_a              ; Clear Transport Byte flag
   16CA A0 00         [ 2] 1129         ldy     #0x00
   16CC 60            [ 6] 1130         rts
                           1131 ;
                           1132 ;       Listen to the satellite for 0.2s: UART_RESULT = 1 for "M1", 2 for "M2"
                           1133 ;
   16CD                    1134 UARTRECV:
   16CD A9 00         [ 2] 1135         lda     #0x00
   16CF 85 33         [ 3] 1136         sta     UART_RBYTE                              ; clear UART receive state
   16D1 A9 02         [ 2] 1137         lda     #0x02
   16D3 85 4F         [ 3] 1138         sta     TIMER_100MS_A                           ; listen for 0.2 secs
   16D5                    1139 L16D5:
   16D5 AD 02 01      [ 4] 1140         lda     UART_02                                 ; read 6850 status
   16D8 29 05         [ 2] 1141         and     #0x05                                   ; status: bit 0 = RDRF (rcv data), bit 2 = DCD
   16DA F0 1F         [ 4] 1142         beq     L16FB
   16DC A5 33         [ 3] 1143         lda     UART_RBYTE
   16DE D0 0C         [ 4] 1144         bne     L16EC
   16E0 AD 01 01      [ 4] 1145         lda     UART_01
   16E3 C9 4D         [ 2] 1146         cmp     #'M                                     ; 'M' - 1st byte of a status?
   16E5 D0 14         [ 4] 1147         bne     L16FB
   16E7 E6 33         [ 5] 1148         inc     UART_RBYTE
   16E9 4C FB 16      [ 3] 1149         jmp     L16FB
                           1150 ;
   16EC                    1151 L16EC:
   16EC A9 00         [ 2] 1152         lda     #0x00
   16EE 85 33         [ 3] 1153         sta     UART_RBYTE
   16F0 AD 01 01      [ 4] 1154         lda     UART_01
   16F3 C9 31         [ 2] 1155         cmp     #'1                                     ; '1' - "M1" = satellite playing
   16F5 F0 10         [ 4] 1156         beq     L1707
   16F7 C9 32         [ 2] 1157         cmp     #'2                                     ; '2' - "M2" = satellite waiting
   16F9 F0 10         [ 4] 1158         beq     L170B
   16FB                    1159 L16FB:
   16FB 20 39 19      [ 6] 1160         jsr     AUPDATE                                 ; run animations
   16FE A5 4F         [ 3] 1161         lda     TIMER_100MS_A
   1700 D0 D3         [ 4] 1162         bne     L16D5
   1702 A9 00         [ 2] 1163         lda     #0x00                                   ; no status received
   1704                    1164 L1704:
   1704 85 32         [ 3] 1165         sta     UART_RESULT                             ; UART_RESULT = 0, 1 or 2
   1706 60            [ 6] 1166         rts
                           1167 ;
   1707                    1168 L1707:
   1707 A9 01         [ 2] 1169         lda     #0x01
   1709 D0 F9         [ 4] 1170         bne     L1704
   170B                    1171 L170B:
   170B A9 02         [ 2] 1172         lda     #0x02
   170D D0 F5         [ 4] 1173         bne     L1704
                           1174 ;
                           1175 ;       Send "S" + A to the satellite, 4 times
                           1176 ;
   170F                    1177 UARTSEND:
   170F 48            [ 3] 1178         pha
   1710 A9 02         [ 2] 1179         lda     #0x02
   1712 85 4F         [ 3] 1180         sta     TIMER_100MS_A                           ; 0.2s timeout
   1714 A9 04         [ 2] 1181         lda     #0x04
   1716 85 30         [ 3] 1182         sta     UART_CNT                                ; send 4 times
   1718 68            [ 4] 1183         pla
   1719                    1184 L1719:
   1719 48            [ 3] 1185         pha
   171A 20 39 19      [ 6] 1186         jsr     AUPDATE                                 ; run animations
   171D A9 53         [ 2] 1187         lda     #'S
   171F 20 2B 17      [ 6] 1188         jsr     UARTPUTC
   1722 68            [ 4] 1189         pla
   1723 20 2B 17      [ 6] 1190         jsr     UARTPUTC                                ; then the parameter
   1726 C6 30         [ 5] 1191         dec     UART_CNT
   1728 D0 EF         [ 4] 1192         bne     L1719
   172A 60            [ 6] 1193         rts
                           1194 ;
   172B                    1195 UARTPUTC:
   172B 48            [ 3] 1196         pha
   172C                    1197 L172C:
   172C 20 39 19      [ 6] 1198         jsr     AUPDATE                                 ; run animations
   172F A5 4F         [ 3] 1199         lda     TIMER_100MS_A
   1731 F0 07         [ 4] 1200         beq     L173A                                   ; timed out, send anyway
   1733 AD 02 01      [ 4] 1201         lda     UART_02                                 ; read 6850 status
   1736 29 02         [ 2] 1202         and     #0x02                                   ; status bit 1 = TDRE (transmit data register empty)
   1738 F0 F2         [ 4] 1203         beq     L172C
   173A                    1204 L173A:
   173A 68            [ 4] 1205         pla
   173B 8D 01 01      [ 4] 1206         sta     UART_01                                 ; send it
   173E 60            [ 6] 1207         rts
                           1208 ;
                           1209 ;       Play a show
                           1210 ;
   173F                    1211 PLAYTRK:
   173F A9 80         [ 2] 1212         lda     #TAPEMODE_PLAY
   1741 20 8C 15      [ 6] 1213         jsr     TAPECMD                                 ; PLAY tape
   1744 20 8C 15      [ 6] 1214         jsr     TAPECMD                                 ; PLAY tape
   1747                    1215 L1747:
   1747 AD 01 03      [ 4] 1216         lda     transport_control_reg_a                 ; Wait for '$' (0x24), the track header
   174A 0A            [ 2] 1217         asl     a
   174B 90 FA         [ 4] 1218         bcc     L1747
   174D AD 00 03      [ 4] 1219         lda     transport_periph$ddr_reg_a              ; Read Transport Byte
   1750 29 7F         [ 2] 1220         and     #0x7F
   1752 C9 24         [ 2] 1221         cmp     #'$
   1754 D0 F1         [ 4] 1222         bne     L1747
   1756                    1223 L1756:
   1756 AD 01 03      [ 4] 1224         lda     transport_control_reg_a                 ; eat any additional '$' received
   1759 0A            [ 2] 1225         asl     a
   175A 90 FA         [ 4] 1226         bcc     L1756
   175C AD 00 03      [ 4] 1227         lda     transport_periph$ddr_reg_a              ; Read Transport Byte
   175F 29 7F         [ 2] 1228         and     #0x7F
   1761 C9 24         [ 2] 1229         cmp     #'$
   1763 F0 F1         [ 4] 1230         beq     L1756
   1765 29 3F         [ 2] 1231         and     #0x3F                                   ; ('A'-'Z')(0x41-0x5A) -> (0x01-0x1A)(1-26)
   1767 C5 56         [ 3] 1232         cmp     SEEK_TRK                                ; is it the track we want?
   1769 F0 03         [ 4] 1233         beq     STARTSHOW
   176B 4C 66 10      [ 3] 1234         jmp     RESET                                   ; no, start over
                           1235 ;
   176E                    1236 STARTSHOW:
   176E 20 99 16      [ 6] 1237         jsr     INITBRDS                                ; init the boards
   1771 20 9F 18      [ 6] 1238         jsr     AUDIO_SHOW                              ; tape audio on
   1774 A9 41         [ 2] 1239         lda     #0x41
   1776 85 92         [ 3] 1240         sta     board_5_periph$ddr_reg_b                ; board 5 PB6+PB0 on (show running)
   1778                    1241 PLAYLOOP:
   1778 AD 01 03      [ 4] 1242         lda     transport_control_reg_a                 ; Wait for Transport Byte
   177B 0A            [ 2] 1243         asl     a
   177C 90 11         [ 4] 1244         bcc     L178F
   177E AD 00 03      [ 4] 1245         lda     transport_periph$ddr_reg_a              ; Read Transport Byte
   1781 29 7F         [ 2] 1246         and     #0x7F
   1783 85 65         [ 3] 1247         sta     TAPE_BYTE                               ; store byte in TAPE_BYTE
   1785 C9 22         [ 2] 1248         cmp     #0x22
   1787 90 EF         [ 4] 1249         bcc     PLAYLOOP                                ; ignore if < 0x22
   1789 C9 40         [ 2] 1250         cmp     #0x40
   178B B0 05         [ 4] 1251         bcs     CMDDISP                                 ; jump if >= 0x40
   178D 85 64         [ 3] 1252         sta     CURR_CHANNEL                            ; it is a new channel (0x22-0x3F)
   178F                    1253 L178F:
   178F 4C 1A 18      [ 3] 1254         jmp     PLAYCHK                                 ; check for 1ms tick
                           1255 ;
                           1256 ;       Command letter received - call the handler for the current channel
                           1257 ;
   1792                    1258 CMDDISP:
   1792 A5 64         [ 3] 1259         lda     CURR_CHANNEL                            ; command letter (0x40-0x7F): use the current channel
   1794 29 7E         [ 2] 1260         and     #0x7E
   1796 38            [ 2] 1261         sec
   1797 E9 22         [ 2] 1262         sbc     #0x22
   1799 AA            [ 2] 1263         tax                                             ; x = (CURR_CHANNEL & 0x7E) - 0x22
   179A BD 93 1D      [ 5] 1264         lda     CHNLTBL,x                               ; look up its handler
   179D 85 6C         [ 3] 1265         sta     CHNL_VEC
   179F BD 94 1D      [ 5] 1266         lda     CHNLTBL+1,x
   17A2 85 6D         [ 3] 1267         sta     CHNL_VEC+1
   17A4 20 AA 17      [ 6] 1268         jsr     CHNLJMP                                 ; call the channel handler
   17A7 4C 78 17      [ 3] 1269         jmp     PLAYLOOP
   17AA                    1270 CHNLJMP:
   17AA 6C 6C 00      [ 5] 1271         jmp     [CHNL_VEC]                              ; INFO: indirect jump
                           1272 ;
                           1273 ;       Process the command letter in TAPE_BYTE for the channel in CURR_CHANNEL
                           1274 ;       (or, at PROCCMDA, for the channel row in A)
                           1275 ;       Looks the letter up in the channel's 8 CMDTBL entries to get a bit,
                           1276 ;       then sets/clears that bit at [CURR_PORT] per CURR_CHANNEL bit 0
                           1277 ;       Returns carry set if found, carry clear if not
                           1278 ;       Handles 0x26/0x27, 0x32/0x33, 0x3E/0x3F
                           1279 ;
   17AD                    1280 PROCCMD:
   17AD A5 64         [ 3] 1281         lda     CURR_CHANNEL                            ; read the current channel byte
   17AF                    1282 PROCCMDA:
   17AF 38            [ 2] 1283         sec
   17B0 E9 26         [ 2] 1284         sbc     #0x26                                   ; row = (channel - 0x26) / 2
   17B2 4A            [ 2] 1285         lsr     a
   17B3 A8            [ 2] 1286         tay                                             ; y = row
   17B4 B9 B2 1D      [ 5] 1287         lda     PORTTBL,y
   17B7 85 66         [ 3] 1288         sta     CURR_PORT                               ; port address for this row, from PORTTBL
   17B9 98            [ 2] 1289         tya
   17BA 0A            [ 2] 1290         asl     a
   17BB 0A            [ 2] 1291         asl     a
   17BC 0A            [ 2] 1292         asl     a
   17BD A8            [ 2] 1293         tay                                             ; y = row * 8 (offset into CMDTBL)
   17BE A9 01         [ 2] 1294         lda     #0x01
   17C0 85 68         [ 3] 1295         sta     SOL_MASK                                ; start with bit 0 in SOL_MASK
   17C2 A5 65         [ 3] 1296         lda     TAPE_BYTE                               ; get the command letter
   17C4                    1297 L17C4:
   17C4 D9 04 1E      [ 5] 1298         cmp     CMDTBL,y                                ; find it in this channel's 8 letters
   17C7 F0 07         [ 4] 1299         beq     SETSOL
   17C9 C8            [ 2] 1300         iny
   17CA 06 68         [ 5] 1301         asl     SOL_MASK                                ; now SOL_MASK has the right bit
   17CC 90 F6         [ 4] 1302         bcc     L17C4
   17CE 18            [ 2] 1303         clc                                             ; code not found, return
   17CF 60            [ 6] 1304         rts
                           1305 ;
   17D0                    1306 SETSOL:
   17D0 A0 00         [ 2] 1307         ldy     #0x00                                   ; code found
   17D2 A5 64         [ 3] 1308         lda     CURR_CHANNEL                            ; channel byte
   17D4 4A            [ 2] 1309         lsr     a                                       ; get bottom bit on/off into carry
   17D5 A5 68         [ 3] 1310         lda     SOL_MASK                                ; get bitmask
   17D7 B0 08         [ 4] 1311         bcs     L17E1                                   ; if on, jump ahead
   17D9 49 FF         [ 2] 1312         eor     #0xFF
   17DB 31 66         [ 6] 1313         and     [CURR_PORT],y                           ; off: clear the bit
   17DD                    1314 L17DD:
   17DD 91 66         [ 6] 1315         sta     [CURR_PORT],y                           ; set bit in [CURR_PORT]
   17DF 38            [ 2] 1316         sec                                             ; code found
   17E0 60            [ 6] 1317         rts
                           1318 ;
   17E1                    1319 L17E1:
   17E1 11 66         [ 6] 1320         ora     [CURR_PORT],y                           ; on: set the bit
   17E3 4C DD 17      [ 3] 1321         jmp     L17DD
                           1322 ;
                           1323 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x28 (board 6B)
                           1324 ;
   17E6                    1325 CHNL_3A:
   17E6 20 AD 17      [ 6] 1326         jsr     PROCCMD
   17E9 90 01         [ 4] 1327         bcc     L17EC
   17EB 60            [ 6] 1328         rts
                           1329 ;
   17EC                    1330 L17EC:
   17EC A9 28         [ 2] 1331         lda     #0x28
   17EE 4C AF 17      [ 3] 1332         jmp     PROCCMDA
                           1333 ;
                           1334 ;       Channel 0x22/0x23 - extended codes, one bit each
                           1335 ;
   17F1                    1336 CHNL_22:
   17F1 A5 65         [ 3] 1337         lda     TAPE_BYTE
   17F3 C9 40         [ 2] 1338         cmp     #0x40
   17F5 90 16         [ 4] 1339         bcc     L180D                                   ; < 0x40, ignore
   17F7 C9 60         [ 2] 1340         cmp     #0x60
   17F9 B0 12         [ 4] 1341         bcs     L180D                                   ; >= 0x60, ignore
   17FB 38            [ 2] 1342         sec
   17FC E9 40         [ 2] 1343         sbc     #0x40                                   ; range is 0x00 to 0x1f now
   17FE 0A            [ 2] 1344         asl     a
   17FF A8            [ 2] 1345         tay
   1800 B9 C2 1D      [ 5] 1346         lda     EXTTBL,y                                ; port address from EXTTBL
   1803 85 66         [ 3] 1347         sta     CURR_PORT
   1805 B9 C3 1D      [ 5] 1348         lda     EXTTBL+1,y                              ; bit mask from EXTTBL
   1808 85 68         [ 3] 1349         sta     SOL_MASK
   180A 4C D0 17      [ 3] 1350         jmp     SETSOL                                  ; set or clear it
   180D                    1351 L180D:
   180D 60            [ 6] 1352         rts
                           1353 ;
                           1354 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x30 (board 5B flash)
                           1355 ;
   180E                    1356 CHNL_2A:
   180E 20 AD 17      [ 6] 1357         jsr     PROCCMD
   1811 B0 05         [ 4] 1358         bcs     L1818
   1813 A9 30         [ 2] 1359         lda     #0x30
   1815 20 AF 17      [ 6] 1360         jsr     PROCCMDA
   1818                    1361 L1818:
   1818 60            [ 6] 1362         rts
                           1363 ;
   1819                    1364 CHNL_38:
   1819 60            [ 6] 1365         rts
                           1366 ;
                           1367 ;       Housekeeping during the show (every 1ms tick)
                           1368 ;
   181A                    1369 PLAYCHK:
   181A AD 05 02      [ 4] 1370         lda     U18_edge_detect_control_DI_pos          ; 6532 interrupt flags: bit 7 = timer
   181D 30 03         [ 4] 1371         bmi     PLAYTICK                                ; polled-timer leftover, see notes
   181F 4C 78 17      [ 3] 1372         jmp     PLAYLOOP
                           1373 ;
   1822                    1374 PLAYTICK:
   1822 20 00 16      [ 6] 1375         jsr     AGCUPD
   1825 AD 02 03      [ 4] 1376         lda     transport_periph$ddr_reg_b
   1828 4A            [ 2] 1377         lsr     a                                       ; carrier (PB0)?
   1829 90 04         [ 4] 1378         bcc     L182F
   182B A9 06         [ 2] 1379         lda     #0x06
   182D 85 4B         [ 3] 1380         sta     TIMER_1MS_A                             ; carrier: restart 6 msec timeout
   182F                    1381 L182F:
   182F A5 4B         [ 3] 1382         lda     TIMER_1MS_A
   1831 F0 07         [ 4] 1383         beq     ENDSHOW                                 ; carrier lost: show is over
   1833 AD 00 02      [ 4] 1384         lda     U18_PORTA                               ; read buttons, active low
   1836 29 40         [ 2] 1385         and     #0x40                                   ; SKIP button pushed?
   1838 D0 0E         [ 4] 1386         bne     PULSE6A                                 ; if not, jump ahead
   183A                    1387 ENDSHOW:
   183A 20 99 16      [ 6] 1388         jsr     INITBRDS                                ; End of show: init the boards
   183D 20 FC 18      [ 6] 1389         jsr     AUTOINIT                                ; restart animations
   1840 20 B5 18      [ 6] 1390         jsr     AUDIO_OFF                               ; audio off
   1843 A9 00         [ 2] 1391         lda     #0x00
   1845 85 63         [ 3] 1392         sta     AGC_STATE                               ; measure the mic again
   1847 60            [ 6] 1393         rts
                           1394 ;
                           1395 ;       Pulse board 6A bit 2: 17ms on / 43ms off, 10s max
                           1396 ;
   1848                    1397 PULSE6A:
   1848 A5 6A         [ 3] 1398         lda     PULSE_6A
   184A AA            [ 2] 1399         tax
   184B 29 04         [ 2] 1400         and     #0x04                                   ; bit 2 commanded on?
   184D F0 10         [ 4] 1401         beq     L185F
   184F A5 4C         [ 3] 1402         lda     TIMER_1MS_B
   1851 C9 2B         [ 2] 1403         cmp     #0x2B                                   ; first 17 ms of the period: leave it
   1853 B0 15         [ 4] 1404         bcs     L186A
   1855 C9 00         [ 2] 1405         cmp     #0x00                                   ; end of 60 ms period: restart
   1857 F0 0A         [ 4] 1406         beq     L1863
   1859 8A            [ 2] 1407         txa                                             ; rest of the period: bit 2 off
   185A 29 FB         [ 2] 1408         and     #0xFB
   185C 4C 68 18      [ 3] 1409         jmp     L1868
                           1410 ;
   185F                    1411 L185F:
   185F A9 64         [ 2] 1412         lda     #0x64                                   ; bit 2 off: re-arm the 10 s limit
   1861 85 4F         [ 3] 1413         sta     TIMER_100MS_A
   1863                    1414 L1863:
   1863 A9 3C         [ 2] 1415         lda     #0x3C                                   ; 60 ms period
   1865 85 4C         [ 3] 1416         sta     TIMER_1MS_B
   1867 8A            [ 2] 1417         txa
   1868                    1418 L1868:
   1868 85 94         [ 3] 1419         sta     board_6_periph$ddr_reg_a                ; output to board 6A
   186A                    1420 L186A:
   186A A5 6A         [ 3] 1421         lda     PULSE_6A
   186C 29 04         [ 2] 1422         and     #0x04
   186E F0 0A         [ 4] 1423         beq     BLINK5B
   1870 A5 4F         [ 3] 1424         lda     TIMER_100MS_A
   1872 D0 06         [ 4] 1425         bne     BLINK5B                                 ; on for 10 secs?
   1874 A5 6A         [ 3] 1426         lda     PULSE_6A
   1876 29 FB         [ 2] 1427         and     #0xFB
   1878 85 6A         [ 3] 1428         sta     PULSE_6A                                ; yes, turn bit 2 off
                           1429 ;
                           1430 ;       Flash board 5B bits 1-5: 0.6s on / 0.6s off
                           1431 ;
   187A                    1432 BLINK5B:
   187A A5 69         [ 3] 1433         lda     BLINK_5B
   187C 29 3E         [ 2] 1434         and     #0x3E                                   ; bits to flash
   187E 85 68         [ 3] 1435         sta     SOL_MASK
   1880 D0 04         [ 4] 1436         bne     L1886
   1882                    1437 L1882:
   1882 A9 0C         [ 2] 1438         lda     #0x0C                                   ; 1.2 sec period
   1884 85 50         [ 3] 1439         sta     TIMER_100MS_B
   1886                    1440 L1886:
   1886 A5 50         [ 3] 1441         lda     TIMER_100MS_B
   1888 C9 07         [ 2] 1442         cmp     #0x07
   188A B0 08         [ 4] 1443         bcs     L1894                                   ; first 0.6 sec: on
   188C C9 00         [ 2] 1444         cmp     #0x00
   188E F0 F2         [ 4] 1445         beq     L1882                                   ; end of period: restart
   1890 A9 00         [ 2] 1446         lda     #0x00
   1892 85 68         [ 3] 1447         sta     SOL_MASK                                ; last 0.6 sec: off
   1894                    1448 L1894:
   1894 A5 92         [ 3] 1449         lda     board_5_periph$ddr_reg_b
   1896 29 C1         [ 2] 1450         and     #0xC1                                   ; keep bits 0, 6 and 7
   1898 05 68         [ 3] 1451         ora     SOL_MASK
   189A 85 92         [ 3] 1452         sta     board_5_periph$ddr_reg_b                ; output to board 5B
   189C 4C 78 17      [ 3] 1453         jmp     PLAYLOOP
                           1454 
                           1455 ;
                           1456 ;       Audio modes
                           1457 ;       X = audio CRA, Y = audio CRB, A = boards 1-6 port B, stacked = boards 1-6 CRB
                           1458 ;
   189F                    1459 AUDIO_SHOW:
   189F A9 34         [ 2] 1460         lda     #0x34                                   ; boards 1-6 CB2 low
   18A1 48            [ 3] 1461         pha
   18A2 A9 40         [ 2] 1462         lda     #0x40                                   ; boards 1-6 PB6 on
   18A4 A0 34         [ 2] 1463         ldy     #0x34                                   ; CB2 low - Enable Tape Audio
   18A6 A2 3C         [ 2] 1464         ldx     #0x3C                                   ; CA2 high - Disable BG Audio
   18A8 D0 14         [ 4] 1465         bne     AUDIO_SET
   18AA                    1466 AUDIO_IDLE:
   18AA A9 34         [ 2] 1467         lda     #0x34                                   ; boards 1-6 CB2 low
   18AC 48            [ 3] 1468         pha
   18AD A9 00         [ 2] 1469         lda     #0x00                                   ; boards 1-6 port B off
   18AF A0 3C         [ 2] 1470         ldy     #0x3C                                   ; CB2 high - Disable Tape Audio
   18B1 A2 34         [ 2] 1471         ldx     #0x34                                   ; CA2 low - Enable BG Audio
   18B3 D0 09         [ 4] 1472         bne     AUDIO_SET
   18B5                    1473 AUDIO_OFF:
   18B5 A9 3C         [ 2] 1474         lda     #0x3C                                   ; boards 1-6 CB2 high
   18B7 48            [ 3] 1475         pha
   18B8 A9 00         [ 2] 1476         lda     #0x00                                   ; boards 1-6 port B off
   18BA A0 3C         [ 2] 1477         ldy     #0x3C                                   ; CB2 high - Disable Tape Audio
   18BC A2 3C         [ 2] 1478         ldx     #0x3C                                   ; CA2 high - Disable BG Audio
   18BE                    1479 AUDIO_SET:
   18BE 8E 81 03      [ 4] 1480         stx     audio_control_reg_a
   18C1 8C 83 03      [ 4] 1481         sty     audio_control_reg_b
   18C4 A2 00         [ 2] 1482         ldx     #0x00
   18C6 20 D0 18      [ 6] 1483         jsr     SETBRDB                                 ; boards 1-6 port B = A
   18C9 68            [ 4] 1484         pla
   18CA A2 01         [ 2] 1485         ldx     #0x01
   18CC 20 D0 18      [ 6] 1486         jsr     SETBRDB                                 ; boards 1-6 control B = stacked value
   18CF 60            [ 6] 1487         rts
                           1488 ;
   18D0                    1489 SETBRDB:
   18D0 95 82         [ 4] 1490         sta     board_1_periph$ddr_reg_b,x
   18D2 E8            [ 2] 1491         inx
   18D3 E8            [ 2] 1492         inx
   18D4 E8            [ 2] 1493         inx
   18D5 E8            [ 2] 1494         inx
   18D6 E0 17         [ 2] 1495         cpx     #0x17                                   ; boards 1-6
   18D8 90 F6         [ 4] 1496         bcc     SETBRDB
   18DA 60            [ 6] 1497         rts
                           1498 ;
                           1499 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x2C (board 3B)
                           1500 ;
   18DB                    1501 CHNL_34:
   18DB 20 AD 17      [ 6] 1502         jsr     PROCCMD
   18DE 90 01         [ 4] 1503         bcc     L18E1
   18E0 60            [ 6] 1504         rts
                           1505 ;
   18E1                    1506 L18E1:
   18E1 A9 2C         [ 2] 1507         lda     #0x2C
   18E3 4C AF 17      [ 3] 1508         jmp     PROCCMDA
                           1509 ;
                           1510 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x2E (board 4B)
                           1511 ;
   18E6                    1512 CHNL_3C:
   18E6 20 AD 17      [ 6] 1513         jsr     PROCCMD
   18E9 90 01         [ 4] 1514         bcc     L18EC
   18EB 60            [ 6] 1515         rts
                           1516 ;
   18EC                    1517 L18EC:
   18EC A9 2E         [ 2] 1518         lda     #0x2E
   18EE 4C AF 17      [ 3] 1519         jmp     PROCCMDA
                           1520 ;
                           1521 ;       Like PROCCMD, but if the letter is not found, try the row for channel 0x40 (board 2B)
                           1522 ;
   18F1                    1523 CHNL_36:
   18F1 20 AD 17      [ 6] 1524         jsr     PROCCMD
   18F4 90 01         [ 4] 1525         bcc     L18F7
   18F6 60            [ 6] 1526         rts
                           1527 ;
   18F7                    1528 L18F7:
   18F7 A9 40         [ 2] 1529         lda     #0x40
   18F9 4C AF 17      [ 3] 1530         jmp     PROCCMDA
                           1531 ;
                           1532 ;       Init the animation tables and timers
                           1533 ;
   18FC                    1534 AUTOINIT:
   18FC A9 FA         [ 2] 1535         lda     #0xFA                                   ; board 1 timer: 25.0 secs
   18FE 85 3E         [ 3] 1536         sta     ATIMER_B1
   1900 A9 E6         [ 2] 1537         lda     #0xE6                                   ; board 2 timer: 23.0 secs
   1902 85 3F         [ 3] 1538         sta     ATIMER_B2
   1904 A9 D2         [ 2] 1539         lda     #0xD2                                   ; board 5 timer: 21.0 secs
   1906 85 40         [ 3] 1540         sta     ATIMER_B5
   1908 A9 BE         [ 2] 1541         lda     #0xBE                                   ; board 4 timer: 19.0 secs
   190A 85 41         [ 3] 1542         sta     ATIMER_B4
   190C A9 AA         [ 2] 1543         lda     #0xAA                                   ; board 3 timer: 17.0 secs
   190E 85 42         [ 3] 1544         sta     ATIMER_B3
                           1545 
                           1546         ;       Init table addresses
                           1547 
   1910 A9 2F         [ 2] 1548         lda     #<ATABLE_B1
   1912 85 38         [ 3] 1549         sta     APTR_B1
   1914 A9 1A         [ 2] 1550         lda     #>ATABLE_B1
   1916 85 39         [ 3] 1551         sta     APTR_B1+1
                           1552 
   1918 A9 01         [ 2] 1553         lda     #<ATABLE_B2
   191A 85 34         [ 3] 1554         sta     APTR_B2
   191C A9 1B         [ 2] 1555         lda     #>ATABLE_B2
   191E 85 35         [ 3] 1556         sta     APTR_B2+1
                           1557 
   1920 A9 B9         [ 2] 1558         lda     #<ATABLE_B5
   1922 85 36         [ 3] 1559         sta     APTR_B5
   1924 A9 1B         [ 2] 1560         lda     #>ATABLE_B5
   1926 85 37         [ 3] 1561         sta     APTR_B5+1
                           1562 
   1928 A9 4B         [ 2] 1563         lda     #<ATABLE_B4
   192A 85 3A         [ 3] 1564         sta     APTR_B4
   192C A9 1C         [ 2] 1565         lda     #>ATABLE_B4
   192E 85 3B         [ 3] 1566         sta     APTR_B4+1
                           1567 
   1930 A9 05         [ 2] 1568         lda     #<ATABLE_B3
   1932 85 3C         [ 3] 1569         sta     APTR_B3
   1934 A9 1D         [ 2] 1570         lda     #>ATABLE_B3
   1936 85 3D         [ 3] 1571         sta     APTR_B3+1
   1938 60            [ 6] 1572         rts
                           1573 ;
                           1574 ;       Run the animations
                           1575 ;       Tables are (time, value) pairs, time in 0.1s counting down, 0xFF = end
                           1576 ;
   1939                    1577 AUPDATE:
   1939 20 49 19      [ 6] 1578         jsr     AUPD_B1                                 ; animate board 1
   193C 20 77 19      [ 6] 1579         jsr     AUPD_B2                                 ; animate board 2
   193F 20 A5 19      [ 6] 1580         jsr     AUPD_B5                                 ; animate board 5
   1942 20 D3 19      [ 6] 1581         jsr     AUPD_B4                                 ; animate board 4
   1945 20 01 1A      [ 6] 1582         jsr     AUPD_B3                                 ; animate board 3
   1948 60            [ 6] 1583         rts
                           1584 
                           1585 ;
   1949                    1586 AUPD_B1:
   1949 A0 00         [ 2] 1587         ldy     #0x00
   194B B1 38         [ 6] 1588         lda     [APTR_B1],y                             ; time of the next step
   194D C9 FF         [ 2] 1589         cmp     #0xFF                                   ; end of table?
   194F F0 17         [ 4] 1590         beq     L1968
   1951 C5 3E         [ 3] 1591         cmp     ATIMER_B1                               ; time reached?
   1953 D0 12         [ 4] 1592         bne     L1967                                   ; not yet
   1955 C8            [ 2] 1593         iny
   1956 B1 38         [ 6] 1594         lda     [APTR_B1],y                             ; value
   1958 85 80         [ 3] 1595         sta     board_1_periph$ddr_reg_a                ; output to board 1A
   195A 18            [ 2] 1596         clc                                             ; advance to the next step
   195B A5 38         [ 3] 1597         lda     APTR_B1
   195D 69 02         [ 2] 1598         adc     #0x02
   195F 85 38         [ 3] 1599         sta     APTR_B1
   1961 A5 39         [ 3] 1600         lda     APTR_B1+1
   1963 69 00         [ 2] 1601         adc     #0x00
   1965 85 39         [ 3] 1602         sta     APTR_B1+1
   1967                    1603 L1967:
   1967 60            [ 6] 1604         rts
                           1605 ;
   1968                    1606 L1968:
   1968 A9 2F         [ 2] 1607         lda     #<ATABLE_B1                             ; end of table: start over
   196A 85 38         [ 3] 1608         sta     APTR_B1
   196C A9 1A         [ 2] 1609         lda     #>ATABLE_B1
   196E 85 39         [ 3] 1610         sta     APTR_B1+1
   1970 A9 FA         [ 2] 1611         lda     #0xFA                                   ; 25.0 secs
   1972 85 3E         [ 3] 1612         sta     ATIMER_B1
   1974 4C 67 19      [ 3] 1613         jmp     L1967
                           1614 
                           1615 ;
   1977                    1616 AUPD_B2:
   1977 A0 00         [ 2] 1617         ldy     #0x00
   1979 B1 34         [ 6] 1618         lda     [APTR_B2],y                             ; time of the next step
   197B C9 FF         [ 2] 1619         cmp     #0xFF                                   ; end of table?
   197D F0 17         [ 4] 1620         beq     L1996
   197F C5 3F         [ 3] 1621         cmp     ATIMER_B2                               ; time reached?
   1981 D0 12         [ 4] 1622         bne     L1995                                   ; not yet
   1983 C8            [ 2] 1623         iny
   1984 B1 34         [ 6] 1624         lda     [APTR_B2],y                             ; value
   1986 85 84         [ 3] 1625         sta     board_2_periph$ddr_reg_a                ; output to board 2A
   1988 18            [ 2] 1626         clc                                             ; advance to the next step
   1989 A5 34         [ 3] 1627         lda     APTR_B2
   198B 69 02         [ 2] 1628         adc     #0x02
   198D 85 34         [ 3] 1629         sta     APTR_B2
   198F A5 35         [ 3] 1630         lda     APTR_B2+1
   1991 69 00         [ 2] 1631         adc     #0x00
   1993 85 35         [ 3] 1632         sta     APTR_B2+1
   1995                    1633 L1995:
   1995 60            [ 6] 1634         rts
                           1635 ;
   1996                    1636 L1996:
   1996 A9 01         [ 2] 1637         lda     #<ATABLE_B2                             ; end of table: start over
   1998 85 34         [ 3] 1638         sta     APTR_B2
   199A A9 1B         [ 2] 1639         lda     #>ATABLE_B2
   199C 85 35         [ 3] 1640         sta     APTR_B2+1
   199E A9 E6         [ 2] 1641         lda     #0xE6                                   ; 23.0 secs
   19A0 85 3F         [ 3] 1642         sta     ATIMER_B2
   19A2 4C 95 19      [ 3] 1643         jmp     L1995
                           1644 
                           1645 ;
   19A5                    1646 AUPD_B5:
   19A5 A0 00         [ 2] 1647         ldy     #0x00
   19A7 B1 36         [ 6] 1648         lda     [APTR_B5],y                             ; time of the next step
   19A9 C9 FF         [ 2] 1649         cmp     #0xFF                                   ; end of table?
   19AB F0 17         [ 4] 1650         beq     L19C4
   19AD C5 40         [ 3] 1651         cmp     ATIMER_B5                               ; time reached?
   19AF D0 12         [ 4] 1652         bne     L19C3                                   ; not yet
   19B1 C8            [ 2] 1653         iny
   19B2 B1 36         [ 6] 1654         lda     [APTR_B5],y                             ; value
   19B4 85 90         [ 3] 1655         sta     board_5_periph$ddr_reg_a                ; output to board 5A
   19B6 18            [ 2] 1656         clc                                             ; advance to the next step
   19B7 A5 36         [ 3] 1657         lda     APTR_B5
   19B9 69 02         [ 2] 1658         adc     #0x02
   19BB 85 36         [ 3] 1659         sta     APTR_B5
   19BD A5 37         [ 3] 1660         lda     APTR_B5+1
   19BF 69 00         [ 2] 1661         adc     #0x00
   19C1 85 37         [ 3] 1662         sta     APTR_B5+1
   19C3                    1663 L19C3:
   19C3 60            [ 6] 1664         rts
                           1665 ;
   19C4                    1666 L19C4:
   19C4 A9 B9         [ 2] 1667         lda     #<ATABLE_B5                             ; end of table: start over
   19C6 85 36         [ 3] 1668         sta     APTR_B5
   19C8 A9 1B         [ 2] 1669         lda     #>ATABLE_B5
   19CA 85 37         [ 3] 1670         sta     APTR_B5+1
   19CC A9 D2         [ 2] 1671         lda     #0xD2                                   ; 21.0 secs
   19CE 85 40         [ 3] 1672         sta     ATIMER_B5
   19D0 4C C3 19      [ 3] 1673         jmp     L19C3
                           1674 
                           1675 ;
   19D3                    1676 AUPD_B4:
   19D3 A0 00         [ 2] 1677         ldy     #0x00
   19D5 B1 3A         [ 6] 1678         lda     [APTR_B4],y                             ; time of the next step
   19D7 C9 FF         [ 2] 1679         cmp     #0xFF                                   ; end of table?
   19D9 F0 17         [ 4] 1680         beq     L19F2
   19DB C5 41         [ 3] 1681         cmp     ATIMER_B4                               ; time reached?
   19DD D0 12         [ 4] 1682         bne     L19F1                                   ; not yet
   19DF C8            [ 2] 1683         iny
   19E0 B1 3A         [ 6] 1684         lda     [APTR_B4],y                             ; value
   19E2 85 8C         [ 3] 1685         sta     board_4_periph$ddr_reg_a                ; output to board 4A
   19E4 18            [ 2] 1686         clc                                             ; advance to the next step
   19E5 A5 3A         [ 3] 1687         lda     APTR_B4
   19E7 69 02         [ 2] 1688         adc     #0x02
   19E9 85 3A         [ 3] 1689         sta     APTR_B4
   19EB A5 3B         [ 3] 1690         lda     APTR_B4+1
   19ED 69 00         [ 2] 1691         adc     #0x00
   19EF 85 3B         [ 3] 1692         sta     APTR_B4+1
   19F1                    1693 L19F1:
   19F1 60            [ 6] 1694         rts
                           1695 ;
   19F2                    1696 L19F2:
   19F2 A9 4B         [ 2] 1697         lda     #<ATABLE_B4                             ; end of table: start over
   19F4 85 3A         [ 3] 1698         sta     APTR_B4
   19F6 A9 1C         [ 2] 1699         lda     #>ATABLE_B4
   19F8 85 3B         [ 3] 1700         sta     APTR_B4+1
   19FA A9 BE         [ 2] 1701         lda     #0xBE                                   ; 19.0 secs
   19FC 85 41         [ 3] 1702         sta     ATIMER_B4
   19FE 4C F1 19      [ 3] 1703         jmp     L19F1
                           1704 
                           1705 ;
   1A01                    1706 AUPD_B3:
   1A01 A0 00         [ 2] 1707         ldy     #0x00
   1A03 B1 3C         [ 6] 1708         lda     [APTR_B3],y                             ; time of the next step
   1A05                    1709 L1A05:
   1A05 C9 FF         [ 2] 1710         cmp     #0xFF                                   ; end of table?
   1A07 F0 17         [ 4] 1711         beq     L1A20
   1A09 C5 42         [ 3] 1712         cmp     ATIMER_B3                               ; time reached?
   1A0B D0 12         [ 4] 1713         bne     L1A1F                                   ; not yet
   1A0D C8            [ 2] 1714         iny
   1A0E B1 3C         [ 6] 1715         lda     [APTR_B3],y                             ; value
   1A10 85 88         [ 3] 1716         sta     board_3_periph$ddr_reg_a                ; output to board 3A
   1A12 18            [ 2] 1717         clc                                             ; advance to the next step
   1A13 A5 3C         [ 3] 1718         lda     APTR_B3
   1A15 69 02         [ 2] 1719         adc     #0x02
   1A17 85 3C         [ 3] 1720         sta     APTR_B3
   1A19 A5 3D         [ 3] 1721         lda     APTR_B3+1
   1A1B 69 00         [ 2] 1722         adc     #0x00
   1A1D 85 3D         [ 3] 1723         sta     APTR_B3+1
   1A1F                    1724 L1A1F:
   1A1F 60            [ 6] 1725         rts
                           1726 ;
   1A20                    1727 L1A20:
   1A20 A9 05         [ 2] 1728         lda     #<ATABLE_B3                             ; end of table: start over
   1A22 85 3C         [ 3] 1729         sta     APTR_B3
   1A24 A9 1D         [ 2] 1730         lda     #>ATABLE_B3
   1A26 85 3D         [ 3] 1731         sta     APTR_B3+1
   1A28 A9 AA         [ 2] 1732         lda     #0xAA                                   ; 17.0 secs
   1A2A 85 42         [ 3] 1733         sta     ATIMER_B3
   1A2C 4C 1F 1A      [ 3] 1734         jmp     L1A1F
                           1735 ;
                           1736 ;
                           1737 ;
   1A2F                    1738 ATABLE_B1:
   1A2F FA 20              1739         .db     0xFA, 0x20
   1A31 FA 20              1740         .db     0xFA, 0x20
   1A33 F6 22              1741         .db     0xF6, 0x22
   1A35 F5 20              1742         .db     0xF5, 0x20
   1A37 F5 20              1743         .db     0xF5, 0x20
   1A39 F3 22              1744         .db     0xF3, 0x22
   1A3B F2 20              1745         .db     0xF2, 0x20
   1A3D E5 22              1746         .db     0xE5, 0x22
   1A3F E5 22              1747         .db     0xE5, 0x22
   1A41 E2 20              1748         .db     0xE2, 0x20
   1A43 D2 20              1749         .db     0xD2, 0x20
   1A45 BE 00              1750         .db     0xBE, 0x00
   1A47 BC 22              1751         .db     0xBC, 0x22
   1A49 BB 30              1752         .db     0xBB, 0x30
   1A4B B9 32              1753         .db     0xB9, 0x32
   1A4D B9 32              1754         .db     0xB9, 0x32
   1A4F B7 30              1755         .db     0xB7, 0x30
   1A51 B6 32              1756         .db     0xB6, 0x32
   1A53 B5 30              1757         .db     0xB5, 0x30
   1A55 B4 32              1758         .db     0xB4, 0x32
   1A57 B4 32              1759         .db     0xB4, 0x32
   1A59 B3 20              1760         .db     0xB3, 0x20
   1A5B B3 20              1761         .db     0xB3, 0x20
   1A5D B1 A0              1762         .db     0xB1, 0xA0
   1A5F B1 A0              1763         .db     0xB1, 0xA0
   1A61 B0 A2              1764         .db     0xB0, 0xA2
   1A63 AF A0              1765         .db     0xAF, 0xA0
   1A65 AF A6              1766         .db     0xAF, 0xA6
   1A67 AE A0              1767         .db     0xAE, 0xA0
   1A69 AE A6              1768         .db     0xAE, 0xA6
   1A6B AD A4              1769         .db     0xAD, 0xA4
   1A6D AC A0              1770         .db     0xAC, 0xA0
   1A6F AC A0              1771         .db     0xAC, 0xA0
   1A71 AB A0              1772         .db     0xAB, 0xA0
   1A73 AA A0              1773         .db     0xAA, 0xA0
   1A75 AA A0              1774         .db     0xAA, 0xA0
   1A77 A2 80              1775         .db     0xA2, 0x80
   1A79 A0 A0              1776         .db     0xA0, 0xA0
   1A7B A0 A0              1777         .db     0xA0, 0xA0
   1A7D 8D 80              1778         .db     0x8D, 0x80
   1A7F 8A A0              1779         .db     0x8A, 0xA0
   1A81 7E 80              1780         .db     0x7E, 0x80
   1A83 7B A0              1781         .db     0x7B, 0xA0
   1A85 79 A4              1782         .db     0x79, 0xA4
   1A87 78 A0              1783         .db     0x78, 0xA0
   1A89 77 A4              1784         .db     0x77, 0xA4
   1A8B 76 A0              1785         .db     0x76, 0xA0
   1A8D 75 A4              1786         .db     0x75, 0xA4
   1A8F 74 A0              1787         .db     0x74, 0xA0
   1A91 73 A4              1788         .db     0x73, 0xA4
   1A93 72 A0              1789         .db     0x72, 0xA0
   1A95 71 A4              1790         .db     0x71, 0xA4
   1A97 70 A0              1791         .db     0x70, 0xA0
   1A99 6F A4              1792         .db     0x6F, 0xA4
   1A9B 6E A0              1793         .db     0x6E, 0xA0
   1A9D 6D A4              1794         .db     0x6D, 0xA4
   1A9F 6C A0              1795         .db     0x6C, 0xA0
   1AA1 69 80              1796         .db     0x69, 0x80
   1AA3 69 80              1797         .db     0x69, 0x80
   1AA5 67 A0              1798         .db     0x67, 0xA0
   1AA7 5E 20              1799         .db     0x5E, 0x20
   1AA9 58 24              1800         .db     0x58, 0x24
   1AAB 57 20              1801         .db     0x57, 0x20
   1AAD 57 20              1802         .db     0x57, 0x20
   1AAF 56 24              1803         .db     0x56, 0x24
   1AB1 55 20              1804         .db     0x55, 0x20
   1AB3 54 24              1805         .db     0x54, 0x24
   1AB5 54 24              1806         .db     0x54, 0x24
   1AB7 53 20              1807         .db     0x53, 0x20
   1AB9 52 24              1808         .db     0x52, 0x24
   1ABB 52 24              1809         .db     0x52, 0x24
   1ABD 50 20              1810         .db     0x50, 0x20
   1ABF 4F 24              1811         .db     0x4F, 0x24
   1AC1 4E 20              1812         .db     0x4E, 0x20
   1AC3 4D 24              1813         .db     0x4D, 0x24
   1AC5 4C 20              1814         .db     0x4C, 0x20
   1AC7 4C 20              1815         .db     0x4C, 0x20
   1AC9 4B 24              1816         .db     0x4B, 0x24
   1ACB 4A 20              1817         .db     0x4A, 0x20
   1ACD 49 20              1818         .db     0x49, 0x20
   1ACF 49 00              1819         .db     0x49, 0x00
   1AD1 48 20              1820         .db     0x48, 0x20
   1AD3 47 20              1821         .db     0x47, 0x20
   1AD5 47 20              1822         .db     0x47, 0x20
   1AD7 46 20              1823         .db     0x46, 0x20
   1AD9 45 24              1824         .db     0x45, 0x24
   1ADB 45 24              1825         .db     0x45, 0x24
   1ADD 44 20              1826         .db     0x44, 0x20
   1ADF 42 20              1827         .db     0x42, 0x20
   1AE1 42 20              1828         .db     0x42, 0x20
   1AE3 37 04              1829         .db     0x37, 0x04
   1AE5 35 20              1830         .db     0x35, 0x20
   1AE7 2E 04              1831         .db     0x2E, 0x04
   1AE9 2E 04              1832         .db     0x2E, 0x04
   1AEB 2D 20              1833         .db     0x2D, 0x20
   1AED 23 24              1834         .db     0x23, 0x24
   1AEF 21 20              1835         .db     0x21, 0x20
   1AF1 17 24              1836         .db     0x17, 0x24
   1AF3 13 00              1837         .db     0x13, 0x00
   1AF5 11 24              1838         .db     0x11, 0x24
   1AF7 10 30              1839         .db     0x10, 0x30
   1AF9 07 34              1840         .db     0x07, 0x34
   1AFB 06 30              1841         .db     0x06, 0x30
   1AFD 05 30              1842         .db     0x05, 0x30
   1AFF FF FF              1843         .db     0xFF, 0xFF
                           1844 ;
   1B01                    1845 ATABLE_B2:
   1B01 D7 22              1846         .db     0xD7, 0x22
   1B03 D5 20              1847         .db     0xD5, 0x20
   1B05 C9 22              1848         .db     0xC9, 0x22
   1B07 C7 20              1849         .db     0xC7, 0x20
   1B09 C4 24              1850         .db     0xC4, 0x24
   1B0B C3 20              1851         .db     0xC3, 0x20
   1B0D C2 24              1852         .db     0xC2, 0x24
   1B0F C1 20              1853         .db     0xC1, 0x20
   1B11 BF 24              1854         .db     0xBF, 0x24
   1B13 BF 24              1855         .db     0xBF, 0x24
   1B15 BE 20              1856         .db     0xBE, 0x20
   1B17 BD 24              1857         .db     0xBD, 0x24
   1B19 BC 20              1858         .db     0xBC, 0x20
   1B1B BB 24              1859         .db     0xBB, 0x24
   1B1D BA 20              1860         .db     0xBA, 0x20
   1B1F B9 20              1861         .db     0xB9, 0x20
   1B21 B8 24              1862         .db     0xB8, 0x24
   1B23 B7 20              1863         .db     0xB7, 0x20
   1B25 B4 00              1864         .db     0xB4, 0x00
   1B27 B4 00              1865         .db     0xB4, 0x00
   1B29 B2 20              1866         .db     0xB2, 0x20
   1B2B A9 20              1867         .db     0xA9, 0x20
   1B2D A3 20              1868         .db     0xA3, 0x20
   1B2F A2 20              1869         .db     0xA2, 0x20
   1B31 A1 20              1870         .db     0xA1, 0x20
   1B33 A0 20              1871         .db     0xA0, 0x20
   1B35 A0 20              1872         .db     0xA0, 0x20
   1B37 9F 20              1873         .db     0x9F, 0x20
   1B39 9F 20              1874         .db     0x9F, 0x20
   1B3B 9E 20              1875         .db     0x9E, 0x20
   1B3D 9D 24              1876         .db     0x9D, 0x24
   1B3F 9D 24              1877         .db     0x9D, 0x24
   1B41 9B 20              1878         .db     0x9B, 0x20
   1B43 9A 24              1879         .db     0x9A, 0x24
   1B45 99 20              1880         .db     0x99, 0x20
   1B47 98 20              1881         .db     0x98, 0x20
   1B49 97 24              1882         .db     0x97, 0x24
   1B4B 97 24              1883         .db     0x97, 0x24
   1B4D 95 20              1884         .db     0x95, 0x20
   1B4F 95 20              1885         .db     0x95, 0x20
   1B51 94 00              1886         .db     0x94, 0x00
   1B53 94 00              1887         .db     0x94, 0x00
   1B55 93 20              1888         .db     0x93, 0x20
   1B57 92 00              1889         .db     0x92, 0x00
   1B59 92 00              1890         .db     0x92, 0x00
   1B5B 91 20              1891         .db     0x91, 0x20
   1B5D 90 20              1892         .db     0x90, 0x20
   1B5F 90 20              1893         .db     0x90, 0x20
   1B61 8F 20              1894         .db     0x8F, 0x20
   1B63 8D 20              1895         .db     0x8D, 0x20
   1B65 8D 20              1896         .db     0x8D, 0x20
   1B67 81 00              1897         .db     0x81, 0x00
   1B69 7F 20              1898         .db     0x7F, 0x20
   1B6B 79 00              1899         .db     0x79, 0x00
   1B6D 79 00              1900         .db     0x79, 0x00
   1B6F 78 20              1901         .db     0x78, 0x20
   1B71 76 20              1902         .db     0x76, 0x20
   1B73 6B 00              1903         .db     0x6B, 0x00
   1B75 69 20              1904         .db     0x69, 0x20
   1B77 5E 00              1905         .db     0x5E, 0x00
   1B79 5C 20              1906         .db     0x5C, 0x20
   1B7B 5B 30              1907         .db     0x5B, 0x30
   1B7D 52 10              1908         .db     0x52, 0x10
   1B7F 51 30              1909         .db     0x51, 0x30
   1B81 50 30              1910         .db     0x50, 0x30
   1B83 50 30              1911         .db     0x50, 0x30
   1B85 4F 20              1912         .db     0x4F, 0x20
   1B87 4E 20              1913         .db     0x4E, 0x20
   1B89 4E 20              1914         .db     0x4E, 0x20
   1B8B 4D 20              1915         .db     0x4D, 0x20
   1B8D 46 A0              1916         .db     0x46, 0xA0
   1B8F 45 A0              1917         .db     0x45, 0xA0
   1B91 3D A0              1918         .db     0x3D, 0xA0
   1B93 3D A0              1919         .db     0x3D, 0xA0
   1B95 39 20              1920         .db     0x39, 0x20
   1B97 2A 00              1921         .db     0x2A, 0x00
   1B99 28 20              1922         .db     0x28, 0x20
   1B9B 1E 00              1923         .db     0x1E, 0x00
   1B9D 1C 22              1924         .db     0x1C, 0x22
   1B9F 1C 22              1925         .db     0x1C, 0x22
   1BA1 1B 20              1926         .db     0x1B, 0x20
   1BA3 1A 22              1927         .db     0x1A, 0x22
   1BA5 19 20              1928         .db     0x19, 0x20
   1BA7 18 22              1929         .db     0x18, 0x22
   1BA9 18 22              1930         .db     0x18, 0x22
   1BAB 16 20              1931         .db     0x16, 0x20
   1BAD 15 22              1932         .db     0x15, 0x22
   1BAF 15 22              1933         .db     0x15, 0x22
   1BB1 14 A0              1934         .db     0x14, 0xA0
   1BB3 13 A2              1935         .db     0x13, 0xA2
   1BB5 11 A0              1936         .db     0x11, 0xA0
   1BB7 FF FF              1937         .db     0xFF, 0xFF
                           1938 ;
   1BB9                    1939 ATABLE_B5:
   1BB9 CD 20              1940         .db     0xCD, 0x20
   1BBB CC 20              1941         .db     0xCC, 0x20
   1BBD CB 20              1942         .db     0xCB, 0x20
   1BBF CB 20              1943         .db     0xCB, 0x20
   1BC1 CA 00              1944         .db     0xCA, 0x00
   1BC3 C9 20              1945         .db     0xC9, 0x20
   1BC5 C9 20              1946         .db     0xC9, 0x20
   1BC7 C8 20              1947         .db     0xC8, 0x20
   1BC9 C1 A0              1948         .db     0xC1, 0xA0
   1BCB C0 A0              1949         .db     0xC0, 0xA0
   1BCD B8 A0              1950         .db     0xB8, 0xA0
   1BCF B8 20              1951         .db     0xB8, 0x20
   1BD1 B4 20              1952         .db     0xB4, 0x20
   1BD3 A6 00              1953         .db     0xA6, 0x00
   1BD5 A4 20              1954         .db     0xA4, 0x20
   1BD7 99 00              1955         .db     0x99, 0x00
   1BD9 97 22              1956         .db     0x97, 0x22
   1BDB 97 22              1957         .db     0x97, 0x22
   1BDD 96 20              1958         .db     0x96, 0x20
   1BDF 95 22              1959         .db     0x95, 0x22
   1BE1 94 20              1960         .db     0x94, 0x20
   1BE3 93 22              1961         .db     0x93, 0x22
   1BE5 93 22              1962         .db     0x93, 0x22
   1BE7 91 20              1963         .db     0x91, 0x20
   1BE9 90 20              1964         .db     0x90, 0x20
   1BEB 90 20              1965         .db     0x90, 0x20
   1BED 8D A0              1966         .db     0x8D, 0xA0
   1BEF 8C A0              1967         .db     0x8C, 0xA0
   1BF1 7D A2              1968         .db     0x7D, 0xA2
   1BF3 7D A2              1969         .db     0x7D, 0xA2
   1BF5 7B A0              1970         .db     0x7B, 0xA0
   1BF7 7B A0              1971         .db     0x7B, 0xA0
   1BF9 79 A2              1972         .db     0x79, 0xA2
   1BFB 79 A2              1973         .db     0x79, 0xA2
   1BFD 77 A0              1974         .db     0x77, 0xA0
   1BFF 77 A0              1975         .db     0x77, 0xA0
   1C01 76 80              1976         .db     0x76, 0x80
   1C03 75 A0              1977         .db     0x75, 0xA0
   1C05 6E 20              1978         .db     0x6E, 0x20
   1C07 67 24              1979         .db     0x67, 0x24
   1C09 66 20              1980         .db     0x66, 0x20
   1C0B 65 24              1981         .db     0x65, 0x24
   1C0D 64 20              1982         .db     0x64, 0x20
   1C0F 63 24              1983         .db     0x63, 0x24
   1C11 63 24              1984         .db     0x63, 0x24
   1C13 61 20              1985         .db     0x61, 0x20
   1C15 60 24              1986         .db     0x60, 0x24
   1C17 5F 20              1987         .db     0x5F, 0x20
   1C19 5E 20              1988         .db     0x5E, 0x20
   1C1B 5D 24              1989         .db     0x5D, 0x24
   1C1D 5C 20              1990         .db     0x5C, 0x20
   1C1F 5B 24              1991         .db     0x5B, 0x24
   1C21 5A 20              1992         .db     0x5A, 0x20
   1C23 59 24              1993         .db     0x59, 0x24
   1C25 58 20              1994         .db     0x58, 0x20
   1C27 56 20              1995         .db     0x56, 0x20
   1C29 55 04              1996         .db     0x55, 0x04
   1C2B 54 00              1997         .db     0x54, 0x00
   1C2D 53 24              1998         .db     0x53, 0x24
   1C2F 52 20              1999         .db     0x52, 0x20
   1C31 52 20              2000         .db     0x52, 0x20
   1C33 4F 24              2001         .db     0x4F, 0x24
   1C35 4F 24              2002         .db     0x4F, 0x24
   1C37 4E 30              2003         .db     0x4E, 0x30
   1C39 4D 30              2004         .db     0x4D, 0x30
   1C3B 47 10              2005         .db     0x47, 0x10
   1C3D 45 30              2006         .db     0x45, 0x30
   1C3F 35 30              2007         .db     0x35, 0x30
   1C41 33 10              2008         .db     0x33, 0x10
   1C43 31 30              2009         .db     0x31, 0x30
   1C45 31 30              2010         .db     0x31, 0x30
   1C47 1D 20              2011         .db     0x1D, 0x20
   1C49 FF FF              2012         .db     0xFF, 0xFF
                           2013 ;
   1C4B                    2014 ATABLE_B4:
   1C4B BE 00              2015         .db     0xBE, 0x00
   1C4D BC 22              2016         .db     0xBC, 0x22
   1C4F BB 30              2017         .db     0xBB, 0x30
   1C51 B9 32              2018         .db     0xB9, 0x32
   1C53 B7 30              2019         .db     0xB7, 0x30
   1C55 B6 32              2020         .db     0xB6, 0x32
   1C57 B5 30              2021         .db     0xB5, 0x30
   1C59 B4 32              2022         .db     0xB4, 0x32
   1C5B B4 32              2023         .db     0xB4, 0x32
   1C5D B3 20              2024         .db     0xB3, 0x20
   1C5F B3 20              2025         .db     0xB3, 0x20
   1C61 B1 A0              2026         .db     0xB1, 0xA0
   1C63 B1 A0              2027         .db     0xB1, 0xA0
   1C65 B0 A2              2028         .db     0xB0, 0xA2
   1C67 AF A0              2029         .db     0xAF, 0xA0
   1C69 AF A6              2030         .db     0xAF, 0xA6
   1C6B AE A0              2031         .db     0xAE, 0xA0
   1C6D AE A6              2032         .db     0xAE, 0xA6
   1C6F AD A4              2033         .db     0xAD, 0xA4
   1C71 AC A0              2034         .db     0xAC, 0xA0
   1C73 AC A0              2035         .db     0xAC, 0xA0
   1C75 AB A0              2036         .db     0xAB, 0xA0
   1C77 AA A0              2037         .db     0xAA, 0xA0
   1C79 AA A0              2038         .db     0xAA, 0xA0
   1C7B A2 80              2039         .db     0xA2, 0x80
   1C7D A0 A0              2040         .db     0xA0, 0xA0
   1C7F A0 A0              2041         .db     0xA0, 0xA0
   1C81 8D 80              2042         .db     0x8D, 0x80
   1C83 8A A0              2043         .db     0x8A, 0xA0
   1C85 7E 80              2044         .db     0x7E, 0x80
   1C87 7B A0              2045         .db     0x7B, 0xA0
   1C89 79 A4              2046         .db     0x79, 0xA4
   1C8B 78 A0              2047         .db     0x78, 0xA0
   1C8D 77 A4              2048         .db     0x77, 0xA4
   1C8F 76 A0              2049         .db     0x76, 0xA0
   1C91 75 A4              2050         .db     0x75, 0xA4
   1C93 74 A0              2051         .db     0x74, 0xA0
   1C95 73 A4              2052         .db     0x73, 0xA4
   1C97 72 A0              2053         .db     0x72, 0xA0
   1C99 71 A4              2054         .db     0x71, 0xA4
   1C9B 70 A0              2055         .db     0x70, 0xA0
   1C9D 6F A4              2056         .db     0x6F, 0xA4
   1C9F 6E A0              2057         .db     0x6E, 0xA0
   1CA1 6D A4              2058         .db     0x6D, 0xA4
   1CA3 6C A0              2059         .db     0x6C, 0xA0
   1CA5 69 80              2060         .db     0x69, 0x80
   1CA7 69 80              2061         .db     0x69, 0x80
   1CA9 67 A0              2062         .db     0x67, 0xA0
   1CAB 5E 20              2063         .db     0x5E, 0x20
   1CAD 58 24              2064         .db     0x58, 0x24
   1CAF 57 20              2065         .db     0x57, 0x20
   1CB1 57 20              2066         .db     0x57, 0x20
   1CB3 56 24              2067         .db     0x56, 0x24
   1CB5 55 20              2068         .db     0x55, 0x20
   1CB7 54 24              2069         .db     0x54, 0x24
   1CB9 54 24              2070         .db     0x54, 0x24
   1CBB 53 20              2071         .db     0x53, 0x20
   1CBD 52 24              2072         .db     0x52, 0x24
   1CBF 52 24              2073         .db     0x52, 0x24
   1CC1 50 20              2074         .db     0x50, 0x20
   1CC3 4F 24              2075         .db     0x4F, 0x24
   1CC5 4E 20              2076         .db     0x4E, 0x20
   1CC7 4D 24              2077         .db     0x4D, 0x24
   1CC9 4C 20              2078         .db     0x4C, 0x20
   1CCB 4C 20              2079         .db     0x4C, 0x20
   1CCD 4B 24              2080         .db     0x4B, 0x24
   1CCF 4A 20              2081         .db     0x4A, 0x20
   1CD1 49 20              2082         .db     0x49, 0x20
   1CD3 49 00              2083         .db     0x49, 0x00
   1CD5 48 20              2084         .db     0x48, 0x20
   1CD7 47 20              2085         .db     0x47, 0x20
   1CD9 47 20              2086         .db     0x47, 0x20
   1CDB 46 20              2087         .db     0x46, 0x20
   1CDD 45 24              2088         .db     0x45, 0x24
   1CDF 45 24              2089         .db     0x45, 0x24
   1CE1 44 20              2090         .db     0x44, 0x20
   1CE3 42 20              2091         .db     0x42, 0x20
   1CE5 42 20              2092         .db     0x42, 0x20
   1CE7 37 04              2093         .db     0x37, 0x04
   1CE9 35 20              2094         .db     0x35, 0x20
   1CEB 2E 04              2095         .db     0x2E, 0x04
   1CED 2E 04              2096         .db     0x2E, 0x04
   1CEF 2D 20              2097         .db     0x2D, 0x20
   1CF1 23 24              2098         .db     0x23, 0x24
   1CF3 21 20              2099         .db     0x21, 0x20
   1CF5 17 24              2100         .db     0x17, 0x24
   1CF7 13 00              2101         .db     0x13, 0x00
   1CF9 11 24              2102         .db     0x11, 0x24
   1CFB 10 30              2103         .db     0x10, 0x30
   1CFD 07 34              2104         .db     0x07, 0x34
   1CFF 06 30              2105         .db     0x06, 0x30
   1D01 05 30              2106         .db     0x05, 0x30
   1D03 FF FF              2107         .db     0xFF, 0xFF
                           2108 ;
   1D05                    2109 ATABLE_B3:
   1D05 A9 20              2110         .db     0xA9, 0x20
   1D07 A3 20              2111         .db     0xA3, 0x20
   1D09 A2 20              2112         .db     0xA2, 0x20
   1D0B A1 20              2113         .db     0xA1, 0x20
   1D0D A0 20              2114         .db     0xA0, 0x20
   1D0F A0 20              2115         .db     0xA0, 0x20
   1D11 9F 20              2116         .db     0x9F, 0x20
   1D13 9F 20              2117         .db     0x9F, 0x20
   1D15 9E 20              2118         .db     0x9E, 0x20
   1D17 9D 24              2119         .db     0x9D, 0x24
   1D19 9D 24              2120         .db     0x9D, 0x24
   1D1B 9B 20              2121         .db     0x9B, 0x20
   1D1D 9A 24              2122         .db     0x9A, 0x24
   1D1F 99 20              2123         .db     0x99, 0x20
   1D21 98 20              2124         .db     0x98, 0x20
   1D23 97 24              2125         .db     0x97, 0x24
   1D25 97 24              2126         .db     0x97, 0x24
   1D27 95 20              2127         .db     0x95, 0x20
   1D29 95 20              2128         .db     0x95, 0x20
   1D2B 94 00              2129         .db     0x94, 0x00
   1D2D 94 00              2130         .db     0x94, 0x00
   1D2F 93 20              2131         .db     0x93, 0x20
   1D31 92 00              2132         .db     0x92, 0x00
   1D33 92 00              2133         .db     0x92, 0x00
   1D35 91 20              2134         .db     0x91, 0x20
   1D37 90 20              2135         .db     0x90, 0x20
   1D39 90 20              2136         .db     0x90, 0x20
   1D3B 8F 20              2137         .db     0x8F, 0x20
   1D3D 8D 20              2138         .db     0x8D, 0x20
   1D3F 8D 20              2139         .db     0x8D, 0x20
   1D41 81 00              2140         .db     0x81, 0x00
   1D43 7F 20              2141         .db     0x7F, 0x20
   1D45 79 00              2142         .db     0x79, 0x00
   1D47 79 00              2143         .db     0x79, 0x00
   1D49 78 20              2144         .db     0x78, 0x20
   1D4B 76 20              2145         .db     0x76, 0x20
   1D4D 6B 00              2146         .db     0x6B, 0x00
   1D4F 69 20              2147         .db     0x69, 0x20
   1D51 5E 00              2148         .db     0x5E, 0x00
   1D53 5C 20              2149         .db     0x5C, 0x20
   1D55 5B 30              2150         .db     0x5B, 0x30
   1D57 52 10              2151         .db     0x52, 0x10
   1D59 51 30              2152         .db     0x51, 0x30
   1D5B 50 30              2153         .db     0x50, 0x30
   1D5D 50 30              2154         .db     0x50, 0x30
   1D5F 4F 20              2155         .db     0x4F, 0x20
   1D61 4E 20              2156         .db     0x4E, 0x20
   1D63 4E 20              2157         .db     0x4E, 0x20
   1D65 4D 20              2158         .db     0x4D, 0x20
   1D67 46 A0              2159         .db     0x46, 0xA0
   1D69 45 A0              2160         .db     0x45, 0xA0
   1D6B 3D A0              2161         .db     0x3D, 0xA0
   1D6D 3D A0              2162         .db     0x3D, 0xA0
   1D6F 39 20              2163         .db     0x39, 0x20
   1D71 2A 00              2164         .db     0x2A, 0x00
   1D73 28 20              2165         .db     0x28, 0x20
   1D75 1E 00              2166         .db     0x1E, 0x00
   1D77 1C 22              2167         .db     0x1C, 0x22
   1D79 1C 22              2168         .db     0x1C, 0x22
   1D7B 1B 20              2169         .db     0x1B, 0x20
   1D7D 1A 22              2170         .db     0x1A, 0x22
   1D7F 19 20              2171         .db     0x19, 0x20
   1D81 18 22              2172         .db     0x18, 0x22
   1D83 18 22              2173         .db     0x18, 0x22
   1D85 16 20              2174         .db     0x16, 0x20
   1D87 15 22              2175         .db     0x15, 0x22
   1D89 15 22              2176         .db     0x15, 0x22
   1D8B 14 A0              2177         .db     0x14, 0xA0
   1D8D 13 A2              2178         .db     0x13, 0xA2
   1D8F 11 A0              2179         .db     0x11, 0xA0
   1D91 FF FF              2180         .db     0xFF, 0xFF
                           2181 ;
                           2182 ;       Jump Table - process command bytes
                           2183 ;
   1D93                    2184 CHNLTBL:
   1D93 F1 17              2185         .dw     CHNL_22                                 ; 0x22-23 extended codes: boards 7/8 lights, board 5B bit 0
   1D95 B1 1D              2186         .dw     IGNORE                                  ; 0x24-25 ignored
   1D97 AD 17              2187         .dw     PROCCMD                                 ; 0x26-27 board 6A (bit 2 pulsed)
   1D99 B1 1D              2188         .dw     IGNORE                                  ; 0x28-29 (row used as board 6B fallback)
   1D9B 0E 18              2189         .dw     CHNL_2A                                 ; 0x2A-2B board 6B, else row 0x30 (board 5B flash)
   1D9D B1 1D              2190         .dw     IGNORE                                  ; 0x2C-2D (row used as board 3B fallback)
   1D9F B1 1D              2191         .dw     IGNORE                                  ; 0x2E-2F (row used as board 4B fallback)
   1DA1 B1 1D              2192         .dw     IGNORE                                  ; 0x30-31 (row used as board 5B flash fallback)
   1DA3 AD 17              2193         .dw     PROCCMD                                 ; 0x32-33 board 1A
   1DA5 DB 18              2194         .dw     CHNL_34                                 ; 0x34-35 board 3A, else row 0x2C (board 3B)
   1DA7 F1 18              2195         .dw     CHNL_36                                 ; 0x36-37 board 2A, else row 0x40 (board 2B)
   1DA9 19 18              2196         .dw     CHNL_38                                 ; 0x38-39 ignored
   1DAB E6 17              2197         .dw     CHNL_3A                                 ; 0x3A-3B board 5A, else row 0x28 (board 6B)
   1DAD E6 18              2198         .dw     CHNL_3C                                 ; 0x3C-3D board 4A, else row 0x2E (board 4B)
   1DAF AD 17              2199         .dw     PROCCMD                                 ; 0x3E-3F board 1B
                           2200 
   1DB1                    2201 IGNORE:
   1DB1 60            [ 6] 2202         rts
                           2203 ;
                           2204 ;       Memory address codes
                           2205 ;
   1DB2                    2206 PORTTBL:
   1DB2 6A                 2207         .db     0x6A                                    ; 0x26 - board 6A via PULSE_6A
   1DB3 96                 2208         .db     0x96                                    ; 0x28 - board 6B
   1DB4 96                 2209         .db     0x96                                    ; 0x2A - board 6B
   1DB5 8A                 2210         .db     0x8A                                    ; 0x2C - board 3B
   1DB6 8E                 2211         .db     0x8E                                    ; 0x2E - board 4B
   1DB7 69                 2212         .db     0x69                                    ; 0x30 - board 5B via BLINK_5B
   1DB8 80                 2213         .db     0x80                                    ; 0x32 - board 1A
   1DB9 88                 2214         .db     0x88                                    ; 0x34 - board 3A
   1DBA 84                 2215         .db     0x84                                    ; 0x36 - board 2A
   1DBB 00                 2216         .db     0x00                                    ; 0x38
   1DBC 90                 2217         .db     0x90                                    ; 0x3A - board 5A
   1DBD 8C                 2218         .db     0x8C                                    ; 0x3C - board 4A
   1DBE 82                 2219         .db     0x82                                    ; 0x3E - board 1B
   1DBF 86                 2220         .db     0x86                                    ; 0x40 - board 2B
   1DC0 00                 2221         .db     0x00                                    ; 0x42
   1DC1 00                 2222         .db     0x00                                    ; 0x44
                           2223 ;
                           2224 ;       Extended codes for 0x22-0x23
                           2225 ;
   1DC2                    2226 EXTTBL:
   1DC2 9C 01              2227         .db     0x9C,0x01                               ; 0x40, board 8A
   1DC4 98 02              2228         .db     0x98,0x02                               ; 0x41, board 7A
   1DC6 9C 08              2229         .db     0x9C,0x08                               ; 0x42, board 8A
   1DC8 9C 04              2230         .db     0x9C,0x04                               ; 0x43, board 8A
   1DCA 9C 10              2231         .db     0x9C,0x10                               ; 0x44, board 8A
   1DCC 98 04              2232         .db     0x98,0x04                               ; 0x45, board 7A
   1DCE 98 08              2233         .db     0x98,0x08                               ; 0x46, board 7A
   1DD0 9A 20              2234         .db     0x9A,0x20                               ; 0x47, board 7B
   1DD2 9A 40              2235         .db     0x9A,0x40                               ; 0x48, board 7B
   1DD4 9C 20              2236         .db     0x9C,0x20                               ; 0x49, board 8A
   1DD6 9C 40              2237         .db     0x9C,0x40                               ; 0x4A, board 8A
   1DD8 9C 80              2238         .db     0x9C,0x80                               ; 0x4B, board 8A
   1DDA 9A 01              2239         .db     0x9A,0x01                               ; 0x4C, board 7B
   1DDC 9A 08              2240         .db     0x9A,0x08                               ; 0x4D, board 7B
   1DDE 9A 10              2241         .db     0x9A,0x10                               ; 0x4E, board 7B
   1DE0 98 40              2242         .db     0x98,0x40                               ; 0x4F, board 7A
   1DE2 98 80              2243         .db     0x98,0x80                               ; 0x50, board 7A
   1DE4 9A 02              2244         .db     0x9A,0x02                               ; 0x51, board 7B
   1DE6 9A 04              2245         .db     0x9A,0x04                               ; 0x52, board 7B
   1DE8 98 10              2246         .db     0x98,0x10                               ; 0x53, board 7A
   1DEA 98 20              2247         .db     0x98,0x20                               ; 0x54, board 7A
   1DEC 9C 02              2248         .db     0x9C,0x02                               ; 0x55, board 8A
   1DEE 9E 01              2249         .db     0x9E,0x01                               ; 0x56, board 8B
   1DF0 9E 08              2250         .db     0x9E,0x08                               ; 0x57, board 8B
   1DF2 9E 02              2251         .db     0x9E,0x02                               ; 0x58, board 8B
   1DF4 98 01              2252         .db     0x98,0x01                               ; 0x59, board 7A
   1DF6 00 80              2253         .db     0x00,0x80                               ; 0x5A
   1DF8 9E 04              2254         .db     0x9E,0x04                               ; 0x5B, board 8B
   1DFA 9E 10              2255         .db     0x9E,0x10                               ; 0x5C, board 8B
   1DFC 9E 20              2256         .db     0x9E,0x20                               ; 0x5D, board 8B
   1DFE 9E 40              2257         .db     0x9E,0x40                               ; 0x5E, board 8B
   1E00 92 01              2258         .db     0x92,0x01                               ; 0x5F, board 5B
   1E02 00 00              2259         .db     0x00,0x00                               ; 0x60
                           2260 ;
                           2261 ;       8 bytes per command, starting with 0x26, 0x28...
                           2262 ;
   1E04                    2263 CMDTBL:
   1E04 46 45 48 41 4A 4C  2264         .db     'F,'E,'H,'A,'J,'L,'I,'B, 0, 0, 0,'\,'W,'X, 0, 0 ; 0x26, 0x28
        49 42 00 00 00 5C
        57 58 00 00
   1E14 41 46 43 00 00 00  2265         .db     'A,'F,'C, 0, 0, 0, 0, 0,'G,'B,'E,'F,'J,'K, 0, 0 ; 0x2A, 0x2C
        00 00 47 42 45 46
        4A 4B 00 00
   1E24 47 42 43 45 46 4A  2266         .db     'G,'B,'C,'E,'F,'J, 0, 0, 0,'J,'I,'M,'K,'L, 0, 0 ; 0x2E, 0x30
        00 00 00 4A 49 4D
        4B 4C 00 00
   1E34 41 55 43 50 49 4E  2267         .db     'A,'U,'C,'P,'I,'N,'T,'V,'A,'D,'C,'V,'I,'N,'H,'T ; 0x32, 0x34
        54 56 41 44 43 56
        49 4E 48 54
   1E44 41 48 47 50 49 4E  2268         .db     'A,'H,'G,'P,'I,'N,'T,'V, 0, 0, 0, 0, 0, 0, 0, 0 ; 0x36, 0x38
        54 56 00 00 00 00
        00 00 00 00
   1E54 41 44 43 50 46 4E  2269         .db     'A,'D,'C,'P,'F,'N,'K,'L,'A,'H,'L,'D,'I,'N,'T,'V ; 0x3A, 0x3C
        4B 4C 41 48 4C 44
        49 4E 54 56
   1E64 41 44 43 50 49 42  2270         .db     'A,'D,'C,'P,'I,'B, 0, 0,'B,'C,'D,'E,'F,'J, 0, 0 ; 0x3E, 0x40
        00 00 42 43 44 45
        46 4A 00 00
                           2271 ;
                           2272 ;       Gap filled with 0xff here
                           2273 ;
   1FFA                    2274         .org    0x1FFA
                           2275 ;
                           2276 ; vectors
                           2277 ;
   1FFA                    2278 NMIVEC:
   1FFA FF FF              2279             .dw     0xFFFF
   1FFC                    2280 RESETVEC:
   1FFC 66 10              2281             .dw     RESET
   1FFE                    2282 IRQVEC:
   1FFE 00 10              2283             .dw     IRQ
                           2284 
