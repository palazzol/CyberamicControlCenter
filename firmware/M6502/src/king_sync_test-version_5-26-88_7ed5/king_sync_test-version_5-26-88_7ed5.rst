                              1 
                              2         .area   region1 (ABS)
                              3 
                              4 ;
                              5 ;       Pizza Time Theatre
                              6 ;       The Beagles/King Program - Sync version
                              7 ;       Version King sync test version 5-26-88 (7ed5)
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
                             20 ;       KTABLE1 first two entries are 0x46 (0x49/0x4A in 7edc and 799d)
                             21 ;
                             22 
                     0050    23 TIMER_1MS_A     = 0x0050    ; 1ms timer
                     0051    24 TIMER_1MS_B     = 0x0051    ; 1ms timer
                     0052    25 TIMER_1MS_C     = 0x0052    ; 1ms timer
                     0053    26 TIMER_1MS_R     = 0x0053    ; 1ms timer, autoload to 100
                     0054    27 TIMER_100MS_A   = 0x0054    ; 0.1s timer
                     0055    28 TIMER_100MS_B   = 0x0055    ; 0.1s timer
                     0056    29 TIMER_100MS_R   = 0x0056    ; 0.1s timer, autoload to 100
                     0057    30 TIMER_10S       = 0x0057    ; 10s timer
                     0058    31 ZEROCROSS_CTR   = 0x0058    ; zero crossing counter
                     0059    32 TRACK_CTR       = 0x0059    ; track counter
                             33 
                     005B    34 TAPE_BYTE       = 0x005B    ; storage for incoming serial byte (& 0x7F)
                     005C    35 SOL_MASK        = 0x005C    ; bitmask for solenoids
                     005D    36 CURR_CHANNEL    = 0x005D    ; current channel serial byte
                             37 
                     005F    38 AGC_LEVEL       = 0x005F    ; agc mic level
                     0060    39 AGC_ACCUM       = 0x0060    ; agc mic level accumulator
                     0061    40 AGC_SAMPLES     = 0x0061    ; agc mic sample counter
                     0062    41 AGC_GAIN        = 0x0062    ; agc calculated gain value
                     0063    42 CURR_PORT       = 0x0063    ; current channel port address
                     0064    43 TIMER_100MS_C   = 0x0064    ; 0.1s timer
                     0065    44 KTABLE_OFFS     = 0x0065    ; offset into King table
                     0066    45 KTABLE_SEL      = 0x0066    ; select King table
                     0067    46 UART_RBYTE      = 0x0067    ; UART routine recv byte (0 or 1)
                     0068    47 UART_SBYTE      = 0x0068    ; UART routine send byte (0 or 1)
                     0069    48 UART_ADDR       = 0x0069    ; Address of UART send table (2 bytes)
                             49 
                             50         .include "../../include/ptt6502.def"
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
                             51 
   1000                      52         .org    0x1000
                             53 
                             54 ;
                             55 ;       IRQ handler
                             56 ;
   1000                      57 IRQ:
   1000 48            [ 3]   58         pha
   1001 AD 05 02      [ 4]   59         lda     U18_edge_detect_control_DI_pos          ; clear PA7 flag
   1004 AD 85 02      [ 4]   60         lda     U19_edge_detect_control_DI_pos          ; clear PA7 flag
   1007 A9 7D         [ 2]   61         lda     #0x7D                                   ; expire every 125*8=1000us=1ms
   1009 8D 1D 02      [ 4]   62         sta     U18_1D                                  ; div by 8, enable interrupt
   100C A5 50         [ 3]   63         lda     TIMER_1MS_A                             ; 1ms timer
   100E F0 02         [ 4]   64         beq     $50
   1010 C6 50         [ 5]   65         dec     TIMER_1MS_A
   1012                      66 $50:
   1012 A5 51         [ 3]   67         lda     TIMER_1MS_B                             ; 1ms timer
   1014 F0 02         [ 4]   68         beq     $51
   1016 C6 51         [ 5]   69         dec     TIMER_1MS_B
   1018                      70 $51:
   1018 A5 52         [ 3]   71         lda     TIMER_1MS_C                             ; 1ms timer
   101A F0 02         [ 4]   72         beq     $52
   101C C6 52         [ 5]   73         dec     TIMER_1MS_C
   101E                      74 $52:
   101E C6 53         [ 5]   75         dec     TIMER_1MS_R
   1020 D0 24         [ 4]   76         bne     $56
   1022 A9 64         [ 2]   77         lda     #0x64
   1024 85 53         [ 3]   78         sta     TIMER_1MS_R
   1026 A5 54         [ 3]   79         lda     TIMER_100MS_A
   1028 F0 02         [ 4]   80         beq     $53
   102A C6 54         [ 5]   81         dec     TIMER_100MS_A
   102C                      82 $53:
   102C A5 64         [ 3]   83         lda     TIMER_100MS_C
   102E F0 02         [ 4]   84         beq     $54
   1030 C6 64         [ 5]   85         dec     TIMER_100MS_C
   1032                      86 $54:
   1032 A5 55         [ 3]   87         lda     TIMER_100MS_B
   1034 F0 02         [ 4]   88         beq     $55
   1036 C6 55         [ 5]   89         dec     TIMER_100MS_B
   1038                      90 $55:
   1038 C6 56         [ 5]   91         dec     TIMER_100MS_R
   103A D0 0A         [ 4]   92         bne     $56
   103C A9 64         [ 2]   93         lda     #0x64
   103E 85 56         [ 3]   94         sta     TIMER_100MS_R
   1040 A5 57         [ 3]   95         lda     TIMER_10S
   1042 F0 02         [ 4]   96         beq     $56
   1044 C6 57         [ 5]   97         dec     TIMER_10S
   1046                      98 $56:
   1046 68            [ 4]   99         pla
   1047 40            [ 6]  100         rti
                            101 ;
                            102 ;       Main Program Start
                            103 ;
   1048                     104 RESET:
   1048 D8            [ 2]  105         cld                                             ; No decimal mode
   1049 78            [ 2]  106         sei                                             ; Disable interrupts during init
   104A A2 F0         [ 2]  107         ldx     #0xF0                                   ; Stack is at 0x01F0
   104C 9A            [ 2]  108         txs
   104D A9 00         [ 2]  109         lda     #0x00                                   ; Clear RAM
   104F A2 10         [ 2]  110         ldx     #0x10                                   ; from 0x0010 to 0x007F
   1051                     111 ZERORAM:
   1051 95 00         [ 4]  112         sta     RAM_start,x
   1053 E8            [ 2]  113         inx
   1054 E0 80         [ 2]  114         cpx     #0x80
   1056 D0 F9         [ 4]  115         bne     ZERORAM
   1058 A9 00         [ 2]  116         lda     #0x00
   105A 8D 01 03      [ 4]  117         sta     transport_control_reg_a                 ; Clear transport control A, select DDRA
   105D 8D 00 03      [ 4]  118         sta     transport_periph$ddr_reg_a              ; UART data inputs
   1060 8D 81 03      [ 4]  119         sta     audio_control_reg_a                     ; Clear audio control A, select DDRA
   1063 8D 80 03      [ 4]  120         sta     audio_periph$ddr_reg_a                  ; Comparator inputs
   1066 8D 83 03      [ 4]  121         sta     audio_control_reg_b                     ; Clear audio control B
   1069 8D 05 02      [ 4]  122         sta     U18_edge_detect_control_DI_pos          ; Detect PROG button release
   106C 8D 03 03      [ 4]  123         sta     transport_control_reg_b                 ; Clear transport control B, select DDRB
   106F 8D 06 02      [ 4]  124         sta     U18_06                                  ; Enable PROG falling edge irq
   1072 8D 86 02      [ 4]  125         sta     U19_06                                  ; Enable AGC8 falling edge irq
   1075 8D 01 02      [ 4]  126         sta     U18_DDRA                                ; Buttons are inputs
   1078 A9 02         [ 2]  127         lda     #0x02
   107A 8D 81 02      [ 4]  128         sta     U19_DDRA                                ; AGC and MIKESW are inputs, RESET Light output
   107D A9 FF         [ 2]  129         lda     #0xFF
   107F 8D 82 03      [ 4]  130         sta     audio_periph$ddr_reg_b                  ; DAC08 outputs
   1082 8D 03 02      [ 4]  131         sta     U18_DDRB                                ; Button lights are outputs
   1085 8D 83 02      [ 4]  132         sta     U19_DDRB                                ; CPU card lights are outputs
   1088 A9 FC         [ 2]  133         lda     #0xFC
   108A 8D 02 03      [ 4]  134         sta     transport_periph$ddr_reg_b              ; transport control, chip control are outputs, PB1 & PB0 inputs
   108D A9 2E         [ 2]  135         lda     #0x2E
   108F 8D 01 03      [ 4]  136         sta     transport_control_reg_a                 ; transport CA2 is Read strobe (~DDR), set IRQA bit on ~DR low to high 
   1092 8D 03 03      [ 4]  137         sta     transport_control_reg_b                 ; transport CB2 is Write strobe (~THRL), set IRQB bit on CB1 low to high
   1095 A9 3C         [ 2]  138         lda     #0x3C
   1097 8D 81 03      [ 4]  139         sta     audio_control_reg_a                     ; CA2 High - Disable BG Audio
   109A 8D 83 03      [ 4]  140         sta     audio_control_reg_b                     ; CB2 high - Disable Tape Audio
   109D 58            [ 2]  141         cli
   109E 8D 1C 02      [ 4]  142         sta     U18_1C                                  ; start 6532 timer (0x3C x 1us, irq on); IRQ then reloads for 1ms
   10A1 A9 64         [ 2]  143         lda     #0x64
   10A3 85 53         [ 3]  144         sta     TIMER_1MS_R                             ; 100 - init 1 msec master counter
   10A5 A9 18         [ 2]  145         lda     #0x18
   10A7 85 57         [ 3]  146         sta     TIMER_10S                               ; Init a 4 minute timer (never tested - no auto-run)
   10A9 A9 64         [ 2]  147         lda     #0x64
   10AB 85 56         [ 3]  148         sta     TIMER_100MS_R                           ; 100 - init 0.1 sec master counter
   10AD A9 0A         [ 2]  149         lda     #0x0A                                   ; 10
   10AF 85 62         [ 3]  150         sta     AGC_GAIN                                ; Set initial AGC gain value
   10B1 A9 09         [ 2]  151         lda     #0x09
   10B3 8D 02 01      [ 4]  152         sta     UART_02                                 ; 000 010 01
                            153                                                         ;  |   |   |__ div by 16
                            154                                                         ;  |   |______ 7E1
                            155                                                         ;  |__________ all interrupts disabled
   10B6 A9 10         [ 2]  156         lda     #TAPEMODE_STOP
   10B8 20 2E 12      [ 6]  157         jsr     TAPECMD                                 ; STOP tape
   10BB A9 28         [ 2]  158         lda     #0x28                                   ; this will count 4 seconds
   10BD 85 54         [ 3]  159         sta     TIMER_100MS_A
   10BF A9 64         [ 2]  160         lda     #0x64                                   ; reset master timer
   10C1 85 53         [ 3]  161         sta     TIMER_1MS_R
   10C3                     162 $1:
   10C3 A5 54         [ 3]  163         lda     TIMER_100MS_A                           ; do not much for 4 seconds
   10C5 D0 FC         [ 4]  164         bne     $1
   10C7 20 FB 11      [ 6]  165         jsr     INITBRDS
   10CA                     166 REWIND:
   10CA A9 FA         [ 2]  167         lda     #0xFA
   10CC 85 64         [ 3]  168         sta     TIMER_100MS_C
   10CE A9 00         [ 2]  169         lda     #0x00
   10D0 85 65         [ 3]  170         sta     KTABLE_OFFS
   10D2 85 66         [ 3]  171         sta     KTABLE_SEL
   10D4 A9 30         [ 2]  172         lda     #0x30                                   ; unused - overwritten by next instruction
   10D6 A9 40         [ 2]  173         lda     #TAPEMODE_REWIND
   10D8 20 2E 12      [ 6]  174         jsr     TAPECMD                                 ; REWIND tape
   10DB                     175 $22:
   10DB A9 00         [ 2]  176         lda     #0x00
   10DD 85 58         [ 3]  177         sta     ZEROCROSS_CTR                           ; counter to zero
   10DF                     178 $3:
   10DF AD 02 03      [ 4]  179         lda     transport_periph$ddr_reg_b
   10E2 A9 0A         [ 2]  180         lda     #0x0A
   10E4 85 50         [ 3]  181         sta     TIMER_1MS_A                             ; set a 10ms timer
   10E6 E6 58         [ 5]  182         inc     ZEROCROSS_CTR                           ; count transitions
   10E8 A5 58         [ 3]  183         lda     ZEROCROSS_CTR
   10EA C9 64         [ 2]  184         cmp     #0x64
   10EC B0 0F         [ 4]  185         bcs     FINDTRK                                 ; happened 100 times, tape is at the beginning, jump ahead
   10EE                     186 $4:
   10EE 20 ED 13      [ 6]  187         jsr     KUPDATE
   10F1 A5 50         [ 3]  188         lda     TIMER_1MS_A
   10F3 F0 E6         [ 4]  189         beq     $22
   10F5 AD 03 03      [ 4]  190         lda     transport_control_reg_b
   10F8 10 F4         [ 4]  191         bpl     $4
   10FA 4C DF 10      [ 3]  192         jmp     $3
                            193 
                            194 ;
   10FD                     195 FINDTRK:
   10FD A9 20         [ 2]  196         lda     #TAPEMODE_FFWD
   10FF 20 2E 12      [ 6]  197         jsr     TAPECMD                                 ; FFWD tape
   1102 A9 19         [ 2]  198         lda     #0x19
   1104 85 54         [ 3]  199         sta     TIMER_100MS_A                           ; 2.5 secs
   1106 A9 64         [ 2]  200         lda     #0x64
   1108 85 53         [ 3]  201         sta     TIMER_1MS_R
   110A                     202 $5:
   110A 20 ED 13      [ 6]  203         jsr     KUPDATE
   110D A5 54         [ 3]  204         lda     TIMER_100MS_A
   110F D0 F9         [ 4]  205         bne     $5
   1111 A9 00         [ 2]  206         lda     #0x00
   1113 85 59         [ 3]  207         sta     TRACK_CTR
   1115 20 49 12      [ 6]  208         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1118 A9 40         [ 2]  209         lda     #TAPEMODE_REWIND
   111A 20 2E 12      [ 6]  210         jsr     TAPECMD                                 ; REWIND tape
   111D 20 49 12      [ 6]  211         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1120 A9 FA         [ 2]  212         lda     #0xFA
   1122 85 50         [ 3]  213         sta     TIMER_1MS_A
   1124                     214 $30:
   1124 20 ED 13      [ 6]  215         jsr     KUPDATE
   1127 A5 50         [ 3]  216         lda     TIMER_1MS_A
   1129 D0 F9         [ 4]  217         bne     $30                                     ; delay for 250 ms
   112B A9 20         [ 2]  218         lda     #TAPEMODE_FFWD
   112D 20 2E 12      [ 6]  219         jsr     TAPECMD
   1130 20 49 12      [ 6]  220         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1133 E6 59         [ 5]  221         inc     TRACK_CTR
   1135 A9 10         [ 2]  222         lda     #TAPEMODE_STOP
   1137 20 2E 12      [ 6]  223         jsr     TAPECMD                                 ; STOP tape
   113A A9 80         [ 2]  224         lda     #TAPEMODE_PLAY
   113C 20 2E 12      [ 6]  225         jsr     TAPECMD                                 ; PLAY tape
   113F 20 6C 12      [ 6]  226         jsr     WAITCD                                  ; wait for carrier
   1142 A9 10         [ 2]  227         lda     #TAPEMODE_STOP
   1144 20 2E 12      [ 6]  228         jsr     TAPECMD                                 ; STOP Tape
   1147                     229 WAITPLAY:
   1147 A9 5E         [ 2]  230         lda     #<UTABLE_M2
   1149 85 69         [ 3]  231         sta     UART_ADDR
   114B A9 13         [ 2]  232         lda     #>UTABLE_M2
   114D 85 6A         [ 3]  233         sta     UART_ADDR+1                             ; set UTABLE address
   114F 20 A9 13      [ 6]  234         jsr     AGCUPD
   1152 20 ED 13      [ 6]  235         jsr     KUPDATE
   1155 20 D3 12      [ 6]  236         jsr     UARTPROC                                ; send status bytes to UART
   1158 AD 02 01      [ 4]  237         lda     UART_02
   115B 29 05         [ 2]  238         and     #0x05                                   ; status: bit 0 = RDRF (rcv data), bit 2 = DCD
   115D F0 23         [ 4]  239         beq     $46
   115F A5 67         [ 3]  240         lda     UART_RBYTE
   1161 D0 0C         [ 4]  241         bne     $45
   1163 AD 01 01      [ 4]  242         lda     UART_01
   1166 C9 53         [ 2]  243         cmp     #'S                                     ; 'S' - 1st byte of a command?
   1168 D0 18         [ 4]  244         bne     $46
   116A E6 67         [ 5]  245         inc     UART_RBYTE
   116C 4C 82 11      [ 3]  246         jmp     $46
   116F                     247 $45:
   116F A9 00         [ 2]  248         lda     #0x00
   1171 85 67         [ 3]  249         sta     UART_RBYTE
   1173 AD 01 01      [ 4]  250         lda     UART_01
   1176 C9 31         [ 2]  251         cmp     #'1                                     ; '1' - "S1" = start playing
   1178 F0 36         [ 4]  252         beq     STARTPLAY
   117A C9 32         [ 2]  253         cmp     #'2                                     ; '2' - "S2" = all lights on
   117C F0 0A         [ 4]  254         beq     $47
   117E C9 33         [ 2]  255         cmp     #'3                                     ; '3' - "S3" = all lights off
   1180 F0 1B         [ 4]  256         beq     $48
   1182                     257 $46:
   1182 4C 47 11      [ 3]  258         jmp     WAITPLAY
   1185 4C CA 10      [ 3]  259         jmp     REWIND                                  ; unreachable
                            260 ; lights to all ones
   1188                     261 $47:
   1188 A9 FF         [ 2]  262         lda     #0xFF
   118A 85 98         [ 3]  263         sta     board_7_periph$ddr_reg_a
   118C 85 9A         [ 3]  264         sta     board_7_periph$ddr_reg_b
   118E 85 9C         [ 3]  265         sta     board_8_periph$ddr_reg_a
   1190 85 9E         [ 3]  266         sta     board_8_periph$ddr_reg_b
   1192 8D 02 02      [ 4]  267         sta     U18_PORTB
   1195 A9 02         [ 2]  268         lda     #0x02
   1197 8D 80 02      [ 4]  269         sta     U19_PORTA
   119A 4C 47 11      [ 3]  270         jmp     WAITPLAY
                            271 ; lights to all zeros
   119D                     272 $48:
   119D A9 00         [ 2]  273         lda     #0x00
   119F 85 98         [ 3]  274         sta     board_7_periph$ddr_reg_a
   11A1 85 9A         [ 3]  275         sta     board_7_periph$ddr_reg_b
   11A3 85 9C         [ 3]  276         sta     board_8_periph$ddr_reg_a
   11A5 85 9E         [ 3]  277         sta     board_8_periph$ddr_reg_b
   11A7 8D 02 02      [ 4]  278         sta     U18_PORTB
   11AA 8D 80 02      [ 4]  279         sta     U19_PORTA
   11AD 4C 47 11      [ 3]  280         jmp     WAITPLAY
                            281 
                            282 ;   we have been started!
   11B0                     283 STARTPLAY:
   11B0 20 FB 11      [ 6]  284         jsr     INITBRDS
   11B3 A9 5C         [ 2]  285         lda     #<UTABLE_M1
   11B5 85 69         [ 3]  286         sta     UART_ADDR
   11B7 A9 13         [ 2]  287         lda     #>UTABLE_M1
   11B9 85 6A         [ 3]  288         sta     UART_ADDR+1                             ; set UTABLE address
   11BB A9 00         [ 2]  289         lda     #0x00
   11BD 8D 80 02      [ 4]  290         sta     U19_PORTA                               ; turn off RESET button light
   11C0 A9 A0         [ 2]  291         lda     #0xA0
   11C2 8D 02 02      [ 4]  292         sta     U18_PORTB                               ; PROG and NEXT lights on, others off
   11C5 A9 80         [ 2]  293         lda     #TAPEMODE_PLAY
   11C7 20 2E 12      [ 6]  294         jsr     TAPECMD                                 ; PLAY tape
   11CA 20 6C 12      [ 6]  295         jsr     WAITCD                                  ; wait for carrier
   11CD 20 92 12      [ 6]  296         jsr     PLAYTRK                                 ; play a track!
   11D0 20 FB 11      [ 6]  297         jsr     INITBRDS                                ; init the boards
   11D3 A9 80         [ 2]  298         lda     #0x80
   11D5 8D 02 02      [ 4]  299         sta     U18_PORTB                               ; turn off all but PROG light
   11D8 E6 59         [ 5]  300         inc     TRACK_CTR                               ; track counter
   11DA A5 59         [ 3]  301         lda     TRACK_CTR
   11DC C9 1A         [ 2]  302         cmp     #0x1A                                   ; 26?
   11DE 90 03         [ 4]  303         bcc     NEXTTRK
   11E0 4C CA 10      [ 3]  304         jmp     REWIND                                  ; rewind the tape after the total number of tracks are done
                            305 
   11E3                     306 NEXTTRK:
   11E3 A9 00         [ 2]  307         lda     #0x00
   11E5 85 65         [ 3]  308         sta     KTABLE_OFFS
   11E7 85 66         [ 3]  309         sta     KTABLE_SEL
   11E9 A9 FA         [ 2]  310         lda     #0xFA
   11EB 85 64         [ 3]  311         sta     TIMER_100MS_C
   11ED 20 6C 12      [ 6]  312         jsr     WAITCD                                  ; wait for carrier
   11F0 A9 10         [ 2]  313         lda     #TAPEMODE_STOP
   11F2 20 2E 12      [ 6]  314         jsr     TAPECMD                                 ; STOP tape
   11F5 20 60 13      [ 6]  315         jsr     AGCMICRD                                ; Read the AGC mic level
   11F8 4C 47 11      [ 3]  316         jmp     WAITPLAY
                            317 ;
                            318 ;       Init boards
                            319 ;
   11FB                     320 INITBRDS:
   11FB A9 3C         [ 2]  321         lda     #0x3C
   11FD 8D 83 03      [ 4]  322         sta     audio_control_reg_b                     ; CB2 High (Disable Tape Audio)
   1200 A9 34         [ 2]  323         lda     #0x34
   1202 8D 81 03      [ 4]  324         sta     audio_control_reg_a                     ; CA2 Low (Enable BG Audio)
   1205 A2 00         [ 2]  325         ldx     #0x00
   1207                     326 NEXTBRD:
   1207 A9 30         [ 2]  327         lda     #0x30
   1209 95 81         [ 4]  328         sta     board_1_control_reg_a,x                 ; boardX CA2 low, DDR select
   120B 95 83         [ 4]  329         sta     board_1_control_reg_b,x                 ; boardX CB2 low, DDR select
   120D A9 FF         [ 2]  330         lda     #0xFF
   120F 95 80         [ 4]  331         sta     board_1_periph$ddr_reg_a,x              ; all A pins to outputs
   1211 95 82         [ 4]  332         sta     board_1_periph$ddr_reg_b,x              ; all B pins to outputs
   1213 A9 34         [ 2]  333         lda     #0x34
   1215 95 81         [ 4]  334         sta     board_1_control_reg_a,x                 ; A peripheral selected
   1217 95 83         [ 4]  335         sta     board_1_control_reg_b,x                 ; B peripheral selected
   1219 A9 00         [ 2]  336         lda     #0x00
   121B 95 80         [ 4]  337         sta     board_1_periph$ddr_reg_a,x              ; A solenoids off
   121D 95 82         [ 4]  338         sta     board_1_periph$ddr_reg_b,x              ; B solenoids off
   121F E8            [ 2]  339         inx
   1220 E8            [ 2]  340         inx
   1221 E8            [ 2]  341         inx
   1222 E8            [ 2]  342         inx
   1223 E0 20         [ 2]  343         cpx     #0x20                                   ; do for boards 1-8
   1225 90 E0         [ 4]  344         bcc     NEXTBRD
   1227 A9 00         [ 2]  345         lda     #0x00                                   ; bug fix!
   1229 85 5D         [ 3]  346         sta     CURR_CHANNEL                            ; reset current channel serial byte
   122B 85 63         [ 3]  347         sta     CURR_PORT                               ; reset current channel port address
   122D 60            [ 6]  348         rts
                            349 ;
                            350 ;       Send Transport command for 0.250 sec
                            351 ;       (Unified)
                            352 ;
   122E                     353 TAPECMD:
   122E 8D 02 03      [ 4]  354         sta     transport_periph$ddr_reg_b              ; enable output line
   1231 A9 FA         [ 2]  355         lda     #0xFA
   1233 85 50         [ 3]  356         sta     TIMER_1MS_A
   1235                     357 $6:
   1235 20 ED 13      [ 6]  358         jsr     KUPDATE                                 ; housekeeping
   1238 A5 50         [ 3]  359         lda     TIMER_1MS_A
   123A D0 F9         [ 4]  360         bne     $6
   123C AD 02 03      [ 4]  361         lda     transport_periph$ddr_reg_b
   123F 29 60         [ 2]  362         and     #TAPEMODE_REWIND | #TAPEMODE_FFWD       ; Is it a REWIND or FFWD?
   1241 D0 05         [ 4]  363         bne     $31                                     ; Yes, go to exit
   1243 A9 00         [ 2]  364         lda     #0x00                                   ; else unassert STOP or PLAY
   1245 8D 02 03      [ 4]  365         sta     transport_periph$ddr_reg_b              ; and then exit
   1248                     366 $31:
   1248 60            [ 6]  367         rts
                            368 ;
                            369 ;       Wait for tone during Fast Forward, signaling beginning of track
                            370 ;       (50Hz or above, for 33 zero crossing) 
                            371 ;
   1249                     372 WAITTONE:
   1249 A9 00         [ 2]  373         lda     #0x00
   124B 85 58         [ 3]  374         sta     ZEROCROSS_CTR
   124D                     375 $8:
   124D AD 02 03      [ 4]  376         lda     transport_periph$ddr_reg_b
   1250 A9 0A         [ 2]  377         lda     #0x0A
   1252 85 50         [ 3]  378         sta     TIMER_1MS_A                             ; 10 msec
   1254 E6 58         [ 5]  379         inc     ZEROCROSS_CTR
   1256 A5 58         [ 3]  380         lda     ZEROCROSS_CTR
   1258 C9 21         [ 2]  381         cmp     #0x21                                   ; wait for 33 rising edges, each within 10ms window
   125A B0 0F         [ 4]  382         bcs     $10                                     ; timeout - exit
   125C                     383 $9:
   125C 20 ED 13      [ 6]  384         jsr     KUPDATE
   125F A5 50         [ 3]  385         lda     TIMER_1MS_A
   1261 F0 E6         [ 4]  386         beq     WAITTONE                                ; 10 msec done yet? then loop
   1263 AD 03 03      [ 4]  387         lda     transport_control_reg_b                 ; transport CB1 rising edge?
   1266 10 F4         [ 4]  388         bpl     $9                                      ; if not, extend the looping
   1268 4C 4D 12      [ 3]  389         jmp     $8                                      ; else loop but keep timeout going
                            390 
   126B                     391 $10:
   126B 60            [ 6]  392         rts
                            393 ;
                            394 ;       Wait for carrier / start of data
                            395 ;
                            396 
                            397 ; Wait for 250ms
   126C                     398 WAITCD:
   126C A9 FA         [ 2]  399         lda     #0xFA
   126E 85 50         [ 3]  400         sta     TIMER_1MS_A                             ; 250 msec
   1270                     401 $11:
   1270 20 ED 13      [ 6]  402         jsr     KUPDATE
   1273 A5 50         [ 3]  403         lda     TIMER_1MS_A
   1275 D0 F9         [ 4]  404         bne     $11
                            405 
                            406 ; Wait for 160ms of consecutive zero crossings
   1277                     407 $12:
   1277 20 ED 13      [ 6]  408         jsr     KUPDATE
   127A AD 02 03      [ 4]  409         lda     transport_periph$ddr_reg_b
   127D 6A            [ 2]  410         ror
   127E 90 F7         [ 4]  411         bcc     $12
   1280 A9 A0         [ 2]  412         lda     #0xA0                                   ; 160 msec
   1282 85 50         [ 3]  413         sta     TIMER_1MS_A
                            414 
                            415 
   1284                     416 $13:
   1284 20 ED 13      [ 6]  417         jsr     KUPDATE
   1287 AD 02 03      [ 4]  418         lda     transport_periph$ddr_reg_b
   128A 6A            [ 2]  419         ror
   128B 90 EA         [ 4]  420         bcc     $12
   128D A5 50         [ 3]  421         lda     TIMER_1MS_A
   128F D0 F3         [ 4]  422         bne     $13
   1291 60            [ 6]  423         rts
                            424 ;
                            425 ;       Play a track
                            426 ;
   1292                     427 PLAYTRK:
   1292 AD 00 03      [ 4]  428         lda     transport_periph$ddr_reg_a
   1295 A9 40         [ 2]  429         lda     #0x40
   1297 85 82         [ 3]  430         sta     board_1_periph$ddr_reg_b                ; only Board 1 PB6 on
   1299 85 86         [ 3]  431         sta     board_2_periph$ddr_reg_b                ; only Board 2 PB6 on
   129B 85 8A         [ 3]  432         sta     board_3_periph$ddr_reg_b                ; only Board 3 PB6 on
   129D 85 8E         [ 3]  433         sta     board_4_periph$ddr_reg_b                ; only Board 4 PB6 on
   129F A9 3C         [ 2]  434         lda     #0x3C
   12A1 8D 81 03      [ 4]  435         sta     audio_control_reg_a                     ; CA2 High (Disable Other Audio)
   12A4 A9 34         [ 2]  436         lda     #0x34
   12A6 8D 83 03      [ 4]  437         sta     audio_control_reg_b                     ; CB2 Low (Enable Tape Audio)
   12A9 A9 60         [ 2]  438         lda     #0x60
   12AB 85 82         [ 3]  439         sta     board_1_periph$ddr_reg_b                ; ???
   12AD                     440 $14:
   12AD AD 02 03      [ 4]  441         lda     transport_periph$ddr_reg_b
   12B0 4A            [ 2]  442         lsr     a
   12B1 90 11         [ 4]  443         bcc     LOSTCD                                  ; b0=0, no carrier, exit
   12B3 20 D3 12      [ 6]  444         jsr     UARTPROC                                ; send status bytes to UART
   12B6 20 A9 13      [ 6]  445         jsr     AGCUPD
   12B9 AD 01 03      [ 4]  446         lda     transport_control_reg_a                 ; Did we get a byte?
   12BC 10 EF         [ 4]  447         bpl     $14                                     ; No, loop
   12BE 20 F3 12      [ 6]  448         jsr     PROTOHAND                               ; Yes, Process Incoming Byte
   12C1 4C AD 12      [ 3]  449         jmp     $14
                            450 
                            451 ;       Lost carrier - wait 100 msec for more data before giving up
   12C4                     452 LOSTCD:
   12C4 A9 64         [ 2]  453         lda     #0x64                                   ; 100 msec
   12C6 85 50         [ 3]  454         sta     TIMER_1MS_A
   12C8                     455 $15:
   12C8 AD 02 03      [ 4]  456         lda     transport_periph$ddr_reg_b
   12CB 4A            [ 2]  457         lsr
   12CC B0 C4         [ 4]  458         bcs     PLAYTRK                                 ; carrier
   12CE A5 50         [ 3]  459         lda     TIMER_1MS_A
   12D0 D0 F6         [ 4]  460         bne     $15
   12D2 60            [ 6]  461         rts
                            462 ;
                            463 ;   Send UART status: each call sends the next byte of the 2-byte
                            464 ;   table at UART_ADDR ("M1" or "M2") if the 6850 transmitter is empty
                            465 ;
   12D3                     466 UARTPROC:
   12D3 AD 02 01      [ 4]  467         lda     UART_02                                 ; read 6850 status
   12D6 29 02         [ 2]  468         and     #0x02                                   ; status bit 1 = TDRE (transmit data register empty)
   12D8 F0 18         [ 4]  469         beq     $42                                     ; not empty, return
   12DA A5 68         [ 3]  470         lda     UART_SBYTE                              ; else, check byte number
   12DC D0 09         [ 4]  471         bne     $40
   12DE A0 00         [ 2]  472         ldy     #0x00
   12E0 B1 69         [ 6]  473         lda     [UART_ADDR],y                           ; send first byte
   12E2 E6 68         [ 5]  474         inc     UART_SBYTE
   12E4 4C EF 12      [ 3]  475         jmp     $41
   12E7                     476 $40:
   12E7 A9 00         [ 2]  477         lda     #0x00
   12E9 85 68         [ 3]  478         sta     UART_SBYTE
   12EB A0 01         [ 2]  479         ldy     #0x01
   12ED B1 69         [ 6]  480         lda     [UART_ADDR],y                           ; send second byte
   12EF                     481 $41:
   12EF 8D 01 01      [ 4]  482         sta     UART_01
   12F2                     483 $42:
   12F2 60            [ 6]  484         rts
                            485 ;
                            486 ; Protocol handler
                            487 ;
   12F3                     488 PROTOHAND:
   12F3 AD 00 03      [ 4]  489         lda     transport_periph$ddr_reg_a
   12F6                     490 PROCBYTE:
   12F6 29 7F         [ 2]  491         and     #0x7F                                   ; insure data is ASCII
   12F8 85 5B         [ 3]  492         sta     TAPE_BYTE                               ; store it here
   12FA 29 7E         [ 2]  493         and     #0x7E                                   ; ignore bottom bit
   12FC C9 22         [ 2]  494         cmp     #0x22                                   ; is it 0x22 or 0x23?
   12FE F0 3A         [ 4]  495         beq     PROCCHNL                                ; if so, process as channel
   1300 C9 32         [ 2]  496         cmp     #0x32                                   ; is it < 0x32 ?
   1302 90 4F         [ 4]  497         bcc     $18                                     ; ignore it
   1304 C9 3A         [ 2]  498         cmp     #0x3A                                   ; is it < 0x3A
   1306 90 32         [ 4]  499         bcc     PROCCHNL                                ; process as channel (0x32 to 0x39)
   1308 A5 5B         [ 3]  500         lda     TAPE_BYTE
   130A C9 41         [ 2]  501         cmp     #0x41                                   ; is it < 0x41?
   130C 90 45         [ 4]  502         bcc     $18                                     ; ignore it
   130E C9 4F         [ 2]  503         cmp     #0x4F                                   ; is it >= 0x4F?
   1310 B0 41         [ 4]  504         bcs     $18                                     ; ignore it
   1312 A6 63         [ 3]  505         ldx     CURR_PORT                               ; X = current board address
   1314 38            [ 2]  506         sec                                             ; (it's 0x41 to 0x4E)
   1315 E9 41         [ 2]  507         sbc     #0x41                                   ; subtract 0x41
   1317 C9 08         [ 2]  508         cmp     #0x08
   1319 90 02         [ 4]  509         bcc     $16                                     ; process as command
   131B E8            [ 2]  510         inx
   131C E8            [ 2]  511         inx
   131D                     512 $16:
   131D 29 07         [ 2]  513         and     #0x07                                   ; lookup bitmask in A
   131F A8            [ 2]  514         tay
   1320 B9 54 13      [ 5]  515         lda     MASKTBL,y
   1323 85 5C         [ 3]  516         sta     SOL_MASK                                ; store mask in SOL_MASK
   1325 A5 5D         [ 3]  517         lda     CURR_CHANNEL
   1327 4A            [ 2]  518         lsr     a                                       ; get on/off in carry
   1328 B0 09         [ 4]  519         bcs     $17                                     ; if on, jump
   132A A5 5C         [ 3]  520         lda     SOL_MASK
   132C 49 FF         [ 2]  521         eor     #0xFF
   132E 35 00         [ 4]  522         and     RAM_start,x
   1330 95 00         [ 4]  523         sta     RAM_start,x                             ; turn off solenoid
   1332 60            [ 6]  524         rts
                            525 ;
   1333                     526 $17:
   1333 A5 5C         [ 3]  527         lda     SOL_MASK
   1335 15 00         [ 4]  528         ora     RAM_start,x
   1337 95 00         [ 4]  529         sta     RAM_start,x                             ; turn on solenoid
   1339 60            [ 6]  530         rts
                            531 ;
   133A                     532 PROCCHNL:
   133A A5 5B         [ 3]  533         lda     TAPE_BYTE                               ; put channel byte in CURR_CHANNEL
   133C 85 5D         [ 3]  534         sta     CURR_CHANNEL
   133E 29 7E         [ 2]  535         and     #0x7E
   1340 C9 22         [ 2]  536         cmp     #0x22
   1342 D0 05         [ 4]  537         bne     CONVCHNL
   1344 A9 98         [ 2]  538         lda     #0x98                                   ; process 0x22 or 0x23
   1346 85 63         [ 3]  539         sta     CURR_PORT                               ; set this to 0x98 - board 7
   1348 60            [ 6]  540         rts
                            541 ;
   1349                     542 CONVCHNL:
   1349 38            [ 2]  543         sec                                             ; process channel
   134A E9 32         [ 2]  544         sbc     #0x32
   134C 0A            [ 2]  545         asl     a
   134D 18            [ 2]  546         clc
   134E 69 80         [ 2]  547         adc     #0x80
   1350 85 63         [ 3]  548         sta     CURR_PORT                               ; (X-0x32) * 2 + 0x80
   1352 60            [ 6]  549         rts
   1353                     550 $18:
   1353 60            [ 6]  551         rts
                            552 ;
                            553 ; bit mask table
                            554 ;
   1354                     555 MASKTBL:
   1354 01 02 04 08         556         .byte   0x01,0x02,0x04,0x08
   1358 10 20 40 80         557         .byte   0x10,0x20,0x40,0x80
                            558 ;
                            559 ; This table is referenced by UART code
                            560 ;
   135C                     561 UTABLE_M1:
   135C 4D 31               562         .byte   'M,'1                                   ; M1
   135E                     563 UTABLE_M2:
   135E 4D 32               564         .byte   'M,'2                                   ; M2
                            565 ;
                            566 ;       Read the AGC mic level
                            567 ;       Take the average of 8 samples, and put it into AGC_LEVEL (range is 0 to 8)
                            568 ;
   1360                     569 AGCMICRD:
   1360 A9 00         [ 2]  570         lda     #0x00
   1362 85 60         [ 3]  571         sta     AGC_ACCUM                               ; init final agc value
   1364 85 61         [ 3]  572         sta     AGC_SAMPLES                             ; init agc sample counter
   1366 A9 0A         [ 2]  573         lda     #0x0A
   1368 85 54         [ 3]  574         sta     TIMER_100MS_A                           ; Start a 1 second timer
   136A A9 64         [ 2]  575         lda     #0x64
   136C 85 53         [ 3]  576         sta     TIMER_1MS_R
   136E                     577 $23:
   136E 20 ED 13      [ 6]  578         jsr     KUPDATE                                 ; housekeeping
   1371 A5 54         [ 3]  579         lda     TIMER_100MS_A
   1373 D0 F9         [ 4]  580         bne     $23                                     ; if 1 sec, do housekeeping
   1375 A9 0A         [ 2]  581         lda     #0x0A
   1377 85 54         [ 3]  582         sta     TIMER_100MS_A
   1379 A9 64         [ 2]  583         lda     #0x64
   137B 85 53         [ 3]  584         sta     TIMER_1MS_R                             ; reset timer
   137D A5 61         [ 3]  585         lda     AGC_SAMPLES
   137F C9 08         [ 2]  586         cmp     #0x08                                   ; 8 samples?
   1381 F0 15         [ 4]  587         beq     $27
   1383 E6 61         [ 5]  588         inc     AGC_SAMPLES                             ; increment the sample counter
   1385 A2 09         [ 2]  589         ldx     #0x09
   1387 38            [ 2]  590         sec
   1388 AD 80 03      [ 4]  591         lda     audio_periph$ddr_reg_a                  ; read the agc mic level
   138B                     592 $24:                                                    ; read the most significant high bit
   138B 2A            [ 2]  593         rol     a
   138C CA            [ 2]  594         dex
   138D 90 FC         [ 4]  595         bcc     $24
   138F 18            [ 2]  596         clc
   1390 8A            [ 2]  597         txa                                             ; 8=high bit7, 0=no high bits
   1391 65 60         [ 3]  598         adc     AGC_ACCUM                               ; add it into AGC_ACCUM (do this 8 times)
   1393 85 60         [ 3]  599         sta     AGC_ACCUM
   1395 4C 6E 13      [ 3]  600         jmp     $23
                            601 ;
   1398                     602 $27:
   1398 46 60         [ 5]  603         lsr     AGC_ACCUM                               ; divide by 8 (average of 8 samples)
   139A 46 60         [ 5]  604         lsr     AGC_ACCUM
   139C 46 60         [ 5]  605         lsr     AGC_ACCUM
   139E A5 60         [ 3]  606         lda     AGC_ACCUM
   13A0 85 5F         [ 3]  607         sta     AGC_LEVEL                               ; store agc value in AGC_LEVEL
   13A2 A9 00         [ 2]  608         lda     #0x00
   13A4 85 60         [ 3]  609         sta     AGC_ACCUM                               ; clear these 2 and return
   13A6 85 61         [ 3]  610         sta     AGC_SAMPLES
   13A8 60            [ 6]  611         rts
                            612 ;
                            613 ;        Do AGC Mic Logic
                            614 ;
   13A9                     615 AGCUPD:
   13A9 AD 80 02      [ 4]  616         lda     U19_PORTA                               ; read AGC knob
   13AC 49 FF         [ 2]  617         eor     #0xFF                                   ; invert the bits
   13AE 4A            [ 2]  618         lsr     a                                       ; get into lower nibble
   13AF 4A            [ 2]  619         lsr     a
   13B0 4A            [ 2]  620         lsr     a
   13B1 4A            [ 2]  621         lsr     a
   13B2 18            [ 2]  622         clc
   13B3 65 5F         [ 3]  623         adc     AGC_LEVEL                               ; add audio level to it
   13B5 AA            [ 2]  624         tax
   13B6 BD DC 13      [ 5]  625         lda     AGCTABLE,x                              ; and get the table value
   13B9 85 62         [ 3]  626         sta     AGC_GAIN                                ; store this value in AGC_GAIN
   13BB A5 52         [ 3]  627         lda     TIMER_1MS_C                             ; 10ms timer expired?
   13BD D0 16         [ 4]  628         bne     $26                                     ; no, just update CPU Leds
   13BF A9 0A         [ 2]  629         lda     #0x0A
   13C1 85 52         [ 3]  630         sta     TIMER_1MS_C                             ; restart 10ms timer
   13C3 A5 62         [ 3]  631         lda     AGC_GAIN                                ; every 10ms, adjust gain by 1 if needed
   13C5 CD 82 03      [ 4]  632         cmp     audio_periph$ddr_reg_b                  ; compare with current value
   13C8 90 08         [ 4]  633         bcc     $25
   13CA F0 09         [ 4]  634         beq     $26
   13CC EE 82 03      [ 6]  635         inc     audio_periph$ddr_reg_b                  ; increase value
   13CF 4C D5 13      [ 3]  636         jmp     $26
                            637 ;
   13D2                     638 $25:
   13D2 CE 82 03      [ 6]  639         dec     audio_periph$ddr_reg_b                  ; decrease value
   13D5                     640 $26:
   13D5 AD 82 03      [ 4]  641         lda     audio_periph$ddr_reg_b                  ; update CPU leds with value
   13D8 8D 82 02      [ 4]  642         sta     U19_PORTB
   13DB 60            [ 6]  643         rts
                            644 ;
                            645 ;       AGC table
                            646 ;
   13DC                     647 AGCTABLE:
   13DC 03 04 06 08         648         .db     0x03, 0x04, 0x06, 0x08
   13E0 10 16 20 2D         649         .db     0x10, 0x16, 0x20, 0x2D
   13E4 40 5A 80 BF         650         .db     0x40, 0x5A, 0x80, 0xBF
   13E8 FF FF FF FF         651         .db     0xFF, 0xFF, 0xFF, 0xFF
   13EC FF                  652         .db     0xFF
                            653 ;
                            654 ;       Process King Tables
                            655 ;
   13ED                     656 KUPDATE:
   13ED A5 65         [ 3]  657         lda     KTABLE_OFFS
   13EF AA            [ 2]  658         tax                                             ; KTABLE_OFFS - table offset
   13F0 A5 66         [ 3]  659         lda     KTABLE_SEL                              ; if KTABLE_SEL != 0   
   13F2 D0 37         [ 4]  660         bne     $38                                     ; goto other table                                  
   13F4 BD 59 14      [ 5]  661         lda     KTABLE1,x                               ; else read byte
   13F7 C9 FE         [ 2]  662         cmp     #0xFE                                   ; if it's 0xFE
   13F9 F0 27         [ 4]  663         beq     $37                                     ; goto next table
   13FB C9 FF         [ 2]  664         cmp     #0xFF                                   ; if it's not 0xFF
   13FD D0 0B         [ 4]  665         bne     $35                                     ; check the long timer
   13FF A9 00         [ 2]  666         lda     #0x00                                   ; if it is 0xFF
   1401 85 65         [ 3]  667         sta     KTABLE_OFFS                             ; else clear KTABLE_OFFS
   1403 A9 FA         [ 2]  668         lda     #0xFA   
   1405 85 64         [ 3]  669         sta     TIMER_100MS_C                           ; init 25 second timer
   1407 4C 21 14      [ 3]  670         jmp     $36                                     ; and return
   140A                     671 $35:
   140A C5 64         [ 3]  672         cmp     TIMER_100MS_C
   140C D0 13         [ 4]  673         bne     $36                                     ; if it's not time, return
   140E BD 5A 14      [ 5]  674         lda     KTABLE1+1,x                             ; use two bytes from this table
   1411 20 F6 12      [ 6]  675         jsr     PROCBYTE
   1414 BD 5B 14      [ 5]  676         lda     KTABLE1+2,x
   1417 20 F6 12      [ 6]  677         jsr     PROCBYTE
   141A A5 65         [ 3]  678         lda     KTABLE_OFFS
   141C 18            [ 2]  679         clc
   141D 69 03         [ 2]  680         adc     #0x03
   141F 85 65         [ 3]  681         sta     KTABLE_OFFS                             ; add 3 to KTABLE_OFFS and return
   1421                     682 $36:
   1421 60            [ 6]  683         rts
   1422                     684 $37:
   1422 E6 66         [ 5]  685         inc     KTABLE_SEL                              ; add 1 to KTABLE_SEL
   1424 A9 00         [ 2]  686         lda     #0x00
   1426 85 65         [ 3]  687         sta     KTABLE_OFFS                             ; clear KTABLE_OFFS
   1428 4C 21 14      [ 3]  688         jmp     $36                                     ; return
   142B                     689 $38:
   142B BD 43 15      [ 5]  690         lda     KTABLE2,x
   142E C9 FF         [ 2]  691         cmp     #0xFF
   1430 D0 0D         [ 4]  692         bne     $39
   1432 A9 00         [ 2]  693         lda     #0x00
   1434 85 65         [ 3]  694         sta     KTABLE_OFFS
   1436 85 66         [ 3]  695         sta     KTABLE_SEL
   1438 A9 FA         [ 2]  696         lda     #0xFA
   143A 85 64         [ 3]  697         sta     TIMER_100MS_C
   143C 4C 21 14      [ 3]  698         jmp     $36
   143F                     699 $39:
   143F C5 64         [ 3]  700         cmp     TIMER_100MS_C
   1441 D0 DE         [ 4]  701         bne     $36
   1443 BD 44 15      [ 5]  702         lda     KTABLE2+1,x
   1446 20 F6 12      [ 6]  703         jsr     PROCBYTE
   1449 BD 45 15      [ 5]  704         lda     KTABLE2+2,x
   144C 20 F6 12      [ 6]  705         jsr     PROCBYTE
   144F A5 65         [ 3]  706         lda     KTABLE_OFFS
   1451 18            [ 2]  707         clc
   1452 69 03         [ 2]  708         adc     #0x03
   1454 85 65         [ 3]  709         sta     KTABLE_OFFS
   1456 4C 21 14      [ 3]  710         jmp     $36
                            711 ;
                            712 ;       Table of bytes to process
                            713 ;
   1459                     714 KTABLE1:
   1459 F5 35 46 F5 35 46   715         .byte   0xF5,0x35,0x46, 0xF5,0x35,0x46, 0xEE,0x35,0x46, 0xEB,0x33,0x46 
        EE 35 46 EB 33 46
   1465 E9 32 46 E9 33 42   716         .byte   0xE9,0x32,0x46, 0xE9,0x33,0x42, 0xE8,0x33,0x46, 0xE7,0x32,0x46
        E8 33 46 E7 32 46
   1471 E6 33 46 E5 32 46   717         .byte   0xE6,0x33,0x46, 0xE5,0x32,0x46, 0xE4,0x33,0x46, 0xE3,0x32,0x46
        E4 33 46 E3 32 46
   147D E2 33 46 E1 32 46   718         .byte   0xE2,0x33,0x46, 0xE1,0x32,0x46, 0xE0,0x33,0x46, 0xDF,0x32,0x46
        E0 33 46 DF 32 46
   1489 DE 33 46 DD 32 46   719         .byte   0xDE,0x33,0x46, 0xDD,0x32,0x46, 0xDD,0x34,0x46, 0xDC,0x33,0x46
        DD 34 46 DC 33 46
   1495 DB 32 46 DB 35 46   720         .byte   0xDB,0x32,0x46, 0xDB,0x35,0x46, 0xDA,0x33,0x46, 0xD9,0x32,0x46
        DA 33 46 D9 32 46
   14A1 D1 32 42 C6 33 47   721         .byte   0xD1,0x32,0x42, 0xC6,0x33,0x47, 0xC6,0x33,0x43, 0xC5,0x32,0x47
        C6 33 43 C5 32 47
   14AD C3 34 46 C2 33 47   722         .byte   0xC3,0x34,0x46, 0xC2,0x33,0x47, 0xC1,0x32,0x47, 0xC0,0x35,0x46
        C1 32 47 C0 35 46
   14B9 B9 34 46 B9 32 43   723         .byte   0xB9,0x34,0x46, 0xB9,0x32,0x43, 0xB7,0x35,0x46, 0xB7,0x33,0x42
        B7 35 46 B7 33 42
   14C5 B3 33 46 B2 32 46   724         .byte   0xB3,0x33,0x46, 0xB2,0x32,0x46, 0xA8,0x32,0x42, 0x9D,0x33,0x47
        A8 32 42 9D 33 47
   14D1 9C 32 47 9B 33 47   725         .byte   0x9C,0x32,0x47, 0x9B,0x33,0x47, 0x9A,0x32,0x47, 0x9A,0x34,0x46
        9A 32 47 9A 34 46
   14DD 99 33 47 99 33 43   726         .byte   0x99,0x33,0x47, 0x99,0x33,0x43, 0x99,0x35,0x46, 0x98,0x32,0x47
        99 35 46 98 32 47
   14E9 97 33 47 94 32 47   727         .byte   0x97,0x33,0x47, 0x94,0x32,0x47, 0x93,0x33,0x47, 0x92,0x32,0x47
        93 33 47 92 32 47
   14F5 91 33 47 90 32 47   728         .byte   0x91,0x33,0x47, 0x90,0x32,0x47, 0x87,0x33,0x42, 0x86,0x32,0x43
        87 33 42 86 32 43
   1501 7D 33 46 7C 32 46   729         .byte   0x7D,0x33,0x46, 0x7C,0x32,0x46, 0x77,0x32,0x42, 0x77,0x34,0x46
        77 32 42 77 34 46
   150D 75 32 43 75 35 46   730         .byte   0x75,0x32,0x43, 0x75,0x35,0x46, 0x6A,0x33,0x46, 0x69,0x32,0x46
        6A 33 46 69 32 46
   1519 67 33 46 66 32 46   731         .byte   0x67,0x33,0x46, 0x66,0x32,0x46, 0x66,0x32,0x43, 0x65,0x34,0x46
        66 32 43 65 34 46
   1525 62 35 46 62 33 42   732         .byte   0x62,0x35,0x46, 0x62,0x33,0x42, 0x56,0x33,0x46, 0x55,0x32,0x46
        56 33 46 55 32 46
   1531 55 32 42 54 33 46   733         .byte   0x55,0x32,0x42, 0x54,0x33,0x46, 0x53,0x32,0x46, 0x52,0x33,0x46
        53 32 46 52 33 46
   153D 51 32 46 FE FE FE   734         .byte   0x51,0x32,0x46, 0xFE,0xFE,0xFE
                            735 
   1543                     736 KTABLE2:
   1543 50 33 46 4F 32 46   737         .byte   0x50,0x33,0x46, 0x4F,0x32,0x46, 0x4E,0x33,0x46, 0x4E,0x33,0x42
        4E 33 46 4E 33 42
   154F 4D 32 46 4C 33 46   738         .byte   0x4D,0x32,0x46, 0x4C,0x33,0x46, 0x4B,0x32,0x46, 0x40,0x34,0x46
        4B 32 46 40 34 46
   155B 3E 35 46 3C 33 47   739         .byte   0x3E,0x35,0x46, 0x3C,0x33,0x47, 0x3B,0x32,0x47, 0x3A,0x33,0x47
        3B 32 47 3A 33 47
   1567 39 32 47 32 32 42   740         .byte   0x39,0x32,0x47, 0x32,0x32,0x42, 0x29,0x34,0x46, 0x28,0x32,0x47
        29 34 46 28 32 47
   1573 27 35 46 26 33 43   741         .byte   0x27,0x35,0x46, 0x26,0x33,0x43, 0x23,0x33,0x47, 0x22,0x32,0x47
        23 33 47 22 32 47
   157F 1E 33 42 1D 32 43   742         .byte   0x1E,0x33,0x42, 0x1D,0x32,0x43, 0x1B,0x33,0x47, 0x1A,0x32,0x47
        1B 33 47 1A 32 47
   158B 19 33 47 18 32 47   743         .byte   0x19,0x33,0x47, 0x18,0x32,0x47, 0x17,0x34,0x46, 0x17,0x33,0x47
        17 34 46 17 33 47
   1597 17 32 42 16 32 47   744         .byte   0x17,0x32,0x42, 0x16,0x32,0x47, 0x15,0x35,0x46, 0x15,0x33,0x43
        15 35 46 15 33 43
   15A3 08 32 43 03 33 46   745         .byte   0x08,0x32,0x43, 0x03,0x33,0x46, 0x02,0x32,0x46, 0x02,0x34,0x46
        02 32 46 02 34 46
   15AF FF FF FF FF FF FF   746         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
                            747         
   1FFA                     748         .org    0x1FFA
                            749         ;
                            750         ; vectors
                            751         ;
   1FFA                     752 NMIVEC:
   1FFA FF FF               753         .dw     0xFFFF
   1FFC                     754 RESETVEC:
   1FFC 48 10               755         .dw     RESET
   1FFE                     756 IRQVEC:
   1FFE 00 10               757         .dw     IRQ
