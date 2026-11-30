                              1 
                              2         .area   region1 (ABS)
                              3 
                              4 ;
                              5 ;       Pizza Time Theatre
                              6 ;       The Beagles/King Program - Sync version
                              7 ;       Version No-start King sync random (7edc)
                              8 ;
                              9 ;       IRQ-driven 1ms timer (6532 U18)
                             10 ;       Started only by "S1" received on the 6850 UART (no PROG button, no auto-run)
                             11 ;       Sends "M2" while waiting, "M1" while playing
                             12 ;       "S2" / "S3" turn all lights on / off
                             13 ;       AGC mic logic included
                             14 ;       "Double seek" to find next track marker
                             15 ;       King animation table (KUPDATE) runs while idle
                             16 ;       Serial protocol commands 0x41-0x4E
                             17 ;       Unified TAPECMD routine
                             18 ;
                             19 ;       No 6850 Master Reset at startup (added in 017-0150-01)
                             20 ;
                             21 
                     0050    22 TIMER_1MS_A     = 0x0050    ; 1ms timer
                     0051    23 TIMER_1MS_B     = 0x0051    ; 1ms timer
                     0052    24 TIMER_1MS_C     = 0x0052    ; 1ms timer
                     0053    25 TIMER_1MS_R     = 0x0053    ; 1ms timer, autoload to 100
                     0054    26 TIMER_100MS_A   = 0x0054    ; 0.1s timer
                     0055    27 TIMER_100MS_B   = 0x0055    ; 0.1s timer
                     0056    28 TIMER_100MS_R   = 0x0056    ; 0.1s timer, autoload to 100
                     0057    29 TIMER_10S       = 0x0057    ; 10s timer
                     0058    30 ZEROCROSS_CTR   = 0x0058    ; zero crossing counter
                     0059    31 TRACK_CTR       = 0x0059    ; track counter
                             32 
                     005B    33 TAPE_BYTE       = 0x005B    ; storage for incoming serial byte (& 0x7F)
                     005C    34 SOL_MASK        = 0x005C    ; bitmask for solenoids
                     005D    35 CURR_CHANNEL    = 0x005D    ; current channel serial byte
                             36 
                     005F    37 AGC_LEVEL       = 0x005F    ; agc mic level
                     0060    38 AGC_ACCUM       = 0x0060    ; agc mic level accumulator
                     0061    39 AGC_SAMPLES     = 0x0061    ; agc mic sample counter
                     0062    40 AGC_GAIN        = 0x0062    ; agc calculated gain value
                     0063    41 CURR_PORT       = 0x0063    ; current channel port address
                     0064    42 TIMER_100MS_C   = 0x0064    ; 0.1s timer
                     0065    43 KTABLE_OFFS     = 0x0065    ; offset into King table
                     0066    44 KTABLE_SEL      = 0x0066    ; select King table
                     0067    45 UART_RBYTE      = 0x0067    ; UART routine recv byte (0 or 1)
                     0068    46 UART_SBYTE      = 0x0068    ; UART routine send byte (0 or 1)
                     0069    47 UART_ADDR       = 0x0069    ; Address of UART send table (2 bytes)
                             48 
                             49         .include "../../include/ptt6502.def"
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
                             50 
   1000                      51         .org    0x1000
                             52 
                             53 ;
                             54 ;       IRQ handler
                             55 ;
   1000                      56 IRQ:
   1000 48            [ 3]   57         pha
   1001 AD 05 02      [ 4]   58         lda     U18_edge_detect_control_DI_pos          ; clear PA7 flag
   1004 AD 85 02      [ 4]   59         lda     U19_edge_detect_control_DI_pos          ; clear PA7 flag
   1007 A9 7D         [ 2]   60         lda     #0x7D                                   ; expire every 125*8=1000us=1ms
   1009 8D 1D 02      [ 4]   61         sta     U18_1D                                  ; div by 8, enable interrupt
   100C A5 50         [ 3]   62         lda     TIMER_1MS_A                             ; 1ms timer
   100E F0 02         [ 4]   63         beq     $50
   1010 C6 50         [ 5]   64         dec     TIMER_1MS_A
   1012                      65 $50:
   1012 A5 51         [ 3]   66         lda     TIMER_1MS_B                             ; 1ms timer
   1014 F0 02         [ 4]   67         beq     $51
   1016 C6 51         [ 5]   68         dec     TIMER_1MS_B
   1018                      69 $51:
   1018 A5 52         [ 3]   70         lda     TIMER_1MS_C                             ; 1ms timer
   101A F0 02         [ 4]   71         beq     $52
   101C C6 52         [ 5]   72         dec     TIMER_1MS_C
   101E                      73 $52:
   101E C6 53         [ 5]   74         dec     TIMER_1MS_R
   1020 D0 24         [ 4]   75         bne     $56
   1022 A9 64         [ 2]   76         lda     #0x64
   1024 85 53         [ 3]   77         sta     TIMER_1MS_R
   1026 A5 54         [ 3]   78         lda     TIMER_100MS_A
   1028 F0 02         [ 4]   79         beq     $53
   102A C6 54         [ 5]   80         dec     TIMER_100MS_A
   102C                      81 $53:
   102C A5 64         [ 3]   82         lda     TIMER_100MS_C
   102E F0 02         [ 4]   83         beq     $54
   1030 C6 64         [ 5]   84         dec     TIMER_100MS_C
   1032                      85 $54:
   1032 A5 55         [ 3]   86         lda     TIMER_100MS_B
   1034 F0 02         [ 4]   87         beq     $55
   1036 C6 55         [ 5]   88         dec     TIMER_100MS_B
   1038                      89 $55:
   1038 C6 56         [ 5]   90         dec     TIMER_100MS_R
   103A D0 0A         [ 4]   91         bne     $56
   103C A9 64         [ 2]   92         lda     #0x64
   103E 85 56         [ 3]   93         sta     TIMER_100MS_R
   1040 A5 57         [ 3]   94         lda     TIMER_10S
   1042 F0 02         [ 4]   95         beq     $56
   1044 C6 57         [ 5]   96         dec     TIMER_10S
   1046                      97 $56:
   1046 68            [ 4]   98         pla
   1047 40            [ 6]   99         rti
                            100 ;
                            101 ;       Main Program Start
                            102 ;
   1048                     103 RESET:
   1048 D8            [ 2]  104         cld                                             ; No decimal mode
   1049 78            [ 2]  105         sei                                             ; Disable interrupts during init
   104A A2 F0         [ 2]  106         ldx     #0xF0                                   ; Stack is at 0x01F0
   104C 9A            [ 2]  107         txs
   104D A9 00         [ 2]  108         lda     #0x00                                   ; Clear RAM
   104F A2 10         [ 2]  109         ldx     #0x10                                   ; from 0x0010 to 0x007F
   1051                     110 ZERORAM:
   1051 95 00         [ 4]  111         sta     RAM_start,x
   1053 E8            [ 2]  112         inx
   1054 E0 80         [ 2]  113         cpx     #0x80
   1056 D0 F9         [ 4]  114         bne     ZERORAM
   1058 A9 00         [ 2]  115         lda     #0x00
   105A 8D 01 03      [ 4]  116         sta     transport_control_reg_a                 ; Clear transport control A, select DDRA
   105D 8D 00 03      [ 4]  117         sta     transport_periph$ddr_reg_a              ; UART data inputs
   1060 8D 81 03      [ 4]  118         sta     audio_control_reg_a                     ; Clear audio control A, select DDRA
   1063 8D 80 03      [ 4]  119         sta     audio_periph$ddr_reg_a                  ; Comparator inputs
   1066 8D 83 03      [ 4]  120         sta     audio_control_reg_b                     ; Clear audio control B
   1069 8D 05 02      [ 4]  121         sta     U18_edge_detect_control_DI_pos          ; Detect PROG button release
   106C 8D 03 03      [ 4]  122         sta     transport_control_reg_b                 ; Clear transport control B, select DDRB
   106F 8D 06 02      [ 4]  123         sta     U18_06                                  ; Enable PROG falling edge irq
   1072 8D 86 02      [ 4]  124         sta     U19_06                                  ; Enable AGC8 falling edge irq
   1075 8D 01 02      [ 4]  125         sta     U18_DDRA                                ; Buttons are inputs
   1078 A9 02         [ 2]  126         lda     #0x02
   107A 8D 81 02      [ 4]  127         sta     U19_DDRA                                ; AGC and MIKESW are inputs, RESET Light output
   107D A9 FF         [ 2]  128         lda     #0xFF
   107F 8D 82 03      [ 4]  129         sta     audio_periph$ddr_reg_b                  ; DAC08 outputs
   1082 8D 03 02      [ 4]  130         sta     U18_DDRB                                ; Button lights are outputs
   1085 8D 83 02      [ 4]  131         sta     U19_DDRB                                ; CPU card lights are outputs
   1088 A9 FC         [ 2]  132         lda     #0xFC
   108A 8D 02 03      [ 4]  133         sta     transport_periph$ddr_reg_b              ; transport control, chip control are outputs, PB1 & PB0 inputs
   108D A9 2E         [ 2]  134         lda     #0x2E
   108F 8D 01 03      [ 4]  135         sta     transport_control_reg_a                 ; transport CA2 is Read strobe (~DDR), set IRQA bit on ~DR low to high 
   1092 8D 03 03      [ 4]  136         sta     transport_control_reg_b                 ; transport CB2 is Write strobe (~THRL), set IRQB bit on CB1 low to high
   1095 A9 3C         [ 2]  137         lda     #0x3C
   1097 8D 81 03      [ 4]  138         sta     audio_control_reg_a                     ; CA2 High - Disable BG Audio
   109A 8D 83 03      [ 4]  139         sta     audio_control_reg_b                     ; CB2 high - Disable Tape Audio
   109D 58            [ 2]  140         cli
   109E 8D 1C 02      [ 4]  141         sta     U18_1C                                  ; start 6532 timer (0x3C x 1us, irq on); IRQ then reloads for 1ms
   10A1 A9 64         [ 2]  142         lda     #0x64
   10A3 85 53         [ 3]  143         sta     TIMER_1MS_R                             ; 100 - init 1 msec master counter
   10A5 A9 18         [ 2]  144         lda     #0x18
   10A7 85 57         [ 3]  145         sta     TIMER_10S                               ; Init a 4 minute timer (never tested - no auto-run)
   10A9 A9 64         [ 2]  146         lda     #0x64
   10AB 85 56         [ 3]  147         sta     TIMER_100MS_R                           ; 100 - init 0.1 sec master counter
   10AD A9 0A         [ 2]  148         lda     #0x0A                                   ; 10
   10AF 85 62         [ 3]  149         sta     AGC_GAIN                                ; Set initial AGC gain value
   10B1 A9 09         [ 2]  150         lda     #0x09
   10B3 8D 02 01      [ 4]  151         sta     UART_02                                 ; 000 010 01
                            152                                                         ;  |   |   |__ div by 16
                            153                                                         ;  |   |______ 7E1
                            154                                                         ;  |__________ all interrupts disabled
   10B6 A9 10         [ 2]  155         lda     #TAPEMODE_STOP
   10B8 20 2E 12      [ 6]  156         jsr     TAPECMD                                 ; STOP tape
   10BB A9 28         [ 2]  157         lda     #0x28                                   ; this will count 4 seconds
   10BD 85 54         [ 3]  158         sta     TIMER_100MS_A
   10BF A9 64         [ 2]  159         lda     #0x64                                   ; reset master timer
   10C1 85 53         [ 3]  160         sta     TIMER_1MS_R
   10C3                     161 $1:
   10C3 A5 54         [ 3]  162         lda     TIMER_100MS_A                           ; do not much for 4 seconds
   10C5 D0 FC         [ 4]  163         bne     $1
   10C7 20 FB 11      [ 6]  164         jsr     INITBRDS
   10CA                     165 REWIND:
   10CA A9 FA         [ 2]  166         lda     #0xFA
   10CC 85 64         [ 3]  167         sta     TIMER_100MS_C
   10CE A9 00         [ 2]  168         lda     #0x00
   10D0 85 65         [ 3]  169         sta     KTABLE_OFFS
   10D2 85 66         [ 3]  170         sta     KTABLE_SEL
   10D4 A9 30         [ 2]  171         lda     #0x30                                   ; unused - overwritten by next instruction
   10D6 A9 40         [ 2]  172         lda     #TAPEMODE_REWIND
   10D8 20 2E 12      [ 6]  173         jsr     TAPECMD                                 ; REWIND tape
   10DB                     174 $22:
   10DB A9 00         [ 2]  175         lda     #0x00
   10DD 85 58         [ 3]  176         sta     ZEROCROSS_CTR                           ; counter to zero
   10DF                     177 $3:
   10DF AD 02 03      [ 4]  178         lda     transport_periph$ddr_reg_b
   10E2 A9 0A         [ 2]  179         lda     #0x0A
   10E4 85 50         [ 3]  180         sta     TIMER_1MS_A                             ; set a 10ms timer
   10E6 E6 58         [ 5]  181         inc     ZEROCROSS_CTR                           ; count transitions
   10E8 A5 58         [ 3]  182         lda     ZEROCROSS_CTR
   10EA C9 64         [ 2]  183         cmp     #0x64
   10EC B0 0F         [ 4]  184         bcs     FINDTRK                                 ; happened 100 times, tape is at the beginning, jump ahead
   10EE                     185 $4:
   10EE 20 ED 13      [ 6]  186         jsr     KUPDATE
   10F1 A5 50         [ 3]  187         lda     TIMER_1MS_A
   10F3 F0 E6         [ 4]  188         beq     $22
   10F5 AD 03 03      [ 4]  189         lda     transport_control_reg_b
   10F8 10 F4         [ 4]  190         bpl     $4
   10FA 4C DF 10      [ 3]  191         jmp     $3
                            192 
                            193 ;
   10FD                     194 FINDTRK:
   10FD A9 20         [ 2]  195         lda     #TAPEMODE_FFWD
   10FF 20 2E 12      [ 6]  196         jsr     TAPECMD                                 ; FFWD tape
   1102 A9 19         [ 2]  197         lda     #0x19
   1104 85 54         [ 3]  198         sta     TIMER_100MS_A                           ; 2.5 secs
   1106 A9 64         [ 2]  199         lda     #0x64
   1108 85 53         [ 3]  200         sta     TIMER_1MS_R
   110A                     201 $5:
   110A 20 ED 13      [ 6]  202         jsr     KUPDATE
   110D A5 54         [ 3]  203         lda     TIMER_100MS_A
   110F D0 F9         [ 4]  204         bne     $5
   1111 A9 00         [ 2]  205         lda     #0x00
   1113 85 59         [ 3]  206         sta     TRACK_CTR
   1115 20 49 12      [ 6]  207         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1118 A9 40         [ 2]  208         lda     #TAPEMODE_REWIND
   111A 20 2E 12      [ 6]  209         jsr     TAPECMD                                 ; REWIND tape
   111D 20 49 12      [ 6]  210         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1120 A9 FA         [ 2]  211         lda     #0xFA
   1122 85 50         [ 3]  212         sta     TIMER_1MS_A
   1124                     213 $30:
   1124 20 ED 13      [ 6]  214         jsr     KUPDATE
   1127 A5 50         [ 3]  215         lda     TIMER_1MS_A
   1129 D0 F9         [ 4]  216         bne     $30                                     ; delay for 250 ms
   112B A9 20         [ 2]  217         lda     #TAPEMODE_FFWD
   112D 20 2E 12      [ 6]  218         jsr     TAPECMD
   1130 20 49 12      [ 6]  219         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1133 E6 59         [ 5]  220         inc     TRACK_CTR
   1135 A9 10         [ 2]  221         lda     #TAPEMODE_STOP
   1137 20 2E 12      [ 6]  222         jsr     TAPECMD                                 ; STOP tape
   113A A9 80         [ 2]  223         lda     #TAPEMODE_PLAY
   113C 20 2E 12      [ 6]  224         jsr     TAPECMD                                 ; PLAY tape
   113F 20 6C 12      [ 6]  225         jsr     WAITCD                                  ; wait for carrier
   1142 A9 10         [ 2]  226         lda     #TAPEMODE_STOP
   1144 20 2E 12      [ 6]  227         jsr     TAPECMD                                 ; STOP Tape
   1147                     228 WAITPLAY:
   1147 A9 5E         [ 2]  229         lda     #<UTABLE_M2
   1149 85 69         [ 3]  230         sta     UART_ADDR
   114B A9 13         [ 2]  231         lda     #>UTABLE_M2
   114D 85 6A         [ 3]  232         sta     UART_ADDR+1                             ; set UTABLE address
   114F 20 A9 13      [ 6]  233         jsr     AGCUPD
   1152 20 ED 13      [ 6]  234         jsr     KUPDATE
   1155 20 D3 12      [ 6]  235         jsr     UARTPROC                                ; send status bytes to UART
   1158 AD 02 01      [ 4]  236         lda     UART_02
   115B 29 05         [ 2]  237         and     #0x05                                   ; status: bit 0 = RDRF (rcv data), bit 2 = DCD
   115D F0 23         [ 4]  238         beq     $46
   115F A5 67         [ 3]  239         lda     UART_RBYTE
   1161 D0 0C         [ 4]  240         bne     $45
   1163 AD 01 01      [ 4]  241         lda     UART_01
   1166 C9 53         [ 2]  242         cmp     #'S                                     ; 'S' - 1st byte of a command?
   1168 D0 18         [ 4]  243         bne     $46
   116A E6 67         [ 5]  244         inc     UART_RBYTE
   116C 4C 82 11      [ 3]  245         jmp     $46
   116F                     246 $45:
   116F A9 00         [ 2]  247         lda     #0x00
   1171 85 67         [ 3]  248         sta     UART_RBYTE
   1173 AD 01 01      [ 4]  249         lda     UART_01
   1176 C9 31         [ 2]  250         cmp     #'1                                     ; '1' - "S1" = start playing
   1178 F0 36         [ 4]  251         beq     STARTPLAY
   117A C9 32         [ 2]  252         cmp     #'2                                     ; '2' - "S2" = all lights on
   117C F0 0A         [ 4]  253         beq     $47
   117E C9 33         [ 2]  254         cmp     #'3                                     ; '3' - "S3" = all lights off
   1180 F0 1B         [ 4]  255         beq     $48
   1182                     256 $46:
   1182 4C 47 11      [ 3]  257         jmp     WAITPLAY
   1185 4C CA 10      [ 3]  258         jmp     REWIND                                  ; unreachable
                            259 ; lights to all ones
   1188                     260 $47:
   1188 A9 FF         [ 2]  261         lda     #0xFF
   118A 85 98         [ 3]  262         sta     board_7_periph$ddr_reg_a
   118C 85 9A         [ 3]  263         sta     board_7_periph$ddr_reg_b
   118E 85 9C         [ 3]  264         sta     board_8_periph$ddr_reg_a
   1190 85 9E         [ 3]  265         sta     board_8_periph$ddr_reg_b
   1192 8D 02 02      [ 4]  266         sta     U18_PORTB
   1195 A9 02         [ 2]  267         lda     #0x02
   1197 8D 80 02      [ 4]  268         sta     U19_PORTA
   119A 4C 47 11      [ 3]  269         jmp     WAITPLAY
                            270 ; lights to all zeros
   119D                     271 $48:
   119D A9 00         [ 2]  272         lda     #0x00
   119F 85 98         [ 3]  273         sta     board_7_periph$ddr_reg_a
   11A1 85 9A         [ 3]  274         sta     board_7_periph$ddr_reg_b
   11A3 85 9C         [ 3]  275         sta     board_8_periph$ddr_reg_a
   11A5 85 9E         [ 3]  276         sta     board_8_periph$ddr_reg_b
   11A7 8D 02 02      [ 4]  277         sta     U18_PORTB
   11AA 8D 80 02      [ 4]  278         sta     U19_PORTA
   11AD 4C 47 11      [ 3]  279         jmp     WAITPLAY
                            280 
                            281 ;   we have been started!
   11B0                     282 STARTPLAY:
   11B0 20 FB 11      [ 6]  283         jsr     INITBRDS
   11B3 A9 5C         [ 2]  284         lda     #<UTABLE_M1
   11B5 85 69         [ 3]  285         sta     UART_ADDR
   11B7 A9 13         [ 2]  286         lda     #>UTABLE_M1
   11B9 85 6A         [ 3]  287         sta     UART_ADDR+1                             ; set UTABLE address
   11BB A9 00         [ 2]  288         lda     #0x00
   11BD 8D 80 02      [ 4]  289         sta     U19_PORTA                               ; turn off RESET button light
   11C0 A9 A0         [ 2]  290         lda     #0xA0
   11C2 8D 02 02      [ 4]  291         sta     U18_PORTB                               ; PROG and NEXT lights on, others off
   11C5 A9 80         [ 2]  292         lda     #TAPEMODE_PLAY
   11C7 20 2E 12      [ 6]  293         jsr     TAPECMD                                 ; PLAY tape
   11CA 20 6C 12      [ 6]  294         jsr     WAITCD                                  ; wait for carrier
   11CD 20 92 12      [ 6]  295         jsr     PLAYTRK                                 ; play a track!
   11D0 20 FB 11      [ 6]  296         jsr     INITBRDS                                ; init the boards
   11D3 A9 80         [ 2]  297         lda     #0x80
   11D5 8D 02 02      [ 4]  298         sta     U18_PORTB                               ; turn off all but PROG light
   11D8 E6 59         [ 5]  299         inc     TRACK_CTR                               ; track counter
   11DA A5 59         [ 3]  300         lda     TRACK_CTR
   11DC C9 1A         [ 2]  301         cmp     #0x1A                                   ; 26?
   11DE 90 03         [ 4]  302         bcc     NEXTTRK
   11E0 4C CA 10      [ 3]  303         jmp     REWIND                                  ; rewind the tape after the total number of tracks are done
                            304 
   11E3                     305 NEXTTRK:
   11E3 A9 00         [ 2]  306         lda     #0x00
   11E5 85 65         [ 3]  307         sta     KTABLE_OFFS
   11E7 85 66         [ 3]  308         sta     KTABLE_SEL
   11E9 A9 FA         [ 2]  309         lda     #0xFA
   11EB 85 64         [ 3]  310         sta     TIMER_100MS_C
   11ED 20 6C 12      [ 6]  311         jsr     WAITCD                                  ; wait for carrier
   11F0 A9 10         [ 2]  312         lda     #TAPEMODE_STOP
   11F2 20 2E 12      [ 6]  313         jsr     TAPECMD                                 ; STOP tape
   11F5 20 60 13      [ 6]  314         jsr     AGCMICRD                                ; Read the AGC mic level
   11F8 4C 47 11      [ 3]  315         jmp     WAITPLAY
                            316 ;
                            317 ;       Init boards
                            318 ;
   11FB                     319 INITBRDS:
   11FB A9 3C         [ 2]  320         lda     #0x3C
   11FD 8D 83 03      [ 4]  321         sta     audio_control_reg_b                     ; CB2 High (Disable Tape Audio)
   1200 A9 34         [ 2]  322         lda     #0x34
   1202 8D 81 03      [ 4]  323         sta     audio_control_reg_a                     ; CA2 Low (Enable BG Audio)
   1205 A2 00         [ 2]  324         ldx     #0x00
   1207                     325 NEXTBRD:
   1207 A9 30         [ 2]  326         lda     #0x30
   1209 95 81         [ 4]  327         sta     board_1_control_reg_a,x                 ; boardX CA2 low, DDR select
   120B 95 83         [ 4]  328         sta     board_1_control_reg_b,x                 ; boardX CB2 low, DDR select
   120D A9 FF         [ 2]  329         lda     #0xFF
   120F 95 80         [ 4]  330         sta     board_1_periph$ddr_reg_a,x              ; all A pins to outputs
   1211 95 82         [ 4]  331         sta     board_1_periph$ddr_reg_b,x              ; all B pins to outputs
   1213 A9 34         [ 2]  332         lda     #0x34
   1215 95 81         [ 4]  333         sta     board_1_control_reg_a,x                 ; A peripheral selected
   1217 95 83         [ 4]  334         sta     board_1_control_reg_b,x                 ; B peripheral selected
   1219 A9 00         [ 2]  335         lda     #0x00
   121B 95 80         [ 4]  336         sta     board_1_periph$ddr_reg_a,x              ; A solenoids off
   121D 95 82         [ 4]  337         sta     board_1_periph$ddr_reg_b,x              ; B solenoids off
   121F E8            [ 2]  338         inx
   1220 E8            [ 2]  339         inx
   1221 E8            [ 2]  340         inx
   1222 E8            [ 2]  341         inx
   1223 E0 20         [ 2]  342         cpx     #0x20                                   ; do for boards 1-8
   1225 90 E0         [ 4]  343         bcc     NEXTBRD
   1227 A9 00         [ 2]  344         lda     #0x00                                   ; bug fix!
   1229 85 5D         [ 3]  345         sta     CURR_CHANNEL                            ; reset current channel serial byte
   122B 85 63         [ 3]  346         sta     CURR_PORT                               ; reset current channel port address
   122D 60            [ 6]  347         rts
                            348 ;
                            349 ;       Send Transport command for 0.250 sec
                            350 ;       (Unified)
                            351 ;
   122E                     352 TAPECMD:
   122E 8D 02 03      [ 4]  353         sta     transport_periph$ddr_reg_b              ; enable output line
   1231 A9 FA         [ 2]  354         lda     #0xFA
   1233 85 50         [ 3]  355         sta     TIMER_1MS_A
   1235                     356 $6:
   1235 20 ED 13      [ 6]  357         jsr     KUPDATE                                 ; housekeeping
   1238 A5 50         [ 3]  358         lda     TIMER_1MS_A
   123A D0 F9         [ 4]  359         bne     $6
   123C AD 02 03      [ 4]  360         lda     transport_periph$ddr_reg_b
   123F 29 60         [ 2]  361         and     #TAPEMODE_REWIND | #TAPEMODE_FFWD       ; Is it a REWIND or FFWD?
   1241 D0 05         [ 4]  362         bne     $31                                     ; Yes, go to exit
   1243 A9 00         [ 2]  363         lda     #0x00                                   ; else unassert STOP or PLAY
   1245 8D 02 03      [ 4]  364         sta     transport_periph$ddr_reg_b              ; and then exit
   1248                     365 $31:
   1248 60            [ 6]  366         rts
                            367 ;
                            368 ;       Wait for tone during Fast Forward, signaling beginning of track
                            369 ;       (50Hz or above, for 33 zero crossing) 
                            370 ;
   1249                     371 WAITTONE:
   1249 A9 00         [ 2]  372         lda     #0x00
   124B 85 58         [ 3]  373         sta     ZEROCROSS_CTR
   124D                     374 $8:
   124D AD 02 03      [ 4]  375         lda     transport_periph$ddr_reg_b
   1250 A9 0A         [ 2]  376         lda     #0x0A
   1252 85 50         [ 3]  377         sta     TIMER_1MS_A                             ; 10 msec
   1254 E6 58         [ 5]  378         inc     ZEROCROSS_CTR
   1256 A5 58         [ 3]  379         lda     ZEROCROSS_CTR
   1258 C9 21         [ 2]  380         cmp     #0x21                                   ; wait for 33 rising edges, each within 10ms window
   125A B0 0F         [ 4]  381         bcs     $10                                     ; timeout - exit
   125C                     382 $9:
   125C 20 ED 13      [ 6]  383         jsr     KUPDATE
   125F A5 50         [ 3]  384         lda     TIMER_1MS_A
   1261 F0 E6         [ 4]  385         beq     WAITTONE                                ; 10 msec done yet? then loop
   1263 AD 03 03      [ 4]  386         lda     transport_control_reg_b                 ; transport CB1 rising edge?
   1266 10 F4         [ 4]  387         bpl     $9                                      ; if not, extend the looping
   1268 4C 4D 12      [ 3]  388         jmp     $8                                      ; else loop but keep timeout going
                            389 
   126B                     390 $10:
   126B 60            [ 6]  391         rts
                            392 ;
                            393 ;       Wait for carrier / start of data
                            394 ;
                            395 
                            396 ; Wait for 250ms
   126C                     397 WAITCD:
   126C A9 FA         [ 2]  398         lda     #0xFA
   126E 85 50         [ 3]  399         sta     TIMER_1MS_A                             ; 250 msec
   1270                     400 $11:
   1270 20 ED 13      [ 6]  401         jsr     KUPDATE
   1273 A5 50         [ 3]  402         lda     TIMER_1MS_A
   1275 D0 F9         [ 4]  403         bne     $11
                            404 
                            405 ; Wait for 160ms of consecutive zero crossings
   1277                     406 $12:
   1277 20 ED 13      [ 6]  407         jsr     KUPDATE
   127A AD 02 03      [ 4]  408         lda     transport_periph$ddr_reg_b
   127D 6A            [ 2]  409         ror
   127E 90 F7         [ 4]  410         bcc     $12
   1280 A9 A0         [ 2]  411         lda     #0xA0                                   ; 160 msec
   1282 85 50         [ 3]  412         sta     TIMER_1MS_A
                            413 
                            414 
   1284                     415 $13:
   1284 20 ED 13      [ 6]  416         jsr     KUPDATE
   1287 AD 02 03      [ 4]  417         lda     transport_periph$ddr_reg_b
   128A 6A            [ 2]  418         ror
   128B 90 EA         [ 4]  419         bcc     $12
   128D A5 50         [ 3]  420         lda     TIMER_1MS_A
   128F D0 F3         [ 4]  421         bne     $13
   1291 60            [ 6]  422         rts
                            423 ;
                            424 ;       Play a track
                            425 ;
   1292                     426 PLAYTRK:
   1292 AD 00 03      [ 4]  427         lda     transport_periph$ddr_reg_a
   1295 A9 40         [ 2]  428         lda     #0x40
   1297 85 82         [ 3]  429         sta     board_1_periph$ddr_reg_b                ; only Board 1 PB6 on
   1299 85 86         [ 3]  430         sta     board_2_periph$ddr_reg_b                ; only Board 2 PB6 on
   129B 85 8A         [ 3]  431         sta     board_3_periph$ddr_reg_b                ; only Board 3 PB6 on
   129D 85 8E         [ 3]  432         sta     board_4_periph$ddr_reg_b                ; only Board 4 PB6 on
   129F A9 3C         [ 2]  433         lda     #0x3C
   12A1 8D 81 03      [ 4]  434         sta     audio_control_reg_a                     ; CA2 High (Disable Other Audio)
   12A4 A9 34         [ 2]  435         lda     #0x34
   12A6 8D 83 03      [ 4]  436         sta     audio_control_reg_b                     ; CB2 Low (Enable Tape Audio)
   12A9 A9 60         [ 2]  437         lda     #0x60
   12AB 85 82         [ 3]  438         sta     board_1_periph$ddr_reg_b                ; ???
   12AD                     439 $14:
   12AD AD 02 03      [ 4]  440         lda     transport_periph$ddr_reg_b
   12B0 4A            [ 2]  441         lsr     a
   12B1 90 11         [ 4]  442         bcc     LOSTCD                                  ; b0=0, no carrier, exit
   12B3 20 D3 12      [ 6]  443         jsr     UARTPROC                                ; send status bytes to UART
   12B6 20 A9 13      [ 6]  444         jsr     AGCUPD
   12B9 AD 01 03      [ 4]  445         lda     transport_control_reg_a                 ; Did we get a byte?
   12BC 10 EF         [ 4]  446         bpl     $14                                     ; No, loop
   12BE 20 F3 12      [ 6]  447         jsr     PROTOHAND                               ; Yes, Process Incoming Byte
   12C1 4C AD 12      [ 3]  448         jmp     $14
                            449 
                            450 ;       Lost carrier - wait 100 msec for more data before giving up
   12C4                     451 LOSTCD:
   12C4 A9 64         [ 2]  452         lda     #0x64                                   ; 100 msec
   12C6 85 50         [ 3]  453         sta     TIMER_1MS_A
   12C8                     454 $15:
   12C8 AD 02 03      [ 4]  455         lda     transport_periph$ddr_reg_b
   12CB 4A            [ 2]  456         lsr
   12CC B0 C4         [ 4]  457         bcs     PLAYTRK                                 ; carrier
   12CE A5 50         [ 3]  458         lda     TIMER_1MS_A
   12D0 D0 F6         [ 4]  459         bne     $15
   12D2 60            [ 6]  460         rts
                            461 ;
                            462 ;   Send UART status: each call sends the next byte of the 2-byte
                            463 ;   table at UART_ADDR ("M1" or "M2") if the 6850 transmitter is empty
                            464 ;
   12D3                     465 UARTPROC:
   12D3 AD 02 01      [ 4]  466         lda     UART_02                                 ; read 6850 status
   12D6 29 02         [ 2]  467         and     #0x02                                   ; status bit 1 = TDRE (transmit data register empty)
   12D8 F0 18         [ 4]  468         beq     $42                                     ; not empty, return
   12DA A5 68         [ 3]  469         lda     UART_SBYTE                              ; else, check byte number
   12DC D0 09         [ 4]  470         bne     $40
   12DE A0 00         [ 2]  471         ldy     #0x00
   12E0 B1 69         [ 6]  472         lda     [UART_ADDR],y                           ; send first byte
   12E2 E6 68         [ 5]  473         inc     UART_SBYTE
   12E4 4C EF 12      [ 3]  474         jmp     $41
   12E7                     475 $40:
   12E7 A9 00         [ 2]  476         lda     #0x00
   12E9 85 68         [ 3]  477         sta     UART_SBYTE
   12EB A0 01         [ 2]  478         ldy     #0x01
   12ED B1 69         [ 6]  479         lda     [UART_ADDR],y                           ; send second byte
   12EF                     480 $41:
   12EF 8D 01 01      [ 4]  481         sta     UART_01
   12F2                     482 $42:
   12F2 60            [ 6]  483         rts
                            484 ;
                            485 ; Protocol handler
                            486 ;
   12F3                     487 PROTOHAND:
   12F3 AD 00 03      [ 4]  488         lda     transport_periph$ddr_reg_a
   12F6                     489 PROCBYTE:
   12F6 29 7F         [ 2]  490         and     #0x7F                                   ; insure data is ASCII
   12F8 85 5B         [ 3]  491         sta     TAPE_BYTE                               ; store it here
   12FA 29 7E         [ 2]  492         and     #0x7E                                   ; ignore bottom bit
   12FC C9 22         [ 2]  493         cmp     #0x22                                   ; is it 0x22 or 0x23?
   12FE F0 3A         [ 4]  494         beq     PROCCHNL                                ; if so, process as channel
   1300 C9 32         [ 2]  495         cmp     #0x32                                   ; is it < 0x32 ?
   1302 90 4F         [ 4]  496         bcc     $18                                     ; ignore it
   1304 C9 3A         [ 2]  497         cmp     #0x3A                                   ; is it < 0x3A
   1306 90 32         [ 4]  498         bcc     PROCCHNL                                ; process as channel (0x32 to 0x39)
   1308 A5 5B         [ 3]  499         lda     TAPE_BYTE
   130A C9 41         [ 2]  500         cmp     #0x41                                   ; is it < 0x41?
   130C 90 45         [ 4]  501         bcc     $18                                     ; ignore it
   130E C9 4F         [ 2]  502         cmp     #0x4F                                   ; is it >= 0x4F?
   1310 B0 41         [ 4]  503         bcs     $18                                     ; ignore it
   1312 A6 63         [ 3]  504         ldx     CURR_PORT                               ; X = current board address
   1314 38            [ 2]  505         sec                                             ; (it's 0x41 to 0x4E)
   1315 E9 41         [ 2]  506         sbc     #0x41                                   ; subtract 0x41
   1317 C9 08         [ 2]  507         cmp     #0x08
   1319 90 02         [ 4]  508         bcc     $16                                     ; process as command
   131B E8            [ 2]  509         inx
   131C E8            [ 2]  510         inx
   131D                     511 $16:
   131D 29 07         [ 2]  512         and     #0x07                                   ; lookup bitmask in A
   131F A8            [ 2]  513         tay
   1320 B9 54 13      [ 5]  514         lda     MASKTBL,y
   1323 85 5C         [ 3]  515         sta     SOL_MASK                                ; store mask in SOL_MASK
   1325 A5 5D         [ 3]  516         lda     CURR_CHANNEL
   1327 4A            [ 2]  517         lsr     a                                       ; get on/off in carry
   1328 B0 09         [ 4]  518         bcs     $17                                     ; if on, jump
   132A A5 5C         [ 3]  519         lda     SOL_MASK
   132C 49 FF         [ 2]  520         eor     #0xFF
   132E 35 00         [ 4]  521         and     RAM_start,x
   1330 95 00         [ 4]  522         sta     RAM_start,x                             ; turn off solenoid
   1332 60            [ 6]  523         rts
                            524 ;
   1333                     525 $17:
   1333 A5 5C         [ 3]  526         lda     SOL_MASK
   1335 15 00         [ 4]  527         ora     RAM_start,x
   1337 95 00         [ 4]  528         sta     RAM_start,x                             ; turn on solenoid
   1339 60            [ 6]  529         rts
                            530 ;
   133A                     531 PROCCHNL:
   133A A5 5B         [ 3]  532         lda     TAPE_BYTE                               ; put channel byte in CURR_CHANNEL
   133C 85 5D         [ 3]  533         sta     CURR_CHANNEL
   133E 29 7E         [ 2]  534         and     #0x7E
   1340 C9 22         [ 2]  535         cmp     #0x22
   1342 D0 05         [ 4]  536         bne     CONVCHNL
   1344 A9 98         [ 2]  537         lda     #0x98                                   ; process 0x22 or 0x23
   1346 85 63         [ 3]  538         sta     CURR_PORT                               ; set this to 0x98 - board 7
   1348 60            [ 6]  539         rts
                            540 ;
   1349                     541 CONVCHNL:
   1349 38            [ 2]  542         sec                                             ; process channel
   134A E9 32         [ 2]  543         sbc     #0x32
   134C 0A            [ 2]  544         asl     a
   134D 18            [ 2]  545         clc
   134E 69 80         [ 2]  546         adc     #0x80
   1350 85 63         [ 3]  547         sta     CURR_PORT                               ; (X-0x32) * 2 + 0x80
   1352 60            [ 6]  548         rts
   1353                     549 $18:
   1353 60            [ 6]  550         rts
                            551 ;
                            552 ; bit mask table
                            553 ;
   1354                     554 MASKTBL:
   1354 01 02 04 08         555         .byte   0x01,0x02,0x04,0x08
   1358 10 20 40 80         556         .byte   0x10,0x20,0x40,0x80
                            557 ;
                            558 ; This table is referenced by UART code
                            559 ;
   135C                     560 UTABLE_M1:
   135C 4D 31               561         .byte   'M,'1                                   ; M1
   135E                     562 UTABLE_M2:
   135E 4D 32               563         .byte   'M,'2                                   ; M2
                            564 ;
                            565 ;       Read the AGC mic level
                            566 ;       Take the average of 8 samples, and put it into AGC_LEVEL (range is 0 to 8)
                            567 ;
   1360                     568 AGCMICRD:
   1360 A9 00         [ 2]  569         lda     #0x00
   1362 85 60         [ 3]  570         sta     AGC_ACCUM                               ; init final agc value
   1364 85 61         [ 3]  571         sta     AGC_SAMPLES                             ; init agc sample counter
   1366 A9 0A         [ 2]  572         lda     #0x0A
   1368 85 54         [ 3]  573         sta     TIMER_100MS_A                           ; Start a 1 second timer
   136A A9 64         [ 2]  574         lda     #0x64
   136C 85 53         [ 3]  575         sta     TIMER_1MS_R
   136E                     576 $23:
   136E 20 ED 13      [ 6]  577         jsr     KUPDATE                                 ; housekeeping
   1371 A5 54         [ 3]  578         lda     TIMER_100MS_A
   1373 D0 F9         [ 4]  579         bne     $23                                     ; if 1 sec, do housekeeping
   1375 A9 0A         [ 2]  580         lda     #0x0A
   1377 85 54         [ 3]  581         sta     TIMER_100MS_A
   1379 A9 64         [ 2]  582         lda     #0x64
   137B 85 53         [ 3]  583         sta     TIMER_1MS_R                             ; reset timer
   137D A5 61         [ 3]  584         lda     AGC_SAMPLES
   137F C9 08         [ 2]  585         cmp     #0x08                                   ; 8 samples?
   1381 F0 15         [ 4]  586         beq     $27
   1383 E6 61         [ 5]  587         inc     AGC_SAMPLES                             ; increment the sample counter
   1385 A2 09         [ 2]  588         ldx     #0x09
   1387 38            [ 2]  589         sec
   1388 AD 80 03      [ 4]  590         lda     audio_periph$ddr_reg_a                  ; read the agc mic level
   138B                     591 $24:                                                    ; read the most significant high bit
   138B 2A            [ 2]  592         rol     a
   138C CA            [ 2]  593         dex
   138D 90 FC         [ 4]  594         bcc     $24
   138F 18            [ 2]  595         clc
   1390 8A            [ 2]  596         txa                                             ; 8=high bit7, 0=no high bits
   1391 65 60         [ 3]  597         adc     AGC_ACCUM                               ; add it into AGC_ACCUM (do this 8 times)
   1393 85 60         [ 3]  598         sta     AGC_ACCUM
   1395 4C 6E 13      [ 3]  599         jmp     $23
                            600 ;
   1398                     601 $27:
   1398 46 60         [ 5]  602         lsr     AGC_ACCUM                               ; divide by 8 (average of 8 samples)
   139A 46 60         [ 5]  603         lsr     AGC_ACCUM
   139C 46 60         [ 5]  604         lsr     AGC_ACCUM
   139E A5 60         [ 3]  605         lda     AGC_ACCUM
   13A0 85 5F         [ 3]  606         sta     AGC_LEVEL                               ; store agc value in AGC_LEVEL
   13A2 A9 00         [ 2]  607         lda     #0x00
   13A4 85 60         [ 3]  608         sta     AGC_ACCUM                               ; clear these 2 and return
   13A6 85 61         [ 3]  609         sta     AGC_SAMPLES
   13A8 60            [ 6]  610         rts
                            611 ;
                            612 ;        Do AGC Mic Logic
                            613 ;
   13A9                     614 AGCUPD:
   13A9 AD 80 02      [ 4]  615         lda     U19_PORTA                               ; read AGC knob
   13AC 49 FF         [ 2]  616         eor     #0xFF                                   ; invert the bits
   13AE 4A            [ 2]  617         lsr     a                                       ; get into lower nibble
   13AF 4A            [ 2]  618         lsr     a
   13B0 4A            [ 2]  619         lsr     a
   13B1 4A            [ 2]  620         lsr     a
   13B2 18            [ 2]  621         clc
   13B3 65 5F         [ 3]  622         adc     AGC_LEVEL                               ; add audio level to it
   13B5 AA            [ 2]  623         tax
   13B6 BD DC 13      [ 5]  624         lda     AGCTABLE,x                              ; and get the table value
   13B9 85 62         [ 3]  625         sta     AGC_GAIN                                ; store this value in AGC_GAIN
   13BB A5 52         [ 3]  626         lda     TIMER_1MS_C                             ; 10ms timer expired?
   13BD D0 16         [ 4]  627         bne     $26                                     ; no, just update CPU Leds
   13BF A9 0A         [ 2]  628         lda     #0x0A
   13C1 85 52         [ 3]  629         sta     TIMER_1MS_C                             ; restart 10ms timer
   13C3 A5 62         [ 3]  630         lda     AGC_GAIN                                ; every 10ms, adjust gain by 1 if needed
   13C5 CD 82 03      [ 4]  631         cmp     audio_periph$ddr_reg_b                  ; compare with current value
   13C8 90 08         [ 4]  632         bcc     $25
   13CA F0 09         [ 4]  633         beq     $26
   13CC EE 82 03      [ 6]  634         inc     audio_periph$ddr_reg_b                  ; increase value
   13CF 4C D5 13      [ 3]  635         jmp     $26
                            636 ;
   13D2                     637 $25:
   13D2 CE 82 03      [ 6]  638         dec     audio_periph$ddr_reg_b                  ; decrease value
   13D5                     639 $26:
   13D5 AD 82 03      [ 4]  640         lda     audio_periph$ddr_reg_b                  ; update CPU leds with value
   13D8 8D 82 02      [ 4]  641         sta     U19_PORTB
   13DB 60            [ 6]  642         rts
                            643 ;
                            644 ;       AGC table
                            645 ;
   13DC                     646 AGCTABLE:
   13DC 03 04 06 08         647         .db     0x03, 0x04, 0x06, 0x08
   13E0 10 16 20 2D         648         .db     0x10, 0x16, 0x20, 0x2D
   13E4 40 5A 80 BF         649         .db     0x40, 0x5A, 0x80, 0xBF
   13E8 FF FF FF FF         650         .db     0xFF, 0xFF, 0xFF, 0xFF
   13EC FF                  651         .db     0xFF
                            652 ;
                            653 ;       Process King Tables
                            654 ;
   13ED                     655 KUPDATE:
   13ED A5 65         [ 3]  656         lda     KTABLE_OFFS
   13EF AA            [ 2]  657         tax                                             ; KTABLE_OFFS - table offset
   13F0 A5 66         [ 3]  658         lda     KTABLE_SEL                              ; if KTABLE_SEL != 0   
   13F2 D0 37         [ 4]  659         bne     $38                                     ; goto other table                                  
   13F4 BD 59 14      [ 5]  660         lda     KTABLE1,x                               ; else read byte
   13F7 C9 FE         [ 2]  661         cmp     #0xFE                                   ; if it's 0xFE
   13F9 F0 27         [ 4]  662         beq     $37                                     ; goto next table
   13FB C9 FF         [ 2]  663         cmp     #0xFF                                   ; if it's not 0xFF
   13FD D0 0B         [ 4]  664         bne     $35                                     ; check the long timer
   13FF A9 00         [ 2]  665         lda     #0x00                                   ; if it is 0xFF
   1401 85 65         [ 3]  666         sta     KTABLE_OFFS                             ; else clear KTABLE_OFFS
   1403 A9 FA         [ 2]  667         lda     #0xFA   
   1405 85 64         [ 3]  668         sta     TIMER_100MS_C                           ; init 25 second timer
   1407 4C 21 14      [ 3]  669         jmp     $36                                     ; and return
   140A                     670 $35:
   140A C5 64         [ 3]  671         cmp     TIMER_100MS_C
   140C D0 13         [ 4]  672         bne     $36                                     ; if it's not time, return
   140E BD 5A 14      [ 5]  673         lda     KTABLE1+1,x                             ; use two bytes from this table
   1411 20 F6 12      [ 6]  674         jsr     PROCBYTE
   1414 BD 5B 14      [ 5]  675         lda     KTABLE1+2,x
   1417 20 F6 12      [ 6]  676         jsr     PROCBYTE
   141A A5 65         [ 3]  677         lda     KTABLE_OFFS
   141C 18            [ 2]  678         clc
   141D 69 03         [ 2]  679         adc     #0x03
   141F 85 65         [ 3]  680         sta     KTABLE_OFFS                             ; add 3 to KTABLE_OFFS and return
   1421                     681 $36:
   1421 60            [ 6]  682         rts
   1422                     683 $37:
   1422 E6 66         [ 5]  684         inc     KTABLE_SEL                              ; add 1 to KTABLE_SEL
   1424 A9 00         [ 2]  685         lda     #0x00
   1426 85 65         [ 3]  686         sta     KTABLE_OFFS                             ; clear KTABLE_OFFS
   1428 4C 21 14      [ 3]  687         jmp     $36                                     ; return
   142B                     688 $38:
   142B BD 43 15      [ 5]  689         lda     KTABLE2,x
   142E C9 FF         [ 2]  690         cmp     #0xFF
   1430 D0 0D         [ 4]  691         bne     $39
   1432 A9 00         [ 2]  692         lda     #0x00
   1434 85 65         [ 3]  693         sta     KTABLE_OFFS
   1436 85 66         [ 3]  694         sta     KTABLE_SEL
   1438 A9 FA         [ 2]  695         lda     #0xFA
   143A 85 64         [ 3]  696         sta     TIMER_100MS_C
   143C 4C 21 14      [ 3]  697         jmp     $36
   143F                     698 $39:
   143F C5 64         [ 3]  699         cmp     TIMER_100MS_C
   1441 D0 DE         [ 4]  700         bne     $36
   1443 BD 44 15      [ 5]  701         lda     KTABLE2+1,x
   1446 20 F6 12      [ 6]  702         jsr     PROCBYTE
   1449 BD 45 15      [ 5]  703         lda     KTABLE2+2,x
   144C 20 F6 12      [ 6]  704         jsr     PROCBYTE
   144F A5 65         [ 3]  705         lda     KTABLE_OFFS
   1451 18            [ 2]  706         clc
   1452 69 03         [ 2]  707         adc     #0x03
   1454 85 65         [ 3]  708         sta     KTABLE_OFFS
   1456 4C 21 14      [ 3]  709         jmp     $36
                            710 ;
                            711 ;       Table of bytes to process
                            712 ;
   1459                     713 KTABLE1:
   1459 F5 35 49 F5 35 4A   714         .byte   0xF5,0x35,0x49, 0xF5,0x35,0x4A, 0xEE,0x35,0x46, 0xEB,0x33,0x46 
        EE 35 46 EB 33 46
   1465 E9 32 46 E9 33 42   715         .byte   0xE9,0x32,0x46, 0xE9,0x33,0x42, 0xE8,0x33,0x46, 0xE7,0x32,0x46
        E8 33 46 E7 32 46
   1471 E6 33 46 E5 32 46   716         .byte   0xE6,0x33,0x46, 0xE5,0x32,0x46, 0xE4,0x33,0x46, 0xE3,0x32,0x46
        E4 33 46 E3 32 46
   147D E2 33 46 E1 32 46   717         .byte   0xE2,0x33,0x46, 0xE1,0x32,0x46, 0xE0,0x33,0x46, 0xDF,0x32,0x46
        E0 33 46 DF 32 46
   1489 DE 33 46 DD 32 46   718         .byte   0xDE,0x33,0x46, 0xDD,0x32,0x46, 0xDD,0x34,0x46, 0xDC,0x33,0x46
        DD 34 46 DC 33 46
   1495 DB 32 46 DB 35 46   719         .byte   0xDB,0x32,0x46, 0xDB,0x35,0x46, 0xDA,0x33,0x46, 0xD9,0x32,0x46
        DA 33 46 D9 32 46
   14A1 D1 32 42 C6 33 47   720         .byte   0xD1,0x32,0x42, 0xC6,0x33,0x47, 0xC6,0x33,0x43, 0xC5,0x32,0x47
        C6 33 43 C5 32 47
   14AD C3 34 46 C2 33 47   721         .byte   0xC3,0x34,0x46, 0xC2,0x33,0x47, 0xC1,0x32,0x47, 0xC0,0x35,0x46
        C1 32 47 C0 35 46
   14B9 B9 34 46 B9 32 43   722         .byte   0xB9,0x34,0x46, 0xB9,0x32,0x43, 0xB7,0x35,0x46, 0xB7,0x33,0x42
        B7 35 46 B7 33 42
   14C5 B3 33 46 B2 32 46   723         .byte   0xB3,0x33,0x46, 0xB2,0x32,0x46, 0xA8,0x32,0x42, 0x9D,0x33,0x47
        A8 32 42 9D 33 47
   14D1 9C 32 47 9B 33 47   724         .byte   0x9C,0x32,0x47, 0x9B,0x33,0x47, 0x9A,0x32,0x47, 0x9A,0x34,0x46
        9A 32 47 9A 34 46
   14DD 99 33 47 99 33 43   725         .byte   0x99,0x33,0x47, 0x99,0x33,0x43, 0x99,0x35,0x46, 0x98,0x32,0x47
        99 35 46 98 32 47
   14E9 97 33 47 94 32 47   726         .byte   0x97,0x33,0x47, 0x94,0x32,0x47, 0x93,0x33,0x47, 0x92,0x32,0x47
        93 33 47 92 32 47
   14F5 91 33 47 90 32 47   727         .byte   0x91,0x33,0x47, 0x90,0x32,0x47, 0x87,0x33,0x42, 0x86,0x32,0x43
        87 33 42 86 32 43
   1501 7D 33 46 7C 32 46   728         .byte   0x7D,0x33,0x46, 0x7C,0x32,0x46, 0x77,0x32,0x42, 0x77,0x34,0x46
        77 32 42 77 34 46
   150D 75 32 43 75 35 46   729         .byte   0x75,0x32,0x43, 0x75,0x35,0x46, 0x6A,0x33,0x46, 0x69,0x32,0x46
        6A 33 46 69 32 46
   1519 67 33 46 66 32 46   730         .byte   0x67,0x33,0x46, 0x66,0x32,0x46, 0x66,0x32,0x43, 0x65,0x34,0x46
        66 32 43 65 34 46
   1525 62 35 46 62 33 42   731         .byte   0x62,0x35,0x46, 0x62,0x33,0x42, 0x56,0x33,0x46, 0x55,0x32,0x46
        56 33 46 55 32 46
   1531 55 32 42 54 33 46   732         .byte   0x55,0x32,0x42, 0x54,0x33,0x46, 0x53,0x32,0x46, 0x52,0x33,0x46
        53 32 46 52 33 46
   153D 51 32 46 FE FE FE   733         .byte   0x51,0x32,0x46, 0xFE,0xFE,0xFE
                            734 
   1543                     735 KTABLE2:
   1543 50 33 46 4F 32 46   736         .byte   0x50,0x33,0x46, 0x4F,0x32,0x46, 0x4E,0x33,0x46, 0x4E,0x33,0x42
        4E 33 46 4E 33 42
   154F 4D 32 46 4C 33 46   737         .byte   0x4D,0x32,0x46, 0x4C,0x33,0x46, 0x4B,0x32,0x46, 0x40,0x34,0x46
        4B 32 46 40 34 46
   155B 3E 35 46 3C 33 47   738         .byte   0x3E,0x35,0x46, 0x3C,0x33,0x47, 0x3B,0x32,0x47, 0x3A,0x33,0x47
        3B 32 47 3A 33 47
   1567 39 32 47 32 32 42   739         .byte   0x39,0x32,0x47, 0x32,0x32,0x42, 0x29,0x34,0x46, 0x28,0x32,0x47
        29 34 46 28 32 47
   1573 27 35 46 26 33 43   740         .byte   0x27,0x35,0x46, 0x26,0x33,0x43, 0x23,0x33,0x47, 0x22,0x32,0x47
        23 33 47 22 32 47
   157F 1E 33 42 1D 32 43   741         .byte   0x1E,0x33,0x42, 0x1D,0x32,0x43, 0x1B,0x33,0x47, 0x1A,0x32,0x47
        1B 33 47 1A 32 47
   158B 19 33 47 18 32 47   742         .byte   0x19,0x33,0x47, 0x18,0x32,0x47, 0x17,0x34,0x46, 0x17,0x33,0x47
        17 34 46 17 33 47
   1597 17 32 42 16 32 47   743         .byte   0x17,0x32,0x42, 0x16,0x32,0x47, 0x15,0x35,0x46, 0x15,0x33,0x43
        15 35 46 15 33 43
   15A3 08 32 43 03 33 46   744         .byte   0x08,0x32,0x43, 0x03,0x33,0x46, 0x02,0x32,0x46, 0x02,0x34,0x46
        02 32 46 02 34 46
   15AF FF FF FF FF FF FF   745         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
                            746 
   1FFA                     747         .org    0x1FFA
                            748         ;
                            749         ; vectors
                            750         ;
   1FFA                     751 NMIVEC:
   1FFA FF FF               752         .dw     0xFFFF
   1FFC                     753 RESETVEC:
   1FFC 48 10               754         .dw     RESET
   1FFE                     755 IRQVEC:
   1FFE 00 10               756         .dw     IRQ
