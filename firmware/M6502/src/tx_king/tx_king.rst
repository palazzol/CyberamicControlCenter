                              1 
                              2         .area   region1 (ABS)
                              3 ;
                              4 ;       Pizza Time Theatre
                              5 ;       The Beagles/King Program
                              6 ;       Version tx_king
                              7 ;
                              8 ;       Runs every 4 minutes or on PROG button press / coin mech
                              9 ;       AGC mic logic included
                             10 ;       "Double seek" to find next track marker
                             11 ;       King animation table (KUPDATE) runs while idle
                             12 ;       Bug Fixes:
                             13 ;           Don't queue PROG button presses
                             14 ;           Make sure serial command mode is reset between tracks
                             15 ;       Serial protocol commands 0x41-0x4E
                             16 ;       Unified TAPECMD routine
                             17 ;
                             18 
                     0050    19 TIMER_1MS_A     = 0x0050    ; decremented every 1ms
                     0051    20 TIMER_1MS_B     = 0x0051    ; decremented every 1ms
                             21 
                     0053    22 TIMER_1MS_C     = 0x0053    ; decremented every 1ms
                     0054    23 TIMER_1MS_R     = 0x0054    ; decremented every 1ms, resets to 100
                     0055    24 TIMER_100MS_A   = 0X0055    ; decremented every 0.1s
                     0056    25 TIMER_100MS_R   = 0x0056    ; decremented every 0.1s, resets to 100
                     0057    26 TIMER_10S       = 0x0057    ; decremented every 10s
                     0058    27 TIMER_TMP1      = 0x0058    ; temp timer storage
                     0059    28 ZEROCROSS_CTR   = 0x0059    ; zero crossing counter
                     005A    29 TRACK_CTR       = 0x005A    ; track counter
                     005B    30 PROG_CTR        = 0x005B    ; number of PROG button presses
                     005C    31 PROG_STATE      = 0x005C    ; 0x00=PROG was not pushed, 0x80=Prog was pushed
                     005D    32 TAPE_BYTE       = 0x005D    ; storage for incoming serial byte (& 0x7F)
                     005E    33 SOL_MASK        = 0x005E    ; bitmask for solenoids
                     005F    34 CURR_CHANNEL    = 0x005F    ; current channel serial byte
                     0060    35 TIMER_TMP       = 0x0060    ; temp timer storage
                     0061    36 AGC_LEVEL       = 0x0061    ; agc mic level
                     0062    37 AGC_ACCUM       = 0x0062    ; agc mic level accumulator
                     0063    38 AGC_SAMPLES     = 0x0063    ; agc mic sample counter
                     0064    39 AGC_GAIN        = 0x0064    ; agc calculated gain value
                     0065    40 CURR_PORT       = 0x0065    ; current channel port address
                     0066    41 TIMER_100MS_R25 = 0x0066    ; decremented every 0.1s, resets to 250
                     0067    42 KTABLE_OFFS     = 0x0067    ; offset into King table
                     0068    43 KTABLE_SEL      = 0x0068    ; select King table
                             44 
                             45         .include "../../include/ptt6502.def"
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
                             46 
   1000                      47         .org    0x1000
                             48         
   1000 FF                   49         .byte   0xff                    ; Need this, or .s19 file wont start here
                             50 
   1A00                      51         .org    0x1A00
                             52 
   1A00                      53 RESET:
   1A00 D8            [ 2]   54         cld                                             ; No decimal mode
   1A01 78            [ 2]   55         sei                                             ; Interrupts are not used
   1A02 A2 F0         [ 2]   56         ldx     #0xF0                                   ; Stack is at 0x01F0
   1A04 9A            [ 2]   57         txs
   1A05 A9 00         [ 2]   58         lda     #0x00                                   ; Clear RAM
   1A07 A2 10         [ 2]   59         ldx     #0x10                                   ; from 0x0010 to 0x007F
   1A09                      60 ZERORAM:
   1A09 95 00         [ 4]   61         sta     RAM_start,x
   1A0B E8            [ 2]   62         inx
   1A0C E0 80         [ 2]   63         cpx     #0x80
   1A0E D0 F9         [ 4]   64         bne     ZERORAM
   1A10 A9 00         [ 2]   65         lda     #0x00                                   ; Initialize these registers to 0x00
   1A12 8D 01 03      [ 4]   66         sta     transport_control_reg_a                 ; Clear transport control A, select DDRA
   1A15 8D 00 03      [ 4]   67         sta     transport_periph$ddr_reg_a              ; UART data inputs
   1A18 8D 81 03      [ 4]   68         sta     audio_control_reg_a                     ; Clear audio control A, select DDRA
   1A1B 8D 80 03      [ 4]   69         sta     audio_periph$ddr_reg_a                  ; Comparator inputs
   1A1E 8D 83 03      [ 4]   70         sta     audio_control_reg_b                     ; Clear audio control B
   1A21 8D 05 02      [ 4]   71         sta     U18_edge_detect_control_DI_pos          ; Detect PROG button release
   1A24 8D 03 03      [ 4]   72         sta     transport_control_reg_b                 ; Clear transport control B, select DDRB
   1A27 8D 01 02      [ 4]   73         sta     U18_DDRA                                ; Buttons are inputs
   1A2A A9 02         [ 2]   74         lda     #0x02
   1A2C 8D 81 02      [ 4]   75         sta     U19_DDRA                                ; AGC and MIKESW are inputs, RESET Light output
   1A2F A9 FF         [ 2]   76         lda     #0xFF
   1A31 8D 82 03      [ 4]   77         sta     audio_periph$ddr_reg_b                  ; DAC08 outputs
   1A34 8D 03 02      [ 4]   78         sta     U18_DDRB                                ; Button lights are outputs
   1A37 8D 83 02      [ 4]   79         sta     U19_DDRB                                ; CPU card lights are outputs
   1A3A A9 FC         [ 2]   80         lda     #0xFC
   1A3C 8D 02 03      [ 4]   81         sta     transport_periph$ddr_reg_b              ; transport control, chip control are outputs, PB1 & PB0 inputs
   1A3F A9 2E         [ 2]   82         lda     #0x2E
   1A41 8D 01 03      [ 4]   83         sta     transport_control_reg_a                 ; transport CA2 is Read strobe (~DDR), set IRQA bit on ~DR low to high 
   1A44 8D 03 03      [ 4]   84         sta     transport_control_reg_b                 ; transport CB2 is Write strobe (~THRL), set IRQB bit on CB1 low to high
   1A47 A9 3C         [ 2]   85         lda     #0x3C
   1A49 8D 81 03      [ 4]   86         sta     audio_control_reg_a                     ; CA2 High - Disable BG Audio
   1A4C 8D 83 03      [ 4]   87         sta     audio_control_reg_b                     ; CB2 high - Disable Tape Audio
   1A4F A9 64         [ 2]   88         lda     #0x64
   1A51 85 54         [ 3]   89         sta     TIMER_1MS_R                             ; 100 - init 1 msec master counter
   1A53 A9 18         [ 2]   90         lda     #0x18
   1A55 85 57         [ 3]   91         sta     TIMER_10S                               ; Init a 4 minute timer
   1A57 A9 64         [ 2]   92         lda     #0x64
   1A59 85 56         [ 3]   93         sta     TIMER_100MS_R                           ; 100 - init 0.1 sec master counter
   1A5B A9 0A         [ 2]   94         lda     #0x0a                                   ; 10
   1A5D 85 64         [ 3]   95         sta     AGC_GAIN                                ; Set initial AGC gain value
   1A5F A9 10         [ 2]   96         lda     #TAPEMODE_STOP
   1A61 20 97 1B      [ 6]   97         jsr     TAPECMD                                 ; STOP tape
   1A64 A9 28         [ 2]   98         lda     #0x28                                   ; this will count 4 seconds
   1A66 85 55         [ 3]   99         sta     TIMER_100MS_A
   1A68 A9 64         [ 2]  100         lda     #0x64                                   ; reset master timer
   1A6A 85 54         [ 3]  101         sta     TIMER_1MS_R
   1A6C                     102 $1:
   1A6C 20 B7 1C      [ 6]  103         jsr     TUPDATE                                 ; do not much for 4 seconds
   1A6F A5 55         [ 3]  104         lda     TIMER_100MS_A
   1A71 D0 F9         [ 4]  105         bne     $1
   1A73 20 64 1B      [ 6]  106         jsr     INITBRDS
   1A76                     107 REWIND:
   1A76 A9 FA         [ 2]  108         lda     #0xFA
   1A78 85 66         [ 3]  109         sta     TIMER_100MS_R25                         ; init 25 second timer
   1A7A A9 00         [ 2]  110         lda     #0x00
   1A7C 85 67         [ 3]  111         sta     KTABLE_OFFS                             ; init KTABLE
   1A7E 85 68         [ 3]  112         sta     KTABLE_SEL
   1A80 A9 30         [ 2]  113         lda     #0x30                                   ; unused - overwritten by next instruction
   1A82 A9 40         [ 2]  114         lda     #TAPEMODE_REWIND
   1A84 20 97 1B      [ 6]  115         jsr     TAPECMD                                 ; REWIND tape
   1A87                     116 $22:
   1A87 A9 00         [ 2]  117         lda     #0x00
   1A89 85 59         [ 3]  118         sta     ZEROCROSS_CTR                           ; counter to zero
                            119 ; Look for the long tone at the beginning of tape
   1A8B                     120 $2:
   1A8B AD 02 03      [ 4]  121         lda     transport_periph$ddr_reg_b
   1A8E A9 0A         [ 2]  122         lda     #0x0A
   1A90 85 50         [ 3]  123         sta     TIMER_1MS_A                             ; set a 10ms timer
   1A92 E6 59         [ 5]  124         inc     ZEROCROSS_CTR
   1A94 A5 59         [ 3]  125         lda     ZEROCROSS_CTR
   1A96 C9 64         [ 2]  126         cmp     #0x64
   1A98 B0 12         [ 4]  127         bcs     FINDTRK                                 ; happened 100 times, tape is at the beginning, jump ahead
   1A9A                     128 $3:
   1A9A 20 B7 1C      [ 6]  129         jsr     TUPDATE                                 ; housekeeping
   1A9D 20 AB 1D      [ 6]  130         jsr     KUPDATE
   1AA0 A5 50         [ 3]  131         lda     TIMER_1MS_A
   1AA2 F0 E3         [ 4]  132         beq     $22
   1AA4 AD 03 03      [ 4]  133         lda     transport_control_reg_b
   1AA7 10 F1         [ 4]  134         bpl     $3
   1AA9 4C 8B 1A      [ 3]  135         jmp     $2
                            136 ;
   1AAC                     137 FINDTRK:
   1AAC A9 20         [ 2]  138         lda     #TAPEMODE_FFWD
   1AAE 20 97 1B      [ 6]  139         jsr     TAPECMD                                 ; FFWD tape
   1AB1 A9 19         [ 2]  140         lda     #0x19
   1AB3 85 55         [ 3]  141         sta     TIMER_100MS_A                           ; 2.5 secs
   1AB5 A9 64         [ 2]  142         lda     #0x64
   1AB7 85 54         [ 3]  143         sta     TIMER_1MS_R
   1AB9                     144 $5:
   1AB9 20 B7 1C      [ 6]  145         jsr     TUPDATE                                 ; do housekeeping stuff
   1ABC 20 AB 1D      [ 6]  146         jsr     KUPDATE
   1ABF A5 55         [ 3]  147         lda     TIMER_100MS_A
   1AC1 D0 F6         [ 4]  148         bne     $5
   1AC3 A9 00         [ 2]  149         lda     #0x00
   1AC5 85 5A         [ 3]  150         sta     TRACK_CTR
   1AC7 20 B5 1B      [ 6]  151         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1ACA A9 40         [ 2]  152         lda     #TAPEMODE_REWIND
   1ACC 20 97 1B      [ 6]  153         jsr     TAPECMD                                 ; REWIND tape
   1ACF 20 B5 1B      [ 6]  154         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1AD2 A9 FA         [ 2]  155         lda     #0xFA
   1AD4 85 50         [ 3]  156         sta     TIMER_1MS_A
   1AD6                     157 $30:
   1AD6 20 B7 1C      [ 6]  158         jsr     TUPDATE                                 ; housekeeping
   1AD9 20 AB 1D      [ 6]  159         jsr     KUPDATE
   1ADC A5 50         [ 3]  160         lda     TIMER_1MS_A
   1ADE D0 F6         [ 4]  161         bne     $30                                     ; delay for 250 ms
   1AE0 A9 20         [ 2]  162         lda     #TAPEMODE_FFWD
   1AE2 20 97 1B      [ 6]  163         jsr     TAPECMD                                 ; FFWD tape
   1AE5 20 B5 1B      [ 6]  164         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1AE8 E6 5A         [ 5]  165         inc     TRACK_CTR
   1AEA A9 10         [ 2]  166         lda     #TAPEMODE_STOP
   1AEC 20 97 1B      [ 6]  167         jsr     TAPECMD                                 ; STOP tape
   1AEF A9 80         [ 2]  168         lda     #TAPEMODE_PLAY
   1AF1 20 97 1B      [ 6]  169         jsr     TAPECMD                                 ; PLAY tape
   1AF4 20 DB 1B      [ 6]  170         jsr     WAITCD                                  ; wait for carrier
   1AF7 A9 10         [ 2]  171         lda     #TAPEMODE_STOP
   1AF9 20 97 1B      [ 6]  172         jsr     TAPECMD                                 ; STOP Tape
   1AFC 20 64 1B      [ 6]  173         jsr     INITBRDS                                ; init the boards
   1AFF                     174 WAITPLAY:
   1AFF 20 B7 1C      [ 6]  175         jsr     TUPDATE                                 ; do housekeeping stuff
   1B02 20 67 1D      [ 6]  176         jsr     AGCUPD                                  ; do AGC Mic Logic
   1B05 20 AB 1D      [ 6]  177         jsr     KUPDATE
   1B08 A5 5B         [ 3]  178         lda     PROG_CTR                                ; wait until we are triggered
   1B0A D0 10         [ 4]  179         bne     STARTPLAY                               ; then jump
   1B0C A9 02         [ 2]  180         lda     #0x02                                   ; else
   1B0E 8D 80 02      [ 4]  181         sta     U19_PORTA                               ; turn on RESET button light
   1B11 A9 00         [ 2]  182         lda     #0x00
   1B13 8D 02 02      [ 4]  183         sta     U18_PORTB                               ; turn off all other button lights
   1B16 A5 57         [ 3]  184         lda     TIMER_10S                               ; has the 4 minute timer run out?
   1B18 D0 E5         [ 4]  185         bne     WAITPLAY                                ; no, keep looping
   1B1A E6 5B         [ 5]  186         inc     PROG_CTR                                ; yes, simulate a PROG button press
                            187 ;   we have been started!
   1B1C                     188 STARTPLAY:
   1B1C 20 64 1B      [ 6]  189         jsr     INITBRDS                                ; init the boards
   1B1F A9 00         [ 2]  190         lda     #0x00
   1B21 8D 80 02      [ 4]  191         sta     U19_PORTA                               ; turn off RESET button light
   1B24 A9 80         [ 2]  192         lda     #0x80
   1B26 8D 02 02      [ 4]  193         sta     U18_PORTB                               ; turn off all but PROG light
   1B29 A9 80         [ 2]  194         lda     #TAPEMODE_PLAY
   1B2B 20 97 1B      [ 6]  195         jsr     TAPECMD                                 ; PLAY tape
   1B2E 20 DB 1B      [ 6]  196         jsr     WAITCD                                  ; wait for carrier
   1B31 C6 5B         [ 5]  197         dec     PROG_CTR                                  ; no longer triggered
   1B33 20 0A 1C      [ 6]  198         jsr     PLAYTRK                                 ; play a track!
   1B36 20 64 1B      [ 6]  199         jsr     INITBRDS                                ; init the boards
   1B39 A9 18         [ 2]  200         lda     #0x18
   1B3B 85 57         [ 3]  201         sta     TIMER_10S                               ; set a 4 min timer
   1B3D A9 64         [ 2]  202         lda     #0x64
   1B3F 85 56         [ 3]  203         sta     TIMER_100MS_R
   1B41 E6 5A         [ 5]  204         inc     TRACK_CTR                               ; track counter
   1B43 A5 5A         [ 3]  205         lda     TRACK_CTR
   1B45 C9 1A         [ 2]  206         cmp     #0x1A                                   ; 26?
   1B47 90 03         [ 4]  207         bcc     NEXTTRK
   1B49 4C 76 1A      [ 3]  208         jmp     REWIND                                  ; rewind the tape after the total number of tracks are done
                            209 ; go to next track
   1B4C                     210 NEXTTRK:
   1B4C A9 00         [ 2]  211         lda     #0x00
   1B4E 85 67         [ 3]  212         sta     KTABLE_OFFS                             ; init KTABLE
   1B50 85 68         [ 3]  213         sta     KTABLE_SEL
   1B52 A9 FA         [ 2]  214         lda     #0xFA
   1B54 85 66         [ 3]  215         sta     TIMER_100MS_R25
   1B56 20 DB 1B      [ 6]  216         jsr     WAITCD                                  ; wait for carrier
   1B59 A9 10         [ 2]  217         lda     #TAPEMODE_STOP
   1B5B 20 97 1B      [ 6]  218         jsr     TAPECMD                                 ; STOP tape
   1B5E 20 1B 1D      [ 6]  219         jsr     AGCMICRD                                ; Read the AGC mic level
   1B61 4C FF 1A      [ 3]  220         jmp     WAITPLAY
                            221 ;
                            222 ;       Init boards
                            223 ;
   1B64                     224 INITBRDS:
   1B64 A9 3C         [ 2]  225         lda     #0x3C
   1B66 8D 83 03      [ 4]  226         sta     audio_control_reg_b                     ; CB2 High (Disable Tape Audio)
   1B69 A9 34         [ 2]  227         lda     #0x34
   1B6B 8D 81 03      [ 4]  228         sta     audio_control_reg_a                     ; CA2 Low (Enable BG Audio)
   1B6E A2 00         [ 2]  229         ldx     #0x00
   1B70                     230 NEXTBRD:
   1B70 A9 30         [ 2]  231         lda     #0x30
   1B72 95 81         [ 4]  232         sta     board_1_control_reg_a,x                 ; boardX CA2 low, DDR select
   1B74 95 83         [ 4]  233         sta     board_1_control_reg_b,x                 ; boardX CB2 low, DDR select
   1B76 A9 FF         [ 2]  234         lda     #0xFF
   1B78 95 80         [ 4]  235         sta     board_1_periph$ddr_reg_a,x              ; all A pins to outputs
   1B7A 95 82         [ 4]  236         sta     board_1_periph$ddr_reg_b,x              ; all B pins to outputs
   1B7C A9 34         [ 2]  237         lda     #0x34
   1B7E 95 81         [ 4]  238         sta     board_1_control_reg_a,x                 ; A peripheral selected
   1B80 95 83         [ 4]  239         sta     board_1_control_reg_b,x                 ; B peripheral selected
   1B82 A9 00         [ 2]  240         lda     #0x00
   1B84 95 80         [ 4]  241         sta     board_1_periph$ddr_reg_a,x              ; A solenoids off
   1B86 95 82         [ 4]  242         sta     board_1_periph$ddr_reg_b,x              ; B solenoids off
   1B88 E8            [ 2]  243         inx
   1B89 E8            [ 2]  244         inx
   1B8A E8            [ 2]  245         inx
   1B8B E8            [ 2]  246         inx
   1B8C E0 20         [ 2]  247         cpx     #0x20                                   ; do for boards 1-8
   1B8E 90 E0         [ 4]  248         bcc     NEXTBRD
   1B90 A9 00         [ 2]  249         lda     #0x00                                   ; bug fix!
   1B92 85 5F         [ 3]  250         sta     CURR_CHANNEL                            ; reset current channel serial byte
   1B94 85 65         [ 3]  251         sta     CURR_PORT                               ; reset current channel port address
   1B96 60            [ 6]  252         rts
                            253 ;
                            254 ;       Send Transport command for 0.250 sec
                            255 ;       (Unified)
                            256 ;
   1B97                     257 TAPECMD:
   1B97 8D 02 03      [ 4]  258         sta     transport_periph$ddr_reg_b
   1B9A A9 FA         [ 2]  259         lda     #0xFA
   1B9C 85 50         [ 3]  260         sta     TIMER_1MS_A
   1B9E                     261 $6:
   1B9E 20 B7 1C      [ 6]  262         jsr     TUPDATE                                 ; check for PROG button push
   1BA1 20 AB 1D      [ 6]  263         jsr     KUPDATE
   1BA4 A5 50         [ 3]  264         lda     TIMER_1MS_A
   1BA6 D0 F6         [ 4]  265         bne     $6
   1BA8 AD 02 03      [ 4]  266         lda     transport_periph$ddr_reg_b
   1BAB 29 60         [ 2]  267         and     #TAPEMODE_REWIND | #TAPEMODE_FFWD       ; Is it a REWIND or FFWD?
   1BAD D0 05         [ 4]  268         bne     $31                                     ; Yes, go to exit
   1BAF A9 00         [ 2]  269         lda     #0x00                                   ; else unassert STOP or PLAY
   1BB1 8D 02 03      [ 4]  270         sta     transport_periph$ddr_reg_b              ; and then exit
   1BB4                     271 $31:
   1BB4 60            [ 6]  272         rts
                            273 ;
                            274 ;       Wait for tone during Fast Forward, signaling beginning of track
                            275 ;       (50Hz or above, for 33 zero crossing) 
                            276 ;
   1BB5                     277 WAITTONE:
   1BB5 A9 00         [ 2]  278         lda     #0x00
   1BB7 85 59         [ 3]  279         sta     ZEROCROSS_CTR
   1BB9                     280 $8:
   1BB9 AD 02 03      [ 4]  281         lda     transport_periph$ddr_reg_b
   1BBC A9 0A         [ 2]  282         lda     #0x0A
   1BBE 85 50         [ 3]  283         sta     TIMER_1MS_A                             ; 10 msec
   1BC0 E6 59         [ 5]  284         inc     ZEROCROSS_CTR
   1BC2 A5 59         [ 3]  285         lda     ZEROCROSS_CTR
   1BC4 C9 21         [ 2]  286         cmp     #0x21                                   ; wait for 33 rising edges, each within 10ms window
   1BC6 B0 12         [ 4]  287         bcs     $10                                     ; timeout - exit
   1BC8                     288 $9:
   1BC8 20 B7 1C      [ 6]  289         jsr     TUPDATE                                 ; housekeeping
   1BCB 20 AB 1D      [ 6]  290         jsr     KUPDATE
   1BCE A5 50         [ 3]  291         lda     TIMER_1MS_A
   1BD0 F0 E3         [ 4]  292         beq     WAITTONE                                ; 10 msec done yet? then loop
   1BD2 AD 03 03      [ 4]  293         lda     transport_control_reg_b                 ; transport CB1 rising edge?
   1BD5 10 F1         [ 4]  294         bpl     $9                                      ; if not, extend the looping
   1BD7 4C B9 1B      [ 3]  295         jmp     $8                                      ; else loop but keep timeout going
   1BDA                     296 $10:
   1BDA 60            [ 6]  297         rts
                            298 ;
                            299 ;       Wait for carrier / start of data
                            300 ;
                            301 
                            302 ; Wait for 250ms
   1BDB                     303 WAITCD:
   1BDB A9 FA         [ 2]  304         lda     #0xFA
   1BDD 85 50         [ 3]  305         sta     TIMER_1MS_A                             ; 250 msec
   1BDF                     306 $11:
   1BDF 20 B7 1C      [ 6]  307         jsr     TUPDATE                                 ; housekeeping
   1BE2 20 AB 1D      [ 6]  308         jsr     KUPDATE
   1BE5 A5 50         [ 3]  309         lda     TIMER_1MS_A
   1BE7 D0 F6         [ 4]  310         bne     $11
                            311 
                            312 ; Wait for 160ms of consecutive zero crossings
   1BE9                     313 $12:
   1BE9 20 B7 1C      [ 6]  314         jsr     TUPDATE                                 ; housekeeping
   1BEC 20 AB 1D      [ 6]  315         jsr     KUPDATE
   1BEF AD 02 03      [ 4]  316         lda     transport_periph$ddr_reg_b
   1BF2 6A            [ 2]  317         ror     a
   1BF3 90 F4         [ 4]  318         bcc     $12
   1BF5 A9 A0         [ 2]  319         lda     #0xA0                                   ; 160 msec
   1BF7 85 50         [ 3]  320         sta     TIMER_1MS_A
   1BF9                     321 $13:
   1BF9 20 B7 1C      [ 6]  322         jsr     TUPDATE                                 ; housekeeping
   1BFC 20 AB 1D      [ 6]  323         jsr     KUPDATE
   1BFF AD 02 03      [ 4]  324         lda     transport_periph$ddr_reg_b
   1C02 6A            [ 2]  325         ror     a
   1C03 90 E4         [ 4]  326         bcc     $12
   1C05 A5 50         [ 3]  327         lda     TIMER_1MS_A
   1C07 D0 F0         [ 4]  328         bne     $13
   1C09 60            [ 6]  329         rts
                            330 ;
                            331 ;       Play a track
                            332 ;
   1C0A                     333 PLAYTRK:
   1C0A AD 00 03      [ 4]  334         lda     transport_periph$ddr_reg_a
   1C0D A9 40         [ 2]  335         lda     #0x40
   1C0F 85 82         [ 3]  336         sta     board_1_periph$ddr_reg_b                ; only Board 1 PB6 on
   1C11 85 86         [ 3]  337         sta     board_2_periph$ddr_reg_b                ; only Board 2 PB6 on
   1C13 85 8A         [ 3]  338         sta     board_3_periph$ddr_reg_b                ; only Board 3 PB6 on
   1C15 85 8E         [ 3]  339         sta     board_4_periph$ddr_reg_b                ; only Board 4 PB6 on
   1C17 A9 3C         [ 2]  340         lda     #0x3C
   1C19 8D 81 03      [ 4]  341         sta     audio_control_reg_a                     ; CA2 High (Disable Other Audio)
   1C1C A9 34         [ 2]  342         lda     #0x34
   1C1E 8D 83 03      [ 4]  343         sta     audio_control_reg_b                     ; CB2 Low (Enable Tape Audio)
   1C21 A9 60         [ 2]  344         lda     #0x60
   1C23 85 82         [ 3]  345         sta     board_1_periph$ddr_reg_b                ; ???
   1C25                     346 $14:
   1C25 AD 02 03      [ 4]  347         lda     transport_periph$ddr_reg_b
   1C28 4A            [ 2]  348         lsr     a
   1C29 90 11         [ 4]  349         bcc     LOSTCD                                  ; b0=0, no carrier, exit
   1C2B 20 67 1D      [ 6]  350         jsr     AGCUPD                                  ; do AGC Mic Logic
   1C2E 20 B7 1C      [ 6]  351         jsr     TUPDATE                                 ; housekeeping
   1C31 AD 01 03      [ 4]  352         lda     transport_control_reg_a                 ; Did we get a byte?
   1C34 10 EF         [ 4]  353         bpl     $14                                     ; No, loop
   1C36 20 4E 1C      [ 6]  354         jsr     PROTOHAND                               ; Yes, Process Incoming Byte
   1C39 4C 25 1C      [ 3]  355         jmp     $14
                            356 
                            357 ;       Lost carrier - wait 100 msec for more data before giving up
   1C3C                     358 LOSTCD:
   1C3C A9 64         [ 2]  359         lda     #0x64                                   ; 100 msec
   1C3E 85 50         [ 3]  360         sta     TIMER_1MS_A
   1C40                     361 $15:
   1C40 20 B7 1C      [ 6]  362         jsr     TUPDATE
   1C43 AD 02 03      [ 4]  363         lda     transport_periph$ddr_reg_b
   1C46 4A            [ 2]  364         lsr     a
   1C47 B0 C1         [ 4]  365         bcs     PLAYTRK                                 ; carrier
   1C49 A5 50         [ 3]  366         lda     TIMER_1MS_A
   1C4B D0 F3         [ 4]  367         bne     $15
   1C4D 60            [ 6]  368         rts
                            369 ;
                            370 ; Protocol handler
                            371 ;
   1C4E                     372 PROTOHAND:
   1C4E AD 00 03      [ 4]  373         lda     transport_periph$ddr_reg_a
   1C51                     374 PROCBYTE:
   1C51 29 7F         [ 2]  375         and     #0x7F                                   ; insure data is ASCII
   1C53 85 5D         [ 3]  376         sta     TAPE_BYTE                               ; store it here
   1C55 29 7E         [ 2]  377         and     #0x7E                                   ; ignore bottom bit
   1C57 C9 22         [ 2]  378         cmp     #0x22                                   ; is it 0x22 or 0x23?
   1C59 F0 3A         [ 4]  379         beq     PROCCHNL                                ; if so, process as channel
   1C5B C9 32         [ 2]  380         cmp     #0x32                                   ; is it < 0x32 ?
   1C5D 90 4F         [ 4]  381         bcc     $18                                     ; ignore it
   1C5F C9 3A         [ 2]  382         cmp     #0x3A                                   ; is it < 0x3A
   1C61 90 32         [ 4]  383         bcc     PROCCHNL                                ; process as channel (0x32 to 0x39)
   1C63 A5 5D         [ 3]  384         lda     TAPE_BYTE
   1C65 C9 41         [ 2]  385         cmp     #0x41                                   ; is it < 0x41?
   1C67 90 45         [ 4]  386         bcc     $18                                     ; ignore it
   1C69 C9 4F         [ 2]  387         cmp     #0x4F                                   ; is it >= 0x4F?
   1C6B B0 41         [ 4]  388         bcs     $18                                     ; ignore it
   1C6D A6 65         [ 3]  389         ldx     CURR_PORT                               ; X = current board address
   1C6F 38            [ 2]  390         sec                                             ; (it's 0x41 to 0x4E)
   1C70 E9 41         [ 2]  391         sbc     #0x41                                   ; subtract 0x41
   1C72 C9 08         [ 2]  392         cmp     #0x08
   1C74 90 02         [ 4]  393         bcc     $16                                     ; process as command
   1C76 E8            [ 2]  394         inx
   1C77 E8            [ 2]  395         inx
   1C78                     396 $16:
   1C78 29 07         [ 2]  397         and     #0x07                                   ; lookup bitmask in A
   1C7A A8            [ 2]  398         tay
   1C7B B9 AF 1C      [ 5]  399         lda     MASKTBL,y
   1C7E 85 5E         [ 3]  400         sta     SOL_MASK                                ; store mask in SOL_MASK
   1C80 A5 5F         [ 3]  401         lda     CURR_CHANNEL
   1C82 4A            [ 2]  402         lsr     a                                       ; get on/off in carry
   1C83 B0 09         [ 4]  403         bcs     $17                                     ; if on, jump
   1C85 A5 5E         [ 3]  404         lda     SOL_MASK
   1C87 49 FF         [ 2]  405         eor     #0xFF
   1C89 35 00         [ 4]  406         and     RAM_start,x
   1C8B 95 00         [ 4]  407         sta     RAM_start,x                             ; turn off solenoid
   1C8D 60            [ 6]  408         rts
                            409 ;
   1C8E                     410 $17:
   1C8E A5 5E         [ 3]  411         lda     SOL_MASK
   1C90 15 00         [ 4]  412         ora     RAM_start,x
   1C92 95 00         [ 4]  413         sta     RAM_start,x                             ; turn on solenoid
   1C94 60            [ 6]  414         rts
                            415 ;
   1C95                     416 PROCCHNL:
   1C95 A5 5D         [ 3]  417         lda     TAPE_BYTE                               ; put channel byte in CURR_CHANNEL
   1C97 85 5F         [ 3]  418         sta     CURR_CHANNEL
   1C99 29 7E         [ 2]  419         and     #0x7E
   1C9B C9 22         [ 2]  420         cmp     #0x22
   1C9D D0 05         [ 4]  421         bne     CONVCHNL
   1C9F A9 98         [ 2]  422         lda     #0x98                                   ; process 0x22 or 0x23
   1CA1 85 65         [ 3]  423         sta     CURR_PORT                               ; set this to 0x98 - board 7
   1CA3 60            [ 6]  424         rts
                            425 ;
   1CA4                     426 CONVCHNL:
   1CA4 38            [ 2]  427         sec                                             ; process channel
   1CA5 E9 32         [ 2]  428         sbc     #0x32
   1CA7 0A            [ 2]  429         asl     a
   1CA8 18            [ 2]  430         clc
   1CA9 69 80         [ 2]  431         adc     #0x80
   1CAB 85 65         [ 3]  432         sta     CURR_PORT                               ; (X-0x32) * 2 + 0x80
   1CAD 60            [ 6]  433         rts
   1CAE                     434 $18:
   1CAE 60            [ 6]  435         rts
                            436 ;
                            437 ; bit mask table
                            438 ;
   1CAF                     439 MASKTBL:
   1CAF 01 02 04 08         440         .db     0x01,0x02,0x04,0x08
   1CB3 10 20 40 80         441         .db     0x10,0x20,0x40,0x80
                            442 ;
                            443 ;       Housekeeping routine
                            444 ;       TIMER_1MS_A used on entry
                            445 ;
   1CB7                     446 TUPDATE:
   1CB7 AD 05 02      [ 4]  447         lda     U18_edge_detect_control_DI_pos          ; Did the PROG button get pushed or timer expire?
   1CBA 85 60         [ 3]  448         sta     TIMER_TMP                               ; store this state in TIMER_TMP
   1CBC F0 5C         [ 4]  449         beq     TEXIT                                   ; No flags set, return
   1CBE A5 5C         [ 3]  450         lda     PROG_STATE                              ; Are we already running?
   1CC0 30 0E         [ 4]  451         bmi     $19                                     ; yes, jump ahead
   1CC2 A5 60         [ 3]  452         lda     TIMER_TMP                               ; else check flags
   1CC4 29 40         [ 2]  453         and     #0x40                                   ; PROG pushed?
   1CC6 F0 1A         [ 4]  454         beq     ADJTMR                                  ; if not, go to adjust timer
   1CC8 A9 80         [ 2]  455         lda     #0x80
   1CCA 85 5C         [ 3]  456         sta     PROG_STATE                              ; PROG Button pushed
   1CCC A9 FA         [ 2]  457         lda     #0xFA
   1CCE 85 51         [ 3]  458         sta     TIMER_1MS_B
   1CD0                     459 $19:
   1CD0 A5 51         [ 3]  460         lda     TIMER_1MS_B                             ; for 250ms?
   1CD2 D0 0A         [ 4]  461         bne     $20                                     ; no, exit
   1CD4 A9 00         [ 2]  462         lda     #0x00
   1CD6 85 5C         [ 3]  463         sta     PROG_STATE                              ; yes, reset PROG button state
   1CD8 A5 5B         [ 3]  464         lda     PROG_CTR                                ; already triggered?
   1CDA D0 02         [ 4]  465         bne     $20                                     ; yes, don't queue another press
   1CDC E6 5B         [ 5]  466         inc     PROG_CTR                                ; and mark as running
   1CDE                     467 $20:
   1CDE A5 60         [ 3]  468         lda     TIMER_TMP                               ; check timer irq bit
   1CE0 10 38         [ 4]  469         bpl     TEXIT                                   ; if timer not expired, return
                            470 ; Adjust Timer routine
   1CE2                     471 ADJTMR:
   1CE2 AD 04 02      [ 4]  472         lda     U18_timer                               ; read timer in U18
   1CE5 49 FF         [ 2]  473         eor     #0xFF                                   ; flip the bits
   1CE7 4A            [ 2]  474         lsr     a                                       ; keep the top 5 bits
   1CE8 4A            [ 2]  475         lsr     a
   1CE9 4A            [ 2]  476         lsr     a
   1CEA 85 58         [ 3]  477         sta     TIMER_TMP1                              ; store them
   1CEC 90 02         [ 4]  478         bcc     $21                                     ; bcc on timer bit D2
   1CEE E6 58         [ 5]  479         inc     TIMER_TMP1                              ; round up?
                            480                                                         ; now TIMER_TMP1 has the number of 8us 
                            481                                                         ;   intervals since timer expired                           
   1CF0                     482 $21:
   1CF0 A9 7A         [ 2]  483         lda     #0x7A                                   ; reset timer to expire every 0x7A*8 ~= 976 usec?
   1CF2 38            [ 2]  484         sec                                             ; with programming delays, this is 1 msec
   1CF3 E5 58         [ 3]  485         sbc     TIMER_TMP1
   1CF5 8D 15 02      [ 4]  486         sta     U18_timer_8T_DI                         ; set timer
   1CF8 C6 50         [ 5]  487         dec     TIMER_1MS_A                             ; decrement these timers every timer reset (1ms)
   1CFA C6 51         [ 5]  488         dec     TIMER_1MS_B
   1CFC C6 53         [ 5]  489         dec     TIMER_1MS_C
   1CFE C6 54         [ 5]  490         dec     TIMER_1MS_R
   1D00 D0 18         [ 4]  491         bne     TEXIT                                   ; if timer TIMER_1MS_R expires, then wrap to 100
   1D02 A9 64         [ 2]  492         lda     #0x64                                   ; 100
   1D04 85 54         [ 3]  493         sta     TIMER_1MS_R
   1D06 C6 55         [ 5]  494         dec     TIMER_100MS_A
   1D08 C6 66         [ 5]  495         dec     TIMER_100MS_R25
   1D0A D0 04         [ 4]  496         bne     $21_A
   1D0C A9 FA         [ 2]  497         lda     #0xFA                                   ; 250 - wraps every 25 seconds
   1D0E 85 66         [ 3]  498         sta     TIMER_100MS_R25
   1D10                     499 $21_A:
   1D10 C6 56         [ 5]  500         dec     TIMER_100MS_R
   1D12 D0 06         [ 4]  501         bne     TEXIT                                   ; if timer TIMER_100MS_R expires, then wrap to 100
   1D14 A9 64         [ 2]  502         lda     #0x64                                   ; 100
   1D16 85 56         [ 3]  503         sta     TIMER_100MS_R
   1D18 C6 57         [ 5]  504         dec     TIMER_10S
   1D1A                     505 TEXIT:
   1D1A 60            [ 6]  506         rts
                            507 ;
                            508 ;       Read the AGC mic level
                            509 ;       Take the average of 8 samples, and put it into AGC_LEVEL (range is 0 to 8)
                            510 ;
   1D1B                     511 AGCMICRD:
   1D1B A9 00         [ 2]  512         lda     #0x00
   1D1D 85 62         [ 3]  513         sta     AGC_ACCUM                               ; init final agc value
   1D1F 85 63         [ 3]  514         sta     AGC_SAMPLES                             ; init agc sample counter
   1D21 A9 0A         [ 2]  515         lda     #0x0A
   1D23 85 55         [ 3]  516         sta     TIMER_100MS_A                           ; Start a 1 second timer
   1D25 A9 64         [ 2]  517         lda     #0x64
   1D27 85 54         [ 3]  518         sta     TIMER_1MS_R
   1D29                     519 $23:
   1D29 20 B7 1C      [ 6]  520         jsr     TUPDATE                                 ; housekeeping
   1D2C 20 AB 1D      [ 6]  521         jsr     KUPDATE
   1D2F A5 55         [ 3]  522         lda     TIMER_100MS_A
   1D31 D0 F6         [ 4]  523         bne     $23                                     ; if 1 sec, do housekeeping
   1D33 A9 0A         [ 2]  524         lda     #0x0A
   1D35 85 55         [ 3]  525         sta     TIMER_100MS_A
   1D37 A9 64         [ 2]  526         lda     #0x64
   1D39 85 54         [ 3]  527         sta     TIMER_1MS_R                             ; reset timer
   1D3B A5 63         [ 3]  528         lda     AGC_SAMPLES
   1D3D C9 08         [ 2]  529         cmp     #0x08                                   ; 8 samples?
   1D3F F0 15         [ 4]  530         beq     $27                                     ; yes - jump to final calculation
   1D41 E6 63         [ 5]  531         inc     AGC_SAMPLES                             ; increment the sample counter
   1D43 A2 09         [ 2]  532         ldx     #0x09
   1D45 38            [ 2]  533         sec
   1D46 AD 80 03      [ 4]  534         lda     audio_periph$ddr_reg_a                  ; read the agc mic level
   1D49                     535 $24:                                                    ; read the most significant high bit
   1D49 2A            [ 2]  536         rol     a
   1D4A CA            [ 2]  537         dex
   1D4B 90 FC         [ 4]  538         bcc     $24
   1D4D 18            [ 2]  539         clc
   1D4E 8A            [ 2]  540         txa                                             ; 8=high bit7, 0=no high bits
   1D4F 65 62         [ 3]  541         adc     AGC_ACCUM                               ; add it into AGC_ACCUM (do this 8 times)
   1D51 85 62         [ 3]  542         sta     AGC_ACCUM
   1D53 4C 29 1D      [ 3]  543         jmp     $23
                            544 ;
   1D56                     545 $27:
   1D56 46 62         [ 5]  546         lsr     AGC_ACCUM                               ; divide by 8 (average of 8 samples)
   1D58 46 62         [ 5]  547         lsr     AGC_ACCUM
   1D5A 46 62         [ 5]  548         lsr     AGC_ACCUM
   1D5C A5 62         [ 3]  549         lda     AGC_ACCUM
   1D5E 85 61         [ 3]  550         sta     AGC_LEVEL                               ; store agc value in AGC_LEVEL
   1D60 A9 00         [ 2]  551         lda     #0x00
   1D62 85 62         [ 3]  552         sta     AGC_ACCUM                               ; clear these 2 and return
   1D64 85 63         [ 3]  553         sta     AGC_SAMPLES
   1D66 60            [ 6]  554         rts
                            555 ;
                            556 ;        Do AGC Mic Logic
                            557 ;
   1D67                     558 AGCUPD:
   1D67 AD 80 02      [ 4]  559         lda     U19_PORTA                               ; read AGC knob
   1D6A 49 FF         [ 2]  560         eor     #0xFF                                   ; invert the bits
   1D6C 4A            [ 2]  561         lsr     a                                       ; get into lower nibble
   1D6D 4A            [ 2]  562         lsr     a
   1D6E 4A            [ 2]  563         lsr     a
   1D6F 4A            [ 2]  564         lsr     a
   1D70 18            [ 2]  565         clc
   1D71 65 61         [ 3]  566         adc     AGC_LEVEL                               ; add audio level to it
   1D73 AA            [ 2]  567         tax
   1D74 BD 9A 1D      [ 5]  568         lda     AGCTABLE,x                              ; and get the table value
   1D77 85 64         [ 3]  569         sta     AGC_GAIN                                ; store this value in AGC_GAIN
   1D79 A5 53         [ 3]  570         lda     TIMER_1MS_C                             ; 10ms timer expired?
   1D7B D0 16         [ 4]  571         bne     $26                                     ; no, just update CPU Leds
   1D7D A9 0A         [ 2]  572         lda     #0x0A
   1D7F 85 53         [ 3]  573         sta     TIMER_1MS_C                             ; restart 10ms timer
   1D81 A5 64         [ 3]  574         lda     AGC_GAIN                                ; every 10ms, adjust gain by 1 if needed
   1D83 CD 82 03      [ 4]  575         cmp     audio_periph$ddr_reg_b                  ; compare with current value
   1D86 90 08         [ 4]  576         bcc     $25
   1D88 F0 09         [ 4]  577         beq     $26
   1D8A EE 82 03      [ 6]  578         inc     audio_periph$ddr_reg_b                  ; increase value
   1D8D 4C 93 1D      [ 3]  579         jmp     $26
                            580 ;
   1D90                     581 $25:
   1D90 CE 82 03      [ 6]  582         dec     audio_periph$ddr_reg_b                  ; decrease value
   1D93                     583 $26:
   1D93 AD 82 03      [ 4]  584         lda     audio_periph$ddr_reg_b                  ; update CPU leds with value
   1D96 8D 82 02      [ 4]  585         sta     U19_PORTB
   1D99 60            [ 6]  586         rts
                            587 ;
                            588 ;       AGC table
                            589 ;
   1D9A                     590 AGCTABLE:
   1D9A 03 04 06 08         591         .db     0x03, 0x04, 0x06, 0x08
   1D9E 10 16 20 2D         592         .db     0x10, 0x16, 0x20, 0x2D
   1DA2 40 5A 80 BF         593         .db     0x40, 0x5A, 0x80, 0xBF
   1DA6 FF FF FF FF         594         .db     0xFF, 0xFF, 0xFF, 0xFF
   1DAA FF                  595         .db     0xFF
                            596 ;
                            597 ;       Process King Tables
                            598 ;
   1DAB                     599 KUPDATE:
   1DAB A5 67         [ 3]  600         lda     KTABLE_OFFS
   1DAD AA            [ 2]  601         tax                                             ; KTABLE_OFFS - table offset
   1DAE A5 68         [ 3]  602         lda     KTABLE_SEL                              ; if KTABLE_SEL != 0   
   1DB0 D0 33         [ 4]  603         bne     $38                                     ; goto other table                                  
   1DB2 BD 0F 1E      [ 5]  604         lda     KTABLE1,x                               ; else read byte
   1DB5 C9 FE         [ 2]  605         cmp     #0xFE                                   ; if it's 0xFE
   1DB7 F0 23         [ 4]  606         beq     $37                                     ; goto next table
   1DB9 C9 FF         [ 2]  607         cmp     #0xFF                                   ; if it's not 0xFF
   1DBB D0 07         [ 4]  608         bne     $35                                     ; check the long timer
   1DBD A9 00         [ 2]  609         lda     #0x00                                   ; if it is 0xFF
   1DBF 85 67         [ 3]  610         sta     KTABLE_OFFS                             ; else clear KTABLE_OFFS
   1DC1 4C DB 1D      [ 3]  611         jmp     $36                                     ; and return
   1DC4                     612 $35:
   1DC4 C5 66         [ 3]  613         cmp     TIMER_100MS_R25
   1DC6 D0 13         [ 4]  614         bne     $36                                     ; if it's not time, return
   1DC8 BD 10 1E      [ 5]  615         lda     KTABLE1+1,x                             ; use two bytes from this table
   1DCB 20 51 1C      [ 6]  616         jsr     PROCBYTE
   1DCE BD 11 1E      [ 5]  617         lda     KTABLE1+2,x
   1DD1 20 51 1C      [ 6]  618         jsr     PROCBYTE
   1DD4 A5 67         [ 3]  619         lda     KTABLE_OFFS
   1DD6 18            [ 2]  620         clc
   1DD7 69 03         [ 2]  621         adc     #0x03
   1DD9 85 67         [ 3]  622         sta     KTABLE_OFFS                             ; add 3 to KTABLE_OFFS and return
   1DDB                     623 $36:
   1DDB 60            [ 6]  624         rts
   1DDC                     625 $37:
   1DDC E6 68         [ 5]  626         inc     KTABLE_SEL                              ; add 1 to KTABLE_SEL
   1DDE A9 00         [ 2]  627         lda     #0x00
   1DE0 85 67         [ 3]  628         sta     KTABLE_OFFS                             ; clear KTABLE_OFFS
   1DE2 4C DB 1D      [ 3]  629         jmp     $36                                     ; return
   1DE5                     630 $38:
   1DE5 BD F3 1E      [ 5]  631         lda     KTABLE2,x
   1DE8 C9 FF         [ 2]  632         cmp     #0xFF
   1DEA D0 09         [ 4]  633         bne     $39
   1DEC A9 00         [ 2]  634         lda     #0x00
   1DEE 85 67         [ 3]  635         sta     KTABLE_OFFS
   1DF0 85 68         [ 3]  636         sta     KTABLE_SEL
   1DF2 4C DB 1D      [ 3]  637         jmp     $36
   1DF5                     638 $39:
   1DF5 C5 66         [ 3]  639         cmp     TIMER_100MS_R25
   1DF7 D0 E2         [ 4]  640         bne     $36
   1DF9 BD F4 1E      [ 5]  641         lda     KTABLE2+1,x
   1DFC 20 51 1C      [ 6]  642         jsr     PROCBYTE
   1DFF BD F5 1E      [ 5]  643         lda     KTABLE2+2,x
   1E02 20 51 1C      [ 6]  644         jsr     PROCBYTE
   1E05 A5 67         [ 3]  645         lda     KTABLE_OFFS
   1E07 18            [ 2]  646         clc
   1E08 69 03         [ 2]  647         adc     #0x03
   1E0A 85 67         [ 3]  648         sta     KTABLE_OFFS
   1E0C 4C DB 1D      [ 3]  649         jmp     $36
                            650 ;
                            651 ;       Table of bytes to process
                            652 ;
   1E0F                     653 KTABLE1:
   1E0F EE 35 46 EB 35 49   654         .byte   0xEE,0x35,0x46, 0xEB,0x35,0x49, 0xE9,0x35,0x4A, 0xE9,0x33,0x42
        E9 35 4A E9 33 42
   1E1B E8 33 46 E7 32 46   655         .byte   0xE8,0x33,0x46, 0xE7,0x32,0x46, 0xE6,0x33,0x46, 0xE5,0x32,0x46 
        E6 33 46 E5 32 46
   1E27 E4 33 46 E3 32 46   656         .byte   0xE4,0x33,0x46, 0xE3,0x32,0x46, 0xE2,0x33,0x46, 0xE1,0x32,0x46
        E2 33 46 E1 32 46
   1E33 E0 33 46 DF 32 46   657         .byte   0xE0,0x33,0x46, 0xDF,0x32,0x46, 0xDE,0x33,0x46, 0xDD,0x32,0x46
        DE 33 46 DD 32 46
   1E3F DD 34 46 DC 33 46   658         .byte   0xDD,0x34,0x46, 0xDC,0x33,0x46, 0xDB,0x32,0x46, 0xDB,0x35,0x46
        DB 32 46 DB 35 46
   1E4B DA 33 46 D9 32 46   659         .byte   0xDA,0x33,0x46, 0xD9,0x32,0x46, 0xD1,0x32,0x42, 0xC6,0x33,0x47
        D1 32 42 C6 33 47
   1E57 C6 33 43 C5 32 47   660         .byte   0xC6,0x33,0x43, 0xC5,0x32,0x47, 0xC3,0x34,0x46, 0xC2,0x33,0x47
        C3 34 46 C2 33 47
   1E63 C1 32 47 C0 35 46   661         .byte   0xC1,0x32,0x47, 0xC0,0x35,0x46, 0xB9,0x34,0x46, 0xB9,0x32,0x43
        B9 34 46 B9 32 43
   1E6F B7 35 46 B7 33 42   662         .byte   0xB7,0x35,0x46, 0xB7,0x33,0x42, 0xB3,0x33,0x46, 0xB2,0x32,0x46
        B3 33 46 B2 32 46
   1E7B A8 32 42 9D 33 47   663         .byte   0xA8,0x32,0x42, 0x9D,0x33,0x47, 0x9C,0x32,0x47, 0x9B,0x33,0x47
        9C 32 47 9B 33 47
   1E87 9A 32 47 9A 34 46   664         .byte   0x9A,0x32,0x47, 0x9A,0x34,0x46, 0x99,0x33,0x47, 0x99,0x33,0x43
        99 33 47 99 33 43
   1E93 99 35 46 98 32 47   665         .byte   0x99,0x35,0x46, 0x98,0x32,0x47, 0x97,0x33,0x47, 0x94,0x32,0x47
        97 33 47 94 32 47
   1E9F 93 33 47 92 32 47   666         .byte   0x93,0x33,0x47, 0x92,0x32,0x47, 0x91,0x33,0x47, 0x90,0x32,0x47
        91 33 47 90 32 47
   1EAB 87 33 42 86 32 43   667         .byte   0x87,0x33,0x42, 0x86,0x32,0x43, 0x7D,0x33,0x46, 0x7C,0x32,0x46
        7D 33 46 7C 32 46
   1EB7 77 32 42 77 34 46   668         .byte   0x77,0x32,0x42, 0x77,0x34,0x46, 0x75,0x32,0x43, 0x75,0x35,0x46
        75 32 43 75 35 46
   1EC3 6A 33 46 69 32 46   669         .byte   0x6A,0x33,0x46, 0x69,0x32,0x46, 0x67,0x33,0x46, 0x66,0x32,0x46
        67 33 46 66 32 46
   1ECF 66 32 43 65 34 46   670         .byte   0x66,0x32,0x43, 0x65,0x34,0x46, 0x62,0x35,0x46, 0x62,0x33,0x42
        62 35 46 62 33 42
   1EDB 56 33 46 55 32 46   671         .byte   0x56,0x33,0x46, 0x55,0x32,0x46, 0x55,0x32,0x42, 0x54,0x33,0x46
        55 32 42 54 33 46
   1EE7 53 32 46 52 33 46   672         .byte   0x53,0x32,0x46, 0x52,0x33,0x46, 0x51,0x32,0x46, 0xFE,0xFE,0xFE
        51 32 46 FE FE FE
                            673 
   1EF3                     674 KTABLE2:
   1EF3 50 33 46 4F 32 46   675         .byte   0x50,0x33,0x46, 0x4F,0x32,0x46, 0x4E,0x33,0x46, 0x4E,0x33,0x42
        4E 33 46 4E 33 42
   1EFF 4D 32 46 4C 33 46   676         .byte   0x4D,0x32,0x46, 0x4C,0x33,0x46, 0x4B,0x32,0x46, 0x40,0x34,0x46
        4B 32 46 40 34 46
   1F0B 3E 35 46 3C 33 47   677         .byte   0x3E,0x35,0x46, 0x3C,0x33,0x47, 0x3B,0x32,0x47, 0x3A,0x33,0x47
        3B 32 47 3A 33 47
   1F17 39 32 47 32 32 42   678         .byte   0x39,0x32,0x47, 0x32,0x32,0x42, 0x29,0x34,0x46, 0x28,0x32,0x47
        29 34 46 28 32 47
   1F23 27 35 46 26 33 43   679         .byte   0x27,0x35,0x46, 0x26,0x33,0x43, 0x23,0x33,0x47, 0x22,0x32,0x47
        23 33 47 22 32 47
   1F2F 1E 33 42 1D 32 43   680         .byte   0x1E,0x33,0x42, 0x1D,0x32,0x43, 0x1B,0x33,0x47, 0x1A,0x32,0x47
        1B 33 47 1A 32 47
   1F3B 19 33 47 18 32 47   681         .byte   0x19,0x33,0x47, 0x18,0x32,0x47, 0x17,0x34,0x46, 0x17,0x33,0x47
        17 34 46 17 33 47
   1F47 17 32 42 16 32 47   682         .byte   0x17,0x32,0x42, 0x16,0x32,0x47, 0x15,0x35,0x46, 0x15,0x33,0x43
        15 35 46 15 33 43
   1F53 08 32 43 03 33 46   683         .byte   0x08,0x32,0x43, 0x03,0x33,0x46, 0x02,0x32,0x46, 0x02,0x34,0x46
        02 32 46 02 34 46
   1F5F FF FF FF FF FF FF   684         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1F6B FF FF FF FF FF FF   685         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1F77 FF FF FF FF FF FF   686         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1F83 FF FF FF FF FF FF   687         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1F8F FF FF FF FF FF FF   688         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1F9B FF FF FF FF FF FF   689         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1FA7 FF FF FF FF FF FF   690         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1FB3 FF FF FF FF FF FF   691         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1FBF FF FF FF FF FF FF   692         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1FCB FF FF FF FF FF FF   693         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1FD7 FF FF FF FF FF FF   694         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF
        FF FF FF FF FF FF
   1FE3 FF FF FF FF FF FF   695         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF 
        FF FF FF FF FF FF
   1FEF FF FF FF FF FF FF   696         .byte   0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF,0xFF, 0xFF,0xFF
        FF FF FF FF FF
                            697 
   1FFA                     698         .org    0x1FFA
                            699         ;
                            700         ; vectors
                            701         ;
   1FFA                     702 NMIVEC:
   1FFA FF FF               703         .dw     0xFFFF
   1FFC                     704 RESETVEC:
   1FFC 00 1A               705         .dw     RESET
   1FFE                     706 IRQVEC:
   1FFE FF FF               707         .dw     0xFFFF
