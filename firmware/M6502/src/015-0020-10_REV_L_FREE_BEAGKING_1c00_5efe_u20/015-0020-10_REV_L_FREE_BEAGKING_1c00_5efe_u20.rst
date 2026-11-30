                              1 
                              2         .area   region1 (ABS)
                              3 
                              4 ;
                              5 ;       Pizza Time Theatre
                              6 ;       The Beagles/King Program
                              7 ;       Version 015-0020-10_REV_L_FREE_BEAGKING
                              8 ;
                              9 ;       Runs every 5 minutes or on PROG button press / coin mech
                             10 ;       AGC mic logic included
                             11 ;       "Double seek" to find next track marker
                             12 ;       Serial protocol commands 0x41-0x50
                             13 ;       Unified TAPECMD routine
                             14 ;
                             15 ;       This image was recovered from the last quarter of a 2732 and a 2708
                             16 ;
                     0050    17 TIMER_1MS_A     = 0x0050    ; decremented every 1ms
                     0051    18 TIMER_1MS_B     = 0x0051    ; decremented every 1ms
                     0052    19 TIMER_1MS_C     = 0x0052    ; decremented every 1ms
                     0053    20 TIMER_1MS_R     = 0x0053    ; decremented every 1ms, resets to 100
                     0054    21 TIMER_100MS_A   = 0x0054    ; decremented every 0.1s
                     0055    22 TIMER_100MS_R   = 0x0055    ; decremented every 0.1s, resets to 100
                     0056    23 TIMER_10S       = 0x0056    ; decremented every 10s
                     0057    24 TIMER_TMP1      = 0x0057    ; temp timer storage
                     0058    25 ZEROCROSS_CTR   = 0x0058    ; zero crossing counter
                     0059    26 TRACK_CTR       = 0x0059    ; track counter
                     005A    27 PROG_CTR        = 0x005A    ; number of PROG button presses
                             28 
                     005C    29 TAPE_BYTE       = 0x005C    ; storage for incoming serial byte (& 0x7F)
                     005D    30 SOL_MASK        = 0x005D    ; bitmask for solenoids
                     005E    31 CURR_CHANNEL    = 0x005E    ; current channel serial byte
                     005F    32 TIMER_TMP       = 0x005F    ; temp timer storage
                     0060    33 AGC_LEVEL       = 0x0060    ; agc mic level
                     0061    34 AGC_ACCUM       = 0x0061    ; agc mic level accumulator
                     0062    35 AGC_SAMPLES     = 0x0062    ; agc mic sample counter
                     0063    36 AGC_GAIN        = 0x0063    ; agc calculated gain value
                     0064    37 CURR_PORT       = 0x0064    ; current channel port address
                             38 
                             39         .include "../../include/ptt6502.def"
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
                             40 
   1C00                      41         .org    0x1C00
                             42 ;
   1C00                      43 RESET:
   1C00 D8            [ 2]   44         cld                                             ; No decimal mode
   1C01 78            [ 2]   45         sei                                             ; Interrupts are not used
   1C02 A2 F0         [ 2]   46         ldx     #0xF0                                   ; Stack is at 0x01F0
   1C04 9A            [ 2]   47         txs
   1C05 A9 00         [ 2]   48         lda     #0x00                                   ; Clear RAM
   1C07 A2 10         [ 2]   49         ldx     #0x10                                   ; from 0x0010 to 0x007F
   1C09                      50 ZERORAM:
   1C09 95 00         [ 4]   51         sta     RAM_start,x
   1C0B E8            [ 2]   52         inx
   1C0C E0 80         [ 2]   53         cpx     #0x80
   1C0E D0 F9         [ 4]   54         bne     ZERORAM
   1C10 A9 00         [ 2]   55         lda     #0x00                                   ; Initialize these registers to 0x00
   1C12 8D 01 03      [ 4]   56         sta     transport_control_reg_a                 ; Clear transport control A, select DDRA
   1C15 8D 00 03      [ 4]   57         sta     transport_periph$ddr_reg_a              ; UART data inputs
   1C18 8D 81 03      [ 4]   58         sta     audio_control_reg_a                     ; Clear audio control A, select DDRA
   1C1B 8D 80 03      [ 4]   59         sta     audio_periph$ddr_reg_a                  ; Comparator inputs
   1C1E 8D 83 03      [ 4]   60         sta     audio_control_reg_b                     ; Clear audio control B
   1C21 8D 05 02      [ 4]   61         sta     U18_edge_detect_control_DI_pos          ; Detect PROG button release
   1C24 8D 03 03      [ 4]   62         sta     transport_control_reg_b                 ; Clear transport control B, select DDRB
   1C27 8D 01 02      [ 4]   63         sta     U18_DDRA                                ; Buttons are inputs
   1C2A A9 02         [ 2]   64         lda     #0x02
   1C2C 8D 81 02      [ 4]   65         sta     U19_DDRA                                ; AGC and MIKESW are inputs, RESET Light output
   1C2F A9 FF         [ 2]   66         lda     #0xFF
   1C31 8D 82 03      [ 4]   67         sta     audio_periph$ddr_reg_b                  ; DAC08 outputs
   1C34 8D 03 02      [ 4]   68         sta     U18_DDRB                                ; Button lights are outputs
   1C37 8D 83 02      [ 4]   69         sta     U19_DDRB                                ; CPU card lights are outputs
   1C3A A9 FC         [ 2]   70         lda     #0xFC
   1C3C 8D 02 03      [ 4]   71         sta     transport_periph$ddr_reg_b              ; transport control, chip control are outputs, PB1 & PB0 inputs
   1C3F A9 2E         [ 2]   72         lda     #0x2E
   1C41 8D 01 03      [ 4]   73         sta     transport_control_reg_a                 ; transport CA2 is Read strobe (~DDR), set IRQA bit on ~DR low to high 
   1C44 8D 03 03      [ 4]   74         sta     transport_control_reg_b                 ; transport CB2 is Write strobe (~THRL), set IRQB bit on CB1 low to high
   1C47 A9 3C         [ 2]   75         lda     #0x3C
   1C49 8D 81 03      [ 4]   76         sta     audio_control_reg_a                     ; CA2 High - Disable BG Audio
   1C4C 8D 83 03      [ 4]   77         sta     audio_control_reg_b                     ; CB2 high - Disable Tape Audio
   1C4F A9 64         [ 2]   78         lda     #0x64
   1C51 85 53         [ 3]   79         sta     TIMER_1MS_R                             ; 100 - init 1 msec master counter
   1C53 A9 1E         [ 2]   80         lda     #0x1E
   1C55 85 56         [ 3]   81         sta     TIMER_10S                               ; Init a 5 minute timer
   1C57 A9 64         [ 2]   82         lda     #0x64
   1C59 85 55         [ 3]   83         sta     TIMER_100MS_R                           ; 100 - init 0.1 sec master counter
   1C5B A9 10         [ 2]   84         lda     #0x10                                   ; 16
   1C5D 85 63         [ 3]   85         sta     AGC_GAIN                                ; Set initial AGC gain value
   1C5F A9 10         [ 2]   86         lda     #TAPEMODE_STOP
   1C61 20 7C 1D      [ 6]   87         jsr     TAPECMD                                 ; STOP tape
   1C64 A9 28         [ 2]   88         lda     #0x28                                   ; this will count 4 seconds
   1C66 85 54         [ 3]   89         sta     TIMER_100MS_A
   1C68 A9 64         [ 2]   90         lda     #0x64                                   ; reset master timer
   1C6A 85 53         [ 3]   91         sta     TIMER_1MS_R
   1C6C                      92 $1:
   1C6C 20 8D 1E      [ 6]   93         jsr     TUPDATE                                 ; do not much for 4 seconds
   1C6F A5 54         [ 3]   94         lda     TIMER_100MS_A
   1C71 D0 F9         [ 4]   95         bne     $1
   1C73                      96 REWIND:
   1C73 A9 40         [ 2]   97         lda     #TAPEMODE_REWIND
   1C75 20 7C 1D      [ 6]   98         jsr     TAPECMD                                 ; REWIND tape
   1C78                      99 $22:
   1C78 A9 00         [ 2]  100         lda     #0x00
   1C7A 85 58         [ 3]  101         sta     ZEROCROSS_CTR                           ; counter to zero
                            102 ; Look for the long tone at the beginning of tape
   1C7C                     103 $2:
   1C7C 20 8D 1E      [ 6]  104         jsr     TUPDATE                                 ; housekeeping
   1C7F AD 03 03      [ 4]  105         lda     transport_control_reg_b                 ; loop until we see tone marking beginning of tape
   1C82 10 F8         [ 4]  106         bpl     $2
   1C84 A9 06         [ 2]  107         lda     #0x06
   1C86 85 54         [ 3]  108         sta     TIMER_100MS_A                           ; set 0.6 second timer
   1C88 A9 64         [ 2]  109         lda     #0x64                                   ; 100 rising edge transitions
   1C8A 85 53         [ 3]  110         sta     TIMER_1MS_R
   1C8C                     111 $3:
   1C8C 20 8D 1E      [ 6]  112         jsr     TUPDATE                                 ; housekeeping
   1C8F AD 03 03      [ 4]  113         lda     transport_control_reg_b                 ; loop until 100 transport CB1 rising edges or 0.6 secs expired
   1C92 10 0B         [ 4]  114         bpl     $4                                      ; (> 83.333 Hz for 100 zero crossings)
   1C94 E6 58         [ 5]  115         inc     ZEROCROSS_CTR                           ; count transitions
   1C96 AD 02 03      [ 4]  116         lda     transport_periph$ddr_reg_b
   1C99 A5 58         [ 3]  117         lda     ZEROCROSS_CTR
   1C9B C9 64         [ 2]  118         cmp     #0x64
   1C9D B0 0B         [ 4]  119         bcs     FINDTRK                                 ; happened 100 times, tape is at the beginning, jump ahead
   1C9F                     120 $4:
   1C9F A5 54         [ 3]  121         lda     TIMER_100MS_A
   1CA1 D0 E9         [ 4]  122         bne     $3
   1CA3 4C 78 1C      [ 3]  123         jmp     $22
                            124 ; unused instructions start
   1CA6 C9 60         [ 2]  125         cmp     #0x60
   1CA8 90 00         [ 4]  126         bcc     FINDTRK
                            127 ; unused instructions end
                            128 ;
   1CAA                     129 FINDTRK:
   1CAA A9 20         [ 2]  130         lda     #TAPEMODE_FFWD
   1CAC 20 7C 1D      [ 6]  131         jsr     TAPECMD                                 ; FFWD tape
   1CAF A9 19         [ 2]  132         lda     #0x19
   1CB1 85 54         [ 3]  133         sta     TIMER_100MS_A                           ; 2.5 secs
   1CB3 A9 64         [ 2]  134         lda     #0x64
   1CB5 85 53         [ 3]  135         sta     TIMER_1MS_R
   1CB7                     136 $5:
   1CB7 20 8D 1E      [ 6]  137         jsr     TUPDATE                                 ; do housekeeping stuff
   1CBA A5 54         [ 3]  138         lda     TIMER_100MS_A
   1CBC D0 F9         [ 4]  139         bne     $5
   1CBE A9 00         [ 2]  140         lda     #0x00
   1CC0 85 59         [ 3]  141         sta     TRACK_CTR
   1CC2 20 97 1D      [ 6]  142         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1CC5 A9 40         [ 2]  143         lda     #TAPEMODE_REWIND
   1CC7 20 7C 1D      [ 6]  144         jsr     TAPECMD                                 ; REWIND tape
   1CCA 20 97 1D      [ 6]  145         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1CCD A9 FA         [ 2]  146         lda     #0xFA
   1CCF 85 50         [ 3]  147         sta     TIMER_1MS_A
   1CD1                     148 $30:
   1CD1 20 8D 1E      [ 6]  149         jsr     TUPDATE                                 ; housekeeping
   1CD4 A5 50         [ 3]  150         lda     TIMER_1MS_A
   1CD6 D0 F9         [ 4]  151         bne     $30                                     ; delay for 250 ms
   1CD8 A9 20         [ 2]  152         lda     #TAPEMODE_FFWD
   1CDA 20 7C 1D      [ 6]  153         jsr     TAPECMD                                 ; FFWD tape
   1CDD 20 97 1D      [ 6]  154         jsr     WAITTONE                                ; wait for tone signaling beginning of track
   1CE0 E6 59         [ 5]  155         inc     TRACK_CTR
   1CE2 A9 10         [ 2]  156         lda     #TAPEMODE_STOP
   1CE4 20 7C 1D      [ 6]  157         jsr     TAPECMD                                 ; STOP tape
   1CE7 A9 80         [ 2]  158         lda     #TAPEMODE_PLAY
   1CE9 20 7C 1D      [ 6]  159         jsr     TAPECMD                                 ; PLAY tape
   1CEC 20 BA 1D      [ 6]  160         jsr     WAITCD                                  ; wait for carrier
   1CEF A9 10         [ 2]  161         lda     #TAPEMODE_STOP
   1CF1 20 7C 1D      [ 6]  162         jsr     TAPECMD                                 ; STOP Tape
   1CF4 20 4F 1D      [ 6]  163         jsr     INITBRDS                                ; init the boards
   1CF7                     164 WAITPLAY:
   1CF7 20 8D 1E      [ 6]  165         jsr     TUPDATE                                 ; do housekeeping stuff
   1CFA 20 1A 1F      [ 6]  166         jsr     AGCUPD                                  ; do AGC Mic Logic
   1CFD A5 5A         [ 3]  167         lda     PROG_CTR                                ; wait until we are triggered
   1CFF D0 10         [ 4]  168         bne     STARTPLAY                               ; then jump
   1D01 A9 02         [ 2]  169         lda     #0x02                                   ; else
   1D03 8D 80 02      [ 4]  170         sta     U19_PORTA                               ; turn on RESET button light
   1D06 A9 00         [ 2]  171         lda     #0x00
   1D08 8D 02 02      [ 4]  172         sta     U18_PORTB                               ; turn off all other button lights
   1D0B A5 56         [ 3]  173         lda     TIMER_10S                               ; has the 5 minute timer run out?
   1D0D D0 E8         [ 4]  174         bne     WAITPLAY                                ; no, keep looping
   1D0F E6 5A         [ 5]  175         inc     PROG_CTR                                ; yes, simulate a PROG button press
                            176 ;   we have been started!
   1D11                     177 STARTPLAY:
   1D11 20 4F 1D      [ 6]  178         jsr     INITBRDS                                ; init the boards
   1D14 A9 00         [ 2]  179         lda     #0x00
   1D16 8D 80 02      [ 4]  180         sta     U19_PORTA                               ; turn off RESET button light
   1D19 A9 80         [ 2]  181         lda     #0x80
   1D1B 8D 02 02      [ 4]  182         sta     U18_PORTB                               ; turn off all but PROG light
   1D1E A9 80         [ 2]  183         lda     #TAPEMODE_PLAY
   1D20 20 7C 1D      [ 6]  184         jsr     TAPECMD                                 ; PLAY tape
   1D23 20 BA 1D      [ 6]  185         jsr     WAITCD                                  ; wait for carrier
   1D26 C6 5A         [ 5]  186         dec     PROG_CTR                                  ; no longer triggered
   1D28 20 E0 1D      [ 6]  187         jsr     PLAYTRK                                 ; play a track!
   1D2B 20 4F 1D      [ 6]  188         jsr     INITBRDS                                ; init the boards
   1D2E A9 1E         [ 2]  189         lda     #0x1E
   1D30 85 56         [ 3]  190         sta     TIMER_10S                               ; set a 5 min timer
   1D32 A9 64         [ 2]  191         lda     #0x64
   1D34 85 55         [ 3]  192         sta     TIMER_100MS_R
   1D36 E6 59         [ 5]  193         inc     TRACK_CTR                               ; track counter
   1D38 A5 59         [ 3]  194         lda     TRACK_CTR
   1D3A C9 1A         [ 2]  195         cmp     #0x1A                                   ; 26?
   1D3C 90 03         [ 4]  196         bcc     NEXTTRK
   1D3E 4C 73 1C      [ 3]  197         jmp     REWIND                                  ; rewind the tape after the total number of tracks are done
                            198 ; go to next track
   1D41                     199 NEXTTRK:
   1D41 20 BA 1D      [ 6]  200         jsr     WAITCD                                  ; wait for carrier
   1D44 A9 10         [ 2]  201         lda     #TAPEMODE_STOP
   1D46 20 7C 1D      [ 6]  202         jsr     TAPECMD                                 ; STOP tape
   1D49 20 D1 1E      [ 6]  203         jsr     AGCMICRD                                ; Read the AGC mic level
   1D4C 4C F7 1C      [ 3]  204         jmp     WAITPLAY
                            205 ;
                            206 ;       Init boards
                            207 ;
   1D4F                     208 INITBRDS:
   1D4F A9 3C         [ 2]  209         lda     #0x3C
   1D51 8D 83 03      [ 4]  210         sta     audio_control_reg_b                     ; CB2 High (Disable Tape Audio)
   1D54 A9 34         [ 2]  211         lda     #0x34
   1D56 8D 81 03      [ 4]  212         sta     audio_control_reg_a                     ; CA2 Low (Enable BG Audio)
   1D59 A2 00         [ 2]  213         ldx     #0x00
   1D5B                     214 NEXTBRD:
   1D5B A9 30         [ 2]  215         lda     #0x30
   1D5D 95 81         [ 4]  216         sta     board_1_control_reg_a,x                 ; boardX CA2 low, DDR select
   1D5F 95 83         [ 4]  217         sta     board_1_control_reg_b,x                 ; boardX CB2 low, DDR select
   1D61 A9 FF         [ 2]  218         lda     #0xFF
   1D63 95 80         [ 4]  219         sta     board_1_periph$ddr_reg_a,x              ; all A pins to outputs
   1D65 95 82         [ 4]  220         sta     board_1_periph$ddr_reg_b,x              ; all B pins to outputs
   1D67 A9 34         [ 2]  221         lda     #0x34
   1D69 95 81         [ 4]  222         sta     board_1_control_reg_a,x                 ; A peripheral selected
   1D6B 95 83         [ 4]  223         sta     board_1_control_reg_b,x                 ; B peripheral selected
   1D6D A9 00         [ 2]  224         lda     #0x00
   1D6F 95 80         [ 4]  225         sta     board_1_periph$ddr_reg_a,x              ; A solenoids off
   1D71 95 82         [ 4]  226         sta     board_1_periph$ddr_reg_b,x              ; B solenoids off
   1D73 E8            [ 2]  227         inx
   1D74 E8            [ 2]  228         inx
   1D75 E8            [ 2]  229         inx
   1D76 E8            [ 2]  230         inx
   1D77 E0 20         [ 2]  231         cpx     #0x20                                   ; do for boards 1-8
   1D79 90 E0         [ 4]  232         bcc     NEXTBRD
   1D7B 60            [ 6]  233         rts
                            234 ;
                            235 ;       Send Transport command for 0.250 sec
                            236 ;       (Unified)
                            237 ;
   1D7C                     238 TAPECMD:
   1D7C 8D 02 03      [ 4]  239         sta     transport_periph$ddr_reg_b              ; enable output line
   1D7F A9 FA         [ 2]  240         lda     #0xFA
   1D81 85 50         [ 3]  241         sta     TIMER_1MS_A
   1D83                     242 $6:
   1D83 20 8D 1E      [ 6]  243         jsr     TUPDATE                                 ; check for PROG button push
   1D86 A5 50         [ 3]  244         lda     TIMER_1MS_A
   1D88 D0 F9         [ 4]  245         bne     $6
   1D8A AD 02 03      [ 4]  246         lda     transport_periph$ddr_reg_b
   1D8D 29 60         [ 2]  247         and     #TAPEMODE_REWIND | #TAPEMODE_FFWD       ; Is it a REWIND or FFWD?
   1D8F D0 05         [ 4]  248         bne     $31                                     ; Yes, go to exit
   1D91 A9 00         [ 2]  249         lda     #0x00                                   ; else unassert STOP or PLAY
   1D93 8D 02 03      [ 4]  250         sta     transport_periph$ddr_reg_b              ; and then exit
   1D96                     251 $31:
   1D96 60            [ 6]  252         rts
                            253 ;
                            254 ;       Wait for tone during Fast Forward, signaling beginning of track
                            255 ;       (50Hz or above, for 33 zero crossing) 
                            256 ;
   1D97                     257 WAITTONE:
   1D97 A9 00         [ 2]  258         lda     #0x00
   1D99 85 58         [ 3]  259         sta     ZEROCROSS_CTR
   1D9B                     260 $8:
   1D9B AD 02 03      [ 4]  261         lda     transport_periph$ddr_reg_b
   1D9E A9 0A         [ 2]  262         lda     #0x0A
   1DA0 85 50         [ 3]  263         sta     TIMER_1MS_A                             ; 10 msec
   1DA2 E6 58         [ 5]  264         inc     ZEROCROSS_CTR
   1DA4 A5 58         [ 3]  265         lda     ZEROCROSS_CTR
   1DA6 C9 21         [ 2]  266         cmp     #0x21                                   ; wait for 33 rising edges, each within 10ms window
   1DA8 B0 0F         [ 4]  267         bcs     $10                                     ; timeout - exit
   1DAA                     268 $9:
   1DAA 20 8D 1E      [ 6]  269         jsr     TUPDATE                                 ; housekeeping
   1DAD A5 50         [ 3]  270         lda     TIMER_1MS_A
   1DAF F0 E6         [ 4]  271         beq     WAITTONE                                ; 10 msec done yet? then loop
   1DB1 AD 03 03      [ 4]  272         lda     transport_control_reg_b                 ; transport CB1 rising edge?
   1DB4 10 F4         [ 4]  273         bpl     $9                                      ; if not, extend the looping
   1DB6 4C 9B 1D      [ 3]  274         jmp     $8                                      ; else loop but keep timeout going
   1DB9                     275 $10:
   1DB9 60            [ 6]  276         rts
                            277 ;
                            278 ;       Wait for carrier / start of data
                            279 ;
                            280 
                            281 ; Wait for 250ms
   1DBA                     282 WAITCD:
   1DBA A9 FA         [ 2]  283         lda     #0xFA
   1DBC 85 50         [ 3]  284         sta     TIMER_1MS_A                             ; 250 msec
   1DBE                     285 $11:
   1DBE 20 8D 1E      [ 6]  286         jsr     TUPDATE                                 ; housekeeping
   1DC1 A5 50         [ 3]  287         lda     TIMER_1MS_A
   1DC3 D0 F9         [ 4]  288         bne     $11
                            289 
                            290 ; Wait for 160ms of consecutive zero crossings
   1DC5                     291 $12:
   1DC5 20 8D 1E      [ 6]  292         jsr     TUPDATE                                 ; housekeeping
   1DC8 AD 02 03      [ 4]  293         lda     transport_periph$ddr_reg_b
   1DCB 6A            [ 2]  294         ror     a
   1DCC 90 F7         [ 4]  295         bcc     $12
   1DCE A9 A0         [ 2]  296         lda     #0xA0                                   ; 160 msec
   1DD0 85 50         [ 3]  297         sta     TIMER_1MS_A
   1DD2                     298 $13:
   1DD2 20 8D 1E      [ 6]  299         jsr     TUPDATE                                 ; housekeeping
   1DD5 AD 02 03      [ 4]  300         lda     transport_periph$ddr_reg_b
   1DD8 6A            [ 2]  301         ror     a
   1DD9 90 EA         [ 4]  302         bcc     $12
   1DDB A5 50         [ 3]  303         lda     TIMER_1MS_A
   1DDD D0 F3         [ 4]  304         bne     $13
   1DDF 60            [ 6]  305         rts
                            306 ;
                            307 ;       Play a track
                            308 ;
   1DE0                     309 PLAYTRK:
   1DE0 AD 00 03      [ 4]  310         lda     transport_periph$ddr_reg_a
   1DE3 A9 40         [ 2]  311         lda     #0x40
   1DE5 85 82         [ 3]  312         sta     board_1_periph$ddr_reg_b                ; only Board 1 PB6 on
   1DE7 85 86         [ 3]  313         sta     board_2_periph$ddr_reg_b                ; only Board 2 PB6 on
   1DE9 85 8A         [ 3]  314         sta     board_3_periph$ddr_reg_b                ; only Board 3 PB6 on
   1DEB 85 8E         [ 3]  315         sta     board_4_periph$ddr_reg_b                ; only Board 4 PB6 on
   1DED A9 3C         [ 2]  316         lda     #0x3C
   1DEF 8D 81 03      [ 4]  317         sta     audio_control_reg_a                     ; CA2 High (Disable Other Audio)
   1DF2 A9 34         [ 2]  318         lda     #0x34
   1DF4 8D 83 03      [ 4]  319         sta     audio_control_reg_b                     ; CB2 Low (Enable Tape Audio)
   1DF7 A9 60         [ 2]  320         lda     #0x60
   1DF9 85 82         [ 3]  321         sta     board_1_periph$ddr_reg_b                ; ???
   1DFB                     322 $14:
   1DFB AD 02 03      [ 4]  323         lda     transport_periph$ddr_reg_b
   1DFE 4A            [ 2]  324         lsr     a
   1DFF 90 11         [ 4]  325         bcc     LOSTCD                                  ; b0=0, no carrier, exit
   1E01 20 1A 1F      [ 6]  326         jsr     AGCUPD                                  ; do AGC Mic Logic
   1E04 20 8D 1E      [ 6]  327         jsr     TUPDATE                                 ; housekeeping
   1E07 AD 01 03      [ 4]  328         lda     transport_control_reg_a                 ; Did we get a byte?
   1E0A 10 EF         [ 4]  329         bpl     $14                                     ; No, loop
   1E0C 20 24 1E      [ 6]  330         jsr     PROTOHAND                               ; Yes, Process Incoming Byte
   1E0F 4C FB 1D      [ 3]  331         jmp     $14
                            332 
                            333 ;       Lost carrier - wait 100 msec for more data before giving up
   1E12                     334 LOSTCD:
   1E12 A9 64         [ 2]  335         lda     #0x64                                   ; 100 msec
   1E14 85 50         [ 3]  336         sta     TIMER_1MS_A
   1E16                     337 $15:
   1E16 20 8D 1E      [ 6]  338         jsr     TUPDATE
   1E19 AD 02 03      [ 4]  339         lda     transport_periph$ddr_reg_b
   1E1C 4A            [ 2]  340         lsr     a
   1E1D B0 C1         [ 4]  341         bcs     PLAYTRK                                 ; carrier
   1E1F A5 50         [ 3]  342         lda     TIMER_1MS_A
   1E21 D0 F3         [ 4]  343         bne     $15
   1E23 60            [ 6]  344         rts
                            345 ;
                            346 ; Protocol handler
                            347 ;
   1E24                     348 PROTOHAND:
   1E24 AD 00 03      [ 4]  349         lda     transport_periph$ddr_reg_a
   1E27 29 7F         [ 2]  350         and     #0x7F                                   ; insure data is ASCII
   1E29 85 5C         [ 3]  351         sta     TAPE_BYTE                               ; store it here
   1E2B 29 7E         [ 2]  352         and     #0x7E                                   ; ignore bottom bit
   1E2D C9 22         [ 2]  353         cmp     #0x22                                   ; is it 0x22 or 0x23?
   1E2F F0 3A         [ 4]  354         beq     PROCCHNL                                ; if so, process as channel
   1E31 C9 32         [ 2]  355         cmp     #0x32                                   ; is it < 0x32 ?
   1E33 90 4F         [ 4]  356         bcc     $18                                     ; ignore it
   1E35 C9 3A         [ 2]  357         cmp     #0x3A                                   ; is it < 0x3A
   1E37 90 32         [ 4]  358         bcc     PROCCHNL                                ; process as channel (0x32 to 0x39)
   1E39 A5 5C         [ 3]  359         lda     TAPE_BYTE
   1E3B C9 41         [ 2]  360         cmp     #0x41                                   ; is it < 0x41?
   1E3D 90 45         [ 4]  361         bcc     $18                                     ; ignore it
   1E3F C9 51         [ 2]  362         cmp     #0x51                                   ; is it >= 0x51?
   1E41 B0 41         [ 4]  363         bcs     $18                                     ; ignore it
   1E43 A6 64         [ 3]  364         ldx     CURR_PORT                               ; X = current board address
   1E45 38            [ 2]  365         sec                                             ; (it's 0x41 to 0x50)
   1E46 E9 41         [ 2]  366         sbc     #0x41                                   ; subtract 0x41
   1E48 C9 08         [ 2]  367         cmp     #0x08
   1E4A 90 02         [ 4]  368         bcc     $16                                     ; process as command
   1E4C E8            [ 2]  369         inx
   1E4D E8            [ 2]  370         inx
   1E4E                     371 $16:
   1E4E 29 07         [ 2]  372         and     #0x07                                   ; lookup bitmask in A
   1E50 A8            [ 2]  373         tay
   1E51 B9 85 1E      [ 5]  374         lda     MASKTBL,y
   1E54 85 5D         [ 3]  375         sta     SOL_MASK                                ; store mask in SOL_MASK
   1E56 A5 5E         [ 3]  376         lda     CURR_CHANNEL
   1E58 4A            [ 2]  377         lsr     a                                       ; get on/off in carry
   1E59 B0 09         [ 4]  378         bcs     $17                                     ; if on, jump
   1E5B A5 5D         [ 3]  379         lda     SOL_MASK
   1E5D 49 FF         [ 2]  380         eor     #0xFF
   1E5F 35 00         [ 4]  381         and     RAM_start,x
   1E61 95 00         [ 4]  382         sta     RAM_start,x                             ; turn off solenoid
   1E63 60            [ 6]  383         rts
                            384 ;
   1E64                     385 $17:
   1E64 A5 5D         [ 3]  386         lda     SOL_MASK
   1E66 15 00         [ 4]  387         ora     RAM_start,x
   1E68 95 00         [ 4]  388         sta     RAM_start,x                             ; turn on solenoid
   1E6A 60            [ 6]  389         rts
                            390 ;
   1E6B                     391 PROCCHNL:
   1E6B A5 5C         [ 3]  392         lda     TAPE_BYTE                               ; put channel byte in CURR_CHANNEL
   1E6D 85 5E         [ 3]  393         sta     CURR_CHANNEL
   1E6F 29 7E         [ 2]  394         and     #0x7E
   1E71 C9 22         [ 2]  395         cmp     #0x22
   1E73 D0 05         [ 4]  396         bne     CONVCHNL
   1E75 A9 98         [ 2]  397         lda     #0x98                                   ; process 0x22 or 0x23
   1E77 85 64         [ 3]  398         sta     CURR_PORT                               ; set this to 0x98 - board 7
   1E79 60            [ 6]  399         rts
                            400 ;
   1E7A                     401 CONVCHNL:
   1E7A 38            [ 2]  402         sec                                             ; process channel
   1E7B E9 32         [ 2]  403         sbc     #0x32
   1E7D 0A            [ 2]  404         asl     a
   1E7E 18            [ 2]  405         clc
   1E7F 69 80         [ 2]  406         adc     #0x80
   1E81 85 64         [ 3]  407         sta     CURR_PORT                               ; (X-0x32) * 2 + 0x80
   1E83 60            [ 6]  408         rts
   1E84                     409 $18:
   1E84 60            [ 6]  410         rts
                            411 ;
                            412 ; bit mask table
                            413 ;
   1E85                     414 MASKTBL:
   1E85 01 02 04 08         415         .db     0x01,0x02,0x04,0x08
   1E89 10 20 40 80         416         .db     0x10,0x20,0x40,0x80
                            417 ;
                            418 ;       Housekeeping routine
                            419 ;       TIMER_1MS_A used on entry
                            420 ;
   1E8D                     421 TUPDATE:
   1E8D AD 05 02      [ 4]  422         lda     U18_edge_detect_control_DI_pos          ; Did the PROG button get pushed or timer expire?
   1E90 85 5F         [ 3]  423         sta     TIMER_TMP                               ; store this state in TIMER_TMP
   1E92 F0 3C         [ 4]  424         beq     TEXIT                                   ; No flags set, return
   1E94 29 40         [ 2]  425         and     #0x40                                   ; PROG pushed?
   1E96 F0 04         [ 4]  426         beq     $20                                     ; if not, check if timer expired
   1E98 A9 01         [ 2]  427         lda     #0x01
   1E9A 85 5A         [ 3]  428         sta     PROG_CTR                                ; Mark as started
   1E9C                     429 $20:
   1E9C A5 5F         [ 3]  430         lda     TIMER_TMP                               ; check timer irq bit
   1E9E 10 30         [ 4]  431         bpl     TEXIT                                   ; if timer not expired, return
                            432 ; Adjust Timer routine
   1EA0 AD 04 02      [ 4]  433         lda     U18_timer                               ; read timer in U18
   1EA3 49 FF         [ 2]  434         eor     #0xFF                                   ; flip the bits
   1EA5 4A            [ 2]  435         lsr     a                                       ; keep the top 5 bits
   1EA6 4A            [ 2]  436         lsr     a
   1EA7 4A            [ 2]  437         lsr     a
   1EA8 85 57         [ 3]  438         sta     TIMER_TMP1                              ; store them
   1EAA 90 02         [ 4]  439         bcc     $21                                     ; bcc on timer bit D2
   1EAC E6 57         [ 5]  440         inc     TIMER_TMP1                              ; round up?
                            441                                                         ; now TIMER_TMP1 has the number of 8us 
                            442                                                         ;   intervals since timer expired
   1EAE                     443 $21:
   1EAE A9 7A         [ 2]  444         lda     #0x7A                                   ; reset timer to expire every 0x7A*8 ~= 976 usec?
   1EB0 38            [ 2]  445         sec                                             ; with programming delays, this is 1 msec
   1EB1 E5 57         [ 3]  446         sbc     TIMER_TMP1
   1EB3 8D 15 02      [ 4]  447         sta     U18_timer_8T_DI                         ; set timer
   1EB6 C6 50         [ 5]  448         dec     TIMER_1MS_A                             ; decrement these timers every timer reset (1ms)
   1EB8 C6 51         [ 5]  449         dec     TIMER_1MS_B
   1EBA C6 52         [ 5]  450         dec     TIMER_1MS_C
   1EBC C6 53         [ 5]  451         dec     TIMER_1MS_R
   1EBE D0 10         [ 4]  452         bne     TEXIT                                   ; if timer TIMER_1MS_R expires, then wrap to 100
   1EC0 A9 64         [ 2]  453         lda     #0x64                                   ; 100
   1EC2 85 53         [ 3]  454         sta     TIMER_1MS_R
   1EC4 C6 54         [ 5]  455         dec     TIMER_100MS_A
   1EC6 C6 55         [ 5]  456         dec     TIMER_100MS_R
   1EC8 D0 06         [ 4]  457         bne     TEXIT                                   ; if timer TIMER_100MS_R expires, then wrap to 100
   1ECA A9 64         [ 2]  458         lda     #0x64                                   ; 100
   1ECC 85 55         [ 3]  459         sta     TIMER_100MS_R
   1ECE C6 56         [ 5]  460         dec     TIMER_10S
   1ED0                     461 TEXIT:
   1ED0 60            [ 6]  462         rts
                            463 ;
                            464 ;       Read the AGC mic level
                            465 ;       Take the average of 8 samples, and put it into AGC_LEVEL (range is 0 to 8)
                            466 ;
   1ED1                     467 AGCMICRD:
   1ED1 A9 00         [ 2]  468         lda     #0x00
   1ED3 85 61         [ 3]  469         sta     AGC_ACCUM                               ; init final agc value
   1ED5 85 62         [ 3]  470         sta     AGC_SAMPLES                             ; init agc sample counter
   1ED7 A9 0A         [ 2]  471         lda     #0x0A
   1ED9 85 54         [ 3]  472         sta     TIMER_100MS_A                           ; Start a 1 second timer
   1EDB A9 64         [ 2]  473         lda     #0x64
   1EDD 85 53         [ 3]  474         sta     TIMER_1MS_R
   1EDF                     475 $23:
   1EDF 20 8D 1E      [ 6]  476         jsr     TUPDATE                                 ; housekeeping
   1EE2 A5 54         [ 3]  477         lda     TIMER_100MS_A
   1EE4 D0 F9         [ 4]  478         bne     $23                                     ; if 1 sec, do housekeeping
   1EE6 A9 0A         [ 2]  479         lda     #0x0A
   1EE8 85 54         [ 3]  480         sta     TIMER_100MS_A
   1EEA A9 64         [ 2]  481         lda     #0x64
   1EEC 85 53         [ 3]  482         sta     TIMER_1MS_R                             ; reset timer
   1EEE A5 62         [ 3]  483         lda     AGC_SAMPLES
   1EF0 C9 08         [ 2]  484         cmp     #0x08                                   ; 8 samples?
   1EF2 F0 15         [ 4]  485         beq     $27                                     ; yes - jump to final calculation
   1EF4 E6 62         [ 5]  486         inc     AGC_SAMPLES                             ; increment the sample counter
   1EF6 A2 09         [ 2]  487         ldx     #0x09
   1EF8 38            [ 2]  488         sec
   1EF9 AD 80 03      [ 4]  489         lda     audio_periph$ddr_reg_a                  ; read the agc mic level
   1EFC                     490 $24:                                                    ; read the most significant high bit
   1EFC 2A            [ 2]  491         rol     a
   1EFD CA            [ 2]  492         dex
   1EFE 90 FC         [ 4]  493         bcc     $24
   1F00 18            [ 2]  494         clc
   1F01 8A            [ 2]  495         txa                                             ; 8=high bit7, 0=no high bits
   1F02 65 61         [ 3]  496         adc     AGC_ACCUM                               ; add it into AGC_ACCUM (do this 8 times)
   1F04 85 61         [ 3]  497         sta     AGC_ACCUM
   1F06 4C DF 1E      [ 3]  498         jmp     $23
                            499 ;
   1F09                     500 $27:
   1F09 46 61         [ 5]  501         lsr     AGC_ACCUM                               ; divide by 8 (average of 8 samples)
   1F0B 46 61         [ 5]  502         lsr     AGC_ACCUM
   1F0D 46 61         [ 5]  503         lsr     AGC_ACCUM
   1F0F A5 61         [ 3]  504         lda     AGC_ACCUM
   1F11 85 60         [ 3]  505         sta     AGC_LEVEL                               ; store agc value in AGC_LEVEL
   1F13 A9 00         [ 2]  506         lda     #0x00
   1F15 85 61         [ 3]  507         sta     AGC_ACCUM                               ; clear these 2 and return
   1F17 85 62         [ 3]  508         sta     AGC_SAMPLES
   1F19 60            [ 6]  509         rts
                            510 ;
                            511 ;        Do AGC Mic Logic
                            512 ;
   1F1A                     513 AGCUPD:
   1F1A AD 80 02      [ 4]  514         lda     U19_PORTA                               ; read AGC knob
   1F1D 49 FF         [ 2]  515         eor     #0xFF                                   ; invert the bits
   1F1F 4A            [ 2]  516         lsr     a                                       ; get into lower nibble
   1F20 4A            [ 2]  517         lsr     a
   1F21 4A            [ 2]  518         lsr     a
   1F22 4A            [ 2]  519         lsr     a
   1F23 18            [ 2]  520         clc
   1F24 65 60         [ 3]  521         adc     AGC_LEVEL                               ; add audio level to it
   1F26 AA            [ 2]  522         tax
   1F27 BD 4D 1F      [ 5]  523         lda     AGCTABLE,x                              ; and get the table value
   1F2A 85 63         [ 3]  524         sta     AGC_GAIN                                ; store this value in AGC_GAIN
   1F2C A5 52         [ 3]  525         lda     TIMER_1MS_C                             ; 10ms timer expired?
   1F2E D0 16         [ 4]  526         bne     $26                                     ; no, just update CPU Leds
   1F30 A9 0A         [ 2]  527         lda     #0x0A
   1F32 85 52         [ 3]  528         sta     TIMER_1MS_C                             ; restart 10ms timer
   1F34 A5 63         [ 3]  529         lda     AGC_GAIN                                ; every 10ms, adjust gain by 1 if needed
   1F36 CD 82 03      [ 4]  530         cmp     audio_periph$ddr_reg_b                  ; compare with current value
   1F39 90 08         [ 4]  531         bcc     $25
   1F3B F0 09         [ 4]  532         beq     $26
   1F3D EE 82 03      [ 6]  533         inc     audio_periph$ddr_reg_b                  ; increase value
   1F40 4C 46 1F      [ 3]  534         jmp     $26
                            535 ;
   1F43                     536 $25:
   1F43 CE 82 03      [ 6]  537         dec     audio_periph$ddr_reg_b                  ; decrease value
   1F46                     538 $26:
   1F46 AD 82 03      [ 4]  539         lda     audio_periph$ddr_reg_b                  ; update CPU leds with value
   1F49 8D 82 02      [ 4]  540         sta     U19_PORTB
   1F4C 60            [ 6]  541         rts
                            542 ;
                            543 ;       AGC table
                            544 ;
   1F4D                     545 AGCTABLE:
   1F4D 03 04 06 08         546         .db     0x03, 0x04, 0x06, 0x08
   1F51 10 16 20 2D         547         .db     0x10, 0x16, 0x20, 0x2D
   1F55 40 5A 80 BF         548         .db     0x40, 0x5A, 0x80, 0xBF
   1F59 FF FF FF FF         549         .db     0xFF, 0xFF, 0xFF, 0xFF
   1F5D FF                  550         .db     0xFF
                            551 ;
                            552 ; all zeros in this gap
                            553 ;
   1F5E 00 00               554         .byte   0x00,0x00
   1F60 00 00 00 00 00 00   555         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F70 00 00 00 00 00 00   556         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F80 00 00 00 00 00 00   557         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1F90 00 00 00 00 00 00   558         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FA0 00 00 00 00 00 00   559         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FB0 00 00 00 00 00 00   560         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FC0 00 00 00 00 00 00   561         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FD0 00 00 00 00 00 00   562         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FE0 00 00 00 00 00 00   563         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00 00 00
        00 00 00 00
   1FF0 00 00 00 00 00 00   564         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00 00 00
                            565 
   1FFA                     566         .org    0x1FFA
                            567 ;
                            568 ; vectors
                            569 ;
   1FFA                     570 NMIVEC:
   1FFA 00 00               571         .dw     RAM_start
   1FFC                     572 RESETVEC:
   1FFC 00 1C               573         .dw     RESET
   1FFE                     574 IRQVEC:
   1FFE 00 00               575         .dw     RAM_start
