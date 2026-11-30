                              1 
                              2 ;;;;;;;;;;;;;;;;;;;;;
                              3 ; Cyberstar v1.6
                              4 ;   by
                              5 ; David B. Philipsen
                              6 ;
                              7 ; Reverse-engineering
                              8 ;   by
                              9 ; Frank Palazzolo
                             10 ;;;;;;;;;;;;;;;;;;;;;
                             11 
                             12 ; 68HC11 Register definitions
                             13 
                     1000    14 PORTA       .equ    0x1000
                     1001    15 DDRA        .equ    0x1001
                     1002    16 PORTG       .equ    0x1002
                     1003    17 DDRG        .equ    0x1003
                     100A    18 PORTE       .equ    0x100a
                     1016    19 TOC1        .equ    0x1016
                     1018    20 TOC2        .equ    0x1018
                     1022    21 TMSK1       .equ    0x1022
                     1023    22 TFLG1       .equ    0x1023
                     1024    23 TMSK2       .equ    0x1024
                     102B    24 BAUD        .equ    0x102b
                     102C    25 SCCR1       .equ    0x102c
                     102D    26 SCCR2       .equ    0x102d
                     102E    27 SCSR        .equ    0x102e
                     102F    28 SCDR        .equ    0x102f
                     1035    29 BPROT       .equ    0x1035
                     103B    30 PPROG       .equ    0x103b
                     105C    31 CSSTRH      .equ    0x105c
                     105D    32 CSCTL       .equ    0x105d
                     105E    33 CSGADR      .equ    0x105e
                     105F    34 CSGSIZ      .equ    0x105f
                             35 
                             36 ; Constants
                     197B    37 CHKSUM      .equ    0x197B
                             38 
                             39 ; RAM locations
                             40 
                             41 ; Low RAM, shared by the boot code and MINI-MON
                     0000    42 RAMFAIL     .equ    0x0000      ; non-zero if the boot RAM test failed
                     0001    43 MONCHR      .equ    0x0001      ; MINI-MON: last character typed
                     0002    44 MONMODE     .equ    0x0002      ; MINI-MON: 0x80 = entering data, 0xC0 = data digit seen
                     0003    45 MONJMP      .equ    0x0003      ; JMP opcode (0x7E), so jsr MONJMP calls (MONADDR)
                     0004    46 MONADDR     .equ    0x0004      ; MINI-MON: current address (0x0004/0x0005)
                     0006    47 MONDATA     .equ    0x0006      ; MINI-MON: data byte being entered
                     0007    48 UNLOCK      .equ    0x0007      ; 0xDB here at reset unprotects the EEPROM
                             49 
                     0010    50 T1NXT       .equ    0x0010      ; 0x0010/0x0011
                             51 
                             52 ; scratch bytes, reused by many routines
                     0012    53 TEMP1       .equ    0x0012
                     0013    54 TEMP2       .equ    0x0013
                     0015    55 TEMP3       .equ    0x0015
                     0016    56 TEMP4       .equ    0x0016
                     0017    57 TEMP5       .equ    0x0017      ; 0x0017/0x0018
                             58 
                             59 ; if not zero, these are decremented every 0.1 second by the timer 
                     001B    60 CDTIMR1     .equ    0x001b      ; 0x001b/0x001c
                     001D    61 CDTIMR2     .equ    0x001d      ; 0x001d/0x001e
                     001F    62 CDTIMR3     .equ    0x001f      ; 0x001f/0x0020
                     0021    63 CDTIMR4     .equ    0x0021      ; 0x0021/0x0022
                     0023    64 CDTIMR5     .equ    0x0023      ; 0x0023/0x0024
                             65 
                     0027    66 T30MS       .equ    0x0027      ; used to count t1 irqs for 30ms tasks
                             67 
                             68 ; front panel keys, scanned by L8EC6, read by L8E95
                     002C    69 KEYSCAN     .equ    0x002C      ; shift register for the 3 key bits
                     002D    70 KEYCNT      .equ    0x002D      ; hold counters, 0x002D/0x002E/0x002F = UP/DOWN/ENTER
                     0030    71 KEYUP       .equ    0x0030      ; non-zero when UP was pressed
                     0031    72 KEYDOWN     .equ    0x0031      ; non-zero when DOWN was pressed
                     0032    73 KEYENTER    .equ    0x0032      ; non-zero when ENTER was pressed
                             74 
                             75 ; LCD output buffer at 0x0500-0x057F, 2-byte entries (command, char)
                     0043    76 LCDPEND     .equ    0x0043      ; non-zero while the buffer holds unsent entries
                     0044    77 LCDRPTR     .equ    0x0044      ; read pointer, used by the LCD output task
                     0046    78 LCDWPTR     .equ    0x0046      ; write pointer
                             79 
                             80 ; sync data from the SCC channel B (see protocol.txt)
                     0048    81 SYNCCNT     .equ    0x0048      ; number of bytes received
                     0049    82 SYNCCMD     .equ    0x0049      ; character after 2 or more $ or %
                     004A    83 SYNCBYTE    .equ    0x004A      ; last byte received
                     004B    84 SYNCCHAN    .equ    0x004B      ; last channel code, 0x40-0x5F
                     004C    85 SYNCBRD     .equ    0x004C      ; last board code, 0x30-0x3F
                     004D    86 SYNCESC     .equ    0x004D      ; count of $ or % received
                     004E    87 MOVEENA     .equ    0x004E      ; movement enabled if non-zero?
                     0050    88 BITMASK     .equ    0x0050      ; bit mask for the selected output
                             89 
                     0062    90 BTNLITES    .equ    0x0062      ; button lights image, sent by BUTNLIT
                             91 
                             92 ; offset counters
                     0070    93 OFFCNT1     .equ    0x0070
                     0071    94 OFFCNT2     .equ    0x0071
                     0072    95 OFFCNT3     .equ    0x0072
                     0073    96 OFFCNT4     .equ    0x0073
                     0074    97 OFFCNT5     .equ    0x0074
                             98 
                     007A    99 DECKLAT     .equ    0x007A      ; tape deck latch image (clocked by CB2), bit 0 = AVSEL1
                     007B   100 AVLATCH     .equ    0x007B      ; A/V connector latch image (clocked by CA2)
                     00AC   101 DIAGSEG     .equ    0x00AC      ; diagnostic display segment image, active low
                            102 
                            103 ; bottom bit counts every other T1OC
                     00B0   104 TSCNT       .equ    0x00B0
                     00B1   105 CVTDIGIT    .equ    0x00B1      ; digit counter for binary to decimal conversion
                            106 
                            107 ; NVRAM locations
                            108 
                            109 ;           .equ    0x0400          ; 0x07 - CPU test at boot, others?
                     0401   110 RNDENA1     .equ    0x0401          ; random movement enables, bit 0-7 (clears to 0x00)
                            111 ;           .equ    0x0402-0x0404   ; Reg digits (BCD)
                            112 ;           .equ    0x0405-0x0407   ; Liv digits (BCD)
                            113 ;           .equ    0x0408          ; 0x39 (rts) for CPU test?
                            114 
                     040B   115 CPYRTCS     .equ    0x040B          ; 0x040B/0x040C - copyright message checksum
                            116 ;           .equ    0x040D-0x040E   ; some counter? (600/65000?)
                     040F   117 ERASEFLG    .equ    0x040F          ; 0 = normal boot, 1 = erasing EEPROM
                            118 ;           .equ    0x0410-0x0411   ; some counter
                            119 ;           .equ    0x0412-0x0413   ; some counter
                            120 ;           .equ    0x0414-0x0415   ; counter - number of bad code validations
                            121 ;           .equ    0x0416-0x0417   ; counter - number of good code validations
                            122 ;           .equ    0x0418-0x0419   ; some counter
                            123 ;           .equ    0x041A-0x041B   ; some counter
                            124 
                            125 ;           .equ    0x0420-0x0421   ; some counter
                            126 ;           .equ    0x0422-0x0423   ; some counter
                            127 ;           .equ    0x0424-0x0425   ; some counter
                     0426   128 NUMBOOT     .equ    0x0426          ; counter - number of boots (0x0426/0x0427)
                            129 
                            130 ;           .equ    0x042A          ; King enable (bit 0?)
                     042B   131 RNDENA2     .equ    0x042B          ; random movement enables, more bits (clears to 0x00)
                            132 ;           .equ    0x042C-0x45B?   ; clears to 0xFF (revalid tapes?)
                            133 ;                                   ; relates to 0x0299-0x29B?
                            134 ;           .equ    0x045C          ; 00 from F7C0 stored here, R12/CNR?
                            135 
                            136 ;           .equ    0x0500-0x057F   ; LCD buffer: 32, 4-byte entries
                            137 
                            138 ;           .equ    0x0590-0x0598   ; buffer?
                            139 ;           .equ    0x05A0-         ; buffer?
                            140 
                            141 ;           .equ    0x2000-         ; STUDIO - programming mode ?
                            142 ;           .equ    0x3000-         ; ???
                            143 
                            144 ; EEPROM locations
                            145 
                            146 ;           .equ    0x0E00-0x0E0B   ; signature?
                            147 
                            148 ;           .equ    0x0E20-0x0E24   ; 4 bcd digit serial number + 0xDB
                            149 
                            150 ; Main PIA on CPU card
                     1804   151 PIA0PRA     .equ    0x1804      ; CRA-2 = 1
                     1804   152 PIA0DDRA    .equ    0x1804      ; CRA-2 = 0
                     1805   153 PIA0CRA     .equ    0x1805
                     1806   154 PIA0PRB     .equ    0x1806      ; CRB-2 = 1
                     1806   155 PIA0DDRB    .equ    0x1806      ; CRB-2 = 0
                     1807   156 PIA0CRB     .equ    0x1807
                            157 
                            158 ; Zilog 8530 SCC - A is aux serial, B is sync data
                     180C   159 SCCCTRLB    .equ    0x180C
                     180D   160 SCCCTRLA    .equ    0x180D
                     180E   161 SCCDATAB    .equ    0x180E
                     180F   162 SCCDATAA    .equ    0x180F
                            163 
                            164         .area   region1 (ABS)
   8000                     165         .org    0x8000
                            166 
                            167 ; Disassembly originally from unidasm
                            168 
   8000                     169 L8000:
   8000 7E 80 50      [ 3]  170         jmp     L8050           ; jump past copyright message
                            171 
   8003                     172 CPYRTMSG:
   8003 43 6F 70 79 72 69   173         .ascii  'Copyright (c) 1993 by David B. Philipsen Licensed by ShowBiz Pizza Time, Inc.'
        67 68 74 20 28 63
        29 20 31 39 39 33
        20 62 79 20 44 61
        76 69 64 20 42 2E
        20 50 68 69 6C 69
        70 73 65 6E 20 4C
        69 63 65 6E 73 65
        64 20 62 79 20 53
        68 6F 77 42 69 7A
        20 50 69 7A 7A 61
        20 54 69 6D 65 2C
        20 49 6E 63 2E
                            174 
   8050                     175 L8050:
   8050 0F            [ 2]  176         sei
                            177 
   8051 FC 04 26      [ 5]  178         ldd     NUMBOOT         ; increment boot cycle counter?
   8054 C3 00 01      [ 4]  179         addd    #0x0001
   8057 FD 04 26      [ 5]  180         std     NUMBOOT
                            181 
   805A CE AD 1D      [ 3]  182         ldx     #TASK2          ;
   805D FF 01 CE      [ 5]  183         stx     (0x01CE)        ; store this vector here?
   8060 7F 01 C7      [ 6]  184         clr     (0x01C7)        ; clear this vector?
   8063 CC 01 C6      [ 3]  185         ldd     #0x01C6         ;
   8066 FD 01 3E      [ 5]  186         std     (0x013E)        ; store this vector here? Some sort of RTI setup
   8069 7F 00 B0      [ 6]  187         clr     TSCNT
   806C 7F 00 4E      [ 6]  188         clr     MOVEENA
   806F 7F 00 B6      [ 6]  189         clr     (0x00B6)
   8072 7F 00 4D      [ 6]  190         clr     SYNCESC
   8075 86 03         [ 2]  191         ldaa    #0x03           ; ddr mode, enable CA1 L->H irq on
   8077 B7 10 A8      [ 4]  192         staa    (0x10A8)        ;   board 11
   807A 18 CE 00 80   [ 4]  193         ldy     #0x0080         ; delay loop
   807E                     194 L807E:
   807E 18 09         [ 4]  195         dey
   8080 26 FC         [ 3]  196         bne     L807E
   8082 86 11         [ 2]  197         ldaa    #0x11           ; ddr mode, enable CA1 H->L irq on
   8084 B7 10 A8      [ 4]  198         staa    (0x10A8)        ;   board 11
                            199 
   8087 C6 10         [ 2]  200         ldab    #0x10
   8089 BD F9 95      [ 6]  201         jsr     DIAGDGT         ; blank the diag display
                            202 
   808C B6 18 04      [ 4]  203         ldaa    PIA0PRA         ; turn off reset button light
   808F 84 BF         [ 2]  204         anda    #0xBF
   8091 B7 18 04      [ 4]  205         staa    PIA0PRA 
   8094 86 FF         [ 2]  206         ldaa    #0xFF
   8096 97 AC         [ 3]  207         staa    DIAGSEG         ; diagnostic indicator (all off)
                            208 
   8098 BD 86 C4      [ 6]  209         jsr     L86C4           ; Reset boards 1-10
   809B BD 99 A6      [ 6]  210         jsr     L99A6           ; do some stuff with diag digit??
   809E BD 8C 3C      [ 6]  211         jsr     L8C3C           ; reset LCD?
   80A1 BD 87 E8      [ 6]  212         jsr     L87E8           ; SCC - init aux serial
   80A4 BD 87 BC      [ 6]  213         jsr     L87BC           ; SCC - init sync data
   80A7 BD 8C 7E      [ 6]  214         jsr     L8C7E           ; reset LCD buffer
   80AA BD 8D 29      [ 6]  215         jsr     L8D29           ; some LCD command? (0C?)
   80AD BD 8B C0      [ 6]  216         jsr     L8BC0           ; setup Timer/SWI handlers
   80B0 BD 8B EE      [ 6]  217         jsr     L8BEE           ; ??? redundant?
   80B3 0E            [ 2]  218         cli
   80B4 BD A2 5E      [ 6]  219         jsr     LA25E           ; compute and store copyright checksum
   80B7 B6 04 0F      [ 4]  220         ldaa    ERASEFLG
   80BA 81 01         [ 2]  221         cmpa    #0x01           ; 1 means erase EEPROM!
   80BC 26 03         [ 3]  222         bne     L80C1
   80BE 7E A2 75      [ 3]  223         jmp     LA275           ; erase EEPROM: skipped if ERASEFLG !=1
   80C1                     224 L80C1:
   80C1 FC 04 0B      [ 5]  225         ldd     CPYRTCS         ; copyright checksum
   80C4 1A 83 19 7B   [ 5]  226         cpd     #CHKSUM         ; check against copyright checksum value
   80C8 26 4F         [ 3]  227         bne     LOCKUP          ; if fail, bye bye
   80CA 5F            [ 2]  228         clrb
   80CB D7 62         [ 3]  229         stab    BTNLITES        ; button light buffer?
   80CD BD F9 C5      [ 6]  230         jsr     BUTNLIT         ; turn off all button lights
   80D0 BD A3 41      [ 6]  231         jsr     LA341           ; close curtains - fire 3 bits on board 2
   80D3 B6 04 00      [ 4]  232         ldaa    (0x0400)
   80D6 81 07         [ 2]  233         cmpa    #0x07
   80D8 27 42         [ 3]  234         beq     L811C           ; if 7, go directly to CPU test
   80DA 25 29         [ 3]  235         bcs     L8105           ; higher than 7, go to init setup, retaining L/R counts
   80DC 81 06         [ 2]  236         cmpa    #0x06
   80DE 27 25         [ 3]  237         beq     L8105           ; 6, go to init setup, retaining L/R counts
   80E0 CC 00 00      [ 3]  238         ldd     #0x0000         ; 5 or lower...
   80E3 FD 04 0D      [ 5]  239         std     (0x040D)        ; clear 040D/040E counter
   80E6 CC 00 C8      [ 3]  240         ldd     #0x00C8         ; wait up to 2 seconds for a serial byte
   80E9 DD 1B         [ 4]  241         std     CDTIMR1 
   80EB                     242 L80EB:
   80EB DC 1B         [ 4]  243         ldd     CDTIMR1
   80ED 27 0B         [ 3]  244         beq     L80FA           ; timeout
   80EF BD F9 45      [ 6]  245         jsr     SERIALR
   80F2 24 F7         [ 3]  246         bcc     L80EB
   80F4 81 44         [ 2]  247         cmpa    #0x44           ; if it's a 'D', do init setup + reset L/R counts
   80F6 26 F3         [ 3]  248         bne     L80EB           ; else keep looping for 2 seconds
   80F8 20 05         [ 3]  249         bra     L80FF           ; go to init setup
   80FA                     250 L80FA:
   80FA BD 9F 1E      [ 6]  251         jsr     L9F1E
   80FD 25 1A         [ 3]  252         bcs     LOCKUP          ; bye bye
                            253 ; init setup + reset L and R counts
   80FF                     254 L80FF:
   80FF BD 9E AF      [ 6]  255         jsr     L9EAF           ; reset L counts
   8102 BD 9E 92      [ 6]  256         jsr     L9E92           ; reset R counts
                            257 ; init setup
   8105                     258 L8105:
   8105 86 39         [ 2]  259         ldaa    #0x39
   8107 B7 04 08      [ 4]  260         staa    0x0408          ; set rts here for later CPU test
   810A BD A1 D5      [ 6]  261         jsr     LA1D5           ; set 0400 to 7, reprogram EE sig if needed
   810D BD AB 17      [ 6]  262         jsr     LAB17           ; erase revalid tape section
   8110 B6 F7 C0      [ 4]  263         ldaa    LF7C0           ; a 00
   8113 B7 04 5C      [ 4]  264         staa    0x045C          ; set to R12 mode?
   8116 7E F8 00      [ 3]  265         jmp     RESET           ; reset!
                            266 
   8119 7E 81 19      [ 3]  267 LOCKUP: jmp     LOCKUP          ; infinite loop
                            268 
                            269 ; CPU test?
   811C                     270 L811C:
   811C 7F 00 79      [ 6]  271         clr     (0x0079)
   811F 7F 00 7C      [ 6]  272         clr     (0x007C)
   8122 BD 04 08      [ 6]  273         jsr     0x0408          ; rts should be here
   8125 BD 80 13      [ 6]  274         jsr     (0x8013)        ; rts is here '9'
   8128 C6 FD         [ 2]  275         ldab    #0xFD           ; tape deck STOP
   812A BD 86 E7      [ 6]  276         jsr     L86E7
   812D C6 DF         [ 2]  277         ldab    #0xDF
   812F BD 87 48      [ 6]  278         jsr     L8748   
   8132 BD 87 91      [ 6]  279         jsr     L8791   
   8135 BD 9A F7      [ 6]  280         jsr     L9AF7
   8138 BD 9C 51      [ 6]  281         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   813B 7F 00 62      [ 6]  282         clr     BTNLITES
   813E BD 99 D9      [ 6]  283         jsr     L99D9
   8141 24 16         [ 3]  284         bcc     L8159           ; if carry clear, test is passed
                            285 
   8143 BD 8D E4      [ 6]  286         jsr     LCDMSG1 
   8146 49 6E 76 61 6C 69   287         .ascis  'Invalid CPU!'
        64 20 43 50 55 A1
                            288 
   8152 86 53         [ 2]  289         ldaa    #0x53
   8154 7E 82 A4      [ 3]  290         jmp     L82A4
   8157 20 FE         [ 3]  291 L8157:  bra     L8157           ; infinite loop
                            292 
   8159                     293 L8159:
   8159 BD A3 54      [ 6]  294         jsr     LA354
   815C 7F 00 AA      [ 6]  295         clr     (0x00AA)
   815F 7D 00 00      [ 6]  296         tst     RAMFAIL
   8162 27 15         [ 3]  297         beq     L8179
                            298 
   8164 BD 8D E4      [ 6]  299         jsr     LCDMSG1 
   8167 52 41 4D 20 74 65   300         .ascis  'RAM test failed!'
        73 74 20 66 61 69
        6C 65 64 A1
                            301 
   8177 20 44         [ 3]  302         bra     L81BD
                            303 
   8179                     304 L8179:
   8179 BD 8D E4      [ 6]  305         jsr     LCDMSG1 
   817C 33 32 4B 20 52 41   306         .ascis  '32K RAM OK'
        4D 20 4F CB
                            307 
                            308 ; R12 or CNR mode???
   8186 7D 04 5C      [ 6]  309         tst     (0x045C)        ; if this location is 0, good
   8189 26 08         [ 3]  310         bne     L8193
   818B CC 52 0F      [ 3]  311         ldd     #0x520F         ; else print 'R' on the far left of the first line
   818E BD 8D B5      [ 6]  312         jsr     L8DB5           ; display char here on LCD display
   8191 20 06         [ 3]  313         bra     L8199
   8193                     314 L8193:
   8193 CC 43 0F      [ 3]  315         ldd     #0x430F         ; print 'C' on the far left of the first line
   8196 BD 8D B5      [ 6]  316         jsr     L8DB5           ; display char here on LCD display
                            317 
   8199                     318 L8199:
   8199 BD 8D DD      [ 6]  319         jsr     LCDMSG2 
   819C 52 4F 4D 20 43 68   320         .ascis  'ROM Chksum='
        6B 73 75 6D BD
                            321 
   81A7 BD 97 5F      [ 6]  322         jsr     L975F           ; print the checksum on the LCD
                            323 
   81AA C6 02         [ 2]  324         ldab    #0x02           ; delay 2 secs
   81AC BD 8C 02      [ 6]  325         jsr     DLYSECS         ;
                            326 
   81AF BD 9A 27      [ 6]  327         jsr     L9A27           ; display Serial #
   81B2 BD 9E CC      [ 6]  328         jsr     L9ECC           ; display R and L counts
   81B5 BD 9B 19      [ 6]  329         jsr     L9B19           ; do the random motions if enabled
                            330 
   81B8 C6 02         [ 2]  331         ldab    #0x02           ; delay 2 secs
   81BA BD 8C 02      [ 6]  332         jsr     DLYSECS         ;
                            333 
   81BD                     334 L81BD:
   81BD F6 10 2D      [ 4]  335         ldab    SCCR2           ; disable SCI receive data interrupts
   81C0 C4 DF         [ 2]  336         andb    #0xDF
   81C2 F7 10 2D      [ 4]  337         stab    SCCR2
                            338 
   81C5 BD 9A F7      [ 6]  339         jsr     L9AF7           ; clear a bunch of ram
   81C8 C6 FD         [ 2]  340         ldab    #0xFD           ; tape deck STOP
   81CA BD 86 E7      [ 6]  341         jsr     L86E7           ;
   81CD BD 87 91      [ 6]  342         jsr     L8791           ; Reset AVSEL1
                            343 
   81D0 C6 00         [ 2]  344         ldab    #0x00           ; turn off button lights
   81D2 D7 62         [ 3]  345         stab    BTNLITES
   81D4 BD F9 C5      [ 6]  346         jsr     BUTNLIT
                            347 
   81D7                     348 L81D7:
   81D7 BD 8D E4      [ 6]  349         jsr     LCDMSG1 
   81DA 20 43 79 62 65 72   350         .ascis  ' Cyberstar v1.6'
        73 74 61 72 20 76
        31 2E B6
                            351 
   81E9 BD A2 DF      [ 6]  352         jsr     LA2DF
   81EC 24 11         [ 3]  353         bcc     L81FF
   81EE CC 52 0F      [ 3]  354         ldd     #0x520F
   81F1 BD 8D B5      [ 6]  355         jsr     L8DB5           ; display 'R' at far right of 1st line
   81F4 7D 04 2A      [ 6]  356         tst     (0x042A)
   81F7 27 06         [ 3]  357         beq     L81FF
   81F9 CC 4B 0F      [ 3]  358         ldd     #0x4B0F
   81FC BD 8D B5      [ 6]  359         jsr     L8DB5           ; display 'K' at far right of 1st line
   81FF                     360 L81FF:
   81FF BD 8D 03      [ 6]  361         jsr     L8D03
   8202 FC 02 9C      [ 5]  362         ldd     (0x029C)
   8205 1A 83 00 01   [ 5]  363         cpd     #0x0001
   8209 26 15         [ 3]  364         bne     L8220
                            365 
   820B BD 8D DD      [ 6]  366         jsr     LCDMSG2 
   820E 20 44 61 76 65 27   367         .ascis  " Dave's system  "
        73 20 73 79 73 74
        65 6D 20 A0
                            368 
   821E 20 47         [ 3]  369         bra     L8267
   8220                     370 L8220:
   8220 1A 83 03 E8   [ 5]  371         cpd     #0x03E8
   8224 2D 1B         [ 3]  372         blt     L8241
   8226 1A 83 04 4B   [ 5]  373         cpd     #0x044B
   822A 22 15         [ 3]  374         bhi     L8241
                            375 
   822C BD 8D DD      [ 6]  376         jsr     LCDMSG2 
   822F 20 20 20 53 50 54   377         .ascis  '   SPT Studio   '
        20 53 74 75 64 69
        6F 20 20 A0
                            378 
   823F 20 26         [ 3]  379         bra L8267
                            380 
   8241                     381 L8241:
   8241 CC 0E 0C      [ 3]  382         ldd     #0x0E0C
   8244 DD AD         [ 4]  383         std     (0x00AD)
   8246 FC 04 0D      [ 5]  384         ldd     (0x040D)
   8249 1A 83 02 58   [ 5]  385         cpd     #0x0258         ; 600?
   824D 22 05         [ 3]  386         bhi     L8254
   824F CC 0E 09      [ 3]  387         ldd     #0x0E09
   8252 DD AD         [ 4]  388         std     (0x00AD)
   8254                     389 L8254:
   8254 C6 29         [ 2]  390         ldab    #0x29
   8256 CE 0E 00      [ 3]  391         ldx     #0x0E00
   8259                     392 L8259:
   8259 A6 00         [ 4]  393         ldaa    0,X
   825B 4A            [ 2]  394         deca
   825C 08            [ 3]  395         inx
   825D 5C            [ 2]  396         incb
   825E 3C            [ 4]  397         pshx
   825F BD 8D B5      [ 6]  398         jsr     L8DB5           ; display char here on LCD display
   8262 38            [ 5]  399         pulx
   8263 9C AD         [ 5]  400         cpx     (0x00AD)
   8265 26 F2         [ 3]  401         bne     L8259
   8267                     402 L8267:
   8267 BD 9C 51      [ 6]  403         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   826A 7F 00 5B      [ 6]  404         clr     (0x005B)
   826D 7F 00 5A      [ 6]  405         clr     (0x005A)
   8270 7F 00 5E      [ 6]  406         clr     (0x005E)
   8273 7F 00 60      [ 6]  407         clr     (0x0060)
   8276                     408 L8276:
   8276 BD 9B 19      [ 6]  409         jsr     L9B19           ; do the random motions if enabled
   8279 96 60         [ 3]  410         ldaa    (0x0060)
   827B 27 06         [ 3]  411         beq     L8283
   827D BD A9 7C      [ 6]  412         jsr     LA97C
   8280 7E F8 00      [ 3]  413         jmp     RESET           ; reset controller
   8283                     414 L8283:
   8283 B6 18 04      [ 4]  415         ldaa    PIA0PRA 
   8286 84 06         [ 2]  416         anda    #0x06
   8288 26 08         [ 3]  417         bne     L8292           ; skip credits if up and down are pressed?
   828A BD 9C F1      [ 6]  418         jsr     L9CF1           ; print credits
   828D C6 32         [ 2]  419         ldab    #0x32
   828F BD 8C 22      [ 6]  420         jsr     DLYSECSBY100    ; delay 0.5 sec
   8292                     421 L8292:
   8292 BD 8E 95      [ 6]  422         jsr     L8E95           ; Was ENTER pressed?
   8295 81 0D         [ 2]  423         cmpa    #0x0D
   8297 26 03         [ 3]  424         bne     L829C
   8299 7E 92 92      [ 3]  425         jmp     L9292           ; If so, go to diagnostics menu
   829C                     426 L829C:
   829C BD F9 45      [ 6]  427         jsr     SERIALR
   829F 25 03         [ 3]  428         bcs     L82A4
   82A1                     429 L82A1:
   82A1 7E 83 33      [ 3]  430         jmp     L8333
   82A4                     431 L82A4:
   82A4 81 44         [ 2]  432         cmpa    #0x44           ;'D'
   82A6 26 03         [ 3]  433         bne     L82AB
   82A8 7E A3 66      [ 3]  434         jmp     LA366           ; go to Dave's Setup Utility
   82AB                     435 L82AB:
   82AB 81 53         [ 2]  436         cmpa    #0x53           ;'S'
   82AD 26 F2         [ 3]  437         bne     L82A1
                            438 
                            439 ; Serial Number Programming
                            440 
   82AF BD F9 D8      [ 6]  441         jsr     SERMSGW      
   82B2 0A 0D 45 6E 74 65   442         .ascis  '\n\rEnter security code: '
        72 20 73 65 63 75
        72 69 74 79 20 63
        6F 64 65 3A A0
                            443 
   82C9 0F            [ 2]  444         sei
   82CA BD A2 EA      [ 6]  445         jsr     LA2EA
   82CD 0E            [ 2]  446         cli
   82CE 25 61         [ 3]  447         bcs     L8331
                            448 
   82D0 BD F9 D8      [ 6]  449         jsr     SERMSGW      
   82D3 0A 0D 45 45 50 52   450         .ascii '\n\rEEPROM serial number programming enabled.'
        4F 4D 20 73 65 72
        69 61 6C 20 6E 75
        6D 62 65 72 20 70
        72 6F 67 72 61 6D
        6D 69 6E 67 20 65
        6E 61 62 6C 65 64
        2E
   82FE 0A 0D 50 6C 65 61   451         .ascis '\n\rPlease RESET the processor to continue\n\r'
        73 65 20 52 45 53
        45 54 20 74 68 65
        20 70 72 6F 63 65
        73 73 6F 72 20 74
        6F 20 63 6F 6E 74
        69 6E 75 65 0A 8D
                            452 
   8328 86 01         [ 2]  453         ldaa    #0x01           ; enable EEPROM erase
   832A B7 04 0F      [ 4]  454         staa    ERASEFLG
   832D 86 DB         [ 2]  455         ldaa    #0xDB
   832F 97 07         [ 3]  456         staa    UNLOCK
                            457 ; need to reset to get out of this 
   8331 20 FE         [ 3]  458 L8331:  bra     L8331           ; infinite loop
                            459 
   8333                     460 L8333:
   8333 96 AA         [ 3]  461         ldaa    (0x00AA)
   8335 27 12         [ 3]  462         beq     L8349
   8337 DC 1B         [ 4]  463         ldd     CDTIMR1
   8339 26 0E         [ 3]  464         bne     L8349
   833B D6 62         [ 3]  465         ldab    BTNLITES
   833D C8 20         [ 2]  466         eorb    #0x20
   833F D7 62         [ 3]  467         stab    BTNLITES
   8341 BD F9 C5      [ 6]  468         jsr     BUTNLIT 
   8344 CC 00 32      [ 3]  469         ldd     #0x0032
   8347 DD 1B         [ 4]  470         std     CDTIMR1
   8349                     471 L8349:
   8349 BD 86 A4      [ 6]  472         jsr     L86A4
   834C 24 03         [ 3]  473         bcc     L8351
   834E 7E 82 76      [ 3]  474         jmp     L8276
   8351                     475 L8351:
   8351 F6 10 2D      [ 4]  476         ldab    SCCR2  
   8354 CA 20         [ 2]  477         orab    #0x20
   8356 F7 10 2D      [ 4]  478         stab    SCCR2  
   8359 7F 00 AA      [ 6]  479         clr     (0x00AA)
   835C D6 62         [ 3]  480         ldab    BTNLITES
   835E C4 DF         [ 2]  481         andb    #0xDF
   8360 D7 62         [ 3]  482         stab    BTNLITES
   8362 BD F9 C5      [ 6]  483         jsr     BUTNLIT 
   8365 C6 02         [ 2]  484         ldab    #0x02           ; delay 2 secs
   8367 BD 8C 02      [ 6]  485         jsr     DLYSECS         ;
   836A 96 7C         [ 3]  486         ldaa    (0x007C)
   836C 27 2D         [ 3]  487         beq     L839B
   836E 96 7F         [ 3]  488         ldaa    (0x007F)
   8370 97 4E         [ 3]  489         staa    MOVEENA
   8372 D6 81         [ 3]  490         ldab    (0x0081)
   8374 BD 87 48      [ 6]  491         jsr     L8748   
   8377 96 82         [ 3]  492         ldaa    (0x0082)
   8379 85 01         [ 2]  493         bita    #0x01
   837B 26 06         [ 3]  494         bne     L8383
   837D 96 AC         [ 3]  495         ldaa    DIAGSEG
   837F 84 FD         [ 2]  496         anda    #0xFD
   8381 20 04         [ 3]  497         bra     L8387
   8383                     498 L8383:
   8383 96 AC         [ 3]  499         ldaa    DIAGSEG
   8385 8A 02         [ 2]  500         oraa    #0x02
   8387                     501 L8387:
   8387 97 AC         [ 3]  502         staa    DIAGSEG
   8389 B7 18 06      [ 4]  503         staa    PIA0PRB 
   838C B6 18 04      [ 4]  504         ldaa    PIA0PRA 
   838F 8A 20         [ 2]  505         oraa    #0x20
   8391 B7 18 04      [ 4]  506         staa    PIA0PRA 
   8394 84 DF         [ 2]  507         anda    #0xDF
   8396 B7 18 04      [ 4]  508         staa    PIA0PRA 
   8399 20 14         [ 3]  509         bra     L83AF
   839B                     510 L839B:
   839B FC 04 0D      [ 5]  511         ldd     (0x040D)
   839E 1A 83 FD E8   [ 5]  512         cpd     #0xFDE8         ; 65000?
   83A2 22 06         [ 3]  513         bhi     L83AA
   83A4 C3 00 01      [ 4]  514         addd    #0x0001
   83A7 FD 04 0D      [ 5]  515         std     (0x040D)
   83AA                     516 L83AA:
   83AA C6 F7         [ 2]  517         ldab    #0xF7           ; tape deck REWIND
   83AC BD 86 E7      [ 6]  518         jsr     L86E7
   83AF                     519 L83AF:
   83AF 7F 00 30      [ 6]  520         clr     KEYUP
   83B2 7F 00 31      [ 6]  521         clr     KEYDOWN
   83B5 7F 00 32      [ 6]  522         clr     KEYENTER
   83B8 BD 9B 19      [ 6]  523         jsr     L9B19           ; do the random motions if enabled   
   83BB BD 86 A4      [ 6]  524         jsr     L86A4
   83BE 25 EF         [ 3]  525         bcs     L83AF
   83C0 96 79         [ 3]  526         ldaa    (0x0079)
   83C2 27 17         [ 3]  527         beq     L83DB
   83C4 7F 00 79      [ 6]  528         clr     (0x0079)
   83C7 96 B5         [ 3]  529         ldaa    (0x00B5)
   83C9 81 01         [ 2]  530         cmpa    #0x01
   83CB 26 07         [ 3]  531         bne     L83D4
   83CD 7F 00 B5      [ 6]  532         clr     (0x00B5)
   83D0 86 01         [ 2]  533         ldaa    #0x01
   83D2 97 7C         [ 3]  534         staa    (0x007C)
   83D4                     535 L83D4:
   83D4 86 01         [ 2]  536         ldaa    #0x01
   83D6 97 AA         [ 3]  537         staa    (0x00AA)
   83D8 7E 9A 7F      [ 3]  538         jmp     L9A7F
   83DB                     539 L83DB:
   83DB BD 8D E4      [ 6]  540         jsr     LCDMSG1 
   83DE 20 20 20 54 61 70   541         .ascis  '   Tape start   '
        65 20 73 74 61 72
        74 20 20 A0
                            542 
   83EE D6 62         [ 3]  543         ldab    BTNLITES
   83F0 CA 80         [ 2]  544         orab    #0x80
   83F2 D7 62         [ 3]  545         stab    BTNLITES
   83F4 BD F9 C5      [ 6]  546         jsr     BUTNLIT 
   83F7 C6 FB         [ 2]  547         ldab    #0xFB           ; tape deck PLAY
   83F9 BD 86 E7      [ 6]  548         jsr     L86E7
                            549 
   83FC BD 8D CF      [ 6]  550         jsr     LCDMSG1A
   83FF 36 38 48 43 31 31   551         .ascis  '68HC11 Proto'
        20 50 72 6F 74 EF
                            552 
   840B BD 8D D6      [ 6]  553         jsr     LCDMSG2A
   840E 64 62 F0            554         .ascis  'dbp'
                            555 
   8411 C6 03         [ 2]  556         ldab    #0x03           ; delay 3 secs
   8413 BD 8C 02      [ 6]  557         jsr     DLYSECS         ;
   8416 7D 00 7C      [ 6]  558         tst     (0x007C)
   8419 27 15         [ 3]  559         beq     L8430
   841B D6 80         [ 3]  560         ldab    (0x0080)
   841D D7 62         [ 3]  561         stab    BTNLITES
   841F BD F9 C5      [ 6]  562         jsr     BUTNLIT 
   8422 D6 7D         [ 3]  563         ldab    (0x007D)
   8424 D7 78         [ 3]  564         stab    (0x0078)
   8426 D6 7E         [ 3]  565         ldab    (0x007E)
   8428 F7 10 8A      [ 4]  566         stab    (0x108A)
   842B 7F 00 7C      [ 6]  567         clr     (0x007C)
   842E 20 1D         [ 3]  568         bra     L844D
   8430                     569 L8430:
   8430 BD 8D 03      [ 6]  570         jsr     L8D03
   8433 BD 9D 18      [ 6]  571         jsr     L9D18
   8436 24 08         [ 3]  572         bcc     L8440
   8438 7D 00 B8      [ 6]  573         tst     (0x00B8)
   843B 27 F3         [ 3]  574         beq     L8430
   843D 7E 9A 60      [ 3]  575         jmp     L9A60
   8440                     576 L8440:
   8440 7D 00 B8      [ 6]  577         tst     (0x00B8)
   8443 27 EB         [ 3]  578         beq     L8430
   8445 7F 00 30      [ 6]  579         clr     KEYUP
   8448 7F 00 31      [ 6]  580         clr     KEYDOWN
   844B 20 00         [ 3]  581         bra     L844D
   844D                     582 L844D:
   844D 96 49         [ 3]  583         ldaa    SYNCCMD
   844F 26 03         [ 3]  584         bne     L8454
   8451 7E 85 A4      [ 3]  585         jmp     L85A4
   8454                     586 L8454:
   8454 7F 00 49      [ 6]  587         clr     SYNCCMD
   8457 81 31         [ 2]  588         cmpa    #0x31
   8459 26 08         [ 3]  589         bne     L8463
   845B BD A3 26      [ 6]  590         jsr     LA326
   845E BD 8D 42      [ 6]  591         jsr     L8D42
   8461 20 EA         [ 3]  592         bra     L844D
   8463                     593 L8463:
   8463 81 32         [ 2]  594         cmpa    #0x32
   8465 26 08         [ 3]  595         bne     L846F
   8467 BD A3 26      [ 6]  596         jsr     LA326
   846A BD 8D 35      [ 6]  597         jsr     L8D35
   846D 20 DE         [ 3]  598         bra     L844D
   846F                     599 L846F:
   846F 81 54         [ 2]  600         cmpa    #0x54
   8471 26 08         [ 3]  601         bne     L847B
   8473 BD A3 26      [ 6]  602         jsr     LA326
   8476 BD 8D 42      [ 6]  603         jsr     L8D42
   8479 20 D2         [ 3]  604         bra     L844D
   847B                     605 L847B:
   847B 81 5A         [ 2]  606         cmpa    #0x5A
   847D 26 1C         [ 3]  607         bne     L849B
   847F                     608 L847F:
   847F BD A3 1E      [ 6]  609         jsr     LA31E
   8482 BD 8E 95      [ 6]  610         jsr     L8E95
   8485 7F 00 32      [ 6]  611         clr     KEYENTER
   8488 7F 00 31      [ 6]  612         clr     KEYDOWN
   848B 7F 00 30      [ 6]  613         clr     KEYUP
   848E BD 99 A6      [ 6]  614         jsr     L99A6
   8491 D6 7B         [ 3]  615         ldab    AVLATCH
   8493 CA 0C         [ 2]  616         orab    #0x0C
   8495 BD 87 48      [ 6]  617         jsr     L8748   
   8498 7E 81 BD      [ 3]  618         jmp     L81BD
   849B                     619 L849B:
   849B 81 42         [ 2]  620         cmpa    #0x42
   849D 26 03         [ 3]  621         bne     L84A2
   849F 7E 98 3C      [ 3]  622         jmp     L983C
   84A2                     623 L84A2:
   84A2 81 4D         [ 2]  624         cmpa    #0x4D
   84A4 26 03         [ 3]  625         bne     L84A9
   84A6 7E 98 24      [ 3]  626         jmp     L9824
   84A9                     627 L84A9:
   84A9 81 45         [ 2]  628         cmpa    #0x45
   84AB 26 03         [ 3]  629         bne     L84B0
   84AD 7E 98 02      [ 3]  630         jmp     L9802
   84B0                     631 L84B0:
   84B0 81 58         [ 2]  632         cmpa    #0x58
   84B2 26 05         [ 3]  633         bne     L84B9
   84B4 7E 99 3F      [ 3]  634         jmp     L993F
   84B7 20 94         [ 3]  635         bra     L844D
   84B9                     636 L84B9:
   84B9 81 46         [ 2]  637         cmpa    #0x46
   84BB 26 03         [ 3]  638         bne     L84C0
   84BD 7E 99 71      [ 3]  639         jmp     L9971
   84C0                     640 L84C0:
   84C0 81 47         [ 2]  641         cmpa    #0x47
   84C2 26 03         [ 3]  642         bne     L84C7
   84C4 7E 99 7B      [ 3]  643         jmp     L997B
   84C7                     644 L84C7:
   84C7 81 48         [ 2]  645         cmpa    #0x48
   84C9 26 03         [ 3]  646         bne     L84CE
   84CB 7E 99 85      [ 3]  647         jmp     L9985
   84CE                     648 L84CE:
   84CE 81 49         [ 2]  649         cmpa    #0x49
   84D0 26 03         [ 3]  650         bne     L84D5
   84D2 7E 99 8F      [ 3]  651         jmp     L998F
   84D5                     652 L84D5:
   84D5 81 53         [ 2]  653         cmpa    #0x53
   84D7 26 03         [ 3]  654         bne     L84DC
   84D9 7E 97 BA      [ 3]  655         jmp     L97BA
   84DC                     656 L84DC:
   84DC 81 59         [ 2]  657         cmpa    #0x59
   84DE 26 03         [ 3]  658         bne     L84E3
   84E0 7E 99 D2      [ 3]  659         jmp     L99D2
   84E3                     660 L84E3:
   84E3 81 57         [ 2]  661         cmpa    #0x57
   84E5 26 03         [ 3]  662         bne     L84EA
   84E7 7E 9A A4      [ 3]  663         jmp     L9AA4
   84EA                     664 L84EA:
   84EA 81 41         [ 2]  665         cmpa    #0x41
   84EC 26 17         [ 3]  666         bne     L8505
   84EE BD 9D 18      [ 6]  667         jsr     L9D18
   84F1 25 09         [ 3]  668         bcs     L84FC
   84F3 7F 00 30      [ 6]  669         clr     KEYUP
   84F6 7F 00 31      [ 6]  670         clr     KEYDOWN
   84F9 7E 85 A4      [ 3]  671         jmp     L85A4
   84FC                     672 L84FC:
   84FC 7F 00 30      [ 6]  673         clr     KEYUP
   84FF 7F 00 31      [ 6]  674         clr     KEYDOWN
   8502 7E 9A 7F      [ 3]  675         jmp     L9A7F
   8505                     676 L8505:
   8505 81 4B         [ 2]  677         cmpa    #0x4B
   8507 26 0B         [ 3]  678         bne     L8514
   8509 BD 9D 18      [ 6]  679         jsr     L9D18
   850C 25 03         [ 3]  680         bcs     L8511
   850E 7E 85 A4      [ 3]  681         jmp     L85A4
   8511                     682 L8511:
   8511 7E 9A 7F      [ 3]  683         jmp     L9A7F
   8514                     684 L8514:
   8514 81 4A         [ 2]  685         cmpa    #0x4A
   8516 26 07         [ 3]  686         bne     L851F
   8518 86 01         [ 2]  687         ldaa    #0x01
   851A 97 AF         [ 3]  688         staa    (0x00AF)
   851C 7E 98 3C      [ 3]  689         jmp     L983C
   851F                     690 L851F:
   851F 81 4E         [ 2]  691         cmpa    #0x4E
   8521 26 0B         [ 3]  692         bne     L852E
   8523 B6 10 8A      [ 4]  693         ldaa    (0x108A)
   8526 8A 02         [ 2]  694         oraa    #0x02
   8528 B7 10 8A      [ 4]  695         staa    (0x108A)
   852B 7E 84 4D      [ 3]  696         jmp     L844D
   852E                     697 L852E:
   852E 81 4F         [ 2]  698         cmpa    #0x4F
   8530 26 06         [ 3]  699         bne     L8538
   8532 BD 9D 18      [ 6]  700         jsr     L9D18
   8535 7E 84 4D      [ 3]  701         jmp     L844D
   8538                     702 L8538:
   8538 81 50         [ 2]  703         cmpa    #0x50
   853A 26 06         [ 3]  704         bne     L8542
   853C BD 9D 18      [ 6]  705         jsr     L9D18
   853F 7E 84 4D      [ 3]  706         jmp     L844D
   8542                     707 L8542:
   8542 81 51         [ 2]  708         cmpa    #0x51
   8544 26 0B         [ 3]  709         bne     L8551
   8546 B6 10 8A      [ 4]  710         ldaa    (0x108A)
   8549 8A 04         [ 2]  711         oraa    #0x04
   854B B7 10 8A      [ 4]  712         staa    (0x108A)
   854E 7E 84 4D      [ 3]  713         jmp     L844D
   8551                     714 L8551:
   8551 81 55         [ 2]  715         cmpa    #0x55
   8553 26 07         [ 3]  716         bne     L855C
   8555 C6 01         [ 2]  717         ldab    #0x01
   8557 D7 B6         [ 3]  718         stab    (0x00B6)
   8559 7E 84 4D      [ 3]  719         jmp     L844D
   855C                     720 L855C:
   855C 81 4C         [ 2]  721         cmpa    #0x4C
   855E 26 19         [ 3]  722         bne     L8579
   8560 7F 00 49      [ 6]  723         clr     SYNCCMD
   8563 BD 9D 18      [ 6]  724         jsr     L9D18
   8566 25 0E         [ 3]  725         bcs     L8576
   8568 BD AA E8      [ 6]  726         jsr     LAAE8
   856B BD AB 56      [ 6]  727         jsr     LAB56
   856E 24 06         [ 3]  728         bcc     L8576
   8570 BD AB 25      [ 6]  729         jsr     LAB25
   8573 BD AB 46      [ 6]  730         jsr     LAB46
   8576                     731 L8576:
   8576 7E 84 4D      [ 3]  732         jmp     L844D
   8579                     733 L8579:
   8579 81 52         [ 2]  734         cmpa    #0x52
   857B 26 1A         [ 3]  735         bne     L8597
   857D 7F 00 49      [ 6]  736         clr     SYNCCMD
   8580 BD 9D 18      [ 6]  737         jsr     L9D18
   8583 25 0F         [ 3]  738         bcs     L8594
   8585 BD AA E8      [ 6]  739         jsr     LAAE8
   8588 BD AB 56      [ 6]  740         jsr     LAB56
   858B 25 07         [ 3]  741         bcs     L8594
   858D 86 FF         [ 2]  742         ldaa    #0xFF
   858F A7 00         [ 4]  743         staa    0,X
   8591 BD AA E8      [ 6]  744         jsr     LAAE8
   8594                     745 L8594:
   8594 7E 84 4D      [ 3]  746         jmp     L844D
   8597                     747 L8597:
   8597 81 44         [ 2]  748         cmpa    #0x44
   8599 26 09         [ 3]  749         bne     L85A4
   859B 7F 00 49      [ 6]  750         clr     SYNCCMD
   859E BD AB AE      [ 6]  751         jsr     LABAE
   85A1 7E 84 4D      [ 3]  752         jmp     L844D
   85A4                     753 L85A4:
   85A4 7D 00 75      [ 6]  754         tst     (0x0075)
   85A7 26 56         [ 3]  755         bne     L85FF
   85A9 7D 00 79      [ 6]  756         tst     (0x0079)
   85AC 26 51         [ 3]  757         bne     L85FF
   85AE 7D 00 30      [ 6]  758         tst     KEYUP
   85B1 26 07         [ 3]  759         bne     L85BA
   85B3 96 5B         [ 3]  760         ldaa    (0x005B)
   85B5 27 48         [ 3]  761         beq     L85FF
   85B7 7F 00 5B      [ 6]  762         clr     (0x005B)
   85BA                     763 L85BA:
   85BA CC 00 64      [ 3]  764         ldd     #0x0064
   85BD DD 23         [ 4]  765         std     CDTIMR5
   85BF                     766 L85BF:
   85BF DC 23         [ 4]  767         ldd     CDTIMR5
   85C1 27 14         [ 3]  768         beq     L85D7
   85C3 BD 9B 19      [ 6]  769         jsr     L9B19           ; do the random motions if enabled
   85C6 B6 18 04      [ 4]  770         ldaa    PIA0PRA 
   85C9 88 FF         [ 2]  771         eora    #0xFF
   85CB 84 06         [ 2]  772         anda    #0x06
   85CD 81 06         [ 2]  773         cmpa    #0x06
   85CF 26 EE         [ 3]  774         bne     L85BF
   85D1 7F 00 30      [ 6]  775         clr     KEYUP
   85D4 7E 86 80      [ 3]  776         jmp     L8680
   85D7                     777 L85D7:
   85D7 7F 00 30      [ 6]  778         clr     KEYUP
   85DA D6 62         [ 3]  779         ldab    BTNLITES
   85DC C8 02         [ 2]  780         eorb    #0x02
   85DE D7 62         [ 3]  781         stab    BTNLITES
   85E0 BD F9 C5      [ 6]  782         jsr     BUTNLIT 
   85E3 C4 02         [ 2]  783         andb    #0x02
   85E5 27 0D         [ 3]  784         beq     L85F4
   85E7 BD AA 18      [ 6]  785         jsr     LAA18
   85EA C6 1E         [ 2]  786         ldab    #0x1E
   85EC BD 8C 22      [ 6]  787         jsr     DLYSECSBY100    ; delay 0.3 sec
   85EF 7F 00 30      [ 6]  788         clr     KEYUP
   85F2 20 0B         [ 3]  789         bra     L85FF
   85F4                     790 L85F4:
   85F4 BD AA 1D      [ 6]  791         jsr     LAA1D
   85F7 C6 1E         [ 2]  792         ldab    #0x1E
   85F9 BD 8C 22      [ 6]  793         jsr     DLYSECSBY100    ; delay 0.3 sec
   85FC 7F 00 30      [ 6]  794         clr     KEYUP
   85FF                     795 L85FF:
   85FF BD 9B 19      [ 6]  796         jsr     L9B19           ; do the random motions if enabled
   8602 B6 10 0A      [ 4]  797         ldaa    PORTE
   8605 84 10         [ 2]  798         anda    #0x10
   8607 27 0B         [ 3]  799         beq     L8614
   8609 B6 18 04      [ 4]  800         ldaa    PIA0PRA 
   860C 88 FF         [ 2]  801         eora    #0xFF
   860E 84 07         [ 2]  802         anda    #0x07
   8610 81 06         [ 2]  803         cmpa    #0x06
   8612 26 1C         [ 3]  804         bne     L8630
   8614                     805 L8614:
   8614 7D 00 76      [ 6]  806         tst     (0x0076)
   8617 26 17         [ 3]  807         bne     L8630
   8619 7D 00 75      [ 6]  808         tst     (0x0075)
   861C 26 12         [ 3]  809         bne     L8630
   861E D6 62         [ 3]  810         ldab    BTNLITES
   8620 C4 FC         [ 2]  811         andb    #0xFC
   8622 D7 62         [ 3]  812         stab    BTNLITES
   8624 BD F9 C5      [ 6]  813         jsr     BUTNLIT 
   8627 BD AA 13      [ 6]  814         jsr     LAA13
   862A BD AA 1D      [ 6]  815         jsr     LAA1D
   862D 7E 9A 60      [ 3]  816         jmp     L9A60
   8630                     817 L8630:
   8630 7D 00 31      [ 6]  818         tst     KEYDOWN
   8633 26 07         [ 3]  819         bne     L863C
   8635 96 5A         [ 3]  820         ldaa    (0x005A)
   8637 27 47         [ 3]  821         beq     L8680
   8639 7F 00 5A      [ 6]  822         clr     (0x005A)
   863C                     823 L863C:
   863C CC 00 64      [ 3]  824         ldd     #0x0064
   863F DD 23         [ 4]  825         std     CDTIMR5
   8641                     826 L8641:
   8641 DC 23         [ 4]  827         ldd     CDTIMR5
   8643 27 13         [ 3]  828         beq     L8658
   8645 BD 9B 19      [ 6]  829         jsr     L9B19           ; do the random motions if enabled
   8648 B6 18 04      [ 4]  830         ldaa    PIA0PRA 
   864B 88 FF         [ 2]  831         eora    #0xFF
   864D 84 06         [ 2]  832         anda    #0x06
   864F 81 06         [ 2]  833         cmpa    #0x06
   8651 26 EE         [ 3]  834         bne     L8641
   8653 7F 00 31      [ 6]  835         clr     KEYDOWN
   8656 20 28         [ 3]  836         bra     L8680
   8658                     837 L8658:
   8658 7F 00 31      [ 6]  838         clr     KEYDOWN
   865B D6 62         [ 3]  839         ldab    BTNLITES
   865D C8 01         [ 2]  840         eorb    #0x01
   865F D7 62         [ 3]  841         stab    BTNLITES
   8661 BD F9 C5      [ 6]  842         jsr     BUTNLIT 
   8664 C4 01         [ 2]  843         andb    #0x01
   8666 27 0D         [ 3]  844         beq     L8675
   8668 BD AA 0C      [ 6]  845         jsr     LAA0C
   866B C6 1E         [ 2]  846         ldab    #0x1E
   866D BD 8C 22      [ 6]  847         jsr     DLYSECSBY100    ; delay 0.3 sec
   8670 7F 00 31      [ 6]  848         clr     KEYDOWN
   8673 20 0B         [ 3]  849         bra     L8680
   8675                     850 L8675:
   8675 BD AA 13      [ 6]  851         jsr     LAA13
   8678 C6 1E         [ 2]  852         ldab    #0x1E
   867A BD 8C 22      [ 6]  853         jsr     DLYSECSBY100    ; delay 0.3 sec
   867D 7F 00 31      [ 6]  854         clr     KEYDOWN
   8680                     855 L8680:
   8680 BD 86 A4      [ 6]  856         jsr     L86A4
   8683 25 1C         [ 3]  857         bcs     L86A1
   8685 7F 00 4E      [ 6]  858         clr     MOVEENA
   8688 BD 99 A6      [ 6]  859         jsr     L99A6
   868B BD 86 C4      [ 6]  860         jsr     L86C4           ; Reset boards 1-10
   868E 5F            [ 2]  861         clrb
   868F D7 62         [ 3]  862         stab    BTNLITES
   8691 BD F9 C5      [ 6]  863         jsr     BUTNLIT 
   8694 C6 FD         [ 2]  864         ldab    #0xFD           ; tape deck STOP
   8696 BD 86 E7      [ 6]  865         jsr     L86E7
   8699 C6 04         [ 2]  866         ldab    #0x04           ; delay 4 secs
   869B BD 8C 02      [ 6]  867         jsr     DLYSECS         ;
   869E 7E 84 7F      [ 3]  868         jmp     L847F
   86A1                     869 L86A1:
   86A1 7E 84 4D      [ 3]  870         jmp     L844D
   86A4                     871 L86A4:
   86A4 BD 9B 19      [ 6]  872         jsr     L9B19           ; do the random motions if enabled
   86A7 7F 00 23      [ 6]  873         clr     CDTIMR5
   86AA 86 19         [ 2]  874         ldaa    #0x19
   86AC 97 24         [ 3]  875         staa    CDTIMR5+1
   86AE B6 10 0A      [ 4]  876         ldaa    PORTE
   86B1 84 80         [ 2]  877         anda    #0x80
   86B3 27 02         [ 3]  878         beq     L86B7
   86B5                     879 L86B5:
   86B5 0D            [ 2]  880         sec
   86B6 39            [ 5]  881         rts
                            882 
   86B7                     883 L86B7:
   86B7 B6 10 0A      [ 4]  884         ldaa    PORTE
   86BA 84 80         [ 2]  885         anda    #0x80
   86BC 26 F7         [ 3]  886         bne     L86B5
   86BE 96 24         [ 3]  887         ldaa    CDTIMR5+1
   86C0 26 F5         [ 3]  888         bne     L86B7
   86C2 0C            [ 2]  889         clc
   86C3 39            [ 5]  890         rts
                            891 
                            892 ; Reset boards 1-10 at:
                            893 ;         0x1080, 0x1084, 0x1088, 0x108c
                            894 ;         0x1090, 0x1094, 0x1098, 0x109c
                            895 ;         0x10a0, 0x10a4
                            896 
   86C4                     897 L86C4:
   86C4 CE 10 80      [ 3]  898         ldx     #0x1080
   86C7                     899 L86C7:
   86C7 86 30         [ 2]  900         ldaa    #0x30
   86C9 A7 01         [ 4]  901         staa    1,X             ; 0x30 -> PIAxCRA, CA2 low, DDR
   86CB A7 03         [ 4]  902         staa    3,X             ; 0x30 -> PIAxCRB, CB2 low, DDR
   86CD 86 FF         [ 2]  903         ldaa    #0xFF
   86CF A7 00         [ 4]  904         staa    0,X             ; 0xFF -> PIAxDDRA, all outputs
   86D1 A7 02         [ 4]  905         staa    2,X             ; 0xFF -> PIAxDDRB, all outputs
   86D3 86 34         [ 2]  906         ldaa    #0x34
   86D5 A7 01         [ 4]  907         staa    1,X             ; 0x34 -> PIAxCRA, CA2 low, PR
   86D7 A7 03         [ 4]  908         staa    3,X             ; 0x34 -> PIAxCRB, CA2 low, PR
   86D9 6F 00         [ 6]  909         clr     0,X             ; 0x00 -> PIAxPRA, all outputs low
   86DB 6F 02         [ 6]  910         clr     2,X             ; 0x00 -> PIAxPRB, all outputs low
   86DD 08            [ 3]  911         inx
   86DE 08            [ 3]  912         inx
   86DF 08            [ 3]  913         inx
   86E0 08            [ 3]  914         inx
   86E1 8C 10 A4      [ 4]  915         cpx     #0x10A4
   86E4 2F E1         [ 3]  916         ble     L86C7
   86E6 39            [ 5]  917         rts
                            918 
                            919 ; Set the tape deck to STOP, PLAY, REWIND, or EJECT
                            920 ;                B =   0xFD, 0xFB,   0xF7, or  0xEF
   86E7                     921 L86E7:
   86E7 36            [ 3]  922         psha
   86E8 BD 9B 19      [ 6]  923         jsr     L9B19           ; do the random motions if enabled
   86EB 96 AC         [ 3]  924         ldaa    DIAGSEG         ; A = diag buffer?
   86ED C1 FB         [ 2]  925         cmpb    #0xFB           ; if bit 2 of B is 0 (PLAY)
   86EF 26 04         [ 3]  926         bne     L86F5
   86F1 84 FE         [ 2]  927         anda    #0xFE           ; clear A bit 0 (top)
   86F3 20 0E         [ 3]  928         bra     L8703
   86F5                     929 L86F5:
   86F5 C1 F7         [ 2]  930         cmpb    #0xF7           ; if bit 3 of B is 0 (REWIND)
   86F7 26 04         [ 3]  931         bne     L86FD
   86F9 84 BF         [ 2]  932         anda    #0xBF           ; clear A bit 6 (middle)
   86FB 20 06         [ 3]  933         bra     L8703
   86FD                     934 L86FD:
   86FD C1 FD         [ 2]  935         cmpb    #0xFD           ; if bit 1 of B is 0 (STOP)
   86FF 26 02         [ 3]  936         bne     L8703
   8701 84 F7         [ 2]  937         anda    #0xF7           ; clear A bit 3 (bottom)
   8703                     938 L8703:
   8703 97 AC         [ 3]  939         staa    DIAGSEG         ; update diag display buffer
   8705 B7 18 06      [ 4]  940         staa    PIA0PRB         ; init bus based on A
   8708 BD 87 3A      [ 6]  941         jsr     L873A           ; clock diagnostic indicator
   870B 96 7A         [ 3]  942         ldaa    DECKLAT         ; buffer for tape deck / av switcher?
   870D 84 01         [ 2]  943         anda    #0x01           ; preserve a/v switcher bit
   870F 97 7A         [ 3]  944         staa    DECKLAT         ;
   8711 C4 FE         [ 2]  945         andb    #0xFE           ; set bits 7-1 based on B arg
   8713 DA 7A         [ 3]  946         orab    DECKLAT
   8715 F7 18 06      [ 4]  947         stab    PIA0PRB         ; put that on the bus
   8718 BD 87 75      [ 6]  948         jsr     L8775           ; clock the tape deck
   871B C6 32         [ 2]  949         ldab    #0x32
   871D BD 8C 22      [ 6]  950         jsr     DLYSECSBY100    ; delay 0.5 sec
   8720 C6 FE         [ 2]  951         ldab    #0xFE
   8722 DA 7A         [ 3]  952         orab    DECKLAT         ; all tape bits off
   8724 F7 18 06      [ 4]  953         stab    PIA0PRB         ; unpress tape buttons
   8727 D7 7A         [ 3]  954         stab    DECKLAT
   8729 BD 87 75      [ 6]  955         jsr     L8775           ; clock the tape deck
   872C 96 AC         [ 3]  956         ldaa    DIAGSEG
   872E 8A 49         [ 2]  957         oraa    #0x49           ; reset bits top,mid,bot
   8730 97 AC         [ 3]  958         staa    DIAGSEG
   8732 B7 18 06      [ 4]  959         staa    PIA0PRB 
   8735 BD 87 3A      [ 6]  960         jsr     L873A           ; clock diagnostic indicator
   8738 32            [ 4]  961         pula
   8739 39            [ 5]  962         rts
                            963 
                            964 ; clock diagnostic indicator
   873A                     965 L873A:
   873A B6 18 04      [ 4]  966         ldaa    PIA0PRA 
   873D 8A 20         [ 2]  967         oraa    #0x20
   873F B7 18 04      [ 4]  968         staa    PIA0PRA 
   8742 84 DF         [ 2]  969         anda    #0xDF
   8744 B7 18 04      [ 4]  970         staa    PIA0PRA 
   8747 39            [ 5]  971         rts
                            972 
   8748                     973 L8748:
   8748 36            [ 3]  974         psha
   8749 37            [ 3]  975         pshb
   874A 96 AC         [ 3]  976         ldaa    DIAGSEG         ; update state machine at AC?
                            977                                 ;      gfedcba
   874C 8A 30         [ 2]  978         oraa    #0x30           ; set bb11bbbb
   874E 84 FD         [ 2]  979         anda    #0xFD           ; clr bb11bb0b
   8750 C5 20         [ 2]  980         bitb    #0x20           ; tst bit 5 (f)
   8752 26 02         [ 3]  981         bne     L8756           ; 
   8754 8A 02         [ 2]  982         oraa    #0x02           ; set bit 1 (b)
   8756                     983 L8756:
   8756 C5 04         [ 2]  984         bitb    #0x04           ; tst bit 2 (c)
   8758 26 02         [ 3]  985         bne     L875C
   875A 84 EF         [ 2]  986         anda    #0xEF           ; clr bit 4 (e)
   875C                     987 L875C:
   875C C5 08         [ 2]  988         bitb    #0x08           ; tst bit 3 (d)
   875E 26 02         [ 3]  989         bne     L8762
   8760 84 DF         [ 2]  990         anda    #0xDF           ; clr bit 5 (f)
   8762                     991 L8762:
   8762 B7 18 06      [ 4]  992         staa    PIA0PRB 
   8765 97 AC         [ 3]  993         staa    DIAGSEG
   8767 BD 87 3A      [ 6]  994         jsr     L873A           ; clock diagnostic indicator
   876A 33            [ 4]  995         pulb
   876B F7 18 06      [ 4]  996         stab    PIA0PRB 
   876E D7 7B         [ 3]  997         stab    AVLATCH
   8770 BD 87 83      [ 6]  998         jsr     L8783
   8773 32            [ 4]  999         pula
   8774 39            [ 5] 1000         rts
                           1001 
                           1002 ; High pulse on CB2, clock bits0-4 - 4 tape deck and 1 A/V switcher bit
   8775                    1003 L8775:
   8775 B6 18 07      [ 4] 1004         ldaa    PIA0CRB 
   8778 8A 38         [ 2] 1005         oraa    #0x38           
   877A B7 18 07      [ 4] 1006         staa    PIA0CRB         ; CB2 High
   877D 84 F7         [ 2] 1007         anda    #0xF7
   877F B7 18 07      [ 4] 1008         staa    PIA0CRB         ; CB2 Low
   8782 39            [ 5] 1009         rts
                           1010 
                           1011 ; High pulse on CA2
   8783                    1012 L8783:
   8783 B6 18 05      [ 4] 1013         ldaa    PIA0CRA 
   8786 8A 38         [ 2] 1014         oraa    #0x38
   8788 B7 18 05      [ 4] 1015         staa    PIA0CRA         ; CA2 High
   878B 84 F7         [ 2] 1016         anda    #0xF7
   878D B7 18 05      [ 4] 1017         staa    PIA0CRA         ; CA2 High
   8790 39            [ 5] 1018         rts
                           1019 
                           1020 ; AVSEL1 = 0
   8791                    1021 L8791:
   8791 96 7A         [ 3] 1022         ldaa    DECKLAT
   8793 84 FE         [ 2] 1023         anda    #0xFE
   8795 36            [ 3] 1024         psha
   8796 96 AC         [ 3] 1025         ldaa    DIAGSEG
   8798 8A 04         [ 2] 1026         oraa    #0x04           ; clear segment C (lower right)
   879A 97 AC         [ 3] 1027         staa    DIAGSEG
   879C 32            [ 4] 1028         pula
   879D                    1029 L879D:
   879D 97 7A         [ 3] 1030         staa    DECKLAT
   879F B7 18 06      [ 4] 1031         staa    PIA0PRB 
   87A2 BD 87 75      [ 6] 1032         jsr     L8775           ; AVSEL1 = low
   87A5 96 AC         [ 3] 1033         ldaa    DIAGSEG
   87A7 B7 18 06      [ 4] 1034         staa    PIA0PRB 
   87AA BD 87 3A      [ 6] 1035         jsr     L873A           ; clock diagnostic indicator
   87AD 39            [ 5] 1036         rts
                           1037 
   87AE                    1038 L87AE:
   87AE 96 7A         [ 3] 1039         ldaa    DECKLAT
   87B0 8A 01         [ 2] 1040         oraa    #0x01
   87B2 36            [ 3] 1041         psha
   87B3 96 AC         [ 3] 1042         ldaa    DIAGSEG
   87B5 84 FB         [ 2] 1043         anda    #0xFB
   87B7 97 AC         [ 3] 1044         staa    DIAGSEG
   87B9 32            [ 4] 1045         pula
   87BA 20 E1         [ 3] 1046         bra     L879D
                           1047 
                           1048 ; SCC init, aux serial
   87BC                    1049 L87BC:
   87BC CE 87 D2      [ 3] 1050         ldx     #L87D2
   87BF                    1051 L87BF:
   87BF A6 00         [ 4] 1052         ldaa    0,X
   87C1 81 FF         [ 2] 1053         cmpa    #0xFF
   87C3 27 0C         [ 3] 1054         beq     L87D1
   87C5 08            [ 3] 1055         inx
   87C6 B7 18 0D      [ 4] 1056         staa    SCCCTRLA
   87C9 A6 00         [ 4] 1057         ldaa    0,X
   87CB 08            [ 3] 1058         inx
   87CC B7 18 0D      [ 4] 1059         staa    SCCCTRLA
   87CF 20 EE         [ 3] 1060         bra     L87BF
   87D1                    1061 L87D1:
   87D1 39            [ 5] 1062         rts
                           1063 
                           1064 ; data table for aux serial config
   87D2                    1065 L87D2:
   87D2 09 8A              1066         .byte   0x09,0x8a       ; channel reset B, MIE on, DLC off, no vector
   87D4 01 00              1067         .byte   0x01,0x00       ; irq on special condition only
   87D6 0C 18              1068         .byte   0x0c,0x18       ; Lower byte of time constant
   87D8 0D 00              1069         .byte   0x0d,0x00       ; Upper byte of time constant
   87DA 04 44              1070         .byte   0x04,0x44       ; X16 clock mode, 8-bit sync char, 1 stop bit, no parity
   87DC 0E 63              1071         .byte   0x0e,0x63       ; Disable DPLL, BR enable & source
   87DE 05 68              1072         .byte   0x05,0x68       ; No DTR/RTS, Tx 8 bits/char, Tx enable
   87E0 0B 56              1073         .byte   0x0b,0x56       ; Rx & Tx & TRxC clk from BR gen
   87E2 03 C1              1074         .byte   0x03,0xc1       ; Rx 8 bits/char, Rx Enable
                           1075         ;   tc = 4Mhz / (2 * DesiredRate * BRClockPeriod) - 2
                           1076         ;   DesiredRate=~4800 bps with tc=0x18 and BRClockPeriod=16
   87E4 0F 00              1077         .byte   0x0f,0x00       ; end of table marker
   87E6 FF FF              1078         .byte   0xff,0xff
                           1079 
                           1080 ; SCC init, sync tape data
   87E8                    1081 L87E8:
   87E8 CE F8 57      [ 3] 1082         ldx     #LF857
   87EB                    1083 L87EB:
   87EB A6 00         [ 4] 1084         ldaa    0,X
   87ED 81 FF         [ 2] 1085         cmpa    #0xFF
   87EF 27 0C         [ 3] 1086         beq     L87FD
   87F1 08            [ 3] 1087         inx
   87F2 B7 18 0C      [ 4] 1088         staa    SCCCTRLB
   87F5 A6 00         [ 4] 1089         ldaa    0,X
   87F7 08            [ 3] 1090         inx
   87F8 B7 18 0C      [ 4] 1091         staa    SCCCTRLB
   87FB 20 EE         [ 3] 1092         bra     L87EB
   87FD                    1093 L87FD:
   87FD 20 16         [ 3] 1094         bra     L8815
                           1095 
                           1096 ; data table for sync tape data config
   87FF 09 8A              1097         .byte   0x09,0x8a       ; channel reset B, MIE on, DLC off, no vector
   8801 01 10              1098         .byte   0x01,0x10       ; irq on all character received
   8803 0C 18              1099         .byte   0x0c,0x18       ; Lower byte of time constant
   8805 0D 00              1100         .byte   0x0d,0x00       ; Upper byte of time constant
   8807 04 04              1101         .byte   0x04,0x04       ; X1 clock mode, 8-bit sync char, 1 stop bit, no parity
   8809 0E 63              1102         .byte   0x0e,0x63       ; Disable DPLL, BR enable & source
   880B 05 68              1103         .byte   0x05,0x68       ; No DTR/RTS, Tx 8 bits/char, Tx enable
   880D 0B 01              1104         .byte   0x0b,0x01       ; ~RTxC pin is Recv/Xmit clock, ~TRxC is xmit clk
   880F 03 C1              1105         .byte   0x03,0xc1       ; Rx 8 bits/char, Rx Enable
   8811 0F 00              1106         .byte   0x0f,0x00       ; end of table marker
   8813 FF FF              1107         .byte   0xff,0xff
                           1108 
                           1109 ; Install IRQ and SCI interrupt handlers
   8815                    1110 L8815:
   8815 CE 88 3E      [ 3] 1111         ldx     #L883E          ; Install IRQ interrupt handler
   8818 FF 01 28      [ 5] 1112         stx     (0x0128)
   881B 86 7E         [ 2] 1113         ldaa    #0x7E
   881D B7 01 27      [ 4] 1114         staa    (0x0127)
   8820 CE 88 32      [ 3] 1115         ldx     #L8832          ; Install SCI interrupt handler
   8823 FF 01 01      [ 5] 1116         stx     (0x0101)
   8826 B7 01 00      [ 4] 1117         staa    (0x0100)
   8829 B6 10 2D      [ 4] 1118         ldaa    SCCR2           ; enable SCI receive interrupts
   882C 8A 20         [ 2] 1119         oraa    #0x20
   882E B7 10 2D      [ 4] 1120         staa    SCCR2  
   8831 39            [ 5] 1121         rts
                           1122 
                           1123 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1124 
                           1125 ; SCI Interrupt handler, normal serial
                           1126 
   8832                    1127 L8832:
   8832 B6 10 2E      [ 4] 1128         ldaa    SCSR
   8835 B6 10 2F      [ 4] 1129         ldaa    SCDR
   8838 7C 00 48      [ 6] 1130         inc     SYNCCNT         ; increment bytes received
   883B 7E 88 62      [ 3] 1131         jmp     L8862           ; handle incoming data the same from SCI or SCC
                           1132 
                           1133 ; IRQ Interrupt handler, aux serial
                           1134 
   883E                    1135 L883E:
   883E 86 01         [ 2] 1136         ldaa    #0x01
   8840 B7 18 0C      [ 4] 1137         staa    SCCCTRLB
   8843 B6 18 0C      [ 4] 1138         ldaa    SCCCTRLB        ; read 3 error bits
   8846 84 70         [ 2] 1139         anda    #0x70
   8848 26 1F         [ 3] 1140         bne     L8869           ; if errors, jump ahead
   884A 86 0A         [ 2] 1141         ldaa    #0x0A
   884C B7 18 0C      [ 4] 1142         staa    SCCCTRLB
   884F B6 18 0C      [ 4] 1143         ldaa    SCCCTRLB        ; read clocks missing bits
   8852 84 C0         [ 2] 1144         anda    #0xC0
   8854 26 22         [ 3] 1145         bne     L8878           ; clocks missing, jump ahead
   8856 B6 18 0C      [ 4] 1146         ldaa    SCCCTRLB        ; check character available
   8859 44            [ 2] 1147         lsra
   885A 24 35         [ 3] 1148         bcc     L8891           ; if no char available, clear register and exit
   885C 7C 00 48      [ 6] 1149         inc     SYNCCNT         ; increment bytes received
   885F B6 18 0E      [ 4] 1150         ldaa    SCCDATAB        ; read good data byte
                           1151 
                           1152 ; handle incoming data byte
   8862                    1153 L8862:
   8862 BD F9 6F      [ 6] 1154         jsr     SERIALW         ; echo it to serial
   8865 97 4A         [ 3] 1155         staa    SYNCBYTE        ; store it here
   8867 20 2D         [ 3] 1156         bra     L8896
                           1157 
                           1158 ; errors reading from SCC
   8869                    1159 L8869:
   8869 B6 18 0E      [ 4] 1160         ldaa    SCCDATAB        ; read bad byte
   886C 86 30         [ 2] 1161         ldaa    #0x30
   886E B7 18 0C      [ 4] 1162         staa    SCCCTRLB        ; send error reset (Register 0)
   8871 86 07         [ 2] 1163         ldaa    #0x07
   8873 BD F9 6F      [ 6] 1164         jsr     SERIALW         ; send bell to serial
   8876 0C            [ 2] 1165         clc
   8877 3B            [12] 1166         rti
                           1167 
                           1168 ; clocks missing?
   8878                    1169 L8878:
   8878 86 07         [ 2] 1170         ldaa    #0x07
   887A BD F9 6F      [ 6] 1171         jsr     SERIALW         ; send bell to serial
   887D 86 0E         [ 2] 1172         ldaa    #0x0E
   887F B7 18 0C      [ 4] 1173         staa    SCCCTRLB
   8882 86 43         [ 2] 1174         ldaa    #0x43
   8884 B7 18 0C      [ 4] 1175         staa    SCCCTRLB        ; send reset missing clock
   8887 B6 18 0E      [ 4] 1176         ldaa    SCCDATAB
   888A 86 07         [ 2] 1177         ldaa    #0x07
   888C BD F9 6F      [ 6] 1178         jsr     SERIALW         ; send 2nd bell to serial
   888F 0D            [ 2] 1179         sec
   8890 3B            [12] 1180         rti
                           1181 
                           1182 ; clear receive data reg and return
   8891                    1183 L8891:
   8891 B6 18 0E      [ 4] 1184         ldaa    SCCDATAB
   8894 0C            [ 2] 1185         clc
   8895 3B            [12] 1186         rti
                           1187 
                           1188 ; Parse byte from tape
   8896                    1189 L8896:
   8896 84 7F         [ 2] 1190         anda    #0x7F           ; should all be 7-bits, ignore bit 7
   8898 81 24         [ 2] 1191         cmpa    #0x24           ;'$'
   889A 27 44         [ 3] 1192         beq     L88E0           ; count it and exit
   889C 81 25         [ 2] 1193         cmpa    #0x25           ;'%'
   889E 27 40         [ 3] 1194         beq     L88E0           ; count it and exit
   88A0 81 20         [ 2] 1195         cmpa    #0x20           ;' '
   88A2 27 3A         [ 3] 1196         beq     L88DE           ; just exit
   88A4 81 30         [ 2] 1197         cmpa    #0x30           ;'0'
   88A6 25 35         [ 3] 1198         bcs     L88DD           ; < 0x30, exit
   88A8 97 12         [ 3] 1199         staa    TEMP1           ; store it here
   88AA 96 4D         [ 3] 1200         ldaa    SYNCESC         ; check number of '$' or '%'
   88AC 81 02         [ 2] 1201         cmpa    #0x02
   88AE 25 09         [ 3] 1202         bcs     L88B9           ; < 2, jump ahead
   88B0 7F 00 4D      [ 6] 1203         clr     SYNCESC         ; clear number of '$' or '%'
   88B3 96 12         [ 3] 1204         ldaa    TEMP1
   88B5 97 49         [ 3] 1205         staa    SYNCCMD         ; store the character here - character is 0x30 or higher
   88B7 20 24         [ 3] 1206         bra     L88DD           ; exit
   88B9                    1207 L88B9:
   88B9 7D 00 4E      [ 6] 1208         tst     MOVEENA         ; is 4E 0??? (related to random motions?)
   88BC 27 1F         [ 3] 1209         beq     L88DD           ; if so, exit
   88BE 86 78         [ 2] 1210         ldaa    #0x78           ; 120
   88C0 97 63         [ 3] 1211         staa    (0x0063)        ; start 12 second timer
   88C2 97 64         [ 3] 1212         staa    (0x0064)        ; reset boards before next random motion
   88C4 96 12         [ 3] 1213         ldaa    TEMP1
   88C6 81 40         [ 2] 1214         cmpa    #0x40
   88C8 24 07         [ 3] 1215         bcc     L88D1           ; if char >= 0x40, jump ahead
   88CA 97 4C         [ 3] 1216         staa    SYNCBRD         ; store code from 0x30 to 0x3F here
   88CC 7F 00 4D      [ 6] 1217         clr     SYNCESC         ; more code to process
   88CF 20 0C         [ 3] 1218         bra     L88DD           ; go to rti
   88D1                    1219 L88D1:
   88D1 81 60         [ 2] 1220         cmpa    #0x60       
   88D3 24 08         [ 3] 1221         bcc     L88DD           ; if char >= 0x60, exit
   88D5 97 4B         [ 3] 1222         staa    SYNCCHAN        ; store code from 0x40 to 0x5F here
   88D7 7F 00 4D      [ 6] 1223         clr     SYNCESC         ; more code to process
   88DA BD 88 E5      [ 6] 1224         jsr     L88E5           ; jump ahead
   88DD                    1225 L88DD:
   88DD 3B            [12] 1226         rti
                           1227 
   88DE                    1228 L88DE:
   88DE 20 FD         [ 3] 1229         bra     L88DD           ; go to rti
   88E0                    1230 L88E0:
   88E0 7C 00 4D      [ 6] 1231         inc     SYNCESC         ; count $ or %
   88E3 20 F9         [ 3] 1232         bra     L88DE           ; exit
   88E5                    1233 L88E5:
   88E5 D6 4B         [ 3] 1234         ldab    SYNCCHAN
   88E7 96 4C         [ 3] 1235         ldaa    SYNCBRD
   88E9 7D 04 5C      [ 6] 1236         tst     (0x045C)        ; R12/CNR?
   88EC 27 0D         [ 3] 1237         beq     L88FB           ; if R12, jump ahead
   88EE 81 3C         [ 2] 1238         cmpa    #0x3C
   88F0 25 09         [ 3] 1239         bcs     L88FB           ; if char < 0x3C, jump ahead
   88F2 81 3F         [ 2] 1240         cmpa    #0x3F
   88F4 22 05         [ 3] 1241         bhi     L88FB           ; if char > 0x3F, jump ahead 
   88F6 BD 89 93      [ 6] 1242         jsr     L8993           ; process char (0x3C-0x3F)
   88F9 20 65         [ 3] 1243         bra     L8960           ; rts
   88FB                    1244 L88FB:
   88FB 1A 83 30 48   [ 5] 1245         cpd     #0x3048
   88FF 27 79         [ 3] 1246         beq     L897A           ; turn off 3 bits on boards 1,3,4
   8901 1A 83 31 48   [ 5] 1247         cpd     #0x3148
   8905 27 5A         [ 3] 1248         beq     L8961           ; turn on 3 bits on boards 1,3,4
   8907 1A 83 34 4D   [ 5] 1249         cpd     #0x344D
   890B 27 6D         [ 3] 1250         beq     L897A           ; turn off 3 bits on boards 1,3,4
   890D 1A 83 35 4D   [ 5] 1251         cpd     #0x354D
   8911 27 4E         [ 3] 1252         beq     L8961           ; turn on 3 bits on boards 1,3,4
   8913 1A 83 36 4D   [ 5] 1253         cpd     #0x364D
   8917 27 61         [ 3] 1254         beq     L897A           ; turn off 3 bits on boards 1,3,4
   8919 1A 83 37 4D   [ 5] 1255         cpd     #0x374D
   891D 27 42         [ 3] 1256         beq     L8961           ; turn on 3 bits on boards 1,3,4
   891F CE 10 80      [ 3] 1257         ldx     #0x1080
   8922 D6 4C         [ 3] 1258         ldab    SYNCBRD
   8924 C0 30         [ 2] 1259         subb    #0x30
   8926 54            [ 2] 1260         lsrb
   8927 58            [ 2] 1261         aslb
   8928 58            [ 2] 1262         aslb
   8929 3A            [ 3] 1263         abx
   892A D6 4B         [ 3] 1264         ldab    SYNCCHAN
   892C C1 50         [ 2] 1265         cmpb    #0x50
   892E 24 30         [ 3] 1266         bcc     L8960           ; if char >= 0x50, return
   8930 C1 47         [ 2] 1267         cmpb    #0x47           
   8932 23 02         [ 3] 1268         bls     L8936           ; if char <= 0x47, skip increments
   8934 08            [ 3] 1269         inx                     ; skip to port B of this PIA
   8935 08            [ 3] 1270         inx
   8936                    1271 L8936:
   8936 C0 40         [ 2] 1272         subb    #0x40           ; 
   8938 C4 07         [ 2] 1273         andb    #0x07
   893A 4F            [ 2] 1274         clra
   893B 0D            [ 2] 1275         sec
   893C 49            [ 2] 1276         rola
   893D 5D            [ 2] 1277         tstb
   893E 27 04         [ 3] 1278         beq     L8944  
   8940                    1279 L8940:
   8940 49            [ 2] 1280         rola
   8941 5A            [ 2] 1281         decb
   8942 26 FC         [ 3] 1282         bne     L8940  
   8944                    1283 L8944:
   8944 97 50         [ 3] 1284         staa    BITMASK
   8946 96 4C         [ 3] 1285         ldaa    SYNCBRD
   8948 84 01         [ 2] 1286         anda    #0x01
   894A 27 08         [ 3] 1287         beq     L8954
                           1288 ; set bit to a 1 using the mask
   894C A6 00         [ 4] 1289         ldaa    0,X
   894E 9A 50         [ 3] 1290         oraa    BITMASK
   8950 A7 00         [ 4] 1291         staa    0,X
   8952 20 0C         [ 3] 1292         bra     L8960
                           1293 ; set bit to 0 using the mask
   8954                    1294 L8954:
   8954 96 50         [ 3] 1295         ldaa    BITMASK
   8956 88 FF         [ 2] 1296         eora    #0xFF
   8958 97 50         [ 3] 1297         staa    BITMASK
   895A A6 00         [ 4] 1298         ldaa    0,X
   895C 94 50         [ 3] 1299         anda    BITMASK
   895E A7 00         [ 4] 1300         staa    0,X
   8960                    1301 L8960:
   8960 39            [ 5] 1302         rts
                           1303 
                           1304 ; turn on 3 bits on boards 1,3,4
   8961                    1305 L8961:
   8961 B6 10 82      [ 4] 1306         ldaa    (0x1082)
   8964 8A 01         [ 2] 1307         oraa    #0x01           ; board 1, PIA A, bit 0
   8966 B7 10 82      [ 4] 1308         staa    (0x1082)
   8969 B6 10 8A      [ 4] 1309         ldaa    (0x108A)
   896C 8A 20         [ 2] 1310         oraa    #0x20           ; board 3, PIA B, bit 5
   896E B7 10 8A      [ 4] 1311         staa    (0x108A)
   8971 B6 10 8E      [ 4] 1312         ldaa    (0x108E)        ; board 4, PIA B, bit 5
   8974 8A 20         [ 2] 1313         oraa    #0x20
   8976 B7 10 8E      [ 4] 1314         staa    (0x108E)
   8979 39            [ 5] 1315         rts
                           1316 
                           1317 ; turn off 3 bits on boards 1,3,4
   897A                    1318 L897A:
   897A B6 10 82      [ 4] 1319         ldaa    (0x1082)
   897D 84 FE         [ 2] 1320         anda    #0xFE
   897F B7 10 82      [ 4] 1321         staa    (0x1082)
   8982 B6 10 8A      [ 4] 1322         ldaa    (0x108A)
   8985 84 DF         [ 2] 1323         anda    #0xDF
   8987 B7 10 8A      [ 4] 1324         staa    (0x108A)
   898A B6 10 8E      [ 4] 1325         ldaa    (0x108E)
   898D 84 DF         [ 2] 1326         anda    #0xDF
   898F B7 10 8E      [ 4] 1327         staa    (0x108E)
   8992 39            [ 5] 1328         rts
                           1329 
                           1330 ; process 0x3C-0x3F in CNR mode
   8993                    1331 L8993:
   8993 3C            [ 4] 1332         pshx
   8994 81 3D         [ 2] 1333         cmpa    #0x3D
   8996 22 05         [ 3] 1334         bhi     L899D           ; if char > 0x3D use second table
   8998 CE F7 80      [ 3] 1335         ldx     #LF780          ; table at the end
   899B 20 03         [ 3] 1336         bra     L89A0           ; else use first table
   899D                    1337 L899D:
   899D CE F7 A0      [ 3] 1338         ldx     #LF7A0          ; table at the end
   89A0                    1339 L89A0:
   89A0 C0 40         [ 2] 1340         subb    #0x40           
   89A2 58            [ 2] 1341         aslb
   89A3 3A            [ 3] 1342         abx
   89A4 81 3C         [ 2] 1343         cmpa    #0x3C
   89A6 27 34         [ 3] 1344         beq     L89DC           ; board 7 - turn off A & B with table value mask 
   89A8 81 3D         [ 2] 1345         cmpa    #0x3D
   89AA 27 0A         [ 3] 1346         beq     L89B6           ; board 7 - turn on A & B with table value mask
   89AC 81 3E         [ 2] 1347         cmpa    #0x3E
   89AE 27 4B         [ 3] 1348         beq     L89FB           ; board 8 - turn off A & B with table value mask 
   89B0 81 3F         [ 2] 1349         cmpa    #0x3F
   89B2 27 15         [ 3] 1350         beq     L89C9           ; board 8 - turn on A & B with table value mask
   89B4 38            [ 5] 1351         pulx
   89B5 39            [ 5] 1352         rts
                           1353 
                           1354 ; board 7 - turn on A & B with table value mask
   89B6                    1355 L89B6:
   89B6 B6 10 98      [ 4] 1356         ldaa    (0x1098)
   89B9 AA 00         [ 4] 1357         oraa    0,X
   89BB B7 10 98      [ 4] 1358         staa    (0x1098)
   89BE 08            [ 3] 1359         inx
   89BF B6 10 9A      [ 4] 1360         ldaa    (0x109A)
   89C2 AA 00         [ 4] 1361         oraa    0,X
   89C4 B7 10 9A      [ 4] 1362         staa    (0x109A)
   89C7 38            [ 5] 1363         pulx
   89C8 39            [ 5] 1364         rts
                           1365 
                           1366 ; board 8 - turn on A & B with table value mask
   89C9                    1367 L89C9:
   89C9 B6 10 9C      [ 4] 1368         ldaa    (0x109C)
   89CC AA 00         [ 4] 1369         oraa    0,X
   89CE B7 10 9C      [ 4] 1370         staa    (0x109C)
   89D1 08            [ 3] 1371         inx
   89D2 B6 10 9E      [ 4] 1372         ldaa    (0x109E)
   89D5 AA 00         [ 4] 1373         oraa    0,X
   89D7 B7 10 9E      [ 4] 1374         staa    (0x109E)
   89DA 38            [ 5] 1375         pulx
   89DB 39            [ 5] 1376         rts
                           1377 
                           1378 ; board 7 - turn off A & B with table value mask
   89DC                    1379 L89DC:
   89DC E6 00         [ 4] 1380         ldab    0,X
   89DE C8 FF         [ 2] 1381         eorb    #0xFF
   89E0 D7 12         [ 3] 1382         stab    TEMP1
   89E2 B6 10 98      [ 4] 1383         ldaa    (0x1098)
   89E5 94 12         [ 3] 1384         anda    TEMP1
   89E7 B7 10 98      [ 4] 1385         staa    (0x1098)
   89EA 08            [ 3] 1386         inx
   89EB E6 00         [ 4] 1387         ldab    0,X
   89ED C8 FF         [ 2] 1388         eorb    #0xFF
   89EF D7 12         [ 3] 1389         stab    TEMP1
   89F1 B6 10 9A      [ 4] 1390         ldaa    (0x109A)
   89F4 94 12         [ 3] 1391         anda    TEMP1
   89F6 B7 10 9A      [ 4] 1392         staa    (0x109A)
   89F9 38            [ 5] 1393         pulx
   89FA 39            [ 5] 1394         rts
                           1395 
                           1396 ; board 8 - turn off A & B with table value mask
   89FB                    1397 L89FB:
   89FB E6 00         [ 4] 1398         ldab    0,X
   89FD C8 FF         [ 2] 1399         eorb    #0xFF
   89FF D7 12         [ 3] 1400         stab    TEMP1
   8A01 B6 10 9C      [ 4] 1401         ldaa    (0x109C)
   8A04 94 12         [ 3] 1402         anda    TEMP1
   8A06 B7 10 9C      [ 4] 1403         staa    (0x109C)
   8A09 08            [ 3] 1404         inx
   8A0A E6 00         [ 4] 1405         ldab    0,X
   8A0C C8 FF         [ 2] 1406         eorb    #0xFF
   8A0E D7 12         [ 3] 1407         stab    TEMP1
   8A10 B6 10 9E      [ 4] 1408         ldaa    (0x109E)
   8A13 94 12         [ 3] 1409         anda    TEMP1
   8A15 B7 10 9E      [ 4] 1410         staa    (0x109E)
   8A18 38            [ 5] 1411         pulx
   8A19 39            [ 5] 1412         rts
                           1413 
                           1414 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1415 
   8A1A                    1416 L8A1A:
                           1417 ; Parse text with compressed ANSI stuff from table location in X
   8A1A 3C            [ 4] 1418         pshx
   8A1B                    1419 L8A1B:
   8A1B 86 04         [ 2] 1420         ldaa    #0x04
   8A1D B5 18 0D      [ 4] 1421         bita    SCCCTRLA
   8A20 27 F9         [ 3] 1422         beq     L8A1B  
   8A22 A6 00         [ 4] 1423         ldaa    0,X     
   8A24 26 03         [ 3] 1424         bne     L8A29           ; if not nul, continue
   8A26 7E 8B 21      [ 3] 1425         jmp     L8B21           ; else jump to exit
                           1426 ; process ^0123 into ESC[01;23H - ANSI Cursor positioning - (1 based)
   8A29                    1427 L8A29:
   8A29 08            [ 3] 1428         inx
   8A2A 81 5E         [ 2] 1429         cmpa    #0x5E           ; is it a '^' ?
   8A2C 26 1D         [ 3] 1430         bne     L8A4B           ; no, jump ahead
   8A2E A6 00         [ 4] 1431         ldaa    0,X             ; yes, get the next char
   8A30 08            [ 3] 1432         inx
   8A31 B7 05 92      [ 4] 1433         staa    (0x0592)    
   8A34 A6 00         [ 4] 1434         ldaa    0,X     
   8A36 08            [ 3] 1435         inx
   8A37 B7 05 93      [ 4] 1436         staa    (0x0593)
   8A3A A6 00         [ 4] 1437         ldaa    0,X     
   8A3C 08            [ 3] 1438         inx
   8A3D B7 05 95      [ 4] 1439         staa    (0x0595)
   8A40 A6 00         [ 4] 1440         ldaa    0,X     
   8A42 08            [ 3] 1441         inx
   8A43 B7 05 96      [ 4] 1442         staa    (0x0596)
   8A46 BD 8B 23      [ 6] 1443         jsr     L8B23
   8A49 20 D0         [ 3] 1444         bra     L8A1B  
                           1445 ; process @...
   8A4B                    1446 L8A4B:
   8A4B 81 40         [ 2] 1447         cmpa    #0x40           ; is it a '@' ?
   8A4D 26 3B         [ 3] 1448         bne     L8A8A  
   8A4F 1A EE 00      [ 6] 1449         ldy     0,X
   8A52 08            [ 3] 1450         inx
   8A53 08            [ 3] 1451         inx
   8A54 86 30         [ 2] 1452         ldaa    #0x30
   8A56 97 B1         [ 3] 1453         staa    CVTDIGIT
   8A58 18 A6 00      [ 5] 1454         ldaa    0,Y
   8A5B                    1455 L8A5B:
   8A5B 81 64         [ 2] 1456         cmpa    #0x64
   8A5D 25 07         [ 3] 1457         bcs     L8A66  
   8A5F 7C 00 B1      [ 6] 1458         inc     CVTDIGIT
   8A62 80 64         [ 2] 1459         suba    #0x64
   8A64 20 F5         [ 3] 1460         bra     L8A5B  
   8A66                    1461 L8A66:
   8A66 36            [ 3] 1462         psha
   8A67 96 B1         [ 3] 1463         ldaa    CVTDIGIT
   8A69 BD 8B 3B      [ 6] 1464         jsr     L8B3B
   8A6C 86 30         [ 2] 1465         ldaa    #0x30
   8A6E 97 B1         [ 3] 1466         staa    CVTDIGIT
   8A70 32            [ 4] 1467         pula
   8A71                    1468 L8A71:
   8A71 81 0A         [ 2] 1469         cmpa    #0x0A
   8A73 25 07         [ 3] 1470         bcs     L8A7C  
   8A75 7C 00 B1      [ 6] 1471         inc     CVTDIGIT
   8A78 80 0A         [ 2] 1472         suba    #0x0A
   8A7A 20 F5         [ 3] 1473         bra     L8A71  
   8A7C                    1474 L8A7C:
   8A7C 36            [ 3] 1475         psha
   8A7D 96 B1         [ 3] 1476         ldaa    CVTDIGIT
   8A7F BD 8B 3B      [ 6] 1477         jsr     L8B3B
   8A82 32            [ 4] 1478         pula
   8A83 8B 30         [ 2] 1479         adda    #0x30
   8A85 BD 8B 3B      [ 6] 1480         jsr     L8B3B
   8A88 20 91         [ 3] 1481         bra     L8A1B
                           1482 ; process |...
   8A8A                    1483 L8A8A:
   8A8A 81 7C         [ 2] 1484         cmpa    #0x7C           ; is it a '|' ?
   8A8C 26 59         [ 3] 1485         bne     L8AE7  
   8A8E 1A EE 00      [ 6] 1486         ldy     0,X     
   8A91 08            [ 3] 1487         inx
   8A92 08            [ 3] 1488         inx
   8A93 86 30         [ 2] 1489         ldaa    #0x30
   8A95 97 B1         [ 3] 1490         staa    CVTDIGIT
   8A97 18 EC 00      [ 6] 1491         ldd     0,Y     
   8A9A                    1492 L8A9A:
   8A9A 1A 83 27 10   [ 5] 1493         cpd     #0x2710
   8A9E 25 08         [ 3] 1494         bcs     L8AA8  
   8AA0 7C 00 B1      [ 6] 1495         inc     CVTDIGIT
   8AA3 83 27 10      [ 4] 1496         subd    #0x2710
   8AA6 20 F2         [ 3] 1497         bra     L8A9A  
   8AA8                    1498 L8AA8:
   8AA8 36            [ 3] 1499         psha
   8AA9 96 B1         [ 3] 1500         ldaa    CVTDIGIT
   8AAB BD 8B 3B      [ 6] 1501         jsr     L8B3B
   8AAE 86 30         [ 2] 1502         ldaa    #0x30
   8AB0 97 B1         [ 3] 1503         staa    CVTDIGIT
   8AB2 32            [ 4] 1504         pula
   8AB3                    1505 L8AB3:
   8AB3 1A 83 03 E8   [ 5] 1506         cpd     #0x03E8
   8AB7 25 08         [ 3] 1507         bcs     L8AC1  
   8AB9 7C 00 B1      [ 6] 1508         inc     CVTDIGIT
   8ABC 83 03 E8      [ 4] 1509         subd    #0x03E8
   8ABF 20 F2         [ 3] 1510         bra     L8AB3  
   8AC1                    1511 L8AC1:
   8AC1 36            [ 3] 1512         psha
   8AC2 96 B1         [ 3] 1513         ldaa    CVTDIGIT
   8AC4 BD 8B 3B      [ 6] 1514         jsr     L8B3B
   8AC7 86 30         [ 2] 1515         ldaa    #0x30
   8AC9 97 B1         [ 3] 1516         staa    CVTDIGIT
   8ACB 32            [ 4] 1517         pula
   8ACC                    1518 L8ACC:
   8ACC 1A 83 00 64   [ 5] 1519         cpd     #0x0064
   8AD0 25 08         [ 3] 1520         bcs     L8ADA  
   8AD2 7C 00 B1      [ 6] 1521         inc     CVTDIGIT
   8AD5 83 00 64      [ 4] 1522         subd    #0x0064
   8AD8 20 F2         [ 3] 1523         bra     L8ACC  
   8ADA                    1524 L8ADA:
   8ADA 96 B1         [ 3] 1525         ldaa    CVTDIGIT
   8ADC BD 8B 3B      [ 6] 1526         jsr     L8B3B
   8ADF 86 30         [ 2] 1527         ldaa    #0x30
   8AE1 97 B1         [ 3] 1528         staa    CVTDIGIT
   8AE3 17            [ 2] 1529         tba
   8AE4 7E 8A 71      [ 3] 1530         jmp     L8A71
                           1531 ; process ~...
   8AE7                    1532 L8AE7:
   8AE7 81 7E         [ 2] 1533         cmpa    #0x7E           ; is it a '~' ?
   8AE9 26 18         [ 3] 1534         bne     L8B03  
   8AEB E6 00         [ 4] 1535         ldab    0,X     
   8AED C0 30         [ 2] 1536         subb    #0x30
   8AEF 08            [ 3] 1537         inx
   8AF0 1A EE 00      [ 6] 1538         ldy     0,X     
   8AF3 08            [ 3] 1539         inx
   8AF4 08            [ 3] 1540         inx
   8AF5                    1541 L8AF5:
   8AF5 18 A6 00      [ 5] 1542         ldaa    0,Y     
   8AF8 18 08         [ 4] 1543         iny
   8AFA BD 8B 3B      [ 6] 1544         jsr     L8B3B
   8AFD 5A            [ 2] 1545         decb
   8AFE 26 F5         [ 3] 1546         bne     L8AF5  
   8B00 7E 8A 1B      [ 3] 1547         jmp     L8A1B
                           1548 ; process %...
   8B03                    1549 L8B03:
   8B03 81 25         [ 2] 1550         cmpa    #0x25           ; is it a '%' ?
   8B05 26 14         [ 3] 1551         bne     L8B1B  
   8B07 CE 05 90      [ 3] 1552         ldx     #0x0590
   8B0A CC 1B 5B      [ 3] 1553         ldd     #0x1B5B
   8B0D ED 00         [ 5] 1554         std     0,X     
   8B0F 86 4B         [ 2] 1555         ldaa    #0x4B
   8B11 A7 02         [ 4] 1556         staa    2,X
   8B13 6F 03         [ 6] 1557         clr     3,X
   8B15 BD 8A 1A      [ 6] 1558         jsr     L8A1A  
   8B18 7E 8A 1B      [ 3] 1559         jmp     L8A1B
   8B1B                    1560 L8B1B:
   8B1B B7 18 0F      [ 4] 1561         staa    SCCDATAA
   8B1E 7E 8A 1B      [ 3] 1562         jmp     L8A1B
   8B21                    1563 L8B21:
   8B21 38            [ 5] 1564         pulx
   8B22 39            [ 5] 1565         rts
                           1566 
                           1567 ; generate cursor positioning code
   8B23                    1568 L8B23:
   8B23 3C            [ 4] 1569         pshx
   8B24 CE 05 90      [ 3] 1570         ldx     #0x0590
   8B27 CC 1B 5B      [ 3] 1571         ldd     #0x1B5B
   8B2A ED 00         [ 5] 1572         std     0,X     
   8B2C 86 48         [ 2] 1573         ldaa    #0x48           ;'H'
   8B2E A7 07         [ 4] 1574         staa    7,X
   8B30 86 3B         [ 2] 1575         ldaa    #0x3B           ;';'
   8B32 A7 04         [ 4] 1576         staa    4,X
   8B34 6F 08         [ 6] 1577         clr     8,X
   8B36 BD 8A 1A      [ 6] 1578         jsr     L8A1A           ;012345678 - esc[01;23H;
   8B39 38            [ 5] 1579         pulx
   8B3A 39            [ 5] 1580         rts
                           1581 
                           1582 ;
   8B3B                    1583 L8B3B:
   8B3B 36            [ 3] 1584         psha
   8B3C                    1585 L8B3C:
   8B3C 86 04         [ 2] 1586         ldaa    #0x04
   8B3E B5 18 0D      [ 4] 1587         bita    SCCCTRLA
   8B41 27 F9         [ 3] 1588         beq     L8B3C
   8B43 32            [ 4] 1589         pula
   8B44 B7 18 0F      [ 4] 1590         staa    SCCDATAA
   8B47 39            [ 5] 1591         rts
                           1592 
   8B48                    1593 L8B48:
   8B48 BD A3 2E      [ 6] 1594         jsr     LA32E           ; open curtains
                           1595 
   8B4B BD 8D E4      [ 6] 1596         jsr     LCDMSG1 
   8B4E 4C 69 67 68 74 20  1597         .ascis  'Light Diagnostic'
        44 69 61 67 6E 6F
        73 74 69 E3
                           1598 
   8B5E BD 8D DD      [ 6] 1599         jsr     LCDMSG2 
   8B61 43 75 72 74 61 69  1600         .ascis  'Curtains opening'
        6E 73 20 6F 70 65
        6E 69 6E E7
                           1601 
   8B71 C6 14         [ 2] 1602         ldab    #0x14
   8B73 BD 8C 30      [ 6] 1603         jsr     DLYSECSBY2      ; delay 10 sec
   8B76 C6 FF         [ 2] 1604         ldab    #0xFF
   8B78 F7 10 98      [ 4] 1605         stab    (0x1098)
   8B7B F7 10 9A      [ 4] 1606         stab    (0x109A)
   8B7E F7 10 9C      [ 4] 1607         stab    (0x109C)
   8B81 F7 10 9E      [ 4] 1608         stab    (0x109E)
   8B84 BD F9 C5      [ 6] 1609         jsr     BUTNLIT 
   8B87 B6 18 04      [ 4] 1610         ldaa    PIA0PRA 
   8B8A 8A 40         [ 2] 1611         oraa    #0x40
   8B8C B7 18 04      [ 4] 1612         staa    PIA0PRA 
                           1613 
   8B8F BD 8D E4      [ 6] 1614         jsr     LCDMSG1 
   8B92 20 50 72 65 73 73  1615         .ascis  ' Press ENTER to '
        20 45 4E 54 45 52
        20 74 6F A0
                           1616 
   8BA2 BD 8D DD      [ 6] 1617         jsr     LCDMSG2 
   8BA5 74 75 72 6E 20 6C  1618         .ascis  'turn lights  off'
        69 67 68 74 73 20
        20 6F 66 E6
                           1619 
   8BB5                    1620 L8BB5:
   8BB5 BD 8E 95      [ 6] 1621         jsr     L8E95
   8BB8 81 0D         [ 2] 1622         cmpa    #0x0D
   8BBA 26 F9         [ 3] 1623         bne     L8BB5  
   8BBC BD A3 41      [ 6] 1624         jsr     LA341           ; close curtains
   8BBF 39            [ 5] 1625         rts
                           1626 
                           1627 ; setup IRQ handlers!
   8BC0                    1628 L8BC0:
   8BC0 86 80         [ 2] 1629         ldaa    #0x80
   8BC2 B7 10 22      [ 4] 1630         staa    TMSK1
   8BC5 CE AB CC      [ 3] 1631         ldx     #LABCC
   8BC8 FF 01 19      [ 5] 1632         stx     (0x0119)        ; setup T1OC handler
   8BCB CE AD 0C      [ 3] 1633         ldx     #LAD0C
                           1634 
   8BCE FF 01 16      [ 5] 1635         stx     (0x0116)        ; setup T2OC handler
   8BD1 CE AD 0C      [ 3] 1636         ldx     #LAD0C
   8BD4 FF 01 2E      [ 5] 1637         stx     (0x012E)        ; doubles as SWI handler
   8BD7 86 7E         [ 2] 1638         ldaa    #0x7E
   8BD9 B7 01 18      [ 4] 1639         staa    (0x0118)
   8BDC B7 01 15      [ 4] 1640         staa    (0x0115)
   8BDF B7 01 2D      [ 4] 1641         staa    (0x012D)
   8BE2 4F            [ 2] 1642         clra
   8BE3 5F            [ 2] 1643         clrb
   8BE4 DD 1B         [ 4] 1644         std     CDTIMR1         ; Reset all the countdown timers
   8BE6 DD 1D         [ 4] 1645         std     CDTIMR2
   8BE8 DD 1F         [ 4] 1646         std     CDTIMR3
   8BEA DD 21         [ 4] 1647         std     CDTIMR4
   8BEC DD 23         [ 4] 1648         std     CDTIMR5
                           1649 
   8BEE                    1650 L8BEE:
   8BEE 86 C0         [ 2] 1651         ldaa    #0xC0
   8BF0 B7 10 23      [ 4] 1652         staa    TFLG1
   8BF3 39            [ 5] 1653         rts
                           1654 
   8BF4                    1655 L8BF4:
   8BF4 B6 10 0A      [ 4] 1656         ldaa    PORTE
   8BF7 88 FF         [ 2] 1657         eora    #0xFF
   8BF9 16            [ 2] 1658         tab
   8BFA D7 62         [ 3] 1659         stab    BTNLITES
   8BFC BD F9 C5      [ 6] 1660         jsr     BUTNLIT 
   8BFF 20 F3         [ 3] 1661         bra     L8BF4  
   8C01 39            [ 5] 1662         rts
                           1663 
                           1664 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1665 
                           1666 ; Delay B seconds, with random motions if enabled
   8C02                    1667 DLYSECS:
   8C02 36            [ 3] 1668         psha
   8C03 86 64         [ 2] 1669         ldaa    #0x64
   8C05 3D            [10] 1670         mul
   8C06 DD 23         [ 4] 1671         std     CDTIMR5         ; store B*100 here
   8C08                    1672 L8C08:
   8C08 BD 9B 19      [ 6] 1673         jsr     L9B19           ; do the random motions if enabled
   8C0B DC 23         [ 4] 1674         ldd     CDTIMR5
   8C0D 26 F9         [ 3] 1675         bne     L8C08  
   8C0F 32            [ 4] 1676         pula
   8C10 39            [ 5] 1677         rts
                           1678 
                           1679 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1680 
                           1681 ; Delay 1 minute, with random motions if enabled - unused?
   8C11                    1682 DLY1MIN:
   8C11 36            [ 3] 1683         psha
   8C12 86 3C         [ 2] 1684         ldaa    #0x3C
   8C14                    1685 L8C14:
   8C14 97 28         [ 3] 1686         staa    (0x0028)
   8C16 C6 01         [ 2] 1687         ldab    #0x01           ; delay 1 sec
   8C18 BD 8C 02      [ 6] 1688         jsr     DLYSECS         ;
   8C1B 96 28         [ 3] 1689         ldaa    (0x0028)
   8C1D 4A            [ 2] 1690         deca
   8C1E 26 F4         [ 3] 1691         bne     L8C14  
   8C20 32            [ 4] 1692         pula
   8C21 39            [ 5] 1693         rts
                           1694 
                           1695 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1696 
                           1697 ; Delay by B hundreths of a second, with random motions if enabled
   8C22                    1698 DLYSECSBY100:
   8C22 36            [ 3] 1699         psha
   8C23 4F            [ 2] 1700         clra
   8C24 DD 23         [ 4] 1701         std     CDTIMR5
   8C26                    1702 L8C26:
   8C26 BD 9B 19      [ 6] 1703         jsr     L9B19           ; do the random motions if enabled
   8C29 7D 00 24      [ 6] 1704         tst     CDTIMR5+1
   8C2C 26 F8         [ 3] 1705         bne     L8C26
   8C2E 32            [ 4] 1706         pula
   8C2F 39            [ 5] 1707         rts
                           1708 
                           1709 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1710 
                           1711 ; Delay by B half-seconds
   8C30                    1712 DLYSECSBY2:
   8C30 36            [ 3] 1713         psha
   8C31 86 32         [ 2] 1714         ldaa    #0x32           ; 50
   8C33 3D            [10] 1715         mul
   8C34 DD 23         [ 4] 1716         std     CDTIMR5
   8C36                    1717 L8C36:
   8C36 DC 23         [ 4] 1718         ldd     CDTIMR5
   8C38 26 FC         [ 3] 1719         bne     L8C36
   8C3A 32            [ 4] 1720         pula
   8C3B 39            [ 5] 1721         rts
                           1722 
                           1723 ;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1724 ; LCD routines
                           1725 ;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1726 
   8C3C                    1727 L8C3C:
   8C3C 86 FF         [ 2] 1728         ldaa    #0xFF
   8C3E B7 10 01      [ 4] 1729         staa    DDRA  
   8C41 86 FF         [ 2] 1730         ldaa    #0xFF
   8C43 B7 10 03      [ 4] 1731         staa    DDRG 
   8C46 B6 10 02      [ 4] 1732         ldaa    PORTG  
   8C49 8A 02         [ 2] 1733         oraa    #0x02
   8C4B B7 10 02      [ 4] 1734         staa    PORTG  
   8C4E 86 38         [ 2] 1735         ldaa    #0x38
   8C50 BD 8C 86      [ 6] 1736         jsr     L8C86           ; write byte to LCD
   8C53 86 38         [ 2] 1737         ldaa    #0x38
   8C55 BD 8C 86      [ 6] 1738         jsr     L8C86           ; write byte to LCD
   8C58 86 06         [ 2] 1739         ldaa    #0x06
   8C5A BD 8C 86      [ 6] 1740         jsr     L8C86           ; write byte to LCD
   8C5D 86 0E         [ 2] 1741         ldaa    #0x0E
   8C5F BD 8C 86      [ 6] 1742         jsr     L8C86           ; write byte to LCD
   8C62 86 01         [ 2] 1743         ldaa    #0x01
   8C64 BD 8C 86      [ 6] 1744         jsr     L8C86           ; write byte to LCD
   8C67 CE 00 FF      [ 3] 1745         ldx     #0x00FF
   8C6A                    1746 L8C6A:
   8C6A 01            [ 2] 1747         nop
   8C6B 01            [ 2] 1748         nop
   8C6C 09            [ 3] 1749         dex
   8C6D 26 FB         [ 3] 1750         bne     L8C6A  
   8C6F 39            [ 5] 1751         rts
                           1752 
                           1753 ; toggle LCD ENABLE
   8C70                    1754 L8C70:
   8C70 B6 10 02      [ 4] 1755         ldaa    PORTG  
   8C73 84 FD         [ 2] 1756         anda    #0xFD           ; clear LCD ENABLE
   8C75 B7 10 02      [ 4] 1757         staa    PORTG  
   8C78 8A 02         [ 2] 1758         oraa    #0x02           ; set LCD ENABLE
   8C7A B7 10 02      [ 4] 1759         staa    PORTG  
   8C7D 39            [ 5] 1760         rts
                           1761 
                           1762 ; Reset LCD buffer?
   8C7E                    1763 L8C7E:
   8C7E CC 05 00      [ 3] 1764         ldd     #0x0500         ; Reset LCD queue?
   8C81 DD 46         [ 4] 1765         std     LCDWPTR         ; write pointer
   8C83 DD 44         [ 4] 1766         std     LCDRPTR         ; read pointer?
   8C85 39            [ 5] 1767         rts
                           1768 
                           1769 ; write byte to LCD
   8C86                    1770 L8C86:
   8C86 BD 8C BD      [ 6] 1771         jsr     L8CBD           ; wait for LCD not busy
   8C89 B7 10 00      [ 4] 1772         staa    PORTA  
   8C8C B6 10 02      [ 4] 1773         ldaa    PORTG       
   8C8F 84 F3         [ 2] 1774         anda    #0xF3           ; LCD RS and LCD RW low
   8C91                    1775 L8C91:
   8C91 B7 10 02      [ 4] 1776         staa    PORTG  
   8C94 BD 8C 70      [ 6] 1777         jsr     L8C70           ; toggle LCD ENABLE
   8C97 39            [ 5] 1778         rts
                           1779 
                           1780 ; ???
   8C98                    1781 L8C98:
   8C98 BD 8C BD      [ 6] 1782         jsr     L8CBD           ; wait for LCD not busy
   8C9B B7 10 00      [ 4] 1783         staa    PORTA  
   8C9E B6 10 02      [ 4] 1784         ldaa    PORTG  
   8CA1 84 FB         [ 2] 1785         anda    #0xFB
   8CA3 8A 08         [ 2] 1786         oraa    #0x08
   8CA5 20 EA         [ 3] 1787         bra     L8C91  
   8CA7 BD 8C BD      [ 6] 1788         jsr     L8CBD           ; wait for LCD not busy
   8CAA B6 10 02      [ 4] 1789         ldaa    PORTG  
   8CAD 84 F7         [ 2] 1790         anda    #0xF7
   8CAF 8A 08         [ 2] 1791         oraa    #0x08
   8CB1 20 DE         [ 3] 1792         bra     L8C91  
   8CB3 BD 8C BD      [ 6] 1793         jsr     L8CBD           ; wait for LCD not busy
   8CB6 B6 10 02      [ 4] 1794         ldaa    PORTG  
   8CB9 8A 0C         [ 2] 1795         oraa    #0x0C
   8CBB 20 D4         [ 3] 1796         bra     L8C91  
                           1797 
                           1798 ; wait for LCD not busy (or timeout)
   8CBD                    1799 L8CBD:
   8CBD 36            [ 3] 1800         psha
   8CBE 37            [ 3] 1801         pshb
   8CBF C6 FF         [ 2] 1802         ldab    #0xFF           ; init timeout counter
   8CC1                    1803 L8CC1:
   8CC1 5D            [ 2] 1804         tstb
   8CC2 27 1A         [ 3] 1805         beq     L8CDE           ; times up, exit
   8CC4 B6 10 02      [ 4] 1806         ldaa    PORTG  
   8CC7 84 F7         [ 2] 1807         anda    #0xF7           ; bit 3 low
   8CC9 8A 04         [ 2] 1808         oraa    #0x04           ; bit 3 high
   8CCB B7 10 02      [ 4] 1809         staa    PORTG           ; LCD RS high
   8CCE BD 8C 70      [ 6] 1810         jsr     L8C70           ; toggle LCD ENABLE
   8CD1 7F 10 01      [ 6] 1811         clr     DDRA  
   8CD4 B6 10 00      [ 4] 1812         ldaa    PORTA           ; read busy flag from LCD
   8CD7 2B 08         [ 3] 1813         bmi     L8CE1           ; if busy, keep looping
   8CD9 86 FF         [ 2] 1814         ldaa    #0xFF
   8CDB B7 10 01      [ 4] 1815         staa    DDRA            ; port A back to outputs
   8CDE                    1816 L8CDE:
   8CDE 33            [ 4] 1817         pulb                    ; and exit
   8CDF 32            [ 4] 1818         pula
   8CE0 39            [ 5] 1819         rts
                           1820 
   8CE1                    1821 L8CE1:
   8CE1 5A            [ 2] 1822         decb                    ; decrement timer
   8CE2 86 FF         [ 2] 1823         ldaa    #0xFF
   8CE4 B7 10 01      [ 4] 1824         staa    DDRA            ; port A back to outputs
   8CE7 20 D8         [ 3] 1825         bra     L8CC1           ; loop
                           1826 
   8CE9                    1827 L8CE9:
   8CE9 BD 8C BD      [ 6] 1828         jsr     L8CBD           ; wait for LCD not busy
   8CEC 86 01         [ 2] 1829         ldaa    #0x01
   8CEE BD 8C 86      [ 6] 1830         jsr     L8C86           ; write byte to LCD
   8CF1 39            [ 5] 1831         rts
                           1832 
   8CF2                    1833 L8CF2:
   8CF2 BD 8C BD      [ 6] 1834         jsr     L8CBD           ; wait for LCD not busy
   8CF5 86 80         [ 2] 1835         ldaa    #0x80
   8CF7 BD 8D 14      [ 6] 1836         jsr     L8D14
   8CFA BD 8C BD      [ 6] 1837         jsr     L8CBD           ; wait for LCD not busy
   8CFD 86 80         [ 2] 1838         ldaa    #0x80
   8CFF BD 8C 86      [ 6] 1839         jsr     L8C86           ; write byte to LCD
   8D02 39            [ 5] 1840         rts
                           1841 
   8D03                    1842 L8D03:
   8D03 BD 8C BD      [ 6] 1843         jsr     L8CBD           ; wait for LCD not busy
   8D06 86 C0         [ 2] 1844         ldaa    #0xC0
   8D08 BD 8D 14      [ 6] 1845         jsr     L8D14
   8D0B BD 8C BD      [ 6] 1846         jsr     L8CBD           ; wait for LCD not busy
   8D0E 86 C0         [ 2] 1847         ldaa    #0xC0
   8D10 BD 8C 86      [ 6] 1848         jsr     L8C86           ; write byte to LCD
   8D13 39            [ 5] 1849         rts
                           1850 
   8D14                    1851 L8D14:
   8D14 BD 8C 86      [ 6] 1852         jsr     L8C86           ; write byte to LCD
   8D17 86 10         [ 2] 1853         ldaa    #0x10
   8D19 97 14         [ 3] 1854         staa    (0x0014)
   8D1B                    1855 L8D1B:
   8D1B BD 8C BD      [ 6] 1856         jsr     L8CBD           ; wait for LCD not busy
   8D1E 86 20         [ 2] 1857         ldaa    #0x20
   8D20 BD 8C 98      [ 6] 1858         jsr     L8C98
   8D23 7A 00 14      [ 6] 1859         dec     (0x0014)
   8D26 26 F3         [ 3] 1860         bne     L8D1B  
   8D28 39            [ 5] 1861         rts
                           1862 
   8D29                    1863 L8D29:
   8D29 86 0C         [ 2] 1864         ldaa    #0x0C
   8D2B BD 8E 4B      [ 6] 1865         jsr     L8E4B
   8D2E 39            [ 5] 1866         rts
                           1867 
                           1868 ; Unused?
   8D2F                    1869 L8D2F:
   8D2F 86 0E         [ 2] 1870         ldaa    #0x0E
   8D31 BD 8E 4B      [ 6] 1871         jsr     L8E4B
   8D34 39            [ 5] 1872         rts
                           1873 
   8D35                    1874 L8D35:
   8D35 7F 00 4A      [ 6] 1875         clr     SYNCBYTE
   8D38 7F 00 43      [ 6] 1876         clr     LCDPEND
   8D3B 18 DE 46      [ 5] 1877         ldy     LCDWPTR
   8D3E 86 C0         [ 2] 1878         ldaa    #0xC0
   8D40 20 0B         [ 3] 1879         bra     L8D4D
                           1880 
   8D42                    1881 L8D42:
   8D42 7F 00 4A      [ 6] 1882         clr     SYNCBYTE
   8D45 7F 00 43      [ 6] 1883         clr     LCDPEND
   8D48 18 DE 46      [ 5] 1884         ldy     LCDWPTR
   8D4B 86 80         [ 2] 1885         ldaa    #0x80
   8D4D                    1886 L8D4D:
   8D4D 18 A7 00      [ 5] 1887         staa    0,Y     
   8D50 18 6F 01      [ 7] 1888         clr     1,Y     
   8D53 18 08         [ 4] 1889         iny
   8D55 18 08         [ 4] 1890         iny
   8D57 18 8C 05 80   [ 5] 1891         cpy     #0x0580
   8D5B 25 04         [ 3] 1892         bcs     L8D61  
   8D5D 18 CE 05 00   [ 4] 1893         ldy     #0x0500
   8D61                    1894 L8D61:
   8D61 C6 0F         [ 2] 1895         ldab    #0x0F
   8D63                    1896 L8D63:
   8D63 96 4A         [ 3] 1897         ldaa    SYNCBYTE
   8D65 27 FC         [ 3] 1898         beq     L8D63  
   8D67 7F 00 4A      [ 6] 1899         clr     SYNCBYTE
   8D6A 5A            [ 2] 1900         decb
   8D6B 27 1A         [ 3] 1901         beq     L8D87  
   8D6D 81 24         [ 2] 1902         cmpa    #0x24
   8D6F 27 16         [ 3] 1903         beq     L8D87  
   8D71 18 6F 00      [ 7] 1904         clr     0,Y     
   8D74 18 A7 01      [ 5] 1905         staa    1,Y     
   8D77 18 08         [ 4] 1906         iny
   8D79 18 08         [ 4] 1907         iny
   8D7B 18 8C 05 80   [ 5] 1908         cpy     #0x0580
   8D7F 25 04         [ 3] 1909         bcs     L8D85  
   8D81 18 CE 05 00   [ 4] 1910         ldy     #0x0500
   8D85                    1911 L8D85:
   8D85 20 DC         [ 3] 1912         bra     L8D63  
   8D87                    1913 L8D87:
   8D87 5D            [ 2] 1914         tstb
   8D88 27 19         [ 3] 1915         beq     L8DA3  
   8D8A 86 20         [ 2] 1916         ldaa    #0x20
   8D8C                    1917 L8D8C:
   8D8C 18 6F 00      [ 7] 1918         clr     0,Y     
   8D8F 18 A7 01      [ 5] 1919         staa    1,Y     
   8D92 18 08         [ 4] 1920         iny
   8D94 18 08         [ 4] 1921         iny
   8D96 18 8C 05 80   [ 5] 1922         cpy     #0x0580
   8D9A 25 04         [ 3] 1923         bcs     L8DA0  
   8D9C 18 CE 05 00   [ 4] 1924         ldy     #0x0500
   8DA0                    1925 L8DA0:
   8DA0 5A            [ 2] 1926         decb
   8DA1 26 E9         [ 3] 1927         bne     L8D8C  
   8DA3                    1928 L8DA3:
   8DA3 18 6F 00      [ 7] 1929         clr     0,Y     
   8DA6 18 6F 01      [ 7] 1930         clr     1,Y     
   8DA9 18 DF 46      [ 5] 1931         sty     LCDWPTR
   8DAC 96 19         [ 3] 1932         ldaa    (0x0019)
   8DAE 97 4E         [ 3] 1933         staa    MOVEENA
   8DB0 86 01         [ 2] 1934         ldaa    #0x01
   8DB2 97 43         [ 3] 1935         staa    LCDPEND
   8DB4 39            [ 5] 1936         rts
                           1937 
                           1938 ; display ASCII in B at location
   8DB5                    1939 L8DB5:
   8DB5 36            [ 3] 1940         psha
   8DB6 37            [ 3] 1941         pshb
   8DB7 C1 4F         [ 2] 1942         cmpb    #0x4F
   8DB9 22 13         [ 3] 1943         bhi     L8DCE  
   8DBB C1 28         [ 2] 1944         cmpb    #0x28
   8DBD 25 03         [ 3] 1945         bcs     L8DC2  
   8DBF 0C            [ 2] 1946         clc
   8DC0 C9 18         [ 2] 1947         adcb    #0x18
   8DC2                    1948 L8DC2:
   8DC2 0C            [ 2] 1949         clc
   8DC3 C9 80         [ 2] 1950         adcb    #0x80
   8DC5 17            [ 2] 1951         tba
   8DC6 BD 8E 4B      [ 6] 1952         jsr     L8E4B           ; send lcd command
   8DC9 33            [ 4] 1953         pulb
   8DCA 32            [ 4] 1954         pula
   8DCB BD 8E 70      [ 6] 1955         jsr     L8E70           ; send lcd char
   8DCE                    1956 L8DCE:
   8DCE 39            [ 5] 1957         rts
                           1958 
                           1959 ; 4 routines to write to the LCD display
                           1960 
                           1961 ; Write to the LCD 1st line - extend past the end of a normal display
   8DCF                    1962 LCDMSG1A:
   8DCF 18 DE 46      [ 5] 1963         ldy     LCDWPTR         ; get buffer pointer
   8DD2 86 90         [ 2] 1964         ldaa    #0x90           ; command to set LCD RAM ptr to chr 0x10
   8DD4 20 13         [ 3] 1965         bra     L8DE9  
                           1966 
                           1967 ; Write to the LCD 2st line - extend past the end of a normal display
   8DD6                    1968 LCDMSG2A:
   8DD6 18 DE 46      [ 5] 1969         ldy     LCDWPTR         ; get buffer pointer
   8DD9 86 D0         [ 2] 1970         ldaa    #0xD0           ; command to set LCD RAM ptr to chr 0x50
   8DDB 20 0C         [ 3] 1971         bra     L8DE9  
                           1972 
                           1973 ; Write to the LCD 2nd line
   8DDD                    1974 LCDMSG2:
   8DDD 18 DE 46      [ 5] 1975         ldy     LCDWPTR         ; get buffer pointer
   8DE0 86 C0         [ 2] 1976         ldaa    #0xC0           ; command to set LCD RAM ptr to chr 0x40
   8DE2 20 05         [ 3] 1977         bra     L8DE9  
                           1978 
                           1979 ; Write to the LCD 1st line
   8DE4                    1980 LCDMSG1:
   8DE4 18 DE 46      [ 5] 1981         ldy     LCDWPTR         ; get buffer pointer
   8DE7 86 80         [ 2] 1982         ldaa    #0x80           ; command to load LCD RAM ptr to chr 0x00
                           1983 
                           1984 ; Put LCD command into a buffer, 4 bytes for each entry?
   8DE9                    1985 L8DE9:
   8DE9 18 A7 00      [ 5] 1986         staa    0,Y             ; store command here
   8DEC 18 6F 01      [ 7] 1987         clr     1,Y             ; clear next byte
   8DEF 18 08         [ 4] 1988         iny
   8DF1 18 08         [ 4] 1989         iny
                           1990 
                           1991 ; Add characters at return address to LCD buffer
   8DF3 18 8C 05 80   [ 5] 1992         cpy     #0x0580         ; check for buffer overflow
   8DF7 25 04         [ 3] 1993         bcs     L8DFD           
   8DF9 18 CE 05 00   [ 4] 1994         ldy     #0x0500
   8DFD                    1995 L8DFD:                          ; direct entry: Y = LCD buffer ptr, string follows the jsr
   8DFD 38            [ 5] 1996         pulx                    ; get start of data
   8DFE DF 17         [ 4] 1997         stx     TEMP5           ; save this here
   8E00                    1998 L8E00:
   8E00 A6 00         [ 4] 1999         ldaa    0,X             ; get character
   8E02 27 36         [ 3] 2000         beq     L8E3A           ; is it 00, if so jump ahead
   8E04 2B 17         [ 3] 2001         bmi     L8E1D           ; high bit set, if so jump ahead
   8E06 18 6F 00      [ 7] 2002         clr     0,Y             ; add character
   8E09 18 A7 01      [ 5] 2003         staa    1,Y     
   8E0C 08            [ 3] 2004         inx
   8E0D 18 08         [ 4] 2005         iny
   8E0F 18 08         [ 4] 2006         iny
   8E11 18 8C 05 80   [ 5] 2007         cpy     #0x0580         ; check for buffer overflow
   8E15 25 E9         [ 3] 2008         bcs     L8E00  
   8E17 18 CE 05 00   [ 4] 2009         ldy     #0x0500
   8E1B 20 E3         [ 3] 2010         bra     L8E00  
                           2011 
   8E1D                    2012 L8E1D:
   8E1D 84 7F         [ 2] 2013         anda    #0x7F
   8E1F 18 6F 00      [ 7] 2014         clr     0,Y             ; add character
   8E22 18 A7 01      [ 5] 2015         staa    1,Y     
   8E25 18 6F 02      [ 7] 2016         clr     2,Y     
   8E28 18 6F 03      [ 7] 2017         clr     3,Y     
   8E2B 08            [ 3] 2018         inx
   8E2C 18 08         [ 4] 2019         iny
   8E2E 18 08         [ 4] 2020         iny
   8E30 18 8C 05 80   [ 5] 2021         cpy     #0x0580         ; check for overflow
   8E34 25 04         [ 3] 2022         bcs     L8E3A  
   8E36 18 CE 05 00   [ 4] 2023         ldy     #0x0500
                           2024 
   8E3A                    2025 L8E3A:
   8E3A 3C            [ 4] 2026         pshx                    ; put SP back
   8E3B 86 01         [ 2] 2027         ldaa    #0x01
   8E3D 97 43         [ 3] 2028         staa    LCDPEND         ; semaphore?
   8E3F DC 46         [ 4] 2029         ldd     LCDWPTR
   8E41 18 6F 00      [ 7] 2030         clr     0,Y     
   8E44 18 6F 01      [ 7] 2031         clr     1,Y     
   8E47 18 DF 46      [ 5] 2032         sty     LCDWPTR         ; save buffer pointer
   8E4A 39            [ 5] 2033         rts
                           2034 
                           2035 ; buffer LCD command?
   8E4B                    2036 L8E4B:
   8E4B 18 DE 46      [ 5] 2037         ldy     LCDWPTR
   8E4E 18 A7 00      [ 5] 2038         staa    0,Y     
   8E51 18 6F 01      [ 7] 2039         clr     1,Y     
   8E54 18 08         [ 4] 2040         iny
   8E56 18 08         [ 4] 2041         iny
   8E58 18 8C 05 80   [ 5] 2042         cpy     #0x0580
   8E5C 25 04         [ 3] 2043         bcs     L8E62  
   8E5E 18 CE 05 00   [ 4] 2044         ldy     #0x0500
   8E62                    2045 L8E62:
   8E62 18 6F 00      [ 7] 2046         clr     0,Y     
   8E65 18 6F 01      [ 7] 2047         clr     1,Y     
   8E68 86 01         [ 2] 2048         ldaa    #0x01
   8E6A 97 43         [ 3] 2049         staa    LCDPEND
   8E6C 18 DF 46      [ 5] 2050         sty     LCDWPTR
   8E6F 39            [ 5] 2051         rts
                           2052 
   8E70                    2053 L8E70:
   8E70 18 DE 46      [ 5] 2054         ldy     LCDWPTR
   8E73 18 6F 00      [ 7] 2055         clr     0,Y     
   8E76 18 A7 01      [ 5] 2056         staa    1,Y     
   8E79 18 08         [ 4] 2057         iny
   8E7B 18 08         [ 4] 2058         iny
   8E7D 18 8C 05 80   [ 5] 2059         cpy     #0x0580
   8E81 25 04         [ 3] 2060         bcs     L8E87  
   8E83 18 CE 05 00   [ 4] 2061         ldy     #0x0500
   8E87                    2062 L8E87:
   8E87 18 6F 00      [ 7] 2063         clr     0,Y     
   8E8A 18 6F 01      [ 7] 2064         clr     1,Y     
   8E8D 86 01         [ 2] 2065         ldaa    #0x01
   8E8F 97 43         [ 3] 2066         staa    LCDPEND
   8E91 18 DF 46      [ 5] 2067         sty     LCDWPTR
   8E94 39            [ 5] 2068         rts
                           2069 
                           2070 ;;;;;;;;;;;;;;;;;;;;;;;;;;
                           2071 
                           2072 ; Read SCD switches
   8E95                    2073 L8E95:
   8E95 96 30         [ 3] 2074         ldaa    KEYUP
   8E97 26 09         [ 3] 2075         bne     L8EA2       ; UP - return A=0x01
   8E99 96 31         [ 3] 2076         ldaa    KEYDOWN
   8E9B 26 11         [ 3] 2077         bne     L8EAE       ; DOWN - return A=0x02
   8E9D 96 32         [ 3] 2078         ldaa    KEYENTER
   8E9F 26 19         [ 3] 2079         bne     L8EBA       ; ENTER - return A=0x0D
   8EA1 39            [ 5] 2080         rts                 ; return A=0x00
                           2081 
   8EA2                    2082 L8EA2:
   8EA2 7F 00 30      [ 6] 2083         clr     KEYUP
   8EA5 7F 00 32      [ 6] 2084         clr     KEYENTER
   8EA8 7F 00 31      [ 6] 2085         clr     KEYDOWN
   8EAB 86 01         [ 2] 2086         ldaa    #0x01
   8EAD 39            [ 5] 2087         rts
                           2088 
   8EAE                    2089 L8EAE:
   8EAE 7F 00 31      [ 6] 2090         clr     KEYDOWN
   8EB1 7F 00 30      [ 6] 2091         clr     KEYUP
   8EB4 7F 00 32      [ 6] 2092         clr     KEYENTER
   8EB7 86 02         [ 2] 2093         ldaa    #0x02
   8EB9 39            [ 5] 2094         rts
                           2095 
   8EBA                    2096 L8EBA:
   8EBA 7F 00 32      [ 6] 2097         clr     KEYENTER
   8EBD 7F 00 30      [ 6] 2098         clr     KEYUP
   8EC0 7F 00 31      [ 6] 2099         clr     KEYDOWN
   8EC3 86 0D         [ 2] 2100         ldaa    #0x0D
   8EC5 39            [ 5] 2101         rts
                           2102 
                           2103 ;;;;;;;;;;;;;;;;;;;;;;;;;;
                           2104 
                           2105 ; Scan SCD keys into up=0x30,down=0x31,enter=0x32
   8EC6                    2106 L8EC6:
   8EC6 B6 18 04      [ 4] 2107         ldaa    PIA0PRA 
   8EC9 84 07         [ 2] 2108         anda    #0x07       ; get button state
   8ECB 97 2C         [ 3] 2109         staa    KEYSCAN
   8ECD 78 00 2C      [ 6] 2110         asl     KEYSCAN
   8ED0 78 00 2C      [ 6] 2111         asl     KEYSCAN
   8ED3 78 00 2C      [ 6] 2112         asl     KEYSCAN
   8ED6 78 00 2C      [ 6] 2113         asl     KEYSCAN
   8ED9 78 00 2C      [ 6] 2114         asl     KEYSCAN     ; put in upper 3 bits of KEYSCAN
   8EDC CE 00 00      [ 3] 2115         ldx     #0x0000
   8EDF                    2116 L8EDF:
   8EDF 8C 00 03      [ 4] 2117         cpx     #0x0003
   8EE2 27 24         [ 3] 2118         beq     L8F08
   8EE4 78 00 2C      [ 6] 2119         asl     KEYSCAN
   8EE7 25 12         [ 3] 2120         bcs     L8EFB       ; if button not pressed, jump
   8EE9 A6 2D         [ 4] 2121         ldaa    0x2D,X
   8EEB 81 0F         [ 2] 2122         cmpa    #0x0F       ; has it been pressed for 15
   8EED 24 1A         [ 3] 2123         bcc     L8F09       ; do key repeat, if not enter
   8EEF 6C 2D         [ 6] 2124         inc     0x2D,X      ; nope, inc it
   8EF1 A6 2D         [ 4] 2125         ldaa    0x2D,X
   8EF3 81 02         [ 2] 2126         cmpa    #0x02       ; has it been pressed for 2?
   8EF5 26 02         [ 3] 2127         bne     L8EF9       ; nope
   8EF7 A7 30         [ 4] 2128         staa    0x30,X      ; short press - store count (2) in 0x30/0x31/0x32
   8EF9                    2129 L8EF9:
   8EF9 20 0A         [ 3] 2130         bra     L8F05  
   8EFB                    2131 L8EFB:                      ; 
   8EFB 6F 2D         [ 6] 2132         clr     0x2D,X      ; clear 2D/2E/2F if not pressed
   8EFD 20 06         [ 3] 2133         bra     L8F05  
   8EFF A6 2D         [ 4] 2134         ldaa    0x2D,X
   8F01 27 02         [ 3] 2135         beq     L8F05  
   8F03 6A 2D         [ 6] 2136         dec     0x2D,X
   8F05                    2137 L8F05:
   8F05 08            [ 3] 2138         inx
   8F06 20 D7         [ 3] 2139         bra     L8EDF  
   8F08                    2140 L8F08:
   8F08 39            [ 5] 2141         rts
                           2142 
   8F09                    2143 L8F09:
   8F09 8C 00 02      [ 4] 2144         cpx     #0x0002
   8F0C 27 02         [ 3] 2145         beq     L8F10  
   8F0E 6F 2D         [ 6] 2146         clr     0x2D,X      ; do kbd repeat for up and down
   8F10                    2147 L8F10:
   8F10 20 F3         [ 3] 2148         bra     L8F05
                           2149 
                           2150 ;;;;;;;;;;;;;;;;;;;;;;;;;;
                           2151 
                           2152 ; Read Front Panel Switches
   8F12                    2153 L8F12:
   8F12 B6 10 0A      [ 4] 2154         ldaa    PORTE
   8F15 97 51         [ 3] 2155         staa    (0x0051)
   8F17 CE 00 00      [ 3] 2156         ldx     #0x0000
   8F1A                    2157 L8F1A:
   8F1A 8C 00 08      [ 4] 2158         cpx     #0x0008
   8F1D 27 22         [ 3] 2159         beq     L8F41  
   8F1F 77 00 51      [ 6] 2160         asr     (0x0051)
   8F22 25 10         [ 3] 2161         bcs     L8F34  
   8F24 A6 52         [ 4] 2162         ldaa    0x52,X
   8F26 81 0F         [ 2] 2163         cmpa    #0x0F
   8F28 6C 52         [ 6] 2164         inc     0x52,X
   8F2A A6 52         [ 4] 2165         ldaa    0x52,X
   8F2C 81 04         [ 2] 2166         cmpa    #0x04
   8F2E 26 02         [ 3] 2167         bne     L8F32  
   8F30 A7 5A         [ 4] 2168         staa    0x5A,X
   8F32                    2169 L8F32:
   8F32 20 0A         [ 3] 2170         bra     L8F3E  
   8F34                    2171 L8F34:
   8F34 6F 52         [ 6] 2172         clr     0x52,X
   8F36 20 06         [ 3] 2173         bra     L8F3E  
   8F38 A6 52         [ 4] 2174         ldaa    0x52,X
   8F3A 27 02         [ 3] 2175         beq     L8F3E  
   8F3C 6A 52         [ 6] 2176         dec     0x52,X
   8F3E                    2177 L8F3E:
   8F3E 08            [ 3] 2178         inx
   8F3F 20 D9         [ 3] 2179         bra     L8F1A  
   8F41                    2180 L8F41:
   8F41 39            [ 5] 2181         rts
                           2182 
   8F42 6F 52         [ 6] 2183         clr     0x52,X
   8F44 20 F8         [ 3] 2184         bra     L8F3E  
                           2185 
                           2186 ;;;;;;;;;;;;;;;;;;;;;;;;;;
                           2187 
   8F46                    2188 L8F46:
   8F46 30 2E 35           2189         .ascii      '0.5'
   8F49 31 2E 30           2190         .ascii      '1.0'
   8F4C 31 2E 35           2191         .ascii      '1.5'
   8F4F 32 2E 30           2192         .ascii      '2.0'
   8F52 32 2E 35           2193         .ascii      '2.5'
   8F55 33 2E 30           2194         .ascii      '3.0'
                           2195 
   8F58                    2196 L8F58:
   8F58 3C            [ 4] 2197         pshx
   8F59 96 12         [ 3] 2198         ldaa    TEMP1
   8F5B 80 01         [ 2] 2199         suba    #0x01
   8F5D C6 03         [ 2] 2200         ldab    #0x03
   8F5F 3D            [10] 2201         mul
   8F60 CE 8F 46      [ 3] 2202         ldx     #L8F46
   8F63 3A            [ 3] 2203         abx
   8F64 C6 2C         [ 2] 2204         ldab    #0x2C
   8F66                    2205 L8F66:
   8F66 A6 00         [ 4] 2206         ldaa    0,X     
   8F68 08            [ 3] 2207         inx
   8F69 BD 8D B5      [ 6] 2208         jsr     L8DB5           ; display char here on LCD display
   8F6C 5C            [ 2] 2209         incb
   8F6D C1 2F         [ 2] 2210         cmpb    #0x2F
   8F6F 26 F5         [ 3] 2211         bne     L8F66  
   8F71 38            [ 5] 2212         pulx
   8F72 39            [ 5] 2213         rts
                           2214 
   8F73                    2215 L8F73:
   8F73 36            [ 3] 2216         psha
   8F74 BD 8C F2      [ 6] 2217         jsr     L8CF2
   8F77 C6 02         [ 2] 2218         ldab    #0x02
   8F79 BD 8C 30      [ 6] 2219         jsr     DLYSECSBY2   
   8F7C 32            [ 4] 2220         pula
   8F7D 97 B4         [ 3] 2221         staa    (0x00B4)
   8F7F 81 03         [ 2] 2222         cmpa    #0x03
   8F81 26 11         [ 3] 2223         bne     L8F94  
                           2224 
   8F83 BD 8D E4      [ 6] 2225         jsr     LCDMSG1 
   8F86 43 68 75 63 6B 20  2226         .ascis  'Chuck    '
        20 20 A0
                           2227 
   8F8F CE 90 72      [ 3] 2228         ldx     #L9072
   8F92 20 4D         [ 3] 2229         bra     L8FE1  
   8F94                    2230 L8F94:
   8F94 81 04         [ 2] 2231         cmpa    #0x04
   8F96 26 11         [ 3] 2232         bne     L8FA9  
                           2233 
   8F98 BD 8D E4      [ 6] 2234         jsr     LCDMSG1 
   8F9B 4A 61 73 70 65 72  2235         .ascis  'Jasper   '
        20 20 A0
                           2236 
   8FA4 CE 90 DE      [ 3] 2237         ldx     #L90DE
   8FA7 20 38         [ 3] 2238         bra     L8FE1  
   8FA9                    2239 L8FA9:
   8FA9 81 05         [ 2] 2240         cmpa    #0x05
   8FAB 26 11         [ 3] 2241         bne     L8FBE  
                           2242 
   8FAD BD 8D E4      [ 6] 2243         jsr     LCDMSG1 
   8FB0 50 61 73 71 75 61  2244         .ascis  'Pasqually'
        6C 6C F9
                           2245 
   8FB9 CE 91 45      [ 3] 2246         ldx     #L9145
   8FBC 20 23         [ 3] 2247         bra     L8FE1  
   8FBE                    2248 L8FBE:
   8FBE 81 06         [ 2] 2249         cmpa    #0x06
   8FC0 26 11         [ 3] 2250         bne     L8FD3  
                           2251 
   8FC2 BD 8D E4      [ 6] 2252         jsr     LCDMSG1 
   8FC5 4D 75 6E 63 68 20  2253         .ascis  'Munch    '
        20 20 A0
                           2254 
   8FCE CE 91 BA      [ 3] 2255         ldx     #L91BA
   8FD1 20 0E         [ 3] 2256         bra     L8FE1  
   8FD3                    2257 L8FD3:
   8FD3 BD 8D E4      [ 6] 2258         jsr     LCDMSG1 
   8FD6 48 65 6C 65 6E 20  2259         .ascis  'Helen   '
        20 A0
                           2260 
   8FDE CE 92 26      [ 3] 2261         ldx     #L9226
   8FE1                    2262 L8FE1:
   8FE1 96 B4         [ 3] 2263         ldaa    (0x00B4)
   8FE3 80 03         [ 2] 2264         suba    #0x03
   8FE5 48            [ 2] 2265         asla
   8FE6 48            [ 2] 2266         asla
   8FE7 97 4B         [ 3] 2267         staa    SYNCCHAN
   8FE9 BD 95 04      [ 6] 2268         jsr     L9504
   8FEC 97 4C         [ 3] 2269         staa    SYNCBRD
   8FEE 81 0F         [ 2] 2270         cmpa    #0x0F
   8FF0 26 01         [ 3] 2271         bne     L8FF3  
   8FF2 39            [ 5] 2272         rts
                           2273 
   8FF3                    2274 L8FF3:
   8FF3 81 08         [ 2] 2275         cmpa    #0x08
   8FF5 23 08         [ 3] 2276         bls     L8FFF  
   8FF7 80 08         [ 2] 2277         suba    #0x08
   8FF9 D6 4B         [ 3] 2278         ldab    SYNCCHAN
   8FFB CB 02         [ 2] 2279         addb    #0x02
   8FFD D7 4B         [ 3] 2280         stab    SYNCCHAN
   8FFF                    2281 L8FFF:
   8FFF 36            [ 3] 2282         psha
   9000 18 DE 46      [ 5] 2283         ldy     LCDWPTR
   9003 32            [ 4] 2284         pula
   9004 5F            [ 2] 2285         clrb
   9005 0D            [ 2] 2286         sec
   9006                    2287 L9006:
   9006 59            [ 2] 2288         rolb
   9007 4A            [ 2] 2289         deca
   9008 26 FC         [ 3] 2290         bne     L9006  
   900A D7 50         [ 3] 2291         stab    BITMASK
   900C D6 4B         [ 3] 2292         ldab    SYNCCHAN
   900E CE 10 80      [ 3] 2293         ldx     #0x1080
   9011 3A            [ 3] 2294         abx
   9012 86 02         [ 2] 2295         ldaa    #0x02
   9014 97 12         [ 3] 2296         staa    TEMP1
   9016                    2297 L9016:
   9016 A6 00         [ 4] 2298         ldaa    0,X     
   9018 98 50         [ 3] 2299         eora    BITMASK
   901A A7 00         [ 4] 2300         staa    0,X     
   901C 6D 00         [ 6] 2301         tst     0,X     
   901E 27 16         [ 3] 2302         beq     L9036  
   9020 86 4F         [ 2] 2303         ldaa    #0x4F           ;'O'
   9022 C6 0C         [ 2] 2304         ldab    #0x0C        
   9024 BD 8D B5      [ 6] 2305         jsr     L8DB5           ; display char here on LCD display
   9027 86 6E         [ 2] 2306         ldaa    #0x6E           ;'n'
   9029 C6 0D         [ 2] 2307         ldab    #0x0D
   902B BD 8D B5      [ 6] 2308         jsr     L8DB5           ; display char here on LCD display
   902E CC 20 0E      [ 3] 2309         ldd     #0x200E         ;' '
   9031 BD 8D B5      [ 6] 2310         jsr     L8DB5           ; display char here on LCD display
   9034 20 0E         [ 3] 2311         bra     L9044  
   9036                    2312 L9036:
   9036 86 66         [ 2] 2313         ldaa    #0x66           ;'f'
   9038 C6 0D         [ 2] 2314         ldab    #0x0D
   903A BD 8D B5      [ 6] 2315         jsr     L8DB5           ; display char here on LCD display
   903D 86 66         [ 2] 2316         ldaa    #0x66           ;'f'
   903F C6 0E         [ 2] 2317         ldab    #0x0E
   9041 BD 8D B5      [ 6] 2318         jsr     L8DB5           ; display char here on LCD display
   9044                    2319 L9044:
   9044 D6 12         [ 3] 2320         ldab    TEMP1
   9046 BD 8C 30      [ 6] 2321         jsr     DLYSECSBY2      ; delay in half-seconds
   9049 BD 8E 95      [ 6] 2322         jsr     L8E95
   904C 81 0D         [ 2] 2323         cmpa    #0x0D
   904E 27 14         [ 3] 2324         beq     L9064  
   9050 20 C4         [ 3] 2325         bra     L9016  
   9052 81 02         [ 2] 2326         cmpa    #0x02
   9054 26 C0         [ 3] 2327         bne     L9016  
   9056 96 12         [ 3] 2328         ldaa    TEMP1
   9058 81 06         [ 2] 2329         cmpa    #0x06
   905A 27 BA         [ 3] 2330         beq     L9016  
   905C 4C            [ 2] 2331         inca
   905D 97 12         [ 3] 2332         staa    TEMP1
   905F BD 8F 58      [ 6] 2333         jsr     L8F58
   9062 20 B2         [ 3] 2334         bra     L9016  
   9064                    2335 L9064:
   9064 A6 00         [ 4] 2336         ldaa    0,X     
   9066 9A 50         [ 3] 2337         oraa    BITMASK
   9068 98 50         [ 3] 2338         eora    BITMASK
   906A A7 00         [ 4] 2339         staa    0,X     
   906C 96 B4         [ 3] 2340         ldaa    (0x00B4)
   906E 7E 8F 73      [ 3] 2341         jmp     L8F73
   9071 39            [ 5] 2342         rts
                           2343 
   9072                    2344 L9072:
   9072 4D 6F 75 74 68 2C  2345         .ascis  'Mouth,Head left,Head right,Head up,Eyes right,Eyelids,Right hand,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
        48 65 61 64 20 6C
        65 66 74 2C 48 65
        61 64 20 72 69 67
        68 74 2C 48 65 61
        64 20 75 70 2C 45
        79 65 73 20 72 69
        67 68 74 2C 45 79
        65 6C 69 64 73 2C
        52 69 67 68 74 20
        68 61 6E 64 2C 45
        79 65 73 20 6C 65
        66 74 2C 44 53 39
        2C 44 53 31 30 2C
        44 53 31 31 2C 44
        53 31 32 2C 44 53
        31 33 2C 44 53 31
        34 2C 45 78 69 F4
   90DE                    2346 L90DE:
   90DE 4D 6F 75 74 68 2C  2347         .ascis  'Mouth,Head left,Head right,Head up,Eyes right,Eyelids,Hands,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
        48 65 61 64 20 6C
        65 66 74 2C 48 65
        61 64 20 72 69 67
        68 74 2C 48 65 61
        64 20 75 70 2C 45
        79 65 73 20 72 69
        67 68 74 2C 45 79
        65 6C 69 64 73 2C
        48 61 6E 64 73 2C
        45 79 65 73 20 6C
        65 66 74 2C 44 53
        39 2C 44 53 31 30
        2C 44 53 31 31 2C
        44 53 31 32 2C 44
        53 31 33 2C 44 53
        31 34 2C 45 78 69
        F4
   9145                    2348 L9145:
   9145 4D 6F 75 74 68 2D  2349         .ascis  'Mouth-Mustache,Head left,Head right,Left arm,Eyes right,Eyelids,Right arm,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
        4D 75 73 74 61 63
        68 65 2C 48 65 61
        64 20 6C 65 66 74
        2C 48 65 61 64 20
        72 69 67 68 74 2C
        4C 65 66 74 20 61
        72 6D 2C 45 79 65
        73 20 72 69 67 68
        74 2C 45 79 65 6C
        69 64 73 2C 52 69
        67 68 74 20 61 72
        6D 2C 45 79 65 73
        20 6C 65 66 74 2C
        44 53 39 2C 44 53
        31 30 2C 44 53 31
        31 2C 44 53 31 32
        2C 44 53 31 33 2C
        44 53 31 34 2C 45
        78 69 F4
   91BA                    2350 L91BA:
   91BA 4D 6F 75 74 68 2C  2351         .ascis  'Mouth,Head left,Head right,Left arm,Eyes right,Eyelids,Right arm,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
        48 65 61 64 20 6C
        65 66 74 2C 48 65
        61 64 20 72 69 67
        68 74 2C 4C 65 66
        74 20 61 72 6D 2C
        45 79 65 73 20 72
        69 67 68 74 2C 45
        79 65 6C 69 64 73
        2C 52 69 67 68 74
        20 61 72 6D 2C 45
        79 65 73 20 6C 65
        66 74 2C 44 53 39
        2C 44 53 31 30 2C
        44 53 31 31 2C 44
        53 31 32 2C 44 53
        31 33 2C 44 53 31
        34 2C 45 78 69 F4
   9226                    2352 L9226:
   9226 4D 6F 75 74 68 2C  2353         .ascis  'Mouth,Head left,Head right,Head up,Eyes right,Eyelids,Right hand,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
        48 65 61 64 20 6C
        65 66 74 2C 48 65
        61 64 20 72 69 67
        68 74 2C 48 65 61
        64 20 75 70 2C 45
        79 65 73 20 72 69
        67 68 74 2C 45 79
        65 6C 69 64 73 2C
        52 69 67 68 74 20
        68 61 6E 64 2C 45
        79 65 73 20 6C 65
        66 74 2C 44 53 39
        2C 44 53 31 30 2C
        44 53 31 31 2C 44
        53 31 32 2C 44 53
        31 33 2C 44 53 31
        34 2C 45 78 69 F4
                           2354         
                           2355 ; code again
   9292                    2356 L9292:
   9292 BD 86 C4      [ 6] 2357         jsr     L86C4           ; Reset boards 1-10
   9295                    2358 L9295:
   9295 C6 01         [ 2] 2359         ldab    #0x01
   9297 BD 8C 30      [ 6] 2360         jsr     DLYSECSBY2      ; delay 0.5 sec
                           2361 
   929A BD 8D E4      [ 6] 2362         jsr     LCDMSG1 
   929D 20 20 44 69 61 67  2363         .ascis  '  Diagnostics   '
        6E 6F 73 74 69 63
        73 20 20 A0
                           2364 
   92AD BD 8D DD      [ 6] 2365         jsr     LCDMSG2 
   92B0 20 20 20 20 20 20  2366         .ascis  '                '
        20 20 20 20 20 20
        20 20 20 A0
                           2367 
   92C0 C6 01         [ 2] 2368         ldab    #0x01
   92C2 BD 8C 30      [ 6] 2369         jsr     DLYSECSBY2      ; delay 0.5 sec
   92C5 BD 8D 03      [ 6] 2370         jsr     L8D03
   92C8 CE 93 D3      [ 3] 2371         ldx     #L93D3
   92CB BD 95 04      [ 6] 2372         jsr     L9504
   92CE 81 11         [ 2] 2373         cmpa    #0x11
   92D0 26 14         [ 3] 2374         bne     L92E6
   92D2                    2375 L92D2:
   92D2 BD 86 C4      [ 6] 2376         jsr     L86C4           ; Reset boards 1-10
   92D5 5F            [ 2] 2377         clrb
   92D6 D7 62         [ 3] 2378         stab    BTNLITES
   92D8 BD F9 C5      [ 6] 2379         jsr     BUTNLIT 
   92DB B6 18 04      [ 4] 2380         ldaa    PIA0PRA 
   92DE 84 BF         [ 2] 2381         anda    #0xBF
   92E0 B7 18 04      [ 4] 2382         staa    PIA0PRA 
   92E3 7E 81 D7      [ 3] 2383         jmp     L81D7
   92E6                    2384 L92E6:
   92E6 81 03         [ 2] 2385         cmpa    #0x03
   92E8 25 09         [ 3] 2386         bcs     L92F3  
   92EA 81 08         [ 2] 2387         cmpa    #0x08
   92EC 24 05         [ 3] 2388         bcc     L92F3  
   92EE BD 8F 73      [ 6] 2389         jsr     L8F73
   92F1 20 A2         [ 3] 2390         bra     L9295  
   92F3                    2391 L92F3:
   92F3 81 02         [ 2] 2392         cmpa    #0x02
   92F5 26 08         [ 3] 2393         bne     L92FF  
   92F7 BD 9F 1E      [ 6] 2394         jsr     L9F1E
   92FA 25 99         [ 3] 2395         bcs     L9295  
   92FC 7E 96 75      [ 3] 2396         jmp     L9675
   92FF                    2397 L92FF:
   92FF 81 0B         [ 2] 2398         cmpa    #0x0B
   9301 26 0D         [ 3] 2399         bne     L9310  
   9303 BD 8D 03      [ 6] 2400         jsr     L8D03
   9306 BD 9E CC      [ 6] 2401         jsr     L9ECC
   9309 C6 03         [ 2] 2402         ldab    #0x03
   930B BD 8C 30      [ 6] 2403         jsr     DLYSECSBY2      ; delay 1.5 sec
   930E 20 85         [ 3] 2404         bra     L9295  
   9310                    2405 L9310:
   9310 81 09         [ 2] 2406         cmpa    #0x09
   9312 26 0E         [ 3] 2407         bne     L9322  
   9314 BD 9F 1E      [ 6] 2408         jsr     L9F1E
   9317 24 03         [ 3] 2409         bcc     L931C  
   9319 7E 92 95      [ 3] 2410         jmp     L9295
   931C                    2411 L931C:
   931C BD 9E 92      [ 6] 2412         jsr     L9E92           ; reset R counts
   931F 7E 92 95      [ 3] 2413         jmp     L9295
   9322                    2414 L9322:
   9322 81 0A         [ 2] 2415         cmpa    #0x0A
   9324 26 0B         [ 3] 2416         bne     L9331  
   9326 BD 9F 1E      [ 6] 2417         jsr     L9F1E
   9329 25 03         [ 3] 2418         bcs     L932E  
   932B BD 9E AF      [ 6] 2419         jsr     L9EAF           ; reset L counts
   932E                    2420 L932E:
   932E 7E 92 95      [ 3] 2421         jmp     L9295
   9331                    2422 L9331:
   9331 81 01         [ 2] 2423         cmpa    #0x01
   9333 26 03         [ 3] 2424         bne     L9338  
   9335 7E A0 E9      [ 3] 2425         jmp     LA0E9
   9338                    2426 L9338:
   9338 81 08         [ 2] 2427         cmpa    #0x08
   933A 26 1F         [ 3] 2428         bne     L935B  
   933C BD 9F 1E      [ 6] 2429         jsr     L9F1E
   933F 25 1A         [ 3] 2430         bcs     L935B  
                           2431 
   9341 BD 8D E4      [ 6] 2432         jsr     LCDMSG1 
   9344 52 65 73 65 74 20  2433         .ascis  'Reset System!'
        53 79 73 74 65 6D
        A1
                           2434 
   9351 7E A2 49      [ 3] 2435         jmp     LA249
   9354 C6 02         [ 2] 2436         ldab    #0x02
   9356 BD 8C 30      [ 6] 2437         jsr     DLYSECSBY2      ; delay 1 sec
   9359 20 18         [ 3] 2438         bra     L9373  
   935B                    2439 L935B:
   935B 81 0C         [ 2] 2440         cmpa    #0x0C
   935D 26 14         [ 3] 2441         bne     L9373  
   935F BD 8B 48      [ 6] 2442         jsr     L8B48
   9362 5F            [ 2] 2443         clrb
   9363 D7 62         [ 3] 2444         stab    BTNLITES
   9365 BD F9 C5      [ 6] 2445         jsr     BUTNLIT 
   9368 B6 18 04      [ 4] 2446         ldaa    PIA0PRA 
   936B 84 BF         [ 2] 2447         anda    #0xBF
   936D B7 18 04      [ 4] 2448         staa    PIA0PRA 
   9370 7E 92 92      [ 3] 2449         jmp     L9292
   9373                    2450 L9373:
   9373 81 0D         [ 2] 2451         cmpa    #0x0D
   9375 26 2E         [ 3] 2452         bne     L93A5  
   9377 BD 8C E9      [ 6] 2453         jsr     L8CE9
                           2454 
   937A BD 8D E4      [ 6] 2455         jsr     LCDMSG1 
   937D 20 20 42 75 74 74  2456         .ascis  '  Button  test'
        6F 6E 20 20 74 65
        73 F4
                           2457 
   938B BD 8D DD      [ 6] 2458         jsr     LCDMSG2 
   938E 20 20 20 50 52 4F  2459         .ascis  '   PROG exits'
        47 20 65 78 69 74
        F3
                           2460 
   939B BD A5 26      [ 6] 2461         jsr     LA526
   939E 5F            [ 2] 2462         clrb
   939F BD F9 C5      [ 6] 2463         jsr     BUTNLIT 
   93A2 7E 92 95      [ 3] 2464         jmp     L9295
   93A5                    2465 L93A5:
   93A5 81 0E         [ 2] 2466         cmpa    #0x0E
   93A7 26 10         [ 3] 2467         bne     L93B9  
   93A9 BD 9F 1E      [ 6] 2468         jsr     L9F1E
   93AC 24 03         [ 3] 2469         bcc     L93B1  
   93AE 7E 92 95      [ 3] 2470         jmp     L9295
   93B1                    2471 L93B1:
   93B1 C6 01         [ 2] 2472         ldab    #0x01
   93B3 BD 8C 30      [ 6] 2473         jsr     DLYSECSBY2      ; delay 0.5 sec
   93B6 7E 94 9A      [ 3] 2474         jmp     L949A
   93B9                    2475 L93B9:
   93B9 81 0F         [ 2] 2476         cmpa    #0x0F
   93BB 26 06         [ 3] 2477         bne     L93C3  
   93BD BD A8 6A      [ 6] 2478         jsr     LA86A
   93C0 7E 92 95      [ 3] 2479         jmp     L9295
   93C3                    2480 L93C3:
   93C3 81 10         [ 2] 2481         cmpa    #0x10
   93C5 26 09         [ 3] 2482         bne     L93D0  
   93C7 BD 9F 1E      [ 6] 2483         jsr     L9F1E
   93CA BD 95 BA      [ 6] 2484         jsr     L95BA
   93CD 7E 92 95      [ 3] 2485         jmp     L9295
                           2486 
   93D0                    2487 L93D0:
   93D0 7E 92 D2      [ 3] 2488         jmp     L92D2
                           2489 
   93D3                    2490 L93D3:
   93D3 56 43 52 20 61 64  2491         .ascis  "VCR adjust,Set Random,Chuck E. Cheese,Jasper,Pasqually,Munch,Helen,Reset System,Reset reg tape#,Reset liv tape#,View Tape #'s,All Lights On,Button test,King enable,Warm-Up,Show Type,Quit Diagnostics"
        6A 75 73 74 2C 53
        65 74 20 52 61 6E
        64 6F 6D 2C 43 68
        75 63 6B 20 45 2E
        20 43 68 65 65 73
        65 2C 4A 61 73 70
        65 72 2C 50 61 73
        71 75 61 6C 6C 79
        2C 4D 75 6E 63 68
        2C 48 65 6C 65 6E
        2C 52 65 73 65 74
        20 53 79 73 74 65
        6D 2C 52 65 73 65
        74 20 72 65 67 20
        74 61 70 65 23 2C
        52 65 73 65 74 20
        6C 69 76 20 74 61
        70 65 23 2C 56 69
        65 77 20 54 61 70
        65 20 23 27 73 2C
        41 6C 6C 20 4C 69
        67 68 74 73 20 4F
        6E 2C 42 75 74 74
        6F 6E 20 74 65 73
        74 2C 4B 69 6E 67
        20 65 6E 61 62 6C
        65 2C 57 61 72 6D
        2D 55 70 2C 53 68
        6F 77 20 54 79 70
        65 2C 51 75 69 74
        20 44 69 61 67 6E
        6F 73 74 69 63 F3
   9499 00                 2492         .byte   0x00
                           2493 
   949A                    2494 L949A:
   949A 7D 04 2A      [ 6] 2495         tst     (0x042A)
   949D 27 27         [ 3] 2496         beq     L94C6  
                           2497 
   949F BD 8D E4      [ 6] 2498         jsr     LCDMSG1 
   94A2 4B 69 6E 67 20 69  2499         .ascis  'King is Enabled'
        73 20 45 6E 61 62
        6C 65 E4
                           2500 
   94B1 BD 8D DD      [ 6] 2501         jsr     LCDMSG2 
   94B4 45 4E 54 45 52 20  2502         .ascis  'ENTER to disable'
        74 6F 20 64 69 73
        61 62 6C E5
                           2503 
   94C4 20 25         [ 3] 2504         bra     L94EB  
                           2505 
   94C6                    2506 L94C6:
   94C6 BD 8D E4      [ 6] 2507         jsr     LCDMSG1 
   94C9 4B 69 6E 67 20 69  2508         .ascis  'King is Disabled'
        73 20 44 69 73 61
        62 6C 65 E4
                           2509 
   94D9 BD 8D DD      [ 6] 2510         jsr     LCDMSG2 
   94DC 45 4E 54 45 52 20  2511         .ascis  'ENTER to enable'
        74 6F 20 65 6E 61
        62 6C E5
                           2512 
   94EB                    2513 L94EB:
   94EB BD 8E 95      [ 6] 2514         jsr     L8E95
   94EE 4D            [ 2] 2515         tsta
   94EF 27 FA         [ 3] 2516         beq     L94EB  
   94F1 81 0D         [ 2] 2517         cmpa    #0x0D
   94F3 27 02         [ 3] 2518         beq     L94F7  
   94F5 20 0A         [ 3] 2519         bra     L9501  
   94F7                    2520 L94F7:
   94F7 B6 04 2A      [ 4] 2521         ldaa    (0x042A)
   94FA 84 01         [ 2] 2522         anda    #0x01
   94FC 88 01         [ 2] 2523         eora    #0x01
   94FE B7 04 2A      [ 4] 2524         staa    (0x042A)
   9501                    2525 L9501:
   9501 7E 92 95      [ 3] 2526         jmp     L9295
   9504                    2527 L9504:
   9504 86 01         [ 2] 2528         ldaa    #0x01
   9506 97 A6         [ 3] 2529         staa    (0x00A6)
   9508 97 A7         [ 3] 2530         staa    (0x00A7)
   950A DF 12         [ 4] 2531         stx     TEMP1
   950C 20 09         [ 3] 2532         bra     L9517  
   950E 86 01         [ 2] 2533         ldaa    #0x01
   9510 97 A7         [ 3] 2534         staa    (0x00A7)
   9512 7F 00 A6      [ 6] 2535         clr     (0x00A6)
   9515 DF 12         [ 4] 2536         stx     TEMP1
   9517                    2537 L9517:
   9517 7F 00 16      [ 6] 2538         clr     TEMP4
   951A 18 DE 46      [ 5] 2539         ldy     LCDWPTR
   951D 7D 00 A6      [ 6] 2540         tst     (0x00A6)
   9520 26 07         [ 3] 2541         bne     L9529  
   9522 BD 8C F2      [ 6] 2542         jsr     L8CF2
   9525 86 80         [ 2] 2543         ldaa    #0x80
   9527 20 05         [ 3] 2544         bra     L952E  
   9529                    2545 L9529:
   9529 BD 8D 03      [ 6] 2546         jsr     L8D03
   952C 86 C0         [ 2] 2547         ldaa    #0xC0
   952E                    2548 L952E:
   952E 18 A7 00      [ 5] 2549         staa    0,Y     
   9531 18 6F 01      [ 7] 2550         clr     1,Y     
   9534 18 08         [ 4] 2551         iny
   9536 18 08         [ 4] 2552         iny
   9538 18 8C 05 80   [ 5] 2553         cpy     #0x0580
   953C 25 04         [ 3] 2554         bcs     L9542  
   953E 18 CE 05 00   [ 4] 2555         ldy     #0x0500
   9542                    2556 L9542:
   9542 DF 14         [ 4] 2557         stx     (0x0014)
   9544                    2558 L9544:
   9544 A6 00         [ 4] 2559         ldaa    0,X     
   9546 2A 04         [ 3] 2560         bpl     L954C  
   9548 C6 01         [ 2] 2561         ldab    #0x01
   954A D7 16         [ 3] 2562         stab    TEMP4
   954C                    2563 L954C:
   954C 81 2C         [ 2] 2564         cmpa    #0x2C
   954E 27 1E         [ 3] 2565         beq     L956E  
   9550 18 6F 00      [ 7] 2566         clr     0,Y     
   9553 84 7F         [ 2] 2567         anda    #0x7F
   9555 18 A7 01      [ 5] 2568         staa    1,Y     
   9558 18 08         [ 4] 2569         iny
   955A 18 08         [ 4] 2570         iny
   955C 18 8C 05 80   [ 5] 2571         cpy     #0x0580
   9560 25 04         [ 3] 2572         bcs     L9566  
   9562 18 CE 05 00   [ 4] 2573         ldy     #0x0500
   9566                    2574 L9566:
   9566 7D 00 16      [ 6] 2575         tst     TEMP4
   9569 26 03         [ 3] 2576         bne     L956E  
   956B 08            [ 3] 2577         inx
   956C 20 D6         [ 3] 2578         bra     L9544  
   956E                    2579 L956E:
   956E 08            [ 3] 2580         inx
   956F 86 01         [ 2] 2581         ldaa    #0x01
   9571 97 43         [ 3] 2582         staa    LCDPEND
   9573 18 6F 00      [ 7] 2583         clr     0,Y     
   9576 18 6F 01      [ 7] 2584         clr     1,Y     
   9579 18 DF 46      [ 5] 2585         sty     LCDWPTR
   957C                    2586 L957C:
   957C BD 8E 95      [ 6] 2587         jsr     L8E95
   957F 27 FB         [ 3] 2588         beq     L957C  
   9581 81 02         [ 2] 2589         cmpa    #0x02
   9583 26 0A         [ 3] 2590         bne     L958F  
   9585 7D 00 16      [ 6] 2591         tst     TEMP4
   9588 26 05         [ 3] 2592         bne     L958F  
   958A 7C 00 A7      [ 6] 2593         inc     (0x00A7)
   958D 20 88         [ 3] 2594         bra     L9517  
   958F                    2595 L958F:
   958F 81 01         [ 2] 2596         cmpa    #0x01
   9591 26 20         [ 3] 2597         bne     L95B3  
   9593 18 DE 14      [ 5] 2598         ldy     (0x0014)
   9596 18 9C 12      [ 6] 2599         cpy     TEMP1
   9599 23 E1         [ 3] 2600         bls     L957C  
   959B 7A 00 A7      [ 6] 2601         dec     (0x00A7)
   959E DE 14         [ 4] 2602         ldx     (0x0014)
   95A0 09            [ 3] 2603         dex
   95A1                    2604 L95A1:
   95A1 09            [ 3] 2605         dex
   95A2 9C 12         [ 5] 2606         cpx     TEMP1
   95A4 26 03         [ 3] 2607         bne     L95A9  
   95A6 7E 95 17      [ 3] 2608         jmp     L9517
   95A9                    2609 L95A9:
   95A9 A6 00         [ 4] 2610         ldaa    0,X     
   95AB 81 2C         [ 2] 2611         cmpa    #0x2C
   95AD 26 F2         [ 3] 2612         bne     L95A1  
   95AF 08            [ 3] 2613         inx
   95B0 7E 95 17      [ 3] 2614         jmp     L9517
   95B3                    2615 L95B3:
   95B3 81 0D         [ 2] 2616         cmpa    #0x0D
   95B5 26 C5         [ 3] 2617         bne     L957C  
   95B7 96 A7         [ 3] 2618         ldaa    (0x00A7)
   95B9 39            [ 5] 2619         rts
                           2620 
   95BA                    2621 L95BA:
   95BA B6 04 5C      [ 4] 2622         ldaa    (0x045C)
   95BD 27 14         [ 3] 2623         beq     L95D3  
                           2624 
   95BF BD 8D E4      [ 6] 2625         jsr     LCDMSG1 
   95C2 43 75 72 72 65 6E  2626         .ascis  'Current: CNR   '
        74 3A 20 43 4E 52
        20 20 A0
                           2627 
   95D1 20 12         [ 3] 2628         bra     L95E5  
                           2629 
   95D3                    2630 L95D3:
   95D3 BD 8D E4      [ 6] 2631         jsr     LCDMSG1 
   95D6 43 75 72 72 65 6E  2632         .ascis  'Current: R12   '
        74 3A 20 52 31 32
        20 20 A0
                           2633 
   95E5                    2634 L95E5:
   95E5 BD 8D DD      [ 6] 2635         jsr     LCDMSG2 
   95E8 3C 45 6E 74 65 72  2636         .ascis  '<Enter> to chg.'
        3E 20 74 6F 20 63
        68 67 AE
                           2637 
   95F7                    2638 L95F7:
   95F7 BD 8E 95      [ 6] 2639         jsr     L8E95
   95FA 27 FB         [ 3] 2640         beq     L95F7  
   95FC 81 0D         [ 2] 2641         cmpa    #0x0D
   95FE 26 0F         [ 3] 2642         bne     L960F  
   9600 B6 04 5C      [ 4] 2643         ldaa    (0x045C)
   9603 27 05         [ 3] 2644         beq     L960A  
   9605 7F 04 5C      [ 6] 2645         clr     (0x045C)
   9608 20 05         [ 3] 2646         bra     L960F  
   960A                    2647 L960A:
   960A 86 01         [ 2] 2648         ldaa    #0x01
   960C B7 04 5C      [ 4] 2649         staa    (0x045C)
   960F                    2650 L960F:
   960F 39            [ 5] 2651         rts
                           2652 
   9610                    2653 L9610:
   9610 43 68 75 63 6B 2C  2654         .ascis  "Chuck,Jasper,Pasqually,Munch,Helen,Light 1,Light 2,Light 3,Star EFX,Wink Spot,Gobo,Clear All Rnd,Exit"
        4A 61 73 70 65 72
        2C 50 61 73 71 75
        61 6C 6C 79 2C 4D
        75 6E 63 68 2C 48
        65 6C 65 6E 2C 4C
        69 67 68 74 20 31
        2C 4C 69 67 68 74
        20 32 2C 4C 69 67
        68 74 20 33 2C 53
        74 61 72 20 45 46
        58 2C 57 69 6E 6B
        20 53 70 6F 74 2C
        47 6F 62 6F 2C 43
        6C 65 61 72 20 41
        6C 6C 20 52 6E 64
        2C 45 78 69 F4
                           2655 
   9675                    2656 L9675:
   9675 BD 8D E4      [ 6] 2657         jsr     LCDMSG1 
   9678 52 61 6E 64 6F 6D  2658         .ascis  'Random          '
        20 20 20 20 20 20
        20 20 20 A0
                           2659 
   9688 CE 96 10      [ 3] 2660         ldx     #L9610
   968B BD 95 04      [ 6] 2661         jsr     L9504
   968E 5F            [ 2] 2662         clrb
   968F 37            [ 3] 2663         pshb
   9690 81 0D         [ 2] 2664         cmpa    #0x0D
   9692 26 03         [ 3] 2665         bne     L9697  
   9694 7E 97 5B      [ 3] 2666         jmp     L975B
   9697                    2667 L9697:
   9697 81 0C         [ 2] 2668         cmpa    #0x0C
   9699 26 21         [ 3] 2669         bne     L96BC  
   969B 7F 04 01      [ 6] 2670         clr     RNDENA1
   969E 7F 04 2B      [ 6] 2671         clr     RNDENA2
                           2672 
   96A1 BD 8D E4      [ 6] 2673         jsr     LCDMSG1 
   96A4 41 6C 6C 20 52 6E  2674         .ascis  'All Rnd Cleared!'
        64 20 43 6C 65 61
        72 65 64 A1
                           2675 
   96B4 C6 64         [ 2] 2676         ldab    #0x64           ; delay 1 sec
   96B6 BD 8C 22      [ 6] 2677         jsr     DLYSECSBY100
   96B9 7E 97 5B      [ 3] 2678         jmp     L975B
   96BC                    2679 L96BC:
   96BC 81 09         [ 2] 2680         cmpa    #0x09
   96BE 25 05         [ 3] 2681         bcs     L96C5  
   96C0 80 08         [ 2] 2682         suba    #0x08
   96C2 33            [ 4] 2683         pulb
   96C3 5C            [ 2] 2684         incb
   96C4 37            [ 3] 2685         pshb
   96C5                    2686 L96C5:
   96C5 5F            [ 2] 2687         clrb
   96C6 0D            [ 2] 2688         sec
   96C7                    2689 L96C7:
   96C7 59            [ 2] 2690         rolb
   96C8 4A            [ 2] 2691         deca
   96C9 26 FC         [ 3] 2692         bne     L96C7  
   96CB D7 12         [ 3] 2693         stab    TEMP1
   96CD C8 FF         [ 2] 2694         eorb    #0xFF
   96CF D7 13         [ 3] 2695         stab    TEMP2
   96D1                    2696 L96D1:
   96D1 CC 20 34      [ 3] 2697         ldd     #0x2034         ;' '
   96D4 BD 8D B5      [ 6] 2698         jsr     L8DB5           ; display char here on LCD display
   96D7 33            [ 4] 2699         pulb
   96D8 37            [ 3] 2700         pshb
   96D9 5D            [ 2] 2701         tstb
   96DA 27 05         [ 3] 2702         beq     L96E1  
   96DC B6 04 2B      [ 4] 2703         ldaa    RNDENA2
   96DF 20 03         [ 3] 2704         bra     L96E4  
   96E1                    2705 L96E1:
   96E1 B6 04 01      [ 4] 2706         ldaa    RNDENA1
   96E4                    2707 L96E4:
   96E4 94 12         [ 3] 2708         anda    TEMP1
   96E6 27 0A         [ 3] 2709         beq     L96F2  
   96E8 18 DE 46      [ 5] 2710         ldy     LCDWPTR
   96EB BD 8D FD      [ 6] 2711         jsr     L8DFD           ; show inline string at Y
   96EE 4F EE              2712         .ascis  'On'
   96F0 20 09         [ 3] 2713         bra     L96FB           ; skip the 'Off'
   96F2                    2714 L96F2:
   96F2 18 DE 46      [ 5] 2715         ldy     LCDWPTR
   96F5 BD 8D FD      [ 6] 2716         jsr     L8DFD           ; show inline string at Y
   96F8 4F 66 E6           2717         .ascis  'Off'
   96FB                    2718 L96FB:
   96FB CC 20 34      [ 3] 2719         ldd     #0x2034         ;' '
   96FE BD 8D B5      [ 6] 2720         jsr     L8DB5           ; display char here on LCD display
   9701                    2721 L9701:
   9701 BD 8E 95      [ 6] 2722         jsr     L8E95           ; wait for an SCD key
   9704 27 FB         [ 3] 2723         beq     L9701  
   9706 81 01         [ 2] 2724         cmpa    #0x01           ; is it up?
   9708 26 22         [ 3] 2725         bne     L972C           ; no jump ahead
   970A 33            [ 4] 2726         pulb
   970B 37            [ 3] 2727         pshb
   970C 5D            [ 2] 2728         tstb
   970D 27 0A         [ 3] 2729         beq     L9719           ; if B=0, modify 0401 mask  
   970F B6 04 2B      [ 4] 2730         ldaa    RNDENA2         ; else modify 042B mask
   9712 9A 12         [ 3] 2731         oraa    TEMP1
   9714 B7 04 2B      [ 4] 2732         staa    RNDENA2
   9717 20 08         [ 3] 2733         bra     L9721  
   9719                    2734 L9719:
   9719 B6 04 01      [ 4] 2735         ldaa    RNDENA1
   971C 9A 12         [ 3] 2736         oraa    TEMP1
   971E B7 04 01      [ 4] 2737         staa    RNDENA1
   9721                    2738 L9721:
   9721 18 DE 46      [ 5] 2739         ldy     LCDWPTR
   9724 BD 8D FD      [ 6] 2740         jsr     L8DFD           ; show inline string at Y
   9727 4F 6E A0           2741         .ascis  'On '
   972A 20 A5         [ 3] 2742         bra     L96D1
   972C                    2743 L972C:
   972C 81 02         [ 2] 2744         cmpa    #0x02
   972E 26 23         [ 3] 2745         bne     L9753  
   9730 33            [ 4] 2746         pulb
   9731 37            [ 3] 2747         pshb
   9732 5D            [ 2] 2748         tstb
   9733 27 0A         [ 3] 2749         beq     L973F  
   9735 B6 04 2B      [ 4] 2750         ldaa    RNDENA2
   9738 94 13         [ 3] 2751         anda    TEMP2
   973A B7 04 2B      [ 4] 2752         staa    RNDENA2
   973D 20 08         [ 3] 2753         bra     L9747  
   973F                    2754 L973F:
   973F B6 04 01      [ 4] 2755         ldaa    RNDENA1
   9742 94 13         [ 3] 2756         anda    TEMP2
   9744 B7 04 01      [ 4] 2757         staa    RNDENA1
   9747                    2758 L9747:
   9747 18 DE 46      [ 5] 2759         ldy     LCDWPTR
   974A BD 8D FD      [ 6] 2760         jsr     L8DFD           ; show inline string at Y
   974D 4F 66 E6           2761         .ascis  'Off'
   9750 7E 96 D1      [ 3] 2762         jmp     L96D1
   9753                    2763 L9753:
   9753 81 0D         [ 2] 2764         cmpa    #0x0D
   9755 26 AA         [ 3] 2765         bne     L9701  
   9757 33            [ 4] 2766         pulb
   9758 7E 96 75      [ 3] 2767         jmp     L9675
   975B                    2768 L975B:
   975B 33            [ 4] 2769         pulb
   975C 7E 92 92      [ 3] 2770         jmp     L9292
                           2771 
                           2772 ; do program rom checksum, and display it on the LCD screen
   975F                    2773 L975F:
   975F CE 00 00      [ 3] 2774         ldx     #0x0000
   9762 18 CE 80 00   [ 4] 2775         ldy     #0x8000
   9766                    2776 L9766:
   9766 18 E6 00      [ 5] 2777         ldab    0,Y     
   9769 18 08         [ 4] 2778         iny
   976B 3A            [ 3] 2779         abx
   976C 18 8C 00 00   [ 5] 2780         cpy     #0x0000
   9770 26 F4         [ 3] 2781         bne     L9766  
   9772 DF 17         [ 4] 2782         stx     TEMP5           ; store rom checksum here
   9774 96 17         [ 3] 2783         ldaa    TEMP5           ; get high byte of checksum
   9776 BD 97 9B      [ 6] 2784         jsr     L979B           ; convert it to 2 hex chars
   9779 96 12         [ 3] 2785         ldaa    TEMP1
   977B C6 33         [ 2] 2786         ldab    #0x33
   977D BD 8D B5      [ 6] 2787         jsr     L8DB5           ; display char 1 here on LCD display
   9780 96 13         [ 3] 2788         ldaa    TEMP2
   9782 C6 34         [ 2] 2789         ldab    #0x34
   9784 BD 8D B5      [ 6] 2790         jsr     L8DB5           ; display char 2 here on LCD display
   9787 96 18         [ 3] 2791         ldaa    TEMP5+1         ; get low byte of checksum
   9789 BD 97 9B      [ 6] 2792         jsr     L979B           ; convert it to 2 hex chars
   978C 96 12         [ 3] 2793         ldaa    TEMP1
   978E C6 35         [ 2] 2794         ldab    #0x35
   9790 BD 8D B5      [ 6] 2795         jsr     L8DB5           ; display char 1 here on LCD display
   9793 96 13         [ 3] 2796         ldaa    TEMP2
   9795 C6 36         [ 2] 2797         ldab    #0x36
   9797 BD 8D B5      [ 6] 2798         jsr     L8DB5           ; display char 2 here on LCD display
   979A 39            [ 5] 2799         rts
                           2800 
                           2801 ; convert A to ASCII hex digit, store in (0x0012:0x0013)
   979B                    2802 L979B:
   979B 36            [ 3] 2803         psha
   979C 84 0F         [ 2] 2804         anda    #0x0F
   979E 8B 30         [ 2] 2805         adda    #0x30
   97A0 81 39         [ 2] 2806         cmpa    #0x39
   97A2 23 02         [ 3] 2807         bls     L97A6  
   97A4 8B 07         [ 2] 2808         adda    #0x07
   97A6                    2809 L97A6:
   97A6 97 13         [ 3] 2810         staa    TEMP2
   97A8 32            [ 4] 2811         pula
   97A9 84 F0         [ 2] 2812         anda    #0xF0
   97AB 44            [ 2] 2813         lsra
   97AC 44            [ 2] 2814         lsra
   97AD 44            [ 2] 2815         lsra
   97AE 44            [ 2] 2816         lsra
   97AF 8B 30         [ 2] 2817         adda    #0x30
   97B1 81 39         [ 2] 2818         cmpa    #0x39
   97B3 23 02         [ 3] 2819         bls     L97B7  
   97B5 8B 07         [ 2] 2820         adda    #0x07
   97B7                    2821 L97B7:
   97B7 97 12         [ 3] 2822         staa    TEMP1
   97B9 39            [ 5] 2823         rts
                           2824 
   97BA                    2825 L97BA:
   97BA BD 9D 18      [ 6] 2826         jsr     L9D18
   97BD 24 03         [ 3] 2827         bcc     L97C2  
   97BF 7E 9A 7F      [ 3] 2828         jmp     L9A7F
   97C2                    2829 L97C2:
   97C2 7D 00 79      [ 6] 2830         tst     (0x0079)
   97C5 26 0B         [ 3] 2831         bne     L97D2  
   97C7 FC 04 10      [ 5] 2832         ldd     (0x0410)
   97CA C3 00 01      [ 4] 2833         addd    #0x0001
   97CD FD 04 10      [ 5] 2834         std     (0x0410)
   97D0 20 09         [ 3] 2835         bra     L97DB  
   97D2                    2836 L97D2:
   97D2 FC 04 12      [ 5] 2837         ldd     (0x0412)
   97D5 C3 00 01      [ 4] 2838         addd    #0x0001
   97D8 FD 04 12      [ 5] 2839         std     (0x0412)
   97DB                    2840 L97DB:
   97DB 86 78         [ 2] 2841         ldaa    #0x78
   97DD 97 63         [ 3] 2842         staa    (0x0063)
   97DF 97 64         [ 3] 2843         staa    (0x0064)
   97E1 BD A3 13      [ 6] 2844         jsr     LA313
   97E4 BD AA DB      [ 6] 2845         jsr     LAADB
   97E7 86 01         [ 2] 2846         ldaa    #0x01
   97E9 97 4E         [ 3] 2847         staa    MOVEENA
   97EB 97 76         [ 3] 2848         staa    (0x0076)
   97ED 7F 00 75      [ 6] 2849         clr     (0x0075)
   97F0 7F 00 77      [ 6] 2850         clr     (0x0077)
   97F3 BD 87 AE      [ 6] 2851         jsr     L87AE
   97F6 D6 7B         [ 3] 2852         ldab    AVLATCH
   97F8 CA 20         [ 2] 2853         orab    #0x20
   97FA C4 F7         [ 2] 2854         andb    #0xF7
   97FC BD 87 48      [ 6] 2855         jsr     L8748   
   97FF 7E 85 A4      [ 3] 2856         jmp     L85A4
   9802                    2857 L9802:
   9802 7F 00 76      [ 6] 2858         clr     (0x0076)
   9805 7F 00 75      [ 6] 2859         clr     (0x0075)
   9808 7F 00 77      [ 6] 2860         clr     (0x0077)
   980B 7F 00 4E      [ 6] 2861         clr     MOVEENA
   980E D6 7B         [ 3] 2862         ldab    AVLATCH
   9810 CA 0C         [ 2] 2863         orab    #0x0C
   9812 BD 87 48      [ 6] 2864         jsr     L8748
   9815                    2865 L9815:
   9815 BD A3 1E      [ 6] 2866         jsr     LA31E
   9818 BD 86 C4      [ 6] 2867         jsr     L86C4           ; Reset boards 1-10
   981B BD 9C 51      [ 6] 2868         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   981E BD 8E 95      [ 6] 2869         jsr     L8E95
   9821 7E 84 4D      [ 3] 2870         jmp     L844D
   9824                    2871 L9824:
   9824 BD 9C 51      [ 6] 2872         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9827 7F 00 4E      [ 6] 2873         clr     MOVEENA
   982A D6 7B         [ 3] 2874         ldab    AVLATCH
   982C CA 24         [ 2] 2875         orab    #0x24
   982E C4 F7         [ 2] 2876         andb    #0xF7
   9830 BD 87 48      [ 6] 2877         jsr     L8748   
   9833 BD 87 AE      [ 6] 2878         jsr     L87AE
   9836 BD 8E 95      [ 6] 2879         jsr     L8E95
   9839 7E 84 4D      [ 3] 2880         jmp     L844D
   983C                    2881 L983C:
   983C 7F 00 78      [ 6] 2882         clr     (0x0078)
   983F B6 10 8A      [ 4] 2883         ldaa    (0x108A)
   9842 84 F9         [ 2] 2884         anda    #0xF9
   9844 B7 10 8A      [ 4] 2885         staa    (0x108A)
   9847 7D 00 AF      [ 6] 2886         tst     (0x00AF)
   984A 26 61         [ 3] 2887         bne     L98AD  
   984C 96 62         [ 3] 2888         ldaa    BTNLITES
   984E 84 01         [ 2] 2889         anda    #0x01
   9850 27 5B         [ 3] 2890         beq     L98AD  
   9852 C6 FD         [ 2] 2891         ldab    #0xFD           ; tape deck STOP
   9854 BD 86 E7      [ 6] 2892         jsr     L86E7
   9857 CC 00 32      [ 3] 2893         ldd     #0x0032
   985A DD 1B         [ 4] 2894         std     CDTIMR1
   985C CC 75 30      [ 3] 2895         ldd     #0x7530
   985F DD 1D         [ 4] 2896         std     CDTIMR2
   9861 7F 00 5A      [ 6] 2897         clr     (0x005A)
   9864                    2898 L9864:
   9864 BD 9B 19      [ 6] 2899         jsr     L9B19           ; do the random motions if enabled
   9867 7D 00 31      [ 6] 2900         tst     KEYDOWN
   986A 26 04         [ 3] 2901         bne     L9870  
   986C 96 5A         [ 3] 2902         ldaa    (0x005A)
   986E 27 19         [ 3] 2903         beq     L9889  
   9870                    2904 L9870:
   9870 7F 00 31      [ 6] 2905         clr     KEYDOWN
   9873 D6 62         [ 3] 2906         ldab    BTNLITES
   9875 C4 FE         [ 2] 2907         andb    #0xFE
   9877 D7 62         [ 3] 2908         stab    BTNLITES
   9879 BD F9 C5      [ 6] 2909         jsr     BUTNLIT 
   987C BD AA 13      [ 6] 2910         jsr     LAA13
   987F C6 FB         [ 2] 2911         ldab    #0xFB           ; tape deck PLAY
   9881 BD 86 E7      [ 6] 2912         jsr     L86E7
   9884 7F 00 5A      [ 6] 2913         clr     (0x005A)
   9887 20 4B         [ 3] 2914         bra     L98D4  
   9889                    2915 L9889:
   9889 DC 1B         [ 4] 2916         ldd     CDTIMR1
   988B 26 D7         [ 3] 2917         bne     L9864  
   988D D6 62         [ 3] 2918         ldab    BTNLITES
   988F C8 01         [ 2] 2919         eorb    #0x01
   9891 D7 62         [ 3] 2920         stab    BTNLITES
   9893 BD F9 C5      [ 6] 2921         jsr     BUTNLIT 
   9896 C4 01         [ 2] 2922         andb    #0x01
   9898 26 05         [ 3] 2923         bne     L989F  
   989A BD AA 0C      [ 6] 2924         jsr     LAA0C
   989D 20 03         [ 3] 2925         bra     L98A2  
   989F                    2926 L989F:
   989F BD AA 13      [ 6] 2927         jsr     LAA13
   98A2                    2928 L98A2:
   98A2 CC 00 32      [ 3] 2929         ldd     #0x0032
   98A5 DD 1B         [ 4] 2930         std     CDTIMR1
   98A7 DC 1D         [ 4] 2931         ldd     CDTIMR2
   98A9 27 C5         [ 3] 2932         beq     L9870  
   98AB 20 B7         [ 3] 2933         bra     L9864  
   98AD                    2934 L98AD:
   98AD 7D 00 75      [ 6] 2935         tst     (0x0075)
   98B0 27 03         [ 3] 2936         beq     L98B5  
   98B2 7E 99 39      [ 3] 2937         jmp     L9939
   98B5                    2938 L98B5:
   98B5 96 62         [ 3] 2939         ldaa    BTNLITES
   98B7 84 02         [ 2] 2940         anda    #0x02
   98B9 27 4E         [ 3] 2941         beq     L9909  
   98BB 7D 00 AF      [ 6] 2942         tst     (0x00AF)
   98BE 26 0B         [ 3] 2943         bne     L98CB  
   98C0 FC 04 24      [ 5] 2944         ldd     (0x0424)
   98C3 C3 00 01      [ 4] 2945         addd    #0x0001
   98C6 FD 04 24      [ 5] 2946         std     (0x0424)
   98C9 20 09         [ 3] 2947         bra     L98D4  
   98CB                    2948 L98CB:
   98CB FC 04 22      [ 5] 2949         ldd     (0x0422)
   98CE C3 00 01      [ 4] 2950         addd    #0x0001
   98D1 FD 04 22      [ 5] 2951         std     (0x0422)
   98D4                    2952 L98D4:
   98D4 FC 04 18      [ 5] 2953         ldd     (0x0418)
   98D7 C3 00 01      [ 4] 2954         addd    #0x0001
   98DA FD 04 18      [ 5] 2955         std     (0x0418)
   98DD 86 78         [ 2] 2956         ldaa    #0x78
   98DF 97 63         [ 3] 2957         staa    (0x0063)
   98E1 97 64         [ 3] 2958         staa    (0x0064)
   98E3 D6 62         [ 3] 2959         ldab    BTNLITES
   98E5 C4 F7         [ 2] 2960         andb    #0xF7
   98E7 CA 02         [ 2] 2961         orab    #0x02
   98E9 D7 62         [ 3] 2962         stab    BTNLITES
   98EB BD F9 C5      [ 6] 2963         jsr     BUTNLIT 
   98EE BD AA 18      [ 6] 2964         jsr     LAA18
   98F1 86 01         [ 2] 2965         ldaa    #0x01
   98F3 97 4E         [ 3] 2966         staa    MOVEENA
   98F5 97 75         [ 3] 2967         staa    (0x0075)
   98F7 D6 7B         [ 3] 2968         ldab    AVLATCH
   98F9 C4 DF         [ 2] 2969         andb    #0xDF
   98FB BD 87 48      [ 6] 2970         jsr     L8748   
   98FE BD 87 AE      [ 6] 2971         jsr     L87AE
   9901 BD A3 13      [ 6] 2972         jsr     LA313
   9904 BD AA DB      [ 6] 2973         jsr     LAADB
   9907 20 30         [ 3] 2974         bra     L9939  
   9909                    2975 L9909:
   9909 D6 62         [ 3] 2976         ldab    BTNLITES
   990B C4 F5         [ 2] 2977         andb    #0xF5
   990D CA 40         [ 2] 2978         orab    #0x40
   990F D7 62         [ 3] 2979         stab    BTNLITES
   9911 BD F9 C5      [ 6] 2980         jsr     BUTNLIT 
   9914 BD AA 1D      [ 6] 2981         jsr     LAA1D
   9917 7D 00 AF      [ 6] 2982         tst     (0x00AF)
   991A 26 04         [ 3] 2983         bne     L9920  
   991C C6 01         [ 2] 2984         ldab    #0x01
   991E D7 B6         [ 3] 2985         stab    (0x00B6)
   9920                    2986 L9920:
   9920 BD 9C 51      [ 6] 2987         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9923 7F 00 4E      [ 6] 2988         clr     MOVEENA
   9926 7F 00 75      [ 6] 2989         clr     (0x0075)
   9929 86 01         [ 2] 2990         ldaa    #0x01
   992B 97 77         [ 3] 2991         staa    (0x0077)
   992D D6 7B         [ 3] 2992         ldab    AVLATCH
   992F CA 24         [ 2] 2993         orab    #0x24
   9931 C4 F7         [ 2] 2994         andb    #0xF7
   9933 BD 87 48      [ 6] 2995         jsr     L8748   
   9936 BD 87 91      [ 6] 2996         jsr     L8791   
   9939                    2997 L9939:
   9939 7F 00 AF      [ 6] 2998         clr     (0x00AF)
   993C 7E 85 A4      [ 3] 2999         jmp     L85A4
   993F                    3000 L993F:
   993F 7F 00 77      [ 6] 3001         clr     (0x0077)
   9942 BD 9C 51      [ 6] 3002         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9945 7F 00 4E      [ 6] 3003         clr     MOVEENA
   9948 D6 62         [ 3] 3004         ldab    BTNLITES
   994A C4 BF         [ 2] 3005         andb    #0xBF
   994C 7D 00 75      [ 6] 3006         tst     (0x0075)
   994F 27 02         [ 3] 3007         beq     L9953  
   9951 C4 FD         [ 2] 3008         andb    #0xFD
   9953                    3009 L9953:
   9953 D7 62         [ 3] 3010         stab    BTNLITES
   9955 BD F9 C5      [ 6] 3011         jsr     BUTNLIT 
   9958 BD AA 1D      [ 6] 3012         jsr     LAA1D
   995B 7F 00 5B      [ 6] 3013         clr     (0x005B)
   995E BD 87 AE      [ 6] 3014         jsr     L87AE
   9961 D6 7B         [ 3] 3015         ldab    AVLATCH
   9963 CA 20         [ 2] 3016         orab    #0x20
   9965 BD 87 48      [ 6] 3017         jsr     L8748   
   9968 7F 00 75      [ 6] 3018         clr     (0x0075)
   996B 7F 00 76      [ 6] 3019         clr     (0x0076)
   996E 7E 98 15      [ 3] 3020         jmp     L9815
   9971                    3021 L9971:
   9971 D6 7B         [ 3] 3022         ldab    AVLATCH
   9973 C4 FB         [ 2] 3023         andb    #0xFB
   9975 BD 87 48      [ 6] 3024         jsr     L8748   
   9978 7E 85 A4      [ 3] 3025         jmp     L85A4
   997B                    3026 L997B:
   997B D6 7B         [ 3] 3027         ldab    AVLATCH
   997D CA 04         [ 2] 3028         orab    #0x04
   997F BD 87 48      [ 6] 3029         jsr     L8748   
   9982 7E 85 A4      [ 3] 3030         jmp     L85A4
   9985                    3031 L9985:
   9985 D6 7B         [ 3] 3032         ldab    AVLATCH
   9987 C4 F7         [ 2] 3033         andb    #0xF7
   9989 BD 87 48      [ 6] 3034         jsr     L8748   
   998C 7E 85 A4      [ 3] 3035         jmp     L85A4
   998F                    3036 L998F:
   998F 7D 00 77      [ 6] 3037         tst     (0x0077)
   9992 26 07         [ 3] 3038         bne     L999B
   9994 D6 7B         [ 3] 3039         ldab    AVLATCH
   9996 CA 08         [ 2] 3040         orab    #0x08
   9998 BD 87 48      [ 6] 3041         jsr     L8748   
   999B                    3042 L999B:
   999B 7E 85 A4      [ 3] 3043         jmp     L85A4
   999E                    3044 L999E:
   999E D6 7B         [ 3] 3045         ldab    AVLATCH
   99A0 C4 F3         [ 2] 3046         andb    #0xF3
   99A2 BD 87 48      [ 6] 3047         jsr     L8748   
   99A5 39            [ 5] 3048         rts
                           3049 
                           3050 ; main2
   99A6                    3051 L99A6:
   99A6 D6 7B         [ 3] 3052         ldab    AVLATCH
   99A8 C4 DF         [ 2] 3053         andb    #0xDF           ; clear bit 5
   99AA BD 87 48      [ 6] 3054         jsr     L8748
   99AD BD 87 91      [ 6] 3055         jsr     L8791   
   99B0 39            [ 5] 3056         rts
                           3057 
   99B1                    3058 L99B1:
   99B1 D6 7B         [ 3] 3059         ldab    AVLATCH
   99B3 CA 20         [ 2] 3060         orab    #0x20
   99B5 BD 87 48      [ 6] 3061         jsr     L8748   
   99B8 BD 87 AE      [ 6] 3062         jsr     L87AE
   99BB 39            [ 5] 3063         rts
                           3064 
   99BC D6 7B         [ 3] 3065         ldab    AVLATCH
   99BE C4 DF         [ 2] 3066         andb    #0xDF
   99C0 BD 87 48      [ 6] 3067         jsr     L8748   
   99C3 BD 87 AE      [ 6] 3068         jsr     L87AE
   99C6 39            [ 5] 3069         rts
                           3070 
   99C7 D6 7B         [ 3] 3071         ldab    AVLATCH
   99C9 CA 20         [ 2] 3072         orab    #0x20
   99CB BD 87 48      [ 6] 3073         jsr     L8748   
   99CE BD 87 91      [ 6] 3074         jsr     L8791   
   99D1 39            [ 5] 3075         rts
                           3076 
   99D2                    3077 L99D2:
   99D2 86 01         [ 2] 3078         ldaa    #0x01
   99D4 97 78         [ 3] 3079         staa    (0x0078)
   99D6 7E 85 A4      [ 3] 3080         jmp     L85A4
   99D9                    3081 L99D9:
   99D9 CE 0E 20      [ 3] 3082         ldx     #0x0E20
   99DC A6 00         [ 4] 3083         ldaa    0,X     
   99DE 80 30         [ 2] 3084         suba    #0x30
   99E0 C6 0A         [ 2] 3085         ldab    #0x0A
   99E2 3D            [10] 3086         mul
   99E3 17            [ 2] 3087         tba                     ; (0E20)*10 into A
   99E4 C6 64         [ 2] 3088         ldab    #0x64
   99E6 3D            [10] 3089         mul
   99E7 DD 17         [ 4] 3090         std     TEMP5           ; (0E20)*1000 into 17:18
   99E9 A6 01         [ 4] 3091         ldaa    1,X
   99EB 80 30         [ 2] 3092         suba    #0x30
   99ED C6 64         [ 2] 3093         ldab    #0x64
   99EF 3D            [10] 3094         mul
   99F0 D3 17         [ 5] 3095         addd    TEMP5
   99F2 DD 17         [ 4] 3096         std     TEMP5           ; (0E20)*1000+(0E21)*100 into 17:18
   99F4 A6 02         [ 4] 3097         ldaa    2,X     
   99F6 80 30         [ 2] 3098         suba    #0x30
   99F8 C6 0A         [ 2] 3099         ldab    #0x0A
   99FA 3D            [10] 3100         mul
   99FB D3 17         [ 5] 3101         addd    TEMP5
   99FD DD 17         [ 4] 3102         std     TEMP5           ; (0E20)*1000+(0E21)*100+(0E22)*10 into 17:18
   99FF 4F            [ 2] 3103         clra
   9A00 E6 03         [ 4] 3104         ldab    3,X     
   9A02 C0 30         [ 2] 3105         subb    #0x30
   9A04 D3 17         [ 5] 3106         addd    TEMP5
   9A06 FD 02 9C      [ 5] 3107         std     (0x029C)        ; (0E20)*1000+(0E21)*100+(0E22)*10+(0E23) into (029C:029D)
   9A09 CE 0E 20      [ 3] 3108         ldx     #0x0E20
   9A0C                    3109 L9A0C:
   9A0C A6 00         [ 4] 3110         ldaa    0,X         
   9A0E 81 30         [ 2] 3111         cmpa    #0x30
   9A10 25 13         [ 3] 3112         bcs     L9A25  
   9A12 81 39         [ 2] 3113         cmpa    #0x39
   9A14 22 0F         [ 3] 3114         bhi     L9A25  
   9A16 08            [ 3] 3115         inx
   9A17 8C 0E 24      [ 4] 3116         cpx     #0x0E24
   9A1A 26 F0         [ 3] 3117         bne     L9A0C  
   9A1C B6 0E 24      [ 4] 3118         ldaa    (0x0E24)        ; check EEPROM signature
   9A1F 81 DB         [ 2] 3119         cmpa    #0xDB
   9A21 26 02         [ 3] 3120         bne     L9A25  
   9A23 0C            [ 2] 3121         clc                     ; if sig good, return carry clear
   9A24 39            [ 5] 3122         rts
                           3123 
   9A25                    3124 L9A25:
   9A25 0D            [ 2] 3125         sec                     ; if sig bad, return carry clear
   9A26 39            [ 5] 3126         rts
                           3127 
   9A27                    3128 L9A27:
   9A27 BD 8D E4      [ 6] 3129         jsr     LCDMSG1 
   9A2A 53 65 72 69 61 6C  3130         .ascis  'Serial# '
        23 A0
                           3131 
   9A32 BD 8D DD      [ 6] 3132         jsr     LCDMSG2 
   9A35 20 20 20 20 20 20  3133         .ascis  '               '
        20 20 20 20 20 20
        20 20 A0
                           3134 
                           3135 ; display 4-digit serial number
   9A44 C6 08         [ 2] 3136         ldab    #0x08
   9A46 18 CE 0E 20   [ 4] 3137         ldy     #0x0E20
   9A4A                    3138 L9A4A:
   9A4A 18 A6 00      [ 5] 3139         ldaa    0,Y     
   9A4D 18 3C         [ 5] 3140         pshy
   9A4F 37            [ 3] 3141         pshb
   9A50 BD 8D B5      [ 6] 3142         jsr     L8DB5            ; display char here on LCD display
   9A53 33            [ 4] 3143         pulb
   9A54 18 38         [ 6] 3144         puly
   9A56 5C            [ 2] 3145         incb
   9A57 18 08         [ 4] 3146         iny
   9A59 18 8C 0E 24   [ 5] 3147         cpy     #0x0E24
   9A5D 26 EB         [ 3] 3148         bne     L9A4A  
   9A5F 39            [ 5] 3149         rts
                           3150 
                           3151 ; Unused?
   9A60                    3152 L9A60:
   9A60 86 01         [ 2] 3153         ldaa    #0x01
   9A62 97 B5         [ 3] 3154         staa    (0x00B5)
   9A64 96 4E         [ 3] 3155         ldaa    MOVEENA
   9A66 97 7F         [ 3] 3156         staa    (0x007F)
   9A68 96 62         [ 3] 3157         ldaa    BTNLITES
   9A6A 97 80         [ 3] 3158         staa    (0x0080)
   9A6C 96 7B         [ 3] 3159         ldaa    AVLATCH
   9A6E 97 81         [ 3] 3160         staa    (0x0081)
   9A70 96 7A         [ 3] 3161         ldaa    DECKLAT
   9A72 97 82         [ 3] 3162         staa    (0x0082)
   9A74 96 78         [ 3] 3163         ldaa    (0x0078)
   9A76 97 7D         [ 3] 3164         staa    (0x007D)
   9A78 B6 10 8A      [ 4] 3165         ldaa    (0x108A)
   9A7B 84 06         [ 2] 3166         anda    #0x06
   9A7D 97 7E         [ 3] 3167         staa    (0x007E)
   9A7F                    3168 L9A7F:
   9A7F C6 EF         [ 2] 3169         ldab    #0xEF           ; tape deck EJECT
   9A81 BD 86 E7      [ 6] 3170         jsr     L86E7
   9A84 D6 7B         [ 3] 3171         ldab    AVLATCH
   9A86 CA 0C         [ 2] 3172         orab    #0x0C
   9A88 C4 DF         [ 2] 3173         andb    #0xDF
   9A8A BD 87 48      [ 6] 3174         jsr     L8748   
   9A8D BD 87 91      [ 6] 3175         jsr     L8791   
   9A90 BD 86 C4      [ 6] 3176         jsr     L86C4           ; Reset boards 1-10
   9A93 BD 9C 51      [ 6] 3177         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9A96 C6 06         [ 2] 3178         ldab    #0x06           ; delay 6 secs
   9A98 BD 8C 02      [ 6] 3179         jsr     DLYSECS         ;
   9A9B BD 8E 95      [ 6] 3180         jsr     L8E95
   9A9E BD 99 A6      [ 6] 3181         jsr     L99A6
   9AA1 7E 81 BD      [ 3] 3182         jmp     L81BD
   9AA4                    3183 L9AA4:
   9AA4 7F 00 5C      [ 6] 3184         clr     (0x005C)
   9AA7 86 01         [ 2] 3185         ldaa    #0x01
   9AA9 97 79         [ 3] 3186         staa    (0x0079)
   9AAB C6 FD         [ 2] 3187         ldab    #0xFD           ; tape deck STOP
   9AAD BD 86 E7      [ 6] 3188         jsr     L86E7
   9AB0 BD 8E 95      [ 6] 3189         jsr     L8E95
   9AB3 CC 75 30      [ 3] 3190         ldd     #0x7530
   9AB6 DD 1D         [ 4] 3191         std     CDTIMR2
   9AB8                    3192 L9AB8:
   9AB8 BD 9B 19      [ 6] 3193         jsr     L9B19           ; do the random motions if enabled
   9ABB D6 62         [ 3] 3194         ldab    BTNLITES
   9ABD C8 04         [ 2] 3195         eorb    #0x04
   9ABF D7 62         [ 3] 3196         stab    BTNLITES
   9AC1 BD F9 C5      [ 6] 3197         jsr     BUTNLIT 
   9AC4 F6 18 04      [ 4] 3198         ldab    PIA0PRA 
   9AC7 C8 08         [ 2] 3199         eorb    #0x08
   9AC9 F7 18 04      [ 4] 3200         stab    PIA0PRA 
   9ACC 7D 00 5C      [ 6] 3201         tst     (0x005C)
   9ACF 26 12         [ 3] 3202         bne     L9AE3  
   9AD1 BD 8E 95      [ 6] 3203         jsr     L8E95
   9AD4 81 0D         [ 2] 3204         cmpa    #0x0D
   9AD6 27 0B         [ 3] 3205         beq     L9AE3  
   9AD8 C6 32         [ 2] 3206         ldab    #0x32           ; delay 0.5 sec
   9ADA BD 8C 22      [ 6] 3207         jsr     DLYSECSBY100
   9ADD DC 1D         [ 4] 3208         ldd     CDTIMR2
   9ADF 27 02         [ 3] 3209         beq     L9AE3  
   9AE1 20 D5         [ 3] 3210         bra     L9AB8  
   9AE3                    3211 L9AE3:
   9AE3 D6 62         [ 3] 3212         ldab    BTNLITES
   9AE5 C4 FB         [ 2] 3213         andb    #0xFB
   9AE7 D7 62         [ 3] 3214         stab    BTNLITES
   9AE9 BD F9 C5      [ 6] 3215         jsr     BUTNLIT 
   9AEC BD A3 54      [ 6] 3216         jsr     LA354
   9AEF C6 FB         [ 2] 3217         ldab    #0xFB           ; tape deck PLAY
   9AF1 BD 86 E7      [ 6] 3218         jsr     L86E7
   9AF4 7E 85 A4      [ 3] 3219         jmp     L85A4
   9AF7                    3220 L9AF7:
   9AF7 7F 00 75      [ 6] 3221         clr     (0x0075)
   9AFA 7F 00 76      [ 6] 3222         clr     (0x0076)
   9AFD 7F 00 77      [ 6] 3223         clr     (0x0077)
   9B00 7F 00 78      [ 6] 3224         clr     (0x0078)
   9B03 7F 00 25      [ 6] 3225         clr     (0x0025)
   9B06 7F 00 26      [ 6] 3226         clr     (0x0026)
   9B09 7F 00 4E      [ 6] 3227         clr     MOVEENA
   9B0C 7F 00 30      [ 6] 3228         clr     KEYUP           ; clear SCD key states
   9B0F 7F 00 31      [ 6] 3229         clr     KEYDOWN
   9B12 7F 00 32      [ 6] 3230         clr     KEYENTER
   9B15 7F 00 AF      [ 6] 3231         clr     (0x00AF)
   9B18 39            [ 5] 3232         rts
                           3233 
                           3234 ; do the random motions if enabled
   9B19                    3235 L9B19:
   9B19 36            [ 3] 3236         psha
   9B1A 37            [ 3] 3237         pshb
   9B1B 96 4E         [ 3] 3238         ldaa    MOVEENA
   9B1D 27 17         [ 3] 3239         beq     L9B36           ; go to 0401 logic
   9B1F 96 63         [ 3] 3240         ldaa    (0x0063)        ; check countdown timer
   9B21 26 10         [ 3] 3241         bne     L9B33           ; exit
   9B23 7D 00 64      [ 6] 3242         tst     (0x0064)
   9B26 27 09         [ 3] 3243         beq     L9B31           ; go to 0401 logic
   9B28 BD 86 C4      [ 6] 3244         jsr     L86C4           ; Reset boards 1-10
   9B2B BD 9C 51      [ 6] 3245         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9B2E 7F 00 64      [ 6] 3246         clr     (0x0064)
   9B31                    3247 L9B31:
   9B31 20 03         [ 3] 3248         bra     L9B36           ; go to 0401 logic
   9B33                    3249 L9B33:
   9B33 33            [ 4] 3250         pulb
   9B34 32            [ 4] 3251         pula
   9B35 39            [ 5] 3252         rts
                           3253 
                           3254 ; end up here immediately if:
                           3255 ; 0x004E == 00 or
                           3256 ; 0x0063, 0x0064 == 0 or
                           3257 ; 
                           3258 ; do subroutines based on bits 0-4 of 0x0401?
   9B36                    3259 L9B36:
   9B36 B6 04 01      [ 4] 3260         ldaa    RNDENA1
   9B39 84 01         [ 2] 3261         anda    #0x01
   9B3B 27 03         [ 3] 3262         beq     L9B40  
   9B3D BD 9B 6B      [ 6] 3263         jsr     L9B6B           ; bit 0 routine
   9B40                    3264 L9B40:
   9B40 B6 04 01      [ 4] 3265         ldaa    RNDENA1
   9B43 84 02         [ 2] 3266         anda    #0x02
   9B45 27 03         [ 3] 3267         beq     L9B4A  
   9B47 BD 9B 99      [ 6] 3268         jsr     L9B99           ; bit 1 routine
   9B4A                    3269 L9B4A:
   9B4A B6 04 01      [ 4] 3270         ldaa    RNDENA1
   9B4D 84 04         [ 2] 3271         anda    #0x04
   9B4F 27 03         [ 3] 3272         beq     L9B54  
   9B51 BD 9B C7      [ 6] 3273         jsr     L9BC7           ; bit 2 routine
   9B54                    3274 L9B54:
   9B54 B6 04 01      [ 4] 3275         ldaa    RNDENA1
   9B57 84 08         [ 2] 3276         anda    #0x08
   9B59 27 03         [ 3] 3277         beq     L9B5E  
   9B5B BD 9B F5      [ 6] 3278         jsr     L9BF5           ; bit 3 routine
   9B5E                    3279 L9B5E:
   9B5E B6 04 01      [ 4] 3280         ldaa    RNDENA1
   9B61 84 10         [ 2] 3281         anda    #0x10
   9B63 27 03         [ 3] 3282         beq     L9B68  
   9B65 BD 9C 23      [ 6] 3283         jsr     L9C23           ; bit 4 routine
   9B68                    3284 L9B68:
   9B68 33            [ 4] 3285         pulb
   9B69 32            [ 4] 3286         pula
   9B6A 39            [ 5] 3287         rts
                           3288 
                           3289 ; bit 0 routine
   9B6B                    3290 L9B6B:
   9B6B 18 3C         [ 5] 3291         pshy
   9B6D 18 DE 65      [ 5] 3292         ldy     (0x0065)
   9B70 18 A6 00      [ 5] 3293         ldaa    0,Y     
   9B73 81 FF         [ 2] 3294         cmpa    #0xFF
   9B75 27 14         [ 3] 3295         beq     L9B8B  
   9B77 91 70         [ 3] 3296         cmpa    OFFCNT1
   9B79 25 0D         [ 3] 3297         bcs     L9B88  
   9B7B 18 08         [ 4] 3298         iny
   9B7D 18 A6 00      [ 5] 3299         ldaa    0,Y     
   9B80 B7 10 80      [ 4] 3300         staa    (0x1080)        ; do some stuff to board 1
   9B83 18 08         [ 4] 3301         iny
   9B85 18 DF 65      [ 5] 3302         sty     (0x0065)
   9B88                    3303 L9B88:
   9B88 18 38         [ 6] 3304         puly
   9B8A 39            [ 5] 3305         rts
   9B8B                    3306 L9B8B:
   9B8B 18 CE B2 EB   [ 4] 3307         ldy     #LB2EB
   9B8F 18 DF 65      [ 5] 3308         sty     (0x0065)
   9B92 86 FA         [ 2] 3309         ldaa    #0xFA
   9B94 97 70         [ 3] 3310         staa    OFFCNT1
   9B96 7E 9B 88      [ 3] 3311         jmp     L9B88
                           3312 
                           3313 ; bit 1 routine
   9B99                    3314 L9B99:
   9B99 18 3C         [ 5] 3315         pshy
   9B9B 18 DE 67      [ 5] 3316         ldy     (0x0067)
   9B9E 18 A6 00      [ 5] 3317         ldaa    0,Y     
   9BA1 81 FF         [ 2] 3318         cmpa    #0xFF
   9BA3 27 14         [ 3] 3319         beq     L9BB9  
   9BA5 91 71         [ 3] 3320         cmpa    OFFCNT2
   9BA7 25 0D         [ 3] 3321         bcs     L9BB6  
   9BA9 18 08         [ 4] 3322         iny
   9BAB 18 A6 00      [ 5] 3323         ldaa    0,Y     
   9BAE B7 10 84      [ 4] 3324         staa    (0x1084)        ; do some stuff to board 2
   9BB1 18 08         [ 4] 3325         iny
   9BB3 18 DF 67      [ 5] 3326         sty     (0x0067)
   9BB6                    3327 L9BB6:
   9BB6 18 38         [ 6] 3328         puly
   9BB8 39            [ 5] 3329         rts
   9BB9                    3330 L9BB9:
   9BB9 18 CE B3 BD   [ 4] 3331         ldy     #LB3BD
   9BBD 18 DF 67      [ 5] 3332         sty     (0x0067)
   9BC0 86 E6         [ 2] 3333         ldaa    #0xE6
   9BC2 97 71         [ 3] 3334         staa    OFFCNT2
   9BC4 7E 9B B6      [ 3] 3335         jmp     L9BB6
                           3336 
                           3337 ; bit 2 routine
   9BC7                    3338 L9BC7:
   9BC7 18 3C         [ 5] 3339         pshy
   9BC9 18 DE 69      [ 5] 3340         ldy     (0x0069)
   9BCC 18 A6 00      [ 5] 3341         ldaa    0,Y     
   9BCF 81 FF         [ 2] 3342         cmpa    #0xFF
   9BD1 27 14         [ 3] 3343         beq     L9BE7  
   9BD3 91 72         [ 3] 3344         cmpa    OFFCNT3
   9BD5 25 0D         [ 3] 3345         bcs     L9BE4  
   9BD7 18 08         [ 4] 3346         iny
   9BD9 18 A6 00      [ 5] 3347         ldaa    0,Y     
   9BDC B7 10 88      [ 4] 3348         staa    (0x1088)        ; do some stuff to board 3
   9BDF 18 08         [ 4] 3349         iny
   9BE1 18 DF 69      [ 5] 3350         sty     (0x0069)
   9BE4                    3351 L9BE4:
   9BE4 18 38         [ 6] 3352         puly
   9BE6 39            [ 5] 3353         rts
   9BE7                    3354 L9BE7:
   9BE7 18 CE B5 31   [ 4] 3355         ldy     #LB531
   9BEB 18 DF 69      [ 5] 3356         sty     (0x0069)
   9BEE 86 D2         [ 2] 3357         ldaa    #0xD2
   9BF0 97 72         [ 3] 3358         staa    OFFCNT3
   9BF2 7E 9B E4      [ 3] 3359         jmp     L9BE4
                           3360 
                           3361 ; bit 3 routine
   9BF5                    3362 L9BF5:
   9BF5 18 3C         [ 5] 3363         pshy
   9BF7 18 DE 6B      [ 5] 3364         ldy     (0x006B)
   9BFA 18 A6 00      [ 5] 3365         ldaa    0,Y     
   9BFD 81 FF         [ 2] 3366         cmpa    #0xFF
   9BFF 27 14         [ 3] 3367         beq     L9C15  
   9C01 91 73         [ 3] 3368         cmpa    OFFCNT4
   9C03 25 0D         [ 3] 3369         bcs     L9C12  
   9C05 18 08         [ 4] 3370         iny
   9C07 18 A6 00      [ 5] 3371         ldaa    0,Y     
   9C0A B7 10 8C      [ 4] 3372         staa    (0x108C)        ; do some stuff to board 4
   9C0D 18 08         [ 4] 3373         iny
   9C0F 18 DF 6B      [ 5] 3374         sty     (0x006B)
   9C12                    3375 L9C12:
   9C12 18 38         [ 6] 3376         puly
   9C14 39            [ 5] 3377         rts
   9C15                    3378 L9C15:
   9C15 18 CE B4 75   [ 4] 3379         ldy     #LB475
   9C19 18 DF 6B      [ 5] 3380         sty     (0x006B)
   9C1C 86 BE         [ 2] 3381         ldaa    #0xBE
   9C1E 97 73         [ 3] 3382         staa    OFFCNT4
   9C20 7E 9C 12      [ 3] 3383         jmp     L9C12
                           3384 
                           3385 ; bit 4 routine
   9C23                    3386 L9C23:
   9C23 18 3C         [ 5] 3387         pshy
   9C25 18 DE 6D      [ 5] 3388         ldy     (0x006D)
   9C28 18 A6 00      [ 5] 3389         ldaa    0,Y     
   9C2B 81 FF         [ 2] 3390         cmpa    #0xFF
   9C2D 27 14         [ 3] 3391         beq     L9C43  
   9C2F 91 74         [ 3] 3392         cmpa    OFFCNT5
   9C31 25 0D         [ 3] 3393         bcs     L9C40  
   9C33 18 08         [ 4] 3394         iny
   9C35 18 A6 00      [ 5] 3395         ldaa    0,Y     
   9C38 B7 10 90      [ 4] 3396         staa    (0x1090)        ; do some stuff to board 5
   9C3B 18 08         [ 4] 3397         iny
   9C3D 18 DF 6D      [ 5] 3398         sty     (0x006D)
   9C40                    3399 L9C40:
   9C40 18 38         [ 6] 3400         puly
   9C42 39            [ 5] 3401         rts
   9C43                    3402 L9C43:
   9C43 18 CE B5 C3   [ 4] 3403         ldy     #LB5C3
   9C47 18 DF 6D      [ 5] 3404         sty     (0x006D)
   9C4A 86 AA         [ 2] 3405         ldaa    #0xAA
   9C4C 97 74         [ 3] 3406         staa    OFFCNT5
   9C4E 7E 9C 40      [ 3] 3407         jmp     L9C40
                           3408 
                           3409 ; Reset offset counters to initial values
   9C51                    3410 L9C51:
   9C51 86 FA         [ 2] 3411         ldaa    #0xFA
   9C53 97 70         [ 3] 3412         staa    OFFCNT1
   9C55 86 E6         [ 2] 3413         ldaa    #0xE6
   9C57 97 71         [ 3] 3414         staa    OFFCNT2
   9C59 86 D2         [ 2] 3415         ldaa    #0xD2
   9C5B 97 72         [ 3] 3416         staa    OFFCNT3
   9C5D 86 BE         [ 2] 3417         ldaa    #0xBE
   9C5F 97 73         [ 3] 3418         staa    OFFCNT4
   9C61 86 AA         [ 2] 3419         ldaa    #0xAA
   9C63 97 74         [ 3] 3420         staa    OFFCNT5
                           3421 
                           3422         ; int random movement table pointers
   9C65 18 CE B2 EB   [ 4] 3423         ldy     #LB2EB
   9C69 18 DF 65      [ 5] 3424         sty     (0x0065)
   9C6C 18 CE B3 BD   [ 4] 3425         ldy     #LB3BD
   9C70 18 DF 67      [ 5] 3426         sty     (0x0067)
   9C73 18 CE B5 31   [ 4] 3427         ldy     #LB531
   9C77 18 DF 69      [ 5] 3428         sty     (0x0069)
   9C7A 18 CE B4 75   [ 4] 3429         ldy     #LB475
   9C7E 18 DF 6B      [ 5] 3430         sty     (0x006B)
   9C81 18 CE B5 C3   [ 4] 3431         ldy     #LB5C3
   9C85 18 DF 6D      [ 5] 3432         sty     (0x006D)
                           3433 
                           3434         ; clear board 8
   9C88 7F 10 9C      [ 6] 3435         clr     (0x109C)
   9C8B 7F 10 9E      [ 6] 3436         clr     (0x109E)
                           3437 
                           3438         ; if bit 5 of 0401 is set, turn on 3 bits on board 8
   9C8E B6 04 01      [ 4] 3439         ldaa    RNDENA1
   9C91 84 20         [ 2] 3440         anda    #0x20
   9C93 27 08         [ 3] 3441         beq     L9C9D
   9C95 B6 10 9C      [ 4] 3442         ldaa    (0x109C)
   9C98 8A 19         [ 2] 3443         oraa    #0x19
   9C9A B7 10 9C      [ 4] 3444         staa    (0x109C)
                           3445         ; if bit 6 of 0401 is set, turn on 3 bits on board 8
   9C9D                    3446 L9C9D:
   9C9D B6 04 01      [ 4] 3447         ldaa    RNDENA1
   9CA0 84 40         [ 2] 3448         anda    #0x40
   9CA2 27 10         [ 3] 3449         beq     L9CB4  
   9CA4 B6 10 9C      [ 4] 3450         ldaa    (0x109C)
   9CA7 8A 44         [ 2] 3451         oraa    #0x44
   9CA9 B7 10 9C      [ 4] 3452         staa    (0x109C)
   9CAC B6 10 9E      [ 4] 3453         ldaa    (0x109E)
   9CAF 8A 40         [ 2] 3454         oraa    #0x40
   9CB1 B7 10 9E      [ 4] 3455         staa    (0x109E)
                           3456         ; if bit 7 of 0401 is set, turn on 3 bits on board 8
   9CB4                    3457 L9CB4:
   9CB4 B6 04 01      [ 4] 3458         ldaa    RNDENA1
   9CB7 84 80         [ 2] 3459         anda    #0x80
   9CB9 27 08         [ 3] 3460         beq     L9CC3  
   9CBB B6 10 9C      [ 4] 3461         ldaa    (0x109C)
   9CBE 8A A2         [ 2] 3462         oraa    #0xA2
   9CC0 B7 10 9C      [ 4] 3463         staa    (0x109C)
                           3464 
   9CC3                    3465 L9CC3:
                           3466         ; if bit 0 of 042B is set, turn on 1 bit on board 7
   9CC3 B6 04 2B      [ 4] 3467         ldaa    RNDENA2
   9CC6 84 01         [ 2] 3468         anda    #0x01
   9CC8 27 08         [ 3] 3469         beq     L9CD2  
   9CCA B6 10 9A      [ 4] 3470         ldaa    (0x109A)
   9CCD 8A 80         [ 2] 3471         oraa    #0x80
   9CCF B7 10 9A      [ 4] 3472         staa    (0x109A)
   9CD2                    3473 L9CD2:
                           3474         ; if bit 1 of 042B is set, turn on 1 bit on board 8
   9CD2 B6 04 2B      [ 4] 3475         ldaa    RNDENA2
   9CD5 84 02         [ 2] 3476         anda    #0x02
   9CD7 27 08         [ 3] 3477         beq     L9CE1  
   9CD9 B6 10 9E      [ 4] 3478         ldaa    (0x109E)
   9CDC 8A 04         [ 2] 3479         oraa    #0x04
   9CDE B7 10 9E      [ 4] 3480         staa    (0x109E)
   9CE1                    3481 L9CE1:
                           3482         ; if bit 2 of 042B is set, turn on 1 bit on board 8
   9CE1 B6 04 2B      [ 4] 3483         ldaa    RNDENA2
   9CE4 84 04         [ 2] 3484         anda    #0x04
   9CE6 27 08         [ 3] 3485         beq     L9CF0  
   9CE8 B6 10 9E      [ 4] 3486         ldaa    (0x109E)
   9CEB 8A 08         [ 2] 3487         oraa    #0x08
   9CED B7 10 9E      [ 4] 3488         staa    (0x109E)
   9CF0                    3489 L9CF0:
   9CF0 39            [ 5] 3490         rts
                           3491 
                           3492 ; Display Credits
   9CF1                    3493 L9CF1:
   9CF1 BD 8D E4      [ 6] 3494         jsr     LCDMSG1 
   9CF4 20 20 20 50 72 6F  3495         .ascis  '   Program by   '
        67 72 61 6D 20 62
        79 20 20 A0
                           3496 
   9D04 BD 8D DD      [ 6] 3497         jsr     LCDMSG2 
   9D07 44 61 76 69 64 20  3498         .ascis  'David  Philipsen'
        20 50 68 69 6C 69
        70 73 65 EE
                           3499 
   9D17 39            [ 5] 3500         rts
                           3501 
   9D18                    3502 L9D18:
   9D18 97 49         [ 3] 3503         staa    SYNCCMD
   9D1A 7F 00 B8      [ 6] 3504         clr     (0x00B8)
   9D1D BD 8D 03      [ 6] 3505         jsr     L8D03
   9D20 86 2A         [ 2] 3506         ldaa    #0x2A           ;'*'
   9D22 C6 28         [ 2] 3507         ldab    #0x28
   9D24 BD 8D B5      [ 6] 3508         jsr     L8DB5           ; display char here on LCD display
   9D27 CC 0B B8      [ 3] 3509         ldd     #0x0BB8         ; start 30 second timer?
   9D2A DD 1B         [ 4] 3510         std     CDTIMR1
   9D2C                    3511 L9D2C:
   9D2C BD 9B 19      [ 6] 3512         jsr     L9B19           ; do the random motions if enabled
   9D2F 96 49         [ 3] 3513         ldaa    SYNCCMD
   9D31 81 41         [ 2] 3514         cmpa    #0x41
   9D33 27 04         [ 3] 3515         beq     L9D39  
   9D35 81 4B         [ 2] 3516         cmpa    #0x4B
   9D37 26 04         [ 3] 3517         bne     L9D3D  
   9D39                    3518 L9D39:
   9D39 C6 01         [ 2] 3519         ldab    #0x01
   9D3B D7 B8         [ 3] 3520         stab    (0x00B8)
   9D3D                    3521 L9D3D:
   9D3D 81 41         [ 2] 3522         cmpa    #0x41
   9D3F 27 04         [ 3] 3523         beq     L9D45  
   9D41 81 4F         [ 2] 3524         cmpa    #0x4F
   9D43 26 07         [ 3] 3525         bne     L9D4C  
   9D45                    3526 L9D45:
   9D45 86 01         [ 2] 3527         ldaa    #0x01
   9D47 B7 02 98      [ 4] 3528         staa    (0x0298)
   9D4A 20 32         [ 3] 3529         bra     L9D7E  
   9D4C                    3530 L9D4C:
   9D4C 81 4B         [ 2] 3531         cmpa    #0x4B
   9D4E 27 04         [ 3] 3532         beq     L9D54  
   9D50 81 50         [ 2] 3533         cmpa    #0x50
   9D52 26 07         [ 3] 3534         bne     L9D5B  
   9D54                    3535 L9D54:
   9D54 86 02         [ 2] 3536         ldaa    #0x02
   9D56 B7 02 98      [ 4] 3537         staa    (0x0298)
   9D59 20 23         [ 3] 3538         bra     L9D7E  
   9D5B                    3539 L9D5B:
   9D5B 81 4C         [ 2] 3540         cmpa    #0x4C
   9D5D 26 07         [ 3] 3541         bne     L9D66  
   9D5F 86 03         [ 2] 3542         ldaa    #0x03
   9D61 B7 02 98      [ 4] 3543         staa    (0x0298)
   9D64 20 18         [ 3] 3544         bra     L9D7E  
   9D66                    3545 L9D66:
   9D66 81 52         [ 2] 3546         cmpa    #0x52
   9D68 26 07         [ 3] 3547         bne     L9D71  
   9D6A 86 04         [ 2] 3548         ldaa    #0x04
   9D6C B7 02 98      [ 4] 3549         staa    (0x0298)
   9D6F 20 0D         [ 3] 3550         bra     L9D7E  
   9D71                    3551 L9D71:
   9D71 DC 1B         [ 4] 3552         ldd     CDTIMR1
   9D73 26 B7         [ 3] 3553         bne     L9D2C  
   9D75 86 23         [ 2] 3554         ldaa    #0x23           ;'#'
   9D77 C6 29         [ 2] 3555         ldab    #0x29
   9D79 BD 8D B5      [ 6] 3556         jsr     L8DB5           ; display char here on LCD display
   9D7C 20 6C         [ 3] 3557         bra     L9DEA  
   9D7E                    3558 L9D7E:
   9D7E 7F 00 49      [ 6] 3559         clr     SYNCCMD
   9D81 86 2A         [ 2] 3560         ldaa    #0x2A           ;'*'
   9D83 C6 29         [ 2] 3561         ldab    #0x29
   9D85 BD 8D B5      [ 6] 3562         jsr     L8DB5           ; display char here on LCD display
   9D88 7F 00 4A      [ 6] 3563         clr     SYNCBYTE
   9D8B CE 02 99      [ 3] 3564         ldx     #0x0299
   9D8E                    3565 L9D8E:
   9D8E BD 9B 19      [ 6] 3566         jsr     L9B19           ; do the random motions if enabled
   9D91 96 4A         [ 3] 3567         ldaa    SYNCBYTE
   9D93 27 F9         [ 3] 3568         beq     L9D8E  
   9D95 7F 00 4A      [ 6] 3569         clr     SYNCBYTE
   9D98 84 3F         [ 2] 3570         anda    #0x3F
   9D9A A7 00         [ 4] 3571         staa    0,X     
   9D9C 08            [ 3] 3572         inx
   9D9D 8C 02 9C      [ 4] 3573         cpx     #0x029C
   9DA0 26 EC         [ 3] 3574         bne     L9D8E  
   9DA2 BD 9D F5      [ 6] 3575         jsr     L9DF5
   9DA5 24 09         [ 3] 3576         bcc     L9DB0  
   9DA7 86 23         [ 2] 3577         ldaa    #0x23           ;'#'
   9DA9 C6 2A         [ 2] 3578         ldab    #0x2A
   9DAB BD 8D B5      [ 6] 3579         jsr     L8DB5           ; display char here on LCD display
   9DAE 20 3A         [ 3] 3580         bra     L9DEA  
   9DB0                    3581 L9DB0:
   9DB0 86 2A         [ 2] 3582         ldaa    #0x2A           ;'*'
   9DB2 C6 2A         [ 2] 3583         ldab    #0x2A
   9DB4 BD 8D B5      [ 6] 3584         jsr     L8DB5           ; display char here on LCD display
   9DB7 B6 02 99      [ 4] 3585         ldaa    (0x0299)
   9DBA 81 39         [ 2] 3586         cmpa    #0x39
   9DBC 26 15         [ 3] 3587         bne     L9DD3  
                           3588 
   9DBE BD 8D DD      [ 6] 3589         jsr     LCDMSG2 
   9DC1 47 65 6E 65 72 69  3590         .ascis  'Generic Showtape'
        63 20 53 68 6F 77
        74 61 70 E5
                           3591 
   9DD1 0C            [ 2] 3592         clc
   9DD2 39            [ 5] 3593         rts
                           3594 
   9DD3                    3595 L9DD3:
   9DD3 B6 02 98      [ 4] 3596         ldaa    (0x0298)
   9DD6 81 03         [ 2] 3597         cmpa    #0x03
   9DD8 27 0E         [ 3] 3598         beq     L9DE8  
   9DDA 81 04         [ 2] 3599         cmpa    #0x04
   9DDC 27 0A         [ 3] 3600         beq     L9DE8  
   9DDE 96 76         [ 3] 3601         ldaa    (0x0076)
   9DE0 26 06         [ 3] 3602         bne     L9DE8  
   9DE2 BD 9E 73      [ 6] 3603         jsr     L9E73
   9DE5 BD 9E CC      [ 6] 3604         jsr     L9ECC
   9DE8                    3605 L9DE8:
   9DE8 0C            [ 2] 3606         clc
   9DE9 39            [ 5] 3607         rts
                           3608 
   9DEA                    3609 L9DEA:
   9DEA FC 04 20      [ 5] 3610         ldd     (0x0420)
   9DED C3 00 01      [ 4] 3611         addd    #0x0001
   9DF0 FD 04 20      [ 5] 3612         std     (0x0420)
   9DF3 0D            [ 2] 3613         sec
   9DF4 39            [ 5] 3614         rts
                           3615 
   9DF5                    3616 L9DF5:
   9DF5 B6 02 99      [ 4] 3617         ldaa    (0x0299)
   9DF8 81 39         [ 2] 3618         cmpa    #0x39
   9DFA 27 6C         [ 3] 3619         beq     L9E68  
   9DFC CE 00 A8      [ 3] 3620         ldx     #0x00A8
   9DFF                    3621 L9DFF:
   9DFF BD 9B 19      [ 6] 3622         jsr     L9B19           ; do the random motions if enabled
   9E02 96 4A         [ 3] 3623         ldaa    SYNCBYTE
   9E04 27 F9         [ 3] 3624         beq     L9DFF  
   9E06 7F 00 4A      [ 6] 3625         clr     SYNCBYTE
   9E09 A7 00         [ 4] 3626         staa    0,X     
   9E0B 08            [ 3] 3627         inx
   9E0C 8C 00 AA      [ 4] 3628         cpx     #0x00AA
   9E0F 26 EE         [ 3] 3629         bne     L9DFF  
   9E11 BD 9E FA      [ 6] 3630         jsr     L9EFA
   9E14 CE 02 99      [ 3] 3631         ldx     #0x0299
   9E17 7F 00 13      [ 6] 3632         clr     TEMP2
   9E1A                    3633 L9E1A:
   9E1A A6 00         [ 4] 3634         ldaa    0,X     
   9E1C 9B 13         [ 3] 3635         adda    TEMP2
   9E1E 97 13         [ 3] 3636         staa    TEMP2
   9E20 08            [ 3] 3637         inx
   9E21 8C 02 9C      [ 4] 3638         cpx     #0x029C
   9E24 26 F4         [ 3] 3639         bne     L9E1A  
   9E26 91 A8         [ 3] 3640         cmpa    (0x00A8)
   9E28 26 47         [ 3] 3641         bne     L9E71  
   9E2A CE 04 02      [ 3] 3642         ldx     #0x0402
   9E2D B6 02 98      [ 4] 3643         ldaa    (0x0298)
   9E30 81 02         [ 2] 3644         cmpa    #0x02
   9E32 26 03         [ 3] 3645         bne     L9E37  
   9E34 CE 04 05      [ 3] 3646         ldx     #0x0405
   9E37                    3647 L9E37:
   9E37 3C            [ 4] 3648         pshx
   9E38 BD AB 56      [ 6] 3649         jsr     LAB56
   9E3B 38            [ 5] 3650         pulx
   9E3C 25 07         [ 3] 3651         bcs     L9E45  
   9E3E 86 03         [ 2] 3652         ldaa    #0x03
   9E40 B7 02 98      [ 4] 3653         staa    (0x0298)
   9E43 20 23         [ 3] 3654         bra     L9E68  
   9E45                    3655 L9E45:
   9E45 B6 02 99      [ 4] 3656         ldaa    (0x0299)
   9E48 A1 00         [ 4] 3657         cmpa    0,X     
   9E4A 25 1E         [ 3] 3658         bcs     L9E6A  
   9E4C 27 02         [ 3] 3659         beq     L9E50  
   9E4E 24 18         [ 3] 3660         bcc     L9E68  
   9E50                    3661 L9E50:
   9E50 08            [ 3] 3662         inx
   9E51 B6 02 9A      [ 4] 3663         ldaa    (0x029A)
   9E54 A1 00         [ 4] 3664         cmpa    0,X     
   9E56 25 12         [ 3] 3665         bcs     L9E6A  
   9E58 27 02         [ 3] 3666         beq     L9E5C  
   9E5A 24 0C         [ 3] 3667         bcc     L9E68  
   9E5C                    3668 L9E5C:
   9E5C 08            [ 3] 3669         inx
   9E5D B6 02 9B      [ 4] 3670         ldaa    (0x029B)
   9E60 A1 00         [ 4] 3671         cmpa    0,X     
   9E62 25 06         [ 3] 3672         bcs     L9E6A  
   9E64 27 02         [ 3] 3673         beq     L9E68  
   9E66 24 00         [ 3] 3674         bcc     L9E68  
   9E68                    3675 L9E68:
   9E68 0C            [ 2] 3676         clc
   9E69 39            [ 5] 3677         rts
                           3678 
   9E6A                    3679 L9E6A:
   9E6A B6 02 98      [ 4] 3680         ldaa    (0x0298)
   9E6D 81 03         [ 2] 3681         cmpa    #0x03
   9E6F 27 F7         [ 3] 3682         beq     L9E68  
   9E71                    3683 L9E71:
   9E71 0D            [ 2] 3684         sec
   9E72 39            [ 5] 3685         rts
                           3686 
   9E73                    3687 L9E73:
   9E73 CE 04 02      [ 3] 3688         ldx     #0x0402
   9E76 B6 02 98      [ 4] 3689         ldaa    (0x0298)
   9E79 81 02         [ 2] 3690         cmpa    #0x02
   9E7B 26 03         [ 3] 3691         bne     L9E80  
   9E7D CE 04 05      [ 3] 3692         ldx     #0x0405
   9E80                    3693 L9E80:
   9E80 B6 02 99      [ 4] 3694         ldaa    (0x0299)
   9E83 A7 00         [ 4] 3695         staa    0,X     
   9E85 08            [ 3] 3696         inx
   9E86 B6 02 9A      [ 4] 3697         ldaa    (0x029A)
   9E89 A7 00         [ 4] 3698         staa    0,X     
   9E8B 08            [ 3] 3699         inx
   9E8C B6 02 9B      [ 4] 3700         ldaa    (0x029B)
   9E8F A7 00         [ 4] 3701         staa    0,X     
   9E91 39            [ 5] 3702         rts
                           3703 
                           3704 ; reset R counts
   9E92                    3705 L9E92:
   9E92 86 30         [ 2] 3706         ldaa    #0x30        
   9E94 B7 04 02      [ 4] 3707         staa    (0x0402)
   9E97 B7 04 03      [ 4] 3708         staa    (0x0403)
   9E9A B7 04 04      [ 4] 3709         staa    (0x0404)
                           3710 
   9E9D BD 8D DD      [ 6] 3711         jsr     LCDMSG2 
   9EA0 52 65 67 20 23 20  3712         .ascis  'Reg # cleared!'
        63 6C 65 61 72 65
        64 A1
                           3713 
   9EAE 39            [ 5] 3714         rts
                           3715 
                           3716 ; reset L counts
   9EAF                    3717 L9EAF:
   9EAF 86 30         [ 2] 3718         ldaa    #0x30
   9EB1 B7 04 05      [ 4] 3719         staa    (0x0405)
   9EB4 B7 04 06      [ 4] 3720         staa    (0x0406)
   9EB7 B7 04 07      [ 4] 3721         staa    (0x0407)
                           3722 
   9EBA BD 8D DD      [ 6] 3723         jsr     LCDMSG2 
   9EBD 4C 69 76 20 23 20  3724         .ascis  'Liv # cleared!'
        63 6C 65 61 72 65
        64 A1
                           3725 
   9ECB 39            [ 5] 3726         rts
                           3727 
                           3728 ; display R and L counts?
   9ECC                    3729 L9ECC:
   9ECC 86 52         [ 2] 3730         ldaa    #0x52           ;'R'
   9ECE C6 2B         [ 2] 3731         ldab    #0x2B
   9ED0 BD 8D B5      [ 6] 3732         jsr     L8DB5           ; display char here on LCD display
   9ED3 86 4C         [ 2] 3733         ldaa    #0x4C           ;'L'
   9ED5 C6 32         [ 2] 3734         ldab    #0x32
   9ED7 BD 8D B5      [ 6] 3735         jsr     L8DB5           ; display char here on LCD display
   9EDA CE 04 02      [ 3] 3736         ldx     #0x0402
   9EDD C6 2C         [ 2] 3737         ldab    #0x2C
   9EDF                    3738 L9EDF:
   9EDF A6 00         [ 4] 3739         ldaa    0,X     
   9EE1 BD 8D B5      [ 6] 3740         jsr     L8DB5           ; display 3 chars here on LCD display
   9EE4 5C            [ 2] 3741         incb
   9EE5 08            [ 3] 3742         inx
   9EE6 8C 04 05      [ 4] 3743         cpx     #0x0405
   9EE9 26 F4         [ 3] 3744         bne     L9EDF  
   9EEB C6 33         [ 2] 3745         ldab    #0x33
   9EED                    3746 L9EED:
   9EED A6 00         [ 4] 3747         ldaa    0,X     
   9EEF BD 8D B5      [ 6] 3748         jsr     L8DB5           ; display 3 chars here on LCD display
   9EF2 5C            [ 2] 3749         incb
   9EF3 08            [ 3] 3750         inx
   9EF4 8C 04 08      [ 4] 3751         cpx     #0x0408
   9EF7 26 F4         [ 3] 3752         bne     L9EED  
   9EF9 39            [ 5] 3753         rts
                           3754 
   9EFA                    3755 L9EFA:
   9EFA 96 A8         [ 3] 3756         ldaa    (0x00A8)
   9EFC BD 9F 0F      [ 6] 3757         jsr     L9F0F
   9EFF 48            [ 2] 3758         asla
   9F00 48            [ 2] 3759         asla
   9F01 48            [ 2] 3760         asla
   9F02 48            [ 2] 3761         asla
   9F03 97 13         [ 3] 3762         staa    TEMP2
   9F05 96 A9         [ 3] 3763         ldaa    (0x00A9)
   9F07 BD 9F 0F      [ 6] 3764         jsr     L9F0F
   9F0A 9B 13         [ 3] 3765         adda    TEMP2
   9F0C 97 A8         [ 3] 3766         staa    (0x00A8)
   9F0E 39            [ 5] 3767         rts
                           3768 
   9F0F                    3769 L9F0F:
   9F0F 81 2F         [ 2] 3770         cmpa    #0x2F
   9F11 24 02         [ 3] 3771         bcc     L9F15  
   9F13 86 30         [ 2] 3772         ldaa    #0x30
   9F15                    3773 L9F15:
   9F15 81 3A         [ 2] 3774         cmpa    #0x3A
   9F17 25 02         [ 3] 3775         bcs     L9F1B  
   9F19 80 07         [ 2] 3776         suba    #0x07
   9F1B                    3777 L9F1B:
   9F1B 80 30         [ 2] 3778         suba    #0x30
   9F1D 39            [ 5] 3779         rts
                           3780 
                           3781 ; different behavior based on serial number
   9F1E                    3782 L9F1E:
   9F1E FC 02 9C      [ 5] 3783         ldd     (0x029C)
   9F21 1A 83 00 01   [ 5] 3784         cpd     #0x0001         ; if 1, password bypass
   9F25 27 0C         [ 3] 3785         beq     L9F33           ;
   9F27 1A 83 03 E8   [ 5] 3786         cpd     #0x03E8         ; 1000
   9F2B 25 20         [ 3] 3787         bcs     L9F4D           ; if > 1000, code
   9F2D 1A 83 04 4B   [ 5] 3788         cpd     #0x044B         ; 1099
   9F31 22 1A         [ 3] 3789         bhi     L9F4D           ; if < 1099, code
                           3790                                 ; else 1 < x < 1000, bypass
                           3791 
   9F33                    3792 L9F33:
   9F33 BD 8D E4      [ 6] 3793         jsr     LCDMSG1 
   9F36 50 61 73 73 77 6F  3794         .ascis  'Password bypass '
        72 64 20 62 79 70
        61 73 73 A0
                           3795 
   9F46 C6 04         [ 2] 3796         ldab    #0x04
   9F48 BD 8C 30      [ 6] 3797         jsr     DLYSECSBY2      ; delay 2 sec
   9F4B 0C            [ 2] 3798         clc
   9F4C 39            [ 5] 3799         rts
                           3800 
   9F4D                    3801 L9F4D:
   9F4D BD 8C F2      [ 6] 3802         jsr     L8CF2
   9F50 BD 8D 03      [ 6] 3803         jsr     L8D03
                           3804 
   9F53 BD 8D E4      [ 6] 3805         jsr     LCDMSG1 
   9F56 43 6F 64 65 BA     3806         .ascis  'Code:'
                           3807 
                           3808 ; Generate a random 5-digit code in 0x0290-0x0294, and display to user
                           3809 
   9F5B CE 02 90      [ 3] 3810         ldx     #0x0290
   9F5E 7F 00 16      [ 6] 3811         clr     TEMP4           ; 0x00
   9F61                    3812 L9F61:
   9F61 86 41         [ 2] 3813         ldaa    #0x41           ; 'A'
   9F63                    3814 L9F63:
   9F63 97 15         [ 3] 3815         staa    TEMP3           ; 0x41
   9F65 BD 8E 95      [ 6] 3816         jsr     L8E95           ; read SCD keys
   9F68 81 0D         [ 2] 3817         cmpa    #0x0D
   9F6A 26 11         [ 3] 3818         bne     L9F7D
   9F6C 96 15         [ 3] 3819         ldaa    TEMP3
   9F6E A7 00         [ 4] 3820         staa    0,X     
   9F70 08            [ 3] 3821         inx
   9F71 BD 8C 98      [ 6] 3822         jsr     L8C98
   9F74 96 16         [ 3] 3823         ldaa    TEMP4
   9F76 4C            [ 2] 3824         inca
   9F77 97 16         [ 3] 3825         staa    TEMP4
   9F79 81 05         [ 2] 3826         cmpa    #0x05
   9F7B 27 09         [ 3] 3827         beq     L9F86  
   9F7D                    3828 L9F7D:
   9F7D 96 15         [ 3] 3829         ldaa    TEMP3
   9F7F 4C            [ 2] 3830         inca
   9F80 81 5B         [ 2] 3831         cmpa    #0x5B           ; '['
   9F82 27 DD         [ 3] 3832         beq     L9F61  
   9F84 20 DD         [ 3] 3833         bra     L9F63  
                           3834 
                           3835 ; Let the user type in a corresponding password to the code
   9F86                    3836 L9F86:
   9F86 BD 8D DD      [ 6] 3837         jsr     LCDMSG2 
   9F89 50 73 77 64 BA     3838         .ascis  'Pswd:'
                           3839 
   9F8E CE 02 88      [ 3] 3840         ldx     #0x0288
   9F91 86 41         [ 2] 3841         ldaa    #0x41           ; 'A'
   9F93 97 16         [ 3] 3842         staa    TEMP4
   9F95 86 C5         [ 2] 3843         ldaa    #0xC5           ; 
   9F97 97 15         [ 3] 3844         staa    TEMP3
   9F99                    3845 L9F99:
   9F99 96 15         [ 3] 3846         ldaa    TEMP3
   9F9B BD 8C 86      [ 6] 3847         jsr     L8C86           ; write byte to LCD
   9F9E 96 16         [ 3] 3848         ldaa    TEMP4
   9FA0 BD 8C 98      [ 6] 3849         jsr     L8C98
   9FA3                    3850 L9FA3:
   9FA3 BD 8E 95      [ 6] 3851         jsr     L8E95
   9FA6 27 FB         [ 3] 3852         beq     L9FA3  
   9FA8 81 0D         [ 2] 3853         cmpa    #0x0D
   9FAA 26 10         [ 3] 3854         bne     L9FBC  
   9FAC 96 16         [ 3] 3855         ldaa    TEMP4
   9FAE A7 00         [ 4] 3856         staa    0,X     
   9FB0 08            [ 3] 3857         inx
   9FB1 96 15         [ 3] 3858         ldaa    TEMP3
   9FB3 4C            [ 2] 3859         inca
   9FB4 97 15         [ 3] 3860         staa    TEMP3
   9FB6 81 CA         [ 2] 3861         cmpa    #0xCA
   9FB8 27 28         [ 3] 3862         beq     L9FE2  
   9FBA 20 DD         [ 3] 3863         bra     L9F99  
   9FBC                    3864 L9FBC:
   9FBC 81 01         [ 2] 3865         cmpa    #0x01
   9FBE 26 0F         [ 3] 3866         bne     L9FCF  
   9FC0 96 16         [ 3] 3867         ldaa    TEMP4
   9FC2 4C            [ 2] 3868         inca
   9FC3 97 16         [ 3] 3869         staa    TEMP4
   9FC5 81 5B         [ 2] 3870         cmpa    #0x5B
   9FC7 26 D0         [ 3] 3871         bne     L9F99  
   9FC9 86 41         [ 2] 3872         ldaa    #0x41
   9FCB 97 16         [ 3] 3873         staa    TEMP4
   9FCD 20 CA         [ 3] 3874         bra     L9F99  
   9FCF                    3875 L9FCF:
   9FCF 81 02         [ 2] 3876         cmpa    #0x02
   9FD1 26 D0         [ 3] 3877         bne     L9FA3  
   9FD3 96 16         [ 3] 3878         ldaa    TEMP4
   9FD5 4A            [ 2] 3879         deca
   9FD6 97 16         [ 3] 3880         staa    TEMP4
   9FD8 81 40         [ 2] 3881         cmpa    #0x40
   9FDA 26 BD         [ 3] 3882         bne     L9F99  
   9FDC 86 5A         [ 2] 3883         ldaa    #0x5A
   9FDE 97 16         [ 3] 3884         staa    TEMP4
   9FE0 20 B7         [ 3] 3885         bra     L9F99  
   9FE2                    3886 L9FE2:
   9FE2 BD A0 01      [ 6] 3887         jsr     LA001           ; validate
   9FE5 25 0F         [ 3] 3888         bcs     L9FF6           ; if bad, jump
   9FE7 86 DB         [ 2] 3889         ldaa    #0xDB
   9FE9 97 AB         [ 3] 3890         staa    (0x00AB)        ; good password
   9FEB FC 04 16      [ 5] 3891         ldd     (0x0416)        ; increment number of good validations counter
   9FEE C3 00 01      [ 4] 3892         addd    #0x0001
   9FF1 FD 04 16      [ 5] 3893         std     (0x0416)
   9FF4 0C            [ 2] 3894         clc
   9FF5 39            [ 5] 3895         rts
                           3896 
   9FF6                    3897 L9FF6:
   9FF6 FC 04 14      [ 5] 3898         ldd     (0x0414)        ; increment number of bad validations counter
   9FF9 C3 00 01      [ 4] 3899         addd    #0x0001
   9FFC FD 04 14      [ 5] 3900         std     (0x0414)
   9FFF 0D            [ 2] 3901         sec
   A000 39            [ 5] 3902         rts
                           3903 
                           3904 ; Validate password?
   A001                    3905 LA001:
                           3906         ; scramble 5 letters
   A001 B6 02 90      [ 4] 3907         ldaa    (0x0290)        ; 0 -> 1
   A004 B7 02 81      [ 4] 3908         staa    (0x0281)
   A007 B6 02 91      [ 4] 3909         ldaa    (0x0291)        ; 1 -> 3
   A00A B7 02 83      [ 4] 3910         staa    (0x0283)
   A00D B6 02 92      [ 4] 3911         ldaa    (0x0292)        ; 2 -> 4
   A010 B7 02 84      [ 4] 3912         staa    (0x0284)
   A013 B6 02 93      [ 4] 3913         ldaa    (0x0293)        ; 3 -> 0
   A016 B7 02 80      [ 4] 3914         staa    (0x0280)
   A019 B6 02 94      [ 4] 3915         ldaa    (0x0294)        ; 4 -> 2
   A01C B7 02 82      [ 4] 3916         staa    (0x0282)
                           3917         ; transform each letter
   A01F B6 02 80      [ 4] 3918         ldaa    (0x0280)    
   A022 88 13         [ 2] 3919         eora    #0x13
   A024 8B 03         [ 2] 3920         adda    #0x03
   A026 B7 02 80      [ 4] 3921         staa    (0x0280)
   A029 B6 02 81      [ 4] 3922         ldaa    (0x0281)
   A02C 88 04         [ 2] 3923         eora    #0x04
   A02E 8B 12         [ 2] 3924         adda    #0x12
   A030 B7 02 81      [ 4] 3925         staa    (0x0281)
   A033 B6 02 82      [ 4] 3926         ldaa    (0x0282)
   A036 88 06         [ 2] 3927         eora    #0x06
   A038 8B 04         [ 2] 3928         adda    #0x04
   A03A B7 02 82      [ 4] 3929         staa    (0x0282)
   A03D B6 02 83      [ 4] 3930         ldaa    (0x0283)
   A040 88 11         [ 2] 3931         eora    #0x11
   A042 8B 07         [ 2] 3932         adda    #0x07
   A044 B7 02 83      [ 4] 3933         staa    (0x0283)
   A047 B6 02 84      [ 4] 3934         ldaa    (0x0284)
   A04A 88 01         [ 2] 3935         eora    #0x01
   A04C 8B 10         [ 2] 3936         adda    #0x10
   A04E B7 02 84      [ 4] 3937         staa    (0x0284)
                           3938         ; keep them modulo 26 (A-Z)
   A051 BD A0 AF      [ 6] 3939         jsr     LA0AF
                           3940         ; put some of the original bits into 0x0015/0x0016
   A054 B6 02 94      [ 4] 3941         ldaa    (0x0294)
   A057 84 17         [ 2] 3942         anda    #0x17
   A059 97 15         [ 3] 3943         staa    TEMP3
   A05B B6 02 90      [ 4] 3944         ldaa    (0x0290)
   A05E 84 17         [ 2] 3945         anda    #0x17
   A060 97 16         [ 3] 3946         staa    TEMP4
                           3947         ; do some eoring with these bits
   A062 CE 02 80      [ 3] 3948         ldx     #0x0280
   A065                    3949 LA065:
   A065 A6 00         [ 4] 3950         ldaa    0,X
   A067 98 15         [ 3] 3951         eora    TEMP3
   A069 98 16         [ 3] 3952         eora    TEMP4
   A06B A7 00         [ 4] 3953         staa    0,X
   A06D 08            [ 3] 3954         inx
   A06E 8C 02 85      [ 4] 3955         cpx     #0x0285
   A071 26 F2         [ 3] 3956         bne     LA065
                           3957         ; keep them modulo 26 (A-Z)
   A073 BD A0 AF      [ 6] 3958         jsr     LA0AF
                           3959         ; compare them to code in 0x0288-0x028C
   A076 CE 02 80      [ 3] 3960         ldx     #0x0280
   A079 18 CE 02 88   [ 4] 3961         ldy     #0x0288
   A07D                    3962 LA07D:
   A07D A6 00         [ 4] 3963         ldaa    0,X     
   A07F 18 A1 00      [ 5] 3964         cmpa    0,Y     
   A082 26 0A         [ 3] 3965         bne     LA08E  
   A084 08            [ 3] 3966         inx
   A085 18 08         [ 4] 3967         iny
   A087 8C 02 85      [ 4] 3968         cpx     #0x0285
   A08A 26 F1         [ 3] 3969         bne     LA07D  
   A08C 0C            [ 2] 3970         clc                     ; carry clear if good
   A08D 39            [ 5] 3971         rts
                           3972 
   A08E                    3973 LA08E:
   A08E 0D            [ 2] 3974         sec                     ; carry set if bad
   A08F 39            [ 5] 3975         rts
                           3976 
                           3977 ; trivial password validation - not used??
   A090                    3978 LA090:
   A090 59 41 44 44 41     3979         .ascii  'YADDA'
                           3980 
   A095 CE 02 88      [ 3] 3981         ldx     #0x0288
   A098 18 CE A0 90   [ 4] 3982         ldy     #LA090
   A09C                    3983 LA09C:
   A09C A6 00         [ 4] 3984         ldaa    0,X
   A09E 18 A1 00      [ 5] 3985         cmpa    0,Y
   A0A1 26 0A         [ 3] 3986         bne     LA0AD
   A0A3 08            [ 3] 3987         inx
   A0A4 18 08         [ 4] 3988         iny
   A0A6 8C 02 8D      [ 4] 3989         cpx     #0x028D
   A0A9 26 F1         [ 3] 3990         bne     LA09C
   A0AB 0C            [ 2] 3991         clc
   A0AC 39            [ 5] 3992         rts
   A0AD                    3993 LA0AD:
   A0AD 0D            [ 2] 3994         sec
   A0AE 39            [ 5] 3995         rts
                           3996 
                           3997 ; keep the password modulo 26, each letter in range 'A-Z'
   A0AF                    3998 LA0AF:
   A0AF CE 02 80      [ 3] 3999         ldx     #0x0280
   A0B2                    4000 LA0B2:
   A0B2 A6 00         [ 4] 4001         ldaa    0,X
   A0B4 81 5B         [ 2] 4002         cmpa    #0x5B
   A0B6 25 06         [ 3] 4003         bcs     LA0BE
   A0B8 80 1A         [ 2] 4004         suba    #0x1A
   A0BA A7 00         [ 4] 4005         staa    0,X
   A0BC 20 08         [ 3] 4006         bra     LA0C6
   A0BE                    4007 LA0BE:
   A0BE 81 41         [ 2] 4008         cmpa    #0x41
   A0C0 24 04         [ 3] 4009         bcc     LA0C6
   A0C2 8B 1A         [ 2] 4010         adda    #0x1A
   A0C4 A7 00         [ 4] 4011         staa    0,X
   A0C6                    4012 LA0C6:
   A0C6 08            [ 3] 4013         inx
   A0C7 8C 02 85      [ 4] 4014         cpx     #0x0285
   A0CA 26 E6         [ 3] 4015         bne     LA0B2  
   A0CC 39            [ 5] 4016         rts
                           4017 
   A0CD BD 8C F2      [ 6] 4018         jsr     L8CF2
                           4019 
   A0D0 BD 8D DD      [ 6] 4020         jsr     LCDMSG2 
   A0D3 46 61 69 6C 65 64  4021         .ascis  'Failed!         '
        21 20 20 20 20 20
        20 20 20 A0
                           4022 
   A0E3 C6 02         [ 2] 4023         ldab    #0x02
   A0E5 BD 8C 30      [ 6] 4024         jsr     DLYSECSBY2      ; delay 1 sec
   A0E8 39            [ 5] 4025         rts
                           4026 
   A0E9                    4027 LA0E9:
   A0E9 C6 01         [ 2] 4028         ldab    #0x01
   A0EB BD 8C 30      [ 6] 4029         jsr     DLYSECSBY2      ; delay 0.5 sec
   A0EE 7F 00 4E      [ 6] 4030         clr     MOVEENA
   A0F1 C6 D3         [ 2] 4031         ldab    #0xD3
   A0F3 BD 87 48      [ 6] 4032         jsr     L8748   
   A0F6 BD 87 AE      [ 6] 4033         jsr     L87AE
   A0F9 BD 8C E9      [ 6] 4034         jsr     L8CE9
                           4035 
   A0FC BD 8D E4      [ 6] 4036         jsr     LCDMSG1 
   A0FF 20 20 20 56 43 52  4037         .ascis  '   VCR adjust'
        20 61 64 6A 75 73
        F4
                           4038 
   A10C BD 8D DD      [ 6] 4039         jsr     LCDMSG2 
   A10F 55 50 20 74 6F 20  4040         .ascis  'UP to clear bits'
        63 6C 65 61 72 20
        62 69 74 F3
                           4041 
   A11F 5F            [ 2] 4042         clrb
   A120 D7 62         [ 3] 4043         stab    BTNLITES
   A122 BD F9 C5      [ 6] 4044         jsr     BUTNLIT 
   A125 B6 18 04      [ 4] 4045         ldaa    PIA0PRA 
   A128 84 BF         [ 2] 4046         anda    #0xBF
   A12A B7 18 04      [ 4] 4047         staa    PIA0PRA 
   A12D BD 8E 95      [ 6] 4048         jsr     L8E95
   A130 7F 00 48      [ 6] 4049         clr     SYNCCNT
   A133 7F 00 49      [ 6] 4050         clr     SYNCCMD
   A136 BD 86 C4      [ 6] 4051         jsr     L86C4           ; Reset boards 1-10
   A139 86 28         [ 2] 4052         ldaa    #0x28
   A13B 97 63         [ 3] 4053         staa    (0x0063)
   A13D C6 FD         [ 2] 4054         ldab    #0xFD           ; tape deck STOP
   A13F BD 86 E7      [ 6] 4055         jsr     L86E7
   A142 BD A3 2E      [ 6] 4056         jsr     LA32E           ; open curtains
   A145 7C 00 76      [ 6] 4057         inc     (0x0076)
   A148 7F 00 32      [ 6] 4058         clr     KEYENTER
   A14B                    4059 LA14B:
   A14B BD 8E 95      [ 6] 4060         jsr     L8E95
   A14E 81 0D         [ 2] 4061         cmpa    #0x0D
   A150 26 03         [ 3] 4062         bne     LA155  
   A152 7E A1 C4      [ 3] 4063         jmp     LA1C4
   A155                    4064 LA155:
   A155 86 28         [ 2] 4065         ldaa    #0x28
   A157 97 63         [ 3] 4066         staa    (0x0063)
   A159 BD 86 A4      [ 6] 4067         jsr     L86A4
   A15C 25 ED         [ 3] 4068         bcs     LA14B  
   A15E FC 04 1A      [ 5] 4069         ldd     (0x041A)
   A161 C3 00 01      [ 4] 4070         addd    #0x0001
   A164 FD 04 1A      [ 5] 4071         std     (0x041A)
   A167 BD 86 C4      [ 6] 4072         jsr     L86C4           ; Reset boards 1-10
   A16A 7C 00 4E      [ 6] 4073         inc     MOVEENA
   A16D C6 D3         [ 2] 4074         ldab    #0xD3
   A16F BD 87 48      [ 6] 4075         jsr     L8748   
   A172 BD 87 AE      [ 6] 4076         jsr     L87AE
   A175                    4077 LA175:
   A175 96 49         [ 3] 4078         ldaa    SYNCCMD
   A177 81 43         [ 2] 4079         cmpa    #0x43
   A179 26 06         [ 3] 4080         bne     LA181  
   A17B 7F 00 49      [ 6] 4081         clr     SYNCCMD
   A17E 7F 00 48      [ 6] 4082         clr     SYNCCNT
   A181                    4083 LA181:
   A181 96 48         [ 3] 4084         ldaa    SYNCCNT
   A183 81 C8         [ 2] 4085         cmpa    #0xC8
   A185 25 1F         [ 3] 4086         bcs     LA1A6  
   A187 FC 02 9C      [ 5] 4087         ldd     (0x029C)
   A18A 1A 83 00 01   [ 5] 4088         cpd     #0x0001
   A18E 27 16         [ 3] 4089         beq     LA1A6  
   A190 C6 EF         [ 2] 4090         ldab    #0xEF           ; tape deck EJECT
   A192 BD 86 E7      [ 6] 4091         jsr     L86E7
   A195 BD 86 C4      [ 6] 4092         jsr     L86C4           ; Reset boards 1-10
   A198 7F 00 4E      [ 6] 4093         clr     MOVEENA
   A19B 7F 00 76      [ 6] 4094         clr     (0x0076)
   A19E C6 0A         [ 2] 4095         ldab    #0x0A
   A1A0 BD 8C 30      [ 6] 4096         jsr     DLYSECSBY2      ; delay 5 sec
   A1A3 7E 81 D7      [ 3] 4097         jmp     L81D7
   A1A6                    4098 LA1A6:
   A1A6 BD 8E 95      [ 6] 4099         jsr     L8E95
   A1A9 81 01         [ 2] 4100         cmpa    #0x01
   A1AB 26 10         [ 3] 4101         bne     LA1BD  
   A1AD CE 10 80      [ 3] 4102         ldx     #0x1080
   A1B0 86 34         [ 2] 4103         ldaa    #0x34
   A1B2                    4104 LA1B2:
   A1B2 6F 00         [ 6] 4105         clr     0,X     
   A1B4 A7 01         [ 4] 4106         staa    1,X     
   A1B6 08            [ 3] 4107         inx
   A1B7 08            [ 3] 4108         inx
   A1B8 8C 10 A0      [ 4] 4109         cpx     #0x10A0
   A1BB 25 F5         [ 3] 4110         bcs     LA1B2  
   A1BD                    4111 LA1BD:
   A1BD 81 0D         [ 2] 4112         cmpa    #0x0D
   A1BF 27 03         [ 3] 4113         beq     LA1C4  
   A1C1 7E A1 75      [ 3] 4114         jmp     LA175
   A1C4                    4115 LA1C4:
   A1C4 7F 00 76      [ 6] 4116         clr     (0x0076)
   A1C7 7F 00 4E      [ 6] 4117         clr     MOVEENA
   A1CA C6 DF         [ 2] 4118         ldab    #0xDF
   A1CC BD 87 48      [ 6] 4119         jsr     L8748   
   A1CF BD 87 91      [ 6] 4120         jsr     L8791   
   A1D2 7E 81 D7      [ 3] 4121         jmp     L81D7
                           4122 
                           4123 ; reprogram EEPROM signature if needed
   A1D5                    4124 LA1D5:
   A1D5 86 07         [ 2] 4125         ldaa    #0x07
   A1D7 B7 04 00      [ 4] 4126         staa    (0x0400)
   A1DA CC 0E 09      [ 3] 4127         ldd     #0x0E09
   A1DD 81 65         [ 2] 4128         cmpa    #0x65           ;'e'
   A1DF 26 05         [ 3] 4129         bne     LA1E6
   A1E1 C1 63         [ 2] 4130         cmpb    #0x63           ;'c'
   A1E3 26 01         [ 3] 4131         bne     LA1E6
   A1E5 39            [ 5] 4132         rts
                           4133 
                           4134 ; erase and reprogram EEPROM signature
   A1E6                    4135 LA1E6:
   A1E6 86 0E         [ 2] 4136         ldaa    #0x0E
   A1E8 B7 10 3B      [ 4] 4137         staa    PPROG
   A1EB 86 FF         [ 2] 4138         ldaa    #0xFF
   A1ED B7 0E 00      [ 4] 4139         staa    (0x0E00)
   A1F0 B6 10 3B      [ 4] 4140         ldaa    PPROG  
   A1F3 8A 01         [ 2] 4141         oraa    #0x01
   A1F5 B7 10 3B      [ 4] 4142         staa    PPROG  
   A1F8 CE 1B 58      [ 3] 4143         ldx     #0x1B58         ; 7000
   A1FB                    4144 LA1FB:
   A1FB 09            [ 3] 4145         dex
   A1FC 26 FD         [ 3] 4146         bne     LA1FB  
   A1FE B6 10 3B      [ 4] 4147         ldaa    PPROG  
   A201 84 FE         [ 2] 4148         anda    #0xFE
   A203 B7 10 3B      [ 4] 4149         staa    PPROG  
   A206 CE 0E 00      [ 3] 4150         ldx     #0x0E00
   A209 18 CE A2 26   [ 4] 4151         ldy     #LA226
   A20D                    4152 LA20D:
   A20D C6 02         [ 2] 4153         ldab    #0x02
   A20F F7 10 3B      [ 4] 4154         stab    PPROG  
   A212 18 A6 00      [ 5] 4155         ldaa    0,Y     
   A215 18 08         [ 4] 4156         iny
   A217 A7 00         [ 4] 4157         staa    0,X     
   A219 BD A2 32      [ 6] 4158         jsr     LA232
   A21C 08            [ 3] 4159         inx
   A21D 8C 0E 0C      [ 4] 4160         cpx     #0x0E0C
   A220 26 EB         [ 3] 4161         bne     LA20D  
   A222 7F 10 3B      [ 6] 4162         clr     PPROG  
   A225 39            [ 5] 4163         rts
                           4164 
                           4165 ; data for 0x0E00-0x0E0B EEPROM
   A226                    4166 LA226:
   A226 29 64 2A 21 32 3A  4167         .ascii  ')d*!2::4!ecq'
        3A 34 21 65 63 71
                           4168 
                           4169 ; program EEPROM
   A232                    4170 LA232:
   A232 18 3C         [ 5] 4171         pshy
   A234 C6 03         [ 2] 4172         ldab    #0x03
   A236 F7 10 3B      [ 4] 4173         stab    PPROG           ; start program
   A239 18 CE 1B 58   [ 4] 4174         ldy     #0x1B58
   A23D                    4175 LA23D:
   A23D 18 09         [ 4] 4176         dey
   A23F 26 FC         [ 3] 4177         bne     LA23D  
   A241 C6 02         [ 2] 4178         ldab    #0x02
   A243 F7 10 3B      [ 4] 4179         stab    PPROG           ; stop program
   A246 18 38         [ 6] 4180         puly
   A248 39            [ 5] 4181         rts
                           4182 
   A249                    4183 LA249:
   A249 0F            [ 2] 4184         sei
   A24A CE 00 10      [ 3] 4185         ldx     #0x0010
   A24D                    4186 LA24D:
   A24D 6F 00         [ 6] 4187         clr     0,X     
   A24F 08            [ 3] 4188         inx
   A250 8C 0E 00      [ 4] 4189         cpx     #0x0E00
   A253 26 F8         [ 3] 4190         bne     LA24D  
   A255 BD 9E AF      [ 6] 4191         jsr     L9EAF           ; reset L counts
   A258 BD 9E 92      [ 6] 4192         jsr     L9E92           ; reset R counts
   A25B 7E F8 00      [ 3] 4193         jmp     RESET           ; reset controller
                           4194 
                           4195 ; Compute and store copyright checksum
   A25E                    4196 LA25E:
   A25E 18 CE 80 03   [ 4] 4197         ldy     #CPYRTMSG       ; copyright message
   A262 CE 00 00      [ 3] 4198         ldx     #0x0000
   A265                    4199 LA265:
   A265 18 E6 00      [ 5] 4200         ldab    0,Y
   A268 3A            [ 3] 4201         abx
   A269 18 08         [ 4] 4202         iny
   A26B 18 8C 80 50   [ 5] 4203         cpy     #0x8050
   A26F 26 F4         [ 3] 4204         bne     LA265
   A271 FF 04 0B      [ 5] 4205         stx     CPYRTCS         ; store checksum here
   A274 39            [ 5] 4206         rts
                           4207 
                           4208 ; Erase EEPROM routine
   A275                    4209 LA275:
   A275 0F            [ 2] 4210         sei
   A276 7F 04 0F      [ 6] 4211         clr     ERASEFLG        ; Reset EEPROM Erase flag
   A279 86 0E         [ 2] 4212         ldaa    #0x0E
   A27B B7 10 3B      [ 4] 4213         staa    PPROG           ; ERASE mode!
   A27E 86 FF         [ 2] 4214         ldaa    #0xFF
   A280 B7 0E 20      [ 4] 4215         staa    (0x0E20)        ; save in NVRAM
   A283 B6 10 3B      [ 4] 4216         ldaa    PPROG  
   A286 8A 01         [ 2] 4217         oraa    #0x01
   A288 B7 10 3B      [ 4] 4218         staa    PPROG           ; do the ERASE
   A28B CE 1B 58      [ 3] 4219         ldx     #0x1B58         ; delay a bit
   A28E                    4220 LA28E:
   A28E 09            [ 3] 4221         dex
   A28F 26 FD         [ 3] 4222         bne     LA28E  
   A291 B6 10 3B      [ 4] 4223         ldaa    PPROG  
   A294 84 FE         [ 2] 4224         anda    #0xFE           ; stop erasing
   A296 7F 10 3B      [ 6] 4225         clr     PPROG  
                           4226 
   A299 BD F9 D8      [ 6] 4227         jsr     SERMSGW         ; display "enter serial number"
   A29C 45 6E 74 65 72 20  4228         .ascis  'Enter serial #: '
        73 65 72 69 61 6C
        20 23 3A A0
                           4229 
   A2AC CE 0E 20      [ 3] 4230         ldx     #0x0E20
   A2AF                    4231 LA2AF:
   A2AF BD F9 45      [ 6] 4232         jsr     SERIALR         ; wait for serial data
   A2B2 24 FB         [ 3] 4233         bcc     LA2AF  
                           4234 
   A2B4 BD F9 6F      [ 6] 4235         jsr     SERIALW         ; read serial data
   A2B7 C6 02         [ 2] 4236         ldab    #0x02
   A2B9 F7 10 3B      [ 4] 4237         stab    PPROG           ; protect only 0x0e20-0x0e5f
   A2BC A7 00         [ 4] 4238         staa    0,X         
   A2BE BD A2 32      [ 6] 4239         jsr     LA232           ; program byte
   A2C1 08            [ 3] 4240         inx
   A2C2 8C 0E 24      [ 4] 4241         cpx     #0x0E24
   A2C5 26 E8         [ 3] 4242         bne     LA2AF  
   A2C7 C6 02         [ 2] 4243         ldab    #0x02
   A2C9 F7 10 3B      [ 4] 4244         stab    PPROG  
   A2CC 86 DB         [ 2] 4245         ldaa    #0xDB           ; it's official
   A2CE B7 0E 24      [ 4] 4246         staa    (0x0E24)
   A2D1 BD A2 32      [ 6] 4247         jsr     LA232           ; program byte
   A2D4 7F 10 3B      [ 6] 4248         clr     PPROG  
   A2D7 86 1E         [ 2] 4249         ldaa    #0x1E
   A2D9 B7 10 35      [ 4] 4250         staa    BPROT           ; protect all but 0x0e00-0x0e1f
   A2DC 7E F8 00      [ 3] 4251         jmp     RESET           ; reset controller
                           4252 
   A2DF                    4253 LA2DF:
   A2DF 38            [ 5] 4254         pulx
   A2E0 3C            [ 4] 4255         pshx
   A2E1 8C 80 00      [ 4] 4256         cpx     #0x8000
   A2E4 25 02         [ 3] 4257         bcs     LA2E8           ; if 0x8000 < calling address (should be)
   A2E6 0C            [ 2] 4258         clc
   A2E7 39            [ 5] 4259         rts
                           4260 
   A2E8                    4261 LA2E8:
   A2E8 0D            [ 2] 4262         sec
   A2E9 39            [ 5] 4263         rts
                           4264 
                           4265 ; enter and validate security code via serial
   A2EA                    4266 LA2EA:
   A2EA CE 02 88      [ 3] 4267         ldx     #0x0288
   A2ED C6 03         [ 2] 4268         ldab    #0x03           ; 3 character code
                           4269 
   A2EF                    4270 LA2EF:
   A2EF BD F9 45      [ 6] 4271         jsr     SERIALR         ; check if available
   A2F2 24 FB         [ 3] 4272         bcc     LA2EF  
   A2F4 A7 00         [ 4] 4273         staa    0,X     
   A2F6 08            [ 3] 4274         inx
   A2F7 5A            [ 2] 4275         decb
   A2F8 26 F5         [ 3] 4276         bne     LA2EF  
                           4277 
   A2FA B6 02 88      [ 4] 4278         ldaa    (0x0288)
   A2FD 81 13         [ 2] 4279         cmpa    #0x13           ; 0x13
   A2FF 26 10         [ 3] 4280         bne     LA311  
   A301 B6 02 89      [ 4] 4281         ldaa    (0x0289)
   A304 81 10         [ 2] 4282         cmpa    #0x10           ; 0x10
   A306 26 09         [ 3] 4283         bne     LA311  
   A308 B6 02 8A      [ 4] 4284         ldaa    (0x028A)
   A30B 81 14         [ 2] 4285         cmpa    #0x14           ; 0x14
   A30D 26 02         [ 3] 4286         bne     LA311  
   A30F 0C            [ 2] 4287         clc
   A310 39            [ 5] 4288         rts
                           4289 
   A311                    4290 LA311:
   A311 0D            [ 2] 4291         sec
   A312 39            [ 5] 4292         rts
                           4293 
   A313                    4294 LA313:
   A313 36            [ 3] 4295         psha
   A314 B6 10 92      [ 4] 4296         ldaa    (0x1092)
   A317 8A 01         [ 2] 4297         oraa    #0x01
   A319                    4298 LA319:
   A319 B7 10 92      [ 4] 4299         staa    (0x1092)
   A31C 32            [ 4] 4300         pula
   A31D 39            [ 5] 4301         rts
                           4302 
   A31E                    4303 LA31E:
   A31E 36            [ 3] 4304         psha
   A31F B6 10 92      [ 4] 4305         ldaa    (0x1092)
   A322 84 FE         [ 2] 4306         anda    #0xFE
   A324 20 F3         [ 3] 4307         bra     LA319
                           4308 
   A326                    4309 LA326:
   A326 96 4E         [ 3] 4310         ldaa    MOVEENA
   A328 97 19         [ 3] 4311         staa    (0x0019)
   A32A 7F 00 4E      [ 6] 4312         clr     MOVEENA
   A32D 39            [ 5] 4313         rts
                           4314 
                           4315         ; open curtains
   A32E                    4316 LA32E:
   A32E B6 10 86      [ 4] 4317         ldaa    (0x1086)
   A331 8A 15         [ 2] 4318         oraa    #0x15           ; xxx1x1x1
   A333 B7 10 86      [ 4] 4319         staa    (0x1086)
   A336 C6 01         [ 2] 4320         ldab    #0x01
   A338 BD 8C 30      [ 6] 4321         jsr     DLYSECSBY2      ; delay 0.5 sec
   A33B 84 EA         [ 2] 4322         anda    #0xEA           ; xxx0x0x0
   A33D B7 10 86      [ 4] 4323         staa    (0x1086)
   A340 39            [ 5] 4324         rts
                           4325 
                           4326         ; close curtains
   A341                    4327 LA341:
   A341 B6 10 86      [ 4] 4328         ldaa    (0x1086)
   A344 8A 2A         [ 2] 4329         oraa    #0x2A           ; xx1x1x1x
   A346 B7 10 86      [ 4] 4330         staa    (0x1086)
   A349 C6 01         [ 2] 4331         ldab    #0x01
   A34B BD 8C 30      [ 6] 4332         jsr     DLYSECSBY2      ; delay 0.5 sec
   A34E 84 D5         [ 2] 4333         anda    #0xD5           ; xx0x0x0x
   A350 B7 10 86      [ 4] 4334         staa    (0x1086)
   A353 39            [ 5] 4335         rts
                           4336 
   A354                    4337 LA354:
   A354 F6 18 04      [ 4] 4338         ldab    PIA0PRA 
   A357 CA 08         [ 2] 4339         orab    #0x08
   A359 F7 18 04      [ 4] 4340         stab    PIA0PRA 
   A35C 39            [ 5] 4341         rts
                           4342 
   A35D F6 18 04      [ 4] 4343         ldab    PIA0PRA 
   A360 C4 F7         [ 2] 4344         andb    #0xF7
   A362 F7 18 04      [ 4] 4345         stab    PIA0PRA 
   A365 39            [ 5] 4346         rts
                           4347 
                           4348 ;'$' command goes here?
   A366                    4349 LA366:
   A366 7F 00 4E      [ 6] 4350         clr     MOVEENA
   A369 BD 86 C4      [ 6] 4351         jsr     L86C4           ; Reset boards 1-10
   A36C 7F 04 2A      [ 6] 4352         clr     (0x042A)
                           4353 
   A36F BD F9 D8      [ 6] 4354         jsr     SERMSGW
   A372 45 6E 74 65 72 20  4355         .ascis  'Enter security code:' 
        73 65 63 75 72 69
        74 79 20 63 6F 64
        65 BA
                           4356 
   A386 BD A2 EA      [ 6] 4357         jsr     LA2EA
   A389 24 03         [ 3] 4358         bcc     LA38E
   A38B 7E 83 31      [ 3] 4359         jmp     L8331
                           4360 
   A38E                    4361 LA38E:
   A38E BD F9 D8      [ 6] 4362         jsr     SERMSGW      
   A391 0C 0A 0D 44 61 76  4363         .ascii  "\f\n\rDave's Setup Utility\n\r"
        65 27 73 20 53 65
        74 75 70 20 55 74
        69 6C 69 74 79 0A
        0D
   A3AA 3C 4B 3E 69 6E 67  4364         .ascii  '<K>ing enable\n\r'
        20 65 6E 61 62 6C
        65 0A 0D
   A3B9 3C 43 3E 6C 65 61  4365         .ascii  '<C>lear random\n\r'
        72 20 72 61 6E 64
        6F 6D 0A 0D
   A3C9 3C 35 3E 20 63 68  4366         .ascii  '<5> character random\n\r'
        61 72 61 63 74 65
        72 20 72 61 6E 64
        6F 6D 0A 0D
   A3DF 3C 4C 3E 69 76 65  4367         .ascii  '<L>ive tape number clear\n\r'
        20 74 61 70 65 20
        6E 75 6D 62 65 72
        20 63 6C 65 61 72
        0A 0D
   A3F9 3C 52 3E 65 67 75  4368         .ascii  '<R>egular tape number clear\n\r'
        6C 61 72 20 74 61
        70 65 20 6E 75 6D
        62 65 72 20 63 6C
        65 61 72 0A 0D
   A416 3C 54 3E 65 73 74  4369         .ascii  '<T>est driver boards\n\r'
        20 64 72 69 76 65
        72 20 62 6F 61 72
        64 73 0A 0D
   A42C 3C 42 3E 75 62 20  4370         .ascii  '<B>ub test\n\r'
        74 65 73 74 0A 0D
   A438 3C 44 3E 65 63 6B  4371         .ascii  '<D>eck test (with tape inserted)\n\r'
        20 74 65 73 74 20
        28 77 69 74 68 20
        74 61 70 65 20 69
        6E 73 65 72 74 65
        64 29 0A 0D
   A45A 3C 37 3E 35 25 20  4372         .ascii  '<7>5% adjustment\n\r'
        61 64 6A 75 73 74
        6D 65 6E 74 0A 0D
   A46C 3C 53 3E 68 6F 77  4373         .ascii  '<S>how re-valid tapes\n\r'
        20 72 65 2D 76 61
        6C 69 64 20 74 61
        70 65 73 0A 0D
   A483 3C 4A 3E 75 6D 70  4374         .ascis  '<J>ump to system\n\r'
        20 74 6F 20 73 79
        73 74 65 6D 0A 8D
                           4375 
   A495                    4376 LA495:
   A495 BD F9 45      [ 6] 4377         jsr     SERIALR     
   A498 24 FB         [ 3] 4378         bcc     LA495  
   A49A 81 43         [ 2] 4379         cmpa    #0x43           ;'C'
   A49C 26 09         [ 3] 4380         bne     LA4A7  
   A49E 7F 04 01      [ 6] 4381         clr     RNDENA1         ;clear random
   A4A1 7F 04 2B      [ 6] 4382         clr     RNDENA2
   A4A4 7E A5 14      [ 3] 4383         jmp     LA514
   A4A7                    4384 LA4A7:
   A4A7 81 35         [ 2] 4385         cmpa    #0x35           ;'5'
   A4A9 26 0D         [ 3] 4386         bne     LA4B8  
   A4AB B6 04 01      [ 4] 4387         ldaa    RNDENA1         ;5 character random
   A4AE 84 7F         [ 2] 4388         anda    #0x7F
   A4B0 8A 7F         [ 2] 4389         oraa    #0x7F
   A4B2 B7 04 01      [ 4] 4390         staa    RNDENA1
   A4B5 7E A5 14      [ 3] 4391         jmp     LA514
   A4B8                    4392 LA4B8:
   A4B8 81 4C         [ 2] 4393         cmpa    #0x4C           ;'L'
   A4BA 26 06         [ 3] 4394         bne     LA4C2
   A4BC BD 9E AF      [ 6] 4395         jsr     L9EAF           ; reset Liv counts
   A4BF 7E A5 14      [ 3] 4396         jmp     LA514
   A4C2                    4397 LA4C2:
   A4C2 81 52         [ 2] 4398         cmpa    #0x52           ;'R'
   A4C4 26 06         [ 3] 4399         bne     LA4CC  
   A4C6 BD 9E 92      [ 6] 4400         jsr     L9E92           ; reset Reg counts
   A4C9 7E A5 14      [ 3] 4401         jmp     LA514
   A4CC                    4402 LA4CC:
   A4CC 81 54         [ 2] 4403         cmpa    #0x54           ;'T'
   A4CE 26 06         [ 3] 4404         bne     LA4D6  
   A4D0 BD A5 65      [ 6] 4405         jsr     LA565           ; test driver boards
   A4D3 7E A5 14      [ 3] 4406         jmp     LA514
   A4D6                    4407 LA4D6:
   A4D6 81 42         [ 2] 4408         cmpa    #0x42           ;'B'
   A4D8 26 06         [ 3] 4409         bne     LA4E0  
   A4DA BD A5 26      [ 6] 4410         jsr     LA526           ; bulb test?
   A4DD 7E A5 14      [ 3] 4411         jmp     LA514
   A4E0                    4412 LA4E0:
   A4E0 81 44         [ 2] 4413         cmpa    #0x44           ;'D'
   A4E2 26 06         [ 3] 4414         bne     LA4EA  
   A4E4 BD A5 3C      [ 6] 4415         jsr     LA53C           ; deck test
   A4E7 7E A5 14      [ 3] 4416         jmp     LA514
   A4EA                    4417 LA4EA:
   A4EA 81 37         [ 2] 4418         cmpa    #0x37           ;'7'
   A4EC 26 08         [ 3] 4419         bne     LA4F6  
   A4EE C6 FB         [ 2] 4420         ldab    #0xFB           ; tape deck PLAY
   A4F0 BD 86 E7      [ 6] 4421         jsr     L86E7           ; 5% adjustment
   A4F3 7E A5 14      [ 3] 4422         jmp     LA514
   A4F6                    4423 LA4F6:
   A4F6 81 4A         [ 2] 4424         cmpa    #0x4A           ;'J'
   A4F8 26 03         [ 3] 4425         bne     LA4FD  
   A4FA 7E F8 00      [ 3] 4426         jmp     RESET           ; jump to system (reset)
   A4FD                    4427 LA4FD:
   A4FD 81 4B         [ 2] 4428         cmpa    #0x4B           ;'K'
   A4FF 26 06         [ 3] 4429         bne     LA507  
   A501 7C 04 2A      [ 6] 4430         inc     (0x042A)        ; King enable
   A504 7E A5 14      [ 3] 4431         jmp     LA514
   A507                    4432 LA507:
   A507 81 53         [ 2] 4433         cmpa    #0x53           ;'S'
   A509 26 06         [ 3] 4434         bne     LA511  
   A50B BD AB 7C      [ 6] 4435         jsr     LAB7C           ; show re-valid tapes
   A50E 7E A5 14      [ 3] 4436         jmp     LA514
   A511                    4437 LA511:
   A511 7E A4 95      [ 3] 4438         jmp     LA495
   A514                    4439 LA514:
   A514 86 07         [ 2] 4440         ldaa    #0x07
   A516 BD F9 6F      [ 6] 4441         jsr     SERIALW      
   A519 C6 01         [ 2] 4442         ldab    #0x01
   A51B BD 8C 30      [ 6] 4443         jsr     DLYSECSBY2      ; delay 0.5 sec
   A51E 86 07         [ 2] 4444         ldaa    #0x07
   A520 BD F9 6F      [ 6] 4445         jsr     SERIALW      
   A523 7E A3 8E      [ 3] 4446         jmp     LA38E
                           4447 
                           4448 ; bulb test
   A526                    4449 LA526:
   A526 5F            [ 2] 4450         clrb
   A527 BD F9 C5      [ 6] 4451         jsr     BUTNLIT 
   A52A                    4452 LA52A:
   A52A F6 10 0A      [ 4] 4453         ldab    PORTE
   A52D C8 FF         [ 2] 4454         eorb    #0xFF
   A52F BD F9 C5      [ 6] 4455         jsr     BUTNLIT 
   A532 C1 80         [ 2] 4456         cmpb    #0x80
   A534 26 F4         [ 3] 4457         bne     LA52A  
   A536 C6 02         [ 2] 4458         ldab    #0x02
   A538 BD 8C 30      [ 6] 4459         jsr     DLYSECSBY2      ; delay 1 sec
   A53B 39            [ 5] 4460         rts
                           4461 
                           4462 ; deck test
   A53C                    4463 LA53C:
   A53C C6 FD         [ 2] 4464         ldab    #0xFD           ; tape deck STOP
   A53E BD 86 E7      [ 6] 4465         jsr     L86E7
   A541 C6 06         [ 2] 4466         ldab    #0x06
   A543 BD 8C 30      [ 6] 4467         jsr     DLYSECSBY2      ; delay 3 sec
   A546 C6 FB         [ 2] 4468         ldab    #0xFB           ; tape deck PLAY
   A548 BD 86 E7      [ 6] 4469         jsr     L86E7
   A54B C6 06         [ 2] 4470         ldab    #0x06
   A54D BD 8C 30      [ 6] 4471         jsr     DLYSECSBY2      ; delay 3 sec
   A550 C6 FD         [ 2] 4472         ldab    #0xFD           ; tape deck STOP
   A552 BD 86 E7      [ 6] 4473         jsr     L86E7
   A555 C6 F7         [ 2] 4474         ldab    #0xF7
   A557 BD 86 E7      [ 6] 4475         jsr     L86E7           ; tape deck REWIND
   A55A C6 06         [ 2] 4476         ldab    #0x06
   A55C BD 8C 30      [ 6] 4477         jsr     DLYSECSBY2      ; delay 3 sec
   A55F C6 EF         [ 2] 4478         ldab    #0xEF           ; tape deck EJECT
   A561 BD 86 E7      [ 6] 4479         jsr     L86E7
   A564 39            [ 5] 4480         rts
                           4481 
                           4482 ; test driver boards
   A565                    4483 LA565:
   A565 BD F9 45      [ 6] 4484         jsr     SERIALR     
   A568 24 08         [ 3] 4485         bcc     LA572  
   A56A 81 1B         [ 2] 4486         cmpa    #0x1B
   A56C 26 04         [ 3] 4487         bne     LA572  
   A56E BD 86 C4      [ 6] 4488         jsr     L86C4           ; Reset boards 1-10
   A571 39            [ 5] 4489         rts
   A572                    4490 LA572:
   A572 86 08         [ 2] 4491         ldaa    #0x08
   A574 97 15         [ 3] 4492         staa    TEMP3
   A576 BD 86 C4      [ 6] 4493         jsr     L86C4           ; Reset boards 1-10
   A579 86 01         [ 2] 4494         ldaa    #0x01
   A57B                    4495 LA57B:
   A57B 36            [ 3] 4496         psha
   A57C 16            [ 2] 4497         tab
   A57D BD F9 C5      [ 6] 4498         jsr     BUTNLIT 
   A580 B6 18 04      [ 4] 4499         ldaa    PIA0PRA 
   A583 88 08         [ 2] 4500         eora    #0x08
   A585 B7 18 04      [ 4] 4501         staa    PIA0PRA 
   A588 32            [ 4] 4502         pula
   A589 B7 10 80      [ 4] 4503         staa    (0x1080)
   A58C B7 10 84      [ 4] 4504         staa    (0x1084)
   A58F B7 10 88      [ 4] 4505         staa    (0x1088)
   A592 B7 10 8C      [ 4] 4506         staa    (0x108C)
   A595 B7 10 90      [ 4] 4507         staa    (0x1090)
   A598 B7 10 94      [ 4] 4508         staa    (0x1094)
   A59B B7 10 98      [ 4] 4509         staa    (0x1098)
   A59E B7 10 9C      [ 4] 4510         staa    (0x109C)
   A5A1 C6 14         [ 2] 4511         ldab    #0x14
   A5A3 BD A6 52      [ 6] 4512         jsr     LA652
   A5A6 49            [ 2] 4513         rola
   A5A7 36            [ 3] 4514         psha
   A5A8 D6 15         [ 3] 4515         ldab    TEMP3
   A5AA 5A            [ 2] 4516         decb
   A5AB D7 15         [ 3] 4517         stab    TEMP3
   A5AD BD F9 95      [ 6] 4518         jsr     DIAGDGT         ; write digit to the diag display
   A5B0 37            [ 3] 4519         pshb
   A5B1 C6 27         [ 2] 4520         ldab    #0x27
   A5B3 96 15         [ 3] 4521         ldaa    TEMP3
   A5B5 0C            [ 2] 4522         clc
   A5B6 89 30         [ 2] 4523         adca    #0x30
   A5B8 BD 8D B5      [ 6] 4524         jsr     L8DB5           ; display char here on LCD display
   A5BB 33            [ 4] 4525         pulb
   A5BC 32            [ 4] 4526         pula
   A5BD 5D            [ 2] 4527         tstb
   A5BE 26 BB         [ 3] 4528         bne     LA57B  
   A5C0 86 08         [ 2] 4529         ldaa    #0x08
   A5C2 97 15         [ 3] 4530         staa    TEMP3
   A5C4 BD 86 C4      [ 6] 4531         jsr     L86C4           ; Reset boards 1-10
   A5C7 86 01         [ 2] 4532         ldaa    #0x01
   A5C9                    4533 LA5C9:
   A5C9 B7 10 82      [ 4] 4534         staa    (0x1082)
   A5CC B7 10 86      [ 4] 4535         staa    (0x1086)
   A5CF B7 10 8A      [ 4] 4536         staa    (0x108A)
   A5D2 B7 10 8E      [ 4] 4537         staa    (0x108E)
   A5D5 B7 10 92      [ 4] 4538         staa    (0x1092)
   A5D8 B7 10 96      [ 4] 4539         staa    (0x1096)
   A5DB B7 10 9A      [ 4] 4540         staa    (0x109A)
   A5DE B7 10 9E      [ 4] 4541         staa    (0x109E)
   A5E1 C6 14         [ 2] 4542         ldab    #0x14
   A5E3 BD A6 52      [ 6] 4543         jsr     LA652
   A5E6 49            [ 2] 4544         rola
   A5E7 36            [ 3] 4545         psha
   A5E8 D6 15         [ 3] 4546         ldab    TEMP3
   A5EA 5A            [ 2] 4547         decb
   A5EB D7 15         [ 3] 4548         stab    TEMP3
   A5ED BD F9 95      [ 6] 4549         jsr     DIAGDGT         ; write digit to the diag display
   A5F0 37            [ 3] 4550         pshb
   A5F1 C6 27         [ 2] 4551         ldab    #0x27
   A5F3 96 15         [ 3] 4552         ldaa    TEMP3
   A5F5 0C            [ 2] 4553         clc
   A5F6 89 30         [ 2] 4554         adca    #0x30
   A5F8 BD 8D B5      [ 6] 4555         jsr     L8DB5           ; display char here on LCD display
   A5FB 33            [ 4] 4556         pulb
   A5FC 32            [ 4] 4557         pula
   A5FD 7D 00 15      [ 6] 4558         tst     TEMP3
   A600 26 C7         [ 3] 4559         bne     LA5C9  
   A602 BD 86 C4      [ 6] 4560         jsr     L86C4           ; Reset boards 1-10
   A605 CE 10 80      [ 3] 4561         ldx     #0x1080
   A608 C6 00         [ 2] 4562         ldab    #0x00
   A60A                    4563 LA60A:
   A60A 86 FF         [ 2] 4564         ldaa    #0xFF
   A60C A7 00         [ 4] 4565         staa    0,X
   A60E A7 02         [ 4] 4566         staa    2,X     
   A610 37            [ 3] 4567         pshb
   A611 C6 1E         [ 2] 4568         ldab    #0x1E
   A613 BD A6 52      [ 6] 4569         jsr     LA652
   A616 33            [ 4] 4570         pulb
   A617 86 00         [ 2] 4571         ldaa    #0x00
   A619 A7 00         [ 4] 4572         staa    0,X     
   A61B A7 02         [ 4] 4573         staa    2,X     
   A61D 5C            [ 2] 4574         incb
   A61E 3C            [ 4] 4575         pshx
   A61F BD F9 95      [ 6] 4576         jsr     DIAGDGT         ; write digit to the diag display
   A622 37            [ 3] 4577         pshb
   A623 C6 27         [ 2] 4578         ldab    #0x27
   A625 32            [ 4] 4579         pula
   A626 36            [ 3] 4580         psha
   A627 0C            [ 2] 4581         clc
   A628 89 30         [ 2] 4582         adca    #0x30
   A62A BD 8D B5      [ 6] 4583         jsr     L8DB5           ; display char here on LCD display
   A62D 33            [ 4] 4584         pulb
   A62E 38            [ 5] 4585         pulx
   A62F 08            [ 3] 4586         inx
   A630 08            [ 3] 4587         inx
   A631 08            [ 3] 4588         inx
   A632 08            [ 3] 4589         inx
   A633 8C 10 9D      [ 4] 4590         cpx     #0x109D
   A636 25 D2         [ 3] 4591         bcs     LA60A  
   A638 CE 10 80      [ 3] 4592         ldx     #0x1080
   A63B                    4593 LA63B:
   A63B 86 FF         [ 2] 4594         ldaa    #0xFF
   A63D A7 00         [ 4] 4595         staa    0,X     
   A63F A7 02         [ 4] 4596         staa    2,X     
   A641 08            [ 3] 4597         inx
   A642 08            [ 3] 4598         inx
   A643 08            [ 3] 4599         inx
   A644 08            [ 3] 4600         inx
   A645 8C 10 9D      [ 4] 4601         cpx     #0x109D
   A648 25 F1         [ 3] 4602         bcs     LA63B  
   A64A C6 06         [ 2] 4603         ldab    #0x06
   A64C BD 8C 30      [ 6] 4604         jsr     DLYSECSBY2      ; delay 3 sec
   A64F 7E A5 65      [ 3] 4605         jmp     LA565
   A652                    4606 LA652:
   A652 36            [ 3] 4607         psha
   A653 4F            [ 2] 4608         clra
   A654 DD 23         [ 4] 4609         std     CDTIMR5
   A656                    4610 LA656:
   A656 7D 00 24      [ 6] 4611         tst     CDTIMR5+1
   A659 26 FB         [ 3] 4612         bne     LA656  
   A65B 32            [ 4] 4613         pula
   A65C 39            [ 5] 4614         rts
                           4615 
                           4616 ; Comma-seperated text
   A65D                    4617 LA65D:
   A65D 30 2C 43 68 75 63  4618         .ascii  '0,Chuck,Mouth,'
        6B 2C 4D 6F 75 74
        68 2C
   A66B 31 2C 48 65 61 64  4619         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A677 32 2C 48 65 61 64  4620         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A684 32 2C 48 65 61 64  4621         .ascii  '2,Head up,'
        20 75 70 2C
   A68E 32 2C 45 79 65 73  4622         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A69B 31 2C 45 79 65 6C  4623         .ascii  '1,Eyelids,'
        69 64 73 2C
   A6A5 31 2C 52 69 67 68  4624         .ascii  '1,Right hand,'
        74 20 68 61 6E 64
        2C
   A6B2 32 2C 45 79 65 73  4625         .ascii  '2,Eyes left,'
        20 6C 65 66 74 2C
   A6BE 31 2C 38 2C 48 65  4626         .ascii  '1,8,Helen,Mouth,'
        6C 65 6E 2C 4D 6F
        75 74 68 2C
   A6CE 31 2C 48 65 61 64  4627         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A6DA 32 2C 48 65 61 64  4628         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A6E7 32 2C 48 65 61 64  4629         .ascii  '2,Head up,'
        20 75 70 2C
   A6F1 32 2C 45 79 65 73  4630         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A6FE 31 2C 45 79 65 6C  4631         .ascii  '1,Eyelids,'
        69 64 73 2C
   A708 31 2C 52 69 67 68  4632         .ascii  '1,Right hand,'
        74 20 68 61 6E 64
        2C
   A715 32 2C 45 79 65 73  4633         .ascii  '2,Eyes left,'
        20 6C 65 66 74 2C
   A721 31 2C 36 2C 4D 75  4634         .ascii  '1,6,Munch,Mouth,'
        6E 63 68 2C 4D 6F
        75 74 68 2C
   A731 31 2C 48 65 61 64  4635         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A73D 32 2C 48 65 61 64  4636         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A74A 32 2C 4C 65 66 74  4637         .ascii  '2,Left arm,'
        20 61 72 6D 2C
   A755 32 2C 45 79 65 73  4638         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A762 31 2C 45 79 65 6C  4639         .ascii  '1,Eyelids,'
        69 64 73 2C
   A76C 31 2C 52 69 67 68  4640         .ascii  '1,Right arm,'
        74 20 61 72 6D 2C
   A778 32 2C 45 79 65 73  4641         .ascii  '2,Eyes left,'
        20 6C 65 66 74 2C
   A784 31 2C 32 2C 4A 61  4642         .ascii  '1,2,Jasper,Mouth,'
        73 70 65 72 2C 4D
        6F 75 74 68 2C
   A795 31 2C 48 65 61 64  4643         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A7A1 32 2C 48 65 61 64  4644         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A7AE 32 2C 48 65 61 64  4645         .ascii  '2,Head up,'
        20 75 70 2C
   A7B8 32 2C 45 79 65 73  4646         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A7C5 31 2C 45 79 65 6C  4647         .ascii  '1,Eyelids,'
        69 64 73 2C
   A7CF 31 2C 48 61 6E 64  4648         .ascii  '1,Hands,'
        73 2C
   A7D7 32 2C 45 79 65 73  4649         .ascii  '2,Eyes left,'
        20 6C 65 66 74 2C
   A7E3 31 2C 34 2C 50 61  4650         .ascii  '1,4,Pasqually,Mouth-Mustache,'
        73 71 75 61 6C 6C
        79 2C 4D 6F 75 74
        68 2D 4D 75 73 74
        61 63 68 65 2C
   A800 31 2C 48 65 61 64  4651         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A80C 32 2C 48 65 61 64  4652         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A819 32 2C 4C 65 66 74  4653         .ascii  '2,Left arm,'
        20 61 72 6D 2C
   A824 32 2C 45 79 65 73  4654         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A831 31 2C 45 79 65 6C  4655         .ascii  '1,Eyelids,'
        69 64 73 2C
   A83B 31 2C 52 69 67 68  4656         .ascii  '1,Right arm,'
        74 20 61 72 6D 2C
   A847 32 2C 45 79 65 73  4657         .ascii  '2,Eyes left,1,'
        20 6C 65 66 74 2C
        31 2C
                           4658 
   A855                    4659 LA855:
   A855 3C            [ 4] 4660         pshx
   A856 BD 86 C4      [ 6] 4661         jsr     L86C4           ; Reset boards 1-10
   A859 CE 10 80      [ 3] 4662         ldx     #0x1080
   A85C 86 20         [ 2] 4663         ldaa    #0x20
   A85E A7 00         [ 4] 4664         staa    0,X
   A860 A7 04         [ 4] 4665         staa    4,X
   A862 A7 08         [ 4] 4666         staa    8,X
   A864 A7 0C         [ 4] 4667         staa    12,X
   A866 A7 10         [ 4] 4668         staa    16,X
   A868 38            [ 5] 4669         pulx
   A869 39            [ 5] 4670         rts
                           4671 
   A86A                    4672 LA86A:
   A86A BD A3 2E      [ 6] 4673         jsr     LA32E           ; open curtains
                           4674 
   A86D BD 8D E4      [ 6] 4675         jsr     LCDMSG1 
   A870 20 20 20 20 57 61  4676         .ascis  '    Warm-Up  '
        72 6D 2D 55 70 20
        A0
                           4677 
   A87D BD 8D DD      [ 6] 4678         jsr     LCDMSG2 
   A880 43 75 72 74 61 69  4679         .ascis  'Curtains opening'
        6E 73 20 6F 70 65
        6E 69 6E E7
                           4680 
   A890 C6 14         [ 2] 4681         ldab    #0x14
   A892 BD 8C 30      [ 6] 4682         jsr     DLYSECSBY2      ; delay 10 sec
   A895                    4683 LA895:
   A895 BD A8 55      [ 6] 4684         jsr     LA855
   A898 C6 02         [ 2] 4685         ldab    #0x02
   A89A BD 8C 30      [ 6] 4686         jsr     DLYSECSBY2      ; delay 1 sec
   A89D CE A6 5D      [ 3] 4687         ldx     #LA65D
   A8A0 C6 05         [ 2] 4688         ldab    #0x05
   A8A2 D7 12         [ 3] 4689         stab    TEMP1
   A8A4                    4690 LA8A4:
   A8A4 C6 08         [ 2] 4691         ldab    #0x08
   A8A6 D7 13         [ 3] 4692         stab    TEMP2
   A8A8 BD A9 41      [ 6] 4693         jsr     LA941
   A8AB BD A9 4C      [ 6] 4694         jsr     LA94C
   A8AE C6 02         [ 2] 4695         ldab    #0x02
   A8B0 BD 8C 30      [ 6] 4696         jsr     DLYSECSBY2      ; delay 1 sec
   A8B3                    4697 LA8B3:
   A8B3 BD A9 5E      [ 6] 4698         jsr     LA95E
   A8B6 A6 00         [ 4] 4699         ldaa    0,X     
   A8B8 80 30         [ 2] 4700         suba    #0x30
   A8BA 08            [ 3] 4701         inx
   A8BB 08            [ 3] 4702         inx
   A8BC 36            [ 3] 4703         psha
   A8BD 7C 00 4C      [ 6] 4704         inc     SYNCBRD
   A8C0 3C            [ 4] 4705         pshx
   A8C1 BD 88 E5      [ 6] 4706         jsr     L88E5
   A8C4 38            [ 5] 4707         pulx
   A8C5 86 4F         [ 2] 4708         ldaa    #0x4F           ;'O'
   A8C7 C6 0C         [ 2] 4709         ldab    #0x0C
   A8C9 BD 8D B5      [ 6] 4710         jsr     L8DB5           ; display char here on LCD display
   A8CC 86 6E         [ 2] 4711         ldaa    #0x6E           ;'n'
   A8CE C6 0D         [ 2] 4712         ldab    #0x0D
   A8D0 BD 8D B5      [ 6] 4713         jsr     L8DB5           ; display char here on LCD display
   A8D3 CC 20 0E      [ 3] 4714         ldd     #0x200E         ;' '
   A8D6 BD 8D B5      [ 6] 4715         jsr     L8DB5           ; display char here on LCD display
   A8D9 7A 00 4C      [ 6] 4716         dec     SYNCBRD
   A8DC 32            [ 4] 4717         pula
   A8DD 36            [ 3] 4718         psha
   A8DE C6 64         [ 2] 4719         ldab    #0x64
   A8E0 3D            [10] 4720         mul
   A8E1 DD 23         [ 4] 4721         std     CDTIMR5
   A8E3                    4722 LA8E3:
   A8E3 DC 23         [ 4] 4723         ldd     CDTIMR5
   A8E5 26 FC         [ 3] 4724         bne     LA8E3  
   A8E7 BD 8E 95      [ 6] 4725         jsr     L8E95
   A8EA 81 0D         [ 2] 4726         cmpa    #0x0D
   A8EC 26 05         [ 3] 4727         bne     LA8F3  
   A8EE BD A9 75      [ 6] 4728         jsr     LA975           ; Wait for SCD Keypress
   A8F1 20 10         [ 3] 4729         bra     LA903  
   A8F3                    4730 LA8F3:
   A8F3 81 01         [ 2] 4731         cmpa    #0x01
   A8F5 26 04         [ 3] 4732         bne     LA8FB  
   A8F7 32            [ 4] 4733         pula
   A8F8 7E A8 95      [ 3] 4734         jmp     LA895
   A8FB                    4735 LA8FB:
   A8FB 81 02         [ 2] 4736         cmpa    #0x02
   A8FD 26 04         [ 3] 4737         bne     LA903  
   A8FF 32            [ 4] 4738         pula
   A900 7E A9 35      [ 3] 4739         jmp     LA935
   A903                    4740 LA903:
   A903 3C            [ 4] 4741         pshx
   A904 BD 88 E5      [ 6] 4742         jsr     L88E5
   A907 38            [ 5] 4743         pulx
   A908 86 66         [ 2] 4744         ldaa    #0x66           ;'f'
   A90A C6 0D         [ 2] 4745         ldab    #0x0D
   A90C BD 8D B5      [ 6] 4746         jsr     L8DB5           ; display char here on LCD display
   A90F 86 66         [ 2] 4747         ldaa    #0x66           ;'f'
   A911 C6 0E         [ 2] 4748         ldab    #0x0E
   A913 BD 8D B5      [ 6] 4749         jsr     L8DB5           ; display char here on LCD display
   A916 32            [ 4] 4750         pula
   A917 C6 64         [ 2] 4751         ldab    #0x64
   A919 3D            [10] 4752         mul
   A91A DD 23         [ 4] 4753         std     CDTIMR5
   A91C                    4754 LA91C:
   A91C DC 23         [ 4] 4755         ldd     CDTIMR5
   A91E 26 FC         [ 3] 4756         bne     LA91C  
   A920 BD A8 55      [ 6] 4757         jsr     LA855
   A923 7C 00 4B      [ 6] 4758         inc     SYNCCHAN
   A926 96 4B         [ 3] 4759         ldaa    SYNCCHAN
   A928 81 48         [ 2] 4760         cmpa    #0x48
   A92A 25 87         [ 3] 4761         bcs     LA8B3  
   A92C 96 4C         [ 3] 4762         ldaa    SYNCBRD
   A92E 81 34         [ 2] 4763         cmpa    #0x34
   A930 27 03         [ 3] 4764         beq     LA935  
   A932 7E A8 A4      [ 3] 4765         jmp     LA8A4
   A935                    4766 LA935:
   A935 C6 02         [ 2] 4767         ldab    #0x02
   A937 BD 8C 30      [ 6] 4768         jsr     DLYSECSBY2      ; delay 1 sec
   A93A BD 86 C4      [ 6] 4769         jsr     L86C4           ; Reset boards 1-10
   A93D BD A3 41      [ 6] 4770         jsr     LA341           ; close curtains
   A940 39            [ 5] 4771         rts
                           4772 
   A941                    4773 LA941:
   A941 A6 00         [ 4] 4774         ldaa    0,X     
   A943 08            [ 3] 4775         inx
   A944 08            [ 3] 4776         inx
   A945 97 4C         [ 3] 4777         staa    SYNCBRD
   A947 86 40         [ 2] 4778         ldaa    #0x40
   A949 97 4B         [ 3] 4779         staa    SYNCCHAN
   A94B 39            [ 5] 4780         rts
                           4781 
   A94C                    4782 LA94C:
   A94C BD 8C F2      [ 6] 4783         jsr     L8CF2
   A94F                    4784 LA94F:
   A94F A6 00         [ 4] 4785         ldaa    0,X     
   A951 08            [ 3] 4786         inx
   A952 81 2C         [ 2] 4787         cmpa    #0x2C
   A954 27 07         [ 3] 4788         beq     LA95D  
   A956 36            [ 3] 4789         psha
   A957 BD 8E 70      [ 6] 4790         jsr     L8E70
   A95A 32            [ 4] 4791         pula
   A95B 20 F2         [ 3] 4792         bra     LA94F  
   A95D                    4793 LA95D:
   A95D 39            [ 5] 4794         rts
                           4795 
   A95E                    4796 LA95E:
   A95E BD 8D 03      [ 6] 4797         jsr     L8D03
   A961 86 C0         [ 2] 4798         ldaa    #0xC0
   A963 BD 8E 4B      [ 6] 4799         jsr     L8E4B
   A966                    4800 LA966:
   A966 A6 00         [ 4] 4801         ldaa    0,X     
   A968 08            [ 3] 4802         inx
   A969 81 2C         [ 2] 4803         cmpa    #0x2C
   A96B 27 07         [ 3] 4804         beq     LA974  
   A96D 36            [ 3] 4805         psha
   A96E BD 8E 70      [ 6] 4806         jsr     L8E70
   A971 32            [ 4] 4807         pula
   A972 20 F2         [ 3] 4808         bra     LA966  
   A974                    4809 LA974:
   A974 39            [ 5] 4810         rts
                           4811 
                           4812 ; Wait for SCD Keypress
   A975                    4813 LA975:
   A975 BD 8E 95      [ 6] 4814         jsr     L8E95
   A978 4D            [ 2] 4815         tsta
   A979 27 FA         [ 3] 4816         beq     LA975  
   A97B 39            [ 5] 4817         rts
                           4818 
   A97C                    4819 LA97C:
   A97C 7F 00 60      [ 6] 4820         clr     (0x0060)
   A97F FC 02 9C      [ 5] 4821         ldd     (0x029C)
   A982 1A 83 00 01   [ 5] 4822         cpd     #0x0001
   A986 27 0C         [ 3] 4823         beq     LA994  
   A988 1A 83 03 E8   [ 5] 4824         cpd     #0x03E8
   A98C 2D 7D         [ 3] 4825         blt     LAA0B  
   A98E 1A 83 04 4B   [ 5] 4826         cpd     #0x044B
   A992 22 77         [ 3] 4827         bhi     LAA0B  
   A994                    4828 LA994:
   A994 C6 40         [ 2] 4829         ldab    #0x40
   A996 D7 62         [ 3] 4830         stab    BTNLITES
   A998 BD F9 C5      [ 6] 4831         jsr     BUTNLIT 
   A99B C6 64         [ 2] 4832         ldab    #0x64           ; delay 1 sec
   A99D BD 8C 22      [ 6] 4833         jsr     DLYSECSBY100
   A9A0 BD 86 C4      [ 6] 4834         jsr     L86C4           ; Reset boards 1-10
   A9A3 BD 8C E9      [ 6] 4835         jsr     L8CE9
                           4836 
   A9A6 BD 8D E4      [ 6] 4837         jsr     LCDMSG1 
   A9A9 20 20 20 20 20 53  4838         .ascis  '     STUDIO'
        54 55 44 49 CF
                           4839 
   A9B4 BD 8D DD      [ 6] 4840         jsr     LCDMSG2 
   A9B7 70 72 6F 67 72 61  4841         .ascis  'programming mode'
        6D 6D 69 6E 67 20
        6D 6F 64 E5
                           4842 
   A9C7 BD A3 2E      [ 6] 4843         jsr     LA32E           ; open curtains
   A9CA BD 99 9E      [ 6] 4844         jsr     L999E
   A9CD BD 99 B1      [ 6] 4845         jsr     L99B1
   A9D0 CE 20 00      [ 3] 4846         ldx     #0x2000
   A9D3                    4847 LA9D3:
   A9D3 18 CE 00 C0   [ 4] 4848         ldy     #0x00C0
   A9D7                    4849 LA9D7:
   A9D7 18 09         [ 4] 4850         dey
   A9D9 26 0A         [ 3] 4851         bne     LA9E5  
   A9DB BD A9 F4      [ 6] 4852         jsr     LA9F4
   A9DE 96 60         [ 3] 4853         ldaa    (0x0060)
   A9E0 26 29         [ 3] 4854         bne     LAA0B  
   A9E2 CE 20 00      [ 3] 4855         ldx     #0x2000
   A9E5                    4856 LA9E5:
   A9E5 B6 10 A8      [ 4] 4857         ldaa    (0x10A8)
   A9E8 84 01         [ 2] 4858         anda    #0x01
   A9EA 27 EB         [ 3] 4859         beq     LA9D7  
   A9EC B6 10 A9      [ 4] 4860         ldaa    (0x10A9)
   A9EF A7 00         [ 4] 4861         staa    0,X     
   A9F1 08            [ 3] 4862         inx
   A9F2 20 DF         [ 3] 4863         bra     LA9D3
                           4864 
   A9F4                    4865 LA9F4:
   A9F4 CE 20 00      [ 3] 4866         ldx     #0x2000
   A9F7 18 CE 10 80   [ 4] 4867         ldy     #0x1080
   A9FB                    4868 LA9FB:
   A9FB A6 00         [ 4] 4869         ldaa    0,X     
   A9FD 18 A7 00      [ 5] 4870         staa    0,Y     
   AA00 08            [ 3] 4871         inx
   AA01 18 08         [ 4] 4872         iny
   AA03 18 08         [ 4] 4873         iny
   AA05 8C 20 10      [ 4] 4874         cpx     #0x2010
   AA08 25 F1         [ 3] 4875         bcs     LA9FB  
   AA0A 39            [ 5] 4876         rts
   AA0B                    4877 LAA0B:
   AA0B 39            [ 5] 4878         rts
                           4879 
   AA0C                    4880 LAA0C:
   AA0C CC 48 37      [ 3] 4881         ldd     #0x4837         ;'H'
   AA0F                    4882 LAA0F:
   AA0F BD 8D B5      [ 6] 4883         jsr     L8DB5           ; display char here on LCD display
   AA12 39            [ 5] 4884         rts
                           4885 
   AA13                    4886 LAA13:
   AA13 CC 20 37      [ 3] 4887         ldd     #0x2037         ;' '
   AA16 20 F7         [ 3] 4888         bra     LAA0F
                           4889 
   AA18                    4890 LAA18:
   AA18 CC 42 0F      [ 3] 4891         ldd     #0x420F         ;'B'
   AA1B 20 F2         [ 3] 4892         bra     LAA0F
                           4893 
   AA1D                    4894 LAA1D:
   AA1D CC 20 0F      [ 3] 4895         ldd     #0x200F         ;' '
   AA20 20 ED         [ 3] 4896         bra     LAA0F
                           4897 
   AA22                    4898 LAA22: 
   AA22 7F 00 4F      [ 6] 4899         clr     (0x004F)
   AA25 CC 00 01      [ 3] 4900         ldd     #0x0001
   AA28 DD 1B         [ 4] 4901         std     CDTIMR1
   AA2A CE 20 00      [ 3] 4902         ldx     #0x2000
   AA2D                    4903 LAA2D:
   AA2D B6 10 A8      [ 4] 4904         ldaa    (0x10A8)
   AA30 84 01         [ 2] 4905         anda    #0x01
   AA32 27 F9         [ 3] 4906         beq     LAA2D  
   AA34 DC 1B         [ 4] 4907         ldd     CDTIMR1
   AA36 0F            [ 2] 4908         sei
   AA37 26 03         [ 3] 4909         bne     LAA3C  
   AA39 CE 20 00      [ 3] 4910         ldx     #0x2000
   AA3C                    4911 LAA3C:
   AA3C B6 10 A9      [ 4] 4912         ldaa    (0x10A9)
   AA3F A7 00         [ 4] 4913         staa    0,X     
   AA41 0E            [ 2] 4914         cli
   AA42 BD F9 6F      [ 6] 4915         jsr     SERIALW      
   AA45 08            [ 3] 4916         inx
   AA46 7F 00 4F      [ 6] 4917         clr     (0x004F)
   AA49 CC 00 01      [ 3] 4918         ldd     #0x0001
   AA4C DD 1B         [ 4] 4919         std     CDTIMR1
   AA4E 8C 20 23      [ 4] 4920         cpx     #0x2023
   AA51 26 DA         [ 3] 4921         bne     LAA2D  
   AA53 CE 20 00      [ 3] 4922         ldx     #0x2000
   AA56 7F 00 B7      [ 6] 4923         clr     (0x00B7)
   AA59                    4924 LAA59:
   AA59 A6 00         [ 4] 4925         ldaa    0,X     
   AA5B 9B B7         [ 3] 4926         adda    (0x00B7)
   AA5D 97 B7         [ 3] 4927         staa    (0x00B7)
   AA5F 08            [ 3] 4928         inx
   AA60 8C 20 22      [ 4] 4929         cpx     #0x2022
   AA63 25 F4         [ 3] 4930         bcs     LAA59  
   AA65 96 B7         [ 3] 4931         ldaa    (0x00B7)
   AA67 88 FF         [ 2] 4932         eora    #0xFF
   AA69 A1 00         [ 4] 4933         cmpa    0,X     
   AA6B CE 20 00      [ 3] 4934         ldx     #0x2000
   AA6E A6 20         [ 4] 4935         ldaa    0x20,X
   AA70 2B 03         [ 3] 4936         bmi     LAA75  
   AA72 7E AA 22      [ 3] 4937         jmp     LAA22
   AA75                    4938 LAA75:
   AA75 A6 00         [ 4] 4939         ldaa    0,X     
   AA77 B7 10 80      [ 4] 4940         staa    (0x1080)
   AA7A 08            [ 3] 4941         inx
   AA7B A6 00         [ 4] 4942         ldaa    0,X     
   AA7D B7 10 82      [ 4] 4943         staa    (0x1082)
   AA80 08            [ 3] 4944         inx
   AA81 A6 00         [ 4] 4945         ldaa    0,X     
   AA83 B7 10 84      [ 4] 4946         staa    (0x1084)
   AA86 08            [ 3] 4947         inx
   AA87 A6 00         [ 4] 4948         ldaa    0,X     
   AA89 B7 10 86      [ 4] 4949         staa    (0x1086)
   AA8C 08            [ 3] 4950         inx
   AA8D A6 00         [ 4] 4951         ldaa    0,X     
   AA8F B7 10 88      [ 4] 4952         staa    (0x1088)
   AA92 08            [ 3] 4953         inx
   AA93 A6 00         [ 4] 4954         ldaa    0,X     
   AA95 B7 10 8A      [ 4] 4955         staa    (0x108A)
   AA98 08            [ 3] 4956         inx
   AA99 A6 00         [ 4] 4957         ldaa    0,X     
   AA9B B7 10 8C      [ 4] 4958         staa    (0x108C)
   AA9E 08            [ 3] 4959         inx
   AA9F A6 00         [ 4] 4960         ldaa    0,X     
   AAA1 B7 10 8E      [ 4] 4961         staa    (0x108E)
   AAA4 08            [ 3] 4962         inx
   AAA5 A6 00         [ 4] 4963         ldaa    0,X     
   AAA7 B7 10 90      [ 4] 4964         staa    (0x1090)
   AAAA 08            [ 3] 4965         inx
   AAAB A6 00         [ 4] 4966         ldaa    0,X     
   AAAD B7 10 92      [ 4] 4967         staa    (0x1092)
   AAB0 08            [ 3] 4968         inx
   AAB1 A6 00         [ 4] 4969         ldaa    0,X     
   AAB3 8A 80         [ 2] 4970         oraa    #0x80
   AAB5 B7 10 94      [ 4] 4971         staa    (0x1094)
   AAB8 08            [ 3] 4972         inx
   AAB9 A6 00         [ 4] 4973         ldaa    0,X     
   AABB 8A 01         [ 2] 4974         oraa    #0x01
   AABD B7 10 96      [ 4] 4975         staa    (0x1096)
   AAC0 08            [ 3] 4976         inx
   AAC1 A6 00         [ 4] 4977         ldaa    0,X     
   AAC3 B7 10 98      [ 4] 4978         staa    (0x1098)
   AAC6 08            [ 3] 4979         inx
   AAC7 A6 00         [ 4] 4980         ldaa    0,X     
   AAC9 B7 10 9A      [ 4] 4981         staa    (0x109A)
   AACC 08            [ 3] 4982         inx
   AACD A6 00         [ 4] 4983         ldaa    0,X     
   AACF B7 10 9C      [ 4] 4984         staa    (0x109C)
   AAD2 08            [ 3] 4985         inx
   AAD3 A6 00         [ 4] 4986         ldaa    0,X     
   AAD5 B7 10 9E      [ 4] 4987         staa    (0x109E)
   AAD8 7E AA 22      [ 3] 4988         jmp     LAA22
                           4989 
   AADB                    4990 LAADB:
   AADB 7F 10 98      [ 6] 4991         clr     (0x1098)
   AADE 7F 10 9A      [ 6] 4992         clr     (0x109A)
   AAE1 7F 10 9C      [ 6] 4993         clr     (0x109C)
   AAE4 7F 10 9E      [ 6] 4994         clr     (0x109E)
   AAE7 39            [ 5] 4995         rts
   AAE8                    4996 LAAE8:
   AAE8 CE 04 2C      [ 3] 4997         ldx     #0x042C
   AAEB C6 10         [ 2] 4998         ldab    #0x10
   AAED                    4999 LAAED:
   AAED 5D            [ 2] 5000         tstb
   AAEE 27 12         [ 3] 5001         beq     LAB02  
   AAF0 A6 00         [ 4] 5002         ldaa    0,X     
   AAF2 81 30         [ 2] 5003         cmpa    #0x30
   AAF4 25 0D         [ 3] 5004         bcs     LAB03  
   AAF6 81 39         [ 2] 5005         cmpa    #0x39
   AAF8 22 09         [ 3] 5006         bhi     LAB03  
   AAFA 08            [ 3] 5007         inx
   AAFB 08            [ 3] 5008         inx
   AAFC 08            [ 3] 5009         inx
   AAFD 8C 04 59      [ 4] 5010         cpx     #0x0459
   AB00 23 EB         [ 3] 5011         bls     LAAED  
   AB02                    5012 LAB02:
   AB02 39            [ 5] 5013         rts
                           5014 
   AB03                    5015 LAB03:
   AB03 5A            [ 2] 5016         decb
   AB04 3C            [ 4] 5017         pshx
   AB05                    5018 LAB05:
   AB05 A6 03         [ 4] 5019         ldaa    3,X     
   AB07 A7 00         [ 4] 5020         staa    0,X     
   AB09 08            [ 3] 5021         inx
   AB0A 8C 04 5C      [ 4] 5022         cpx     #0x045C
   AB0D 25 F6         [ 3] 5023         bcs     LAB05  
   AB0F 86 FF         [ 2] 5024         ldaa    #0xFF
   AB11 B7 04 59      [ 4] 5025         staa    (0x0459)
   AB14 38            [ 5] 5026         pulx
   AB15 20 D6         [ 3] 5027         bra     LAAED
                           5028 
                           5029 ; erase revalid tape section in EEPROM
   AB17                    5030 LAB17:
   AB17 CE 04 2C      [ 3] 5031         ldx     #0x042C
   AB1A 86 FF         [ 2] 5032         ldaa    #0xFF
   AB1C                    5033 LAB1C:
   AB1C A7 00         [ 4] 5034         staa    0,X     
   AB1E 08            [ 3] 5035         inx
   AB1F 8C 04 5C      [ 4] 5036         cpx     #0x045C
   AB22 25 F8         [ 3] 5037         bcs     LAB1C
   AB24 39            [ 5] 5038         rts
                           5039 
   AB25                    5040 LAB25:
   AB25 CE 04 2C      [ 3] 5041         ldx     #0x042C
   AB28                    5042 LAB28:
   AB28 A6 00         [ 4] 5043         ldaa    0,X     
   AB2A 81 30         [ 2] 5044         cmpa    #0x30
   AB2C 25 17         [ 3] 5045         bcs     LAB45  
   AB2E 81 39         [ 2] 5046         cmpa    #0x39
   AB30 22 13         [ 3] 5047         bhi     LAB45  
   AB32 08            [ 3] 5048         inx
   AB33 08            [ 3] 5049         inx
   AB34 08            [ 3] 5050         inx
   AB35 8C 04 5C      [ 4] 5051         cpx     #0x045C
   AB38 25 EE         [ 3] 5052         bcs     LAB28  
   AB3A 86 FF         [ 2] 5053         ldaa    #0xFF
   AB3C B7 04 2C      [ 4] 5054         staa    (0x042C)
   AB3F BD AA E8      [ 6] 5055         jsr     LAAE8
   AB42 CE 04 59      [ 3] 5056         ldx     #0x0459
   AB45                    5057 LAB45:
   AB45 39            [ 5] 5058         rts
                           5059 
   AB46                    5060 LAB46:
   AB46 B6 02 99      [ 4] 5061         ldaa    (0x0299)
   AB49 A7 00         [ 4] 5062         staa    0,X     
   AB4B B6 02 9A      [ 4] 5063         ldaa    (0x029A)
   AB4E A7 01         [ 4] 5064         staa    1,X     
   AB50 B6 02 9B      [ 4] 5065         ldaa    (0x029B)
   AB53 A7 02         [ 4] 5066         staa    2,X     
   AB55 39            [ 5] 5067         rts
                           5068 
   AB56                    5069 LAB56:
   AB56 CE 04 2C      [ 3] 5070         ldx     #0x042C
   AB59                    5071 LAB59:
   AB59 B6 02 99      [ 4] 5072         ldaa    (0x0299)
   AB5C A1 00         [ 4] 5073         cmpa    0,X     
   AB5E 26 10         [ 3] 5074         bne     LAB70  
   AB60 B6 02 9A      [ 4] 5075         ldaa    (0x029A)
   AB63 A1 01         [ 4] 5076         cmpa    1,X     
   AB65 26 09         [ 3] 5077         bne     LAB70  
   AB67 B6 02 9B      [ 4] 5078         ldaa    (0x029B)
   AB6A A1 02         [ 4] 5079         cmpa    2,X     
   AB6C 26 02         [ 3] 5080         bne     LAB70  
   AB6E 20 0A         [ 3] 5081         bra     LAB7A  
   AB70                    5082 LAB70:
   AB70 08            [ 3] 5083         inx
   AB71 08            [ 3] 5084         inx
   AB72 08            [ 3] 5085         inx
   AB73 8C 04 5C      [ 4] 5086         cpx     #0x045C
   AB76 25 E1         [ 3] 5087         bcs     LAB59  
   AB78 0D            [ 2] 5088         sec
   AB79 39            [ 5] 5089         rts
                           5090 
   AB7A                    5091 LAB7A:
   AB7A 0C            [ 2] 5092         clc
   AB7B 39            [ 5] 5093         rts
                           5094 
                           5095 ;show re-valid tapes
   AB7C                    5096 LAB7C:
   AB7C CE 04 2C      [ 3] 5097         ldx     #0x042C
   AB7F                    5098 LAB7F:
   AB7F A6 00         [ 4] 5099         ldaa    0,X     
   AB81 81 30         [ 2] 5100         cmpa    #0x30
   AB83 25 1E         [ 3] 5101         bcs     LABA3  
   AB85 81 39         [ 2] 5102         cmpa    #0x39
   AB87 22 1A         [ 3] 5103         bhi     LABA3  
   AB89 BD F9 6F      [ 6] 5104         jsr     SERIALW      
   AB8C 08            [ 3] 5105         inx
   AB8D A6 00         [ 4] 5106         ldaa    0,X     
   AB8F BD F9 6F      [ 6] 5107         jsr     SERIALW      
   AB92 08            [ 3] 5108         inx
   AB93 A6 00         [ 4] 5109         ldaa    0,X     
   AB95 BD F9 6F      [ 6] 5110         jsr     SERIALW      
   AB98 08            [ 3] 5111         inx
   AB99 86 20         [ 2] 5112         ldaa    #0x20
   AB9B BD F9 6F      [ 6] 5113         jsr     SERIALW      
   AB9E 8C 04 5C      [ 4] 5114         cpx     #0x045C
   ABA1 25 DC         [ 3] 5115         bcs     LAB7F  
   ABA3                    5116 LABA3:
   ABA3 86 0D         [ 2] 5117         ldaa    #0x0D
   ABA5 BD F9 6F      [ 6] 5118         jsr     SERIALW      
   ABA8 86 0A         [ 2] 5119         ldaa    #0x0A
   ABAA BD F9 6F      [ 6] 5120         jsr     SERIALW      
   ABAD 39            [ 5] 5121         rts
                           5122 
   ABAE                    5123 LABAE:
   ABAE 7F 00 4A      [ 6] 5124         clr     SYNCBYTE
   ABB1 CC 00 64      [ 3] 5125         ldd     #0x0064
   ABB4 DD 23         [ 4] 5126         std     CDTIMR5
   ABB6                    5127 LABB6:
   ABB6 96 4A         [ 3] 5128         ldaa    SYNCBYTE
   ABB8 26 08         [ 3] 5129         bne     LABC2  
   ABBA BD 9B 19      [ 6] 5130         jsr     L9B19           ; do the random motions if enabled
   ABBD DC 23         [ 4] 5131         ldd     CDTIMR5
   ABBF 26 F5         [ 3] 5132         bne     LABB6  
   ABC1                    5133 LABC1:
   ABC1 39            [ 5] 5134         rts
                           5135 
   ABC2                    5136 LABC2:
   ABC2 81 31         [ 2] 5137         cmpa    #0x31
   ABC4 26 04         [ 3] 5138         bne     LABCA  
   ABC6 BD AB 17      [ 6] 5139         jsr     LAB17
   ABC9 39            [ 5] 5140         rts
                           5141 
   ABCA                    5142 LABCA:
   ABCA 20 F5         [ 3] 5143         bra     LABC1  
                           5144 
                           5145 ; TOC1 timer handler
                           5146 ;
                           5147 ; Timer is running at:
                           5148 ; EXTAL = 16Mhz
                           5149 ; E Clk = 4Mhz
                           5150 ; Timer Prescaler = /16 = 250Khz
                           5151 ; Timer Period = 4us
                           5152 ; T1OC is set to previous value +625
                           5153 ; So, this routine is called every 2.5ms
                           5154 ;
   ABCC                    5155 LABCC:
   ABCC DC 10         [ 4] 5156         ldd     T1NXT           ; get ready for next time
   ABCE C3 02 71      [ 4] 5157         addd    #0x0271         ; add 625
   ABD1 FD 10 16      [ 5] 5158         std     TOC1  
   ABD4 DD 10         [ 4] 5159         std     T1NXT
                           5160 
   ABD6 86 80         [ 2] 5161         ldaa    #0x80
   ABD8 B7 10 23      [ 4] 5162         staa    TFLG1           ; clear timer1 flag
                           5163 
                           5164 ; Some blinking SPECIAL button every half second,
                           5165 ; if 0x0078 is non zero
                           5166 
   ABDB 7D 00 78      [ 6] 5167         tst     (0x0078)        ; if 78 is zero, skip ahead
   ABDE 27 1C         [ 3] 5168         beq     LABFC           ; else do some blinking button lights
   ABE0 DC 25         [ 4] 5169         ldd     (0x0025)        ; else inc 25/26
   ABE2 C3 00 01      [ 4] 5170         addd    #0x0001
   ABE5 DD 25         [ 4] 5171         std     (0x0025)
   ABE7 1A 83 00 C8   [ 5] 5172         cpd     #0x00C8         ; is it 200?
   ABEB 26 0F         [ 3] 5173         bne     LABFC           ; no, keep going
   ABED 7F 00 25      [ 6] 5174         clr     (0x0025)        ; reset 25/26
   ABF0 7F 00 26      [ 6] 5175         clr     (0x0026)
   ABF3 D6 62         [ 3] 5176         ldab    BTNLITES        ; and toggle bit 3 of 62
   ABF5 C8 08         [ 2] 5177         eorb    #0x08
   ABF7 D7 62         [ 3] 5178         stab    BTNLITES
   ABF9 BD F9 C5      [ 6] 5179         jsr     BUTNLIT         ; and toggle the "special" button light
                           5180 
                           5181 ; 
   ABFC                    5182 LABFC:
   ABFC 7C 00 6F      [ 6] 5183         inc     (0x006F)        ; count every 2.5ms
   ABFF 96 6F         [ 3] 5184         ldaa    (0x006F)
   AC01 81 28         [ 2] 5185         cmpa    #0x28           ; is it 40 intervals? (0.1 sec?)
   AC03 25 42         [ 3] 5186         bcs     LAC47           ; if not yet, jump ahead
   AC05 7F 00 6F      [ 6] 5187         clr     (0x006F)        ; clear it 2.5ms counter
   AC08 7D 00 63      [ 6] 5188         tst     (0x0063)        ; decrement 0.1s counter here
   AC0B 27 03         [ 3] 5189         beq     LAC10           ; if it's not already zero
   AC0D 7A 00 63      [ 6] 5190         dec     (0x0063)
                           5191 
                           5192 ; staggered counters - here every 100ms
                           5193 
                           5194 ; 0x0070 counts from 250 to 1, period is 25 secs
   AC10                    5195 LAC10:
   AC10 96 70         [ 3] 5196         ldaa    OFFCNT1         ; decrement 0.1s counter here
   AC12 4A            [ 2] 5197         deca
   AC13 97 70         [ 3] 5198         staa    OFFCNT1
   AC15 26 04         [ 3] 5199         bne     LAC1B       
   AC17 86 FA         [ 2] 5200         ldaa    #0xFA           ; 250
   AC19 97 70         [ 3] 5201         staa    OFFCNT1
                           5202 
                           5203 ; 0x0071 counts from 230 to 1, period is 23 secs
   AC1B                    5204 LAC1B:
   AC1B 96 71         [ 3] 5205         ldaa    OFFCNT2
   AC1D 4A            [ 2] 5206         deca
   AC1E 97 71         [ 3] 5207         staa    OFFCNT2
   AC20 26 04         [ 3] 5208         bne     LAC26  
   AC22 86 E6         [ 2] 5209         ldaa    #0xE6           ; 230
   AC24 97 71         [ 3] 5210         staa    OFFCNT2
                           5211 
                           5212 ; 0x0072 counts from 210 to 1, period is 21 secs
   AC26                    5213 LAC26:
   AC26 96 72         [ 3] 5214         ldaa    OFFCNT3
   AC28 4A            [ 2] 5215         deca
   AC29 97 72         [ 3] 5216         staa    OFFCNT3
   AC2B 26 04         [ 3] 5217         bne     LAC31  
   AC2D 86 D2         [ 2] 5218         ldaa    #0xD2           ; 210
   AC2F 97 72         [ 3] 5219         staa    OFFCNT3
                           5220 
                           5221 ; 0x0073 counts from 190 to 1, period is 19 secs
   AC31                    5222 LAC31:
   AC31 96 73         [ 3] 5223         ldaa    OFFCNT4
   AC33 4A            [ 2] 5224         deca
   AC34 97 73         [ 3] 5225         staa    OFFCNT4
   AC36 26 04         [ 3] 5226         bne     LAC3C  
   AC38 86 BE         [ 2] 5227         ldaa    #0xBE           ; 190
   AC3A 97 73         [ 3] 5228         staa    OFFCNT4
                           5229 
                           5230 ; 0x0074 counts from 170 to 1, period is 17 secs
   AC3C                    5231 LAC3C:
   AC3C 96 74         [ 3] 5232         ldaa    OFFCNT5
   AC3E 4A            [ 2] 5233         deca
   AC3F 97 74         [ 3] 5234         staa    OFFCNT5
   AC41 26 04         [ 3] 5235         bne     LAC47  
   AC43 86 AA         [ 2] 5236         ldaa    #0xAA           ; 170
   AC45 97 74         [ 3] 5237         staa    OFFCNT5
                           5238 
                           5239 ; back to 2.5ms period here
                           5240 
   AC47                    5241 LAC47:
   AC47 96 27         [ 3] 5242         ldaa    T30MS
   AC49 4C            [ 2] 5243         inca
   AC4A 97 27         [ 3] 5244         staa    T30MS
   AC4C 81 0C         [ 2] 5245         cmpa    #0x0C           ; 12 = 30ms?
   AC4E 23 09         [ 3] 5246         bls     LAC59  
   AC50 7F 00 27      [ 6] 5247         clr     T30MS
                           5248 
                           5249 ; do these two tasks every 30ms
   AC53 BD 8E C6      [ 6] 5250         jsr     L8EC6           ; Scan SCD keys
   AC56 BD 8F 12      [ 6] 5251         jsr     L8F12           ; Scan Front Panel Switches
                           5252 
                           5253 ; back to every 2.5ms here
                           5254 ; LCD update???
                           5255 
   AC59                    5256 LAC59:
   AC59 96 43         [ 3] 5257         ldaa    LCDPEND
   AC5B 27 55         [ 3] 5258         beq     LACB2  
   AC5D DE 44         [ 4] 5259         ldx     LCDRPTR
   AC5F A6 00         [ 4] 5260         ldaa    0,X     
   AC61 27 23         [ 3] 5261         beq     LAC86  
   AC63 B7 10 00      [ 4] 5262         staa    PORTA  
   AC66 B6 10 02      [ 4] 5263         ldaa    PORTG  
   AC69 84 F3         [ 2] 5264         anda    #0xF3
   AC6B B7 10 02      [ 4] 5265         staa    PORTG  
   AC6E 84 FD         [ 2] 5266         anda    #0xFD
   AC70 B7 10 02      [ 4] 5267         staa    PORTG  
   AC73 8A 02         [ 2] 5268         oraa    #0x02
   AC75 B7 10 02      [ 4] 5269         staa    PORTG  
   AC78 08            [ 3] 5270         inx
   AC79 08            [ 3] 5271         inx
   AC7A 8C 05 80      [ 4] 5272         cpx     #0x0580
   AC7D 25 03         [ 3] 5273         bcs     LAC82  
   AC7F CE 05 00      [ 3] 5274         ldx     #0x0500
   AC82                    5275 LAC82:
   AC82 DF 44         [ 4] 5276         stx     LCDRPTR
   AC84 20 2C         [ 3] 5277         bra     LACB2  
   AC86                    5278 LAC86:
   AC86 A6 01         [ 4] 5279         ldaa    1,X     
   AC88 27 25         [ 3] 5280         beq     LACAF  
   AC8A B7 10 00      [ 4] 5281         staa    PORTA  
   AC8D B6 10 02      [ 4] 5282         ldaa    PORTG  
   AC90 84 FB         [ 2] 5283         anda    #0xFB
   AC92 8A 08         [ 2] 5284         oraa    #0x08
   AC94 B7 10 02      [ 4] 5285         staa    PORTG  
   AC97 84 FD         [ 2] 5286         anda    #0xFD
   AC99 B7 10 02      [ 4] 5287         staa    PORTG  
   AC9C 8A 02         [ 2] 5288         oraa    #0x02
   AC9E B7 10 02      [ 4] 5289         staa    PORTG  
   ACA1 08            [ 3] 5290         inx
   ACA2 08            [ 3] 5291         inx
   ACA3 8C 05 80      [ 4] 5292         cpx     #0x0580
   ACA6 25 03         [ 3] 5293         bcs     LACAB  
   ACA8 CE 05 00      [ 3] 5294         ldx     #0x0500
   ACAB                    5295 LACAB:
   ACAB DF 44         [ 4] 5296         stx     LCDRPTR
   ACAD 20 03         [ 3] 5297         bra     LACB2  
   ACAF                    5298 LACAF:
   ACAF 7F 00 43      [ 6] 5299         clr     LCDPEND
                           5300 
                           5301 ; divide by 4
   ACB2                    5302 LACB2:
   ACB2 96 4F         [ 3] 5303         ldaa    (0x004F)
   ACB4 4C            [ 2] 5304         inca
   ACB5 97 4F         [ 3] 5305         staa    (0x004F)
   ACB7 81 04         [ 2] 5306         cmpa    #0x04
   ACB9 26 30         [ 3] 5307         bne     LACEB  
   ACBB 7F 00 4F      [ 6] 5308         clr     (0x004F)
                           5309 
                           5310 ; here every 10ms
                           5311 ; Five big countdown timers available here
                           5312 ; up to 655.35 seconds each
                           5313 
   ACBE DC 1B         [ 4] 5314         ldd     CDTIMR1         ; countdown 0x001B/1C every 10ms
   ACC0 27 05         [ 3] 5315         beq     LACC7           ; if not already 0
   ACC2 83 00 01      [ 4] 5316         subd    #0x0001
   ACC5 DD 1B         [ 4] 5317         std     CDTIMR1
                           5318 
   ACC7                    5319 LACC7:
   ACC7 DC 1D         [ 4] 5320         ldd     CDTIMR2         ; same with 0x001D/1E
   ACC9 27 05         [ 3] 5321         beq     LACD0  
   ACCB 83 00 01      [ 4] 5322         subd    #0x0001
   ACCE DD 1D         [ 4] 5323         std     CDTIMR2
                           5324 
   ACD0                    5325 LACD0:
   ACD0 DC 1F         [ 4] 5326         ldd     CDTIMR3         ; same with 0x001F/20
   ACD2 27 05         [ 3] 5327         beq     LACD9  
   ACD4 83 00 01      [ 4] 5328         subd    #0x0001
   ACD7 DD 1F         [ 4] 5329         std     CDTIMR3
                           5330 
   ACD9                    5331 LACD9:
   ACD9 DC 21         [ 4] 5332         ldd     CDTIMR4         ; same with 0x0021/22
   ACDB 27 05         [ 3] 5333         beq     LACE2  
   ACDD 83 00 01      [ 4] 5334         subd    #0x0001
   ACE0 DD 21         [ 4] 5335         std     CDTIMR4
                           5336 
   ACE2                    5337 LACE2:
   ACE2 DC 23         [ 4] 5338         ldd     CDTIMR5         ; same with 0x0023/24
   ACE4 27 05         [ 3] 5339         beq     LACEB  
   ACE6 83 00 01      [ 4] 5340         subd    #0x0001
   ACE9 DD 23         [ 4] 5341         std     CDTIMR5
                           5342 
                           5343 ; every other time through this, setup a task switch?
   ACEB                    5344 LACEB:
   ACEB 96 B0         [ 3] 5345         ldaa    (TSCNT)
   ACED 88 01         [ 2] 5346         eora    #0x01
   ACEF 97 B0         [ 3] 5347         staa    (TSCNT)
   ACF1 27 18         [ 3] 5348         beq     LAD0B  
                           5349 
   ACF3 BF 01 3C      [ 5] 5350         sts     (0x013C)        ; switch stacks???
   ACF6 BE 01 3E      [ 5] 5351         lds     (0x013E)
   ACF9 DC 10         [ 4] 5352         ldd     T1NXT
   ACFB 83 01 F4      [ 4] 5353         subd    #0x01F4         ; 625-500 = 125?
   ACFE FD 10 18      [ 5] 5354         std     TOC2            ; set this TOC2 to happen 0.5ms
   AD01 86 40         [ 2] 5355         ldaa    #0x40           ; after the current TOC1 but before the next TOC1
   AD03 B7 10 23      [ 4] 5356         staa    TFLG1           ; clear timer2 irq flag, just in case?
   AD06 86 C0         [ 2] 5357         ldaa    #0xC0           ;
   AD08 B7 10 22      [ 4] 5358         staa    TMSK1           ; enable TOC1 and TOC2
   AD0B                    5359 LAD0B:
   AD0B 3B            [12] 5360         rti
                           5361 
                           5362 ; TOC2 Timer handler and SWI handler
   AD0C                    5363 LAD0C:
   AD0C 86 40         [ 2] 5364         ldaa    #0x40
   AD0E B7 10 23      [ 4] 5365         staa    TFLG1           ; clear timer2 flag
   AD11 BF 01 3E      [ 5] 5366         sts     (0x013E)        ; switch stacks back???
   AD14 BE 01 3C      [ 5] 5367         lds     (0x013C)
   AD17 86 80         [ 2] 5368         ldaa    #0x80
   AD19 B7 10 22      [ 4] 5369         staa    TMSK1           ; enable TOC1 only
   AD1C 3B            [12] 5370         rti
                           5371 
                           5372 ; Secondary task??
                           5373 
   AD1D                    5374 TASK2:
   AD1D 7D 04 2A      [ 6] 5375         tst     (0x042A)
   AD20 27 35         [ 3] 5376         beq     LAD57
   AD22 96 B6         [ 3] 5377         ldaa    (0x00B6)
   AD24 26 03         [ 3] 5378         bne     LAD29
   AD26 3F            [14] 5379         swi
   AD27 20 F4         [ 3] 5380         bra     TASK2
   AD29                    5381 LAD29:
   AD29 7F 00 B6      [ 6] 5382         clr     (0x00B6)
   AD2C C6 04         [ 2] 5383         ldab    #0x04
   AD2E                    5384 LAD2E:
   AD2E 37            [ 3] 5385         pshb
   AD2F CE AD 3C      [ 3] 5386         ldx     #LAD3C
   AD32 BD 8A 1A      [ 6] 5387         jsr     L8A1A  
   AD35 3F            [14] 5388         swi
   AD36 33            [ 4] 5389         pulb
   AD37 5A            [ 2] 5390         decb
   AD38 26 F4         [ 3] 5391         bne     LAD2E  
   AD3A 20 E1         [ 3] 5392         bra     TASK2
                           5393 
   AD3C                    5394 LAD3C:
   AD3C 53 31 00           5395         .asciz     'S1'
                           5396 
   AD3F FC 02 9C      [ 5] 5397         ldd     (0x029C)
   AD42 1A 83 00 01   [ 5] 5398         cpd     #0x0001         ; 1
   AD46 27 0C         [ 3] 5399         beq     LAD54  
   AD48 1A 83 03 E8   [ 5] 5400         cpd     #0x03E8         ; 1000
   AD4C 2D 09         [ 3] 5401         blt     LAD57  
   AD4E 1A 83 04 4B   [ 5] 5402         cpd     #0x044B         ; 1099
   AD52 22 03         [ 3] 5403         bhi     LAD57  
   AD54                    5404 LAD54:
   AD54 3F            [14] 5405         swi
   AD55 20 C6         [ 3] 5406         bra     TASK2
   AD57                    5407 LAD57:
   AD57 7F 00 B3      [ 6] 5408         clr     (0x00B3)
   AD5A BD AD 7E      [ 6] 5409         jsr     LAD7E
   AD5D BD AD A0      [ 6] 5410         jsr     LADA0
   AD60 25 BB         [ 3] 5411         bcs     TASK2
   AD62 C6 0A         [ 2] 5412         ldab    #0x0A
   AD64 BD AE 13      [ 6] 5413         jsr     LAE13
   AD67 BD AD AE      [ 6] 5414         jsr     LADAE
   AD6A 25 B1         [ 3] 5415         bcs     TASK2
   AD6C C6 14         [ 2] 5416         ldab    #0x14
   AD6E BD AE 13      [ 6] 5417         jsr     LAE13
   AD71 BD AD B6      [ 6] 5418         jsr     LADB6
   AD74 25 A7         [ 3] 5419         bcs     TASK2
   AD76                    5420 LAD76:
   AD76 BD AD B8      [ 6] 5421         jsr     LADB8
   AD79 0D            [ 2] 5422         sec
   AD7A 25 A1         [ 3] 5423         bcs     TASK2
   AD7C 20 F8         [ 3] 5424         bra     LAD76
   AD7E                    5425 LAD7E:
   AD7E CE AE 1E      [ 3] 5426         ldx     #LAE1E          ;+++
   AD81 BD 8A 1A      [ 6] 5427         jsr     L8A1A  
   AD84 C6 1E         [ 2] 5428         ldab    #0x1E
   AD86 BD AE 13      [ 6] 5429         jsr     LAE13
   AD89 CE AE 22      [ 3] 5430         ldx     #LAE22          ;ATH
   AD8C BD 8A 1A      [ 6] 5431         jsr     L8A1A  
   AD8F C6 1E         [ 2] 5432         ldab    #0x1E
   AD91 BD AE 13      [ 6] 5433         jsr     LAE13
   AD94 CE AE 27      [ 3] 5434         ldx     #LAE27          ;ATZ
   AD97 BD 8A 1A      [ 6] 5435         jsr     L8A1A  
   AD9A C6 1E         [ 2] 5436         ldab    #0x1E
   AD9C BD AE 13      [ 6] 5437         jsr     LAE13
   AD9F 39            [ 5] 5438         rts
   ADA0                    5439 LADA0:
   ADA0 BD B1 DD      [ 6] 5440         jsr     LB1DD
   ADA3 25 FB         [ 3] 5441         bcs     LADA0  
   ADA5 BD B2 4F      [ 6] 5442         jsr     LB24F
                           5443 
   ADA8 52 49 4E 47 00     5444         .asciz  'RING'
                           5445 
   ADAD 39            [ 5] 5446         rts
                           5447 
   ADAE                    5448 LADAE:
   ADAE CE AE 2C      [ 3] 5449         ldx     #LAE2C
   ADB1 BD 8A 1A      [ 6] 5450         jsr     L8A1A           ;ATA
   ADB4 0C            [ 2] 5451         clc
   ADB5 39            [ 5] 5452         rts
   ADB6                    5453 LADB6:
   ADB6 0C            [ 2] 5454         clc
   ADB7 39            [ 5] 5455         rts
                           5456 
   ADB8                    5457 LADB8:
   ADB8 BD B1 D2      [ 6] 5458         jsr     LB1D2
   ADBB BD AE 31      [ 6] 5459         jsr     LAE31
   ADBE 86 01         [ 2] 5460         ldaa    #0x01
   ADC0 97 B3         [ 3] 5461         staa    (0x00B3)
   ADC2 BD B1 DD      [ 6] 5462         jsr     LB1DD
   ADC5 BD B2 71      [ 6] 5463         jsr     LB271
   ADC8 36            [ 3] 5464         psha
   ADC9 BD B2 C0      [ 6] 5465         jsr     LB2C0
   ADCC 32            [ 4] 5466         pula
   ADCD 81 01         [ 2] 5467         cmpa    #0x01
   ADCF 26 08         [ 3] 5468         bne     LADD9  
   ADD1 CE B2 95      [ 3] 5469         ldx     #LB295
   ADD4 BD 8A 1A      [ 6] 5470         jsr     L8A1A           ;'You have selected #1'
   ADD7 20 31         [ 3] 5471         bra     LAE0A  
   ADD9                    5472 LADD9:
   ADD9 81 02         [ 2] 5473         cmpa    #0x02
   ADDB 26 00         [ 3] 5474         bne     LADDD  
   ADDD                    5475 LADDD:
   ADDD 81 03         [ 2] 5476         cmpa    #0x03
   ADDF 26 00         [ 3] 5477         bne     LADE1  
   ADE1                    5478 LADE1:
   ADE1 81 04         [ 2] 5479         cmpa    #0x04
   ADE3 26 00         [ 3] 5480         bne     LADE5  
   ADE5                    5481 LADE5:
   ADE5 81 05         [ 2] 5482         cmpa    #0x05
   ADE7 26 00         [ 3] 5483         bne     LADE9  
   ADE9                    5484 LADE9:
   ADE9 81 06         [ 2] 5485         cmpa    #0x06
   ADEB 26 00         [ 3] 5486         bne     LADED  
   ADED                    5487 LADED:
   ADED 81 07         [ 2] 5488         cmpa    #0x07
   ADEF 26 00         [ 3] 5489         bne     LADF1  
   ADF1                    5490 LADF1:
   ADF1 81 08         [ 2] 5491         cmpa    #0x08
   ADF3 26 00         [ 3] 5492         bne     LADF5  
   ADF5                    5493 LADF5:
   ADF5 81 09         [ 2] 5494         cmpa    #0x09
   ADF7 26 00         [ 3] 5495         bne     LADF9  
   ADF9                    5496 LADF9:
   ADF9 81 0A         [ 2] 5497         cmpa    #0x0A
   ADFB 26 00         [ 3] 5498         bne     LADFD  
   ADFD                    5499 LADFD:
   ADFD 81 0B         [ 2] 5500         cmpa    #0x0B
   ADFF 26 09         [ 3] 5501         bne     LAE0A  
   AE01 CE B2 AA      [ 3] 5502         ldx     #LB2AA          ;'You have selected #11'
   AE04 BD 8A 1A      [ 6] 5503         jsr     L8A1A  
   AE07 7E AE 0A      [ 3] 5504         jmp     LAE0A
   AE0A                    5505 LAE0A:
   AE0A C6 14         [ 2] 5506         ldab    #0x14
   AE0C BD AE 13      [ 6] 5507         jsr     LAE13
   AE0F 7F 00 B3      [ 6] 5508         clr     (0x00B3)
   AE12 39            [ 5] 5509         rts
                           5510 
   AE13                    5511 LAE13:
   AE13 CE 00 20      [ 3] 5512         ldx     #0x0020
   AE16                    5513 LAE16:
   AE16 3F            [14] 5514         swi
   AE17 09            [ 3] 5515         dex
   AE18 26 FC         [ 3] 5516         bne     LAE16  
   AE1A 5A            [ 2] 5517         decb
   AE1B 26 F6         [ 3] 5518         bne     LAE13  
   AE1D 39            [ 5] 5519         rts
                           5520 
                           5521 ; text??
   AE1E                    5522 LAE1E:
   AE1E 2B 2B 2B 00        5523         .asciz      '+++'
   AE22                    5524 LAE22:
   AE22 41 54 48 0D 00     5525         .asciz      'ATH\r'
   AE27                    5526 LAE27:
   AE27 41 54 5A 0D 00     5527         .asciz      'ATZ\r'
   AE2C                    5528 LAE2C:
   AE2C 41 54 41 0D 00     5529         .asciz      'ATA\r'
                           5530 
   AE31                    5531 LAE31:
   AE31 CE AE 38      [ 3] 5532         ldx     #LAE38          ; big long string of stats, with compressed ansi codes
   AE34 BD 8A 1A      [ 6] 5533         jsr     L8A1A  
   AE37 39            [ 5] 5534         rts
                           5535 
   AE38                    5536 LAE38:
   AE38 5E 30 31 30 31 53  5537         .ascii  "^0101Serial #:^0140#0000^0111~4"
        65 72 69 61 6C 20
        23 3A 5E 30 31 34
        30 23 30 30 30 30
        5E 30 31 31 31 7E
        34
   AE57 0E 20              5538         .byte   0x0E,0x20
   AE59 5E 30 31 34 31 7C  5539         .ascii  "^0141|"
   AE5F 04 28              5540         .byte   0x04,0x28
   AE61 5E 30 33 30 31 43  5541         .ascii  "^0301CURRENT^0340HISTORY^0501Show Status:^0540Total # reg. shows:^0601Random Status:^0570|"
        55 52 52 45 4E 54
        5E 30 33 34 30 48
        49 53 54 4F 52 59
        5E 30 35 30 31 53
        68 6F 77 20 53 74
        61 74 75 73 3A 5E
        30 35 34 30 54 6F
        74 61 6C 20 23 20
        72 65 67 2E 20 73
        68 6F 77 73 3A 5E
        30 36 30 31 52 61
        6E 64 6F 6D 20 53
        74 61 74 75 73 3A
        5E 30 35 37 30 7C
   AEBB 04 10              5542         .byte   0x04,0x10
   AEBD 5E 30 36 34 30 54  5543         .ascii  "^0640Total # live shows:^0701Current Reg Tape #:^0670|"
        6F 74 61 6C 20 23
        20 6C 69 76 65 20
        73 68 6F 77 73 3A
        5E 30 37 30 31 43
        75 72 72 65 6E 74
        20 52 65 67 20 54
        61 70 65 20 23 3A
        5E 30 36 37 30 7C
   AEF3 04 12              5544         .byte   0x04,0x12
   AEF5 5E 30 37 33 30 7E  5545         .ascii  "^0730~3"
        33
   AEFC 04 02              5546         .byte   0x04,0x02
   AEFE 5E 30 37 34 30 54  5547         .ascii  "^0740Total # failed pswd attempts:^0801Current Live Tape #:^0770|"
        6F 74 61 6C 20 23
        20 66 61 69 6C 65
        64 20 70 73 77 64
        20 61 74 74 65 6D
        70 74 73 3A 5E 30
        38 30 31 43 75 72
        72 65 6E 74 20 4C
        69 76 65 20 54 61
        70 65 20 23 3A 5E
        30 37 37 30 7C
   AF3F 04 14              5548         .byte   0x04,0x14
   AF41 5E 30 38 33 30 7E  5549         .ascii  "^0830~3"
        33
   AF48 04 05              5550         .byte   0x04,0x05
   AF4A 5E 30 38 34 30 54  5551         .ascii  "^0840Total # successful pswd:^0901Current Version #:^0870|"
        6F 74 61 6C 20 23
        20 73 75 63 63 65
        73 73 66 75 6C 20
        70 73 77 64 3A 5E
        30 39 30 31 43 75
        72 72 65 6E 74 20
        56 65 72 73 69 6F
        6E 20 23 3A 5E 30
        38 37 30 7C
   AF84 04 16              5552         .byte   0x04,0x16
   AF86 5E 30 39 33 30 40  5553         .ascii  "^0930@"
   AF8C 04 00              5554         .byte   0x04,0x00
   AF8E 5E 30 39 34 30 54  5555         .ascii  "^0940Total # bdays played:^1040Total # VCR adjusts:^0970|"
        6F 74 61 6C 20 23
        20 62 64 61 79 73
        20 70 6C 61 79 65
        64 3A 5E 31 30 34
        30 54 6F 74 61 6C
        20 23 20 56 43 52
        20 61 64 6A 75 73
        74 73 3A 5E 30 39
        37 30 7C
   AFC7 04 18              5556         .byte   0x04,0x18
   AFC9 5E 31 30 37 30 7C  5557         .ascii  "^1070|"
   AFCF 04 1A              5558         .byte   0x04,0x1A
   AFD1 5E 31 31 34 30 54  5559         .ascii  "^1140Total # remote accesses:^1240Total # access attempts:^1170|"
        6F 74 61 6C 20 23
        20 72 65 6D 6F 74
        65 20 61 63 63 65
        73 73 65 73 3A 5E
        31 32 34 30 54 6F
        74 61 6C 20 23 20
        61 63 63 65 73 73
        20 61 74 74 65 6D
        70 74 73 3A 5E 31
        31 37 30 7C
   B011 04 1C              5560         .byte   0x04,0x1C
   B013 5E 31 32 37 30 7C  5561         .ascii  "^1270|"
   B019 04 1E              5562         .byte   0x04,0x1E
   B01B 5E 31 33 34 30 54  5563         .ascii  "^1340Total # rejected showtapes:^1440Total # Short bdays:^1370|"
        6F 74 61 6C 20 23
        20 72 65 6A 65 63
        74 65 64 20 73 68
        6F 77 74 61 70 65
        73 3A 5E 31 34 34
        30 54 6F 74 61 6C
        20 23 20 53 68 6F
        72 74 20 62 64 61
        79 73 3A 5E 31 33
        37 30 7C
   B05A 04 20              5564         .byte   0x04,0x20
   B05C 5E 31 34 37 30 7C  5565         .ascii  "^1470|"
   B062 04 22              5566         .byte   0x04,0x22
   B064 5E 31 35 34 30 54  5567         .ascii  "^1540Total # Reg bdays:^1640Total # resets-pwr ups:^1570|"
        6F 74 61 6C 20 23
        20 52 65 67 20 62
        64 61 79 73 3A 5E
        31 36 34 30 54 6F
        74 61 6C 20 23 20
        72 65 73 65 74 73
        2D 70 77 72 20 75
        70 73 3A 5E 31 35
        37 30 7C
   B09D 04 24              5568         .byte   0x04,0x24
   B09F 5E 31 36 37 30 7C  5569         .ascii  "^1670|"
   B0A5 04 26              5570         .byte   0x04,0x26
   B0A7 5E 31 38 30 31 46  5571         .ascii  "^1801FUNCTIONS^1823Select Function:^20011.Clear rnd enables^2028 6.Set loc name-#^205411.Diagnostics^21012.Set rnd enables^2128 7.Set Time^215412.^22013.Set reg tape #^2228 8.Disbl-enbl show^225413.^23014.Set liv tape #^2328 9.Upload program^235414.^24015.Reset history^242810.Debugger^245415.^1840"
        55 4E 43 54 49 4F
        4E 53 5E 31 38 32
        33 53 65 6C 65 63
        74 20 46 75 6E 63
        74 69 6F 6E 3A 5E
        32 30 30 31 31 2E
        43 6C 65 61 72 20
        72 6E 64 20 65 6E
        61 62 6C 65 73 5E
        32 30 32 38 20 36
        2E 53 65 74 20 6C
        6F 63 20 6E 61 6D
        65 2D 23 5E 32 30
        35 34 31 31 2E 44
        69 61 67 6E 6F 73
        74 69 63 73 5E 32
        31 30 31 32 2E 53
        65 74 20 72 6E 64
        20 65 6E 61 62 6C
        65 73 5E 32 31 32
        38 20 37 2E 53 65
        74 20 54 69 6D 65
        5E 32 31 35 34 31
        32 2E 5E 32 32 30
        31 33 2E 53 65 74
        20 72 65 67 20 74
        61 70 65 20 23 5E
        32 32 32 38 20 38
        2E 44 69 73 62 6C
        2D 65 6E 62 6C 20
        73 68 6F 77 5E 32
        32 35 34 31 33 2E
        5E 32 33 30 31 34
        2E 53 65 74 20 6C
        69 76 20 74 61 70
        65 20 23 5E 32 33
        32 38 20 39 2E 55
        70 6C 6F 61 64 20
        70 72 6F 67 72 61
        6D 5E 32 33 35 34
        31 34 2E 5E 32 34
        30 31 35 2E 52 65
        73 65 74 20 68 69
        73 74 6F 72 79 5E
        32 34 32 38 31 30
        2E 44 65 62 75 67
        67 65 72 5E 32 34
        35 34 31 35 2E 5E
        31 38 34 30
   B1D1 00                 5572         .byte   0x00
                           5573 
   B1D2                    5574 LB1D2:
   B1D2 CE B1 D8      [ 3] 5575         ldx     #LB1D8          ; escape sequence?
   B1D5 7E 8A 1A      [ 3] 5576         jmp     L8A1A  
                           5577 
                           5578 ; ANSI control sequence - Clear Screen and Home Cursor
   B1D8                    5579 LB1D8:
                           5580         ; esc[2J
   B1D8 1B                 5581         .byte   0x1b
   B1D9 5B 32 4A 00        5582         .asciz  '[2J'
                           5583 
   B1DD                    5584 LB1DD:
   B1DD CE 05 A0      [ 3] 5585         ldx     #0x05A0
   B1E0 CC 00 00      [ 3] 5586         ldd     #0x0000
   B1E3 FD 02 9E      [ 5] 5587         std     (0x029E)
   B1E6                    5588 LB1E6:
   B1E6 FC 02 9E      [ 5] 5589         ldd     (0x029E)
   B1E9 C3 00 01      [ 4] 5590         addd    #0x0001
   B1EC FD 02 9E      [ 5] 5591         std     (0x029E)
   B1EF 1A 83 0F A0   [ 5] 5592         cpd     #0x0FA0
   B1F3 24 28         [ 3] 5593         bcc     LB21D  
   B1F5 BD B2 23      [ 6] 5594         jsr     LB223
   B1F8 25 04         [ 3] 5595         bcs     LB1FE  
   B1FA 3F            [14] 5596         swi
   B1FB 20 E9         [ 3] 5597         bra     LB1E6  
   B1FD 39            [ 5] 5598         rts
                           5599 
   B1FE                    5600 LB1FE:
   B1FE A7 00         [ 4] 5601         staa    0,X     
   B200 08            [ 3] 5602         inx
   B201 81 0D         [ 2] 5603         cmpa    #0x0D
   B203 26 02         [ 3] 5604         bne     LB207  
   B205 20 18         [ 3] 5605         bra     LB21F  
   B207                    5606 LB207:
   B207 81 1B         [ 2] 5607         cmpa    #0x1B
   B209 26 02         [ 3] 5608         bne     LB20D  
   B20B 20 10         [ 3] 5609         bra     LB21D  
   B20D                    5610 LB20D:
   B20D 7D 00 B3      [ 6] 5611         tst     (0x00B3)
   B210 27 03         [ 3] 5612         beq     LB215  
   B212 BD 8B 3B      [ 6] 5613         jsr     L8B3B
   B215                    5614 LB215:
   B215 CC 00 00      [ 3] 5615         ldd     #0x0000
   B218 FD 02 9E      [ 5] 5616         std     (0x029E)
   B21B 20 C9         [ 3] 5617         bra     LB1E6  
   B21D                    5618 LB21D:
   B21D 0D            [ 2] 5619         sec
   B21E 39            [ 5] 5620         rts
                           5621 
   B21F                    5622 LB21F:
   B21F 6F 00         [ 6] 5623         clr     0,X     
   B221 0C            [ 2] 5624         clc
   B222 39            [ 5] 5625         rts
                           5626 
   B223                    5627 LB223:
   B223 B6 18 0D      [ 4] 5628         ldaa    SCCCTRLA
   B226 44            [ 2] 5629         lsra
   B227 25 0B         [ 3] 5630         bcs     LB234  
   B229 4F            [ 2] 5631         clra
   B22A B7 18 0D      [ 4] 5632         staa    SCCCTRLA
   B22D 86 30         [ 2] 5633         ldaa    #0x30
   B22F B7 18 0D      [ 4] 5634         staa    SCCCTRLA
   B232 0C            [ 2] 5635         clc
   B233 39            [ 5] 5636         rts
                           5637 
   B234                    5638 LB234:
   B234 86 01         [ 2] 5639         ldaa    #0x01
   B236 B7 18 0D      [ 4] 5640         staa    SCCCTRLA
   B239 86 70         [ 2] 5641         ldaa    #0x70
   B23B B5 18 0D      [ 4] 5642         bita    SCCCTRLA
   B23E 26 05         [ 3] 5643         bne     LB245  
   B240 0D            [ 2] 5644         sec
   B241 B6 18 0F      [ 4] 5645         ldaa    SCCDATAA
   B244 39            [ 5] 5646         rts
                           5647 
   B245                    5648 LB245:
   B245 B6 18 0F      [ 4] 5649         ldaa    SCCDATAA
   B248 86 30         [ 2] 5650         ldaa    #0x30
   B24A B7 18 0C      [ 4] 5651         staa    SCCCTRLB
   B24D 0C            [ 2] 5652         clc
   B24E 39            [ 5] 5653         rts
                           5654 
   B24F                    5655 LB24F:
   B24F 38            [ 5] 5656         pulx
   B250 18 CE 05 A0   [ 4] 5657         ldy     #0x05A0
   B254                    5658 LB254:
   B254 A6 00         [ 4] 5659         ldaa    0,X
   B256 27 11         [ 3] 5660         beq     LB269
   B258 08            [ 3] 5661         inx
   B259 18 A1 00      [ 5] 5662         cmpa    0,Y
   B25C 26 04         [ 3] 5663         bne     LB262
   B25E 18 08         [ 4] 5664         iny
   B260 20 F2         [ 3] 5665         bra     LB254
   B262                    5666 LB262:
   B262 A6 00         [ 4] 5667         ldaa    0,X
   B264 27 07         [ 3] 5668         beq     LB26D
   B266 08            [ 3] 5669         inx
   B267 20 F9         [ 3] 5670         bra     LB262
   B269                    5671 LB269:
   B269 08            [ 3] 5672         inx
   B26A 3C            [ 4] 5673         pshx
   B26B 0C            [ 2] 5674         clc
   B26C 39            [ 5] 5675         rts
   B26D                    5676 LB26D:
   B26D 08            [ 3] 5677         inx
   B26E 3C            [ 4] 5678         pshx
   B26F 0D            [ 2] 5679         sec
   B270 39            [ 5] 5680         rts
                           5681 
   B271                    5682 LB271:
   B271 CE 05 A0      [ 3] 5683         ldx     #0x05A0
   B274                    5684 LB274:
   B274 A6 00         [ 4] 5685         ldaa    0,X
   B276 08            [ 3] 5686         inx
   B277 81 0D         [ 2] 5687         cmpa    #0x0D
   B279 26 F9         [ 3] 5688         bne     LB274
   B27B 09            [ 3] 5689         dex
   B27C 09            [ 3] 5690         dex
   B27D A6 00         [ 4] 5691         ldaa    0,X
   B27F 09            [ 3] 5692         dex
   B280 80 30         [ 2] 5693         suba    #0x30
   B282 97 B2         [ 3] 5694         staa    (0x00B2)
   B284 8C 05 9F      [ 4] 5695         cpx     #0x059F
   B287 27 0B         [ 3] 5696         beq     LB294
   B289 A6 00         [ 4] 5697         ldaa    0,X
   B28B 09            [ 3] 5698         dex
   B28C 80 30         [ 2] 5699         suba    #0x30
   B28E C6 0A         [ 2] 5700         ldab    #0x0A
   B290 3D            [10] 5701         mul
   B291 17            [ 2] 5702         tba
   B292 9B B2         [ 3] 5703         adda    (0x00B2)
   B294                    5704 LB294:
   B294 39            [ 5] 5705         rts
                           5706 
   B295                    5707 LB295:
   B295 59 6F 75 20 68 61  5708         .asciz  'You have selected #1'
        76 65 20 73 65 6C
        65 63 74 65 64 20
        23 31 00
   B2AA                    5709 LB2AA:
   B2AA 59 6F 75 20 68 61  5710         .asciz  'You have selected #11'
        76 65 20 73 65 6C
        65 63 74 65 64 20
        23 31 31 00
                           5711 
   B2C0                    5712 LB2C0:
   B2C0 CE B2 C7      [ 3] 5713         ldx     #LB2C7          ; Table with compressed ANSI cursor controls
   B2C3 BD 8A 1A      [ 6] 5714         jsr     L8A1A  
   B2C6 39            [ 5] 5715         rts
                           5716 
   B2C7                    5717 LB2C7:
   B2C7 5E 32 30 30 31 25  5718         .asciz  "^2001%^2101%^2201%^2301%^2401%^2001"
        5E 32 31 30 31 25
        5E 32 32 30 31 25
        5E 32 33 30 31 25
        5E 32 34 30 31 25
        5E 32 30 30 31 00
                           5719 
                           5720 ; Random movement tables
                           5721 
                           5722 ; board 1
   B2EB                    5723 LB2EB:
   B2EB FA 20 FA 20 F6 22  5724         .byte   0xfa,0x20,0xfa,0x20,0xf6,0x22,0xf5,0x20
        F5 20
   B2F3 F5 20 F3 22 F2 20  5725         .byte   0xf5,0x20,0xf3,0x22,0xf2,0x20,0xe5,0x22
        E5 22
   B2FB E5 22 E2 20 D2 20  5726         .byte   0xe5,0x22,0xe2,0x20,0xd2,0x20,0xbe,0x00
        BE 00
   B303 BC 22 BB 30 B9 32  5727         .byte   0xbc,0x22,0xbb,0x30,0xb9,0x32,0xb9,0x32
        B9 32
   B30B B7 30 B6 32 B5 30  5728         .byte   0xb7,0x30,0xb6,0x32,0xb5,0x30,0xb4,0x32
        B4 32
   B313 B4 32 B3 20 B3 20  5729         .byte   0xb4,0x32,0xb3,0x20,0xb3,0x20,0xb1,0xa0
        B1 A0
   B31B B1 A0 B0 A2 AF A0  5730         .byte   0xb1,0xa0,0xb0,0xa2,0xaf,0xa0,0xaf,0xa6
        AF A6
   B323 AE A0 AE A6 AD A4  5731         .byte   0xae,0xa0,0xae,0xa6,0xad,0xa4,0xac,0xa0
        AC A0
   B32B AC A0 AB A0 AA A0  5732         .byte   0xac,0xa0,0xab,0xa0,0xaa,0xa0,0xaa,0xa0
        AA A0
   B333 A2 80 A0 A0 A0 A0  5733         .byte   0xa2,0x80,0xa0,0xa0,0xa0,0xa0,0x8d,0x80
        8D 80
   B33B 8A A0 7E 80 7B A0  5734         .byte   0x8a,0xa0,0x7e,0x80,0x7b,0xa0,0x79,0xa4
        79 A4
   B343 78 A0 77 A4 76 A0  5735         .byte   0x78,0xa0,0x77,0xa4,0x76,0xa0,0x75,0xa4
        75 A4
   B34B 74 A0 73 A4 72 A0  5736         .byte   0x74,0xa0,0x73,0xa4,0x72,0xa0,0x71,0xa4
        71 A4
   B353 70 A0 6F A4 6E A0  5737         .byte   0x70,0xa0,0x6f,0xa4,0x6e,0xa0,0x6d,0xa4
        6D A4
   B35B 6C A0 69 80 69 80  5738         .byte   0x6c,0xa0,0x69,0x80,0x69,0x80,0x67,0xa0
        67 A0
   B363 5E 20 58 24 57 20  5739         .byte   0x5e,0x20,0x58,0x24,0x57,0x20,0x57,0x20
        57 20
   B36B 56 24 55 20 54 24  5740         .byte   0x56,0x24,0x55,0x20,0x54,0x24,0x54,0x24
        54 24
   B373 53 20 52 24 52 24  5741         .byte   0x53,0x20,0x52,0x24,0x52,0x24,0x50,0x20
        50 20
   B37B 4F 24 4E 20 4D 24  5742         .byte   0x4f,0x24,0x4e,0x20,0x4d,0x24,0x4c,0x20
        4C 20
   B383 4C 20 4B 24 4A 20  5743         .byte   0x4c,0x20,0x4b,0x24,0x4a,0x20,0x49,0x20
        49 20
   B38B 49 00 48 20 47 20  5744         .byte   0x49,0x00,0x48,0x20,0x47,0x20,0x47,0x20
        47 20
   B393 46 20 45 24 45 24  5745         .byte   0x46,0x20,0x45,0x24,0x45,0x24,0x44,0x20
        44 20
   B39B 42 20 42 20 37 04  5746         .byte   0x42,0x20,0x42,0x20,0x37,0x04,0x35,0x20
        35 20
   B3A3 2E 04 2E 04 2D 20  5747         .byte   0x2e,0x04,0x2e,0x04,0x2d,0x20,0x23,0x24
        23 24
   B3AB 21 20 17 24 13 00  5748         .byte   0x21,0x20,0x17,0x24,0x13,0x00,0x11,0x24
        11 24
   B3B3 10 30 07 34 06 30  5749         .byte   0x10,0x30,0x07,0x34,0x06,0x30,0x05,0x30
        05 30
   B3BB FF FF              5750         .byte   0xff,0xff
                           5751 
                           5752 ; board 2
   B3BD                    5753 LB3BD:
   B3BD D7 22 D5 20 C9 22  5754         .byte   0xd7,0x22,0xd5,0x20,0xc9,0x22,0xc7,0x20
        C7 20
   B3C5 C4 24 C3 20 C2 24  5755         .byte   0xc4,0x24,0xc3,0x20,0xc2,0x24,0xc1,0x20
        C1 20
   B3CD BF 24 BF 24 BE 20  5756         .byte   0xbf,0x24,0xbf,0x24,0xbe,0x20,0xbd,0x24
        BD 24
   B3D5 BC 20 BB 24 BA 20  5757         .byte   0xbc,0x20,0xbb,0x24,0xba,0x20,0xb9,0x20
        B9 20
   B3DD B8 24 B7 20 B4 00  5758         .byte   0xb8,0x24,0xb7,0x20,0xb4,0x00,0xb4,0x00
        B4 00
   B3E5 B2 20 A9 20 A3 20  5759         .byte   0xb2,0x20,0xa9,0x20,0xa3,0x20,0xa2,0x20
        A2 20
   B3ED A1 20 A0 20 A0 20  5760         .byte   0xa1,0x20,0xa0,0x20,0xa0,0x20,0x9f,0x20
        9F 20
   B3F5 9F 20 9E 20 9D 24  5761         .byte   0x9f,0x20,0x9e,0x20,0x9d,0x24,0x9d,0x24
        9D 24
   B3FD 9B 20 9A 24 99 20  5762         .byte   0x9b,0x20,0x9a,0x24,0x99,0x20,0x98,0x20
        98 20
   B405 97 24 97 24 95 20  5763         .byte   0x97,0x24,0x97,0x24,0x95,0x20,0x95,0x20
        95 20
   B40D 94 00 94 00 93 20  5764         .byte   0x94,0x00,0x94,0x00,0x93,0x20,0x92,0x00
        92 00
   B415 92 00 91 20 90 20  5765         .byte   0x92,0x00,0x91,0x20,0x90,0x20,0x90,0x20
        90 20
   B41D 8F 20 8D 20 8D 20  5766         .byte   0x8f,0x20,0x8d,0x20,0x8d,0x20,0x81,0x00
        81 00
   B425 7F 20 79 00 79 00  5767         .byte   0x7f,0x20,0x79,0x00,0x79,0x00,0x78,0x20
        78 20
   B42D 76 20 6B 00 69 20  5768         .byte   0x76,0x20,0x6b,0x00,0x69,0x20,0x5e,0x00
        5E 00
   B435 5C 20 5B 30 52 10  5769         .byte   0x5c,0x20,0x5b,0x30,0x52,0x10,0x51,0x30
        51 30
   B43D 50 30 50 30 4F 20  5770         .byte   0x50,0x30,0x50,0x30,0x4f,0x20,0x4e,0x20
        4E 20
   B445 4E 20 4D 20 46 A0  5771         .byte   0x4e,0x20,0x4d,0x20,0x46,0xa0,0x45,0xa0
        45 A0
   B44D 3D A0 3D A0 39 20  5772         .byte   0x3d,0xa0,0x3d,0xa0,0x39,0x20,0x2a,0x00
        2A 00
   B455 28 20 1E 00 1C 22  5773         .byte   0x28,0x20,0x1e,0x00,0x1c,0x22,0x1c,0x22
        1C 22
   B45D 1B 20 1A 22 19 20  5774         .byte   0x1b,0x20,0x1a,0x22,0x19,0x20,0x18,0x22
        18 22
   B465 18 22 16 20 15 22  5775         .byte   0x18,0x22,0x16,0x20,0x15,0x22,0x15,0x22
        15 22
   B46D 14 A0 13 A2 11 A0  5776         .byte   0x14,0xa0,0x13,0xa2,0x11,0xa0,0xff,0xff
        FF FF
                           5777 
                           5778 ; board 4
   B475                    5779 LB475:
   B475 BE 00 BC 22 BB 30  5780         .byte   0xbe,0x00,0xbc,0x22,0xbb,0x30,0xb9,0x32
        B9 32
   B47D B9 32 B7 30 B6 32  5781         .byte   0xb9,0x32,0xb7,0x30,0xb6,0x32,0xb5,0x30
        B5 30
   B485 B4 32 B4 32 B3 20  5782         .byte   0xb4,0x32,0xb4,0x32,0xb3,0x20,0xb3,0x20
        B3 20
   B48D B1 A0 B1 A0 B0 A2  5783         .byte   0xb1,0xa0,0xb1,0xa0,0xb0,0xa2,0xaf,0xa0
        AF A0
   B495 AF A6 AE A0 AE A6  5784         .byte   0xaf,0xa6,0xae,0xa0,0xae,0xa6,0xad,0xa4
        AD A4
   B49D AC A0 AC A0 AB A0  5785         .byte   0xac,0xa0,0xac,0xa0,0xab,0xa0,0xaa,0xa0
        AA A0
   B4A5 AA A0 A2 80 A0 A0  5786         .byte   0xaa,0xa0,0xa2,0x80,0xa0,0xa0,0xa0,0xa0
        A0 A0
   B4AD 8D 80 8A A0 7E 80  5787         .byte   0x8d,0x80,0x8a,0xa0,0x7e,0x80,0x7b,0xa0
        7B A0
   B4B5 79 A4 78 A0 77 A4  5788         .byte   0x79,0xa4,0x78,0xa0,0x77,0xa4,0x76,0xa0
        76 A0
   B4BD 75 A4 74 A0 73 A4  5789         .byte   0x75,0xa4,0x74,0xa0,0x73,0xa4,0x72,0xa0
        72 A0
   B4C5 71 A4 70 A0 6F A4  5790         .byte   0x71,0xa4,0x70,0xa0,0x6f,0xa4,0x6e,0xa0
        6E A0
   B4CD 6D A4 6C A0 69 80  5791         .byte   0x6d,0xa4,0x6c,0xa0,0x69,0x80,0x69,0x80
        69 80
   B4D5 67 A0 5E 20 58 24  5792         .byte   0x67,0xa0,0x5e,0x20,0x58,0x24,0x57,0x20
        57 20
   B4DD 57 20 56 24 55 20  5793         .byte   0x57,0x20,0x56,0x24,0x55,0x20,0x54,0x24
        54 24
   B4E5 54 24 53 20 52 24  5794         .byte   0x54,0x24,0x53,0x20,0x52,0x24,0x52,0x24
        52 24
   B4ED 50 20 4F 24 4E 20  5795         .byte   0x50,0x20,0x4f,0x24,0x4e,0x20,0x4d,0x24
        4D 24
   B4F5 4C 20 4C 20 4B 24  5796         .byte   0x4c,0x20,0x4c,0x20,0x4b,0x24,0x4a,0x20
        4A 20
   B4FD 49 20 49 00 48 20  5797         .byte   0x49,0x20,0x49,0x00,0x48,0x20,0x47,0x20
        47 20
   B505 47 20 46 20 45 24  5798         .byte   0x47,0x20,0x46,0x20,0x45,0x24,0x45,0x24
        45 24
   B50D 44 20 42 20 42 20  5799         .byte   0x44,0x20,0x42,0x20,0x42,0x20,0x37,0x04
        37 04
   B515 35 20 2E 04 2E 04  5800         .byte   0x35,0x20,0x2e,0x04,0x2e,0x04,0x2d,0x20
        2D 20
   B51D 23 24 21 20 17 24  5801         .byte   0x23,0x24,0x21,0x20,0x17,0x24,0x13,0x00
        13 00
   B525 11 24 10 30 07 34  5802         .byte   0x11,0x24,0x10,0x30,0x07,0x34,0x06,0x30
        06 30
   B52D 05 30 FF FF        5803         .byte   0x05,0x30,0xff,0xff
                           5804 
                           5805 ; board 3
   B531                    5806 LB531:
   B531 CD 20 CC 20 CB 20  5807         .byte   0xcd,0x20,0xcc,0x20,0xcb,0x20,0xcb,0x20
        CB 20
   B539 CA 00 C9 20 C9 20  5808         .byte   0xca,0x00,0xc9,0x20,0xc9,0x20,0xc8,0x20
        C8 20
   B541 C1 A0 C0 A0 B8 A0  5809         .byte   0xc1,0xa0,0xc0,0xa0,0xb8,0xa0,0xb8,0x20
        B8 20
   B549 B4 20 A6 00 A4 20  5810         .byte   0xb4,0x20,0xa6,0x00,0xa4,0x20,0x99,0x00
        99 00
   B551 97 22 97 22 96 20  5811         .byte   0x97,0x22,0x97,0x22,0x96,0x20,0x95,0x22
        95 22
   B559 94 20 93 22 93 22  5812         .byte   0x94,0x20,0x93,0x22,0x93,0x22,0x91,0x20
        91 20
   B561 90 20 90 20 8D A0  5813         .byte   0x90,0x20,0x90,0x20,0x8d,0xa0,0x8c,0xa0
        8C A0
   B569 7D A2 7D A2 7B A0  5814         .byte   0x7d,0xa2,0x7d,0xa2,0x7b,0xa0,0x7b,0xa0
        7B A0
   B571 79 A2 79 A2 77 A0  5815         .byte   0x79,0xa2,0x79,0xa2,0x77,0xa0,0x77,0xa0
        77 A0
   B579 76 80 75 A0 6E 20  5816         .byte   0x76,0x80,0x75,0xa0,0x6e,0x20,0x67,0x24
        67 24
   B581 66 20 65 24 64 20  5817         .byte   0x66,0x20,0x65,0x24,0x64,0x20,0x63,0x24
        63 24
   B589 63 24 61 20 60 24  5818         .byte   0x63,0x24,0x61,0x20,0x60,0x24,0x5f,0x20
        5F 20
   B591 5E 20 5D 24 5C 20  5819         .byte   0x5e,0x20,0x5d,0x24,0x5c,0x20,0x5b,0x24
        5B 24
   B599 5A 20 59 24 58 20  5820         .byte   0x5a,0x20,0x59,0x24,0x58,0x20,0x56,0x20
        56 20
   B5A1 55 04 54 00 53 24  5821         .byte   0x55,0x04,0x54,0x00,0x53,0x24,0x52,0x20
        52 20
   B5A9 52 20 4F 24 4F 24  5822         .byte   0x52,0x20,0x4f,0x24,0x4f,0x24,0x4e,0x30
        4E 30
   B5B1 4D 30 47 10 45 30  5823         .byte   0x4d,0x30,0x47,0x10,0x45,0x30,0x35,0x30
        35 30
   B5B9 33 10 31 30 31 30  5824         .byte   0x33,0x10,0x31,0x30,0x31,0x30,0x1d,0x20
        1D 20
   B5C1 FF FF              5825         .byte   0xff,0xff
                           5826 
                           5827 ; board 5
   B5C3                    5828 LB5C3:
   B5C3 A9 20 A3 20 A2 20  5829         .byte   0xa9,0x20,0xa3,0x20,0xa2,0x20,0xa1,0x20
        A1 20
   B5CB A0 20 A0 20 9F 20  5830         .byte   0xa0,0x20,0xa0,0x20,0x9f,0x20,0x9f,0x20
        9F 20
   B5D3 9E 20 9D 24 9D 24  5831         .byte   0x9e,0x20,0x9d,0x24,0x9d,0x24,0x9b,0x20
        9B 20
   B5DB 9A 24 99 20 98 20  5832         .byte   0x9a,0x24,0x99,0x20,0x98,0x20,0x97,0x24
        97 24
   B5E3 97 24 95 20 95 20  5833         .byte   0x97,0x24,0x95,0x20,0x95,0x20,0x94,0x00
        94 00
   B5EB 94 00 93 20 92 00  5834         .byte   0x94,0x00,0x93,0x20,0x92,0x00,0x92,0x00
        92 00
   B5F3 91 20 90 20 90 20  5835         .byte   0x91,0x20,0x90,0x20,0x90,0x20,0x8f,0x20
        8F 20
   B5FB 8D 20 8D 20 81 00  5836         .byte   0x8d,0x20,0x8d,0x20,0x81,0x00,0x7f,0x20
        7F 20
   B603 79 00 79 00 78 20  5837         .byte   0x79,0x00,0x79,0x00,0x78,0x20,0x76,0x20
        76 20
   B60B 6B 00 69 20 5E 00  5838         .byte   0x6b,0x00,0x69,0x20,0x5e,0x00,0x5c,0x20
        5C 20
   B613 5B 30 52 10 51 30  5839         .byte   0x5b,0x30,0x52,0x10,0x51,0x30,0x50,0x30
        50 30
   B61B 50 30 4F 20 4E 20  5840         .byte   0x50,0x30,0x4f,0x20,0x4e,0x20,0x4e,0x20
        4E 20
   B623 4D 20 46 A0 45 A0  5841         .byte   0x4d,0x20,0x46,0xa0,0x45,0xa0,0x3d,0xa0
        3D A0
   B62B 3D A0 39 20 2A 00  5842         .byte   0x3d,0xa0,0x39,0x20,0x2a,0x00,0x28,0x20
        28 20
   B633 1E 00 1C 22 1C 22  5843         .byte   0x1e,0x00,0x1c,0x22,0x1c,0x22,0x1b,0x20
        1B 20
   B63B 1A 22 19 20 18 22  5844         .byte   0x1a,0x22,0x19,0x20,0x18,0x22,0x18,0x22
        18 22
   B643 16 20 15 22 15 22  5845         .byte   0x16,0x20,0x15,0x22,0x15,0x22,0x14,0xa0
        14 A0
   B64B 13 A2 11 A0        5846         .byte   0x13,0xa2,0x11,0xa0
                           5847 
                           5848 ; All empty (0xFFs) in this gap
                           5849 
   F780                    5850         .org    0xF780
                           5851 
                           5852 ; Two Tables used by data protocol handler
                           5853 
   F780                    5854 LF780:
   F780 57 0B 00 00 00 00  5855         .byte   0x57,0x0b,0x00,0x00,0x00,0x00,0x08,0x00
        08 00
   F788 00 00 20 00 00 00  5856         .byte   0x00,0x00,0x20,0x00,0x00,0x00,0x80,0x00
        80 00
   F790 00 00 00 00 00 04  5857         .byte   0x00,0x00,0x00,0x00,0x00,0x04,0x00,0x00
        00 00
   F798 00 10 00 00 00 00  5858         .byte   0x00,0x10,0x00,0x00,0x00,0x00,0x00,0x00
        00 00
                           5859 
   F7A0                    5860 LF7A0:
   F7A0 40 12 20 09 80 24  5861         .byte   0x40,0x12,0x20,0x09,0x80,0x24,0x02,0x00
        02 00
   F7A8 40 12 20 09 80 24  5862         .byte   0x40,0x12,0x20,0x09,0x80,0x24,0x04,0x00
        04 00
   F7B0 00 00 00 00 00 00  5863         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00
   F7B8 00 00 00 00 08 00  5864         .byte   0x00,0x00,0x00,0x00,0x08,0x00,0x00,0x00
        00 00
                           5865 
   F7C0                    5866 LF7C0:
   F7C0 00                 5867         .byte   0x00
                           5868 ;
                           5869 ; All empty (0xFFs) in this gap
                           5870 ;
   F800                    5871         .org    0xF800
                           5872 ; Reset
   F800                    5873 RESET:
   F800 0F            [ 2] 5874         sei                     ; disable interrupts
   F801 86 03         [ 2] 5875         ldaa    #0x03
   F803 B7 10 24      [ 4] 5876         staa    TMSK2           ; disable irqs, set prescaler to 16
   F806 86 80         [ 2] 5877         ldaa    #0x80
   F808 B7 10 22      [ 4] 5878         staa    TMSK1           ; enable OC1 irq
   F80B 86 FE         [ 2] 5879         ldaa    #0xFE
   F80D B7 10 35      [ 4] 5880         staa    BPROT           ; protect everything except $xE00-$xE1F
   F810 96 07         [ 3] 5881         ldaa    UNLOCK          ;
   F812 81 DB         [ 2] 5882         cmpa    #0xDB           ; special unprotect mode???
   F814 26 06         [ 3] 5883         bne     LF81C           ; if not, jump ahead
   F816 7F 10 35      [ 6] 5884         clr     BPROT           ; else unprotect everything
   F819 7F 00 07      [ 6] 5885         clr     UNLOCK          ; reset special unprotect mode???
   F81C                    5886 LF81C:
   F81C 8E 01 FF      [ 3] 5887         lds     #0x01FF         ; init SP
   F81F 86 A5         [ 2] 5888         ldaa    #0xA5
   F821 B7 10 5D      [ 4] 5889         staa    CSCTL           ; enable external IO:
                           5890                                 ; IO1EN,  BUSSEL, active LOW
                           5891                                 ; IO2EN,  PIA/SCCSEL, active LOW
                           5892                                 ; CSPROG, ROMSEL priority over RAMSEL 
                           5893                                 ; CSPROG, ROMSEL enabled, 32K, $8000-$FFFF
   F824 86 01         [ 2] 5894         ldaa    #0x01
   F826 B7 10 5F      [ 4] 5895         staa    CSGSIZ          ; CSGEN,  RAMSEL active low
                           5896                                 ; CSGEN,  RAMSEL 32K
   F829 86 00         [ 2] 5897         ldaa    #0x00
   F82B B7 10 5E      [ 4] 5898         staa    CSGADR          ; CSGEN,  RAMSEL = $0000-$7FFF (except internal regs)
   F82E 86 F0         [ 2] 5899         ldaa    #0xF0
   F830 B7 10 5C      [ 4] 5900         staa    CSSTRH          ; 3 cycle clock stretching on BUSSEL and LCRS
   F833 7F 00 00      [ 6] 5901         clr     RAMFAIL         ; ????? Done with basic init?
                           5902 
                           5903 ; Initialize Main PIA
   F836 86 30         [ 2] 5904         ldaa    #0x30           ;
   F838 B7 18 05      [ 4] 5905         staa    PIA0CRA         ; control register A, CA2=0, sel DDRA
   F83B B7 18 07      [ 4] 5906         staa    PIA0CRB         ; control register B, CB2=0, sel DDRB
   F83E 86 FF         [ 2] 5907         ldaa    #0xFF
   F840 B7 18 06      [ 4] 5908         staa    PIA0DDRB        ; select B0-B7 to be outputs
   F843 86 78         [ 2] 5909         ldaa    #0x78           ;
   F845 B7 18 04      [ 4] 5910         staa    PIA0DDRA        ; select A3-A6 to be outputs
   F848 86 34         [ 2] 5911         ldaa    #0x34           ;
   F84A B7 18 05      [ 4] 5912         staa    PIA0CRA         ; select output register A
   F84D B7 18 07      [ 4] 5913         staa    PIA0CRB         ; select output register B
   F850 C6 FF         [ 2] 5914         ldab    #0xFF
   F852 BD F9 C5      [ 6] 5915         jsr     BUTNLIT         ; turn on all button lights
   F855 20 13         [ 3] 5916         bra     LF86A           ; jump past data table
                           5917 
                           5918 ; data table for aux serial config
   F857                    5919 LF857:
   F857 09 4A              5920         .byte   0x09,0x4a       ; channel reset B, MIE off, DLC on, no vector
   F859 01 10              5921         .byte   0x01,0x10       ; irq on all character received
   F85B 0C 18              5922         .byte   0x0c,0x18       ; Lower byte of time constant
   F85D 0D 00              5923         .byte   0x0d,0x00       ; Upper byte of time constant
   F85F 04 44              5924         .byte   0x04,0x44       ; X16 clock mode, 8-bit sync char, 1 stop bit, no parity
   F861 0E 63              5925         .byte   0x0e,0x63       ; Disable DPLL, BR enable & source
   F863 05 68              5926         .byte   0x05,0x68       ; No DTR/RTS, Tx 8 bits/char, Tx enable
   F865 0B 56              5927         .byte   0x0b,0x56       ; Rx & Tx & TRxC clk from BR gen
   F867 03 C1              5928         .byte   0x03,0xc1       ; Rx 8 bits/char, Rx Enable
                           5929         ;   tc = 4Mhz / (2 * DesiredRate * BRClockPeriod) - 2
                           5930         ;   DesiredRate=~4800 bps with tc=0x18 and BRClockPeriod=16
   F869 FF                 5931         .byte   0xff            ; end of table marker
                           5932 
                           5933 ; init SCC (8530), aux serial config
   F86A                    5934 LF86A:
   F86A CE F8 57      [ 3] 5935         ldx     #LF857
   F86D                    5936 LF86D:
   F86D A6 00         [ 4] 5937         ldaa    0,X
   F86F 81 FF         [ 2] 5938         cmpa    #0xFF
   F871 27 06         [ 3] 5939         beq     LF879
   F873 B7 18 0D      [ 4] 5940         staa    SCCCTRLA
   F876 08            [ 3] 5941         inx
   F877 20 F4         [ 3] 5942         bra     LF86D
                           5943 
                           5944 ; Setup normal SCI, 8 data bits, 1 stop bit
                           5945 ; Interrupts disabled, Transmitter and Receiver enabled
                           5946 ; prescaler = /13, SCR=/2, rate = 9600 baud at 16Mhz clock
                           5947 
   F879                    5948 LF879:
   F879 86 00         [ 2] 5949         ldaa    #0x00
   F87B B7 10 2C      [ 4] 5950         staa    SCCR1
   F87E 86 0C         [ 2] 5951         ldaa    #0x0C
   F880 B7 10 2D      [ 4] 5952         staa    SCCR2
   F883 86 31         [ 2] 5953         ldaa    #0x31
   F885 B7 10 2B      [ 4] 5954         staa    BAUD
                           5955 
                           5956 ; Initialize all RAM vectors to RTI: 
                           5957 ; Opcode 0x3b into vectors at 0x0100 through 0x0139
                           5958 
   F888 CE 01 00      [ 3] 5959         ldx     #0x0100
   F88B 86 3B         [ 2] 5960         ldaa    #0x3B           ; RTI opcode
   F88D                    5961 LF88D:
   F88D A7 00         [ 4] 5962         staa    0,X
   F88F 08            [ 3] 5963         inx
   F890 08            [ 3] 5964         inx
   F891 08            [ 3] 5965         inx
   F892 8C 01 3C      [ 4] 5966         cpx     #0x013C
   F895 25 F6         [ 3] 5967         bcs     LF88D
   F897 C6 F0         [ 2] 5968         ldab    #0xF0
   F899 F7 18 04      [ 4] 5969         stab    PIA0PRA         ; enable LCD backlight, disable RESET button light
   F89C 86 7E         [ 2] 5970         ldaa    #0x7E
   F89E 97 03         [ 3] 5971         staa    MONJMP          ; Put a jump instruction here???
                           5972 
                           5973 ; Non-destructive ram test:
                           5974 ;
                           5975 ; HC11 Internal RAM: 0x0000-0x3ff
                           5976 ; External NVRAM:    0x2000-0x7fff
                           5977 ;
                           5978 ; Note:
                           5979 ; External NVRAM:    0x0400-0xfff is also available, but not tested
                           5980 
   F8A0 CE 00 00      [ 3] 5981         ldx     #0x0000
   F8A3                    5982 LF8A3:
   F8A3 E6 00         [ 4] 5983         ldab    0,X             ; save value
   F8A5 86 55         [ 2] 5984         ldaa    #0x55
   F8A7 A7 00         [ 4] 5985         staa    0,X
   F8A9 A1 00         [ 4] 5986         cmpa    0,X
   F8AB 26 19         [ 3] 5987         bne     LF8C6
   F8AD 49            [ 2] 5988         rola
   F8AE A7 00         [ 4] 5989         staa    0,X
   F8B0 A1 00         [ 4] 5990         cmpa    0,X
   F8B2 26 12         [ 3] 5991         bne     LF8C6
   F8B4 E7 00         [ 4] 5992         stab    0,X             ; restore value
   F8B6 08            [ 3] 5993         inx
   F8B7 8C 04 00      [ 4] 5994         cpx     #0x0400
   F8BA 26 03         [ 3] 5995         bne     LF8BF
   F8BC CE 20 00      [ 3] 5996         ldx     #0x2000
   F8BF                    5997 LF8BF:  
   F8BF 8C 80 00      [ 4] 5998         cpx     #0x8000
   F8C2 26 DF         [ 3] 5999         bne     LF8A3
   F8C4 20 04         [ 3] 6000         bra     LF8CA
                           6001 
   F8C6                    6002 LF8C6:
   F8C6 86 01         [ 2] 6003         ldaa    #0x01           ; Mark Failed RAM test
   F8C8 97 00         [ 3] 6004         staa    RAMFAIL
                           6005 ; 
   F8CA                    6006 LF8CA:
   F8CA C6 01         [ 2] 6007         ldab    #0x01
   F8CC BD F9 95      [ 6] 6008         jsr     DIAGDGT         ; write digit 1 to diag display
   F8CF B6 10 35      [ 4] 6009         ldaa    BPROT  
   F8D2 26 0F         [ 3] 6010         bne     LF8E3           ; if something is protected, jump ahead
   F8D4 B6 30 00      [ 4] 6011         ldaa    (0x3000)        ; NVRAM
   F8D7 81 7E         [ 2] 6012         cmpa    #0x7E
   F8D9 26 08         [ 3] 6013         bne     LF8E3           ; if no JMP opcode at 0x3000, skip the NVRAM hook
                           6014 
                           6015 ; NVRAM hook: EEPROM unprotected and a JMP at 0x3000
   F8DB C6 0E         [ 2] 6016         ldab    #0x0E
   F8DD BD F9 95      [ 6] 6017         jsr     DIAGDGT         ; write digit E to diag display
   F8E0 7E 30 00      [ 3] 6018         jmp     (0x3000)        ; jump to routine in NVRAM
                           6019 
                           6020 ; checking for serial connection
                           6021 
   F8E3                    6022 LF8E3:
   F8E3 CE F0 00      [ 3] 6023         ldx     #0xF000         ; timeout counter
   F8E6                    6024 LF8E6:
   F8E6 01            [ 2] 6025         nop
   F8E7 01            [ 2] 6026         nop
   F8E8 09            [ 3] 6027         dex
   F8E9 27 0B         [ 3] 6028         beq     LF8F6           ; if time is up, jump ahead
   F8EB BD F9 45      [ 6] 6029         jsr     SERIALR         ; else read serial data if available
   F8EE 24 F6         [ 3] 6030         bcc     LF8E6           ; if no data available, loop
   F8F0 81 1B         [ 2] 6031         cmpa    #0x1B           ; if serial data was read, is it an ESC?
   F8F2 27 29         [ 3] 6032         beq     LF91D           ; if so, warm-start MINI-MON
   F8F4 20 F0         [ 3] 6033         bra     LF8E6           ; else loop
   F8F6                    6034 LF8F6:
   F8F6 B6 80 00      [ 4] 6035         ldaa    L8000           ; is there a JMP opcode at 0x8000 (regular ROM)?
   F8F9 81 7E         [ 2] 6036         cmpa    #0x7E        
   F8FB 26 0B         [ 3] 6037         bne     MINIMON         ; if not, jump ahead
                           6038 
   F8FD C6 0A         [ 2] 6039         ldab    #0x0A
   F8FF BD F9 95      [ 6] 6040         jsr     DIAGDGT         ; else write digit A to diag display
                           6041 
   F902 BD 80 00      [ 6] 6042         jsr     L8000           ; call the main program
   F905 0F            [ 2] 6043         sei                     ; if we ever come return, just loop and do it all again
   F906 20 EE         [ 3] 6044         bra     LF8F6
                           6045 
                           6046 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6047 
   F908                    6048 MINIMON:
   F908 C6 10         [ 2] 6049         ldab    #0x10           ; not a regular rom
   F90A BD F9 95      [ 6] 6050         jsr     DIAGDGT         ; blank the diag display
                           6051 
   F90D BD F9 D8      [ 6] 6052         jsr     SERMSGW         ; cold start MINI-MON with banner
   F910 4D 49 4E 49 2D 4D  6053         .ascis  'MINI-MON'
        4F CE
                           6054 
   F918 C6 10         [ 2] 6055         ldab    #0x10
   F91A BD F9 95      [ 6] 6056         jsr     DIAGDGT         ; blank the diag display
                           6057 
   F91D                    6058 LF91D:
   F91D 7F 00 05      [ 6] 6059         clr     MONADDR+1
   F920 7F 00 04      [ 6] 6060         clr     MONADDR
   F923 7F 00 02      [ 6] 6061         clr     MONMODE
   F926 7F 00 06      [ 6] 6062         clr     MONDATA
                           6063 
   F929 BD F9 D8      [ 6] 6064         jsr     SERMSGW
   F92C 0D 0A BE           6065         .ascis  '\r\n>'
                           6066 
                           6067 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6068 
                           6069 ; convert A to 2 hex digits and transmit
   F92F                    6070 SERHEXW:
   F92F 36            [ 3] 6071         psha
   F930 44            [ 2] 6072         lsra
   F931 44            [ 2] 6073         lsra
   F932 44            [ 2] 6074         lsra
   F933 44            [ 2] 6075         lsra
   F934 BD F9 38      [ 6] 6076         jsr     LF938
   F937 32            [ 4] 6077         pula
   F938                    6078 LF938:
   F938 84 0F         [ 2] 6079         anda    #0x0F
   F93A 8A 30         [ 2] 6080         oraa    #0x30
   F93C 81 3A         [ 2] 6081         cmpa    #0x3A
   F93E 25 02         [ 3] 6082         bcs     LF942
   F940 8B 07         [ 2] 6083         adda    #0x07
   F942                    6084 LF942:
   F942 7E F9 6F      [ 3] 6085         jmp     SERIALW
                           6086 
                           6087 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6088 
                           6089 ; serial read non-blocking
   F945                    6090 SERIALR:
   F945 B6 10 2E      [ 4] 6091         ldaa    SCSR  
   F948 85 20         [ 2] 6092         bita    #0x20
   F94A 26 09         [ 3] 6093         bne     LF955
   F94C 0C            [ 2] 6094         clc
   F94D 39            [ 5] 6095         rts
                           6096 
                           6097 ; serial blocking read
   F94E                    6098 SERBLKR:
   F94E B6 10 2E      [ 4] 6099         ldaa    SCSR            ; read serial status
   F951 85 20         [ 2] 6100         bita    #0x20
   F953 27 F9         [ 3] 6101         beq     SERBLKR         ; if RDRF=0, loop
                           6102 
                           6103 ; read serial data, (assumes it's ready)
   F955                    6104 LF955:
   F955 B6 10 2E      [ 4] 6105         ldaa    SCSR            ; read serial status
   F958 85 02         [ 2] 6106         bita    #0x02
   F95A 26 09         [ 3] 6107         bne     LF965           ; if FE=1, clear it
   F95C 85 08         [ 2] 6108         bita    #0x08
   F95E 26 05         [ 3] 6109         bne     LF965           ; if OR=1, clear it
   F960 B6 10 2F      [ 4] 6110         ldaa    SCDR            ; otherwise, good data
   F963 0D            [ 2] 6111         sec
   F964 39            [ 5] 6112         rts
                           6113 
   F965                    6114 LF965:
   F965 B6 10 2F      [ 4] 6115         ldaa    SCDR            ; clear any error
   F968 86 2F         [ 2] 6116         ldaa    #0x2F           ; '/'   
   F96A BD F9 6F      [ 6] 6117         jsr     SERIALW
   F96D 20 DF         [ 3] 6118         bra     SERBLKR         ; go to wait for a character
                           6119 
                           6120 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6121 
                           6122 ; Send A to SCI with CR turned to CRLF
   F96F                    6123 SERIALW:
   F96F 81 0D         [ 2] 6124         cmpa    #0x0D           ; CR?
   F971 27 02         [ 3] 6125         beq     LF975           ; if so echo CR+LF
   F973 20 07         [ 3] 6126         bra     SERRAWW         ; else just echo it
   F975                    6127 LF975:
   F975 86 0D         [ 2] 6128         ldaa    #0x0D
   F977 BD F9 7C      [ 6] 6129         jsr     SERRAWW
   F97A 86 0A         [ 2] 6130         ldaa    #0x0A
                           6131 
                           6132 ; send a char to SCI
   F97C                    6133 SERRAWW:
   F97C F6 10 2E      [ 4] 6134         ldab    SCSR            ; wait for ready to send
   F97F C5 40         [ 2] 6135         bitb    #0x40
   F981 27 F9         [ 3] 6136         beq     SERRAWW
   F983 B7 10 2F      [ 4] 6137         staa    SCDR            ; send it
   F986 39            [ 5] 6138         rts
                           6139 
                           6140 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6141 
                           6142 ; Unused?
   F987                    6143 LF987:
   F987 BD F9 4E      [ 6] 6144         jsr     SERBLKR         ; get a serial char
   F98A 81 7A         [ 2] 6145         cmpa    #0x7A           ;'z'
   F98C 22 06         [ 3] 6146         bhi     LF994
   F98E 81 61         [ 2] 6147         cmpa    #0x61           ;'a'
   F990 25 02         [ 3] 6148         bcs     LF994
   F992 82 20         [ 2] 6149         sbca    #0x20           ;convert to upper case?
   F994                    6150 LF994:
   F994 39            [ 5] 6151         rts
                           6152 
                           6153 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6154 
                           6155 ; Write hex digit arg in B to diagnostic lights
                           6156 ; or B=0x10 or higher for blank
                           6157 
   F995                    6158 DIAGDGT:
   F995 36            [ 3] 6159         psha
   F996 C1 11         [ 2] 6160         cmpb    #0x11
   F998 25 02         [ 3] 6161         bcs     LF99C
   F99A C6 10         [ 2] 6162         ldab    #0x10
   F99C                    6163 LF99C:
   F99C CE F9 B4      [ 3] 6164         ldx     #LF9B4
   F99F 3A            [ 3] 6165         abx
   F9A0 A6 00         [ 4] 6166         ldaa    0,X
   F9A2 B7 18 06      [ 4] 6167         staa    PIA0PRB         ; write arg to local data bus
   F9A5 B6 18 04      [ 4] 6168         ldaa    PIA0PRA         ; read from Port A
   F9A8 8A 20         [ 2] 6169         oraa    #0x20           ; bit 5 high
   F9AA B7 18 04      [ 4] 6170         staa    PIA0PRA         ; write back to Port A
   F9AD 84 DF         [ 2] 6171         anda    #0xDF           ; bit 5 low
   F9AF B7 18 04      [ 4] 6172         staa    PIA0PRA         ; write back to Port A
   F9B2 32            [ 4] 6173         pula
   F9B3 39            [ 5] 6174         rts
                           6175 
                           6176 ; 7 segment patterns - XGFEDCBA
   F9B4                    6177 LF9B4:
   F9B4 C0                 6178         .byte   0xc0            ; 0
   F9B5 F9                 6179         .byte   0xf9            ; 1
   F9B6 A4                 6180         .byte   0xa4            ; 2
   F9B7 B0                 6181         .byte   0xb0            ; 3
   F9B8 99                 6182         .byte   0x99            ; 4
   F9B9 92                 6183         .byte   0x92            ; 5
   F9BA 82                 6184         .byte   0x82            ; 6
   F9BB F8                 6185         .byte   0xf8            ; 7
   F9BC 80                 6186         .byte   0x80            ; 8
   F9BD 90                 6187         .byte   0x90            ; 9
   F9BE 88                 6188         .byte   0x88            ; A 
   F9BF 83                 6189         .byte   0x83            ; b
   F9C0 C6                 6190         .byte   0xc6            ; C
   F9C1 A1                 6191         .byte   0xa1            ; d
   F9C2 86                 6192         .byte   0x86            ; E
   F9C3 8E                 6193         .byte   0x8e            ; F
   F9C4 FF                 6194         .byte   0xff            ; blank
                           6195 
                           6196 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6197 
                           6198 ; Write arg in B to Button Lights
   F9C5                    6199 BUTNLIT:
   F9C5 36            [ 3] 6200         psha
   F9C6 F7 18 06      [ 4] 6201         stab    PIA0PRB         ; write arg to local data bus
   F9C9 B6 18 04      [ 4] 6202         ldaa    PIA0PRA         ; read from Port A
   F9CC 84 EF         [ 2] 6203         anda    #0xEF           ; bit 4 low
   F9CE B7 18 04      [ 4] 6204         staa    PIA0PRA         ; write back to Port A
   F9D1 8A 10         [ 2] 6205         oraa    #0x10           ; bit 4 high
   F9D3 B7 18 04      [ 4] 6206         staa    PIA0PRA         ; write this to Port A
   F9D6 32            [ 4] 6207         pula
   F9D7 39            [ 5] 6208         rts
                           6209 
                           6210 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6211 
                           6212 ; Send rom message via SCI
   F9D8                    6213 SERMSGW:
   F9D8 18 38         [ 6] 6214         puly
   F9DA                    6215 LF9DA:
   F9DA 18 A6 00      [ 5] 6216         ldaa    0,Y
   F9DD 27 09         [ 3] 6217         beq     LF9E8           ; if zero terminated, return
   F9DF 2B 0C         [ 3] 6218         bmi     LF9ED           ; if high bit set..do last char and return
   F9E1 BD F9 7C      [ 6] 6219         jsr     SERRAWW         ; else send char
   F9E4 18 08         [ 4] 6220         iny
   F9E6 20 F2         [ 3] 6221         bra     LF9DA           ; and loop for next one
                           6222 
   F9E8                    6223 LF9E8:
   F9E8 18 08         [ 4] 6224         iny                     ; setup return address and return
   F9EA 18 3C         [ 5] 6225         pshy
   F9EC 39            [ 5] 6226         rts
                           6227 
   F9ED                    6228 LF9ED:
   F9ED 84 7F         [ 2] 6229         anda    #0x7F           ; remove top bit
   F9EF BD F9 7C      [ 6] 6230         jsr     SERRAWW         ; send char
   F9F2 20 F4         [ 3] 6231         bra     LF9E8           ; and we're done
   F9F4 39            [ 5] 6232         rts
                           6233 
   F9F5                    6234 DORTS:
   F9F5 39            [ 5] 6235         rts
   F9F6                    6236 DORTI:        
   F9F6 3B            [12] 6237         rti
                           6238 
                           6239 ; all 0xffs in this gap
                           6240 
   FFA0                    6241         .org    0xFFA0
                           6242 
   FFA0 7E F9 F5      [ 3] 6243         jmp     DORTS
   FFA3 7E F9 F5      [ 3] 6244         jmp     DORTS
   FFA6 7E F9 F5      [ 3] 6245         jmp     DORTS
   FFA9 7E F9 2F      [ 3] 6246         jmp     SERHEXW
   FFAC 7E F9 D8      [ 3] 6247         jmp     SERMSGW      
   FFAF 7E F9 45      [ 3] 6248         jmp     SERIALR     
   FFB2 7E F9 6F      [ 3] 6249         jmp     SERIALW      
   FFB5 7E F9 08      [ 3] 6250         jmp     MINIMON
   FFB8 7E F9 95      [ 3] 6251         jmp     DIAGDGT 
   FFBB 7E F9 C5      [ 3] 6252         jmp     BUTNLIT 
                           6253 
   FFBE FF                 6254        .byte    0xff
   FFBF FF                 6255        .byte    0xff
                           6256 
                           6257 ; Vectors
                           6258 
   FFC0 F9 F6              6259        .word   DORTI            ; Stub RTI
   FFC2 F9 F6              6260        .word   DORTI            ; Stub RTI
   FFC4 F9 F6              6261        .word   DORTI            ; Stub RTI
   FFC6 F9 F6              6262        .word   DORTI            ; Stub RTI
   FFC8 F9 F6              6263        .word   DORTI            ; Stub RTI
   FFCA F9 F6              6264        .word   DORTI            ; Stub RTI
   FFCC F9 F6              6265        .word   DORTI            ; Stub RTI
   FFCE F9 F6              6266        .word   DORTI            ; Stub RTI
   FFD0 F9 F6              6267        .word   DORTI            ; Stub RTI
   FFD2 F9 F6              6268        .word   DORTI            ; Stub RTI
   FFD4 F9 F6              6269        .word   DORTI            ; Stub RTI
                           6270 
   FFD6 01 00              6271         .word  0x0100           ; SCI
   FFD8 01 03              6272         .word  0x0103           ; SPI
   FFDA 01 06              6273         .word  0x0106           ; PA accum. input edge
   FFDC 01 09              6274         .word  0x0109           ; PA Overflow
                           6275 
   FFDE F9 F6              6276         .word  DORTI            ; Stub RTI
                           6277 
   FFE0 01 0C              6278         .word  0x010c           ; TI4O5
   FFE2 01 0F              6279         .word  0x010f           ; TOC4
   FFE4 01 12              6280         .word  0x0112           ; TOC3
   FFE6 01 15              6281         .word  0x0115           ; TOC2
   FFE8 01 18              6282         .word  0x0118           ; TOC1
   FFEA 01 1B              6283         .word  0x011b           ; TIC3
   FFEC 01 1E              6284         .word  0x011e           ; TIC2
   FFEE 01 21              6285         .word  0x0121           ; TIC1
   FFF0 01 24              6286         .word  0x0124           ; RTI
   FFF2 01 27              6287         .word  0x0127           ; ~IRQ
   FFF4 01 2A              6288         .word  0x012a           ; XIRQ
   FFF6 01 2D              6289         .word  0x012d           ; SWI
   FFF8 01 30              6290         .word  0x0130           ; ILLEGAL OPCODE
   FFFA 01 33              6291         .word  0x0133           ; COP Failure
   FFFC 01 36              6292         .word  0x0136           ; COP Clock Monitor Fail
                           6293 
   FFFE F8 00              6294         .word  RESET            ; Reset
                           6295 
