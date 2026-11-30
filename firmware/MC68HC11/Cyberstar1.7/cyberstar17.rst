                              1 
                              2 ;;;;;;;;;;;;;;;;;;;;;
                              3 ; Cyberstar v1.7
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
                             36 ;
                             37 ; An important note about Labels:
                             38 ;
                             39 ; Labels of the form LXXXX originally came from disassembly of Cyberstar1.6
                             40 ; Hence, the XXXX portion may not match the memory location in Cyberstar1.7
                             41 ; Preserving these label names allows easy comparisons between Cyberstar1.6 and 1.7
                             42 ;
                             43 ; Labels of the form LXXXXN come from new references in Cyberstar1.7
                             44 ; and the XXXX should match the routine location
                             45 ;
                             46 
                             47 ; Constants
                     197B    48 CHKSUM      .equ    0x197B
                             49 
                             50 ; RAM locations
                             51 
                             52 ; Low RAM, shared by the boot code and MINI-MON
                     0000    53 RAMFAIL     .equ    0x0000      ; non-zero if the boot RAM test failed
                     0001    54 MONCHR      .equ    0x0001      ; MINI-MON: last character typed
                     0002    55 MONMODE     .equ    0x0002      ; MINI-MON: 0x80 = entering data, 0xC0 = data digit seen
                     0003    56 MONJMP      .equ    0x0003      ; JMP opcode (0x7E), so jsr MONJMP calls (MONADDR)
                     0004    57 MONADDR     .equ    0x0004      ; MINI-MON: current address (0x0004/0x0005)
                     0006    58 MONDATA     .equ    0x0006      ; MINI-MON: data byte being entered
                     0007    59 UNLOCK      .equ    0x0007      ; 0xDB here at reset unprotects the EEPROM
                             60 
                     0010    61 T1NXT       .equ    0x0010      ; 0x0010/0x0011
                             62 
                             63 ; scratch bytes, reused by many routines
                     0012    64 TEMP1       .equ    0x0012
                     0013    65 TEMP2       .equ    0x0013
                     0015    66 TEMP3       .equ    0x0015
                     0016    67 TEMP4       .equ    0x0016
                     0017    68 TEMP5       .equ    0x0017      ; 0x0017/0x0018
                             69 
                             70 ; if not zero, these are decremented every 0.1 second by the timer 
                     001B    71 CDTIMR1     .equ    0x001b      ; 0x001b/0x001c
                     001D    72 CDTIMR2     .equ    0x001d      ; 0x001d/0x001e
                     001F    73 CDTIMR3     .equ    0x001f      ; 0x001f/0x0020
                     0021    74 CDTIMR4     .equ    0x0021      ; 0x0021/0x0022
                     0023    75 CDTIMR5     .equ    0x0023      ; 0x0023/0x0024
                             76 
                     0027    77 T30MS       .equ    0x0027      ; used to count t1 irqs for 30ms tasks
                             78 
                             79 ; front panel keys, scanned by L8EC6, read by L8E95
                     002C    80 KEYSCAN     .equ    0x002C      ; shift register for the 3 key bits
                     002D    81 KEYCNT      .equ    0x002D      ; hold counters, 0x002D/0x002E/0x002F = UP/DOWN/ENTER
                     0030    82 KEYUP       .equ    0x0030      ; non-zero when UP was pressed
                     0031    83 KEYDOWN     .equ    0x0031      ; non-zero when DOWN was pressed
                     0032    84 KEYENTER    .equ    0x0032      ; non-zero when ENTER was pressed
                             85 
                             86 ; LCD output buffer at 0x0500-0x057F, 2-byte entries (command, char)
                     0043    87 LCDPEND     .equ    0x0043      ; non-zero while the buffer holds unsent entries
                     0044    88 LCDRPTR     .equ    0x0044      ; read pointer, used by the LCD output task
                     0046    89 LCDWPTR     .equ    0x0046      ; write pointer
                             90 
                             91 ; sync data from the SCC channel B (see protocol.txt)
                     0048    92 SYNCCNT     .equ    0x0048      ; number of bytes received
                     0049    93 SYNCCMD     .equ    0x0049      ; character after 2 or more $ or %
                     004A    94 SYNCBYTE    .equ    0x004A      ; last byte received
                     004B    95 SYNCCHAN    .equ    0x004B      ; last channel code, 0x40-0x5F
                     004C    96 SYNCBRD     .equ    0x004C      ; last board code, 0x30-0x3F
                     004D    97 SYNCESC     .equ    0x004D      ; count of $ or % received
                     004E    98 MOVEENA     .equ    0x004E      ; movement enabled if non-zero?
                     0050    99 BITMASK     .equ    0x0050      ; bit mask for the selected output
                            100 
                     0062   101 BTNLITES    .equ    0x0062      ; button lights image, sent by BUTNLIT
                            102 
                            103 ; offset counters
                     0070   104 OFFCNT1     .equ    0x0070
                     0071   105 OFFCNT2     .equ    0x0071
                     0072   106 OFFCNT3     .equ    0x0072
                     0073   107 OFFCNT4     .equ    0x0073
                     0074   108 OFFCNT5     .equ    0x0074
                            109 
                     007A   110 DECKLAT     .equ    0x007A      ; tape deck latch image (clocked by CB2), bit 0 = AVSEL1
                     007B   111 AVLATCH     .equ    0x007B      ; A/V connector latch image (clocked by CA2)
                     00AC   112 DIAGSEG     .equ    0x00AC      ; diagnostic display segment image, active low
                            113 
                            114 ; bottom bit counts every other T1OC
                     00B0   115 TSCNT       .equ    0x00B0
                     00B1   116 CVTDIGIT    .equ    0x00B1      ; digit counter for binary to decimal conversion
                            117 
                            118 ; NVRAM locations
                            119 
                            120 ;           .equ    0x0400          ; 0x08 - CPU test at boot, others?
                     0401   121 RNDENA1     .equ    0x0401          ; random movement enables, bit 0-7 (clears to 0x00)
                            122 ;           .equ    0x0402-0x0404   ; Reg digits (BCD)
                            123 ;           .equ    0x0405-0x0407   ; Liv digits (BCD)
                            124 ;           .equ    0x0408          ; 0x39 (rts) for CPU test?
                            125 
                     040B   126 CPYRTCS     .equ    0x040B          ; 0x040B/0x040C - copyright message checksum
                            127 ;           .equ    0x040D-0x040E   ; some counter? (600/65000?)
                     040F   128 ERASEFLG    .equ    0x040F          ; 0 = normal boot, 1 = erasing EEPROM
                            129 ;           .equ    0x0410-0x0411   ; some counter
                            130 ;           .equ    0x0412-0x0413   ; some counter
                            131 ;           .equ    0x0414-0x0415   ; counter - number of bad code validations
                            132 ;           .equ    0x0416-0x0417   ; counter - number of good code validations
                            133 ;           .equ    0x0418-0x0419   ; some counter
                            134 ;           .equ    0x041A-0x041B   ; some counter
                            135 
                            136 ;           .equ    0x0420-0x0421   ; some counter
                            137 ;           .equ    0x0422-0x0423   ; some counter
                            138 ;           .equ    0x0424-0x0425   ; some counter
                     0426   139 NUMBOOT     .equ    0x0426          ; counter - number of boots (0x0426/0x0427)
                            140 
                            141 ;           .equ    0x042A          ; King enable (bit 0?)
                     042B   142 RNDENA2     .equ    0x042B          ; random movement enables, more bits (clears to 0x00)
                            143 ;           .equ    0x042C-0x45B?   ; clears to 0xFF (revalid tapes?)
                            144 ;                                   ; relates to 0x0299-0x29B?
                            145 ;           .equ    0x045C          ; 00 from F7C0 stored here, R12/CNR?
                            146 
                            147 ;           .equ    0x0500-0x057F   ; LCD buffer: 32, 4-byte entries
                            148 
                            149 ;           .equ    0x0590-0x0598   ; buffer?
                            150 ;           .equ    0x05A0-         ; buffer?
                            151 
                            152 ;           .equ    0x2000-         ; STUDIO - programming mode ?
                            153 ;           .equ    0x3000-         ; ???
                            154 
                            155 ; EEPROM locations
                            156 
                            157 ;           .equ    0x0E00-0x0E0B   ; signature?
                            158 
                            159 ;           .equ    0x0E20-0x0E24   ; 4 bcd digit serial number + 0xDB
                            160 
                            161 ; Main PIA on CPU card
                     1804   162 PIA0PRA     .equ    0x1804      ; CRA-2 = 1
                     1804   163 PIA0DDRA    .equ    0x1804      ; CRA-2 = 0
                     1805   164 PIA0CRA     .equ    0x1805
                     1806   165 PIA0PRB     .equ    0x1806      ; CRB-2 = 1
                     1806   166 PIA0DDRB    .equ    0x1806      ; CRB-2 = 0
                     1807   167 PIA0CRB     .equ    0x1807
                            168 
                            169 ; Zilog 8530 SCC - A is aux serial, B is sync data
                     180C   170 SCCCTRLB    .equ    0x180C
                     180D   171 SCCCTRLA    .equ    0x180D
                     180E   172 SCCDATAB    .equ    0x180E
                     180F   173 SCCDATAA    .equ    0x180F
                            174 
                            175         .area   region1 (ABS)
   8000                     176         .org    0x8000
                            177 
                            178 ; Disassembly originally from unidasm
                            179 
   8000                     180 L8000:
   8000 7E 80 50      [ 3]  181         jmp     L8050           ; jump past copyright message
                            182 
   8003                     183 CPYRTMSG:
   8003 43 6F 70 79 72 69   184         .ascii  'Copyright (c) 1993 by David B. Philipsen Licensed by ShowBiz Pizza Time, Inc.'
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
                            185 
   8050                     186 L8050:
   8050 0F            [ 2]  187         sei
                            188 
   8051 FC 04 26      [ 5]  189         ldd     NUMBOOT         ; increment boot cycle counter?
   8054 C3 00 01      [ 4]  190         addd    #0x0001
   8057 FD 04 26      [ 5]  191         std     NUMBOOT
                            192 
   805A CE AD 5A      [ 3]  193         ldx     #TASK2          ;
   805D FF 01 CE      [ 5]  194         stx     (0x01CE)        ; store this vector here?
   8060 7F 01 C7      [ 6]  195         clr     (0x01C7)        ; clear this vector?
   8063 CC 01 C6      [ 3]  196         ldd     #0x01C6         ;
   8066 FD 01 3E      [ 5]  197         std     (0x013E)        ; store this vector here? Some sort of RTI setup
   8069 7F 00 B0      [ 6]  198         clr     TSCNT
   806C 7F 00 4E      [ 6]  199         clr     MOVEENA
   806F 7F 00 B6      [ 6]  200         clr     (0x00B6)
   8072 7F 00 4D      [ 6]  201         clr     SYNCESC
   8075 86 03         [ 2]  202         ldaa    #0x03           ; ddr mode, enable CA1 L->H irq on
   8077 B7 10 A8      [ 4]  203         staa    (0x10A8)        ;   board 11
   807A 18 CE 00 80   [ 4]  204         ldy     #0x0080         ; delay loop
   807E                     205 L807E:
   807E 18 09         [ 4]  206         dey
   8080 26 FC         [ 3]  207         bne     L807E
   8082 86 11         [ 2]  208         ldaa    #0x11           ; ddr mode, enable CA1 H->L irq on
   8084 B7 10 A8      [ 4]  209         staa    (0x10A8)        ;   board 11
                            210 
   8087 C6 10         [ 2]  211         ldab    #0x10
   8089 BD FA C9      [ 6]  212         jsr     DIAGDGT         ; blank the diag display
                            213 
   808C B6 18 04      [ 4]  214         ldaa    PIA0PRA         ; turn off reset button light
   808F 84 BF         [ 2]  215         anda    #0xBF
   8091 B7 18 04      [ 4]  216         staa    PIA0PRA 
   8094 86 FF         [ 2]  217         ldaa    #0xFF
   8096 97 AC         [ 3]  218         staa    DIAGSEG         ; diagnostic indicator (all off)
                            219 
   8098 BD 86 D4      [ 6]  220         jsr     L86C4           ; Reset boards 1-10
   809B BD 99 B6      [ 6]  221         jsr     L99A6           ; do some stuff with diag digit??
   809E BD 8C 4C      [ 6]  222         jsr     L8C3C           ; reset LCD?
   80A1 BD 87 F8      [ 6]  223         jsr     L87E8           ; SCC - init aux serial
   80A4 BD 87 CC      [ 6]  224         jsr     L87BC           ; SCC - init sync data
   80A7 BD 8C 8E      [ 6]  225         jsr     L8C7E           ; reset LCD buffer
   80AA BD 8D 39      [ 6]  226         jsr     L8D29           ; some LCD command? (0C?)
   80AD BD 8B D0      [ 6]  227         jsr     L8BC0           ; setup Timer/SWI handlers
   80B0 BD 8B FE      [ 6]  228         jsr     L8BEE           ; ??? redundant?
   80B3 0E            [ 2]  229         cli
   80B4 BD A2 9B      [ 6]  230         jsr     LA25E           ; compute and store copyright checksum
   80B7 B6 04 0F      [ 4]  231         ldaa    ERASEFLG
   80BA 81 01         [ 2]  232         cmpa    #0x01           ; 1 means erase EEPROM!
   80BC 26 03         [ 3]  233         bne     L80C1
   80BE 7E A2 B2      [ 3]  234         jmp     LA275           ; erase EEPROM: skipped if ERASEFLG !=1
   80C1                     235 L80C1:
   80C1 FC 04 0B      [ 5]  236         ldd     CPYRTCS         ; copyright checksum
   80C4 1A 83 19 7B   [ 5]  237         cpd     #CHKSUM         ; check against copyright checksum value
   80C8 26 4C         [ 3]  238         bne     LOCKUP          ; if fail, bye bye
   80CA 5F            [ 2]  239         clrb
   80CB D7 62         [ 3]  240         stab    BTNLITES        ; button light buffer?
   80CD BD FA F9      [ 6]  241         jsr     BUTNLIT         ; turn off all button lights
   80D0 BD A3 7E      [ 6]  242         jsr     LA341           ; close curtains - fire 3 bits on board 2
   80D3 B6 04 00      [ 4]  243         ldaa    (0x0400)
   80D6 81 08         [ 2]  244         cmpa    #0x08
   80D8 27 3F         [ 3]  245         beq     L811C           ; if 8, go directly to CPU test
   80DA 25 29         [ 3]  246         bcs     L8105           ; higher than 8, go to init setup, retaining L/R counts
   80DC 81 07         [ 2]  247         cmpa    #0x07
   80DE 27 25         [ 3]  248         beq     L8105           ; 7, go to init setup, retaining L/R counts
   80E0 CC 00 00      [ 3]  249         ldd     #0x0000         ; 6 or lower...
   80E3 FD 04 0D      [ 5]  250         std     (0x040D)        ; clear 040D/040E counter
   80E6 CC 00 C8      [ 3]  251         ldd     #0x00C8         ; wait up to 2 seconds for a serial byte
   80E9 DD 1B         [ 4]  252         std     CDTIMR1 
   80EB                     253 L80EB:
   80EB DC 1B         [ 4]  254         ldd     CDTIMR1
   80ED 27 0B         [ 3]  255         beq     L80FA           ; timeout
   80EF BD FA 79      [ 6]  256         jsr     SERIALR
   80F2 24 F7         [ 3]  257         bcc     L80EB
   80F4 81 44         [ 2]  258         cmpa    #0x44           ; if it's a 'D', do init setup + reset L/R counts
   80F6 26 F3         [ 3]  259         bne     L80EB           ; else keep looping for 2 seconds
   80F8 20 05         [ 3]  260         bra     L80FF           ; go to init setup
   80FA                     261 L80FA:
   80FA BD 9F 5B      [ 6]  262         jsr     L9F1E
   80FD 25 17         [ 3]  263         bcs     LOCKUP          ; bye bye
                            264 ; init setup + reset L and R counts
   80FF                     265 L80FF:
   80FF BD 9E EC      [ 6]  266         jsr     L9EAF           ; reset L counts
   8102 BD 9E CF      [ 6]  267         jsr     L9E92           ; reset R counts
                            268 ; init setup
   8105                     269 L8105:
   8105 86 39         [ 2]  270         ldaa    #0x39
   8107 B7 04 08      [ 4]  271         staa    0x0408          ; set rts here for later CPU test
   810A BD A2 12      [ 6]  272         jsr     LA1D5           ; set 0400 to 8, reprogram EE sig if needed
   810D B6 F7 C0      [ 4]  273         ldaa    LF7C0           ; a 00
   8110 B7 04 5C      [ 4]  274         staa    0x045C          ; set to R12 mode?
   8113 7E F8 00      [ 3]  275         jmp     RESET           ; reset!
                            276 
   8116 7E 81 16      [ 3]  277 LOCKUP: jmp     LOCKUP          ; infinite loop
                            278 
                            279 ; CPU test?
   8119                     280 L811C:
   8119 7F 00 79      [ 6]  281         clr     (0x0079)
   811C 7F 00 7C      [ 6]  282         clr     (0x007C)
   811F BD 04 08      [ 6]  283         jsr     0x0408          ; rts should be here
   8122 BD 80 13      [ 6]  284         jsr     (0x8013)        ; rts is here '9'
   8125 C6 FD         [ 2]  285         ldab    #0xFD           ; tape deck STOP
   8127 BD 86 F7      [ 6]  286         jsr     L86E7
   812A C6 DF         [ 2]  287         ldab    #0xDF
   812C BD 87 58      [ 6]  288         jsr     L8748   
   812F BD 87 A1      [ 6]  289         jsr     L8791   
   8132 BD 9B 07      [ 6]  290         jsr     L9AF7
   8135 BD 9C 61      [ 6]  291         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   8138 7F 00 62      [ 6]  292         clr     BTNLITES
   813B BD 99 E9      [ 6]  293         jsr     L99D9
   813E 24 16         [ 3]  294         bcc     L8159           ; if carry clear, test is passed
                            295 
   8140 BD 8D F4      [ 6]  296         jsr     LCDMSG1 
   8143 49 6E 76 61 6C 69   297         .ascis  'Invalid CPU!'
        64 20 43 50 55 A1
                            298 
   814F 86 53         [ 2]  299         ldaa    #0x53
   8151 7E 82 AD      [ 3]  300         jmp     L82A4
   8154 20 FE         [ 3]  301 L8157:  bra     L8157           ; infinite loop
                            302 
   8156                     303 L8159:
   8156 BD A3 91      [ 6]  304         jsr     LA354
   8159 7F 00 AA      [ 6]  305         clr     (0x00AA)
   815C 7D 00 00      [ 6]  306         tst     RAMFAIL
   815F 27 15         [ 3]  307         beq     L8179
                            308 
   8161 BD 8D F4      [ 6]  309         jsr     LCDMSG1 
   8164 52 41 4D 20 74 65   310         .ascis  'RAM test failed!'
        73 74 20 66 61 69
        6C 65 64 A1
                            311 
   8174 20 44         [ 3]  312         bra     L81BD
                            313 
   8176                     314 L8179:
   8176 BD 8D F4      [ 6]  315         jsr     LCDMSG1 
   8179 33 32 4B 20 52 41   316         .ascis  '32K RAM OK'
        4D 20 4F CB
                            317 
                            318 ; R12 or CNR mode???
   8183 7D 04 5C      [ 6]  319         tst     (0x045C)        ; if this location is 0, good
   8186 26 08         [ 3]  320         bne     L8193
   8188 CC 52 0F      [ 3]  321         ldd     #0x520F         ; else print 'R' on the far left of the first line
   818B BD 8D C5      [ 6]  322         jsr     L8DB5           ; display char here on LCD display
   818E 20 06         [ 3]  323         bra     L8199
   8190                     324 L8193:
   8190 CC 43 0F      [ 3]  325         ldd     #0x430F         ; print 'C' on the far left of the first line
   8193 BD 8D C5      [ 6]  326         jsr     L8DB5           ; display char here on LCD display
                            327 
   8196                     328 L8199:
   8196 BD 8D ED      [ 6]  329         jsr     LCDMSG2 
   8199 52 4F 4D 20 43 68   330         .ascis  'ROM Chksum='
        6B 73 75 6D BD
                            331 
   81A4 BD 97 6F      [ 6]  332         jsr     L975F           ; print the checksum on the LCD
                            333 
   81A7 C6 02         [ 2]  334         ldab    #0x02           ; delay 2 secs
   81A9 BD 8C 12      [ 6]  335         jsr     DLYSECS         ;
                            336 
   81AC BD 9A 37      [ 6]  337         jsr     L9A27           ; display Serial #
   81AF BD 9F 09      [ 6]  338         jsr     L9ECC           ; display R and L counts
   81B2 BD 9B 29      [ 6]  339         jsr     L9B19           ; do the random motions if enabled
                            340 
   81B5 C6 02         [ 2]  341         ldab    #0x02           ; delay 2 secs
   81B7 BD 8C 12      [ 6]  342         jsr     DLYSECS         ;
                            343 
   81BA                     344 L81BD:
   81BA F6 10 2D      [ 4]  345         ldab    SCCR2           ; disable SCI receive data interrupts
   81BD C4 DF         [ 2]  346         andb    #0xDF
   81BF F7 10 2D      [ 4]  347         stab    SCCR2
                            348 
   81C2 BD 9B 07      [ 6]  349         jsr     L9AF7           ; clear a bunch of ram
   81C5 C6 FD         [ 2]  350         ldab    #0xFD           ; tape deck STOP
   81C7 BD 86 F7      [ 6]  351         jsr     L86E7           ;
   81CA BD 87 A1      [ 6]  352         jsr     L8791           ; Reset AVSEL1
                            353 
   81CD C6 00         [ 2]  354         ldab    #0x00           ; turn off button lights
   81CF D7 62         [ 3]  355         stab    BTNLITES
   81D1 BD FA F9      [ 6]  356         jsr     BUTNLIT
                            357 
   81D4                     358 L81D7:
   81D4 BD 8D F4      [ 6]  359         jsr     LCDMSG1 
   81D7 20 43 79 62 65 72   360         .ascis  ' Cyberstar v1.7'
        73 74 61 72 20 76
        31 2E B7
                            361 
   81E6 BD A3 1C      [ 6]  362         jsr     LA2DF
   81E9 24 11         [ 3]  363         bcc     L81FF
   81EB CC 52 0F      [ 3]  364         ldd     #0x520F
   81EE BD 8D C5      [ 6]  365         jsr     L8DB5           ; display 'R' at far right of 1st line
   81F1 7D 04 2A      [ 6]  366         tst     (0x042A)
   81F4 27 06         [ 3]  367         beq     L81FF
   81F6 CC 4B 0F      [ 3]  368         ldd     #0x4B0F
   81F9 BD 8D C5      [ 6]  369         jsr     L8DB5           ; display 'K' at far right of 1st line
   81FC                     370 L81FF:
   81FC BD 8D 13      [ 6]  371         jsr     L8D03
   81FF FC 02 9C      [ 5]  372         ldd     (0x029C)
   8202 1A 83 00 01   [ 5]  373         cpd     #0x0001
   8206 26 15         [ 3]  374         bne     L8220
                            375 
   8208 BD 8D ED      [ 6]  376         jsr     LCDMSG2 
   820B 20 44 61 76 65 27   377         .ascis  " Dave's system  "
        73 20 73 79 73 74
        65 6D 20 A0
                            378 
   821B 20 47         [ 3]  379         bra     L8267
   821D                     380 L8220:
   821D 1A 83 03 E8   [ 5]  381         cpd     #0x03E8
   8221 2D 1B         [ 3]  382         blt     L8241
   8223 1A 83 04 4B   [ 5]  383         cpd     #0x044B
   8227 22 15         [ 3]  384         bhi     L8241
                            385 
   8229 BD 8D ED      [ 6]  386         jsr     LCDMSG2 
   822C 20 20 20 53 50 54   387         .ascis  '   SPT Studio   '
        20 53 74 75 64 69
        6F 20 20 A0
                            388 
   823C 20 26         [ 3]  389         bra L8267
                            390 
   823E                     391 L8241:
   823E CC 0E 0C      [ 3]  392         ldd     #0x0E0C
   8241 DD AD         [ 4]  393         std     (0x00AD)
   8243 FC 04 0D      [ 5]  394         ldd     (0x040D)
   8246 1A 83 02 58   [ 5]  395         cpd     #0x0258         ; 600?
   824A 22 05         [ 3]  396         bhi     L8254
   824C CC 0E 09      [ 3]  397         ldd     #0x0E09
   824F DD AD         [ 4]  398         std     (0x00AD)
   8251                     399 L8254:
   8251 C6 29         [ 2]  400         ldab    #0x29
   8253 CE 0E 00      [ 3]  401         ldx     #0x0E00
   8256                     402 L8259:
   8256 A6 00         [ 4]  403         ldaa    0,X
   8258 4A            [ 2]  404         deca
   8259 08            [ 3]  405         inx
   825A 5C            [ 2]  406         incb
   825B 3C            [ 4]  407         pshx
   825C BD 8D C5      [ 6]  408         jsr     L8DB5           ; display char here on LCD display
   825F 38            [ 5]  409         pulx
   8260 9C AD         [ 5]  410         cpx     (0x00AD)
   8262 26 F2         [ 3]  411         bne     L8259
   8264                     412 L8267:
   8264 BD 9C 61      [ 6]  413         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   8267 7F 00 5B      [ 6]  414         clr     (0x005B)
   826A 7F 00 5A      [ 6]  415         clr     (0x005A)
   826D 7F 00 5E      [ 6]  416         clr     (0x005E)
   8270 7F 00 60      [ 6]  417         clr     (0x0060)
   8273                     418 L8276:
   8273 BD 9B 29      [ 6]  419         jsr     L9B19           ; do the random motions if enabled
   8276 96 60         [ 3]  420         ldaa    (0x0060)
   8278 27 06         [ 3]  421         beq     L8283
   827A BD A9 B9      [ 6]  422         jsr     LA97C
   827D 7E F8 00      [ 3]  423         jmp     RESET           ; reset controller
                            424 
   8280                     425 L8283:
                            426 ;        ldaa    PIA0PRA 
                            427 ;        anda    #0x06
                            428 ;        bne     L8292           ; skip credits if up and down are pressed?
   8280 BD 9D 01      [ 6]  429         jsr     L9CF1           ; print credits
   8283 C6 32         [ 2]  430         ldab    #0x32
   8285 BD 8C 32      [ 6]  431         jsr     DLYSECSBY100    ; delay 0.5 sec
                            432 
   8288 BD 9D 28      [ 6]  433         jsr     L9D28N          ; NEW - show "Press Enter for Diagnostics"
   828B CC 01 2C      [ 3]  434         ldd     #0x012C         ; NEW - 30 sec timeout
   828E DD 23         [ 4]  435         std     CDTIMR5         ; NEW
   8290                     436 L8290N:
   8290 BD 9B 29      [ 6]  437         jsr     L9B19           ; NEW - do the random motions while waiting
   8293 DC 23         [ 4]  438         ldd     CDTIMR5         ; NEW
   8295 1A 83 00 00   [ 5]  439         cpd     #0x0000         ; NEW
   8299 27 0A         [ 3]  440         beq     L829C           ; NEW - timed out, continue boot
                            441 
   829B                     442 L8292:
   829B BD 8E A5      [ 6]  443         jsr     L8E95           ; Was ENTER pressed?
   829E 81 0D         [ 2]  444         cmpa    #0x0D
   82A0 26 EE         [ 3]  445         bne     L8290N
   82A2 7E 92 A2      [ 3]  446         jmp     L9292           ; If so, go to diagnostics menu
   82A5                     447 L829C:
   82A5 BD FA 79      [ 6]  448         jsr     SERIALR
   82A8 25 03         [ 3]  449         bcs     L82A4
   82AA                     450 L82A1:
   82AA 7E 83 3C      [ 3]  451         jmp     L8333
                            452 
   82AD                     453 L82A4:
   82AD 81 44         [ 2]  454         cmpa    #0x44           ;'D'
   82AF 26 03         [ 3]  455         bne     L82AB
   82B1 7E A3 A3      [ 3]  456         jmp     LA366           ; go to Dave's Setup Utility
   82B4                     457 L82AB:
   82B4 81 53         [ 2]  458         cmpa    #0x53           ;'S'
   82B6 26 F2         [ 3]  459         bne     L82A1
                            460 
                            461 ; Serial Number Programming
                            462 
   82B8 BD FB 0C      [ 6]  463         jsr     SERMSGW         
   82BB 0A 0D 45 6E 74 65   464         .ascis  '\n\rEnter security code: '
        72 20 73 65 63 75
        72 69 74 79 20 63
        6F 64 65 3A A0
                            465 
   82D2 0F            [ 2]  466         sei
   82D3 BD A3 27      [ 6]  467         jsr     LA2EA
   82D6 0E            [ 2]  468         cli
   82D7 25 61         [ 3]  469         bcs     L8331
                            470 
   82D9 BD FB 0C      [ 6]  471         jsr     SERMSGW      
   82DC 0A 0D 45 45 50 52   472         .ascii '\n\rEEPROM serial number programming enabled.'
        4F 4D 20 73 65 72
        69 61 6C 20 6E 75
        6D 62 65 72 20 70
        72 6F 67 72 61 6D
        6D 69 6E 67 20 65
        6E 61 62 6C 65 64
        2E
   8307 0A 0D 50 6C 65 61   473         .ascis '\n\rPlease RESET the processor to continue\n\r'
        73 65 20 52 45 53
        45 54 20 74 68 65
        20 70 72 6F 63 65
        73 73 6F 72 20 74
        6F 20 63 6F 6E 74
        69 6E 75 65 0A 8D
                            474 
   8331 86 01         [ 2]  475         ldaa    #0x01           ; enable EEPROM erase
   8333 B7 04 0F      [ 4]  476         staa    ERASEFLG
   8336 86 DB         [ 2]  477         ldaa    #0xDB
   8338 97 07         [ 3]  478         staa    UNLOCK
                            479 ; need to reset to get out of this 
   833A 20 FE         [ 3]  480 L8331:  bra     L8331           ; infinite loop
                            481 
   833C                     482 L8333:
   833C 96 AA         [ 3]  483         ldaa    (0x00AA)
   833E 27 12         [ 3]  484         beq     L8349
   8340 DC 1B         [ 4]  485         ldd     CDTIMR1
   8342 26 0E         [ 3]  486         bne     L8349
   8344 D6 62         [ 3]  487         ldab    BTNLITES
   8346 C8 20         [ 2]  488         eorb    #0x20
   8348 D7 62         [ 3]  489         stab    BTNLITES
   834A BD FA F9      [ 6]  490         jsr     BUTNLIT 
   834D CC 00 32      [ 3]  491         ldd     #0x0032
   8350 DD 1B         [ 4]  492         std     CDTIMR1
   8352                     493 L8349:
   8352 BD 86 B2      [ 6]  494         jsr     L86A4
   8355 24 03         [ 3]  495         bcc     L8351
   8357 7E 82 73      [ 3]  496         jmp     L8276
   835A                     497 L8351:
   835A F6 10 2D      [ 4]  498         ldab    SCCR2  
   835D CA 20         [ 2]  499         orab    #0x20
   835F F7 10 2D      [ 4]  500         stab    SCCR2  
   8362 7F 00 AA      [ 6]  501         clr     (0x00AA)
   8365 D6 62         [ 3]  502         ldab    BTNLITES
   8367 C4 DF         [ 2]  503         andb    #0xDF
   8369 D7 62         [ 3]  504         stab    BTNLITES
   836B BD FA F9      [ 6]  505         jsr     BUTNLIT 
   836E C6 02         [ 2]  506         ldab    #0x02           ; delay 2 secs
   8370 BD 8C 12      [ 6]  507         jsr     DLYSECS         ;
   8373 96 7C         [ 3]  508         ldaa    (0x007C)
   8375 27 2D         [ 3]  509         beq     L839B
   8377 96 7F         [ 3]  510         ldaa    (0x007F)
   8379 97 4E         [ 3]  511         staa    MOVEENA
   837B D6 81         [ 3]  512         ldab    (0x0081)
   837D BD 87 58      [ 6]  513         jsr     L8748   
   8380 96 82         [ 3]  514         ldaa    (0x0082)
   8382 85 01         [ 2]  515         bita    #0x01
   8384 26 06         [ 3]  516         bne     L8383
   8386 96 AC         [ 3]  517         ldaa    DIAGSEG
   8388 84 FD         [ 2]  518         anda    #0xFD
   838A 20 04         [ 3]  519         bra     L8387
   838C                     520 L8383:
   838C 96 AC         [ 3]  521         ldaa    DIAGSEG
   838E 8A 02         [ 2]  522         oraa    #0x02
   8390                     523 L8387:
   8390 97 AC         [ 3]  524         staa    DIAGSEG
   8392 B7 18 06      [ 4]  525         staa    PIA0PRB 
   8395 B6 18 04      [ 4]  526         ldaa    PIA0PRA 
   8398 8A 20         [ 2]  527         oraa    #0x20
   839A B7 18 04      [ 4]  528         staa    PIA0PRA 
   839D 84 DF         [ 2]  529         anda    #0xDF
   839F B7 18 04      [ 4]  530         staa    PIA0PRA 
   83A2 20 14         [ 3]  531         bra     L83AF
   83A4                     532 L839B:
   83A4 FC 04 0D      [ 5]  533         ldd     (0x040D)
   83A7 1A 83 FD E8   [ 5]  534         cpd     #0xFDE8         ; 65000?
   83AB 22 06         [ 3]  535         bhi     L83AA
   83AD C3 00 01      [ 4]  536         addd    #0x0001
   83B0 FD 04 0D      [ 5]  537         std     (0x040D)
   83B3                     538 L83AA:
   83B3 C6 F7         [ 2]  539         ldab    #0xF7           ; tape deck REWIND
   83B5 BD 86 F7      [ 6]  540         jsr     L86E7
   83B8                     541 L83AF:
   83B8 7F 00 30      [ 6]  542         clr     KEYUP
   83BB 7F 00 31      [ 6]  543         clr     KEYDOWN
   83BE 7F 00 32      [ 6]  544         clr     KEYENTER
   83C1 BD 9B 29      [ 6]  545         jsr     L9B19           ; do the random motions if enabled   
   83C4 BD 86 B2      [ 6]  546         jsr     L86A4
   83C7 25 EF         [ 3]  547         bcs     L83AF
   83C9 96 79         [ 3]  548         ldaa    (0x0079)
   83CB 27 17         [ 3]  549         beq     L83DB
   83CD 7F 00 79      [ 6]  550         clr     (0x0079)
   83D0 96 B5         [ 3]  551         ldaa    (0x00B5)
   83D2 81 01         [ 2]  552         cmpa    #0x01
   83D4 26 07         [ 3]  553         bne     L83D4
   83D6 7F 00 B5      [ 6]  554         clr     (0x00B5)
   83D9 86 01         [ 2]  555         ldaa    #0x01
   83DB 97 7C         [ 3]  556         staa    (0x007C)
   83DD                     557 L83D4:
   83DD 86 01         [ 2]  558         ldaa    #0x01
   83DF 97 AA         [ 3]  559         staa    (0x00AA)
   83E1 7E 9A 8F      [ 3]  560         jmp     L9A7F
   83E4                     561 L83DB:
   83E4 BD 8D F4      [ 6]  562         jsr     LCDMSG1 
   83E7 20 20 20 44 56 44   563         .ascis  '   DVD  data    '
        20 20 64 61 74 61
        20 20 20 A0
                            564 
   83F7 D6 62         [ 3]  565         ldab    BTNLITES
   83F9 CA 80         [ 2]  566         orab    #0x80
   83FB D7 62         [ 3]  567         stab    BTNLITES
   83FD BD FA F9      [ 6]  568         jsr     BUTNLIT 
   8400 C6 FB         [ 2]  569         ldab    #0xFB           ; tape deck PLAY
   8402 BD 86 F7      [ 6]  570         jsr     L86E7
                            571 
   8405 BD 8D DF      [ 6]  572         jsr     LCDMSG1A
   8408 36 38 48 43 31 31   573         .ascis  '68HC11 Proto'
        20 50 72 6F 74 EF
                            574 
   8414 BD 8D E6      [ 6]  575         jsr     LCDMSG2A
   8417 64 62 F0            576         .ascis  'dbp'
                            577 
   841A C6 03         [ 2]  578         ldab    #0x03           ; delay 3 secs
   841C BD 8C 12      [ 6]  579         jsr     DLYSECS         ;
   841F 7D 00 7C      [ 6]  580         tst     (0x007C)
   8422 27 15         [ 3]  581         beq     L8430
   8424 D6 80         [ 3]  582         ldab    (0x0080)
   8426 D7 62         [ 3]  583         stab    BTNLITES
   8428 BD FA F9      [ 6]  584         jsr     BUTNLIT 
   842B D6 7D         [ 3]  585         ldab    (0x007D)
   842D D7 78         [ 3]  586         stab    (0x0078)
   842F D6 7E         [ 3]  587         ldab    (0x007E)
   8431 F7 10 8A      [ 4]  588         stab    (0x108A)
   8434 7F 00 7C      [ 6]  589         clr     (0x007C)
   8437 20 1D         [ 3]  590         bra     L844D
   8439                     591 L8430:
   8439 BD 8D 13      [ 6]  592         jsr     L8D03
   843C BD 9D 4F      [ 6]  593         jsr     L9D18
   843F 24 08         [ 3]  594         bcc     L8440
   8441 7D 00 B8      [ 6]  595         tst     (0x00B8)
   8444 27 F3         [ 3]  596         beq     L8430
   8446 7E 9A 70      [ 3]  597         jmp     L9A60
   8449                     598 L8440:
   8449 7D 00 B8      [ 6]  599         tst     (0x00B8)
   844C 27 EB         [ 3]  600         beq     L8430
   844E 7F 00 30      [ 6]  601         clr     KEYUP
   8451 7F 00 31      [ 6]  602         clr     KEYDOWN
   8454 20 00         [ 3]  603         bra     L844D
   8456                     604 L844D:
   8456 96 49         [ 3]  605         ldaa    SYNCCMD
   8458 26 03         [ 3]  606         bne     L8454
   845A 7E 85 AD      [ 3]  607         jmp     L85A4
   845D                     608 L8454:
   845D 7F 00 49      [ 6]  609         clr     SYNCCMD
   8460 81 31         [ 2]  610         cmpa    #0x31
   8462 26 08         [ 3]  611         bne     L8463
   8464 BD A3 63      [ 6]  612         jsr     LA326
   8467 BD 8D 52      [ 6]  613         jsr     L8D42
   846A 20 EA         [ 3]  614         bra     L844D
   846C                     615 L8463:
   846C 81 32         [ 2]  616         cmpa    #0x32
   846E 26 08         [ 3]  617         bne     L846F
   8470 BD A3 63      [ 6]  618         jsr     LA326
   8473 BD 8D 45      [ 6]  619         jsr     L8D35
   8476 20 DE         [ 3]  620         bra     L844D
   8478                     621 L846F:
   8478 81 54         [ 2]  622         cmpa    #0x54
   847A 26 08         [ 3]  623         bne     L847B
   847C BD A3 63      [ 6]  624         jsr     LA326
   847F BD 8D 52      [ 6]  625         jsr     L8D42
   8482 20 D2         [ 3]  626         bra     L844D
   8484                     627 L847B:
   8484 81 5A         [ 2]  628         cmpa    #0x5A
   8486 26 1C         [ 3]  629         bne     L849B
   8488                     630 L847F:
   8488 BD A3 5B      [ 6]  631         jsr     LA31E
   848B BD 8E A5      [ 6]  632         jsr     L8E95
   848E 7F 00 32      [ 6]  633         clr     KEYENTER
   8491 7F 00 31      [ 6]  634         clr     KEYDOWN
   8494 7F 00 30      [ 6]  635         clr     KEYUP
   8497 BD 99 B6      [ 6]  636         jsr     L99A6
   849A D6 7B         [ 3]  637         ldab    AVLATCH
   849C CA 0C         [ 2]  638         orab    #0x0C
   849E BD 87 58      [ 6]  639         jsr     L8748   
   84A1 7E 81 BA      [ 3]  640         jmp     L81BD
   84A4                     641 L849B:
   84A4 81 42         [ 2]  642         cmpa    #0x42
   84A6 26 03         [ 3]  643         bne     L84A2
   84A8 7E 98 4C      [ 3]  644         jmp     L983C
   84AB                     645 L84A2:
   84AB 81 4D         [ 2]  646         cmpa    #0x4D
   84AD 26 03         [ 3]  647         bne     L84A9
   84AF 7E 98 34      [ 3]  648         jmp     L9824
   84B2                     649 L84A9:
   84B2 81 45         [ 2]  650         cmpa    #0x45
   84B4 26 03         [ 3]  651         bne     L84B0
   84B6 7E 98 12      [ 3]  652         jmp     L9802
   84B9                     653 L84B0:
   84B9 81 58         [ 2]  654         cmpa    #0x58
   84BB 26 05         [ 3]  655         bne     L84B9
   84BD 7E 99 4F      [ 3]  656         jmp     L993F
   84C0 20 94         [ 3]  657         bra     L844D
   84C2                     658 L84B9:
   84C2 81 46         [ 2]  659         cmpa    #0x46
   84C4 26 03         [ 3]  660         bne     L84C0
   84C6 7E 99 81      [ 3]  661         jmp     L9971
   84C9                     662 L84C0:
   84C9 81 47         [ 2]  663         cmpa    #0x47
   84CB 26 03         [ 3]  664         bne     L84C7
   84CD 7E 99 8B      [ 3]  665         jmp     L997B
   84D0                     666 L84C7:
   84D0 81 48         [ 2]  667         cmpa    #0x48
   84D2 26 03         [ 3]  668         bne     L84CE
   84D4 7E 99 95      [ 3]  669         jmp     L9985
   84D7                     670 L84CE:
   84D7 81 49         [ 2]  671         cmpa    #0x49
   84D9 26 03         [ 3]  672         bne     L84D5
   84DB 7E 99 9F      [ 3]  673         jmp     L998F
   84DE                     674 L84D5:
   84DE 81 53         [ 2]  675         cmpa    #0x53
   84E0 26 03         [ 3]  676         bne     L84DC
   84E2 7E 97 CA      [ 3]  677         jmp     L97BA
   84E5                     678 L84DC:
   84E5 81 59         [ 2]  679         cmpa    #0x59
   84E7 26 03         [ 3]  680         bne     L84E3
   84E9 7E 99 E2      [ 3]  681         jmp     L99D2
   84EC                     682 L84E3:
   84EC 81 57         [ 2]  683         cmpa    #0x57
   84EE 26 03         [ 3]  684         bne     L84EA
   84F0 7E 9A B4      [ 3]  685         jmp     L9AA4
   84F3                     686 L84EA:
   84F3 81 41         [ 2]  687         cmpa    #0x41
   84F5 26 17         [ 3]  688         bne     L8505
   84F7 BD 9D 4F      [ 6]  689         jsr     L9D18
   84FA 25 09         [ 3]  690         bcs     L84FC
   84FC 7F 00 30      [ 6]  691         clr     KEYUP
   84FF 7F 00 31      [ 6]  692         clr     KEYDOWN
   8502 7E 85 AD      [ 3]  693         jmp     L85A4
   8505                     694 L84FC:
   8505 7F 00 30      [ 6]  695         clr     KEYUP
   8508 7F 00 31      [ 6]  696         clr     KEYDOWN
   850B 7E 9A 8F      [ 3]  697         jmp     L9A7F
   850E                     698 L8505:
   850E 81 4B         [ 2]  699         cmpa    #0x4B
   8510 26 0B         [ 3]  700         bne     L8514
   8512 BD 9D 4F      [ 6]  701         jsr     L9D18
   8515 25 03         [ 3]  702         bcs     L8511
   8517 7E 85 AD      [ 3]  703         jmp     L85A4
   851A                     704 L8511:
   851A 7E 9A 8F      [ 3]  705         jmp     L9A7F
   851D                     706 L8514:
   851D 81 4A         [ 2]  707         cmpa    #0x4A
   851F 26 07         [ 3]  708         bne     L851F
   8521 86 01         [ 2]  709         ldaa    #0x01
   8523 97 AF         [ 3]  710         staa    (0x00AF)
   8525 7E 98 4C      [ 3]  711         jmp     L983C
   8528                     712 L851F:
   8528 81 4E         [ 2]  713         cmpa    #0x4E
   852A 26 0B         [ 3]  714         bne     L852E
   852C B6 10 8A      [ 4]  715         ldaa    (0x108A)
   852F 8A 02         [ 2]  716         oraa    #0x02
   8531 B7 10 8A      [ 4]  717         staa    (0x108A)
   8534 7E 84 56      [ 3]  718         jmp     L844D
   8537                     719 L852E:
   8537 81 4F         [ 2]  720         cmpa    #0x4F
   8539 26 06         [ 3]  721         bne     L8538
   853B BD 9D 4F      [ 6]  722         jsr     L9D18
   853E 7E 84 56      [ 3]  723         jmp     L844D
   8541                     724 L8538:
   8541 81 50         [ 2]  725         cmpa    #0x50
   8543 26 06         [ 3]  726         bne     L8542
   8545 BD 9D 4F      [ 6]  727         jsr     L9D18
   8548 7E 84 56      [ 3]  728         jmp     L844D
   854B                     729 L8542:
   854B 81 51         [ 2]  730         cmpa    #0x51
   854D 26 0B         [ 3]  731         bne     L8551
   854F B6 10 8A      [ 4]  732         ldaa    (0x108A)
   8552 8A 04         [ 2]  733         oraa    #0x04
   8554 B7 10 8A      [ 4]  734         staa    (0x108A)
   8557 7E 84 56      [ 3]  735         jmp     L844D
   855A                     736 L8551:
   855A 81 55         [ 2]  737         cmpa    #0x55
   855C 26 07         [ 3]  738         bne     L855C
   855E C6 01         [ 2]  739         ldab    #0x01
   8560 D7 B6         [ 3]  740         stab    (0x00B6)
   8562 7E 84 56      [ 3]  741         jmp     L844D
   8565                     742 L855C:
   8565 81 4C         [ 2]  743         cmpa    #0x4C
   8567 26 19         [ 3]  744         bne     L8579
   8569 7F 00 49      [ 6]  745         clr     SYNCCMD
   856C BD 9D 4F      [ 6]  746         jsr     L9D18
   856F 25 0E         [ 3]  747         bcs     L8576
   8571 BD AB 25      [ 6]  748         jsr     LAAE8
   8574 BD AB 93      [ 6]  749         jsr     LAB56
   8577 24 06         [ 3]  750         bcc     L8576
   8579 BD AB 62      [ 6]  751         jsr     LAB25
   857C BD AB 83      [ 6]  752         jsr     LAB46
   857F                     753 L8576:
   857F 7E 84 56      [ 3]  754         jmp     L844D
   8582                     755 L8579:
   8582 81 52         [ 2]  756         cmpa    #0x52
   8584 26 1A         [ 3]  757         bne     L8597
   8586 7F 00 49      [ 6]  758         clr     SYNCCMD
   8589 BD 9D 4F      [ 6]  759         jsr     L9D18
   858C 25 0F         [ 3]  760         bcs     L8594
   858E BD AB 25      [ 6]  761         jsr     LAAE8
   8591 BD AB 93      [ 6]  762         jsr     LAB56
   8594 25 07         [ 3]  763         bcs     L8594
   8596 86 FF         [ 2]  764         ldaa    #0xFF
   8598 A7 00         [ 4]  765         staa    0,X
   859A BD AB 25      [ 6]  766         jsr     LAAE8
   859D                     767 L8594:
   859D 7E 84 56      [ 3]  768         jmp     L844D
   85A0                     769 L8597:
   85A0 81 44         [ 2]  770         cmpa    #0x44
   85A2 26 09         [ 3]  771         bne     L85A4
   85A4 7F 00 49      [ 6]  772         clr     SYNCCMD
   85A7 BD AB EB      [ 6]  773         jsr     LABAE
   85AA 7E 84 56      [ 3]  774         jmp     L844D
   85AD                     775 L85A4:
   85AD 7D 00 75      [ 6]  776         tst     (0x0075)
   85B0 26 56         [ 3]  777         bne     L85FF
   85B2 7D 00 79      [ 6]  778         tst     (0x0079)
   85B5 26 51         [ 3]  779         bne     L85FF
   85B7 7D 00 30      [ 6]  780         tst     KEYUP
   85BA 26 07         [ 3]  781         bne     L85BA
   85BC 96 5B         [ 3]  782         ldaa    (0x005B)
   85BE 27 48         [ 3]  783         beq     L85FF
   85C0 7F 00 5B      [ 6]  784         clr     (0x005B)
   85C3                     785 L85BA:
   85C3 CC 00 64      [ 3]  786         ldd     #0x0064
   85C6 DD 23         [ 4]  787         std     CDTIMR5
   85C8                     788 L85BF:
   85C8 DC 23         [ 4]  789         ldd     CDTIMR5
   85CA 27 14         [ 3]  790         beq     L85D7
   85CC BD 9B 29      [ 6]  791         jsr     L9B19           ; do the random motions if enabled
   85CF B6 18 04      [ 4]  792         ldaa    PIA0PRA 
   85D2 88 FF         [ 2]  793         eora    #0xFF
   85D4 84 06         [ 2]  794         anda    #0x06
   85D6 81 06         [ 2]  795         cmpa    #0x06
   85D8 26 EE         [ 3]  796         bne     L85BF
   85DA 7F 00 30      [ 6]  797         clr     KEYUP
   85DD 7E 86 89      [ 3]  798         jmp     L8680
   85E0                     799 L85D7:
   85E0 7F 00 30      [ 6]  800         clr     KEYUP
   85E3 D6 62         [ 3]  801         ldab    BTNLITES
   85E5 C8 02         [ 2]  802         eorb    #0x02
   85E7 D7 62         [ 3]  803         stab    BTNLITES
   85E9 BD FA F9      [ 6]  804         jsr     BUTNLIT 
   85EC C4 02         [ 2]  805         andb    #0x02
   85EE 27 0D         [ 3]  806         beq     L85F4
   85F0 BD AA 55      [ 6]  807         jsr     LAA18
   85F3 C6 1E         [ 2]  808         ldab    #0x1E
   85F5 BD 8C 32      [ 6]  809         jsr     DLYSECSBY100    ; delay 0.3 sec
   85F8 7F 00 30      [ 6]  810         clr     KEYUP
   85FB 20 0B         [ 3]  811         bra     L85FF
   85FD                     812 L85F4:
   85FD BD AA 5A      [ 6]  813         jsr     LAA1D
   8600 C6 1E         [ 2]  814         ldab    #0x1E
   8602 BD 8C 32      [ 6]  815         jsr     DLYSECSBY100    ; delay 0.3 sec
   8605 7F 00 30      [ 6]  816         clr     KEYUP
   8608                     817 L85FF:
   8608 BD 9B 29      [ 6]  818         jsr     L9B19           ; do the random motions if enabled
   860B B6 10 0A      [ 4]  819         ldaa    PORTE
   860E 84 10         [ 2]  820         anda    #0x10
   8610 27 0B         [ 3]  821         beq     L8614
   8612 B6 18 04      [ 4]  822         ldaa    PIA0PRA 
   8615 88 FF         [ 2]  823         eora    #0xFF
   8617 84 07         [ 2]  824         anda    #0x07
   8619 81 06         [ 2]  825         cmpa    #0x06
   861B 26 1C         [ 3]  826         bne     L8630
   861D                     827 L8614:
   861D 7D 00 76      [ 6]  828         tst     (0x0076)
   8620 26 17         [ 3]  829         bne     L8630
   8622 7D 00 75      [ 6]  830         tst     (0x0075)
   8625 26 12         [ 3]  831         bne     L8630
   8627 D6 62         [ 3]  832         ldab    BTNLITES
   8629 C4 FC         [ 2]  833         andb    #0xFC
   862B D7 62         [ 3]  834         stab    BTNLITES
   862D BD FA F9      [ 6]  835         jsr     BUTNLIT 
   8630 BD AA 50      [ 6]  836         jsr     LAA13
   8633 BD AA 5A      [ 6]  837         jsr     LAA1D
   8636 7E 9A 70      [ 3]  838         jmp     L9A60
   8639                     839 L8630:
   8639 7D 00 31      [ 6]  840         tst     KEYDOWN
   863C 26 07         [ 3]  841         bne     L863C
   863E 96 5A         [ 3]  842         ldaa    (0x005A)
   8640 27 47         [ 3]  843         beq     L8680
   8642 7F 00 5A      [ 6]  844         clr     (0x005A)
   8645                     845 L863C:
   8645 CC 00 64      [ 3]  846         ldd     #0x0064
   8648 DD 23         [ 4]  847         std     CDTIMR5
   864A                     848 L8641:
   864A DC 23         [ 4]  849         ldd     CDTIMR5
   864C 27 13         [ 3]  850         beq     L8658
   864E BD 9B 29      [ 6]  851         jsr     L9B19           ; do the random motions if enabled
   8651 B6 18 04      [ 4]  852         ldaa    PIA0PRA 
   8654 88 FF         [ 2]  853         eora    #0xFF
   8656 84 06         [ 2]  854         anda    #0x06
   8658 81 06         [ 2]  855         cmpa    #0x06
   865A 26 EE         [ 3]  856         bne     L8641
   865C 7F 00 31      [ 6]  857         clr     KEYDOWN
   865F 20 28         [ 3]  858         bra     L8680
   8661                     859 L8658:
   8661 7F 00 31      [ 6]  860         clr     KEYDOWN
   8664 D6 62         [ 3]  861         ldab    BTNLITES
   8666 C8 01         [ 2]  862         eorb    #0x01
   8668 D7 62         [ 3]  863         stab    BTNLITES
   866A BD FA F9      [ 6]  864         jsr     BUTNLIT 
   866D C4 01         [ 2]  865         andb    #0x01
   866F 27 0D         [ 3]  866         beq     L8675
   8671 BD AA 49      [ 6]  867         jsr     LAA0C
   8674 C6 1E         [ 2]  868         ldab    #0x1E
   8676 BD 8C 32      [ 6]  869         jsr     DLYSECSBY100    ; delay 0.3 sec
   8679 7F 00 31      [ 6]  870         clr     KEYDOWN
   867C 20 0B         [ 3]  871         bra     L8680
   867E                     872 L8675:
   867E BD AA 50      [ 6]  873         jsr     LAA13
   8681 C6 1E         [ 2]  874         ldab    #0x1E
   8683 BD 8C 32      [ 6]  875         jsr     DLYSECSBY100    ; delay 0.3 sec
   8686 7F 00 31      [ 6]  876         clr     KEYDOWN
   8689                     877 L8680:
   8689 20 24         [ 3]  878         bra     L86A1           ; NEW - skip the whole tape start sequence (DVD)
                            879 ; ---- unreachable in 1.7: SVHS tape start sequence, not needed for DVD ----
   868B BD 86 B2      [ 6]  880         jsr     L86A4
   868E 25 1F         [ 3]  881         bcs     L86A1
   8690 7E 86 AF      [ 3]  882         jmp     L86A1           ; NEW
   8693 7F 00 4E      [ 6]  883         clr     MOVEENA
   8696 BD 99 B6      [ 6]  884         jsr     L99A6
   8699 BD 86 D4      [ 6]  885         jsr     L86C4           ; Reset boards 1-10
   869C 5F            [ 2]  886         clrb
   869D D7 62         [ 3]  887         stab    BTNLITES
   869F BD FA F9      [ 6]  888         jsr     BUTNLIT 
   86A2 C6 FD         [ 2]  889         ldab    #0xFD           ; tape deck STOP
   86A4 BD 86 F7      [ 6]  890         jsr     L86E7
   86A7 C6 04         [ 2]  891         ldab    #0x04           ; delay 4 secs
   86A9 BD 8C 12      [ 6]  892         jsr     DLYSECS         ;
   86AC 7E 84 88      [ 3]  893         jmp     L847F
                            894 ; ---- end of unreachable code ----
   86AF                     895 L86A1:
   86AF 7E 84 56      [ 3]  896         jmp     L844D
                            897 
   86B2                     898 L86A4:
   86B2 BD 9B 29      [ 6]  899         jsr     L9B19           ; do the random motions if enabled
   86B5 7F 00 23      [ 6]  900         clr     CDTIMR5
   86B8 86 19         [ 2]  901         ldaa    #0x19
   86BA 97 24         [ 3]  902         staa    CDTIMR5+1
   86BC 0C            [ 2]  903         clc                     ; NEW - report the tape as started (carry clear)
   86BD 39            [ 5]  904         rts                     ; NEW -   without waiting on PORTE bit 7
                            905 ; ---- unreachable in 1.7: SVHS tape running check (PORTE bit 7), not needed for DVD ----
   86BE B6 10 0A      [ 4]  906         ldaa    PORTE
   86C1 84 80         [ 2]  907         anda    #0x80
   86C3 27 02         [ 3]  908         beq     L86B7
   86C5                     909 L86B5:
   86C5 0D            [ 2]  910         sec
   86C6 39            [ 5]  911         rts
                            912 
   86C7                     913 L86B7:
   86C7 B6 10 0A      [ 4]  914         ldaa    PORTE
   86CA 84 80         [ 2]  915         anda    #0x80
   86CC 26 F7         [ 3]  916         bne     L86B5
   86CE 96 24         [ 3]  917         ldaa    CDTIMR5+1
   86D0 26 F5         [ 3]  918         bne     L86B7
   86D2 0C            [ 2]  919         clc
   86D3 39            [ 5]  920         rts
                            921 ; ---- end of unreachable code ----
                            922 
                            923 ; Reset boards 1-10 at:
                            924 ;         0x1080, 0x1084, 0x1088, 0x108c
                            925 ;         0x1090, 0x1094, 0x1098, 0x109c
                            926 ;         0x10a0, 0x10a4
                            927 
   86D4                     928 L86C4:
   86D4 CE 10 80      [ 3]  929         ldx     #0x1080
   86D7                     930 L86C7:
   86D7 86 30         [ 2]  931         ldaa    #0x30
   86D9 A7 01         [ 4]  932         staa    1,X             ; 0x30 -> PIAxCRA, CA2 low, DDR
   86DB A7 03         [ 4]  933         staa    3,X             ; 0x30 -> PIAxCRB, CB2 low, DDR
   86DD 86 FF         [ 2]  934         ldaa    #0xFF
   86DF A7 00         [ 4]  935         staa    0,X             ; 0xFF -> PIAxDDRA, all outputs
   86E1 A7 02         [ 4]  936         staa    2,X             ; 0xFF -> PIAxDDRB, all outputs
   86E3 86 34         [ 2]  937         ldaa    #0x34
   86E5 A7 01         [ 4]  938         staa    1,X             ; 0x34 -> PIAxCRA, CA2 low, PR
   86E7 A7 03         [ 4]  939         staa    3,X             ; 0x34 -> PIAxCRB, CA2 low, PR
   86E9 6F 00         [ 6]  940         clr     0,X             ; 0x00 -> PIAxPRA, all outputs low
   86EB 6F 02         [ 6]  941         clr     2,X             ; 0x00 -> PIAxPRB, all outputs low
   86ED 08            [ 3]  942         inx
   86EE 08            [ 3]  943         inx
   86EF 08            [ 3]  944         inx
   86F0 08            [ 3]  945         inx
   86F1 8C 10 A4      [ 4]  946         cpx     #0x10A4
   86F4 2F E1         [ 3]  947         ble     L86C7
   86F6 39            [ 5]  948         rts
                            949 
                            950 ; Set the tape deck to STOP, PLAY, REWIND, or EJECT
                            951 ;                B =   0xFD, 0xFB,   0xF7, or  0xEF
   86F7                     952 L86E7:
   86F7 36            [ 3]  953         psha
   86F8 BD 9B 29      [ 6]  954         jsr     L9B19           ; do the random motions if enabled
   86FB 96 AC         [ 3]  955         ldaa    DIAGSEG         ; A = diag buffer?
   86FD C1 FB         [ 2]  956         cmpb    #0xFB           ; if bit 2 of B is 0 (PLAY)
   86FF 26 04         [ 3]  957         bne     L86F5
   8701 84 FE         [ 2]  958         anda    #0xFE           ; clear A bit 0 (top)
   8703 20 0E         [ 3]  959         bra     L8703
   8705                     960 L86F5:
   8705 C1 F7         [ 2]  961         cmpb    #0xF7           ; if bit 3 of B is 0 (REWIND)
   8707 26 04         [ 3]  962         bne     L86FD
   8709 84 BF         [ 2]  963         anda    #0xBF           ; clear A bit 6 (middle)
   870B 20 06         [ 3]  964         bra     L8703
   870D                     965 L86FD:
   870D C1 FD         [ 2]  966         cmpb    #0xFD           ; if bit 1 of B is 0 (STOP)
   870F 26 02         [ 3]  967         bne     L8703
   8711 84 F7         [ 2]  968         anda    #0xF7           ; clear A bit 3 (bottom)
   8713                     969 L8703:
   8713 97 AC         [ 3]  970         staa    DIAGSEG         ; update diag display buffer
   8715 B7 18 06      [ 4]  971         staa    PIA0PRB         ; init bus based on A
   8718 BD 87 4A      [ 6]  972         jsr     L873A           ; clock diagnostic indicator
   871B 96 7A         [ 3]  973         ldaa    DECKLAT         ; buffer for tape deck / av switcher?
   871D 84 01         [ 2]  974         anda    #0x01           ; preserve a/v switcher bit
   871F 97 7A         [ 3]  975         staa    DECKLAT         ;
   8721 C4 FE         [ 2]  976         andb    #0xFE           ; set bits 7-1 based on B arg
   8723 DA 7A         [ 3]  977         orab    DECKLAT
   8725 F7 18 06      [ 4]  978         stab    PIA0PRB         ; put that on the bus
   8728 BD 87 85      [ 6]  979         jsr     L8775           ; clock the tape deck
   872B C6 32         [ 2]  980         ldab    #0x32
   872D BD 8C 32      [ 6]  981         jsr     DLYSECSBY100    ; delay 0.5 sec
   8730 C6 FE         [ 2]  982         ldab    #0xFE
   8732 DA 7A         [ 3]  983         orab    DECKLAT         ; all tape bits off
   8734 F7 18 06      [ 4]  984         stab    PIA0PRB         ; unpress tape buttons
   8737 D7 7A         [ 3]  985         stab    DECKLAT
   8739 BD 87 85      [ 6]  986         jsr     L8775           ; clock the tape deck
   873C 96 AC         [ 3]  987         ldaa    DIAGSEG
   873E 8A 49         [ 2]  988         oraa    #0x49           ; reset bits top,mid,bot
   8740 97 AC         [ 3]  989         staa    DIAGSEG
   8742 B7 18 06      [ 4]  990         staa    PIA0PRB 
   8745 BD 87 4A      [ 6]  991         jsr     L873A           ; clock diagnostic indicator
   8748 32            [ 4]  992         pula
   8749 39            [ 5]  993         rts
                            994 
                            995 ; clock diagnostic indicator
   874A                     996 L873A:
   874A B6 18 04      [ 4]  997         ldaa    PIA0PRA 
   874D 8A 20         [ 2]  998         oraa    #0x20
   874F B7 18 04      [ 4]  999         staa    PIA0PRA 
   8752 84 DF         [ 2] 1000         anda    #0xDF
   8754 B7 18 04      [ 4] 1001         staa    PIA0PRA 
   8757 39            [ 5] 1002         rts
                           1003 
   8758                    1004 L8748:
   8758 36            [ 3] 1005         psha
   8759 37            [ 3] 1006         pshb
   875A 96 AC         [ 3] 1007         ldaa    DIAGSEG         ; update state machine at AC?
                           1008                                 ;      gfedcba
   875C 8A 30         [ 2] 1009         oraa    #0x30           ; set bb11bbbb
   875E 84 FD         [ 2] 1010         anda    #0xFD           ; clr bb11bb0b
   8760 C5 20         [ 2] 1011         bitb    #0x20           ; tst bit 5 (f)
   8762 26 02         [ 3] 1012         bne     L8756           ; 
   8764 8A 02         [ 2] 1013         oraa    #0x02           ; set bit 1 (b)
   8766                    1014 L8756:
   8766 C5 04         [ 2] 1015         bitb    #0x04           ; tst bit 2 (c)
   8768 26 02         [ 3] 1016         bne     L875C
   876A 84 EF         [ 2] 1017         anda    #0xEF           ; clr bit 4 (e)
   876C                    1018 L875C:
   876C C5 08         [ 2] 1019         bitb    #0x08           ; tst bit 3 (d)
   876E 26 02         [ 3] 1020         bne     L8762
   8770 84 DF         [ 2] 1021         anda    #0xDF           ; clr bit 5 (f)
   8772                    1022 L8762:
   8772 B7 18 06      [ 4] 1023         staa    PIA0PRB 
   8775 97 AC         [ 3] 1024         staa    DIAGSEG
   8777 BD 87 4A      [ 6] 1025         jsr     L873A           ; clock diagnostic indicator
   877A 33            [ 4] 1026         pulb
   877B F7 18 06      [ 4] 1027         stab    PIA0PRB 
   877E D7 7B         [ 3] 1028         stab    AVLATCH
   8780 BD 87 93      [ 6] 1029         jsr     L8783
   8783 32            [ 4] 1030         pula
   8784 39            [ 5] 1031         rts
                           1032 
                           1033 ; High pulse on CB2, clock bits0-4 - 4 tape deck and 1 A/V switcher bit
   8785                    1034 L8775:
   8785 B6 18 07      [ 4] 1035         ldaa    PIA0CRB 
   8788 8A 38         [ 2] 1036         oraa    #0x38           
   878A B7 18 07      [ 4] 1037         staa    PIA0CRB         ; CB2 High
   878D 84 F7         [ 2] 1038         anda    #0xF7
   878F B7 18 07      [ 4] 1039         staa    PIA0CRB         ; CB2 Low
   8792 39            [ 5] 1040         rts
                           1041 
                           1042 ; High pulse on CA2
   8793                    1043 L8783:
   8793 B6 18 05      [ 4] 1044         ldaa    PIA0CRA 
   8796 8A 38         [ 2] 1045         oraa    #0x38
   8798 B7 18 05      [ 4] 1046         staa    PIA0CRA         ; CA2 High
   879B 84 F7         [ 2] 1047         anda    #0xF7
   879D B7 18 05      [ 4] 1048         staa    PIA0CRA         ; CA2 High
   87A0 39            [ 5] 1049         rts
                           1050 
                           1051 ; AVSEL1 = 0
   87A1                    1052 L8791:
   87A1 96 7A         [ 3] 1053         ldaa    DECKLAT
   87A3 84 FE         [ 2] 1054         anda    #0xFE
   87A5 36            [ 3] 1055         psha
   87A6 96 AC         [ 3] 1056         ldaa    DIAGSEG
   87A8 8A 04         [ 2] 1057         oraa    #0x04           ; clear segment C (lower right)
   87AA 97 AC         [ 3] 1058         staa    DIAGSEG
   87AC 32            [ 4] 1059         pula
   87AD                    1060 L879D:
   87AD 97 7A         [ 3] 1061         staa    DECKLAT
   87AF B7 18 06      [ 4] 1062         staa    PIA0PRB 
   87B2 BD 87 85      [ 6] 1063         jsr     L8775           ; AVSEL1 = low
   87B5 96 AC         [ 3] 1064         ldaa    DIAGSEG
   87B7 B7 18 06      [ 4] 1065         staa    PIA0PRB 
   87BA BD 87 4A      [ 6] 1066         jsr     L873A           ; clock diagnostic indicator
   87BD 39            [ 5] 1067         rts
                           1068 
   87BE                    1069 L87AE:
   87BE 96 7A         [ 3] 1070         ldaa    DECKLAT
   87C0 8A 01         [ 2] 1071         oraa    #0x01
   87C2 36            [ 3] 1072         psha
   87C3 96 AC         [ 3] 1073         ldaa    DIAGSEG
   87C5 84 FB         [ 2] 1074         anda    #0xFB
   87C7 97 AC         [ 3] 1075         staa    DIAGSEG
   87C9 32            [ 4] 1076         pula
   87CA 20 E1         [ 3] 1077         bra     L879D
                           1078 
                           1079 ; SCC init, aux serial
   87CC                    1080 L87BC:
   87CC CE 87 E2      [ 3] 1081         ldx     #L87D2
   87CF                    1082 L87BF:
   87CF A6 00         [ 4] 1083         ldaa    0,X
   87D1 81 FF         [ 2] 1084         cmpa    #0xFF
   87D3 27 0C         [ 3] 1085         beq     L87D1
   87D5 08            [ 3] 1086         inx
   87D6 B7 18 0D      [ 4] 1087         staa    SCCCTRLA
   87D9 A6 00         [ 4] 1088         ldaa    0,X
   87DB 08            [ 3] 1089         inx
   87DC B7 18 0D      [ 4] 1090         staa    SCCCTRLA
   87DF 20 EE         [ 3] 1091         bra     L87BF
   87E1                    1092 L87D1:
   87E1 39            [ 5] 1093         rts
                           1094 
                           1095 ; data table for aux serial config
   87E2                    1096 L87D2:
   87E2 09 8A              1097         .byte   0x09,0x8a       ; channel reset B, MIE on, DLC off, no vector
   87E4 01 00              1098         .byte   0x01,0x00       ; irq on special condition only
   87E6 0C 18              1099         .byte   0x0c,0x18       ; Lower byte of time constant
   87E8 0D 00              1100         .byte   0x0d,0x00       ; Upper byte of time constant
   87EA 04 44              1101         .byte   0x04,0x44       ; X16 clock mode, 8-bit sync char, 1 stop bit, no parity
   87EC 0E 63              1102         .byte   0x0e,0x63       ; Disable DPLL, BR enable & source
   87EE 05 68              1103         .byte   0x05,0x68       ; No DTR/RTS, Tx 8 bits/char, Tx enable
   87F0 0B 56              1104         .byte   0x0b,0x56       ; Rx & Tx & TRxC clk from BR gen
   87F2 03 C1              1105         .byte   0x03,0xc1       ; Rx 8 bits/char, Rx Enable
                           1106         ;   tc = 4Mhz / (2 * DesiredRate * BRClockPeriod) - 2
                           1107         ;   DesiredRate=~4800 bps with tc=0x18 and BRClockPeriod=16
   87F4 0F 00              1108         .byte   0x0f,0x00       ; end of table marker
   87F6 FF FF              1109         .byte   0xff,0xff
                           1110 
                           1111 ; SCC init, sync tape data
   87F8                    1112 L87E8:
   87F8 CE F8 57      [ 3] 1113         ldx     #LF857
   87FB                    1114 L87EB:
   87FB A6 00         [ 4] 1115         ldaa    0,X
   87FD 81 FF         [ 2] 1116         cmpa    #0xFF
   87FF 27 0C         [ 3] 1117         beq     L87FD
   8801 08            [ 3] 1118         inx
   8802 B7 18 0C      [ 4] 1119         staa    SCCCTRLB
   8805 A6 00         [ 4] 1120         ldaa    0,X
   8807 08            [ 3] 1121         inx
   8808 B7 18 0C      [ 4] 1122         staa    SCCCTRLB
   880B 20 EE         [ 3] 1123         bra     L87EB
   880D                    1124 L87FD:
   880D 20 16         [ 3] 1125         bra     L8815
                           1126 
                           1127 ; data table for sync tape data config
   880F 09 8A              1128         .byte   0x09,0x8a       ; channel reset B, MIE on, DLC off, no vector
   8811 01 10              1129         .byte   0x01,0x10       ; irq on all character received
   8813 0C 18              1130         .byte   0x0c,0x18       ; Lower byte of time constant
   8815 0D 00              1131         .byte   0x0d,0x00       ; Upper byte of time constant
   8817 04 04              1132         .byte   0x04,0x04       ; X1 clock mode, 8-bit sync char, 1 stop bit, no parity
   8819 0E 63              1133         .byte   0x0e,0x63       ; Disable DPLL, BR enable & source
   881B 05 68              1134         .byte   0x05,0x68       ; No DTR/RTS, Tx 8 bits/char, Tx enable
   881D 0B 01              1135         .byte   0x0b,0x01       ; ~RTxC pin is Recv/Xmit clock, ~TRxC is xmit clk
   881F 03 C1              1136         .byte   0x03,0xc1       ; Rx 8 bits/char, Rx Enable
   8821 0F 00              1137         .byte   0x0f,0x00       ; end of table marker
   8823 FF FF              1138         .byte   0xff,0xff
                           1139 
                           1140 ; Install IRQ and SCI interrupt handlers
   8825                    1141 L8815:
   8825 CE 88 4E      [ 3] 1142         ldx     #L883E          ; Install IRQ interrupt handler
   8828 FF 01 28      [ 5] 1143         stx     (0x0128)
   882B 86 7E         [ 2] 1144         ldaa    #0x7E
   882D B7 01 27      [ 4] 1145         staa    (0x0127)
   8830 CE 88 42      [ 3] 1146         ldx     #L8832          ; Install SCI interrupt handler
   8833 FF 01 01      [ 5] 1147         stx     (0x0101)
   8836 B7 01 00      [ 4] 1148         staa    (0x0100)
   8839 B6 10 2D      [ 4] 1149         ldaa    SCCR2           ; enable SCI receive interrupts
   883C 8A 20         [ 2] 1150         oraa    #0x20
   883E B7 10 2D      [ 4] 1151         staa    SCCR2  
   8841 39            [ 5] 1152         rts
                           1153 
                           1154 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1155 
                           1156 ; SCI Interrupt handler, normal serial
                           1157 
   8842                    1158 L8832:
   8842 B6 10 2E      [ 4] 1159         ldaa    SCSR
   8845 B6 10 2F      [ 4] 1160         ldaa    SCDR
   8848 7C 00 48      [ 6] 1161         inc     SYNCCNT         ; increment bytes received
   884B 7E 88 72      [ 3] 1162         jmp     L8862           ; handle incoming data the same from SCI or SCC
                           1163 
                           1164 ; IRQ Interrupt handler, aux serial
                           1165 
   884E                    1166 L883E:
   884E 86 01         [ 2] 1167         ldaa    #0x01
   8850 B7 18 0C      [ 4] 1168         staa    SCCCTRLB
   8853 B6 18 0C      [ 4] 1169         ldaa    SCCCTRLB        ; read 3 error bits
   8856 84 70         [ 2] 1170         anda    #0x70
   8858 26 1F         [ 3] 1171         bne     L8869           ; if errors, jump ahead
   885A 86 0A         [ 2] 1172         ldaa    #0x0A
   885C B7 18 0C      [ 4] 1173         staa    SCCCTRLB
   885F B6 18 0C      [ 4] 1174         ldaa    SCCCTRLB        ; read clocks missing bits
   8862 84 C0         [ 2] 1175         anda    #0xC0
   8864 26 22         [ 3] 1176         bne     L8878           ; clocks missing, jump ahead
   8866 B6 18 0C      [ 4] 1177         ldaa    SCCCTRLB        ; check character available
   8869 44            [ 2] 1178         lsra
   886A 24 35         [ 3] 1179         bcc     L8891           ; if no char available, clear register and exit
   886C 7C 00 48      [ 6] 1180         inc     SYNCCNT         ; increment bytes received
   886F B6 18 0E      [ 4] 1181         ldaa    SCCDATAB        ; read good data byte
                           1182 
                           1183 ; handle incoming data byte
   8872                    1184 L8862:
   8872 BD FA A3      [ 6] 1185         jsr     SERIALW         ; echo it to serial
   8875 97 4A         [ 3] 1186         staa    SYNCBYTE        ; store it here
   8877 20 2D         [ 3] 1187         bra     L8896
                           1188 
                           1189 ; errors reading from SCC
   8879                    1190 L8869:
   8879 B6 18 0E      [ 4] 1191         ldaa    SCCDATAB        ; read bad byte
   887C 86 30         [ 2] 1192         ldaa    #0x30
   887E B7 18 0C      [ 4] 1193         staa    SCCCTRLB        ; send error reset (Register 0)
   8881 86 07         [ 2] 1194         ldaa    #0x07
   8883 BD FA A3      [ 6] 1195         jsr     SERIALW         ; send bell to serial
   8886 0C            [ 2] 1196         clc
   8887 3B            [12] 1197         rti
                           1198 
                           1199 ; clocks missing?
   8888                    1200 L8878:
   8888 86 07         [ 2] 1201         ldaa    #0x07
   888A BD FA A3      [ 6] 1202         jsr     SERIALW         ; send bell to serial
   888D 86 0E         [ 2] 1203         ldaa    #0x0E
   888F B7 18 0C      [ 4] 1204         staa    SCCCTRLB
   8892 86 43         [ 2] 1205         ldaa    #0x43
   8894 B7 18 0C      [ 4] 1206         staa    SCCCTRLB        ; send reset missing clock
   8897 B6 18 0E      [ 4] 1207         ldaa    SCCDATAB
   889A 86 07         [ 2] 1208         ldaa    #0x07
   889C BD FA A3      [ 6] 1209         jsr     SERIALW         ; send 2nd bell to serial
   889F 0D            [ 2] 1210         sec
   88A0 3B            [12] 1211         rti
                           1212 
                           1213 ; clear receive data reg and return
   88A1                    1214 L8891:
   88A1 B6 18 0E      [ 4] 1215         ldaa    SCCDATAB
   88A4 0C            [ 2] 1216         clc
   88A5 3B            [12] 1217         rti
                           1218 
                           1219 ; Parse byte from tape
   88A6                    1220 L8896:
   88A6 84 7F         [ 2] 1221         anda    #0x7F           ; should all be 7-bits, ignore bit 7
   88A8 81 24         [ 2] 1222         cmpa    #0x24           ;'$'
   88AA 27 44         [ 3] 1223         beq     L88E0           ; count it and exit
   88AC 81 25         [ 2] 1224         cmpa    #0x25           ;'%'
   88AE 27 40         [ 3] 1225         beq     L88E0           ; count it and exit
   88B0 81 20         [ 2] 1226         cmpa    #0x20           ;' '
   88B2 27 3A         [ 3] 1227         beq     L88DE           ; just exit
   88B4 81 30         [ 2] 1228         cmpa    #0x30           ;'0'
   88B6 25 35         [ 3] 1229         bcs     L88DD           ; < 0x30, exit
   88B8 97 12         [ 3] 1230         staa    TEMP1           ; store it here
   88BA 96 4D         [ 3] 1231         ldaa    SYNCESC         ; check number of '$' or '%'
   88BC 81 02         [ 2] 1232         cmpa    #0x02
   88BE 25 09         [ 3] 1233         bcs     L88B9           ; < 2, jump ahead
   88C0 7F 00 4D      [ 6] 1234         clr     SYNCESC         ; clear number of '$' or '%'
   88C3 96 12         [ 3] 1235         ldaa    TEMP1
   88C5 97 49         [ 3] 1236         staa    SYNCCMD         ; store the character here - character is 0x30 or higher
   88C7 20 24         [ 3] 1237         bra     L88DD           ; exit
   88C9                    1238 L88B9:
   88C9 7D 00 4E      [ 6] 1239         tst     MOVEENA         ; is 4E 0??? (related to random motions?)
   88CC 27 1F         [ 3] 1240         beq     L88DD           ; if so, exit
   88CE 86 78         [ 2] 1241         ldaa    #0x78           ; 120
   88D0 97 63         [ 3] 1242         staa    (0x0063)        ; start 12 second timer
   88D2 97 64         [ 3] 1243         staa    (0x0064)        ; reset boards before next random motion
   88D4 96 12         [ 3] 1244         ldaa    TEMP1
   88D6 81 40         [ 2] 1245         cmpa    #0x40
   88D8 24 07         [ 3] 1246         bcc     L88D1           ; if char >= 0x40, jump ahead
   88DA 97 4C         [ 3] 1247         staa    SYNCBRD         ; store code from 0x30 to 0x3F here
   88DC 7F 00 4D      [ 6] 1248         clr     SYNCESC         ; more code to process
   88DF 20 0C         [ 3] 1249         bra     L88DD           ; go to rti
   88E1                    1250 L88D1:
   88E1 81 60         [ 2] 1251         cmpa    #0x60       
   88E3 24 08         [ 3] 1252         bcc     L88DD           ; if char >= 0x60, exit
   88E5 97 4B         [ 3] 1253         staa    SYNCCHAN        ; store code from 0x40 to 0x5F here
   88E7 7F 00 4D      [ 6] 1254         clr     SYNCESC         ; more code to process
   88EA BD 88 F5      [ 6] 1255         jsr     L88E5           ; jump ahead
   88ED                    1256 L88DD:
   88ED 3B            [12] 1257         rti
                           1258 
   88EE                    1259 L88DE:
   88EE 20 FD         [ 3] 1260         bra     L88DD           ; go to rti
   88F0                    1261 L88E0:
   88F0 7C 00 4D      [ 6] 1262         inc     SYNCESC         ; count $ or %
   88F3 20 F9         [ 3] 1263         bra     L88DE           ; exit
   88F5                    1264 L88E5:
   88F5 D6 4B         [ 3] 1265         ldab    SYNCCHAN
   88F7 96 4C         [ 3] 1266         ldaa    SYNCBRD
   88F9 7D 04 5C      [ 6] 1267         tst     (0x045C)        ; R12/CNR?
   88FC 27 0D         [ 3] 1268         beq     L88FB           ; if R12, jump ahead
   88FE 81 3C         [ 2] 1269         cmpa    #0x3C
   8900 25 09         [ 3] 1270         bcs     L88FB           ; if char < 0x3C, jump ahead
   8902 81 3F         [ 2] 1271         cmpa    #0x3F
   8904 22 05         [ 3] 1272         bhi     L88FB           ; if char > 0x3F, jump ahead 
   8906 BD 89 A3      [ 6] 1273         jsr     L8993           ; process char (0x3C-0x3F)
   8909 20 65         [ 3] 1274         bra     L8960           ; rts
   890B                    1275 L88FB:
   890B 1A 83 30 48   [ 5] 1276         cpd     #0x3048
   890F 27 79         [ 3] 1277         beq     L897A           ; turn off 3 bits on boards 1,3,4
   8911 1A 83 31 48   [ 5] 1278         cpd     #0x3148
   8915 27 5A         [ 3] 1279         beq     L8961           ; turn on 3 bits on boards 1,3,4
   8917 1A 83 34 4D   [ 5] 1280         cpd     #0x344D
   891B 27 6D         [ 3] 1281         beq     L897A           ; turn off 3 bits on boards 1,3,4
   891D 1A 83 35 4D   [ 5] 1282         cpd     #0x354D
   8921 27 4E         [ 3] 1283         beq     L8961           ; turn on 3 bits on boards 1,3,4
   8923 1A 83 36 4D   [ 5] 1284         cpd     #0x364D
   8927 27 61         [ 3] 1285         beq     L897A           ; turn off 3 bits on boards 1,3,4
   8929 1A 83 37 4D   [ 5] 1286         cpd     #0x374D
   892D 27 42         [ 3] 1287         beq     L8961           ; turn on 3 bits on boards 1,3,4
   892F CE 10 80      [ 3] 1288         ldx     #0x1080
   8932 D6 4C         [ 3] 1289         ldab    SYNCBRD
   8934 C0 30         [ 2] 1290         subb    #0x30
   8936 54            [ 2] 1291         lsrb
   8937 58            [ 2] 1292         aslb
   8938 58            [ 2] 1293         aslb
   8939 3A            [ 3] 1294         abx
   893A D6 4B         [ 3] 1295         ldab    SYNCCHAN
   893C C1 50         [ 2] 1296         cmpb    #0x50
   893E 24 30         [ 3] 1297         bcc     L8960           ; if char >= 0x50, return
   8940 C1 47         [ 2] 1298         cmpb    #0x47           
   8942 23 02         [ 3] 1299         bls     L8936           ; if char <= 0x47, skip increments
   8944 08            [ 3] 1300         inx                     ; skip to port B of this PIA
   8945 08            [ 3] 1301         inx
   8946                    1302 L8936:
   8946 C0 40         [ 2] 1303         subb    #0x40           ; 
   8948 C4 07         [ 2] 1304         andb    #0x07
   894A 4F            [ 2] 1305         clra
   894B 0D            [ 2] 1306         sec
   894C 49            [ 2] 1307         rola
   894D 5D            [ 2] 1308         tstb
   894E 27 04         [ 3] 1309         beq     L8944  
   8950                    1310 L8940:
   8950 49            [ 2] 1311         rola
   8951 5A            [ 2] 1312         decb
   8952 26 FC         [ 3] 1313         bne     L8940  
   8954                    1314 L8944:
   8954 97 50         [ 3] 1315         staa    BITMASK
   8956 96 4C         [ 3] 1316         ldaa    SYNCBRD
   8958 84 01         [ 2] 1317         anda    #0x01
   895A 27 08         [ 3] 1318         beq     L8954
                           1319 ; set bit to a 1 using the mask
   895C A6 00         [ 4] 1320         ldaa    0,X
   895E 9A 50         [ 3] 1321         oraa    BITMASK
   8960 A7 00         [ 4] 1322         staa    0,X
   8962 20 0C         [ 3] 1323         bra     L8960
                           1324 ; set bit to 0 using the mask
   8964                    1325 L8954:
   8964 96 50         [ 3] 1326         ldaa    BITMASK
   8966 88 FF         [ 2] 1327         eora    #0xFF
   8968 97 50         [ 3] 1328         staa    BITMASK
   896A A6 00         [ 4] 1329         ldaa    0,X
   896C 94 50         [ 3] 1330         anda    BITMASK
   896E A7 00         [ 4] 1331         staa    0,X
   8970                    1332 L8960:
   8970 39            [ 5] 1333         rts
                           1334 
                           1335 ; turn on 3 bits on boards 1,3,4
   8971                    1336 L8961:
   8971 B6 10 82      [ 4] 1337         ldaa    (0x1082)
   8974 8A 01         [ 2] 1338         oraa    #0x01           ; board 1, PIA A, bit 0
   8976 B7 10 82      [ 4] 1339         staa    (0x1082)
   8979 B6 10 8A      [ 4] 1340         ldaa    (0x108A)
   897C 8A 20         [ 2] 1341         oraa    #0x20           ; board 3, PIA B, bit 5
   897E B7 10 8A      [ 4] 1342         staa    (0x108A)
   8981 B6 10 8E      [ 4] 1343         ldaa    (0x108E)        ; board 4, PIA B, bit 5
   8984 8A 20         [ 2] 1344         oraa    #0x20
   8986 B7 10 8E      [ 4] 1345         staa    (0x108E)
   8989 39            [ 5] 1346         rts
                           1347 
                           1348 ; turn off 3 bits on boards 1,3,4
   898A                    1349 L897A:
   898A B6 10 82      [ 4] 1350         ldaa    (0x1082)
   898D 84 FE         [ 2] 1351         anda    #0xFE
   898F B7 10 82      [ 4] 1352         staa    (0x1082)
   8992 B6 10 8A      [ 4] 1353         ldaa    (0x108A)
   8995 84 DF         [ 2] 1354         anda    #0xDF
   8997 B7 10 8A      [ 4] 1355         staa    (0x108A)
   899A B6 10 8E      [ 4] 1356         ldaa    (0x108E)
   899D 84 DF         [ 2] 1357         anda    #0xDF
   899F B7 10 8E      [ 4] 1358         staa    (0x108E)
   89A2 39            [ 5] 1359         rts
                           1360 
                           1361 ; process 0x3C-0x3F in CNR mode
   89A3                    1362 L8993:
   89A3 3C            [ 4] 1363         pshx
   89A4 81 3D         [ 2] 1364         cmpa    #0x3D
   89A6 22 05         [ 3] 1365         bhi     L899D           ; if char > 0x3D use second table
   89A8 CE F7 80      [ 3] 1366         ldx     #LF780          ; table at the end
   89AB 20 03         [ 3] 1367         bra     L89A0           ; else use first table
   89AD                    1368 L899D:
   89AD CE F7 A0      [ 3] 1369         ldx     #LF7A0          ; table at the end
   89B0                    1370 L89A0:
   89B0 C0 40         [ 2] 1371         subb    #0x40           
   89B2 58            [ 2] 1372         aslb
   89B3 3A            [ 3] 1373         abx
   89B4 81 3C         [ 2] 1374         cmpa    #0x3C
   89B6 27 34         [ 3] 1375         beq     L89DC           ; board 7 - turn off A & B with table value mask 
   89B8 81 3D         [ 2] 1376         cmpa    #0x3D
   89BA 27 0A         [ 3] 1377         beq     L89B6           ; board 7 - turn on A & B with table value mask
   89BC 81 3E         [ 2] 1378         cmpa    #0x3E
   89BE 27 4B         [ 3] 1379         beq     L89FB           ; board 8 - turn off A & B with table value mask 
   89C0 81 3F         [ 2] 1380         cmpa    #0x3F
   89C2 27 15         [ 3] 1381         beq     L89C9           ; board 8 - turn on A & B with table value mask
   89C4 38            [ 5] 1382         pulx
   89C5 39            [ 5] 1383         rts
                           1384 
                           1385 ; board 7 - turn on A & B with table value mask
   89C6                    1386 L89B6:
   89C6 B6 10 98      [ 4] 1387         ldaa    (0x1098)
   89C9 AA 00         [ 4] 1388         oraa    0,X
   89CB B7 10 98      [ 4] 1389         staa    (0x1098)
   89CE 08            [ 3] 1390         inx
   89CF B6 10 9A      [ 4] 1391         ldaa    (0x109A)
   89D2 AA 00         [ 4] 1392         oraa    0,X
   89D4 B7 10 9A      [ 4] 1393         staa    (0x109A)
   89D7 38            [ 5] 1394         pulx
   89D8 39            [ 5] 1395         rts
                           1396 
                           1397 ; board 8 - turn on A & B with table value mask
   89D9                    1398 L89C9:
   89D9 B6 10 9C      [ 4] 1399         ldaa    (0x109C)
   89DC AA 00         [ 4] 1400         oraa    0,X
   89DE B7 10 9C      [ 4] 1401         staa    (0x109C)
   89E1 08            [ 3] 1402         inx
   89E2 B6 10 9E      [ 4] 1403         ldaa    (0x109E)
   89E5 AA 00         [ 4] 1404         oraa    0,X
   89E7 B7 10 9E      [ 4] 1405         staa    (0x109E)
   89EA 38            [ 5] 1406         pulx
   89EB 39            [ 5] 1407         rts
                           1408 
                           1409 ; board 7 - turn off A & B with table value mask
   89EC                    1410 L89DC:
   89EC E6 00         [ 4] 1411         ldab    0,X
   89EE C8 FF         [ 2] 1412         eorb    #0xFF
   89F0 D7 12         [ 3] 1413         stab    TEMP1
   89F2 B6 10 98      [ 4] 1414         ldaa    (0x1098)
   89F5 94 12         [ 3] 1415         anda    TEMP1
   89F7 B7 10 98      [ 4] 1416         staa    (0x1098)
   89FA 08            [ 3] 1417         inx
   89FB E6 00         [ 4] 1418         ldab    0,X
   89FD C8 FF         [ 2] 1419         eorb    #0xFF
   89FF D7 12         [ 3] 1420         stab    TEMP1
   8A01 B6 10 9A      [ 4] 1421         ldaa    (0x109A)
   8A04 94 12         [ 3] 1422         anda    TEMP1
   8A06 B7 10 9A      [ 4] 1423         staa    (0x109A)
   8A09 38            [ 5] 1424         pulx
   8A0A 39            [ 5] 1425         rts
                           1426 
                           1427 ; board 8 - turn off A & B with table value mask
   8A0B                    1428 L89FB:
   8A0B E6 00         [ 4] 1429         ldab    0,X
   8A0D C8 FF         [ 2] 1430         eorb    #0xFF
   8A0F D7 12         [ 3] 1431         stab    TEMP1
   8A11 B6 10 9C      [ 4] 1432         ldaa    (0x109C)
   8A14 94 12         [ 3] 1433         anda    TEMP1
   8A16 B7 10 9C      [ 4] 1434         staa    (0x109C)
   8A19 08            [ 3] 1435         inx
   8A1A E6 00         [ 4] 1436         ldab    0,X
   8A1C C8 FF         [ 2] 1437         eorb    #0xFF
   8A1E D7 12         [ 3] 1438         stab    TEMP1
   8A20 B6 10 9E      [ 4] 1439         ldaa    (0x109E)
   8A23 94 12         [ 3] 1440         anda    TEMP1
   8A25 B7 10 9E      [ 4] 1441         staa    (0x109E)
   8A28 38            [ 5] 1442         pulx
   8A29 39            [ 5] 1443         rts
                           1444 
                           1445 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1446 
   8A2A                    1447 L8A1A:
                           1448 ; Parse text with compressed ANSI stuff from table location in X
   8A2A 3C            [ 4] 1449         pshx
   8A2B                    1450 L8A1B:
   8A2B 86 04         [ 2] 1451         ldaa    #0x04
   8A2D B5 18 0D      [ 4] 1452         bita    SCCCTRLA
   8A30 27 F9         [ 3] 1453         beq     L8A1B  
   8A32 A6 00         [ 4] 1454         ldaa    0,X     
   8A34 26 03         [ 3] 1455         bne     L8A29           ; if not nul, continue
   8A36 7E 8B 31      [ 3] 1456         jmp     L8B21           ; else jump to exit
                           1457 ; process ^0123 into ESC[01;23H - ANSI Cursor positioning - (1 based)
   8A39                    1458 L8A29:
   8A39 08            [ 3] 1459         inx
   8A3A 81 5E         [ 2] 1460         cmpa    #0x5E           ; is it a '^' ?
   8A3C 26 1D         [ 3] 1461         bne     L8A4B           ; no, jump ahead
   8A3E A6 00         [ 4] 1462         ldaa    0,X             ; yes, get the next char
   8A40 08            [ 3] 1463         inx
   8A41 B7 05 92      [ 4] 1464         staa    (0x0592)    
   8A44 A6 00         [ 4] 1465         ldaa    0,X     
   8A46 08            [ 3] 1466         inx
   8A47 B7 05 93      [ 4] 1467         staa    (0x0593)
   8A4A A6 00         [ 4] 1468         ldaa    0,X     
   8A4C 08            [ 3] 1469         inx
   8A4D B7 05 95      [ 4] 1470         staa    (0x0595)
   8A50 A6 00         [ 4] 1471         ldaa    0,X     
   8A52 08            [ 3] 1472         inx
   8A53 B7 05 96      [ 4] 1473         staa    (0x0596)
   8A56 BD 8B 33      [ 6] 1474         jsr     L8B23
   8A59 20 D0         [ 3] 1475         bra     L8A1B  
                           1476 ; process @...
   8A5B                    1477 L8A4B:
   8A5B 81 40         [ 2] 1478         cmpa    #0x40           ; is it a '@' ?
   8A5D 26 3B         [ 3] 1479         bne     L8A8A  
   8A5F 1A EE 00      [ 6] 1480         ldy     0,X
   8A62 08            [ 3] 1481         inx
   8A63 08            [ 3] 1482         inx
   8A64 86 30         [ 2] 1483         ldaa    #0x30
   8A66 97 B1         [ 3] 1484         staa    CVTDIGIT
   8A68 18 A6 00      [ 5] 1485         ldaa    0,Y
   8A6B                    1486 L8A5B:
   8A6B 81 64         [ 2] 1487         cmpa    #0x64
   8A6D 25 07         [ 3] 1488         bcs     L8A66  
   8A6F 7C 00 B1      [ 6] 1489         inc     CVTDIGIT
   8A72 80 64         [ 2] 1490         suba    #0x64
   8A74 20 F5         [ 3] 1491         bra     L8A5B  
   8A76                    1492 L8A66:
   8A76 36            [ 3] 1493         psha
   8A77 96 B1         [ 3] 1494         ldaa    CVTDIGIT
   8A79 BD 8B 4B      [ 6] 1495         jsr     L8B3B
   8A7C 86 30         [ 2] 1496         ldaa    #0x30
   8A7E 97 B1         [ 3] 1497         staa    CVTDIGIT
   8A80 32            [ 4] 1498         pula
   8A81                    1499 L8A71:
   8A81 81 0A         [ 2] 1500         cmpa    #0x0A
   8A83 25 07         [ 3] 1501         bcs     L8A7C  
   8A85 7C 00 B1      [ 6] 1502         inc     CVTDIGIT
   8A88 80 0A         [ 2] 1503         suba    #0x0A
   8A8A 20 F5         [ 3] 1504         bra     L8A71  
   8A8C                    1505 L8A7C:
   8A8C 36            [ 3] 1506         psha
   8A8D 96 B1         [ 3] 1507         ldaa    CVTDIGIT
   8A8F BD 8B 4B      [ 6] 1508         jsr     L8B3B
   8A92 32            [ 4] 1509         pula
   8A93 8B 30         [ 2] 1510         adda    #0x30
   8A95 BD 8B 4B      [ 6] 1511         jsr     L8B3B
   8A98 20 91         [ 3] 1512         bra     L8A1B
                           1513 ; process |...
   8A9A                    1514 L8A8A:
   8A9A 81 7C         [ 2] 1515         cmpa    #0x7C           ; is it a '|' ?
   8A9C 26 59         [ 3] 1516         bne     L8AE7  
   8A9E 1A EE 00      [ 6] 1517         ldy     0,X     
   8AA1 08            [ 3] 1518         inx
   8AA2 08            [ 3] 1519         inx
   8AA3 86 30         [ 2] 1520         ldaa    #0x30
   8AA5 97 B1         [ 3] 1521         staa    CVTDIGIT
   8AA7 18 EC 00      [ 6] 1522         ldd     0,Y     
   8AAA                    1523 L8A9A:
   8AAA 1A 83 27 10   [ 5] 1524         cpd     #0x2710
   8AAE 25 08         [ 3] 1525         bcs     L8AA8  
   8AB0 7C 00 B1      [ 6] 1526         inc     CVTDIGIT
   8AB3 83 27 10      [ 4] 1527         subd    #0x2710
   8AB6 20 F2         [ 3] 1528         bra     L8A9A  
   8AB8                    1529 L8AA8:
   8AB8 36            [ 3] 1530         psha
   8AB9 96 B1         [ 3] 1531         ldaa    CVTDIGIT
   8ABB BD 8B 4B      [ 6] 1532         jsr     L8B3B
   8ABE 86 30         [ 2] 1533         ldaa    #0x30
   8AC0 97 B1         [ 3] 1534         staa    CVTDIGIT
   8AC2 32            [ 4] 1535         pula
   8AC3                    1536 L8AB3:
   8AC3 1A 83 03 E8   [ 5] 1537         cpd     #0x03E8
   8AC7 25 08         [ 3] 1538         bcs     L8AC1  
   8AC9 7C 00 B1      [ 6] 1539         inc     CVTDIGIT
   8ACC 83 03 E8      [ 4] 1540         subd    #0x03E8
   8ACF 20 F2         [ 3] 1541         bra     L8AB3  
   8AD1                    1542 L8AC1:
   8AD1 36            [ 3] 1543         psha
   8AD2 96 B1         [ 3] 1544         ldaa    CVTDIGIT
   8AD4 BD 8B 4B      [ 6] 1545         jsr     L8B3B
   8AD7 86 30         [ 2] 1546         ldaa    #0x30
   8AD9 97 B1         [ 3] 1547         staa    CVTDIGIT
   8ADB 32            [ 4] 1548         pula
   8ADC                    1549 L8ACC:
   8ADC 1A 83 00 64   [ 5] 1550         cpd     #0x0064
   8AE0 25 08         [ 3] 1551         bcs     L8ADA  
   8AE2 7C 00 B1      [ 6] 1552         inc     CVTDIGIT
   8AE5 83 00 64      [ 4] 1553         subd    #0x0064
   8AE8 20 F2         [ 3] 1554         bra     L8ACC  
   8AEA                    1555 L8ADA:
   8AEA 96 B1         [ 3] 1556         ldaa    CVTDIGIT
   8AEC BD 8B 4B      [ 6] 1557         jsr     L8B3B
   8AEF 86 30         [ 2] 1558         ldaa    #0x30
   8AF1 97 B1         [ 3] 1559         staa    CVTDIGIT
   8AF3 17            [ 2] 1560         tba
   8AF4 7E 8A 81      [ 3] 1561         jmp     L8A71
                           1562 ; process ~...
   8AF7                    1563 L8AE7:
   8AF7 81 7E         [ 2] 1564         cmpa    #0x7E           ; is it a '~' ?
   8AF9 26 18         [ 3] 1565         bne     L8B03  
   8AFB E6 00         [ 4] 1566         ldab    0,X     
   8AFD C0 30         [ 2] 1567         subb    #0x30
   8AFF 08            [ 3] 1568         inx
   8B00 1A EE 00      [ 6] 1569         ldy     0,X     
   8B03 08            [ 3] 1570         inx
   8B04 08            [ 3] 1571         inx
   8B05                    1572 L8AF5:
   8B05 18 A6 00      [ 5] 1573         ldaa    0,Y     
   8B08 18 08         [ 4] 1574         iny
   8B0A BD 8B 4B      [ 6] 1575         jsr     L8B3B
   8B0D 5A            [ 2] 1576         decb
   8B0E 26 F5         [ 3] 1577         bne     L8AF5  
   8B10 7E 8A 2B      [ 3] 1578         jmp     L8A1B
                           1579 ; process %...
   8B13                    1580 L8B03:
   8B13 81 25         [ 2] 1581         cmpa    #0x25           ; is it a '%' ?
   8B15 26 14         [ 3] 1582         bne     L8B1B  
   8B17 CE 05 90      [ 3] 1583         ldx     #0x0590
   8B1A CC 1B 5B      [ 3] 1584         ldd     #0x1B5B
   8B1D ED 00         [ 5] 1585         std     0,X     
   8B1F 86 4B         [ 2] 1586         ldaa    #0x4B
   8B21 A7 02         [ 4] 1587         staa    2,X
   8B23 6F 03         [ 6] 1588         clr     3,X
   8B25 BD 8A 2A      [ 6] 1589         jsr     L8A1A  
   8B28 7E 8A 2B      [ 3] 1590         jmp     L8A1B
   8B2B                    1591 L8B1B:
   8B2B B7 18 0F      [ 4] 1592         staa    SCCDATAA
   8B2E 7E 8A 2B      [ 3] 1593         jmp     L8A1B
   8B31                    1594 L8B21:
   8B31 38            [ 5] 1595         pulx
   8B32 39            [ 5] 1596         rts
                           1597 
                           1598 ; generate cursor positioning code
   8B33                    1599 L8B23:
   8B33 3C            [ 4] 1600         pshx
   8B34 CE 05 90      [ 3] 1601         ldx     #0x0590
   8B37 CC 1B 5B      [ 3] 1602         ldd     #0x1B5B
   8B3A ED 00         [ 5] 1603         std     0,X     
   8B3C 86 48         [ 2] 1604         ldaa    #0x48           ;'H'
   8B3E A7 07         [ 4] 1605         staa    7,X
   8B40 86 3B         [ 2] 1606         ldaa    #0x3B           ;';'
   8B42 A7 04         [ 4] 1607         staa    4,X
   8B44 6F 08         [ 6] 1608         clr     8,X
   8B46 BD 8A 2A      [ 6] 1609         jsr     L8A1A           ;012345678 - esc[01;23H;
   8B49 38            [ 5] 1610         pulx
   8B4A 39            [ 5] 1611         rts
                           1612 
                           1613 ;
   8B4B                    1614 L8B3B:
   8B4B 36            [ 3] 1615         psha
   8B4C                    1616 L8B3C:
   8B4C 86 04         [ 2] 1617         ldaa    #0x04
   8B4E B5 18 0D      [ 4] 1618         bita    SCCCTRLA
   8B51 27 F9         [ 3] 1619         beq     L8B3C
   8B53 32            [ 4] 1620         pula
   8B54 B7 18 0F      [ 4] 1621         staa    SCCDATAA
   8B57 39            [ 5] 1622         rts
                           1623 
   8B58                    1624 L8B48:
   8B58 BD A3 6B      [ 6] 1625         jsr     LA32E           ; open curtains
                           1626 
   8B5B BD 8D F4      [ 6] 1627         jsr     LCDMSG1 
   8B5E 4C 69 67 68 74 20  1628         .ascis  'Light Diagnostic'
        44 69 61 67 6E 6F
        73 74 69 E3
                           1629 
   8B6E BD 8D ED      [ 6] 1630         jsr     LCDMSG2 
   8B71 43 75 72 74 61 69  1631         .ascis  'Curtains opening'
        6E 73 20 6F 70 65
        6E 69 6E E7
                           1632 
   8B81 C6 14         [ 2] 1633         ldab    #0x14
   8B83 BD 8C 40      [ 6] 1634         jsr     DLYSECSBY2      ; delay 10 sec
   8B86 C6 FF         [ 2] 1635         ldab    #0xFF
   8B88 F7 10 98      [ 4] 1636         stab    (0x1098)
   8B8B F7 10 9A      [ 4] 1637         stab    (0x109A)
   8B8E F7 10 9C      [ 4] 1638         stab    (0x109C)
   8B91 F7 10 9E      [ 4] 1639         stab    (0x109E)
   8B94 BD FA F9      [ 6] 1640         jsr     BUTNLIT 
   8B97 B6 18 04      [ 4] 1641         ldaa    PIA0PRA 
   8B9A 8A 40         [ 2] 1642         oraa    #0x40
   8B9C B7 18 04      [ 4] 1643         staa    PIA0PRA 
                           1644 
   8B9F BD 8D F4      [ 6] 1645         jsr     LCDMSG1 
   8BA2 20 50 72 65 73 73  1646         .ascis  ' Press ENTER to '
        20 45 4E 54 45 52
        20 74 6F A0
                           1647 
   8BB2 BD 8D ED      [ 6] 1648         jsr     LCDMSG2 
   8BB5 74 75 72 6E 20 6C  1649         .ascis  'turn lights  off'
        69 67 68 74 73 20
        20 6F 66 E6
                           1650 
   8BC5                    1651 L8BB5:
   8BC5 BD 8E A5      [ 6] 1652         jsr     L8E95
   8BC8 81 0D         [ 2] 1653         cmpa    #0x0D
   8BCA 26 F9         [ 3] 1654         bne     L8BB5  
   8BCC BD A3 7E      [ 6] 1655         jsr     LA341           ; close curtains
   8BCF 39            [ 5] 1656         rts
                           1657 
                           1658 ; setup IRQ handlers!
   8BD0                    1659 L8BC0:
   8BD0 86 80         [ 2] 1660         ldaa    #0x80
   8BD2 B7 10 22      [ 4] 1661         staa    TMSK1
   8BD5 CE AC 09      [ 3] 1662         ldx     #LABCC
   8BD8 FF 01 19      [ 5] 1663         stx     (0x0119)        ; setup T1OC handler
   8BDB CE AD 49      [ 3] 1664         ldx     #LAD0C
                           1665 
   8BDE FF 01 16      [ 5] 1666         stx     (0x0116)        ; setup T2OC handler
   8BE1 CE AD 49      [ 3] 1667         ldx     #LAD0C
   8BE4 FF 01 2E      [ 5] 1668         stx     (0x012E)        ; doubles as SWI handler
   8BE7 86 7E         [ 2] 1669         ldaa    #0x7E
   8BE9 B7 01 18      [ 4] 1670         staa    (0x0118)
   8BEC B7 01 15      [ 4] 1671         staa    (0x0115)
   8BEF B7 01 2D      [ 4] 1672         staa    (0x012D)
   8BF2 4F            [ 2] 1673         clra
   8BF3 5F            [ 2] 1674         clrb
   8BF4 DD 1B         [ 4] 1675         std     CDTIMR1         ; Reset all the countdown timers
   8BF6 DD 1D         [ 4] 1676         std     CDTIMR2
   8BF8 DD 1F         [ 4] 1677         std     CDTIMR3
   8BFA DD 21         [ 4] 1678         std     CDTIMR4
   8BFC DD 23         [ 4] 1679         std     CDTIMR5
                           1680 
   8BFE                    1681 L8BEE:
   8BFE 86 C0         [ 2] 1682         ldaa    #0xC0
   8C00 B7 10 23      [ 4] 1683         staa    TFLG1
   8C03 39            [ 5] 1684         rts
                           1685 
   8C04                    1686 L8BF4:
   8C04 B6 10 0A      [ 4] 1687         ldaa    PORTE
   8C07 88 FF         [ 2] 1688         eora    #0xFF
   8C09 16            [ 2] 1689         tab
   8C0A D7 62         [ 3] 1690         stab    BTNLITES
   8C0C BD FA F9      [ 6] 1691         jsr     BUTNLIT 
   8C0F 20 F3         [ 3] 1692         bra     L8BF4  
   8C11 39            [ 5] 1693         rts
                           1694 
                           1695 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1696 
                           1697 ; Delay B seconds, with random motions if enabled
   8C12                    1698 DLYSECS:
   8C12 36            [ 3] 1699         psha
   8C13 86 64         [ 2] 1700         ldaa    #0x64
   8C15 3D            [10] 1701         mul
   8C16 DD 23         [ 4] 1702         std     CDTIMR5         ; store B*100 here
   8C18                    1703 L8C08:
   8C18 BD 9B 29      [ 6] 1704         jsr     L9B19           ; do the random motions if enabled
   8C1B DC 23         [ 4] 1705         ldd     CDTIMR5
   8C1D 26 F9         [ 3] 1706         bne     L8C08  
   8C1F 32            [ 4] 1707         pula
   8C20 39            [ 5] 1708         rts
                           1709 
                           1710 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1711 
                           1712 ; Delay 1 minute, with random motions if enabled - unused?
   8C21                    1713 DLY1MIN:
   8C21 36            [ 3] 1714         psha
   8C22 86 3C         [ 2] 1715         ldaa    #0x3C
   8C24                    1716 L8C14:
   8C24 97 28         [ 3] 1717         staa    (0x0028)
   8C26 C6 01         [ 2] 1718         ldab    #0x01           ; delay 1 sec
   8C28 BD 8C 12      [ 6] 1719         jsr     DLYSECS         ;
   8C2B 96 28         [ 3] 1720         ldaa    (0x0028)
   8C2D 4A            [ 2] 1721         deca
   8C2E 26 F4         [ 3] 1722         bne     L8C14  
   8C30 32            [ 4] 1723         pula
   8C31 39            [ 5] 1724         rts
                           1725 
                           1726 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1727 
                           1728 ; Delay by B hundreths of a second, with random motions if enabled
   8C32                    1729 DLYSECSBY100:
   8C32 36            [ 3] 1730         psha
   8C33 4F            [ 2] 1731         clra
   8C34 DD 23         [ 4] 1732         std     CDTIMR5
   8C36                    1733 L8C26:
   8C36 BD 9B 29      [ 6] 1734         jsr     L9B19           ; do the random motions if enabled
   8C39 7D 00 24      [ 6] 1735         tst     CDTIMR5+1
   8C3C 26 F8         [ 3] 1736         bne     L8C26
   8C3E 32            [ 4] 1737         pula
   8C3F 39            [ 5] 1738         rts
                           1739 
                           1740 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1741 
                           1742 ; Delay by B half-seconds
   8C40                    1743 DLYSECSBY2:
   8C40 36            [ 3] 1744         psha
   8C41 86 32         [ 2] 1745         ldaa    #0x32           ; 50
   8C43 3D            [10] 1746         mul
   8C44 DD 23         [ 4] 1747         std     CDTIMR5
   8C46                    1748 L8C36:
   8C46 DC 23         [ 4] 1749         ldd     CDTIMR5
   8C48 26 FC         [ 3] 1750         bne     L8C36
   8C4A 32            [ 4] 1751         pula
   8C4B 39            [ 5] 1752         rts
                           1753 
                           1754 ;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1755 ; LCD routines
                           1756 ;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           1757 
   8C4C                    1758 L8C3C:
   8C4C 86 FF         [ 2] 1759         ldaa    #0xFF
   8C4E B7 10 01      [ 4] 1760         staa    DDRA  
   8C51 86 FF         [ 2] 1761         ldaa    #0xFF
   8C53 B7 10 03      [ 4] 1762         staa    DDRG 
   8C56 B6 10 02      [ 4] 1763         ldaa    PORTG  
   8C59 8A 02         [ 2] 1764         oraa    #0x02
   8C5B B7 10 02      [ 4] 1765         staa    PORTG  
   8C5E 86 38         [ 2] 1766         ldaa    #0x38
   8C60 BD 8C 96      [ 6] 1767         jsr     L8C86           ; write byte to LCD
   8C63 86 38         [ 2] 1768         ldaa    #0x38
   8C65 BD 8C 96      [ 6] 1769         jsr     L8C86           ; write byte to LCD
   8C68 86 06         [ 2] 1770         ldaa    #0x06
   8C6A BD 8C 96      [ 6] 1771         jsr     L8C86           ; write byte to LCD
   8C6D 86 0E         [ 2] 1772         ldaa    #0x0E
   8C6F BD 8C 96      [ 6] 1773         jsr     L8C86           ; write byte to LCD
   8C72 86 01         [ 2] 1774         ldaa    #0x01
   8C74 BD 8C 96      [ 6] 1775         jsr     L8C86           ; write byte to LCD
   8C77 CE 00 FF      [ 3] 1776         ldx     #0x00FF
   8C7A                    1777 L8C6A:
   8C7A 01            [ 2] 1778         nop
   8C7B 01            [ 2] 1779         nop
   8C7C 09            [ 3] 1780         dex
   8C7D 26 FB         [ 3] 1781         bne     L8C6A  
   8C7F 39            [ 5] 1782         rts
                           1783 
                           1784 ; toggle LCD ENABLE
   8C80                    1785 L8C70:
   8C80 B6 10 02      [ 4] 1786         ldaa    PORTG  
   8C83 84 FD         [ 2] 1787         anda    #0xFD           ; clear LCD ENABLE
   8C85 B7 10 02      [ 4] 1788         staa    PORTG  
   8C88 8A 02         [ 2] 1789         oraa    #0x02           ; set LCD ENABLE
   8C8A B7 10 02      [ 4] 1790         staa    PORTG  
   8C8D 39            [ 5] 1791         rts
                           1792 
                           1793 ; Reset LCD buffer?
   8C8E                    1794 L8C7E:
   8C8E CC 05 00      [ 3] 1795         ldd     #0x0500         ; Reset LCD queue?
   8C91 DD 46         [ 4] 1796         std     LCDWPTR         ; write pointer
   8C93 DD 44         [ 4] 1797         std     LCDRPTR         ; read pointer?
   8C95 39            [ 5] 1798         rts
                           1799 
                           1800 ; write byte to LCD
   8C96                    1801 L8C86:
   8C96 BD 8C CD      [ 6] 1802         jsr     L8CBD           ; wait for LCD not busy
   8C99 B7 10 00      [ 4] 1803         staa    PORTA  
   8C9C B6 10 02      [ 4] 1804         ldaa    PORTG       
   8C9F 84 F3         [ 2] 1805         anda    #0xF3           ; LCD RS and LCD RW low
   8CA1                    1806 L8C91:
   8CA1 B7 10 02      [ 4] 1807         staa    PORTG  
   8CA4 BD 8C 80      [ 6] 1808         jsr     L8C70           ; toggle LCD ENABLE
   8CA7 39            [ 5] 1809         rts
                           1810 
                           1811 ; ???
   8CA8                    1812 L8C98:
   8CA8 BD 8C CD      [ 6] 1813         jsr     L8CBD           ; wait for LCD not busy
   8CAB B7 10 00      [ 4] 1814         staa    PORTA  
   8CAE B6 10 02      [ 4] 1815         ldaa    PORTG  
   8CB1 84 FB         [ 2] 1816         anda    #0xFB
   8CB3 8A 08         [ 2] 1817         oraa    #0x08
   8CB5 20 EA         [ 3] 1818         bra     L8C91  
   8CB7 BD 8C CD      [ 6] 1819         jsr     L8CBD           ; wait for LCD not busy
   8CBA B6 10 02      [ 4] 1820         ldaa    PORTG  
   8CBD 84 F7         [ 2] 1821         anda    #0xF7
   8CBF 8A 08         [ 2] 1822         oraa    #0x08
   8CC1 20 DE         [ 3] 1823         bra     L8C91  
   8CC3 BD 8C CD      [ 6] 1824         jsr     L8CBD           ; wait for LCD not busy
   8CC6 B6 10 02      [ 4] 1825         ldaa    PORTG  
   8CC9 8A 0C         [ 2] 1826         oraa    #0x0C
   8CCB 20 D4         [ 3] 1827         bra     L8C91  
                           1828 
                           1829 ; wait for LCD not busy (or timeout)
   8CCD                    1830 L8CBD:
   8CCD 36            [ 3] 1831         psha
   8CCE 37            [ 3] 1832         pshb
   8CCF C6 FF         [ 2] 1833         ldab    #0xFF           ; init timeout counter
   8CD1                    1834 L8CC1:
   8CD1 5D            [ 2] 1835         tstb
   8CD2 27 1A         [ 3] 1836         beq     L8CDE           ; times up, exit
   8CD4 B6 10 02      [ 4] 1837         ldaa    PORTG  
   8CD7 84 F7         [ 2] 1838         anda    #0xF7           ; bit 3 low
   8CD9 8A 04         [ 2] 1839         oraa    #0x04           ; bit 3 high
   8CDB B7 10 02      [ 4] 1840         staa    PORTG           ; LCD RS high
   8CDE BD 8C 80      [ 6] 1841         jsr     L8C70           ; toggle LCD ENABLE
   8CE1 7F 10 01      [ 6] 1842         clr     DDRA  
   8CE4 B6 10 00      [ 4] 1843         ldaa    PORTA           ; read busy flag from LCD
   8CE7 2B 08         [ 3] 1844         bmi     L8CE1           ; if busy, keep looping
   8CE9 86 FF         [ 2] 1845         ldaa    #0xFF
   8CEB B7 10 01      [ 4] 1846         staa    DDRA            ; port A back to outputs
   8CEE                    1847 L8CDE:
   8CEE 33            [ 4] 1848         pulb                    ; and exit
   8CEF 32            [ 4] 1849         pula
   8CF0 39            [ 5] 1850         rts
                           1851 
   8CF1                    1852 L8CE1:
   8CF1 5A            [ 2] 1853         decb                    ; decrement timer
   8CF2 86 FF         [ 2] 1854         ldaa    #0xFF
   8CF4 B7 10 01      [ 4] 1855         staa    DDRA            ; port A back to outputs
   8CF7 20 D8         [ 3] 1856         bra     L8CC1           ; loop
                           1857 
   8CF9                    1858 L8CE9:
   8CF9 BD 8C CD      [ 6] 1859         jsr     L8CBD           ; wait for LCD not busy
   8CFC 86 01         [ 2] 1860         ldaa    #0x01
   8CFE BD 8C 96      [ 6] 1861         jsr     L8C86           ; write byte to LCD
   8D01 39            [ 5] 1862         rts
                           1863 
   8D02                    1864 L8CF2:
   8D02 BD 8C CD      [ 6] 1865         jsr     L8CBD           ; wait for LCD not busy
   8D05 86 80         [ 2] 1866         ldaa    #0x80
   8D07 BD 8D 24      [ 6] 1867         jsr     L8D14
   8D0A BD 8C CD      [ 6] 1868         jsr     L8CBD           ; wait for LCD not busy
   8D0D 86 80         [ 2] 1869         ldaa    #0x80
   8D0F BD 8C 96      [ 6] 1870         jsr     L8C86           ; write byte to LCD
   8D12 39            [ 5] 1871         rts
                           1872 
   8D13                    1873 L8D03:
   8D13 BD 8C CD      [ 6] 1874         jsr     L8CBD           ; wait for LCD not busy
   8D16 86 C0         [ 2] 1875         ldaa    #0xC0
   8D18 BD 8D 24      [ 6] 1876         jsr     L8D14
   8D1B BD 8C CD      [ 6] 1877         jsr     L8CBD           ; wait for LCD not busy
   8D1E 86 C0         [ 2] 1878         ldaa    #0xC0
   8D20 BD 8C 96      [ 6] 1879         jsr     L8C86           ; write byte to LCD
   8D23 39            [ 5] 1880         rts
                           1881 
   8D24                    1882 L8D14:
   8D24 BD 8C 96      [ 6] 1883         jsr     L8C86           ; write byte to LCD
   8D27 86 10         [ 2] 1884         ldaa    #0x10
   8D29 97 14         [ 3] 1885         staa    (0x0014)
   8D2B                    1886 L8D1B:
   8D2B BD 8C CD      [ 6] 1887         jsr     L8CBD           ; wait for LCD not busy
   8D2E 86 20         [ 2] 1888         ldaa    #0x20
   8D30 BD 8C A8      [ 6] 1889         jsr     L8C98
   8D33 7A 00 14      [ 6] 1890         dec     (0x0014)
   8D36 26 F3         [ 3] 1891         bne     L8D1B  
   8D38 39            [ 5] 1892         rts
                           1893 
   8D39                    1894 L8D29:
   8D39 86 0C         [ 2] 1895         ldaa    #0x0C
   8D3B BD 8E 5B      [ 6] 1896         jsr     L8E4B
   8D3E 39            [ 5] 1897         rts
                           1898 
                           1899 ; Unused?
   8D3F                    1900 L8D2F:
   8D3F 86 0E         [ 2] 1901         ldaa    #0x0E
   8D41 BD 8E 5B      [ 6] 1902         jsr     L8E4B
   8D44 39            [ 5] 1903         rts
                           1904 
   8D45                    1905 L8D35:
   8D45 7F 00 4A      [ 6] 1906         clr     SYNCBYTE
   8D48 7F 00 43      [ 6] 1907         clr     LCDPEND
   8D4B 18 DE 46      [ 5] 1908         ldy     LCDWPTR
   8D4E 86 C0         [ 2] 1909         ldaa    #0xC0
   8D50 20 0B         [ 3] 1910         bra     L8D4D
                           1911 
   8D52                    1912 L8D42:
   8D52 7F 00 4A      [ 6] 1913         clr     SYNCBYTE
   8D55 7F 00 43      [ 6] 1914         clr     LCDPEND
   8D58 18 DE 46      [ 5] 1915         ldy     LCDWPTR
   8D5B 86 80         [ 2] 1916         ldaa    #0x80
   8D5D                    1917 L8D4D:
   8D5D 18 A7 00      [ 5] 1918         staa    0,Y     
   8D60 18 6F 01      [ 7] 1919         clr     1,Y     
   8D63 18 08         [ 4] 1920         iny
   8D65 18 08         [ 4] 1921         iny
   8D67 18 8C 05 80   [ 5] 1922         cpy     #0x0580
   8D6B 25 04         [ 3] 1923         bcs     L8D61  
   8D6D 18 CE 05 00   [ 4] 1924         ldy     #0x0500
   8D71                    1925 L8D61:
   8D71 C6 0F         [ 2] 1926         ldab    #0x0F
   8D73                    1927 L8D63:
   8D73 96 4A         [ 3] 1928         ldaa    SYNCBYTE
   8D75 27 FC         [ 3] 1929         beq     L8D63  
   8D77 7F 00 4A      [ 6] 1930         clr     SYNCBYTE
   8D7A 5A            [ 2] 1931         decb
   8D7B 27 1A         [ 3] 1932         beq     L8D87  
   8D7D 81 24         [ 2] 1933         cmpa    #0x24
   8D7F 27 16         [ 3] 1934         beq     L8D87  
   8D81 18 6F 00      [ 7] 1935         clr     0,Y     
   8D84 18 A7 01      [ 5] 1936         staa    1,Y     
   8D87 18 08         [ 4] 1937         iny
   8D89 18 08         [ 4] 1938         iny
   8D8B 18 8C 05 80   [ 5] 1939         cpy     #0x0580
   8D8F 25 04         [ 3] 1940         bcs     L8D85  
   8D91 18 CE 05 00   [ 4] 1941         ldy     #0x0500
   8D95                    1942 L8D85:
   8D95 20 DC         [ 3] 1943         bra     L8D63  
   8D97                    1944 L8D87:
   8D97 5D            [ 2] 1945         tstb
   8D98 27 19         [ 3] 1946         beq     L8DA3  
   8D9A 86 20         [ 2] 1947         ldaa    #0x20
   8D9C                    1948 L8D8C:
   8D9C 18 6F 00      [ 7] 1949         clr     0,Y     
   8D9F 18 A7 01      [ 5] 1950         staa    1,Y     
   8DA2 18 08         [ 4] 1951         iny
   8DA4 18 08         [ 4] 1952         iny
   8DA6 18 8C 05 80   [ 5] 1953         cpy     #0x0580
   8DAA 25 04         [ 3] 1954         bcs     L8DA0  
   8DAC 18 CE 05 00   [ 4] 1955         ldy     #0x0500
   8DB0                    1956 L8DA0:
   8DB0 5A            [ 2] 1957         decb
   8DB1 26 E9         [ 3] 1958         bne     L8D8C  
   8DB3                    1959 L8DA3:
   8DB3 18 6F 00      [ 7] 1960         clr     0,Y     
   8DB6 18 6F 01      [ 7] 1961         clr     1,Y     
   8DB9 18 DF 46      [ 5] 1962         sty     LCDWPTR
   8DBC 96 19         [ 3] 1963         ldaa    (0x0019)
   8DBE 97 4E         [ 3] 1964         staa    MOVEENA
   8DC0 86 01         [ 2] 1965         ldaa    #0x01
   8DC2 97 43         [ 3] 1966         staa    LCDPEND
   8DC4 39            [ 5] 1967         rts
                           1968 
                           1969 ; display ASCII in B at location
   8DC5                    1970 L8DB5:
   8DC5 36            [ 3] 1971         psha
   8DC6 37            [ 3] 1972         pshb
   8DC7 C1 4F         [ 2] 1973         cmpb    #0x4F
   8DC9 22 13         [ 3] 1974         bhi     L8DCE  
   8DCB C1 28         [ 2] 1975         cmpb    #0x28
   8DCD 25 03         [ 3] 1976         bcs     L8DC2  
   8DCF 0C            [ 2] 1977         clc
   8DD0 C9 18         [ 2] 1978         adcb    #0x18
   8DD2                    1979 L8DC2:
   8DD2 0C            [ 2] 1980         clc
   8DD3 C9 80         [ 2] 1981         adcb    #0x80
   8DD5 17            [ 2] 1982         tba
   8DD6 BD 8E 5B      [ 6] 1983         jsr     L8E4B           ; send lcd command
   8DD9 33            [ 4] 1984         pulb
   8DDA 32            [ 4] 1985         pula
   8DDB BD 8E 80      [ 6] 1986         jsr     L8E70           ; send lcd char
   8DDE                    1987 L8DCE:
   8DDE 39            [ 5] 1988         rts
                           1989 
                           1990 ; 4 routines to write to the LCD display
                           1991 
                           1992 ; Write to the LCD 1st line - extend past the end of a normal display
   8DDF                    1993 LCDMSG1A:
   8DDF 18 DE 46      [ 5] 1994         ldy     LCDWPTR         ; get buffer pointer
   8DE2 86 90         [ 2] 1995         ldaa    #0x90           ; command to set LCD RAM ptr to chr 0x10
   8DE4 20 13         [ 3] 1996         bra     L8DE9  
                           1997 
                           1998 ; Write to the LCD 2st line - extend past the end of a normal display
   8DE6                    1999 LCDMSG2A:
   8DE6 18 DE 46      [ 5] 2000         ldy     LCDWPTR         ; get buffer pointer
   8DE9 86 D0         [ 2] 2001         ldaa    #0xD0           ; command to set LCD RAM ptr to chr 0x50
   8DEB 20 0C         [ 3] 2002         bra     L8DE9  
                           2003 
                           2004 ; Write to the LCD 2nd line
   8DED                    2005 LCDMSG2:
   8DED 18 DE 46      [ 5] 2006         ldy     LCDWPTR         ; get buffer pointer
   8DF0 86 C0         [ 2] 2007         ldaa    #0xC0           ; command to set LCD RAM ptr to chr 0x40
   8DF2 20 05         [ 3] 2008         bra     L8DE9  
                           2009 
                           2010 ; Write to the LCD 1st line
   8DF4                    2011 LCDMSG1:
   8DF4 18 DE 46      [ 5] 2012         ldy     LCDWPTR         ; get buffer pointer
   8DF7 86 80         [ 2] 2013         ldaa    #0x80           ; command to load LCD RAM ptr to chr 0x00
                           2014 
                           2015 ; Put LCD command into a buffer, 4 bytes for each entry?
   8DF9                    2016 L8DE9:
   8DF9 18 A7 00      [ 5] 2017         staa    0,Y             ; store command here
   8DFC 18 6F 01      [ 7] 2018         clr     1,Y             ; clear next byte
   8DFF 18 08         [ 4] 2019         iny
   8E01 18 08         [ 4] 2020         iny
                           2021 
                           2022 ; Add characters at return address to LCD buffer
   8E03 18 8C 05 80   [ 5] 2023         cpy     #0x0580         ; check for buffer overflow
   8E07 25 04         [ 3] 2024         bcs     L8DFD           
   8E09 18 CE 05 00   [ 4] 2025         ldy     #0x0500
   8E0D                    2026 L8DFD:                          ; direct entry: Y = LCD buffer ptr, string follows the jsr
   8E0D 38            [ 5] 2027         pulx                    ; get start of data
   8E0E DF 17         [ 4] 2028         stx     TEMP5           ; save this here
   8E10                    2029 L8E00:
   8E10 A6 00         [ 4] 2030         ldaa    0,X             ; get character
   8E12 27 36         [ 3] 2031         beq     L8E3A           ; is it 00, if so jump ahead
   8E14 2B 17         [ 3] 2032         bmi     L8E1D           ; high bit set, if so jump ahead
   8E16 18 6F 00      [ 7] 2033         clr     0,Y             ; add character
   8E19 18 A7 01      [ 5] 2034         staa    1,Y     
   8E1C 08            [ 3] 2035         inx
   8E1D 18 08         [ 4] 2036         iny
   8E1F 18 08         [ 4] 2037         iny
   8E21 18 8C 05 80   [ 5] 2038         cpy     #0x0580         ; check for buffer overflow
   8E25 25 E9         [ 3] 2039         bcs     L8E00  
   8E27 18 CE 05 00   [ 4] 2040         ldy     #0x0500
   8E2B 20 E3         [ 3] 2041         bra     L8E00  
                           2042 
   8E2D                    2043 L8E1D:
   8E2D 84 7F         [ 2] 2044         anda    #0x7F
   8E2F 18 6F 00      [ 7] 2045         clr     0,Y             ; add character
   8E32 18 A7 01      [ 5] 2046         staa    1,Y     
   8E35 18 6F 02      [ 7] 2047         clr     2,Y     
   8E38 18 6F 03      [ 7] 2048         clr     3,Y     
   8E3B 08            [ 3] 2049         inx
   8E3C 18 08         [ 4] 2050         iny
   8E3E 18 08         [ 4] 2051         iny
   8E40 18 8C 05 80   [ 5] 2052         cpy     #0x0580         ; check for overflow
   8E44 25 04         [ 3] 2053         bcs     L8E3A  
   8E46 18 CE 05 00   [ 4] 2054         ldy     #0x0500
                           2055 
   8E4A                    2056 L8E3A:
   8E4A 3C            [ 4] 2057         pshx                    ; put SP back
   8E4B 86 01         [ 2] 2058         ldaa    #0x01
   8E4D 97 43         [ 3] 2059         staa    LCDPEND         ; semaphore?
   8E4F DC 46         [ 4] 2060         ldd     LCDWPTR
   8E51 18 6F 00      [ 7] 2061         clr     0,Y     
   8E54 18 6F 01      [ 7] 2062         clr     1,Y     
   8E57 18 DF 46      [ 5] 2063         sty     LCDWPTR         ; save buffer pointer
   8E5A 39            [ 5] 2064         rts
                           2065 
                           2066 ; buffer LCD command?
   8E5B                    2067 L8E4B:
   8E5B 18 DE 46      [ 5] 2068         ldy     LCDWPTR
   8E5E 18 A7 00      [ 5] 2069         staa    0,Y     
   8E61 18 6F 01      [ 7] 2070         clr     1,Y     
   8E64 18 08         [ 4] 2071         iny
   8E66 18 08         [ 4] 2072         iny
   8E68 18 8C 05 80   [ 5] 2073         cpy     #0x0580
   8E6C 25 04         [ 3] 2074         bcs     L8E62  
   8E6E 18 CE 05 00   [ 4] 2075         ldy     #0x0500
   8E72                    2076 L8E62:
   8E72 18 6F 00      [ 7] 2077         clr     0,Y     
   8E75 18 6F 01      [ 7] 2078         clr     1,Y     
   8E78 86 01         [ 2] 2079         ldaa    #0x01
   8E7A 97 43         [ 3] 2080         staa    LCDPEND
   8E7C 18 DF 46      [ 5] 2081         sty     LCDWPTR
   8E7F 39            [ 5] 2082         rts
                           2083 
   8E80                    2084 L8E70:
   8E80 18 DE 46      [ 5] 2085         ldy     LCDWPTR
   8E83 18 6F 00      [ 7] 2086         clr     0,Y     
   8E86 18 A7 01      [ 5] 2087         staa    1,Y     
   8E89 18 08         [ 4] 2088         iny
   8E8B 18 08         [ 4] 2089         iny
   8E8D 18 8C 05 80   [ 5] 2090         cpy     #0x0580
   8E91 25 04         [ 3] 2091         bcs     L8E87  
   8E93 18 CE 05 00   [ 4] 2092         ldy     #0x0500
   8E97                    2093 L8E87:
   8E97 18 6F 00      [ 7] 2094         clr     0,Y     
   8E9A 18 6F 01      [ 7] 2095         clr     1,Y     
   8E9D 86 01         [ 2] 2096         ldaa    #0x01
   8E9F 97 43         [ 3] 2097         staa    LCDPEND
   8EA1 18 DF 46      [ 5] 2098         sty     LCDWPTR
   8EA4 39            [ 5] 2099         rts
                           2100 
                           2101 ;;;;;;;;;;;;;;;;;;;;;;;;;;
                           2102 
                           2103 ; Read SCD switches
   8EA5                    2104 L8E95:
   8EA5 96 30         [ 3] 2105         ldaa    KEYUP
   8EA7 26 09         [ 3] 2106         bne     L8EA2       ; UP - return A=0x01
   8EA9 96 31         [ 3] 2107         ldaa    KEYDOWN
   8EAB 26 11         [ 3] 2108         bne     L8EAE       ; DOWN - return A=0x02
   8EAD 96 32         [ 3] 2109         ldaa    KEYENTER
   8EAF 26 19         [ 3] 2110         bne     L8EBA       ; ENTER - return A=0x0D
   8EB1 39            [ 5] 2111         rts                 ; return A=0x00
                           2112 
   8EB2                    2113 L8EA2:
   8EB2 7F 00 30      [ 6] 2114         clr     KEYUP
   8EB5 7F 00 32      [ 6] 2115         clr     KEYENTER
   8EB8 7F 00 31      [ 6] 2116         clr     KEYDOWN
   8EBB 86 01         [ 2] 2117         ldaa    #0x01
   8EBD 39            [ 5] 2118         rts
                           2119 
   8EBE                    2120 L8EAE:
   8EBE 7F 00 31      [ 6] 2121         clr     KEYDOWN
   8EC1 7F 00 30      [ 6] 2122         clr     KEYUP
   8EC4 7F 00 32      [ 6] 2123         clr     KEYENTER
   8EC7 86 02         [ 2] 2124         ldaa    #0x02
   8EC9 39            [ 5] 2125         rts
                           2126 
   8ECA                    2127 L8EBA:
   8ECA 7F 00 32      [ 6] 2128         clr     KEYENTER
   8ECD 7F 00 30      [ 6] 2129         clr     KEYUP
   8ED0 7F 00 31      [ 6] 2130         clr     KEYDOWN
   8ED3 86 0D         [ 2] 2131         ldaa    #0x0D
   8ED5 39            [ 5] 2132         rts
                           2133 
                           2134 ;;;;;;;;;;;;;;;;;;;;;;;;;;
                           2135 
                           2136 ; Scan SCD keys into up=0x30,down=0x31,enter=0x32
   8ED6                    2137 L8EC6:
   8ED6 B6 18 04      [ 4] 2138         ldaa    PIA0PRA 
   8ED9 84 07         [ 2] 2139         anda    #0x07       ; get button state
   8EDB 97 2C         [ 3] 2140         staa    KEYSCAN
   8EDD 78 00 2C      [ 6] 2141         asl     KEYSCAN
   8EE0 78 00 2C      [ 6] 2142         asl     KEYSCAN
   8EE3 78 00 2C      [ 6] 2143         asl     KEYSCAN
   8EE6 78 00 2C      [ 6] 2144         asl     KEYSCAN
   8EE9 78 00 2C      [ 6] 2145         asl     KEYSCAN     ; put in upper 3 bits of KEYSCAN
   8EEC CE 00 00      [ 3] 2146         ldx     #0x0000
   8EEF                    2147 L8EDF:
   8EEF 8C 00 03      [ 4] 2148         cpx     #0x0003
   8EF2 27 24         [ 3] 2149         beq     L8F08
   8EF4 78 00 2C      [ 6] 2150         asl     KEYSCAN
   8EF7 25 12         [ 3] 2151         bcs     L8EFB       ; if button not pressed, jump
   8EF9 A6 2D         [ 4] 2152         ldaa    0x2D,X
   8EFB 81 0F         [ 2] 2153         cmpa    #0x0F       ; has it been pressed for 15
   8EFD 24 1A         [ 3] 2154         bcc     L8F09       ; do key repeat, if not enter
   8EFF 6C 2D         [ 6] 2155         inc     0x2D,X      ; nope, inc it
   8F01 A6 2D         [ 4] 2156         ldaa    0x2D,X
   8F03 81 02         [ 2] 2157         cmpa    #0x02       ; has it been pressed for 2?
   8F05 26 02         [ 3] 2158         bne     L8EF9       ; nope
   8F07 A7 30         [ 4] 2159         staa    0x30,X      ; short press - store count (2) in 0x30/0x31/0x32
   8F09                    2160 L8EF9:
   8F09 20 0A         [ 3] 2161         bra     L8F05  
   8F0B                    2162 L8EFB:                      ; 
   8F0B 6F 2D         [ 6] 2163         clr     0x2D,X      ; clear 2D/2E/2F if not pressed
   8F0D 20 06         [ 3] 2164         bra     L8F05  
   8F0F A6 2D         [ 4] 2165         ldaa    0x2D,X
   8F11 27 02         [ 3] 2166         beq     L8F05  
   8F13 6A 2D         [ 6] 2167         dec     0x2D,X
   8F15                    2168 L8F05:
   8F15 08            [ 3] 2169         inx
   8F16 20 D7         [ 3] 2170         bra     L8EDF  
   8F18                    2171 L8F08:
   8F18 39            [ 5] 2172         rts
                           2173 
   8F19                    2174 L8F09:
   8F19 8C 00 02      [ 4] 2175         cpx     #0x0002
   8F1C 27 02         [ 3] 2176         beq     L8F10  
   8F1E 6F 2D         [ 6] 2177         clr     0x2D,X      ; do kbd repeat for up and down
   8F20                    2178 L8F10:
   8F20 20 F3         [ 3] 2179         bra     L8F05
                           2180 
                           2181 ;;;;;;;;;;;;;;;;;;;;;;;;;;
                           2182 
                           2183 ; Read Front Panel Switches
   8F22                    2184 L8F12:
   8F22 B6 10 0A      [ 4] 2185         ldaa    PORTE
   8F25 97 51         [ 3] 2186         staa    (0x0051)
   8F27 CE 00 00      [ 3] 2187         ldx     #0x0000
   8F2A                    2188 L8F1A:
   8F2A 8C 00 08      [ 4] 2189         cpx     #0x0008
   8F2D 27 22         [ 3] 2190         beq     L8F41  
   8F2F 77 00 51      [ 6] 2191         asr     (0x0051)
   8F32 25 10         [ 3] 2192         bcs     L8F34  
   8F34 A6 52         [ 4] 2193         ldaa    0x52,X
   8F36 81 0F         [ 2] 2194         cmpa    #0x0F
   8F38 6C 52         [ 6] 2195         inc     0x52,X
   8F3A A6 52         [ 4] 2196         ldaa    0x52,X
   8F3C 81 04         [ 2] 2197         cmpa    #0x04
   8F3E 26 02         [ 3] 2198         bne     L8F32  
   8F40 A7 5A         [ 4] 2199         staa    0x5A,X
   8F42                    2200 L8F32:
   8F42 20 0A         [ 3] 2201         bra     L8F3E  
   8F44                    2202 L8F34:
   8F44 6F 52         [ 6] 2203         clr     0x52,X
   8F46 20 06         [ 3] 2204         bra     L8F3E  
   8F48 A6 52         [ 4] 2205         ldaa    0x52,X
   8F4A 27 02         [ 3] 2206         beq     L8F3E  
   8F4C 6A 52         [ 6] 2207         dec     0x52,X
   8F4E                    2208 L8F3E:
   8F4E 08            [ 3] 2209         inx
   8F4F 20 D9         [ 3] 2210         bra     L8F1A  
   8F51                    2211 L8F41:
   8F51 39            [ 5] 2212         rts
                           2213 
   8F52 6F 52         [ 6] 2214         clr     0x52,X
   8F54 20 F8         [ 3] 2215         bra     L8F3E  
                           2216 
                           2217 ;;;;;;;;;;;;;;;;;;;;;;;;;;
                           2218 
   8F56                    2219 L8F46:
   8F56 30 2E 35           2220         .ascii      '0.5'
   8F59 31 2E 30           2221         .ascii      '1.0'
   8F5C 31 2E 35           2222         .ascii      '1.5'
   8F5F 32 2E 30           2223         .ascii      '2.0'
   8F62 32 2E 35           2224         .ascii      '2.5'
   8F65 33 2E 30           2225         .ascii      '3.0'
                           2226 
   8F68                    2227 L8F58:
   8F68 3C            [ 4] 2228         pshx
   8F69 96 12         [ 3] 2229         ldaa    TEMP1
   8F6B 80 01         [ 2] 2230         suba    #0x01
   8F6D C6 03         [ 2] 2231         ldab    #0x03
   8F6F 3D            [10] 2232         mul
   8F70 CE 8F 56      [ 3] 2233         ldx     #L8F46
   8F73 3A            [ 3] 2234         abx
   8F74 C6 2C         [ 2] 2235         ldab    #0x2C
   8F76                    2236 L8F66:
   8F76 A6 00         [ 4] 2237         ldaa    0,X     
   8F78 08            [ 3] 2238         inx
   8F79 BD 8D C5      [ 6] 2239         jsr     L8DB5           ; display char here on LCD display
   8F7C 5C            [ 2] 2240         incb
   8F7D C1 2F         [ 2] 2241         cmpb    #0x2F
   8F7F 26 F5         [ 3] 2242         bne     L8F66  
   8F81 38            [ 5] 2243         pulx
   8F82 39            [ 5] 2244         rts
                           2245 
   8F83                    2246 L8F73:
   8F83 36            [ 3] 2247         psha
   8F84 BD 8D 02      [ 6] 2248         jsr     L8CF2
   8F87 C6 02         [ 2] 2249         ldab    #0x02
   8F89 BD 8C 40      [ 6] 2250         jsr     DLYSECSBY2   
   8F8C 32            [ 4] 2251         pula
   8F8D 97 B4         [ 3] 2252         staa    (0x00B4)
   8F8F 81 03         [ 2] 2253         cmpa    #0x03
   8F91 26 11         [ 3] 2254         bne     L8F94  
                           2255 
   8F93 BD 8D F4      [ 6] 2256         jsr     LCDMSG1 
   8F96 43 68 75 63 6B 20  2257         .ascis  'Chuck    '
        20 20 A0
                           2258 
   8F9F CE 90 82      [ 3] 2259         ldx     #L9072
   8FA2 20 4D         [ 3] 2260         bra     L8FE1  
   8FA4                    2261 L8F94:
   8FA4 81 04         [ 2] 2262         cmpa    #0x04
   8FA6 26 11         [ 3] 2263         bne     L8FA9  
                           2264 
   8FA8 BD 8D F4      [ 6] 2265         jsr     LCDMSG1 
   8FAB 4A 61 73 70 65 72  2266         .ascis  'Jasper   '
        20 20 A0
                           2267 
   8FB4 CE 90 EE      [ 3] 2268         ldx     #L90DE
   8FB7 20 38         [ 3] 2269         bra     L8FE1  
   8FB9                    2270 L8FA9:
   8FB9 81 05         [ 2] 2271         cmpa    #0x05
   8FBB 26 11         [ 3] 2272         bne     L8FBE  
                           2273 
   8FBD BD 8D F4      [ 6] 2274         jsr     LCDMSG1 
   8FC0 50 61 73 71 75 61  2275         .ascis  'Pasqually'
        6C 6C F9
                           2276 
   8FC9 CE 91 55      [ 3] 2277         ldx     #L9145
   8FCC 20 23         [ 3] 2278         bra     L8FE1  
   8FCE                    2279 L8FBE:
   8FCE 81 06         [ 2] 2280         cmpa    #0x06
   8FD0 26 11         [ 3] 2281         bne     L8FD3  
                           2282 
   8FD2 BD 8D F4      [ 6] 2283         jsr     LCDMSG1 
   8FD5 4D 75 6E 63 68 20  2284         .ascis  'Munch    '
        20 20 A0
                           2285 
   8FDE CE 91 CA      [ 3] 2286         ldx     #L91BA
   8FE1 20 0E         [ 3] 2287         bra     L8FE1  
   8FE3                    2288 L8FD3:
   8FE3 BD 8D F4      [ 6] 2289         jsr     LCDMSG1 
   8FE6 48 65 6C 65 6E 20  2290         .ascis  'Helen   '
        20 A0
                           2291 
   8FEE CE 92 36      [ 3] 2292         ldx     #L9226
   8FF1                    2293 L8FE1:
   8FF1 96 B4         [ 3] 2294         ldaa    (0x00B4)
   8FF3 80 03         [ 2] 2295         suba    #0x03
   8FF5 48            [ 2] 2296         asla
   8FF6 48            [ 2] 2297         asla
   8FF7 97 4B         [ 3] 2298         staa    SYNCCHAN
   8FF9 BD 95 14      [ 6] 2299         jsr     L9504
   8FFC 97 4C         [ 3] 2300         staa    SYNCBRD
   8FFE 81 0F         [ 2] 2301         cmpa    #0x0F
   9000 26 01         [ 3] 2302         bne     L8FF3  
   9002 39            [ 5] 2303         rts
                           2304 
   9003                    2305 L8FF3:
   9003 81 08         [ 2] 2306         cmpa    #0x08
   9005 23 08         [ 3] 2307         bls     L8FFF  
   9007 80 08         [ 2] 2308         suba    #0x08
   9009 D6 4B         [ 3] 2309         ldab    SYNCCHAN
   900B CB 02         [ 2] 2310         addb    #0x02
   900D D7 4B         [ 3] 2311         stab    SYNCCHAN
   900F                    2312 L8FFF:
   900F 36            [ 3] 2313         psha
   9010 18 DE 46      [ 5] 2314         ldy     LCDWPTR
   9013 32            [ 4] 2315         pula
   9014 5F            [ 2] 2316         clrb
   9015 0D            [ 2] 2317         sec
   9016                    2318 L9006:
   9016 59            [ 2] 2319         rolb
   9017 4A            [ 2] 2320         deca
   9018 26 FC         [ 3] 2321         bne     L9006  
   901A D7 50         [ 3] 2322         stab    BITMASK
   901C D6 4B         [ 3] 2323         ldab    SYNCCHAN
   901E CE 10 80      [ 3] 2324         ldx     #0x1080
   9021 3A            [ 3] 2325         abx
   9022 86 02         [ 2] 2326         ldaa    #0x02
   9024 97 12         [ 3] 2327         staa    TEMP1
   9026                    2328 L9016:
   9026 A6 00         [ 4] 2329         ldaa    0,X     
   9028 98 50         [ 3] 2330         eora    BITMASK
   902A A7 00         [ 4] 2331         staa    0,X     
   902C 6D 00         [ 6] 2332         tst     0,X     
   902E 27 16         [ 3] 2333         beq     L9036  
   9030 86 4F         [ 2] 2334         ldaa    #0x4F           ;'O'
   9032 C6 0C         [ 2] 2335         ldab    #0x0C        
   9034 BD 8D C5      [ 6] 2336         jsr     L8DB5           ; display char here on LCD display
   9037 86 6E         [ 2] 2337         ldaa    #0x6E           ;'n'
   9039 C6 0D         [ 2] 2338         ldab    #0x0D
   903B BD 8D C5      [ 6] 2339         jsr     L8DB5           ; display char here on LCD display
   903E CC 20 0E      [ 3] 2340         ldd     #0x200E         ;' '
   9041 BD 8D C5      [ 6] 2341         jsr     L8DB5           ; display char here on LCD display
   9044 20 0E         [ 3] 2342         bra     L9044  
   9046                    2343 L9036:
   9046 86 66         [ 2] 2344         ldaa    #0x66           ;'f'
   9048 C6 0D         [ 2] 2345         ldab    #0x0D
   904A BD 8D C5      [ 6] 2346         jsr     L8DB5           ; display char here on LCD display
   904D 86 66         [ 2] 2347         ldaa    #0x66           ;'f'
   904F C6 0E         [ 2] 2348         ldab    #0x0E
   9051 BD 8D C5      [ 6] 2349         jsr     L8DB5           ; display char here on LCD display
   9054                    2350 L9044:
   9054 D6 12         [ 3] 2351         ldab    TEMP1
   9056 BD 8C 40      [ 6] 2352         jsr     DLYSECSBY2      ; delay in half-seconds
   9059 BD 8E A5      [ 6] 2353         jsr     L8E95
   905C 81 0D         [ 2] 2354         cmpa    #0x0D
   905E 27 14         [ 3] 2355         beq     L9064  
   9060 20 C4         [ 3] 2356         bra     L9016  
   9062 81 02         [ 2] 2357         cmpa    #0x02
   9064 26 C0         [ 3] 2358         bne     L9016  
   9066 96 12         [ 3] 2359         ldaa    TEMP1
   9068 81 06         [ 2] 2360         cmpa    #0x06
   906A 27 BA         [ 3] 2361         beq     L9016  
   906C 4C            [ 2] 2362         inca
   906D 97 12         [ 3] 2363         staa    TEMP1
   906F BD 8F 68      [ 6] 2364         jsr     L8F58
   9072 20 B2         [ 3] 2365         bra     L9016  
   9074                    2366 L9064:
   9074 A6 00         [ 4] 2367         ldaa    0,X     
   9076 9A 50         [ 3] 2368         oraa    BITMASK
   9078 98 50         [ 3] 2369         eora    BITMASK
   907A A7 00         [ 4] 2370         staa    0,X     
   907C 96 B4         [ 3] 2371         ldaa    (0x00B4)
   907E 7E 8F 83      [ 3] 2372         jmp     L8F73
   9081 39            [ 5] 2373         rts
                           2374 
   9082                    2375 L9072:
   9082 4D 6F 75 74 68 2C  2376         .ascis  'Mouth,Head left,Head right,Head up,Eyes right,Eyelids,Right hand,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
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
   90EE                    2377 L90DE:
   90EE 4D 6F 75 74 68 2C  2378         .ascis  'Mouth,Head left,Head right,Head up,Eyes right,Eyelids,Hands,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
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
   9155                    2379 L9145:
   9155 4D 6F 75 74 68 2D  2380         .ascis  'Mouth-Mustache,Head left,Head right,Left arm,Eyes right,Eyelids,Right arm,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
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
   91CA                    2381 L91BA:
   91CA 4D 6F 75 74 68 2C  2382         .ascis  'Mouth,Head left,Head right,Left arm,Eyes right,Eyelids,Right arm,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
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
   9236                    2383 L9226:
   9236 4D 6F 75 74 68 2C  2384         .ascis  'Mouth,Head left,Head right,Head up,Eyes right,Eyelids,Right hand,Eyes left,DS9,DS10,DS11,DS12,DS13,DS14,Exit'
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
                           2385         
                           2386 ; code again
   92A2                    2387 L9292:
   92A2 BD 86 D4      [ 6] 2388         jsr     L86C4           ; Reset boards 1-10
   92A5                    2389 L9295:
   92A5 C6 01         [ 2] 2390         ldab    #0x01
   92A7 BD 8C 40      [ 6] 2391         jsr     DLYSECSBY2      ; delay 0.5 sec
                           2392 
   92AA BD 8D F4      [ 6] 2393         jsr     LCDMSG1 
   92AD 20 20 44 69 61 67  2394         .ascis  '  Diagnostics   '
        6E 6F 73 74 69 63
        73 20 20 A0
                           2395 
   92BD BD 8D ED      [ 6] 2396         jsr     LCDMSG2 
   92C0 20 20 20 20 20 20  2397         .ascis  '                '
        20 20 20 20 20 20
        20 20 20 A0
                           2398 
   92D0 C6 01         [ 2] 2399         ldab    #0x01
   92D2 BD 8C 40      [ 6] 2400         jsr     DLYSECSBY2      ; delay 0.5 sec
   92D5 BD 8D 13      [ 6] 2401         jsr     L8D03
   92D8 CE 93 E3      [ 3] 2402         ldx     #L93D3
   92DB BD 95 14      [ 6] 2403         jsr     L9504
   92DE 81 11         [ 2] 2404         cmpa    #0x11
   92E0 26 14         [ 3] 2405         bne     L92E6
   92E2                    2406 L92D2:
   92E2 BD 86 D4      [ 6] 2407         jsr     L86C4           ; Reset boards 1-10
   92E5 5F            [ 2] 2408         clrb
   92E6 D7 62         [ 3] 2409         stab    BTNLITES
   92E8 BD FA F9      [ 6] 2410         jsr     BUTNLIT 
   92EB B6 18 04      [ 4] 2411         ldaa    PIA0PRA 
   92EE 84 BF         [ 2] 2412         anda    #0xBF
   92F0 B7 18 04      [ 4] 2413         staa    PIA0PRA 
   92F3 7E 81 D4      [ 3] 2414         jmp     L81D7
   92F6                    2415 L92E6:
   92F6 81 03         [ 2] 2416         cmpa    #0x03
   92F8 25 09         [ 3] 2417         bcs     L92F3  
   92FA 81 08         [ 2] 2418         cmpa    #0x08
   92FC 24 05         [ 3] 2419         bcc     L92F3  
   92FE BD 8F 83      [ 6] 2420         jsr     L8F73
   9301 20 A2         [ 3] 2421         bra     L9295  
   9303                    2422 L92F3:
   9303 81 02         [ 2] 2423         cmpa    #0x02
   9305 26 08         [ 3] 2424         bne     L92FF  
   9307 BD 9F 5B      [ 6] 2425         jsr     L9F1E
   930A 25 99         [ 3] 2426         bcs     L9295  
   930C 7E 96 85      [ 3] 2427         jmp     L9675
   930F                    2428 L92FF:
   930F 81 0B         [ 2] 2429         cmpa    #0x0B
   9311 26 0D         [ 3] 2430         bne     L9310  
   9313 BD 8D 13      [ 6] 2431         jsr     L8D03
   9316 BD 9F 09      [ 6] 2432         jsr     L9ECC
   9319 C6 03         [ 2] 2433         ldab    #0x03
   931B BD 8C 40      [ 6] 2434         jsr     DLYSECSBY2      ; delay 1.5 sec
   931E 20 85         [ 3] 2435         bra     L9295  
   9320                    2436 L9310:
   9320 81 09         [ 2] 2437         cmpa    #0x09
   9322 26 0E         [ 3] 2438         bne     L9322  
   9324 BD 9F 5B      [ 6] 2439         jsr     L9F1E
   9327 24 03         [ 3] 2440         bcc     L931C  
   9329 7E 92 A5      [ 3] 2441         jmp     L9295
   932C                    2442 L931C:
   932C BD 9E CF      [ 6] 2443         jsr     L9E92           ; reset R counts
   932F 7E 92 A5      [ 3] 2444         jmp     L9295
   9332                    2445 L9322:
   9332 81 0A         [ 2] 2446         cmpa    #0x0A
   9334 26 0B         [ 3] 2447         bne     L9331  
   9336 BD 9F 5B      [ 6] 2448         jsr     L9F1E
   9339 25 03         [ 3] 2449         bcs     L932E  
   933B BD 9E EC      [ 6] 2450         jsr     L9EAF           ; reset L counts
   933E                    2451 L932E:
   933E 7E 92 A5      [ 3] 2452         jmp     L9295
   9341                    2453 L9331:
   9341 81 01         [ 2] 2454         cmpa    #0x01
   9343 26 03         [ 3] 2455         bne     L9338  
   9345 7E A1 26      [ 3] 2456         jmp     LA0E9
   9348                    2457 L9338:
   9348 81 08         [ 2] 2458         cmpa    #0x08
   934A 26 1F         [ 3] 2459         bne     L935B  
   934C BD 9F 5B      [ 6] 2460         jsr     L9F1E
   934F 25 1A         [ 3] 2461         bcs     L935B  
                           2462 
   9351 BD 8D F4      [ 6] 2463         jsr     LCDMSG1 
   9354 52 65 73 65 74 20  2464         .ascis  'Reset System!'
        53 79 73 74 65 6D
        A1
                           2465 
   9361 7E A2 86      [ 3] 2466         jmp     LA249
   9364 C6 02         [ 2] 2467         ldab    #0x02
   9366 BD 8C 40      [ 6] 2468         jsr     DLYSECSBY2      ; delay 1 sec
   9369 20 18         [ 3] 2469         bra     L9373  
   936B                    2470 L935B:
   936B 81 0C         [ 2] 2471         cmpa    #0x0C
   936D 26 14         [ 3] 2472         bne     L9373  
   936F BD 8B 58      [ 6] 2473         jsr     L8B48
   9372 5F            [ 2] 2474         clrb
   9373 D7 62         [ 3] 2475         stab    BTNLITES
   9375 BD FA F9      [ 6] 2476         jsr     BUTNLIT 
   9378 B6 18 04      [ 4] 2477         ldaa    PIA0PRA 
   937B 84 BF         [ 2] 2478         anda    #0xBF
   937D B7 18 04      [ 4] 2479         staa    PIA0PRA 
   9380 7E 92 A2      [ 3] 2480         jmp     L9292
   9383                    2481 L9373:
   9383 81 0D         [ 2] 2482         cmpa    #0x0D
   9385 26 2E         [ 3] 2483         bne     L93A5  
   9387 BD 8C F9      [ 6] 2484         jsr     L8CE9
                           2485 
   938A BD 8D F4      [ 6] 2486         jsr     LCDMSG1 
   938D 20 20 42 75 74 74  2487         .ascis  '  Button  test'
        6F 6E 20 20 74 65
        73 F4
                           2488 
   939B BD 8D ED      [ 6] 2489         jsr     LCDMSG2 
   939E 20 20 20 50 52 4F  2490         .ascis  '   PROG exits'
        47 20 65 78 69 74
        F3
                           2491 
   93AB BD A5 63      [ 6] 2492         jsr     LA526
   93AE 5F            [ 2] 2493         clrb
   93AF BD FA F9      [ 6] 2494         jsr     BUTNLIT 
   93B2 7E 92 A5      [ 3] 2495         jmp     L9295
   93B5                    2496 L93A5:
   93B5 81 0E         [ 2] 2497         cmpa    #0x0E
   93B7 26 10         [ 3] 2498         bne     L93B9  
   93B9 BD 9F 5B      [ 6] 2499         jsr     L9F1E
   93BC 24 03         [ 3] 2500         bcc     L93B1  
   93BE 7E 92 A5      [ 3] 2501         jmp     L9295
   93C1                    2502 L93B1:
   93C1 C6 01         [ 2] 2503         ldab    #0x01
   93C3 BD 8C 40      [ 6] 2504         jsr     DLYSECSBY2      ; delay 0.5 sec
   93C6 7E 94 AA      [ 3] 2505         jmp     L949A
   93C9                    2506 L93B9:
   93C9 81 0F         [ 2] 2507         cmpa    #0x0F
   93CB 26 06         [ 3] 2508         bne     L93C3  
   93CD BD A8 A7      [ 6] 2509         jsr     LA86A
   93D0 7E 92 A5      [ 3] 2510         jmp     L9295
   93D3                    2511 L93C3:
   93D3 81 10         [ 2] 2512         cmpa    #0x10
   93D5 26 09         [ 3] 2513         bne     L93D0  
   93D7 BD 9F 5B      [ 6] 2514         jsr     L9F1E
   93DA BD 95 CA      [ 6] 2515         jsr     L95BA
   93DD 7E 92 A5      [ 3] 2516         jmp     L9295
                           2517 
   93E0                    2518 L93D0:
   93E0 7E 92 E2      [ 3] 2519         jmp     L92D2
                           2520 
   93E3                    2521 L93D3:
   93E3 56 43 52 20 61 64  2522         .ascis  "VCR adjust,Set Random,Chuck E. Cheese,Jasper,Pasqually,Munch,Helen,Reset System,Reset reg tape#,Reset liv tape#,View Tape #'s,All Lights On,Button test,King enable,Warm-Up,Show Type,Quit Diagnostics"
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
   94A9 00                 2523         .byte   0x00
                           2524 
   94AA                    2525 L949A:
   94AA 7D 04 2A      [ 6] 2526         tst     (0x042A)
   94AD 27 27         [ 3] 2527         beq     L94C6  
                           2528 
   94AF BD 8D F4      [ 6] 2529         jsr     LCDMSG1 
   94B2 4B 69 6E 67 20 69  2530         .ascis  'King is Enabled'
        73 20 45 6E 61 62
        6C 65 E4
                           2531 
   94C1 BD 8D ED      [ 6] 2532         jsr     LCDMSG2 
   94C4 45 4E 54 45 52 20  2533         .ascis  'ENTER to disable'
        74 6F 20 64 69 73
        61 62 6C E5
                           2534 
   94D4 20 25         [ 3] 2535         bra     L94EB  
                           2536 
   94D6                    2537 L94C6:
   94D6 BD 8D F4      [ 6] 2538         jsr     LCDMSG1 
   94D9 4B 69 6E 67 20 69  2539         .ascis  'King is Disabled'
        73 20 44 69 73 61
        62 6C 65 E4
                           2540 
   94E9 BD 8D ED      [ 6] 2541         jsr     LCDMSG2 
   94EC 45 4E 54 45 52 20  2542         .ascis  'ENTER to enable'
        74 6F 20 65 6E 61
        62 6C E5
                           2543 
   94FB                    2544 L94EB:
   94FB BD 8E A5      [ 6] 2545         jsr     L8E95
   94FE 4D            [ 2] 2546         tsta
   94FF 27 FA         [ 3] 2547         beq     L94EB  
   9501 81 0D         [ 2] 2548         cmpa    #0x0D
   9503 27 02         [ 3] 2549         beq     L94F7  
   9505 20 0A         [ 3] 2550         bra     L9501  
   9507                    2551 L94F7:
   9507 B6 04 2A      [ 4] 2552         ldaa    (0x042A)
   950A 84 01         [ 2] 2553         anda    #0x01
   950C 88 01         [ 2] 2554         eora    #0x01
   950E B7 04 2A      [ 4] 2555         staa    (0x042A)
   9511                    2556 L9501:
   9511 7E 92 A5      [ 3] 2557         jmp     L9295
   9514                    2558 L9504:
   9514 86 01         [ 2] 2559         ldaa    #0x01
   9516 97 A6         [ 3] 2560         staa    (0x00A6)
   9518 97 A7         [ 3] 2561         staa    (0x00A7)
   951A DF 12         [ 4] 2562         stx     TEMP1
   951C 20 09         [ 3] 2563         bra     L9517  
   951E 86 01         [ 2] 2564         ldaa    #0x01
   9520 97 A7         [ 3] 2565         staa    (0x00A7)
   9522 7F 00 A6      [ 6] 2566         clr     (0x00A6)
   9525 DF 12         [ 4] 2567         stx     TEMP1
   9527                    2568 L9517:
   9527 7F 00 16      [ 6] 2569         clr     TEMP4
   952A 18 DE 46      [ 5] 2570         ldy     LCDWPTR
   952D 7D 00 A6      [ 6] 2571         tst     (0x00A6)
   9530 26 07         [ 3] 2572         bne     L9529  
   9532 BD 8D 02      [ 6] 2573         jsr     L8CF2
   9535 86 80         [ 2] 2574         ldaa    #0x80
   9537 20 05         [ 3] 2575         bra     L952E  
   9539                    2576 L9529:
   9539 BD 8D 13      [ 6] 2577         jsr     L8D03
   953C 86 C0         [ 2] 2578         ldaa    #0xC0
   953E                    2579 L952E:
   953E 18 A7 00      [ 5] 2580         staa    0,Y     
   9541 18 6F 01      [ 7] 2581         clr     1,Y     
   9544 18 08         [ 4] 2582         iny
   9546 18 08         [ 4] 2583         iny
   9548 18 8C 05 80   [ 5] 2584         cpy     #0x0580
   954C 25 04         [ 3] 2585         bcs     L9542  
   954E 18 CE 05 00   [ 4] 2586         ldy     #0x0500
   9552                    2587 L9542:
   9552 DF 14         [ 4] 2588         stx     (0x0014)
   9554                    2589 L9544:
   9554 A6 00         [ 4] 2590         ldaa    0,X     
   9556 2A 04         [ 3] 2591         bpl     L954C  
   9558 C6 01         [ 2] 2592         ldab    #0x01
   955A D7 16         [ 3] 2593         stab    TEMP4
   955C                    2594 L954C:
   955C 81 2C         [ 2] 2595         cmpa    #0x2C
   955E 27 1E         [ 3] 2596         beq     L956E  
   9560 18 6F 00      [ 7] 2597         clr     0,Y     
   9563 84 7F         [ 2] 2598         anda    #0x7F
   9565 18 A7 01      [ 5] 2599         staa    1,Y     
   9568 18 08         [ 4] 2600         iny
   956A 18 08         [ 4] 2601         iny
   956C 18 8C 05 80   [ 5] 2602         cpy     #0x0580
   9570 25 04         [ 3] 2603         bcs     L9566  
   9572 18 CE 05 00   [ 4] 2604         ldy     #0x0500
   9576                    2605 L9566:
   9576 7D 00 16      [ 6] 2606         tst     TEMP4
   9579 26 03         [ 3] 2607         bne     L956E  
   957B 08            [ 3] 2608         inx
   957C 20 D6         [ 3] 2609         bra     L9544  
   957E                    2610 L956E:
   957E 08            [ 3] 2611         inx
   957F 86 01         [ 2] 2612         ldaa    #0x01
   9581 97 43         [ 3] 2613         staa    LCDPEND
   9583 18 6F 00      [ 7] 2614         clr     0,Y     
   9586 18 6F 01      [ 7] 2615         clr     1,Y     
   9589 18 DF 46      [ 5] 2616         sty     LCDWPTR
   958C                    2617 L957C:
   958C BD 8E A5      [ 6] 2618         jsr     L8E95
   958F 27 FB         [ 3] 2619         beq     L957C  
   9591 81 02         [ 2] 2620         cmpa    #0x02
   9593 26 0A         [ 3] 2621         bne     L958F  
   9595 7D 00 16      [ 6] 2622         tst     TEMP4
   9598 26 05         [ 3] 2623         bne     L958F  
   959A 7C 00 A7      [ 6] 2624         inc     (0x00A7)
   959D 20 88         [ 3] 2625         bra     L9517  
   959F                    2626 L958F:
   959F 81 01         [ 2] 2627         cmpa    #0x01
   95A1 26 20         [ 3] 2628         bne     L95B3  
   95A3 18 DE 14      [ 5] 2629         ldy     (0x0014)
   95A6 18 9C 12      [ 6] 2630         cpy     TEMP1
   95A9 23 E1         [ 3] 2631         bls     L957C  
   95AB 7A 00 A7      [ 6] 2632         dec     (0x00A7)
   95AE DE 14         [ 4] 2633         ldx     (0x0014)
   95B0 09            [ 3] 2634         dex
   95B1                    2635 L95A1:
   95B1 09            [ 3] 2636         dex
   95B2 9C 12         [ 5] 2637         cpx     TEMP1
   95B4 26 03         [ 3] 2638         bne     L95A9  
   95B6 7E 95 27      [ 3] 2639         jmp     L9517
   95B9                    2640 L95A9:
   95B9 A6 00         [ 4] 2641         ldaa    0,X     
   95BB 81 2C         [ 2] 2642         cmpa    #0x2C
   95BD 26 F2         [ 3] 2643         bne     L95A1  
   95BF 08            [ 3] 2644         inx
   95C0 7E 95 27      [ 3] 2645         jmp     L9517
   95C3                    2646 L95B3:
   95C3 81 0D         [ 2] 2647         cmpa    #0x0D
   95C5 26 C5         [ 3] 2648         bne     L957C  
   95C7 96 A7         [ 3] 2649         ldaa    (0x00A7)
   95C9 39            [ 5] 2650         rts
                           2651 
   95CA                    2652 L95BA:
   95CA B6 04 5C      [ 4] 2653         ldaa    (0x045C)
   95CD 27 14         [ 3] 2654         beq     L95D3  
                           2655 
   95CF BD 8D F4      [ 6] 2656         jsr     LCDMSG1 
   95D2 43 75 72 72 65 6E  2657         .ascis  'Current: CNR   '
        74 3A 20 43 4E 52
        20 20 A0
                           2658 
   95E1 20 12         [ 3] 2659         bra     L95E5  
                           2660 
   95E3                    2661 L95D3:
   95E3 BD 8D F4      [ 6] 2662         jsr     LCDMSG1 
   95E6 43 75 72 72 65 6E  2663         .ascis  'Current: R12   '
        74 3A 20 52 31 32
        20 20 A0
                           2664 
   95F5                    2665 L95E5:
   95F5 BD 8D ED      [ 6] 2666         jsr     LCDMSG2 
   95F8 3C 45 6E 74 65 72  2667         .ascis  '<Enter> to chg.'
        3E 20 74 6F 20 63
        68 67 AE
                           2668 
   9607                    2669 L95F7:
   9607 BD 8E A5      [ 6] 2670         jsr     L8E95
   960A 27 FB         [ 3] 2671         beq     L95F7  
   960C 81 0D         [ 2] 2672         cmpa    #0x0D
   960E 26 0F         [ 3] 2673         bne     L960F  
   9610 B6 04 5C      [ 4] 2674         ldaa    (0x045C)
   9613 27 05         [ 3] 2675         beq     L960A  
   9615 7F 04 5C      [ 6] 2676         clr     (0x045C)
   9618 20 05         [ 3] 2677         bra     L960F  
   961A                    2678 L960A:
   961A 86 01         [ 2] 2679         ldaa    #0x01
   961C B7 04 5C      [ 4] 2680         staa    (0x045C)
   961F                    2681 L960F:
   961F 39            [ 5] 2682         rts
                           2683 
   9620                    2684 L9610:
   9620 43 68 75 63 6B 2C  2685         .ascis  "Chuck,Jasper,Pasqually,Munch,Helen,Light 1,Light 2,Light 3,Star EFX,Wink Spot,Gobo,Clear All Rnd,Exit"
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
                           2686 
   9685                    2687 L9675:
   9685 BD 8D F4      [ 6] 2688         jsr     LCDMSG1 
   9688 52 61 6E 64 6F 6D  2689         .ascis  'Random          '
        20 20 20 20 20 20
        20 20 20 A0
                           2690 
   9698 CE 96 20      [ 3] 2691         ldx     #L9610
   969B BD 95 14      [ 6] 2692         jsr     L9504
   969E 5F            [ 2] 2693         clrb
   969F 37            [ 3] 2694         pshb
   96A0 81 0D         [ 2] 2695         cmpa    #0x0D
   96A2 26 03         [ 3] 2696         bne     L9697  
   96A4 7E 97 6B      [ 3] 2697         jmp     L975B
   96A7                    2698 L9697:
   96A7 81 0C         [ 2] 2699         cmpa    #0x0C
   96A9 26 21         [ 3] 2700         bne     L96BC  
   96AB 7F 04 01      [ 6] 2701         clr     RNDENA1
   96AE 7F 04 2B      [ 6] 2702         clr     RNDENA2
                           2703 
   96B1 BD 8D F4      [ 6] 2704         jsr     LCDMSG1 
   96B4 41 6C 6C 20 52 6E  2705         .ascis  'All Rnd Cleared!'
        64 20 43 6C 65 61
        72 65 64 A1
                           2706 
   96C4 C6 64         [ 2] 2707         ldab    #0x64           ; delay 1 sec
   96C6 BD 8C 32      [ 6] 2708         jsr     DLYSECSBY100
   96C9 7E 97 6B      [ 3] 2709         jmp     L975B
   96CC                    2710 L96BC:
   96CC 81 09         [ 2] 2711         cmpa    #0x09
   96CE 25 05         [ 3] 2712         bcs     L96C5  
   96D0 80 08         [ 2] 2713         suba    #0x08
   96D2 33            [ 4] 2714         pulb
   96D3 5C            [ 2] 2715         incb
   96D4 37            [ 3] 2716         pshb
   96D5                    2717 L96C5:
   96D5 5F            [ 2] 2718         clrb
   96D6 0D            [ 2] 2719         sec
   96D7                    2720 L96C7:
   96D7 59            [ 2] 2721         rolb
   96D8 4A            [ 2] 2722         deca
   96D9 26 FC         [ 3] 2723         bne     L96C7  
   96DB D7 12         [ 3] 2724         stab    TEMP1
   96DD C8 FF         [ 2] 2725         eorb    #0xFF
   96DF D7 13         [ 3] 2726         stab    TEMP2
   96E1                    2727 L96D1:
   96E1 CC 20 34      [ 3] 2728         ldd     #0x2034         ;' '
   96E4 BD 8D C5      [ 6] 2729         jsr     L8DB5           ; display char here on LCD display
   96E7 33            [ 4] 2730         pulb
   96E8 37            [ 3] 2731         pshb
   96E9 5D            [ 2] 2732         tstb
   96EA 27 05         [ 3] 2733         beq     L96E1  
   96EC B6 04 2B      [ 4] 2734         ldaa    RNDENA2
   96EF 20 03         [ 3] 2735         bra     L96E4  
   96F1                    2736 L96E1:
   96F1 B6 04 01      [ 4] 2737         ldaa    RNDENA1
   96F4                    2738 L96E4:
   96F4 94 12         [ 3] 2739         anda    TEMP1
   96F6 27 0A         [ 3] 2740         beq     L96F2  
   96F8 18 DE 46      [ 5] 2741         ldy     LCDWPTR
   96FB BD 8E 0D      [ 6] 2742         jsr     L8DFD           ; show inline string at Y
   96FE 4F EE              2743         .ascis  'On'
   9700 20 09         [ 3] 2744         bra     L96FB           ; skip the 'Off'
   9702                    2745 L96F2:
   9702 18 DE 46      [ 5] 2746         ldy     LCDWPTR
   9705 BD 8E 0D      [ 6] 2747         jsr     L8DFD           ; show inline string at Y
   9708 4F 66 E6           2748         .ascis  'Off'
   970B                    2749 L96FB:
   970B CC 20 34      [ 3] 2750         ldd     #0x2034         ;' '
   970E BD 8D C5      [ 6] 2751         jsr     L8DB5           ; display char here on LCD display
   9711                    2752 L9701:
   9711 BD 8E A5      [ 6] 2753         jsr     L8E95           ; wait for an SCD key
   9714 27 FB         [ 3] 2754         beq     L9701  
   9716 81 01         [ 2] 2755         cmpa    #0x01           ; is it up?
   9718 26 22         [ 3] 2756         bne     L972C           ; no jump ahead
   971A 33            [ 4] 2757         pulb
   971B 37            [ 3] 2758         pshb
   971C 5D            [ 2] 2759         tstb
   971D 27 0A         [ 3] 2760         beq     L9719           ; if B=0, modify 0401 mask  
   971F B6 04 2B      [ 4] 2761         ldaa    RNDENA2         ; else modify 042B mask
   9722 9A 12         [ 3] 2762         oraa    TEMP1
   9724 B7 04 2B      [ 4] 2763         staa    RNDENA2
   9727 20 08         [ 3] 2764         bra     L9721  
   9729                    2765 L9719:
   9729 B6 04 01      [ 4] 2766         ldaa    RNDENA1
   972C 9A 12         [ 3] 2767         oraa    TEMP1
   972E B7 04 01      [ 4] 2768         staa    RNDENA1
   9731                    2769 L9721:
   9731 18 DE 46      [ 5] 2770         ldy     LCDWPTR
   9734 BD 8E 0D      [ 6] 2771         jsr     L8DFD           ; show inline string at Y
   9737 4F 6E A0           2772         .ascis  'On '
   973A 20 A5         [ 3] 2773         bra     L96D1
   973C                    2774 L972C:
   973C 81 02         [ 2] 2775         cmpa    #0x02
   973E 26 23         [ 3] 2776         bne     L9753  
   9740 33            [ 4] 2777         pulb
   9741 37            [ 3] 2778         pshb
   9742 5D            [ 2] 2779         tstb
   9743 27 0A         [ 3] 2780         beq     L973F  
   9745 B6 04 2B      [ 4] 2781         ldaa    RNDENA2
   9748 94 13         [ 3] 2782         anda    TEMP2
   974A B7 04 2B      [ 4] 2783         staa    RNDENA2
   974D 20 08         [ 3] 2784         bra     L9747  
   974F                    2785 L973F:
   974F B6 04 01      [ 4] 2786         ldaa    RNDENA1
   9752 94 13         [ 3] 2787         anda    TEMP2
   9754 B7 04 01      [ 4] 2788         staa    RNDENA1
   9757                    2789 L9747:
   9757 18 DE 46      [ 5] 2790         ldy     LCDWPTR
   975A BD 8E 0D      [ 6] 2791         jsr     L8DFD           ; show inline string at Y
   975D 4F 66 E6           2792         .ascis  'Off'
   9760 7E 96 E1      [ 3] 2793         jmp     L96D1
   9763                    2794 L9753:
   9763 81 0D         [ 2] 2795         cmpa    #0x0D
   9765 26 AA         [ 3] 2796         bne     L9701  
   9767 33            [ 4] 2797         pulb
   9768 7E 96 85      [ 3] 2798         jmp     L9675
   976B                    2799 L975B:
   976B 33            [ 4] 2800         pulb
   976C 7E 92 A2      [ 3] 2801         jmp     L9292
                           2802 
                           2803 ; do program rom checksum, and display it on the LCD screen
   976F                    2804 L975F:
   976F CE 00 00      [ 3] 2805         ldx     #0x0000
   9772 18 CE 80 00   [ 4] 2806         ldy     #0x8000
   9776                    2807 L9766:
   9776 18 E6 00      [ 5] 2808         ldab    0,Y     
   9779 18 08         [ 4] 2809         iny
   977B 3A            [ 3] 2810         abx
   977C 18 8C 00 00   [ 5] 2811         cpy     #0x0000
   9780 26 F4         [ 3] 2812         bne     L9766  
   9782 DF 17         [ 4] 2813         stx     TEMP5           ; store rom checksum here
   9784 96 17         [ 3] 2814         ldaa    TEMP5           ; get high byte of checksum
   9786 BD 97 AB      [ 6] 2815         jsr     L979B           ; convert it to 2 hex chars
   9789 96 12         [ 3] 2816         ldaa    TEMP1
   978B C6 33         [ 2] 2817         ldab    #0x33
   978D BD 8D C5      [ 6] 2818         jsr     L8DB5           ; display char 1 here on LCD display
   9790 96 13         [ 3] 2819         ldaa    TEMP2
   9792 C6 34         [ 2] 2820         ldab    #0x34
   9794 BD 8D C5      [ 6] 2821         jsr     L8DB5           ; display char 2 here on LCD display
   9797 96 18         [ 3] 2822         ldaa    TEMP5+1         ; get low byte of checksum
   9799 BD 97 AB      [ 6] 2823         jsr     L979B           ; convert it to 2 hex chars
   979C 96 12         [ 3] 2824         ldaa    TEMP1
   979E C6 35         [ 2] 2825         ldab    #0x35
   97A0 BD 8D C5      [ 6] 2826         jsr     L8DB5           ; display char 1 here on LCD display
   97A3 96 13         [ 3] 2827         ldaa    TEMP2
   97A5 C6 36         [ 2] 2828         ldab    #0x36
   97A7 BD 8D C5      [ 6] 2829         jsr     L8DB5           ; display char 2 here on LCD display
   97AA 39            [ 5] 2830         rts
                           2831 
                           2832 ; convert A to ASCII hex digit, store in (0x0012:0x0013)
   97AB                    2833 L979B:
   97AB 36            [ 3] 2834         psha
   97AC 84 0F         [ 2] 2835         anda    #0x0F
   97AE 8B 30         [ 2] 2836         adda    #0x30
   97B0 81 39         [ 2] 2837         cmpa    #0x39
   97B2 23 02         [ 3] 2838         bls     L97A6  
   97B4 8B 07         [ 2] 2839         adda    #0x07
   97B6                    2840 L97A6:
   97B6 97 13         [ 3] 2841         staa    TEMP2
   97B8 32            [ 4] 2842         pula
   97B9 84 F0         [ 2] 2843         anda    #0xF0
   97BB 44            [ 2] 2844         lsra
   97BC 44            [ 2] 2845         lsra
   97BD 44            [ 2] 2846         lsra
   97BE 44            [ 2] 2847         lsra
   97BF 8B 30         [ 2] 2848         adda    #0x30
   97C1 81 39         [ 2] 2849         cmpa    #0x39
   97C3 23 02         [ 3] 2850         bls     L97B7  
   97C5 8B 07         [ 2] 2851         adda    #0x07
   97C7                    2852 L97B7:
   97C7 97 12         [ 3] 2853         staa    TEMP1
   97C9 39            [ 5] 2854         rts
                           2855 
   97CA                    2856 L97BA:
   97CA BD 9D 4F      [ 6] 2857         jsr     L9D18
   97CD 24 03         [ 3] 2858         bcc     L97C2  
   97CF 7E 9A 8F      [ 3] 2859         jmp     L9A7F
   97D2                    2860 L97C2:
   97D2 7D 00 79      [ 6] 2861         tst     (0x0079)
   97D5 26 0B         [ 3] 2862         bne     L97D2  
   97D7 FC 04 10      [ 5] 2863         ldd     (0x0410)
   97DA C3 00 01      [ 4] 2864         addd    #0x0001
   97DD FD 04 10      [ 5] 2865         std     (0x0410)
   97E0 20 09         [ 3] 2866         bra     L97DB  
   97E2                    2867 L97D2:
   97E2 FC 04 12      [ 5] 2868         ldd     (0x0412)
   97E5 C3 00 01      [ 4] 2869         addd    #0x0001
   97E8 FD 04 12      [ 5] 2870         std     (0x0412)
   97EB                    2871 L97DB:
   97EB 86 78         [ 2] 2872         ldaa    #0x78
   97ED 97 63         [ 3] 2873         staa    (0x0063)
   97EF 97 64         [ 3] 2874         staa    (0x0064)
   97F1 BD A3 50      [ 6] 2875         jsr     LA313
   97F4 BD AB 18      [ 6] 2876         jsr     LAADB
   97F7 86 01         [ 2] 2877         ldaa    #0x01
   97F9 97 4E         [ 3] 2878         staa    MOVEENA
   97FB 97 76         [ 3] 2879         staa    (0x0076)
   97FD 7F 00 75      [ 6] 2880         clr     (0x0075)
   9800 7F 00 77      [ 6] 2881         clr     (0x0077)
   9803 BD 87 BE      [ 6] 2882         jsr     L87AE
   9806 D6 7B         [ 3] 2883         ldab    AVLATCH
   9808 CA 20         [ 2] 2884         orab    #0x20
   980A C4 F7         [ 2] 2885         andb    #0xF7
   980C BD 87 58      [ 6] 2886         jsr     L8748   
   980F 7E 85 AD      [ 3] 2887         jmp     L85A4
   9812                    2888 L9802:
   9812 7F 00 76      [ 6] 2889         clr     (0x0076)
   9815 7F 00 75      [ 6] 2890         clr     (0x0075)
   9818 7F 00 77      [ 6] 2891         clr     (0x0077)
   981B 7F 00 4E      [ 6] 2892         clr     MOVEENA
   981E D6 7B         [ 3] 2893         ldab    AVLATCH
   9820 CA 0C         [ 2] 2894         orab    #0x0C
   9822 BD 87 58      [ 6] 2895         jsr     L8748
   9825                    2896 L9815:
   9825 BD A3 5B      [ 6] 2897         jsr     LA31E
   9828 BD 86 D4      [ 6] 2898         jsr     L86C4           ; Reset boards 1-10
   982B BD 9C 61      [ 6] 2899         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   982E BD 8E A5      [ 6] 2900         jsr     L8E95
   9831 7E 84 56      [ 3] 2901         jmp     L844D
   9834                    2902 L9824:
   9834 BD 9C 61      [ 6] 2903         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9837 7F 00 4E      [ 6] 2904         clr     MOVEENA
   983A D6 7B         [ 3] 2905         ldab    AVLATCH
   983C CA 24         [ 2] 2906         orab    #0x24
   983E C4 F7         [ 2] 2907         andb    #0xF7
   9840 BD 87 58      [ 6] 2908         jsr     L8748   
   9843 BD 87 BE      [ 6] 2909         jsr     L87AE
   9846 BD 8E A5      [ 6] 2910         jsr     L8E95
   9849 7E 84 56      [ 3] 2911         jmp     L844D
   984C                    2912 L983C:
   984C 7F 00 78      [ 6] 2913         clr     (0x0078)
   984F B6 10 8A      [ 4] 2914         ldaa    (0x108A)
   9852 84 F9         [ 2] 2915         anda    #0xF9
   9854 B7 10 8A      [ 4] 2916         staa    (0x108A)
   9857 7D 00 AF      [ 6] 2917         tst     (0x00AF)
   985A 26 61         [ 3] 2918         bne     L98AD  
   985C 96 62         [ 3] 2919         ldaa    BTNLITES
   985E 84 01         [ 2] 2920         anda    #0x01
   9860 27 5B         [ 3] 2921         beq     L98AD  
   9862 C6 FD         [ 2] 2922         ldab    #0xFD           ; tape deck STOP
   9864 BD 86 F7      [ 6] 2923         jsr     L86E7
   9867 CC 00 32      [ 3] 2924         ldd     #0x0032
   986A DD 1B         [ 4] 2925         std     CDTIMR1
   986C CC 75 30      [ 3] 2926         ldd     #0x7530
   986F DD 1D         [ 4] 2927         std     CDTIMR2
   9871 7F 00 5A      [ 6] 2928         clr     (0x005A)
   9874                    2929 L9864:
   9874 BD 9B 29      [ 6] 2930         jsr     L9B19           ; do the random motions if enabled
   9877 7D 00 31      [ 6] 2931         tst     KEYDOWN
   987A 26 04         [ 3] 2932         bne     L9870  
   987C 96 5A         [ 3] 2933         ldaa    (0x005A)
   987E 27 19         [ 3] 2934         beq     L9889  
   9880                    2935 L9870:
   9880 7F 00 31      [ 6] 2936         clr     KEYDOWN
   9883 D6 62         [ 3] 2937         ldab    BTNLITES
   9885 C4 FE         [ 2] 2938         andb    #0xFE
   9887 D7 62         [ 3] 2939         stab    BTNLITES
   9889 BD FA F9      [ 6] 2940         jsr     BUTNLIT 
   988C BD AA 50      [ 6] 2941         jsr     LAA13
   988F C6 FB         [ 2] 2942         ldab    #0xFB           ; tape deck PLAY
   9891 BD 86 F7      [ 6] 2943         jsr     L86E7
   9894 7F 00 5A      [ 6] 2944         clr     (0x005A)
   9897 20 4B         [ 3] 2945         bra     L98D4  
   9899                    2946 L9889:
   9899 DC 1B         [ 4] 2947         ldd     CDTIMR1
   989B 26 D7         [ 3] 2948         bne     L9864  
   989D D6 62         [ 3] 2949         ldab    BTNLITES
   989F C8 01         [ 2] 2950         eorb    #0x01
   98A1 D7 62         [ 3] 2951         stab    BTNLITES
   98A3 BD FA F9      [ 6] 2952         jsr     BUTNLIT 
   98A6 C4 01         [ 2] 2953         andb    #0x01
   98A8 26 05         [ 3] 2954         bne     L989F  
   98AA BD AA 49      [ 6] 2955         jsr     LAA0C
   98AD 20 03         [ 3] 2956         bra     L98A2  
   98AF                    2957 L989F:
   98AF BD AA 50      [ 6] 2958         jsr     LAA13
   98B2                    2959 L98A2:
   98B2 CC 00 32      [ 3] 2960         ldd     #0x0032
   98B5 DD 1B         [ 4] 2961         std     CDTIMR1
   98B7 DC 1D         [ 4] 2962         ldd     CDTIMR2
   98B9 27 C5         [ 3] 2963         beq     L9870  
   98BB 20 B7         [ 3] 2964         bra     L9864  
   98BD                    2965 L98AD:
   98BD 7D 00 75      [ 6] 2966         tst     (0x0075)
   98C0 27 03         [ 3] 2967         beq     L98B5  
   98C2 7E 99 49      [ 3] 2968         jmp     L9939
   98C5                    2969 L98B5:
   98C5 96 62         [ 3] 2970         ldaa    BTNLITES
   98C7 84 02         [ 2] 2971         anda    #0x02
   98C9 27 4E         [ 3] 2972         beq     L9909  
   98CB 7D 00 AF      [ 6] 2973         tst     (0x00AF)
   98CE 26 0B         [ 3] 2974         bne     L98CB  
   98D0 FC 04 24      [ 5] 2975         ldd     (0x0424)
   98D3 C3 00 01      [ 4] 2976         addd    #0x0001
   98D6 FD 04 24      [ 5] 2977         std     (0x0424)
   98D9 20 09         [ 3] 2978         bra     L98D4  
   98DB                    2979 L98CB:
   98DB FC 04 22      [ 5] 2980         ldd     (0x0422)
   98DE C3 00 01      [ 4] 2981         addd    #0x0001
   98E1 FD 04 22      [ 5] 2982         std     (0x0422)
   98E4                    2983 L98D4:
   98E4 FC 04 18      [ 5] 2984         ldd     (0x0418)
   98E7 C3 00 01      [ 4] 2985         addd    #0x0001
   98EA FD 04 18      [ 5] 2986         std     (0x0418)
   98ED 86 78         [ 2] 2987         ldaa    #0x78
   98EF 97 63         [ 3] 2988         staa    (0x0063)
   98F1 97 64         [ 3] 2989         staa    (0x0064)
   98F3 D6 62         [ 3] 2990         ldab    BTNLITES
   98F5 C4 F7         [ 2] 2991         andb    #0xF7
   98F7 CA 02         [ 2] 2992         orab    #0x02
   98F9 D7 62         [ 3] 2993         stab    BTNLITES
   98FB BD FA F9      [ 6] 2994         jsr     BUTNLIT 
   98FE BD AA 55      [ 6] 2995         jsr     LAA18
   9901 86 01         [ 2] 2996         ldaa    #0x01
   9903 97 4E         [ 3] 2997         staa    MOVEENA
   9905 97 75         [ 3] 2998         staa    (0x0075)
   9907 D6 7B         [ 3] 2999         ldab    AVLATCH
   9909 C4 DF         [ 2] 3000         andb    #0xDF
   990B BD 87 58      [ 6] 3001         jsr     L8748   
   990E BD 87 BE      [ 6] 3002         jsr     L87AE
   9911 BD A3 50      [ 6] 3003         jsr     LA313
   9914 BD AB 18      [ 6] 3004         jsr     LAADB
   9917 20 30         [ 3] 3005         bra     L9939  
   9919                    3006 L9909:
   9919 D6 62         [ 3] 3007         ldab    BTNLITES
   991B C4 F5         [ 2] 3008         andb    #0xF5
   991D CA 40         [ 2] 3009         orab    #0x40
   991F D7 62         [ 3] 3010         stab    BTNLITES
   9921 BD FA F9      [ 6] 3011         jsr     BUTNLIT 
   9924 BD AA 5A      [ 6] 3012         jsr     LAA1D
   9927 7D 00 AF      [ 6] 3013         tst     (0x00AF)
   992A 26 04         [ 3] 3014         bne     L9920  
   992C C6 01         [ 2] 3015         ldab    #0x01
   992E D7 B6         [ 3] 3016         stab    (0x00B6)
   9930                    3017 L9920:
   9930 BD 9C 61      [ 6] 3018         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9933 7F 00 4E      [ 6] 3019         clr     MOVEENA
   9936 7F 00 75      [ 6] 3020         clr     (0x0075)
   9939 86 01         [ 2] 3021         ldaa    #0x01
   993B 97 77         [ 3] 3022         staa    (0x0077)
   993D D6 7B         [ 3] 3023         ldab    AVLATCH
   993F CA 24         [ 2] 3024         orab    #0x24
   9941 C4 F7         [ 2] 3025         andb    #0xF7
   9943 BD 87 58      [ 6] 3026         jsr     L8748   
   9946 BD 87 A1      [ 6] 3027         jsr     L8791   
   9949                    3028 L9939:
   9949 7F 00 AF      [ 6] 3029         clr     (0x00AF)
   994C 7E 85 AD      [ 3] 3030         jmp     L85A4
   994F                    3031 L993F:
   994F 7F 00 77      [ 6] 3032         clr     (0x0077)
   9952 BD 9C 61      [ 6] 3033         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9955 7F 00 4E      [ 6] 3034         clr     MOVEENA
   9958 D6 62         [ 3] 3035         ldab    BTNLITES
   995A C4 BF         [ 2] 3036         andb    #0xBF
   995C 7D 00 75      [ 6] 3037         tst     (0x0075)
   995F 27 02         [ 3] 3038         beq     L9953  
   9961 C4 FD         [ 2] 3039         andb    #0xFD
   9963                    3040 L9953:
   9963 D7 62         [ 3] 3041         stab    BTNLITES
   9965 BD FA F9      [ 6] 3042         jsr     BUTNLIT 
   9968 BD AA 5A      [ 6] 3043         jsr     LAA1D
   996B 7F 00 5B      [ 6] 3044         clr     (0x005B)
   996E BD 87 BE      [ 6] 3045         jsr     L87AE
   9971 D6 7B         [ 3] 3046         ldab    AVLATCH
   9973 CA 20         [ 2] 3047         orab    #0x20
   9975 BD 87 58      [ 6] 3048         jsr     L8748   
   9978 7F 00 75      [ 6] 3049         clr     (0x0075)
   997B 7F 00 76      [ 6] 3050         clr     (0x0076)
   997E 7E 98 25      [ 3] 3051         jmp     L9815
   9981                    3052 L9971:
   9981 D6 7B         [ 3] 3053         ldab    AVLATCH
   9983 C4 FB         [ 2] 3054         andb    #0xFB
   9985 BD 87 58      [ 6] 3055         jsr     L8748   
   9988 7E 85 AD      [ 3] 3056         jmp     L85A4
   998B                    3057 L997B:
   998B D6 7B         [ 3] 3058         ldab    AVLATCH
   998D CA 04         [ 2] 3059         orab    #0x04
   998F BD 87 58      [ 6] 3060         jsr     L8748   
   9992 7E 85 AD      [ 3] 3061         jmp     L85A4
   9995                    3062 L9985:
   9995 D6 7B         [ 3] 3063         ldab    AVLATCH
   9997 C4 F7         [ 2] 3064         andb    #0xF7
   9999 BD 87 58      [ 6] 3065         jsr     L8748   
   999C 7E 85 AD      [ 3] 3066         jmp     L85A4
   999F                    3067 L998F:
   999F 7D 00 77      [ 6] 3068         tst     (0x0077)
   99A2 26 07         [ 3] 3069         bne     L999B
   99A4 D6 7B         [ 3] 3070         ldab    AVLATCH
   99A6 CA 08         [ 2] 3071         orab    #0x08
   99A8 BD 87 58      [ 6] 3072         jsr     L8748   
   99AB                    3073 L999B:
   99AB 7E 85 AD      [ 3] 3074         jmp     L85A4
   99AE                    3075 L999E:
   99AE D6 7B         [ 3] 3076         ldab    AVLATCH
   99B0 C4 F3         [ 2] 3077         andb    #0xF3
   99B2 BD 87 58      [ 6] 3078         jsr     L8748   
   99B5 39            [ 5] 3079         rts
                           3080 
                           3081 ; main2
   99B6                    3082 L99A6:
   99B6 D6 7B         [ 3] 3083         ldab    AVLATCH
   99B8 C4 DF         [ 2] 3084         andb    #0xDF           ; clear bit 5
   99BA BD 87 58      [ 6] 3085         jsr     L8748
   99BD BD 87 A1      [ 6] 3086         jsr     L8791   
   99C0 39            [ 5] 3087         rts
                           3088 
   99C1                    3089 L99B1:
   99C1 D6 7B         [ 3] 3090         ldab    AVLATCH
   99C3 CA 20         [ 2] 3091         orab    #0x20
   99C5 BD 87 58      [ 6] 3092         jsr     L8748   
   99C8 BD 87 BE      [ 6] 3093         jsr     L87AE
   99CB 39            [ 5] 3094         rts
                           3095 
   99CC D6 7B         [ 3] 3096         ldab    AVLATCH
   99CE C4 DF         [ 2] 3097         andb    #0xDF
   99D0 BD 87 58      [ 6] 3098         jsr     L8748   
   99D3 BD 87 BE      [ 6] 3099         jsr     L87AE
   99D6 39            [ 5] 3100         rts
                           3101 
   99D7 D6 7B         [ 3] 3102         ldab    AVLATCH
   99D9 CA 20         [ 2] 3103         orab    #0x20
   99DB BD 87 58      [ 6] 3104         jsr     L8748   
   99DE BD 87 A1      [ 6] 3105         jsr     L8791   
   99E1 39            [ 5] 3106         rts
                           3107 
   99E2                    3108 L99D2:
   99E2 86 01         [ 2] 3109         ldaa    #0x01
   99E4 97 78         [ 3] 3110         staa    (0x0078)
   99E6 7E 85 AD      [ 3] 3111         jmp     L85A4
   99E9                    3112 L99D9:
   99E9 CE 0E 20      [ 3] 3113         ldx     #0x0E20
   99EC A6 00         [ 4] 3114         ldaa    0,X     
   99EE 80 30         [ 2] 3115         suba    #0x30
   99F0 C6 0A         [ 2] 3116         ldab    #0x0A
   99F2 3D            [10] 3117         mul
   99F3 17            [ 2] 3118         tba                     ; (0E20)*10 into A
   99F4 C6 64         [ 2] 3119         ldab    #0x64
   99F6 3D            [10] 3120         mul
   99F7 DD 17         [ 4] 3121         std     TEMP5           ; (0E20)*1000 into 17:18
   99F9 A6 01         [ 4] 3122         ldaa    1,X
   99FB 80 30         [ 2] 3123         suba    #0x30
   99FD C6 64         [ 2] 3124         ldab    #0x64
   99FF 3D            [10] 3125         mul
   9A00 D3 17         [ 5] 3126         addd    TEMP5
   9A02 DD 17         [ 4] 3127         std     TEMP5           ; (0E20)*1000+(0E21)*100 into 17:18
   9A04 A6 02         [ 4] 3128         ldaa    2,X     
   9A06 80 30         [ 2] 3129         suba    #0x30
   9A08 C6 0A         [ 2] 3130         ldab    #0x0A
   9A0A 3D            [10] 3131         mul
   9A0B D3 17         [ 5] 3132         addd    TEMP5
   9A0D DD 17         [ 4] 3133         std     TEMP5           ; (0E20)*1000+(0E21)*100+(0E22)*10 into 17:18
   9A0F 4F            [ 2] 3134         clra
   9A10 E6 03         [ 4] 3135         ldab    3,X     
   9A12 C0 30         [ 2] 3136         subb    #0x30
   9A14 D3 17         [ 5] 3137         addd    TEMP5
   9A16 FD 02 9C      [ 5] 3138         std     (0x029C)        ; (0E20)*1000+(0E21)*100+(0E22)*10+(0E23) into (029C:029D)
   9A19 CE 0E 20      [ 3] 3139         ldx     #0x0E20
   9A1C                    3140 L9A0C:
   9A1C A6 00         [ 4] 3141         ldaa    0,X         
   9A1E 81 30         [ 2] 3142         cmpa    #0x30
   9A20 25 13         [ 3] 3143         bcs     L9A25  
   9A22 81 39         [ 2] 3144         cmpa    #0x39
   9A24 22 0F         [ 3] 3145         bhi     L9A25  
   9A26 08            [ 3] 3146         inx
   9A27 8C 0E 24      [ 4] 3147         cpx     #0x0E24
   9A2A 26 F0         [ 3] 3148         bne     L9A0C  
   9A2C B6 0E 24      [ 4] 3149         ldaa    (0x0E24)        ; check EEPROM signature
   9A2F 81 DB         [ 2] 3150         cmpa    #0xDB
   9A31 26 02         [ 3] 3151         bne     L9A25  
   9A33 0C            [ 2] 3152         clc                     ; if sig good, return carry clear
   9A34 39            [ 5] 3153         rts
                           3154 
   9A35                    3155 L9A25:
   9A35 0D            [ 2] 3156         sec                     ; if sig bad, return carry clear
   9A36 39            [ 5] 3157         rts
                           3158 
   9A37                    3159 L9A27:
   9A37 BD 8D F4      [ 6] 3160         jsr     LCDMSG1 
   9A3A 53 65 72 69 61 6C  3161         .ascis  'Serial# '
        23 A0
                           3162 
   9A42 BD 8D ED      [ 6] 3163         jsr     LCDMSG2 
   9A45 20 20 20 20 20 20  3164         .ascis  '               '
        20 20 20 20 20 20
        20 20 A0
                           3165 
                           3166 ; display 4-digit serial number
   9A54 C6 08         [ 2] 3167         ldab    #0x08
   9A56 18 CE 0E 20   [ 4] 3168         ldy     #0x0E20
   9A5A                    3169 L9A4A:
   9A5A 18 A6 00      [ 5] 3170         ldaa    0,Y     
   9A5D 18 3C         [ 5] 3171         pshy
   9A5F 37            [ 3] 3172         pshb
   9A60 BD 8D C5      [ 6] 3173         jsr     L8DB5            ; display char here on LCD display
   9A63 33            [ 4] 3174         pulb
   9A64 18 38         [ 6] 3175         puly
   9A66 5C            [ 2] 3176         incb
   9A67 18 08         [ 4] 3177         iny
   9A69 18 8C 0E 24   [ 5] 3178         cpy     #0x0E24
   9A6D 26 EB         [ 3] 3179         bne     L9A4A  
   9A6F 39            [ 5] 3180         rts
                           3181 
                           3182 ; Unused?
   9A70                    3183 L9A60:
   9A70 86 01         [ 2] 3184         ldaa    #0x01
   9A72 97 B5         [ 3] 3185         staa    (0x00B5)
   9A74 96 4E         [ 3] 3186         ldaa    MOVEENA
   9A76 97 7F         [ 3] 3187         staa    (0x007F)
   9A78 96 62         [ 3] 3188         ldaa    BTNLITES
   9A7A 97 80         [ 3] 3189         staa    (0x0080)
   9A7C 96 7B         [ 3] 3190         ldaa    AVLATCH
   9A7E 97 81         [ 3] 3191         staa    (0x0081)
   9A80 96 7A         [ 3] 3192         ldaa    DECKLAT
   9A82 97 82         [ 3] 3193         staa    (0x0082)
   9A84 96 78         [ 3] 3194         ldaa    (0x0078)
   9A86 97 7D         [ 3] 3195         staa    (0x007D)
   9A88 B6 10 8A      [ 4] 3196         ldaa    (0x108A)
   9A8B 84 06         [ 2] 3197         anda    #0x06
   9A8D 97 7E         [ 3] 3198         staa    (0x007E)
   9A8F                    3199 L9A7F:
   9A8F C6 EF         [ 2] 3200         ldab    #0xEF           ; tape deck EJECT
   9A91 BD 86 F7      [ 6] 3201         jsr     L86E7
   9A94 D6 7B         [ 3] 3202         ldab    AVLATCH
   9A96 CA 0C         [ 2] 3203         orab    #0x0C
   9A98 C4 DF         [ 2] 3204         andb    #0xDF
   9A9A BD 87 58      [ 6] 3205         jsr     L8748   
   9A9D BD 87 A1      [ 6] 3206         jsr     L8791   
   9AA0 BD 86 D4      [ 6] 3207         jsr     L86C4           ; Reset boards 1-10
   9AA3 BD 9C 61      [ 6] 3208         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9AA6 C6 06         [ 2] 3209         ldab    #0x06           ; delay 6 secs
   9AA8 BD 8C 12      [ 6] 3210         jsr     DLYSECS         ;
   9AAB BD 8E A5      [ 6] 3211         jsr     L8E95
   9AAE BD 99 B6      [ 6] 3212         jsr     L99A6
   9AB1 7E 81 BA      [ 3] 3213         jmp     L81BD
   9AB4                    3214 L9AA4:
   9AB4 7F 00 5C      [ 6] 3215         clr     (0x005C)
   9AB7 86 01         [ 2] 3216         ldaa    #0x01
   9AB9 97 79         [ 3] 3217         staa    (0x0079)
   9ABB C6 FD         [ 2] 3218         ldab    #0xFD           ; tape deck STOP
   9ABD BD 86 F7      [ 6] 3219         jsr     L86E7
   9AC0 BD 8E A5      [ 6] 3220         jsr     L8E95
   9AC3 CC 75 30      [ 3] 3221         ldd     #0x7530
   9AC6 DD 1D         [ 4] 3222         std     CDTIMR2
   9AC8                    3223 L9AB8:
   9AC8 BD 9B 29      [ 6] 3224         jsr     L9B19           ; do the random motions if enabled
   9ACB D6 62         [ 3] 3225         ldab    BTNLITES
   9ACD C8 04         [ 2] 3226         eorb    #0x04
   9ACF D7 62         [ 3] 3227         stab    BTNLITES
   9AD1 BD FA F9      [ 6] 3228         jsr     BUTNLIT 
   9AD4 F6 18 04      [ 4] 3229         ldab    PIA0PRA 
   9AD7 C8 08         [ 2] 3230         eorb    #0x08
   9AD9 F7 18 04      [ 4] 3231         stab    PIA0PRA 
   9ADC 7D 00 5C      [ 6] 3232         tst     (0x005C)
   9ADF 26 12         [ 3] 3233         bne     L9AE3  
   9AE1 BD 8E A5      [ 6] 3234         jsr     L8E95
   9AE4 81 0D         [ 2] 3235         cmpa    #0x0D
   9AE6 27 0B         [ 3] 3236         beq     L9AE3  
   9AE8 C6 32         [ 2] 3237         ldab    #0x32           ; delay 0.5 sec
   9AEA BD 8C 32      [ 6] 3238         jsr     DLYSECSBY100
   9AED DC 1D         [ 4] 3239         ldd     CDTIMR2
   9AEF 27 02         [ 3] 3240         beq     L9AE3  
   9AF1 20 D5         [ 3] 3241         bra     L9AB8  
   9AF3                    3242 L9AE3:
   9AF3 D6 62         [ 3] 3243         ldab    BTNLITES
   9AF5 C4 FB         [ 2] 3244         andb    #0xFB
   9AF7 D7 62         [ 3] 3245         stab    BTNLITES
   9AF9 BD FA F9      [ 6] 3246         jsr     BUTNLIT 
   9AFC BD A3 91      [ 6] 3247         jsr     LA354
   9AFF C6 FB         [ 2] 3248         ldab    #0xFB           ; tape deck PLAY
   9B01 BD 86 F7      [ 6] 3249         jsr     L86E7
   9B04 7E 85 AD      [ 3] 3250         jmp     L85A4
   9B07                    3251 L9AF7:
   9B07 7F 00 75      [ 6] 3252         clr     (0x0075)
   9B0A 7F 00 76      [ 6] 3253         clr     (0x0076)
   9B0D 7F 00 77      [ 6] 3254         clr     (0x0077)
   9B10 7F 00 78      [ 6] 3255         clr     (0x0078)
   9B13 7F 00 25      [ 6] 3256         clr     (0x0025)
   9B16 7F 00 26      [ 6] 3257         clr     (0x0026)
   9B19 7F 00 4E      [ 6] 3258         clr     MOVEENA
   9B1C 7F 00 30      [ 6] 3259         clr     KEYUP           ; clear SCD key states
   9B1F 7F 00 31      [ 6] 3260         clr     KEYDOWN
   9B22 7F 00 32      [ 6] 3261         clr     KEYENTER
   9B25 7F 00 AF      [ 6] 3262         clr     (0x00AF)
   9B28 39            [ 5] 3263         rts
                           3264 
                           3265 ; do the random motions if enabled
   9B29                    3266 L9B19:
   9B29 36            [ 3] 3267         psha
   9B2A 37            [ 3] 3268         pshb
   9B2B 96 4E         [ 3] 3269         ldaa    MOVEENA
   9B2D 27 17         [ 3] 3270         beq     L9B36           ; go to 0401 logic
   9B2F 96 63         [ 3] 3271         ldaa    (0x0063)        ; check countdown timer
   9B31 26 10         [ 3] 3272         bne     L9B33           ; exit
   9B33 7D 00 64      [ 6] 3273         tst     (0x0064)
   9B36 27 09         [ 3] 3274         beq     L9B31           ; go to 0401 logic
   9B38 BD 86 D4      [ 6] 3275         jsr     L86C4           ; Reset boards 1-10
   9B3B BD 9C 61      [ 6] 3276         jsr     L9C51           ; Reset random motions, init board 7/8 bits
   9B3E 7F 00 64      [ 6] 3277         clr     (0x0064)
   9B41                    3278 L9B31:
   9B41 20 03         [ 3] 3279         bra     L9B36           ; go to 0401 logic
   9B43                    3280 L9B33:
   9B43 33            [ 4] 3281         pulb
   9B44 32            [ 4] 3282         pula
   9B45 39            [ 5] 3283         rts
                           3284 
                           3285 ; end up here immediately if:
                           3286 ; 0x004E == 00 or
                           3287 ; 0x0063, 0x0064 == 0 or
                           3288 ; 
                           3289 ; do subroutines based on bits 0-4 of 0x0401?
   9B46                    3290 L9B36:
   9B46 B6 04 01      [ 4] 3291         ldaa    RNDENA1
   9B49 84 01         [ 2] 3292         anda    #0x01
   9B4B 27 03         [ 3] 3293         beq     L9B40  
   9B4D BD 9B 7B      [ 6] 3294         jsr     L9B6B           ; bit 0 routine
   9B50                    3295 L9B40:
   9B50 B6 04 01      [ 4] 3296         ldaa    RNDENA1
   9B53 84 02         [ 2] 3297         anda    #0x02
   9B55 27 03         [ 3] 3298         beq     L9B4A  
   9B57 BD 9B A9      [ 6] 3299         jsr     L9B99           ; bit 1 routine
   9B5A                    3300 L9B4A:
   9B5A B6 04 01      [ 4] 3301         ldaa    RNDENA1
   9B5D 84 04         [ 2] 3302         anda    #0x04
   9B5F 27 03         [ 3] 3303         beq     L9B54  
   9B61 BD 9B D7      [ 6] 3304         jsr     L9BC7           ; bit 2 routine
   9B64                    3305 L9B54:
   9B64 B6 04 01      [ 4] 3306         ldaa    RNDENA1
   9B67 84 08         [ 2] 3307         anda    #0x08
   9B69 27 03         [ 3] 3308         beq     L9B5E  
   9B6B BD 9C 05      [ 6] 3309         jsr     L9BF5           ; bit 3 routine
   9B6E                    3310 L9B5E:
   9B6E B6 04 01      [ 4] 3311         ldaa    RNDENA1
   9B71 84 10         [ 2] 3312         anda    #0x10
   9B73 27 03         [ 3] 3313         beq     L9B68  
   9B75 BD 9C 33      [ 6] 3314         jsr     L9C23           ; bit 4 routine
   9B78                    3315 L9B68:
   9B78 33            [ 4] 3316         pulb
   9B79 32            [ 4] 3317         pula
   9B7A 39            [ 5] 3318         rts
                           3319 
                           3320 ; bit 0 routine
   9B7B                    3321 L9B6B:
   9B7B 18 3C         [ 5] 3322         pshy
   9B7D 18 DE 65      [ 5] 3323         ldy     (0x0065)
   9B80 18 A6 00      [ 5] 3324         ldaa    0,Y     
   9B83 81 FF         [ 2] 3325         cmpa    #0xFF
   9B85 27 14         [ 3] 3326         beq     L9B8B  
   9B87 91 70         [ 3] 3327         cmpa    OFFCNT1
   9B89 25 0D         [ 3] 3328         bcs     L9B88  
   9B8B 18 08         [ 4] 3329         iny
   9B8D 18 A6 00      [ 5] 3330         ldaa    0,Y     
   9B90 B7 10 80      [ 4] 3331         staa    (0x1080)        ; do some stuff to board 1
   9B93 18 08         [ 4] 3332         iny
   9B95 18 DF 65      [ 5] 3333         sty     (0x0065)
   9B98                    3334 L9B88:
   9B98 18 38         [ 6] 3335         puly
   9B9A 39            [ 5] 3336         rts
   9B9B                    3337 L9B8B:
   9B9B 18 CE B3 28   [ 4] 3338         ldy     #LB2EB
   9B9F 18 DF 65      [ 5] 3339         sty     (0x0065)
   9BA2 86 FA         [ 2] 3340         ldaa    #0xFA
   9BA4 97 70         [ 3] 3341         staa    OFFCNT1
   9BA6 7E 9B 98      [ 3] 3342         jmp     L9B88
                           3343 
                           3344 ; bit 1 routine
   9BA9                    3345 L9B99:
   9BA9 18 3C         [ 5] 3346         pshy
   9BAB 18 DE 67      [ 5] 3347         ldy     (0x0067)
   9BAE 18 A6 00      [ 5] 3348         ldaa    0,Y     
   9BB1 81 FF         [ 2] 3349         cmpa    #0xFF
   9BB3 27 14         [ 3] 3350         beq     L9BB9  
   9BB5 91 71         [ 3] 3351         cmpa    OFFCNT2
   9BB7 25 0D         [ 3] 3352         bcs     L9BB6  
   9BB9 18 08         [ 4] 3353         iny
   9BBB 18 A6 00      [ 5] 3354         ldaa    0,Y     
   9BBE B7 10 84      [ 4] 3355         staa    (0x1084)        ; do some stuff to board 2
   9BC1 18 08         [ 4] 3356         iny
   9BC3 18 DF 67      [ 5] 3357         sty     (0x0067)
   9BC6                    3358 L9BB6:
   9BC6 18 38         [ 6] 3359         puly
   9BC8 39            [ 5] 3360         rts
   9BC9                    3361 L9BB9:
   9BC9 18 CE B3 FA   [ 4] 3362         ldy     #LB3BD
   9BCD 18 DF 67      [ 5] 3363         sty     (0x0067)
   9BD0 86 E6         [ 2] 3364         ldaa    #0xE6
   9BD2 97 71         [ 3] 3365         staa    OFFCNT2
   9BD4 7E 9B C6      [ 3] 3366         jmp     L9BB6
                           3367 
                           3368 ; bit 2 routine
   9BD7                    3369 L9BC7:
   9BD7 18 3C         [ 5] 3370         pshy
   9BD9 18 DE 69      [ 5] 3371         ldy     (0x0069)
   9BDC 18 A6 00      [ 5] 3372         ldaa    0,Y     
   9BDF 81 FF         [ 2] 3373         cmpa    #0xFF
   9BE1 27 14         [ 3] 3374         beq     L9BE7  
   9BE3 91 72         [ 3] 3375         cmpa    OFFCNT3
   9BE5 25 0D         [ 3] 3376         bcs     L9BE4  
   9BE7 18 08         [ 4] 3377         iny
   9BE9 18 A6 00      [ 5] 3378         ldaa    0,Y     
   9BEC B7 10 88      [ 4] 3379         staa    (0x1088)        ; do some stuff to board 3
   9BEF 18 08         [ 4] 3380         iny
   9BF1 18 DF 69      [ 5] 3381         sty     (0x0069)
   9BF4                    3382 L9BE4:
   9BF4 18 38         [ 6] 3383         puly
   9BF6 39            [ 5] 3384         rts
   9BF7                    3385 L9BE7:
   9BF7 18 CE B5 6E   [ 4] 3386         ldy     #LB531
   9BFB 18 DF 69      [ 5] 3387         sty     (0x0069)
   9BFE 86 D2         [ 2] 3388         ldaa    #0xD2
   9C00 97 72         [ 3] 3389         staa    OFFCNT3
   9C02 7E 9B F4      [ 3] 3390         jmp     L9BE4
                           3391 
                           3392 ; bit 3 routine
   9C05                    3393 L9BF5:
   9C05 18 3C         [ 5] 3394         pshy
   9C07 18 DE 6B      [ 5] 3395         ldy     (0x006B)
   9C0A 18 A6 00      [ 5] 3396         ldaa    0,Y     
   9C0D 81 FF         [ 2] 3397         cmpa    #0xFF
   9C0F 27 14         [ 3] 3398         beq     L9C15  
   9C11 91 73         [ 3] 3399         cmpa    OFFCNT4
   9C13 25 0D         [ 3] 3400         bcs     L9C12  
   9C15 18 08         [ 4] 3401         iny
   9C17 18 A6 00      [ 5] 3402         ldaa    0,Y     
   9C1A B7 10 8C      [ 4] 3403         staa    (0x108C)        ; do some stuff to board 4
   9C1D 18 08         [ 4] 3404         iny
   9C1F 18 DF 6B      [ 5] 3405         sty     (0x006B)
   9C22                    3406 L9C12:
   9C22 18 38         [ 6] 3407         puly
   9C24 39            [ 5] 3408         rts
   9C25                    3409 L9C15:
   9C25 18 CE B4 B2   [ 4] 3410         ldy     #LB475
   9C29 18 DF 6B      [ 5] 3411         sty     (0x006B)
   9C2C 86 BE         [ 2] 3412         ldaa    #0xBE
   9C2E 97 73         [ 3] 3413         staa    OFFCNT4
   9C30 7E 9C 22      [ 3] 3414         jmp     L9C12
                           3415 
                           3416 ; bit 4 routine
   9C33                    3417 L9C23:
   9C33 18 3C         [ 5] 3418         pshy
   9C35 18 DE 6D      [ 5] 3419         ldy     (0x006D)
   9C38 18 A6 00      [ 5] 3420         ldaa    0,Y     
   9C3B 81 FF         [ 2] 3421         cmpa    #0xFF
   9C3D 27 14         [ 3] 3422         beq     L9C43  
   9C3F 91 74         [ 3] 3423         cmpa    OFFCNT5
   9C41 25 0D         [ 3] 3424         bcs     L9C40  
   9C43 18 08         [ 4] 3425         iny
   9C45 18 A6 00      [ 5] 3426         ldaa    0,Y     
   9C48 B7 10 90      [ 4] 3427         staa    (0x1090)        ; do some stuff to board 5
   9C4B 18 08         [ 4] 3428         iny
   9C4D 18 DF 6D      [ 5] 3429         sty     (0x006D)
   9C50                    3430 L9C40:
   9C50 18 38         [ 6] 3431         puly
   9C52 39            [ 5] 3432         rts
   9C53                    3433 L9C43:
   9C53 18 CE B6 00   [ 4] 3434         ldy     #LB5C3
   9C57 18 DF 6D      [ 5] 3435         sty     (0x006D)
   9C5A 86 AA         [ 2] 3436         ldaa    #0xAA
   9C5C 97 74         [ 3] 3437         staa    OFFCNT5
   9C5E 7E 9C 50      [ 3] 3438         jmp     L9C40
                           3439 
                           3440 ; Reset offset counters to initial values
   9C61                    3441 L9C51:
   9C61 86 FA         [ 2] 3442         ldaa    #0xFA
   9C63 97 70         [ 3] 3443         staa    OFFCNT1
   9C65 86 E6         [ 2] 3444         ldaa    #0xE6
   9C67 97 71         [ 3] 3445         staa    OFFCNT2
   9C69 86 D2         [ 2] 3446         ldaa    #0xD2
   9C6B 97 72         [ 3] 3447         staa    OFFCNT3
   9C6D 86 BE         [ 2] 3448         ldaa    #0xBE
   9C6F 97 73         [ 3] 3449         staa    OFFCNT4
   9C71 86 AA         [ 2] 3450         ldaa    #0xAA
   9C73 97 74         [ 3] 3451         staa    OFFCNT5
                           3452 
                           3453         ; int random movement table pointers
   9C75 18 CE B3 28   [ 4] 3454         ldy     #LB2EB
   9C79 18 DF 65      [ 5] 3455         sty     (0x0065)
   9C7C 18 CE B3 FA   [ 4] 3456         ldy     #LB3BD
   9C80 18 DF 67      [ 5] 3457         sty     (0x0067)
   9C83 18 CE B5 6E   [ 4] 3458         ldy     #LB531
   9C87 18 DF 69      [ 5] 3459         sty     (0x0069)
   9C8A 18 CE B4 B2   [ 4] 3460         ldy     #LB475
   9C8E 18 DF 6B      [ 5] 3461         sty     (0x006B)
   9C91 18 CE B6 00   [ 4] 3462         ldy     #LB5C3
   9C95 18 DF 6D      [ 5] 3463         sty     (0x006D)
                           3464 
                           3465         ; clear board 8
   9C98 7F 10 9C      [ 6] 3466         clr     (0x109C)
   9C9B 7F 10 9E      [ 6] 3467         clr     (0x109E)
                           3468 
                           3469         ; if bit 5 of 0401 is set, turn on 3 bits on board 8
   9C9E B6 04 01      [ 4] 3470         ldaa    RNDENA1
   9CA1 84 20         [ 2] 3471         anda    #0x20
   9CA3 27 08         [ 3] 3472         beq     L9C9D
   9CA5 B6 10 9C      [ 4] 3473         ldaa    (0x109C)
   9CA8 8A 19         [ 2] 3474         oraa    #0x19
   9CAA B7 10 9C      [ 4] 3475         staa    (0x109C)
                           3476         ; if bit 6 of 0401 is set, turn on 3 bits on board 8
   9CAD                    3477 L9C9D:
   9CAD B6 04 01      [ 4] 3478         ldaa    RNDENA1
   9CB0 84 40         [ 2] 3479         anda    #0x40
   9CB2 27 10         [ 3] 3480         beq     L9CB4  
   9CB4 B6 10 9C      [ 4] 3481         ldaa    (0x109C)
   9CB7 8A 44         [ 2] 3482         oraa    #0x44
   9CB9 B7 10 9C      [ 4] 3483         staa    (0x109C)
   9CBC B6 10 9E      [ 4] 3484         ldaa    (0x109E)
   9CBF 8A 40         [ 2] 3485         oraa    #0x40
   9CC1 B7 10 9E      [ 4] 3486         staa    (0x109E)
                           3487         ; if bit 7 of 0401 is set, turn on 3 bits on board 8
   9CC4                    3488 L9CB4:
   9CC4 B6 04 01      [ 4] 3489         ldaa    RNDENA1
   9CC7 84 80         [ 2] 3490         anda    #0x80
   9CC9 27 08         [ 3] 3491         beq     L9CC3  
   9CCB B6 10 9C      [ 4] 3492         ldaa    (0x109C)
   9CCE 8A A2         [ 2] 3493         oraa    #0xA2
   9CD0 B7 10 9C      [ 4] 3494         staa    (0x109C)
                           3495 
   9CD3                    3496 L9CC3:
                           3497         ; if bit 0 of 042B is set, turn on 1 bit on board 7
   9CD3 B6 04 2B      [ 4] 3498         ldaa    RNDENA2
   9CD6 84 01         [ 2] 3499         anda    #0x01
   9CD8 27 08         [ 3] 3500         beq     L9CD2  
   9CDA B6 10 9A      [ 4] 3501         ldaa    (0x109A)
   9CDD 8A 80         [ 2] 3502         oraa    #0x80
   9CDF B7 10 9A      [ 4] 3503         staa    (0x109A)
   9CE2                    3504 L9CD2:
                           3505         ; if bit 1 of 042B is set, turn on 1 bit on board 8
   9CE2 B6 04 2B      [ 4] 3506         ldaa    RNDENA2
   9CE5 84 02         [ 2] 3507         anda    #0x02
   9CE7 27 08         [ 3] 3508         beq     L9CE1  
   9CE9 B6 10 9E      [ 4] 3509         ldaa    (0x109E)
   9CEC 8A 04         [ 2] 3510         oraa    #0x04
   9CEE B7 10 9E      [ 4] 3511         staa    (0x109E)
   9CF1                    3512 L9CE1:
                           3513         ; if bit 2 of 042B is set, turn on 1 bit on board 8
   9CF1 B6 04 2B      [ 4] 3514         ldaa    RNDENA2
   9CF4 84 04         [ 2] 3515         anda    #0x04
   9CF6 27 08         [ 3] 3516         beq     L9CF0  
   9CF8 B6 10 9E      [ 4] 3517         ldaa    (0x109E)
   9CFB 8A 08         [ 2] 3518         oraa    #0x08
   9CFD B7 10 9E      [ 4] 3519         staa    (0x109E)
   9D00                    3520 L9CF0:
   9D00 39            [ 5] 3521         rts
                           3522 
                           3523 ; Display Credits
   9D01                    3524 L9CF1:
   9D01 BD 8D F4      [ 6] 3525         jsr     LCDMSG1 
   9D04 20 20 20 50 72 6F  3526         .ascis  '   Program by   '
        67 72 61 6D 20 62
        79 20 20 A0
   9D14 BD 8D ED      [ 6] 3527         jsr     LCDMSG2 
   9D17 44 61 76 69 64 20  3528         .ascis  'David  Philipsen'
        20 50 68 69 6C 69
        70 73 65 EE
   9D27 39            [ 5] 3529         rts
                           3530 
   9D28                    3531 L9D28N:
   9D28 BD 8D F4      [ 6] 3532         jsr     LCDMSG1                 ; NEW
   9D2B 50 72 65 73 73 20  3533         .ascis  'Press Enter for '      ; NEW
        45 6E 74 65 72 20
        66 6F 72 A0
   9D3B BD 8D ED      [ 6] 3534         jsr     LCDMSG2                 ; NEW
   9D3E 44 69 61 67 6E 6F  3535         .ascis  'Diagnostics     '      ; NEW
        73 74 69 63 73 20
        20 20 20 A0
   9D4E 39            [ 5] 3536         rts                             ; NEW
                           3537 
                           3538 ; NEW - the 1.6 showtape check is replaced by a stub that always
                           3539 ;       reports a valid tape (carry clear) and sets (0x00B8) = 1, since
                           3540 ;       DVD media does not carry the SVHS tape type and code bytes
   9D4F                    3541 L9D18:
   9D4F 0C            [ 2] 3542         clc                             ; NEW
   9D50 C6 01         [ 2] 3543         ldab    #0x01                   ; NEW
   9D52 D7 B8         [ 3] 3544         stab    (0x00B8)                ; NEW
   9D54 39            [ 5] 3545         rts                             ; NEW
                           3546 
                           3547 ; ---- unreachable in 1.7: rest of the SVHS showtape check, not needed for DVD ----
                           3548 ; It waited 30 secs for a tape type command (A,K,O,P,L,R -> 0x0298),
                           3549 ; read 3 code bytes into 0x0299-0x029B and validated them with L9DF5
   9D55 97 49         [ 3] 3550         staa    SYNCCMD
   9D57 7F 00 B8      [ 6] 3551         clr     (0x00B8)
   9D5A BD 8D 13      [ 6] 3552         jsr     L8D03
   9D5D 86 2A         [ 2] 3553         ldaa    #0x2A           ;'*'
   9D5F C6 28         [ 2] 3554         ldab    #0x28
   9D61 BD 8D C5      [ 6] 3555         jsr     L8DB5           ; display char here on LCD display
   9D64 CC 0B B8      [ 3] 3556         ldd     #0x0BB8         ; start 30 second timer?
   9D67 DD 1B         [ 4] 3557         std     CDTIMR1
   9D69                    3558 L9D2C:
   9D69 BD 9B 29      [ 6] 3559         jsr     L9B19           ; do the random motions if enabled
   9D6C 96 49         [ 3] 3560         ldaa    SYNCCMD
   9D6E 81 41         [ 2] 3561         cmpa    #0x41
   9D70 27 04         [ 3] 3562         beq     L9D39  
   9D72 81 4B         [ 2] 3563         cmpa    #0x4B
   9D74 26 04         [ 3] 3564         bne     L9D3D  
   9D76                    3565 L9D39:
   9D76 C6 01         [ 2] 3566         ldab    #0x01
   9D78 D7 B8         [ 3] 3567         stab    (0x00B8)
   9D7A                    3568 L9D3D:
   9D7A 81 41         [ 2] 3569         cmpa    #0x41
   9D7C 27 04         [ 3] 3570         beq     L9D45  
   9D7E 81 4F         [ 2] 3571         cmpa    #0x4F
   9D80 26 07         [ 3] 3572         bne     L9D4C  
   9D82                    3573 L9D45:
   9D82 86 01         [ 2] 3574         ldaa    #0x01
   9D84 B7 02 98      [ 4] 3575         staa    (0x0298)
   9D87 20 32         [ 3] 3576         bra     L9D7E  
   9D89                    3577 L9D4C:
   9D89 81 4B         [ 2] 3578         cmpa    #0x4B
   9D8B 27 04         [ 3] 3579         beq     L9D54  
   9D8D 81 50         [ 2] 3580         cmpa    #0x50
   9D8F 26 07         [ 3] 3581         bne     L9D5B  
   9D91                    3582 L9D54:
   9D91 86 02         [ 2] 3583         ldaa    #0x02
   9D93 B7 02 98      [ 4] 3584         staa    (0x0298)
   9D96 20 23         [ 3] 3585         bra     L9D7E  
   9D98                    3586 L9D5B:
   9D98 81 4C         [ 2] 3587         cmpa    #0x4C
   9D9A 26 07         [ 3] 3588         bne     L9D66  
   9D9C 86 03         [ 2] 3589         ldaa    #0x03
   9D9E B7 02 98      [ 4] 3590         staa    (0x0298)
   9DA1 20 18         [ 3] 3591         bra     L9D7E  
   9DA3                    3592 L9D66:
   9DA3 81 52         [ 2] 3593         cmpa    #0x52
   9DA5 26 07         [ 3] 3594         bne     L9D71  
   9DA7 86 04         [ 2] 3595         ldaa    #0x04
   9DA9 B7 02 98      [ 4] 3596         staa    (0x0298)
   9DAC 20 0D         [ 3] 3597         bra     L9D7E  
   9DAE                    3598 L9D71:
   9DAE DC 1B         [ 4] 3599         ldd     CDTIMR1
   9DB0 26 B7         [ 3] 3600         bne     L9D2C  
   9DB2 86 23         [ 2] 3601         ldaa    #0x23           ;'#'
   9DB4 C6 29         [ 2] 3602         ldab    #0x29
   9DB6 BD 8D C5      [ 6] 3603         jsr     L8DB5           ; display char here on LCD display
   9DB9 20 6C         [ 3] 3604         bra     L9DEA  
   9DBB                    3605 L9D7E:
   9DBB 7F 00 49      [ 6] 3606         clr     SYNCCMD
   9DBE 86 2A         [ 2] 3607         ldaa    #0x2A           ;'*'
   9DC0 C6 29         [ 2] 3608         ldab    #0x29
   9DC2 BD 8D C5      [ 6] 3609         jsr     L8DB5           ; display char here on LCD display
   9DC5 7F 00 4A      [ 6] 3610         clr     SYNCBYTE
   9DC8 CE 02 99      [ 3] 3611         ldx     #0x0299
   9DCB                    3612 L9D8E:
   9DCB BD 9B 29      [ 6] 3613         jsr     L9B19           ; do the random motions if enabled
   9DCE 96 4A         [ 3] 3614         ldaa    SYNCBYTE
   9DD0 27 F9         [ 3] 3615         beq     L9D8E  
   9DD2 7F 00 4A      [ 6] 3616         clr     SYNCBYTE
   9DD5 84 3F         [ 2] 3617         anda    #0x3F
   9DD7 A7 00         [ 4] 3618         staa    0,X     
   9DD9 08            [ 3] 3619         inx
   9DDA 8C 02 9C      [ 4] 3620         cpx     #0x029C
   9DDD 26 EC         [ 3] 3621         bne     L9D8E  
   9DDF BD 9E 32      [ 6] 3622         jsr     L9DF5
   9DE2 24 09         [ 3] 3623         bcc     L9DB0  
   9DE4 86 23         [ 2] 3624         ldaa    #0x23           ;'#'
   9DE6 C6 2A         [ 2] 3625         ldab    #0x2A
   9DE8 BD 8D C5      [ 6] 3626         jsr     L8DB5           ; display char here on LCD display
   9DEB 20 3A         [ 3] 3627         bra     L9DEA  
   9DED                    3628 L9DB0:
   9DED 86 2A         [ 2] 3629         ldaa    #0x2A           ;'*'
   9DEF C6 2A         [ 2] 3630         ldab    #0x2A
   9DF1 BD 8D C5      [ 6] 3631         jsr     L8DB5           ; display char here on LCD display
   9DF4 B6 02 99      [ 4] 3632         ldaa    (0x0299)
   9DF7 81 39         [ 2] 3633         cmpa    #0x39
   9DF9 26 15         [ 3] 3634         bne     L9DD3  
                           3635 
   9DFB BD 8D ED      [ 6] 3636         jsr     LCDMSG2 
   9DFE 47 65 6E 65 72 69  3637         .ascis  'Generic Showtape'
        63 20 53 68 6F 77
        74 61 70 E5
                           3638 
   9E0E 0C            [ 2] 3639         clc
   9E0F 39            [ 5] 3640         rts
                           3641 
   9E10                    3642 L9DD3:
   9E10 B6 02 98      [ 4] 3643         ldaa    (0x0298)
   9E13 81 03         [ 2] 3644         cmpa    #0x03
   9E15 27 0E         [ 3] 3645         beq     L9DE8  
   9E17 81 04         [ 2] 3646         cmpa    #0x04
   9E19 27 0A         [ 3] 3647         beq     L9DE8  
   9E1B 96 76         [ 3] 3648         ldaa    (0x0076)
   9E1D 26 06         [ 3] 3649         bne     L9DE8  
   9E1F BD 9E B0      [ 6] 3650         jsr     L9E73
   9E22 BD 9F 09      [ 6] 3651         jsr     L9ECC
   9E25                    3652 L9DE8:
   9E25 0C            [ 2] 3653         clc
   9E26 39            [ 5] 3654         rts
                           3655 
   9E27                    3656 L9DEA:
   9E27 FC 04 20      [ 5] 3657         ldd     (0x0420)
   9E2A C3 00 01      [ 4] 3658         addd    #0x0001
   9E2D FD 04 20      [ 5] 3659         std     (0x0420)
   9E30 0D            [ 2] 3660         sec
   9E31 39            [ 5] 3661         rts
                           3662 
   9E32                    3663 L9DF5:
   9E32 B6 02 99      [ 4] 3664         ldaa    (0x0299)
   9E35 81 39         [ 2] 3665         cmpa    #0x39
   9E37 27 6C         [ 3] 3666         beq     L9E68  
   9E39 CE 00 A8      [ 3] 3667         ldx     #0x00A8
   9E3C                    3668 L9DFF:
   9E3C BD 9B 29      [ 6] 3669         jsr     L9B19           ; do the random motions if enabled
   9E3F 96 4A         [ 3] 3670         ldaa    SYNCBYTE
   9E41 27 F9         [ 3] 3671         beq     L9DFF  
   9E43 7F 00 4A      [ 6] 3672         clr     SYNCBYTE
   9E46 A7 00         [ 4] 3673         staa    0,X     
   9E48 08            [ 3] 3674         inx
   9E49 8C 00 AA      [ 4] 3675         cpx     #0x00AA
   9E4C 26 EE         [ 3] 3676         bne     L9DFF  
   9E4E BD 9F 37      [ 6] 3677         jsr     L9EFA
   9E51 CE 02 99      [ 3] 3678         ldx     #0x0299
   9E54 7F 00 13      [ 6] 3679         clr     TEMP2
   9E57                    3680 L9E1A:
   9E57 A6 00         [ 4] 3681         ldaa    0,X     
   9E59 9B 13         [ 3] 3682         adda    TEMP2
   9E5B 97 13         [ 3] 3683         staa    TEMP2
   9E5D 08            [ 3] 3684         inx
   9E5E 8C 02 9C      [ 4] 3685         cpx     #0x029C
   9E61 26 F4         [ 3] 3686         bne     L9E1A  
   9E63 91 A8         [ 3] 3687         cmpa    (0x00A8)
   9E65 26 47         [ 3] 3688         bne     L9E71  
   9E67 CE 04 02      [ 3] 3689         ldx     #0x0402
   9E6A B6 02 98      [ 4] 3690         ldaa    (0x0298)
   9E6D 81 02         [ 2] 3691         cmpa    #0x02
   9E6F 26 03         [ 3] 3692         bne     L9E37  
   9E71 CE 04 05      [ 3] 3693         ldx     #0x0405
   9E74                    3694 L9E37:
   9E74 3C            [ 4] 3695         pshx
   9E75 BD AB 93      [ 6] 3696         jsr     LAB56
   9E78 38            [ 5] 3697         pulx
   9E79 25 07         [ 3] 3698         bcs     L9E45  
   9E7B 86 03         [ 2] 3699         ldaa    #0x03
   9E7D B7 02 98      [ 4] 3700         staa    (0x0298)
   9E80 20 23         [ 3] 3701         bra     L9E68  
   9E82                    3702 L9E45:
   9E82 B6 02 99      [ 4] 3703         ldaa    (0x0299)
   9E85 A1 00         [ 4] 3704         cmpa    0,X     
   9E87 25 1E         [ 3] 3705         bcs     L9E6A  
   9E89 27 02         [ 3] 3706         beq     L9E50  
   9E8B 24 18         [ 3] 3707         bcc     L9E68  
   9E8D                    3708 L9E50:
   9E8D 08            [ 3] 3709         inx
   9E8E B6 02 9A      [ 4] 3710         ldaa    (0x029A)
   9E91 A1 00         [ 4] 3711         cmpa    0,X     
   9E93 25 12         [ 3] 3712         bcs     L9E6A  
   9E95 27 02         [ 3] 3713         beq     L9E5C  
   9E97 24 0C         [ 3] 3714         bcc     L9E68  
   9E99                    3715 L9E5C:
   9E99 08            [ 3] 3716         inx
   9E9A B6 02 9B      [ 4] 3717         ldaa    (0x029B)
   9E9D A1 00         [ 4] 3718         cmpa    0,X     
   9E9F 25 06         [ 3] 3719         bcs     L9E6A  
   9EA1 27 02         [ 3] 3720         beq     L9E68  
   9EA3 24 00         [ 3] 3721         bcc     L9E68  
   9EA5                    3722 L9E68:
   9EA5 0C            [ 2] 3723         clc
   9EA6 39            [ 5] 3724         rts
                           3725 
   9EA7                    3726 L9E6A:
   9EA7 B6 02 98      [ 4] 3727         ldaa    (0x0298)
   9EAA 81 03         [ 2] 3728         cmpa    #0x03
   9EAC 27 F7         [ 3] 3729         beq     L9E68  
   9EAE                    3730 L9E71:
   9EAE 0D            [ 2] 3731         sec
   9EAF 39            [ 5] 3732         rts
                           3733 
   9EB0                    3734 L9E73:
   9EB0 CE 04 02      [ 3] 3735         ldx     #0x0402
   9EB3 B6 02 98      [ 4] 3736         ldaa    (0x0298)
   9EB6 81 02         [ 2] 3737         cmpa    #0x02
   9EB8 26 03         [ 3] 3738         bne     L9E80  
   9EBA CE 04 05      [ 3] 3739         ldx     #0x0405
   9EBD                    3740 L9E80:
   9EBD B6 02 99      [ 4] 3741         ldaa    (0x0299)
   9EC0 A7 00         [ 4] 3742         staa    0,X     
   9EC2 08            [ 3] 3743         inx
   9EC3 B6 02 9A      [ 4] 3744         ldaa    (0x029A)
   9EC6 A7 00         [ 4] 3745         staa    0,X     
   9EC8 08            [ 3] 3746         inx
   9EC9 B6 02 9B      [ 4] 3747         ldaa    (0x029B)
   9ECC A7 00         [ 4] 3748         staa    0,X     
   9ECE 39            [ 5] 3749         rts
                           3750 ; ---- end of unreachable code ----
                           3751 
                           3752 ; reset R counts
   9ECF                    3753 L9E92:
   9ECF 86 30         [ 2] 3754         ldaa    #0x30        
   9ED1 B7 04 02      [ 4] 3755         staa    (0x0402)
   9ED4 B7 04 03      [ 4] 3756         staa    (0x0403)
   9ED7 B7 04 04      [ 4] 3757         staa    (0x0404)
                           3758 
   9EDA BD 8D ED      [ 6] 3759         jsr     LCDMSG2 
   9EDD 52 65 67 20 23 20  3760         .ascis  'Reg # cleared!'
        63 6C 65 61 72 65
        64 A1
                           3761 
   9EEB 39            [ 5] 3762         rts
                           3763 
                           3764 ; reset L counts
   9EEC                    3765 L9EAF:
   9EEC 86 30         [ 2] 3766         ldaa    #0x30
   9EEE B7 04 05      [ 4] 3767         staa    (0x0405)
   9EF1 B7 04 06      [ 4] 3768         staa    (0x0406)
   9EF4 B7 04 07      [ 4] 3769         staa    (0x0407)
                           3770 
   9EF7 BD 8D ED      [ 6] 3771         jsr     LCDMSG2 
   9EFA 4C 69 76 20 23 20  3772         .ascis  'Liv # cleared!'
        63 6C 65 61 72 65
        64 A1
                           3773 
   9F08 39            [ 5] 3774         rts
                           3775 
                           3776 ; display R and L counts?
   9F09                    3777 L9ECC:
   9F09 86 52         [ 2] 3778         ldaa    #0x52           ;'R'
   9F0B C6 2B         [ 2] 3779         ldab    #0x2B
   9F0D BD 8D C5      [ 6] 3780         jsr     L8DB5           ; display char here on LCD display
   9F10 86 4C         [ 2] 3781         ldaa    #0x4C           ;'L'
   9F12 C6 32         [ 2] 3782         ldab    #0x32
   9F14 BD 8D C5      [ 6] 3783         jsr     L8DB5           ; display char here on LCD display
   9F17 CE 04 02      [ 3] 3784         ldx     #0x0402
   9F1A C6 2C         [ 2] 3785         ldab    #0x2C
   9F1C                    3786 L9EDF:
   9F1C A6 00         [ 4] 3787         ldaa    0,X     
   9F1E BD 8D C5      [ 6] 3788         jsr     L8DB5           ; display 3 chars here on LCD display
   9F21 5C            [ 2] 3789         incb
   9F22 08            [ 3] 3790         inx
   9F23 8C 04 05      [ 4] 3791         cpx     #0x0405
   9F26 26 F4         [ 3] 3792         bne     L9EDF  
   9F28 C6 33         [ 2] 3793         ldab    #0x33
   9F2A                    3794 L9EED:
   9F2A A6 00         [ 4] 3795         ldaa    0,X     
   9F2C BD 8D C5      [ 6] 3796         jsr     L8DB5           ; display 3 chars here on LCD display
   9F2F 5C            [ 2] 3797         incb
   9F30 08            [ 3] 3798         inx
   9F31 8C 04 08      [ 4] 3799         cpx     #0x0408
   9F34 26 F4         [ 3] 3800         bne     L9EED  
   9F36 39            [ 5] 3801         rts
                           3802 
                           3803 ; ---- unreachable in 1.7: only called by the SVHS showtape check ----
   9F37                    3804 L9EFA:
   9F37 96 A8         [ 3] 3805         ldaa    (0x00A8)
   9F39 BD 9F 4C      [ 6] 3806         jsr     L9F0F
   9F3C 48            [ 2] 3807         asla
   9F3D 48            [ 2] 3808         asla
   9F3E 48            [ 2] 3809         asla
   9F3F 48            [ 2] 3810         asla
   9F40 97 13         [ 3] 3811         staa    TEMP2
   9F42 96 A9         [ 3] 3812         ldaa    (0x00A9)
   9F44 BD 9F 4C      [ 6] 3813         jsr     L9F0F
   9F47 9B 13         [ 3] 3814         adda    TEMP2
   9F49 97 A8         [ 3] 3815         staa    (0x00A8)
   9F4B 39            [ 5] 3816         rts
                           3817 
   9F4C                    3818 L9F0F:
   9F4C 81 2F         [ 2] 3819         cmpa    #0x2F
   9F4E 24 02         [ 3] 3820         bcc     L9F15  
   9F50 86 30         [ 2] 3821         ldaa    #0x30
   9F52                    3822 L9F15:
   9F52 81 3A         [ 2] 3823         cmpa    #0x3A
   9F54 25 02         [ 3] 3824         bcs     L9F1B  
   9F56 80 07         [ 2] 3825         suba    #0x07
   9F58                    3826 L9F1B:
   9F58 80 30         [ 2] 3827         suba    #0x30
   9F5A 39            [ 5] 3828         rts
                           3829 ; ---- end of unreachable code ----
                           3830 
                           3831 ; different behavior based on serial number
   9F5B                    3832 L9F1E:
   9F5B FC 02 9C      [ 5] 3833         ldd     (0x029C)
   9F5E 1A 83 00 01   [ 5] 3834         cpd     #0x0001         ; if 1, password bypass
   9F62 27 0C         [ 3] 3835         beq     L9F33           ;
   9F64 1A 83 03 E8   [ 5] 3836         cpd     #0x03E8         ; 1000
   9F68 25 20         [ 3] 3837         bcs     L9F4D           ; if > 1000, code
   9F6A 1A 83 04 4B   [ 5] 3838         cpd     #0x044B         ; 1099
   9F6E 22 1A         [ 3] 3839         bhi     L9F4D           ; if < 1099, code
                           3840                                 ; else 1 < x < 1000, bypass
                           3841 
   9F70                    3842 L9F33:
   9F70 BD 8D F4      [ 6] 3843         jsr     LCDMSG1 
   9F73 50 61 73 73 77 6F  3844         .ascis  'Password bypass '
        72 64 20 62 79 70
        61 73 73 A0
                           3845 
   9F83 C6 04         [ 2] 3846         ldab    #0x04
   9F85 BD 8C 40      [ 6] 3847         jsr     DLYSECSBY2      ; delay 2 sec
   9F88 0C            [ 2] 3848         clc
   9F89 39            [ 5] 3849         rts
                           3850 
   9F8A                    3851 L9F4D:
   9F8A BD 8D 02      [ 6] 3852         jsr     L8CF2
   9F8D BD 8D 13      [ 6] 3853         jsr     L8D03
                           3854 
   9F90 BD 8D F4      [ 6] 3855         jsr     LCDMSG1 
   9F93 43 6F 64 65 BA     3856         .ascis  'Code:'
                           3857 
                           3858 ; Generate a random 5-digit code in 0x0290-0x0294, and display to user
                           3859 
   9F98 CE 02 90      [ 3] 3860         ldx     #0x0290
   9F9B 7F 00 16      [ 6] 3861         clr     TEMP4           ; 0x00
   9F9E                    3862 L9F61:
   9F9E 86 41         [ 2] 3863         ldaa    #0x41           ; 'A'
   9FA0                    3864 L9F63:
   9FA0 97 15         [ 3] 3865         staa    TEMP3           ; 0x41
   9FA2 BD 8E A5      [ 6] 3866         jsr     L8E95           ; read SCD keys
   9FA5 81 0D         [ 2] 3867         cmpa    #0x0D
   9FA7 26 11         [ 3] 3868         bne     L9F7D
   9FA9 96 15         [ 3] 3869         ldaa    TEMP3
   9FAB A7 00         [ 4] 3870         staa    0,X     
   9FAD 08            [ 3] 3871         inx
   9FAE BD 8C A8      [ 6] 3872         jsr     L8C98
   9FB1 96 16         [ 3] 3873         ldaa    TEMP4
   9FB3 4C            [ 2] 3874         inca
   9FB4 97 16         [ 3] 3875         staa    TEMP4
   9FB6 81 05         [ 2] 3876         cmpa    #0x05
   9FB8 27 09         [ 3] 3877         beq     L9F86  
   9FBA                    3878 L9F7D:
   9FBA 96 15         [ 3] 3879         ldaa    TEMP3
   9FBC 4C            [ 2] 3880         inca
   9FBD 81 5B         [ 2] 3881         cmpa    #0x5B           ; '['
   9FBF 27 DD         [ 3] 3882         beq     L9F61  
   9FC1 20 DD         [ 3] 3883         bra     L9F63  
                           3884 
                           3885 ; Let the user type in a corresponding password to the code
   9FC3                    3886 L9F86:
   9FC3 BD 8D ED      [ 6] 3887         jsr     LCDMSG2 
   9FC6 50 73 77 64 BA     3888         .ascis  'Pswd:'
                           3889 
   9FCB CE 02 88      [ 3] 3890         ldx     #0x0288
   9FCE 86 41         [ 2] 3891         ldaa    #0x41           ; 'A'
   9FD0 97 16         [ 3] 3892         staa    TEMP4
   9FD2 86 C5         [ 2] 3893         ldaa    #0xC5           ; 
   9FD4 97 15         [ 3] 3894         staa    TEMP3
   9FD6                    3895 L9F99:
   9FD6 96 15         [ 3] 3896         ldaa    TEMP3
   9FD8 BD 8C 96      [ 6] 3897         jsr     L8C86           ; write byte to LCD
   9FDB 96 16         [ 3] 3898         ldaa    TEMP4
   9FDD BD 8C A8      [ 6] 3899         jsr     L8C98
   9FE0                    3900 L9FA3:
   9FE0 BD 8E A5      [ 6] 3901         jsr     L8E95
   9FE3 27 FB         [ 3] 3902         beq     L9FA3  
   9FE5 81 0D         [ 2] 3903         cmpa    #0x0D
   9FE7 26 10         [ 3] 3904         bne     L9FBC  
   9FE9 96 16         [ 3] 3905         ldaa    TEMP4
   9FEB A7 00         [ 4] 3906         staa    0,X     
   9FED 08            [ 3] 3907         inx
   9FEE 96 15         [ 3] 3908         ldaa    TEMP3
   9FF0 4C            [ 2] 3909         inca
   9FF1 97 15         [ 3] 3910         staa    TEMP3
   9FF3 81 CA         [ 2] 3911         cmpa    #0xCA
   9FF5 27 28         [ 3] 3912         beq     L9FE2  
   9FF7 20 DD         [ 3] 3913         bra     L9F99  
   9FF9                    3914 L9FBC:
   9FF9 81 01         [ 2] 3915         cmpa    #0x01
   9FFB 26 0F         [ 3] 3916         bne     L9FCF  
   9FFD 96 16         [ 3] 3917         ldaa    TEMP4
   9FFF 4C            [ 2] 3918         inca
   A000 97 16         [ 3] 3919         staa    TEMP4
   A002 81 5B         [ 2] 3920         cmpa    #0x5B
   A004 26 D0         [ 3] 3921         bne     L9F99  
   A006 86 41         [ 2] 3922         ldaa    #0x41
   A008 97 16         [ 3] 3923         staa    TEMP4
   A00A 20 CA         [ 3] 3924         bra     L9F99  
   A00C                    3925 L9FCF:
   A00C 81 02         [ 2] 3926         cmpa    #0x02
   A00E 26 D0         [ 3] 3927         bne     L9FA3  
   A010 96 16         [ 3] 3928         ldaa    TEMP4
   A012 4A            [ 2] 3929         deca
   A013 97 16         [ 3] 3930         staa    TEMP4
   A015 81 40         [ 2] 3931         cmpa    #0x40
   A017 26 BD         [ 3] 3932         bne     L9F99  
   A019 86 5A         [ 2] 3933         ldaa    #0x5A
   A01B 97 16         [ 3] 3934         staa    TEMP4
   A01D 20 B7         [ 3] 3935         bra     L9F99  
   A01F                    3936 L9FE2:
   A01F BD A0 3E      [ 6] 3937         jsr     LA001           ; validate
   A022 25 0F         [ 3] 3938         bcs     L9FF6           ; if bad, jump
   A024 86 DB         [ 2] 3939         ldaa    #0xDB
   A026 97 AB         [ 3] 3940         staa    (0x00AB)        ; good password
   A028 FC 04 16      [ 5] 3941         ldd     (0x0416)        ; increment number of good validations counter
   A02B C3 00 01      [ 4] 3942         addd    #0x0001
   A02E FD 04 16      [ 5] 3943         std     (0x0416)
   A031 0C            [ 2] 3944         clc
   A032 39            [ 5] 3945         rts
                           3946 
   A033                    3947 L9FF6:
   A033 FC 04 14      [ 5] 3948         ldd     (0x0414)        ; increment number of bad validations counter
   A036 C3 00 01      [ 4] 3949         addd    #0x0001
   A039 FD 04 14      [ 5] 3950         std     (0x0414)
   A03C 0D            [ 2] 3951         sec
   A03D 39            [ 5] 3952         rts
                           3953 
                           3954 ; Validate password?
   A03E                    3955 LA001:
                           3956         ; scramble 5 letters
   A03E B6 02 90      [ 4] 3957         ldaa    (0x0290)        ; 0 -> 1
   A041 B7 02 81      [ 4] 3958         staa    (0x0281)
   A044 B6 02 91      [ 4] 3959         ldaa    (0x0291)        ; 1 -> 3
   A047 B7 02 83      [ 4] 3960         staa    (0x0283)
   A04A B6 02 92      [ 4] 3961         ldaa    (0x0292)        ; 2 -> 4
   A04D B7 02 84      [ 4] 3962         staa    (0x0284)
   A050 B6 02 93      [ 4] 3963         ldaa    (0x0293)        ; 3 -> 0
   A053 B7 02 80      [ 4] 3964         staa    (0x0280)
   A056 B6 02 94      [ 4] 3965         ldaa    (0x0294)        ; 4 -> 2
   A059 B7 02 82      [ 4] 3966         staa    (0x0282)
                           3967         ; transform each letter
   A05C B6 02 80      [ 4] 3968         ldaa    (0x0280)    
   A05F 88 13         [ 2] 3969         eora    #0x13
   A061 8B 03         [ 2] 3970         adda    #0x03
   A063 B7 02 80      [ 4] 3971         staa    (0x0280)
   A066 B6 02 81      [ 4] 3972         ldaa    (0x0281)
   A069 88 04         [ 2] 3973         eora    #0x04
   A06B 8B 12         [ 2] 3974         adda    #0x12
   A06D B7 02 81      [ 4] 3975         staa    (0x0281)
   A070 B6 02 82      [ 4] 3976         ldaa    (0x0282)
   A073 88 06         [ 2] 3977         eora    #0x06
   A075 8B 04         [ 2] 3978         adda    #0x04
   A077 B7 02 82      [ 4] 3979         staa    (0x0282)
   A07A B6 02 83      [ 4] 3980         ldaa    (0x0283)
   A07D 88 11         [ 2] 3981         eora    #0x11
   A07F 8B 07         [ 2] 3982         adda    #0x07
   A081 B7 02 83      [ 4] 3983         staa    (0x0283)
   A084 B6 02 84      [ 4] 3984         ldaa    (0x0284)
   A087 88 01         [ 2] 3985         eora    #0x01
   A089 8B 10         [ 2] 3986         adda    #0x10
   A08B B7 02 84      [ 4] 3987         staa    (0x0284)
                           3988         ; keep them modulo 26 (A-Z)
   A08E BD A0 EC      [ 6] 3989         jsr     LA0AF
                           3990         ; put some of the original bits into 0x0015/0x0016
   A091 B6 02 94      [ 4] 3991         ldaa    (0x0294)
   A094 84 17         [ 2] 3992         anda    #0x17
   A096 97 15         [ 3] 3993         staa    TEMP3
   A098 B6 02 90      [ 4] 3994         ldaa    (0x0290)
   A09B 84 17         [ 2] 3995         anda    #0x17
   A09D 97 16         [ 3] 3996         staa    TEMP4
                           3997         ; do some eoring with these bits
   A09F CE 02 80      [ 3] 3998         ldx     #0x0280
   A0A2                    3999 LA065:
   A0A2 A6 00         [ 4] 4000         ldaa    0,X
   A0A4 98 15         [ 3] 4001         eora    TEMP3
   A0A6 98 16         [ 3] 4002         eora    TEMP4
   A0A8 A7 00         [ 4] 4003         staa    0,X
   A0AA 08            [ 3] 4004         inx
   A0AB 8C 02 85      [ 4] 4005         cpx     #0x0285
   A0AE 26 F2         [ 3] 4006         bne     LA065
                           4007         ; keep them modulo 26 (A-Z)
   A0B0 BD A0 EC      [ 6] 4008         jsr     LA0AF
                           4009         ; compare them to code in 0x0288-0x028C
   A0B3 CE 02 80      [ 3] 4010         ldx     #0x0280
   A0B6 18 CE 02 88   [ 4] 4011         ldy     #0x0288
   A0BA                    4012 LA07D:
   A0BA A6 00         [ 4] 4013         ldaa    0,X     
   A0BC 18 A1 00      [ 5] 4014         cmpa    0,Y     
   A0BF 26 0A         [ 3] 4015         bne     LA08E  
   A0C1 08            [ 3] 4016         inx
   A0C2 18 08         [ 4] 4017         iny
   A0C4 8C 02 85      [ 4] 4018         cpx     #0x0285
   A0C7 26 F1         [ 3] 4019         bne     LA07D  
   A0C9 0C            [ 2] 4020         clc                     ; carry clear if good
   A0CA 39            [ 5] 4021         rts
                           4022 
   A0CB                    4023 LA08E:
   A0CB 0D            [ 2] 4024         sec                     ; carry set if bad
   A0CC 39            [ 5] 4025         rts
                           4026 
                           4027 ; trivial password validation - not used??
   A0CD                    4028 LA090:
   A0CD 59 41 44 44 41     4029         .ascii  'YADDA'
                           4030 
   A0D2 CE 02 88      [ 3] 4031         ldx     #0x0288
   A0D5 18 CE A0 CD   [ 4] 4032         ldy     #LA090
   A0D9                    4033 LA09C:
   A0D9 A6 00         [ 4] 4034         ldaa    0,X
   A0DB 18 A1 00      [ 5] 4035         cmpa    0,Y
   A0DE 26 0A         [ 3] 4036         bne     LA0AD
   A0E0 08            [ 3] 4037         inx
   A0E1 18 08         [ 4] 4038         iny
   A0E3 8C 02 8D      [ 4] 4039         cpx     #0x028D
   A0E6 26 F1         [ 3] 4040         bne     LA09C
   A0E8 0C            [ 2] 4041         clc
   A0E9 39            [ 5] 4042         rts
   A0EA                    4043 LA0AD:
   A0EA 0D            [ 2] 4044         sec
   A0EB 39            [ 5] 4045         rts
                           4046 
                           4047 ; keep the password modulo 26, each letter in range 'A-Z'
   A0EC                    4048 LA0AF:
   A0EC CE 02 80      [ 3] 4049         ldx     #0x0280
   A0EF                    4050 LA0B2:
   A0EF A6 00         [ 4] 4051         ldaa    0,X
   A0F1 81 5B         [ 2] 4052         cmpa    #0x5B
   A0F3 25 06         [ 3] 4053         bcs     LA0BE
   A0F5 80 1A         [ 2] 4054         suba    #0x1A
   A0F7 A7 00         [ 4] 4055         staa    0,X
   A0F9 20 08         [ 3] 4056         bra     LA0C6
   A0FB                    4057 LA0BE:
   A0FB 81 41         [ 2] 4058         cmpa    #0x41
   A0FD 24 04         [ 3] 4059         bcc     LA0C6
   A0FF 8B 1A         [ 2] 4060         adda    #0x1A
   A101 A7 00         [ 4] 4061         staa    0,X
   A103                    4062 LA0C6:
   A103 08            [ 3] 4063         inx
   A104 8C 02 85      [ 4] 4064         cpx     #0x0285
   A107 26 E6         [ 3] 4065         bne     LA0B2  
   A109 39            [ 5] 4066         rts
                           4067 
   A10A BD 8D 02      [ 6] 4068         jsr     L8CF2
                           4069 
   A10D BD 8D ED      [ 6] 4070         jsr     LCDMSG2 
   A110 46 61 69 6C 65 64  4071         .ascis  'Failed!         '
        21 20 20 20 20 20
        20 20 20 A0
                           4072 
   A120 C6 02         [ 2] 4073         ldab    #0x02
   A122 BD 8C 40      [ 6] 4074         jsr     DLYSECSBY2      ; delay 1 sec
   A125 39            [ 5] 4075         rts
                           4076 
   A126                    4077 LA0E9:
   A126 C6 01         [ 2] 4078         ldab    #0x01
   A128 BD 8C 40      [ 6] 4079         jsr     DLYSECSBY2      ; delay 0.5 sec
   A12B 7F 00 4E      [ 6] 4080         clr     MOVEENA
   A12E C6 D3         [ 2] 4081         ldab    #0xD3
   A130 BD 87 58      [ 6] 4082         jsr     L8748   
   A133 BD 87 BE      [ 6] 4083         jsr     L87AE
   A136 BD 8C F9      [ 6] 4084         jsr     L8CE9
                           4085 
   A139 BD 8D F4      [ 6] 4086         jsr     LCDMSG1 
   A13C 20 20 20 56 43 52  4087         .ascis  '   VCR adjust'
        20 61 64 6A 75 73
        F4
                           4088 
   A149 BD 8D ED      [ 6] 4089         jsr     LCDMSG2 
   A14C 55 50 20 74 6F 20  4090         .ascis  'UP to clear bits'
        63 6C 65 61 72 20
        62 69 74 F3
                           4091 
   A15C 5F            [ 2] 4092         clrb
   A15D D7 62         [ 3] 4093         stab    BTNLITES
   A15F BD FA F9      [ 6] 4094         jsr     BUTNLIT 
   A162 B6 18 04      [ 4] 4095         ldaa    PIA0PRA 
   A165 84 BF         [ 2] 4096         anda    #0xBF
   A167 B7 18 04      [ 4] 4097         staa    PIA0PRA 
   A16A BD 8E A5      [ 6] 4098         jsr     L8E95
   A16D 7F 00 48      [ 6] 4099         clr     SYNCCNT
   A170 7F 00 49      [ 6] 4100         clr     SYNCCMD
   A173 BD 86 D4      [ 6] 4101         jsr     L86C4           ; Reset boards 1-10
   A176 86 28         [ 2] 4102         ldaa    #0x28
   A178 97 63         [ 3] 4103         staa    (0x0063)
   A17A C6 FD         [ 2] 4104         ldab    #0xFD           ; tape deck STOP
   A17C BD 86 F7      [ 6] 4105         jsr     L86E7
   A17F BD A3 6B      [ 6] 4106         jsr     LA32E           ; open curtains
   A182 7C 00 76      [ 6] 4107         inc     (0x0076)
   A185 7F 00 32      [ 6] 4108         clr     KEYENTER
   A188                    4109 LA14B:
   A188 BD 8E A5      [ 6] 4110         jsr     L8E95
   A18B 81 0D         [ 2] 4111         cmpa    #0x0D
   A18D 26 03         [ 3] 4112         bne     LA155  
   A18F 7E A2 01      [ 3] 4113         jmp     LA1C4
   A192                    4114 LA155:
   A192 86 28         [ 2] 4115         ldaa    #0x28
   A194 97 63         [ 3] 4116         staa    (0x0063)
   A196 BD 86 B2      [ 6] 4117         jsr     L86A4
   A199 25 ED         [ 3] 4118         bcs     LA14B  
   A19B FC 04 1A      [ 5] 4119         ldd     (0x041A)
   A19E C3 00 01      [ 4] 4120         addd    #0x0001
   A1A1 FD 04 1A      [ 5] 4121         std     (0x041A)
   A1A4 BD 86 D4      [ 6] 4122         jsr     L86C4           ; Reset boards 1-10
   A1A7 7C 00 4E      [ 6] 4123         inc     MOVEENA
   A1AA C6 D3         [ 2] 4124         ldab    #0xD3
   A1AC BD 87 58      [ 6] 4125         jsr     L8748   
   A1AF BD 87 BE      [ 6] 4126         jsr     L87AE
   A1B2                    4127 LA175:
   A1B2 96 49         [ 3] 4128         ldaa    SYNCCMD
   A1B4 81 43         [ 2] 4129         cmpa    #0x43
   A1B6 26 06         [ 3] 4130         bne     LA181  
   A1B8 7F 00 49      [ 6] 4131         clr     SYNCCMD
   A1BB 7F 00 48      [ 6] 4132         clr     SYNCCNT
   A1BE                    4133 LA181:
   A1BE 96 48         [ 3] 4134         ldaa    SYNCCNT
   A1C0 81 C8         [ 2] 4135         cmpa    #0xC8
   A1C2 25 1F         [ 3] 4136         bcs     LA1A6  
   A1C4 FC 02 9C      [ 5] 4137         ldd     (0x029C)
   A1C7 1A 83 00 01   [ 5] 4138         cpd     #0x0001
   A1CB 27 16         [ 3] 4139         beq     LA1A6  
   A1CD C6 EF         [ 2] 4140         ldab    #0xEF           ; tape deck EJECT
   A1CF BD 86 F7      [ 6] 4141         jsr     L86E7
   A1D2 BD 86 D4      [ 6] 4142         jsr     L86C4           ; Reset boards 1-10
   A1D5 7F 00 4E      [ 6] 4143         clr     MOVEENA
   A1D8 7F 00 76      [ 6] 4144         clr     (0x0076)
   A1DB C6 0A         [ 2] 4145         ldab    #0x0A
   A1DD BD 8C 40      [ 6] 4146         jsr     DLYSECSBY2      ; delay 5 sec
   A1E0 7E 81 D4      [ 3] 4147         jmp     L81D7
   A1E3                    4148 LA1A6:
   A1E3 BD 8E A5      [ 6] 4149         jsr     L8E95
   A1E6 81 01         [ 2] 4150         cmpa    #0x01
   A1E8 26 10         [ 3] 4151         bne     LA1BD  
   A1EA CE 10 80      [ 3] 4152         ldx     #0x1080
   A1ED 86 34         [ 2] 4153         ldaa    #0x34
   A1EF                    4154 LA1B2:
   A1EF 6F 00         [ 6] 4155         clr     0,X     
   A1F1 A7 01         [ 4] 4156         staa    1,X     
   A1F3 08            [ 3] 4157         inx
   A1F4 08            [ 3] 4158         inx
   A1F5 8C 10 A0      [ 4] 4159         cpx     #0x10A0
   A1F8 25 F5         [ 3] 4160         bcs     LA1B2  
   A1FA                    4161 LA1BD:
   A1FA 81 0D         [ 2] 4162         cmpa    #0x0D
   A1FC 27 03         [ 3] 4163         beq     LA1C4  
   A1FE 7E A1 B2      [ 3] 4164         jmp     LA175
   A201                    4165 LA1C4:
   A201 7F 00 76      [ 6] 4166         clr     (0x0076)
   A204 7F 00 4E      [ 6] 4167         clr     MOVEENA
   A207 C6 DF         [ 2] 4168         ldab    #0xDF
   A209 BD 87 58      [ 6] 4169         jsr     L8748   
   A20C BD 87 A1      [ 6] 4170         jsr     L8791   
   A20F 7E 81 D4      [ 3] 4171         jmp     L81D7
                           4172 
                           4173 ; reprogram EEPROM signature if needed
   A212                    4174 LA1D5:
   A212 86 08         [ 2] 4175         ldaa    #0x08
   A214 B7 04 00      [ 4] 4176         staa    (0x0400)
   A217 CC 0E 09      [ 3] 4177         ldd     #0x0E09
   A21A 81 65         [ 2] 4178         cmpa    #0x65           ;'e'
   A21C 26 05         [ 3] 4179         bne     LA1E6
   A21E C1 63         [ 2] 4180         cmpb    #0x63           ;'c'
   A220 26 01         [ 3] 4181         bne     LA1E6
   A222 39            [ 5] 4182         rts
                           4183 
                           4184 ; erase and reprogram EEPROM signature
   A223                    4185 LA1E6:
   A223 86 0E         [ 2] 4186         ldaa    #0x0E
   A225 B7 10 3B      [ 4] 4187         staa    PPROG
   A228 86 FF         [ 2] 4188         ldaa    #0xFF
   A22A B7 0E 00      [ 4] 4189         staa    (0x0E00)
   A22D B6 10 3B      [ 4] 4190         ldaa    PPROG  
   A230 8A 01         [ 2] 4191         oraa    #0x01
   A232 B7 10 3B      [ 4] 4192         staa    PPROG  
   A235 CE 1B 58      [ 3] 4193         ldx     #0x1B58         ; 7000
   A238                    4194 LA1FB:
   A238 09            [ 3] 4195         dex
   A239 26 FD         [ 3] 4196         bne     LA1FB  
   A23B B6 10 3B      [ 4] 4197         ldaa    PPROG  
   A23E 84 FE         [ 2] 4198         anda    #0xFE
   A240 B7 10 3B      [ 4] 4199         staa    PPROG  
   A243 CE 0E 00      [ 3] 4200         ldx     #0x0E00
   A246 18 CE A2 63   [ 4] 4201         ldy     #LA226
   A24A                    4202 LA20D:
   A24A C6 02         [ 2] 4203         ldab    #0x02
   A24C F7 10 3B      [ 4] 4204         stab    PPROG  
   A24F 18 A6 00      [ 5] 4205         ldaa    0,Y     
   A252 18 08         [ 4] 4206         iny
   A254 A7 00         [ 4] 4207         staa    0,X     
   A256 BD A2 6F      [ 6] 4208         jsr     LA232
   A259 08            [ 3] 4209         inx
   A25A 8C 0E 0C      [ 4] 4210         cpx     #0x0E0C
   A25D 26 EB         [ 3] 4211         bne     LA20D  
   A25F 7F 10 3B      [ 6] 4212         clr     PPROG  
   A262 39            [ 5] 4213         rts
                           4214 
                           4215 ; data for 0x0E00-0x0E0B EEPROM
   A263                    4216 LA226:
   A263 29 64 2A 21 32 3A  4217         .ascii  ')d*!2::4!ecq'
        3A 34 21 65 63 71
                           4218 
                           4219 ; program EEPROM
   A26F                    4220 LA232:
   A26F 18 3C         [ 5] 4221         pshy
   A271 C6 03         [ 2] 4222         ldab    #0x03
   A273 F7 10 3B      [ 4] 4223         stab    PPROG           ; start program
   A276 18 CE 1B 58   [ 4] 4224         ldy     #0x1B58
   A27A                    4225 LA23D:
   A27A 18 09         [ 4] 4226         dey
   A27C 26 FC         [ 3] 4227         bne     LA23D  
   A27E C6 02         [ 2] 4228         ldab    #0x02
   A280 F7 10 3B      [ 4] 4229         stab    PPROG           ; stop program
   A283 18 38         [ 6] 4230         puly
   A285 39            [ 5] 4231         rts
                           4232 
   A286                    4233 LA249:
   A286 0F            [ 2] 4234         sei
   A287 CE 00 10      [ 3] 4235         ldx     #0x0010
   A28A                    4236 LA24D:
   A28A 6F 00         [ 6] 4237         clr     0,X     
   A28C 08            [ 3] 4238         inx
   A28D 8C 0E 00      [ 4] 4239         cpx     #0x0E00
   A290 26 F8         [ 3] 4240         bne     LA24D  
   A292 BD 9E EC      [ 6] 4241         jsr     L9EAF           ; reset L counts
   A295 BD 9E CF      [ 6] 4242         jsr     L9E92           ; reset R counts
   A298 7E F8 00      [ 3] 4243         jmp     RESET           ; reset controller
                           4244 
                           4245 ; Compute and store copyright checksum
   A29B                    4246 LA25E:
   A29B 18 CE 80 03   [ 4] 4247         ldy     #CPYRTMSG       ; copyright message
   A29F CE 00 00      [ 3] 4248         ldx     #0x0000
   A2A2                    4249 LA265:
   A2A2 18 E6 00      [ 5] 4250         ldab    0,Y
   A2A5 3A            [ 3] 4251         abx
   A2A6 18 08         [ 4] 4252         iny
   A2A8 18 8C 80 50   [ 5] 4253         cpy     #0x8050
   A2AC 26 F4         [ 3] 4254         bne     LA265
   A2AE FF 04 0B      [ 5] 4255         stx     CPYRTCS         ; store checksum here
   A2B1 39            [ 5] 4256         rts
                           4257 
                           4258 ; Erase EEPROM routine
   A2B2                    4259 LA275:
   A2B2 0F            [ 2] 4260         sei
   A2B3 7F 04 0F      [ 6] 4261         clr     ERASEFLG        ; Reset EEPROM Erase flag
   A2B6 86 0E         [ 2] 4262         ldaa    #0x0E
   A2B8 B7 10 3B      [ 4] 4263         staa    PPROG           ; ERASE mode!
   A2BB 86 FF         [ 2] 4264         ldaa    #0xFF
   A2BD B7 0E 20      [ 4] 4265         staa    (0x0E20)        ; save in NVRAM
   A2C0 B6 10 3B      [ 4] 4266         ldaa    PPROG  
   A2C3 8A 01         [ 2] 4267         oraa    #0x01
   A2C5 B7 10 3B      [ 4] 4268         staa    PPROG           ; do the ERASE
   A2C8 CE 1B 58      [ 3] 4269         ldx     #0x1B58         ; delay a bit
   A2CB                    4270 LA28E:
   A2CB 09            [ 3] 4271         dex
   A2CC 26 FD         [ 3] 4272         bne     LA28E  
   A2CE B6 10 3B      [ 4] 4273         ldaa    PPROG  
   A2D1 84 FE         [ 2] 4274         anda    #0xFE           ; stop erasing
   A2D3 7F 10 3B      [ 6] 4275         clr     PPROG  
                           4276 
   A2D6 BD FB 0C      [ 6] 4277         jsr     SERMSGW         ; display "enter serial number"
   A2D9 45 6E 74 65 72 20  4278         .ascis  'Enter serial #: '
        73 65 72 69 61 6C
        20 23 3A A0
                           4279 
   A2E9 CE 0E 20      [ 3] 4280         ldx     #0x0E20
   A2EC                    4281 LA2AF:
   A2EC BD FA 79      [ 6] 4282         jsr     SERIALR         ; wait for serial data
   A2EF 24 FB         [ 3] 4283         bcc     LA2AF  
                           4284 
   A2F1 BD FA A3      [ 6] 4285         jsr     SERIALW         ; read serial data
   A2F4 C6 02         [ 2] 4286         ldab    #0x02
   A2F6 F7 10 3B      [ 4] 4287         stab    PPROG           ; protect only 0x0e20-0x0e5f
   A2F9 A7 00         [ 4] 4288         staa    0,X         
   A2FB BD A2 6F      [ 6] 4289         jsr     LA232           ; program byte
   A2FE 08            [ 3] 4290         inx
   A2FF 8C 0E 24      [ 4] 4291         cpx     #0x0E24
   A302 26 E8         [ 3] 4292         bne     LA2AF  
   A304 C6 02         [ 2] 4293         ldab    #0x02
   A306 F7 10 3B      [ 4] 4294         stab    PPROG  
   A309 86 DB         [ 2] 4295         ldaa    #0xDB           ; it's official
   A30B B7 0E 24      [ 4] 4296         staa    (0x0E24)
   A30E BD A2 6F      [ 6] 4297         jsr     LA232           ; program byte
   A311 7F 10 3B      [ 6] 4298         clr     PPROG  
   A314 86 1E         [ 2] 4299         ldaa    #0x1E
   A316 B7 10 35      [ 4] 4300         staa    BPROT           ; protect all but 0x0e00-0x0e1f
   A319 7E F8 00      [ 3] 4301         jmp     RESET           ; reset controller
                           4302 
   A31C                    4303 LA2DF:
   A31C 38            [ 5] 4304         pulx
   A31D 3C            [ 4] 4305         pshx
   A31E 8C 80 00      [ 4] 4306         cpx     #0x8000
   A321 25 02         [ 3] 4307         bcs     LA2E8           ; if 0x8000 < calling address (should be)
   A323 0C            [ 2] 4308         clc
   A324 39            [ 5] 4309         rts
                           4310 
   A325                    4311 LA2E8:
   A325 0D            [ 2] 4312         sec
   A326 39            [ 5] 4313         rts
                           4314 
                           4315 ; enter and validate security code via serial
   A327                    4316 LA2EA:
   A327 CE 02 88      [ 3] 4317         ldx     #0x0288
   A32A C6 03         [ 2] 4318         ldab    #0x03           ; 3 character code
                           4319 
   A32C                    4320 LA2EF:
   A32C BD FA 79      [ 6] 4321         jsr     SERIALR         ; check if available
   A32F 24 FB         [ 3] 4322         bcc     LA2EF  
   A331 A7 00         [ 4] 4323         staa    0,X     
   A333 08            [ 3] 4324         inx
   A334 5A            [ 2] 4325         decb
   A335 26 F5         [ 3] 4326         bne     LA2EF  
                           4327 
   A337 B6 02 88      [ 4] 4328         ldaa    (0x0288)
   A33A 81 13         [ 2] 4329         cmpa    #0x13           ; 0x13
   A33C 26 10         [ 3] 4330         bne     LA311  
   A33E B6 02 89      [ 4] 4331         ldaa    (0x0289)
   A341 81 10         [ 2] 4332         cmpa    #0x10           ; 0x10
   A343 26 09         [ 3] 4333         bne     LA311  
   A345 B6 02 8A      [ 4] 4334         ldaa    (0x028A)
   A348 81 14         [ 2] 4335         cmpa    #0x14           ; 0x14
   A34A 26 02         [ 3] 4336         bne     LA311  
   A34C 0C            [ 2] 4337         clc
   A34D 39            [ 5] 4338         rts
                           4339 
   A34E                    4340 LA311:
   A34E 0D            [ 2] 4341         sec
   A34F 39            [ 5] 4342         rts
                           4343 
   A350                    4344 LA313:
   A350 36            [ 3] 4345         psha
   A351 B6 10 92      [ 4] 4346         ldaa    (0x1092)
   A354 8A 01         [ 2] 4347         oraa    #0x01
   A356                    4348 LA319:
   A356 B7 10 92      [ 4] 4349         staa    (0x1092)
   A359 32            [ 4] 4350         pula
   A35A 39            [ 5] 4351         rts
                           4352 
   A35B                    4353 LA31E:
   A35B 36            [ 3] 4354         psha
   A35C B6 10 92      [ 4] 4355         ldaa    (0x1092)
   A35F 84 FE         [ 2] 4356         anda    #0xFE
   A361 20 F3         [ 3] 4357         bra     LA319
                           4358 
   A363                    4359 LA326:
   A363 96 4E         [ 3] 4360         ldaa    MOVEENA
   A365 97 19         [ 3] 4361         staa    (0x0019)
   A367 7F 00 4E      [ 6] 4362         clr     MOVEENA
   A36A 39            [ 5] 4363         rts
                           4364 
                           4365 ; open curtains
   A36B                    4366 LA32E:
   A36B B6 10 86      [ 4] 4367         ldaa    (0x1086)
   A36E 8A 15         [ 2] 4368         oraa    #0x15           ; xxx1x1x1
   A370 B7 10 86      [ 4] 4369         staa    (0x1086)
   A373 C6 01         [ 2] 4370         ldab    #0x01
   A375 BD 8C 40      [ 6] 4371         jsr     DLYSECSBY2      ; delay 0.5 sec
   A378 84 EA         [ 2] 4372         anda    #0xEA           ; xxx0x0x0
   A37A B7 10 86      [ 4] 4373         staa    (0x1086)
   A37D 39            [ 5] 4374         rts
                           4375 
                           4376 ; close curtains
   A37E                    4377 LA341:
   A37E B6 10 86      [ 4] 4378         ldaa    (0x1086)
   A381 8A 2A         [ 2] 4379         oraa    #0x2A           ; xx1x1x1x
   A383 B7 10 86      [ 4] 4380         staa    (0x1086)
   A386 C6 01         [ 2] 4381         ldab    #0x01
   A388 BD 8C 40      [ 6] 4382         jsr     DLYSECSBY2      ; delay 0.5 sec
   A38B 84 D5         [ 2] 4383         anda    #0xD5           ; xx0x0x0x
   A38D B7 10 86      [ 4] 4384         staa    (0x1086)
   A390 39            [ 5] 4385         rts
                           4386 
   A391                    4387 LA354:
   A391 F6 18 04      [ 4] 4388         ldab    PIA0PRA 
   A394 CA 08         [ 2] 4389         orab    #0x08
   A396 F7 18 04      [ 4] 4390         stab    PIA0PRA 
   A399 39            [ 5] 4391         rts
                           4392 
   A39A F6 18 04      [ 4] 4393         ldab    PIA0PRA 
   A39D C4 F7         [ 2] 4394         andb    #0xF7
   A39F F7 18 04      [ 4] 4395         stab    PIA0PRA 
   A3A2 39            [ 5] 4396         rts
                           4397 
                           4398 ;'$' command goes here?
   A3A3                    4399 LA366:
   A3A3 7F 00 4E      [ 6] 4400         clr     MOVEENA
   A3A6 BD 86 D4      [ 6] 4401         jsr     L86C4           ; Reset boards 1-10
   A3A9 7F 04 2A      [ 6] 4402         clr     (0x042A)
                           4403 
   A3AC BD FB 0C      [ 6] 4404         jsr     SERMSGW
   A3AF 45 6E 74 65 72 20  4405         .ascis  'Enter security code:' 
        73 65 63 75 72 69
        74 79 20 63 6F 64
        65 BA
                           4406 
   A3C3 BD A3 27      [ 6] 4407         jsr     LA2EA
   A3C6 24 03         [ 3] 4408         bcc     LA38E
   A3C8 7E 83 3A      [ 3] 4409         jmp     L8331
                           4410 
   A3CB                    4411 LA38E:
   A3CB BD FB 0C      [ 6] 4412         jsr     SERMSGW      
   A3CE 0C 0A 0D 44 61 76  4413         .ascii  "\f\n\rDave's Setup Utility\n\r"
        65 27 73 20 53 65
        74 75 70 20 55 74
        69 6C 69 74 79 0A
        0D
   A3E7 3C 4B 3E 69 6E 67  4414         .ascii  '<K>ing enable\n\r'
        20 65 6E 61 62 6C
        65 0A 0D
   A3F6 3C 43 3E 6C 65 61  4415         .ascii  '<C>lear random\n\r'
        72 20 72 61 6E 64
        6F 6D 0A 0D
   A406 3C 35 3E 20 63 68  4416         .ascii  '<5> character random\n\r'
        61 72 61 63 74 65
        72 20 72 61 6E 64
        6F 6D 0A 0D
   A41C 3C 4C 3E 69 76 65  4417         .ascii  '<L>ive tape number clear\n\r'
        20 74 61 70 65 20
        6E 75 6D 62 65 72
        20 63 6C 65 61 72
        0A 0D
   A436 3C 52 3E 65 67 75  4418         .ascii  '<R>egular tape number clear\n\r'
        6C 61 72 20 74 61
        70 65 20 6E 75 6D
        62 65 72 20 63 6C
        65 61 72 0A 0D
   A453 3C 54 3E 65 73 74  4419         .ascii  '<T>est driver boards\n\r'
        20 64 72 69 76 65
        72 20 62 6F 61 72
        64 73 0A 0D
   A469 3C 42 3E 75 62 20  4420         .ascii  '<B>ub test\n\r'
        74 65 73 74 0A 0D
   A475 3C 44 3E 65 63 6B  4421         .ascii  '<D>eck test (with tape inserted)\n\r'
        20 74 65 73 74 20
        28 77 69 74 68 20
        74 61 70 65 20 69
        6E 73 65 72 74 65
        64 29 0A 0D
   A497 3C 37 3E 35 25 20  4422         .ascii  '<7>5% adjustment\n\r'
        61 64 6A 75 73 74
        6D 65 6E 74 0A 0D
   A4A9 3C 53 3E 68 6F 77  4423         .ascii  '<S>how re-valid tapes\n\r'
        20 72 65 2D 76 61
        6C 69 64 20 74 61
        70 65 73 0A 0D
   A4C0 3C 4A 3E 75 6D 70  4424         .ascis  '<J>ump to system\n\r'
        20 74 6F 20 73 79
        73 74 65 6D 0A 8D
                           4425 
   A4D2                    4426 LA495:
   A4D2 BD FA 79      [ 6] 4427         jsr     SERIALR     
   A4D5 24 FB         [ 3] 4428         bcc     LA495  
   A4D7 81 43         [ 2] 4429         cmpa    #0x43           ;'C'
   A4D9 26 09         [ 3] 4430         bne     LA4A7  
   A4DB 7F 04 01      [ 6] 4431         clr     RNDENA1         ;clear random
   A4DE 7F 04 2B      [ 6] 4432         clr     RNDENA2
   A4E1 7E A5 51      [ 3] 4433         jmp     LA514
   A4E4                    4434 LA4A7:
   A4E4 81 35         [ 2] 4435         cmpa    #0x35           ;'5'
   A4E6 26 0D         [ 3] 4436         bne     LA4B8  
   A4E8 B6 04 01      [ 4] 4437         ldaa    RNDENA1         ;5 character random
   A4EB 84 7F         [ 2] 4438         anda    #0x7F
   A4ED 8A 7F         [ 2] 4439         oraa    #0x7F
   A4EF B7 04 01      [ 4] 4440         staa    RNDENA1
   A4F2 7E A5 51      [ 3] 4441         jmp     LA514
   A4F5                    4442 LA4B8:
   A4F5 81 4C         [ 2] 4443         cmpa    #0x4C           ;'L'
   A4F7 26 06         [ 3] 4444         bne     LA4C2
   A4F9 BD 9E EC      [ 6] 4445         jsr     L9EAF           ; reset Liv counts
   A4FC 7E A5 51      [ 3] 4446         jmp     LA514
   A4FF                    4447 LA4C2:
   A4FF 81 52         [ 2] 4448         cmpa    #0x52           ;'R'
   A501 26 06         [ 3] 4449         bne     LA4CC  
   A503 BD 9E CF      [ 6] 4450         jsr     L9E92           ; reset Reg counts
   A506 7E A5 51      [ 3] 4451         jmp     LA514
   A509                    4452 LA4CC:
   A509 81 54         [ 2] 4453         cmpa    #0x54           ;'T'
   A50B 26 06         [ 3] 4454         bne     LA4D6  
   A50D BD A5 A2      [ 6] 4455         jsr     LA565           ; test driver boards
   A510 7E A5 51      [ 3] 4456         jmp     LA514
   A513                    4457 LA4D6:
   A513 81 42         [ 2] 4458         cmpa    #0x42           ;'B'
   A515 26 06         [ 3] 4459         bne     LA4E0  
   A517 BD A5 63      [ 6] 4460         jsr     LA526           ; bulb test?
   A51A 7E A5 51      [ 3] 4461         jmp     LA514
   A51D                    4462 LA4E0:
   A51D 81 44         [ 2] 4463         cmpa    #0x44           ;'D'
   A51F 26 06         [ 3] 4464         bne     LA4EA  
   A521 BD A5 79      [ 6] 4465         jsr     LA53C           ; deck test
   A524 7E A5 51      [ 3] 4466         jmp     LA514
   A527                    4467 LA4EA:
   A527 81 37         [ 2] 4468         cmpa    #0x37           ;'7'
   A529 26 08         [ 3] 4469         bne     LA4F6  
   A52B C6 FB         [ 2] 4470         ldab    #0xFB           ; tape deck PLAY
   A52D BD 86 F7      [ 6] 4471         jsr     L86E7           ; 5% adjustment
   A530 7E A5 51      [ 3] 4472         jmp     LA514
   A533                    4473 LA4F6:
   A533 81 4A         [ 2] 4474         cmpa    #0x4A           ;'J'
   A535 26 03         [ 3] 4475         bne     LA4FD  
   A537 7E F8 00      [ 3] 4476         jmp     RESET           ; jump to system (reset)
   A53A                    4477 LA4FD:
   A53A 81 4B         [ 2] 4478         cmpa    #0x4B           ;'K'
   A53C 26 06         [ 3] 4479         bne     LA507  
   A53E 7C 04 2A      [ 6] 4480         inc     (0x042A)        ; King enable
   A541 7E A5 51      [ 3] 4481         jmp     LA514
   A544                    4482 LA507:
   A544 81 53         [ 2] 4483         cmpa    #0x53           ;'S'
   A546 26 06         [ 3] 4484         bne     LA511  
   A548 BD AB B9      [ 6] 4485         jsr     LAB7C           ; show re-valid tapes
   A54B 7E A5 51      [ 3] 4486         jmp     LA514
   A54E                    4487 LA511:
   A54E 7E A4 D2      [ 3] 4488         jmp     LA495
   A551                    4489 LA514:
   A551 86 07         [ 2] 4490         ldaa    #0x07
   A553 BD FA A3      [ 6] 4491         jsr     SERIALW      
   A556 C6 01         [ 2] 4492         ldab    #0x01
   A558 BD 8C 40      [ 6] 4493         jsr     DLYSECSBY2      ; delay 0.5 sec
   A55B 86 07         [ 2] 4494         ldaa    #0x07
   A55D BD FA A3      [ 6] 4495         jsr     SERIALW      
   A560 7E A3 CB      [ 3] 4496         jmp     LA38E
                           4497 
                           4498 ; bulb test
   A563                    4499 LA526:
   A563 5F            [ 2] 4500         clrb
   A564 BD FA F9      [ 6] 4501         jsr     BUTNLIT 
   A567                    4502 LA52A:
   A567 F6 10 0A      [ 4] 4503         ldab    PORTE
   A56A C8 FF         [ 2] 4504         eorb    #0xFF
   A56C BD FA F9      [ 6] 4505         jsr     BUTNLIT 
   A56F C1 80         [ 2] 4506         cmpb    #0x80
   A571 26 F4         [ 3] 4507         bne     LA52A  
   A573 C6 02         [ 2] 4508         ldab    #0x02
   A575 BD 8C 40      [ 6] 4509         jsr     DLYSECSBY2      ; delay 1 sec
   A578 39            [ 5] 4510         rts
                           4511 
                           4512 ; deck test
   A579                    4513 LA53C:
   A579 C6 FD         [ 2] 4514         ldab    #0xFD           ; tape deck STOP
   A57B BD 86 F7      [ 6] 4515         jsr     L86E7
   A57E C6 06         [ 2] 4516         ldab    #0x06
   A580 BD 8C 40      [ 6] 4517         jsr     DLYSECSBY2      ; delay 3 sec
   A583 C6 FB         [ 2] 4518         ldab    #0xFB           ; tape deck PLAY
   A585 BD 86 F7      [ 6] 4519         jsr     L86E7
   A588 C6 06         [ 2] 4520         ldab    #0x06
   A58A BD 8C 40      [ 6] 4521         jsr     DLYSECSBY2      ; delay 3 sec
   A58D C6 FD         [ 2] 4522         ldab    #0xFD           ; tape deck STOP
   A58F BD 86 F7      [ 6] 4523         jsr     L86E7
   A592 C6 F7         [ 2] 4524         ldab    #0xF7
   A594 BD 86 F7      [ 6] 4525         jsr     L86E7           ; tape deck REWIND
   A597 C6 06         [ 2] 4526         ldab    #0x06
   A599 BD 8C 40      [ 6] 4527         jsr     DLYSECSBY2      ; delay 3 sec
   A59C C6 EF         [ 2] 4528         ldab    #0xEF           ; tape deck EJECT
   A59E BD 86 F7      [ 6] 4529         jsr     L86E7
   A5A1 39            [ 5] 4530         rts
                           4531 
                           4532 ; test driver boards
   A5A2                    4533 LA565:
   A5A2 BD FA 79      [ 6] 4534         jsr     SERIALR     
   A5A5 24 08         [ 3] 4535         bcc     LA572  
   A5A7 81 1B         [ 2] 4536         cmpa    #0x1B
   A5A9 26 04         [ 3] 4537         bne     LA572  
   A5AB BD 86 D4      [ 6] 4538         jsr     L86C4           ; Reset boards 1-10
   A5AE 39            [ 5] 4539         rts
   A5AF                    4540 LA572:
   A5AF 86 08         [ 2] 4541         ldaa    #0x08
   A5B1 97 15         [ 3] 4542         staa    TEMP3
   A5B3 BD 86 D4      [ 6] 4543         jsr     L86C4           ; Reset boards 1-10
   A5B6 86 01         [ 2] 4544         ldaa    #0x01
   A5B8                    4545 LA57B:
   A5B8 36            [ 3] 4546         psha
   A5B9 16            [ 2] 4547         tab
   A5BA BD FA F9      [ 6] 4548         jsr     BUTNLIT 
   A5BD B6 18 04      [ 4] 4549         ldaa    PIA0PRA 
   A5C0 88 08         [ 2] 4550         eora    #0x08
   A5C2 B7 18 04      [ 4] 4551         staa    PIA0PRA 
   A5C5 32            [ 4] 4552         pula
   A5C6 B7 10 80      [ 4] 4553         staa    (0x1080)
   A5C9 B7 10 84      [ 4] 4554         staa    (0x1084)
   A5CC B7 10 88      [ 4] 4555         staa    (0x1088)
   A5CF B7 10 8C      [ 4] 4556         staa    (0x108C)
   A5D2 B7 10 90      [ 4] 4557         staa    (0x1090)
   A5D5 B7 10 94      [ 4] 4558         staa    (0x1094)
   A5D8 B7 10 98      [ 4] 4559         staa    (0x1098)
   A5DB B7 10 9C      [ 4] 4560         staa    (0x109C)
   A5DE C6 14         [ 2] 4561         ldab    #0x14
   A5E0 BD A6 8F      [ 6] 4562         jsr     LA652
   A5E3 49            [ 2] 4563         rola
   A5E4 36            [ 3] 4564         psha
   A5E5 D6 15         [ 3] 4565         ldab    TEMP3
   A5E7 5A            [ 2] 4566         decb
   A5E8 D7 15         [ 3] 4567         stab    TEMP3
   A5EA BD FA C9      [ 6] 4568         jsr     DIAGDGT         ; write digit to the diag display
   A5ED 37            [ 3] 4569         pshb
   A5EE C6 27         [ 2] 4570         ldab    #0x27
   A5F0 96 15         [ 3] 4571         ldaa    TEMP3
   A5F2 0C            [ 2] 4572         clc
   A5F3 89 30         [ 2] 4573         adca    #0x30
   A5F5 BD 8D C5      [ 6] 4574         jsr     L8DB5           ; display char here on LCD display
   A5F8 33            [ 4] 4575         pulb
   A5F9 32            [ 4] 4576         pula
   A5FA 5D            [ 2] 4577         tstb
   A5FB 26 BB         [ 3] 4578         bne     LA57B  
   A5FD 86 08         [ 2] 4579         ldaa    #0x08
   A5FF 97 15         [ 3] 4580         staa    TEMP3
   A601 BD 86 D4      [ 6] 4581         jsr     L86C4           ; Reset boards 1-10
   A604 86 01         [ 2] 4582         ldaa    #0x01
   A606                    4583 LA5C9:
   A606 B7 10 82      [ 4] 4584         staa    (0x1082)
   A609 B7 10 86      [ 4] 4585         staa    (0x1086)
   A60C B7 10 8A      [ 4] 4586         staa    (0x108A)
   A60F B7 10 8E      [ 4] 4587         staa    (0x108E)
   A612 B7 10 92      [ 4] 4588         staa    (0x1092)
   A615 B7 10 96      [ 4] 4589         staa    (0x1096)
   A618 B7 10 9A      [ 4] 4590         staa    (0x109A)
   A61B B7 10 9E      [ 4] 4591         staa    (0x109E)
   A61E C6 14         [ 2] 4592         ldab    #0x14
   A620 BD A6 8F      [ 6] 4593         jsr     LA652
   A623 49            [ 2] 4594         rola
   A624 36            [ 3] 4595         psha
   A625 D6 15         [ 3] 4596         ldab    TEMP3
   A627 5A            [ 2] 4597         decb
   A628 D7 15         [ 3] 4598         stab    TEMP3
   A62A BD FA C9      [ 6] 4599         jsr     DIAGDGT         ; write digit to the diag display
   A62D 37            [ 3] 4600         pshb
   A62E C6 27         [ 2] 4601         ldab    #0x27
   A630 96 15         [ 3] 4602         ldaa    TEMP3
   A632 0C            [ 2] 4603         clc
   A633 89 30         [ 2] 4604         adca    #0x30
   A635 BD 8D C5      [ 6] 4605         jsr     L8DB5           ; display char here on LCD display
   A638 33            [ 4] 4606         pulb
   A639 32            [ 4] 4607         pula
   A63A 7D 00 15      [ 6] 4608         tst     TEMP3
   A63D 26 C7         [ 3] 4609         bne     LA5C9  
   A63F BD 86 D4      [ 6] 4610         jsr     L86C4           ; Reset boards 1-10
   A642 CE 10 80      [ 3] 4611         ldx     #0x1080
   A645 C6 00         [ 2] 4612         ldab    #0x00
   A647                    4613 LA60A:
   A647 86 FF         [ 2] 4614         ldaa    #0xFF
   A649 A7 00         [ 4] 4615         staa    0,X
   A64B A7 02         [ 4] 4616         staa    2,X     
   A64D 37            [ 3] 4617         pshb
   A64E C6 1E         [ 2] 4618         ldab    #0x1E
   A650 BD A6 8F      [ 6] 4619         jsr     LA652
   A653 33            [ 4] 4620         pulb
   A654 86 00         [ 2] 4621         ldaa    #0x00
   A656 A7 00         [ 4] 4622         staa    0,X     
   A658 A7 02         [ 4] 4623         staa    2,X     
   A65A 5C            [ 2] 4624         incb
   A65B 3C            [ 4] 4625         pshx
   A65C BD FA C9      [ 6] 4626         jsr     DIAGDGT         ; write digit to the diag display
   A65F 37            [ 3] 4627         pshb
   A660 C6 27         [ 2] 4628         ldab    #0x27
   A662 32            [ 4] 4629         pula
   A663 36            [ 3] 4630         psha
   A664 0C            [ 2] 4631         clc
   A665 89 30         [ 2] 4632         adca    #0x30
   A667 BD 8D C5      [ 6] 4633         jsr     L8DB5           ; display char here on LCD display
   A66A 33            [ 4] 4634         pulb
   A66B 38            [ 5] 4635         pulx
   A66C 08            [ 3] 4636         inx
   A66D 08            [ 3] 4637         inx
   A66E 08            [ 3] 4638         inx
   A66F 08            [ 3] 4639         inx
   A670 8C 10 9D      [ 4] 4640         cpx     #0x109D
   A673 25 D2         [ 3] 4641         bcs     LA60A  
   A675 CE 10 80      [ 3] 4642         ldx     #0x1080
   A678                    4643 LA63B:
   A678 86 FF         [ 2] 4644         ldaa    #0xFF
   A67A A7 00         [ 4] 4645         staa    0,X     
   A67C A7 02         [ 4] 4646         staa    2,X     
   A67E 08            [ 3] 4647         inx
   A67F 08            [ 3] 4648         inx
   A680 08            [ 3] 4649         inx
   A681 08            [ 3] 4650         inx
   A682 8C 10 9D      [ 4] 4651         cpx     #0x109D
   A685 25 F1         [ 3] 4652         bcs     LA63B  
   A687 C6 06         [ 2] 4653         ldab    #0x06
   A689 BD 8C 40      [ 6] 4654         jsr     DLYSECSBY2      ; delay 3 sec
   A68C 7E A5 A2      [ 3] 4655         jmp     LA565
   A68F                    4656 LA652:
   A68F 36            [ 3] 4657         psha
   A690 4F            [ 2] 4658         clra
   A691 DD 23         [ 4] 4659         std     CDTIMR5
   A693                    4660 LA656:
   A693 7D 00 24      [ 6] 4661         tst     CDTIMR5+1
   A696 26 FB         [ 3] 4662         bne     LA656  
   A698 32            [ 4] 4663         pula
   A699 39            [ 5] 4664         rts
                           4665 
                           4666 ; Comma-seperated text
   A69A                    4667 LA65D:
   A69A 30 2C 43 68 75 63  4668         .ascii  '0,Chuck,Mouth,'
        6B 2C 4D 6F 75 74
        68 2C
   A6A8 31 2C 48 65 61 64  4669         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A6B4 32 2C 48 65 61 64  4670         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A6C1 32 2C 48 65 61 64  4671         .ascii  '2,Head up,'
        20 75 70 2C
   A6CB 32 2C 45 79 65 73  4672         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A6D8 31 2C 45 79 65 6C  4673         .ascii  '1,Eyelids,'
        69 64 73 2C
   A6E2 31 2C 52 69 67 68  4674         .ascii  '1,Right hand,'
        74 20 68 61 6E 64
        2C
   A6EF 32 2C 45 79 65 73  4675         .ascii  '2,Eyes left,'
        20 6C 65 66 74 2C
   A6FB 31 2C 38 2C 48 65  4676         .ascii  '1,8,Helen,Mouth,'
        6C 65 6E 2C 4D 6F
        75 74 68 2C
   A70B 31 2C 48 65 61 64  4677         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A717 32 2C 48 65 61 64  4678         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A724 32 2C 48 65 61 64  4679         .ascii  '2,Head up,'
        20 75 70 2C
   A72E 32 2C 45 79 65 73  4680         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A73B 31 2C 45 79 65 6C  4681         .ascii  '1,Eyelids,'
        69 64 73 2C
   A745 31 2C 52 69 67 68  4682         .ascii  '1,Right hand,'
        74 20 68 61 6E 64
        2C
   A752 32 2C 45 79 65 73  4683         .ascii  '2,Eyes left,'
        20 6C 65 66 74 2C
   A75E 31 2C 36 2C 4D 75  4684         .ascii  '1,6,Munch,Mouth,'
        6E 63 68 2C 4D 6F
        75 74 68 2C
   A76E 31 2C 48 65 61 64  4685         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A77A 32 2C 48 65 61 64  4686         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A787 32 2C 4C 65 66 74  4687         .ascii  '2,Left arm,'
        20 61 72 6D 2C
   A792 32 2C 45 79 65 73  4688         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A79F 31 2C 45 79 65 6C  4689         .ascii  '1,Eyelids,'
        69 64 73 2C
   A7A9 31 2C 52 69 67 68  4690         .ascii  '1,Right arm,'
        74 20 61 72 6D 2C
   A7B5 32 2C 45 79 65 73  4691         .ascii  '2,Eyes left,'
        20 6C 65 66 74 2C
   A7C1 31 2C 32 2C 4A 61  4692         .ascii  '1,2,Jasper,Mouth,'
        73 70 65 72 2C 4D
        6F 75 74 68 2C
   A7D2 31 2C 48 65 61 64  4693         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A7DE 32 2C 48 65 61 64  4694         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A7EB 32 2C 48 65 61 64  4695         .ascii  '2,Head up,'
        20 75 70 2C
   A7F5 32 2C 45 79 65 73  4696         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A802 31 2C 45 79 65 6C  4697         .ascii  '1,Eyelids,'
        69 64 73 2C
   A80C 31 2C 48 61 6E 64  4698         .ascii  '1,Hands,'
        73 2C
   A814 32 2C 45 79 65 73  4699         .ascii  '2,Eyes left,'
        20 6C 65 66 74 2C
   A820 31 2C 34 2C 50 61  4700         .ascii  '1,4,Pasqually,Mouth-Mustache,'
        73 71 75 61 6C 6C
        79 2C 4D 6F 75 74
        68 2D 4D 75 73 74
        61 63 68 65 2C
   A83D 31 2C 48 65 61 64  4701         .ascii  '1,Head left,'
        20 6C 65 66 74 2C
   A849 32 2C 48 65 61 64  4702         .ascii  '2,Head right,'
        20 72 69 67 68 74
        2C
   A856 32 2C 4C 65 66 74  4703         .ascii  '2,Left arm,'
        20 61 72 6D 2C
   A861 32 2C 45 79 65 73  4704         .ascii  '2,Eyes right,'
        20 72 69 67 68 74
        2C
   A86E 31 2C 45 79 65 6C  4705         .ascii  '1,Eyelids,'
        69 64 73 2C
   A878 31 2C 52 69 67 68  4706         .ascii  '1,Right arm,'
        74 20 61 72 6D 2C
   A884 32 2C 45 79 65 73  4707         .ascii  '2,Eyes left,1,'
        20 6C 65 66 74 2C
        31 2C
                           4708 
   A892                    4709 LA855:
   A892 3C            [ 4] 4710         pshx
   A893 BD 86 D4      [ 6] 4711         jsr     L86C4           ; Reset boards 1-10
   A896 CE 10 80      [ 3] 4712         ldx     #0x1080
   A899 86 20         [ 2] 4713         ldaa    #0x20
   A89B A7 00         [ 4] 4714         staa    0,X
   A89D A7 04         [ 4] 4715         staa    4,X
   A89F A7 08         [ 4] 4716         staa    8,X
   A8A1 A7 0C         [ 4] 4717         staa    12,X
   A8A3 A7 10         [ 4] 4718         staa    16,X
   A8A5 38            [ 5] 4719         pulx
   A8A6 39            [ 5] 4720         rts
                           4721 
   A8A7                    4722 LA86A:
   A8A7 BD A3 6B      [ 6] 4723         jsr     LA32E           ; open curtains
                           4724 
   A8AA BD 8D F4      [ 6] 4725         jsr     LCDMSG1 
   A8AD 20 20 20 20 57 61  4726         .ascis  '    Warm-Up  '
        72 6D 2D 55 70 20
        A0
                           4727 
   A8BA BD 8D ED      [ 6] 4728         jsr     LCDMSG2 
   A8BD 43 75 72 74 61 69  4729         .ascis  'Curtains opening'
        6E 73 20 6F 70 65
        6E 69 6E E7
                           4730 
   A8CD C6 14         [ 2] 4731         ldab    #0x14
   A8CF BD 8C 40      [ 6] 4732         jsr     DLYSECSBY2      ; delay 10 sec
   A8D2                    4733 LA895:
   A8D2 BD A8 92      [ 6] 4734         jsr     LA855
   A8D5 C6 02         [ 2] 4735         ldab    #0x02
   A8D7 BD 8C 40      [ 6] 4736         jsr     DLYSECSBY2      ; delay 1 sec
   A8DA CE A6 9A      [ 3] 4737         ldx     #LA65D
   A8DD C6 05         [ 2] 4738         ldab    #0x05
   A8DF D7 12         [ 3] 4739         stab    TEMP1
   A8E1                    4740 LA8A4:
   A8E1 C6 08         [ 2] 4741         ldab    #0x08
   A8E3 D7 13         [ 3] 4742         stab    TEMP2
   A8E5 BD A9 7E      [ 6] 4743         jsr     LA941
   A8E8 BD A9 89      [ 6] 4744         jsr     LA94C
   A8EB C6 02         [ 2] 4745         ldab    #0x02
   A8ED BD 8C 40      [ 6] 4746         jsr     DLYSECSBY2      ; delay 1 sec
   A8F0                    4747 LA8B3:
   A8F0 BD A9 9B      [ 6] 4748         jsr     LA95E
   A8F3 A6 00         [ 4] 4749         ldaa    0,X     
   A8F5 80 30         [ 2] 4750         suba    #0x30
   A8F7 08            [ 3] 4751         inx
   A8F8 08            [ 3] 4752         inx
   A8F9 36            [ 3] 4753         psha
   A8FA 7C 00 4C      [ 6] 4754         inc     SYNCBRD
   A8FD 3C            [ 4] 4755         pshx
   A8FE BD 88 F5      [ 6] 4756         jsr     L88E5
   A901 38            [ 5] 4757         pulx
   A902 86 4F         [ 2] 4758         ldaa    #0x4F           ;'O'
   A904 C6 0C         [ 2] 4759         ldab    #0x0C
   A906 BD 8D C5      [ 6] 4760         jsr     L8DB5           ; display char here on LCD display
   A909 86 6E         [ 2] 4761         ldaa    #0x6E           ;'n'
   A90B C6 0D         [ 2] 4762         ldab    #0x0D
   A90D BD 8D C5      [ 6] 4763         jsr     L8DB5           ; display char here on LCD display
   A910 CC 20 0E      [ 3] 4764         ldd     #0x200E         ;' '
   A913 BD 8D C5      [ 6] 4765         jsr     L8DB5           ; display char here on LCD display
   A916 7A 00 4C      [ 6] 4766         dec     SYNCBRD
   A919 32            [ 4] 4767         pula
   A91A 36            [ 3] 4768         psha
   A91B C6 64         [ 2] 4769         ldab    #0x64
   A91D 3D            [10] 4770         mul
   A91E DD 23         [ 4] 4771         std     CDTIMR5
   A920                    4772 LA8E3:
   A920 DC 23         [ 4] 4773         ldd     CDTIMR5
   A922 26 FC         [ 3] 4774         bne     LA8E3  
   A924 BD 8E A5      [ 6] 4775         jsr     L8E95
   A927 81 0D         [ 2] 4776         cmpa    #0x0D
   A929 26 05         [ 3] 4777         bne     LA8F3  
   A92B BD A9 B2      [ 6] 4778         jsr     LA975           ; Wait for SCD Keypress
   A92E 20 10         [ 3] 4779         bra     LA903  
   A930                    4780 LA8F3:
   A930 81 01         [ 2] 4781         cmpa    #0x01
   A932 26 04         [ 3] 4782         bne     LA8FB  
   A934 32            [ 4] 4783         pula
   A935 7E A8 D2      [ 3] 4784         jmp     LA895
   A938                    4785 LA8FB:
   A938 81 02         [ 2] 4786         cmpa    #0x02
   A93A 26 04         [ 3] 4787         bne     LA903  
   A93C 32            [ 4] 4788         pula
   A93D 7E A9 72      [ 3] 4789         jmp     LA935
   A940                    4790 LA903:
   A940 3C            [ 4] 4791         pshx
   A941 BD 88 F5      [ 6] 4792         jsr     L88E5
   A944 38            [ 5] 4793         pulx
   A945 86 66         [ 2] 4794         ldaa    #0x66           ;'f'
   A947 C6 0D         [ 2] 4795         ldab    #0x0D
   A949 BD 8D C5      [ 6] 4796         jsr     L8DB5           ; display char here on LCD display
   A94C 86 66         [ 2] 4797         ldaa    #0x66           ;'f'
   A94E C6 0E         [ 2] 4798         ldab    #0x0E
   A950 BD 8D C5      [ 6] 4799         jsr     L8DB5           ; display char here on LCD display
   A953 32            [ 4] 4800         pula
   A954 C6 64         [ 2] 4801         ldab    #0x64
   A956 3D            [10] 4802         mul
   A957 DD 23         [ 4] 4803         std     CDTIMR5
   A959                    4804 LA91C:
   A959 DC 23         [ 4] 4805         ldd     CDTIMR5
   A95B 26 FC         [ 3] 4806         bne     LA91C  
   A95D BD A8 92      [ 6] 4807         jsr     LA855
   A960 7C 00 4B      [ 6] 4808         inc     SYNCCHAN
   A963 96 4B         [ 3] 4809         ldaa    SYNCCHAN
   A965 81 48         [ 2] 4810         cmpa    #0x48
   A967 25 87         [ 3] 4811         bcs     LA8B3  
   A969 96 4C         [ 3] 4812         ldaa    SYNCBRD
   A96B 81 34         [ 2] 4813         cmpa    #0x34
   A96D 27 03         [ 3] 4814         beq     LA935  
   A96F 7E A8 E1      [ 3] 4815         jmp     LA8A4
   A972                    4816 LA935:
   A972 C6 02         [ 2] 4817         ldab    #0x02
   A974 BD 8C 40      [ 6] 4818         jsr     DLYSECSBY2      ; delay 1 sec
   A977 BD 86 D4      [ 6] 4819         jsr     L86C4           ; Reset boards 1-10
   A97A BD A3 7E      [ 6] 4820         jsr     LA341           ; close curtains
   A97D 39            [ 5] 4821         rts
                           4822 
   A97E                    4823 LA941:
   A97E A6 00         [ 4] 4824         ldaa    0,X     
   A980 08            [ 3] 4825         inx
   A981 08            [ 3] 4826         inx
   A982 97 4C         [ 3] 4827         staa    SYNCBRD
   A984 86 40         [ 2] 4828         ldaa    #0x40
   A986 97 4B         [ 3] 4829         staa    SYNCCHAN
   A988 39            [ 5] 4830         rts
                           4831 
   A989                    4832 LA94C:
   A989 BD 8D 02      [ 6] 4833         jsr     L8CF2
   A98C                    4834 LA94F:
   A98C A6 00         [ 4] 4835         ldaa    0,X     
   A98E 08            [ 3] 4836         inx
   A98F 81 2C         [ 2] 4837         cmpa    #0x2C
   A991 27 07         [ 3] 4838         beq     LA95D  
   A993 36            [ 3] 4839         psha
   A994 BD 8E 80      [ 6] 4840         jsr     L8E70
   A997 32            [ 4] 4841         pula
   A998 20 F2         [ 3] 4842         bra     LA94F  
   A99A                    4843 LA95D:
   A99A 39            [ 5] 4844         rts
                           4845 
   A99B                    4846 LA95E:
   A99B BD 8D 13      [ 6] 4847         jsr     L8D03
   A99E 86 C0         [ 2] 4848         ldaa    #0xC0
   A9A0 BD 8E 5B      [ 6] 4849         jsr     L8E4B
   A9A3                    4850 LA966:
   A9A3 A6 00         [ 4] 4851         ldaa    0,X     
   A9A5 08            [ 3] 4852         inx
   A9A6 81 2C         [ 2] 4853         cmpa    #0x2C
   A9A8 27 07         [ 3] 4854         beq     LA974  
   A9AA 36            [ 3] 4855         psha
   A9AB BD 8E 80      [ 6] 4856         jsr     L8E70
   A9AE 32            [ 4] 4857         pula
   A9AF 20 F2         [ 3] 4858         bra     LA966  
   A9B1                    4859 LA974:
   A9B1 39            [ 5] 4860         rts
                           4861 
                           4862 ; Wait for SCD Keypress
   A9B2                    4863 LA975:
   A9B2 BD 8E A5      [ 6] 4864         jsr     L8E95
   A9B5 4D            [ 2] 4865         tsta
   A9B6 27 FA         [ 3] 4866         beq     LA975  
   A9B8 39            [ 5] 4867         rts
                           4868 
   A9B9                    4869 LA97C:
   A9B9 7F 00 60      [ 6] 4870         clr     (0x0060)
   A9BC FC 02 9C      [ 5] 4871         ldd     (0x029C)
   A9BF 1A 83 00 01   [ 5] 4872         cpd     #0x0001
   A9C3 27 0C         [ 3] 4873         beq     LA994  
   A9C5 1A 83 03 E8   [ 5] 4874         cpd     #0x03E8
   A9C9 2D 7D         [ 3] 4875         blt     LAA0B  
   A9CB 1A 83 04 4B   [ 5] 4876         cpd     #0x044B
   A9CF 22 77         [ 3] 4877         bhi     LAA0B  
   A9D1                    4878 LA994:
   A9D1 C6 40         [ 2] 4879         ldab    #0x40
   A9D3 D7 62         [ 3] 4880         stab    BTNLITES
   A9D5 BD FA F9      [ 6] 4881         jsr     BUTNLIT 
   A9D8 C6 64         [ 2] 4882         ldab    #0x64           ; delay 1 sec
   A9DA BD 8C 32      [ 6] 4883         jsr     DLYSECSBY100
   A9DD BD 86 D4      [ 6] 4884         jsr     L86C4           ; Reset boards 1-10
   A9E0 BD 8C F9      [ 6] 4885         jsr     L8CE9
                           4886 
   A9E3 BD 8D F4      [ 6] 4887         jsr     LCDMSG1 
   A9E6 20 20 20 20 20 53  4888         .ascis  '     STUDIO'
        54 55 44 49 CF
                           4889 
   A9F1 BD 8D ED      [ 6] 4890         jsr     LCDMSG2 
   A9F4 70 72 6F 67 72 61  4891         .ascis  'programming mode'
        6D 6D 69 6E 67 20
        6D 6F 64 E5
                           4892 
   AA04 BD A3 6B      [ 6] 4893         jsr     LA32E           ; open curtains
   AA07 BD 99 AE      [ 6] 4894         jsr     L999E
   AA0A BD 99 C1      [ 6] 4895         jsr     L99B1
   AA0D CE 20 00      [ 3] 4896         ldx     #0x2000
   AA10                    4897 LA9D3:
   AA10 18 CE 00 C0   [ 4] 4898         ldy     #0x00C0
   AA14                    4899 LA9D7:
   AA14 18 09         [ 4] 4900         dey
   AA16 26 0A         [ 3] 4901         bne     LA9E5  
   AA18 BD AA 31      [ 6] 4902         jsr     LA9F4
   AA1B 96 60         [ 3] 4903         ldaa    (0x0060)
   AA1D 26 29         [ 3] 4904         bne     LAA0B  
   AA1F CE 20 00      [ 3] 4905         ldx     #0x2000
   AA22                    4906 LA9E5:
   AA22 B6 10 A8      [ 4] 4907         ldaa    (0x10A8)
   AA25 84 01         [ 2] 4908         anda    #0x01
   AA27 27 EB         [ 3] 4909         beq     LA9D7  
   AA29 B6 10 A9      [ 4] 4910         ldaa    (0x10A9)
   AA2C A7 00         [ 4] 4911         staa    0,X     
   AA2E 08            [ 3] 4912         inx
   AA2F 20 DF         [ 3] 4913         bra     LA9D3
                           4914 
   AA31                    4915 LA9F4:
   AA31 CE 20 00      [ 3] 4916         ldx     #0x2000
   AA34 18 CE 10 80   [ 4] 4917         ldy     #0x1080
   AA38                    4918 LA9FB:
   AA38 A6 00         [ 4] 4919         ldaa    0,X     
   AA3A 18 A7 00      [ 5] 4920         staa    0,Y     
   AA3D 08            [ 3] 4921         inx
   AA3E 18 08         [ 4] 4922         iny
   AA40 18 08         [ 4] 4923         iny
   AA42 8C 20 10      [ 4] 4924         cpx     #0x2010
   AA45 25 F1         [ 3] 4925         bcs     LA9FB  
   AA47 39            [ 5] 4926         rts
   AA48                    4927 LAA0B:
   AA48 39            [ 5] 4928         rts
                           4929 
   AA49                    4930 LAA0C:
   AA49 CC 48 37      [ 3] 4931         ldd     #0x4837         ;'H'
   AA4C                    4932 LAA0F:
   AA4C BD 8D C5      [ 6] 4933         jsr     L8DB5           ; display char here on LCD display
   AA4F 39            [ 5] 4934         rts
                           4935 
   AA50                    4936 LAA13:
   AA50 CC 20 37      [ 3] 4937         ldd     #0x2037         ;' '
   AA53 20 F7         [ 3] 4938         bra     LAA0F
                           4939 
   AA55                    4940 LAA18:
   AA55 CC 42 0F      [ 3] 4941         ldd     #0x420F         ;'B'
   AA58 20 F2         [ 3] 4942         bra     LAA0F
                           4943 
   AA5A                    4944 LAA1D:
   AA5A CC 20 0F      [ 3] 4945         ldd     #0x200F         ;' '
   AA5D 20 ED         [ 3] 4946         bra     LAA0F
                           4947 
   AA5F                    4948 LAA22: 
   AA5F 7F 00 4F      [ 6] 4949         clr     (0x004F)
   AA62 CC 00 01      [ 3] 4950         ldd     #0x0001
   AA65 DD 1B         [ 4] 4951         std     CDTIMR1
   AA67 CE 20 00      [ 3] 4952         ldx     #0x2000
   AA6A                    4953 LAA2D:
   AA6A B6 10 A8      [ 4] 4954         ldaa    (0x10A8)
   AA6D 84 01         [ 2] 4955         anda    #0x01
   AA6F 27 F9         [ 3] 4956         beq     LAA2D  
   AA71 DC 1B         [ 4] 4957         ldd     CDTIMR1
   AA73 0F            [ 2] 4958         sei
   AA74 26 03         [ 3] 4959         bne     LAA3C  
   AA76 CE 20 00      [ 3] 4960         ldx     #0x2000
   AA79                    4961 LAA3C:
   AA79 B6 10 A9      [ 4] 4962         ldaa    (0x10A9)
   AA7C A7 00         [ 4] 4963         staa    0,X     
   AA7E 0E            [ 2] 4964         cli
   AA7F BD FA A3      [ 6] 4965         jsr     SERIALW      
   AA82 08            [ 3] 4966         inx
   AA83 7F 00 4F      [ 6] 4967         clr     (0x004F)
   AA86 CC 00 01      [ 3] 4968         ldd     #0x0001
   AA89 DD 1B         [ 4] 4969         std     CDTIMR1
   AA8B 8C 20 23      [ 4] 4970         cpx     #0x2023
   AA8E 26 DA         [ 3] 4971         bne     LAA2D  
   AA90 CE 20 00      [ 3] 4972         ldx     #0x2000
   AA93 7F 00 B7      [ 6] 4973         clr     (0x00B7)
   AA96                    4974 LAA59:
   AA96 A6 00         [ 4] 4975         ldaa    0,X     
   AA98 9B B7         [ 3] 4976         adda    (0x00B7)
   AA9A 97 B7         [ 3] 4977         staa    (0x00B7)
   AA9C 08            [ 3] 4978         inx
   AA9D 8C 20 22      [ 4] 4979         cpx     #0x2022
   AAA0 25 F4         [ 3] 4980         bcs     LAA59  
   AAA2 96 B7         [ 3] 4981         ldaa    (0x00B7)
   AAA4 88 FF         [ 2] 4982         eora    #0xFF
   AAA6 A1 00         [ 4] 4983         cmpa    0,X     
   AAA8 CE 20 00      [ 3] 4984         ldx     #0x2000
   AAAB A6 20         [ 4] 4985         ldaa    0x20,X
   AAAD 2B 03         [ 3] 4986         bmi     LAA75  
   AAAF 7E AA 5F      [ 3] 4987         jmp     LAA22
   AAB2                    4988 LAA75:
   AAB2 A6 00         [ 4] 4989         ldaa    0,X     
   AAB4 B7 10 80      [ 4] 4990         staa    (0x1080)
   AAB7 08            [ 3] 4991         inx
   AAB8 A6 00         [ 4] 4992         ldaa    0,X     
   AABA B7 10 82      [ 4] 4993         staa    (0x1082)
   AABD 08            [ 3] 4994         inx
   AABE A6 00         [ 4] 4995         ldaa    0,X     
   AAC0 B7 10 84      [ 4] 4996         staa    (0x1084)
   AAC3 08            [ 3] 4997         inx
   AAC4 A6 00         [ 4] 4998         ldaa    0,X     
   AAC6 B7 10 86      [ 4] 4999         staa    (0x1086)
   AAC9 08            [ 3] 5000         inx
   AACA A6 00         [ 4] 5001         ldaa    0,X     
   AACC B7 10 88      [ 4] 5002         staa    (0x1088)
   AACF 08            [ 3] 5003         inx
   AAD0 A6 00         [ 4] 5004         ldaa    0,X     
   AAD2 B7 10 8A      [ 4] 5005         staa    (0x108A)
   AAD5 08            [ 3] 5006         inx
   AAD6 A6 00         [ 4] 5007         ldaa    0,X     
   AAD8 B7 10 8C      [ 4] 5008         staa    (0x108C)
   AADB 08            [ 3] 5009         inx
   AADC A6 00         [ 4] 5010         ldaa    0,X     
   AADE B7 10 8E      [ 4] 5011         staa    (0x108E)
   AAE1 08            [ 3] 5012         inx
   AAE2 A6 00         [ 4] 5013         ldaa    0,X     
   AAE4 B7 10 90      [ 4] 5014         staa    (0x1090)
   AAE7 08            [ 3] 5015         inx
   AAE8 A6 00         [ 4] 5016         ldaa    0,X     
   AAEA B7 10 92      [ 4] 5017         staa    (0x1092)
   AAED 08            [ 3] 5018         inx
   AAEE A6 00         [ 4] 5019         ldaa    0,X     
   AAF0 8A 80         [ 2] 5020         oraa    #0x80
   AAF2 B7 10 94      [ 4] 5021         staa    (0x1094)
   AAF5 08            [ 3] 5022         inx
   AAF6 A6 00         [ 4] 5023         ldaa    0,X     
   AAF8 8A 01         [ 2] 5024         oraa    #0x01
   AAFA B7 10 96      [ 4] 5025         staa    (0x1096)
   AAFD 08            [ 3] 5026         inx
   AAFE A6 00         [ 4] 5027         ldaa    0,X     
   AB00 B7 10 98      [ 4] 5028         staa    (0x1098)
   AB03 08            [ 3] 5029         inx
   AB04 A6 00         [ 4] 5030         ldaa    0,X     
   AB06 B7 10 9A      [ 4] 5031         staa    (0x109A)
   AB09 08            [ 3] 5032         inx
   AB0A A6 00         [ 4] 5033         ldaa    0,X     
   AB0C B7 10 9C      [ 4] 5034         staa    (0x109C)
   AB0F 08            [ 3] 5035         inx
   AB10 A6 00         [ 4] 5036         ldaa    0,X     
   AB12 B7 10 9E      [ 4] 5037         staa    (0x109E)
   AB15 7E AA 5F      [ 3] 5038         jmp     LAA22
                           5039 
   AB18                    5040 LAADB:
   AB18 7F 10 98      [ 6] 5041         clr     (0x1098)
   AB1B 7F 10 9A      [ 6] 5042         clr     (0x109A)
   AB1E 7F 10 9C      [ 6] 5043         clr     (0x109C)
   AB21 7F 10 9E      [ 6] 5044         clr     (0x109E)
   AB24 39            [ 5] 5045         rts
   AB25                    5046 LAAE8:
   AB25 CE 04 2C      [ 3] 5047         ldx     #0x042C
   AB28 C6 10         [ 2] 5048         ldab    #0x10
   AB2A                    5049 LAAED:
   AB2A 5D            [ 2] 5050         tstb
   AB2B 27 12         [ 3] 5051         beq     LAB02  
   AB2D A6 00         [ 4] 5052         ldaa    0,X     
   AB2F 81 30         [ 2] 5053         cmpa    #0x30
   AB31 25 0D         [ 3] 5054         bcs     LAB03  
   AB33 81 39         [ 2] 5055         cmpa    #0x39
   AB35 22 09         [ 3] 5056         bhi     LAB03  
   AB37 08            [ 3] 5057         inx
   AB38 08            [ 3] 5058         inx
   AB39 08            [ 3] 5059         inx
   AB3A 8C 04 59      [ 4] 5060         cpx     #0x0459
   AB3D 23 EB         [ 3] 5061         bls     LAAED  
   AB3F                    5062 LAB02:
   AB3F 39            [ 5] 5063         rts
                           5064 
   AB40                    5065 LAB03:
   AB40 5A            [ 2] 5066         decb
   AB41 3C            [ 4] 5067         pshx
   AB42                    5068 LAB05:
   AB42 A6 03         [ 4] 5069         ldaa    3,X     
   AB44 A7 00         [ 4] 5070         staa    0,X     
   AB46 08            [ 3] 5071         inx
   AB47 8C 04 5C      [ 4] 5072         cpx     #0x045C
   AB4A 25 F6         [ 3] 5073         bcs     LAB05  
   AB4C 86 FF         [ 2] 5074         ldaa    #0xFF
   AB4E B7 04 59      [ 4] 5075         staa    (0x0459)
   AB51 38            [ 5] 5076         pulx
   AB52 20 D6         [ 3] 5077         bra     LAAED
                           5078 
                           5079 ; erase revalid tape section in EEPROM
   AB54                    5080 LAB17:
   AB54 CE 04 2C      [ 3] 5081         ldx     #0x042C
   AB57 86 FF         [ 2] 5082         ldaa    #0xFF
   AB59                    5083 LAB1C:
   AB59 A7 00         [ 4] 5084         staa    0,X     
   AB5B 08            [ 3] 5085         inx
   AB5C 8C 04 5C      [ 4] 5086         cpx     #0x045C
   AB5F 25 F8         [ 3] 5087         bcs     LAB1C
   AB61 39            [ 5] 5088         rts
                           5089 
   AB62                    5090 LAB25:
   AB62 CE 04 2C      [ 3] 5091         ldx     #0x042C
   AB65                    5092 LAB28:
   AB65 A6 00         [ 4] 5093         ldaa    0,X     
   AB67 81 30         [ 2] 5094         cmpa    #0x30
   AB69 25 17         [ 3] 5095         bcs     LAB45  
   AB6B 81 39         [ 2] 5096         cmpa    #0x39
   AB6D 22 13         [ 3] 5097         bhi     LAB45  
   AB6F 08            [ 3] 5098         inx
   AB70 08            [ 3] 5099         inx
   AB71 08            [ 3] 5100         inx
   AB72 8C 04 5C      [ 4] 5101         cpx     #0x045C
   AB75 25 EE         [ 3] 5102         bcs     LAB28  
   AB77 86 FF         [ 2] 5103         ldaa    #0xFF
   AB79 B7 04 2C      [ 4] 5104         staa    (0x042C)
   AB7C BD AB 25      [ 6] 5105         jsr     LAAE8
   AB7F CE 04 59      [ 3] 5106         ldx     #0x0459
   AB82                    5107 LAB45:
   AB82 39            [ 5] 5108         rts
                           5109 
   AB83                    5110 LAB46:
   AB83 B6 02 99      [ 4] 5111         ldaa    (0x0299)
   AB86 A7 00         [ 4] 5112         staa    0,X     
   AB88 B6 02 9A      [ 4] 5113         ldaa    (0x029A)
   AB8B A7 01         [ 4] 5114         staa    1,X     
   AB8D B6 02 9B      [ 4] 5115         ldaa    (0x029B)
   AB90 A7 02         [ 4] 5116         staa    2,X     
   AB92 39            [ 5] 5117         rts
                           5118 
   AB93                    5119 LAB56:
   AB93 CE 04 2C      [ 3] 5120         ldx     #0x042C
   AB96                    5121 LAB59:
   AB96 B6 02 99      [ 4] 5122         ldaa    (0x0299)
   AB99 A1 00         [ 4] 5123         cmpa    0,X     
   AB9B 26 10         [ 3] 5124         bne     LAB70  
   AB9D B6 02 9A      [ 4] 5125         ldaa    (0x029A)
   ABA0 A1 01         [ 4] 5126         cmpa    1,X     
   ABA2 26 09         [ 3] 5127         bne     LAB70  
   ABA4 B6 02 9B      [ 4] 5128         ldaa    (0x029B)
   ABA7 A1 02         [ 4] 5129         cmpa    2,X     
   ABA9 26 02         [ 3] 5130         bne     LAB70  
   ABAB 20 0A         [ 3] 5131         bra     LAB7A  
   ABAD                    5132 LAB70:
   ABAD 08            [ 3] 5133         inx
   ABAE 08            [ 3] 5134         inx
   ABAF 08            [ 3] 5135         inx
   ABB0 8C 04 5C      [ 4] 5136         cpx     #0x045C
   ABB3 25 E1         [ 3] 5137         bcs     LAB59  
   ABB5 0D            [ 2] 5138         sec
   ABB6 39            [ 5] 5139         rts
                           5140 
   ABB7                    5141 LAB7A:
   ABB7 0C            [ 2] 5142         clc
   ABB8 39            [ 5] 5143         rts
                           5144 
                           5145 ;show re-valid tapes
   ABB9                    5146 LAB7C:
   ABB9 CE 04 2C      [ 3] 5147         ldx     #0x042C
   ABBC                    5148 LAB7F:
   ABBC A6 00         [ 4] 5149         ldaa    0,X     
   ABBE 81 30         [ 2] 5150         cmpa    #0x30
   ABC0 25 1E         [ 3] 5151         bcs     LABA3  
   ABC2 81 39         [ 2] 5152         cmpa    #0x39
   ABC4 22 1A         [ 3] 5153         bhi     LABA3  
   ABC6 BD FA A3      [ 6] 5154         jsr     SERIALW      
   ABC9 08            [ 3] 5155         inx
   ABCA A6 00         [ 4] 5156         ldaa    0,X     
   ABCC BD FA A3      [ 6] 5157         jsr     SERIALW      
   ABCF 08            [ 3] 5158         inx
   ABD0 A6 00         [ 4] 5159         ldaa    0,X     
   ABD2 BD FA A3      [ 6] 5160         jsr     SERIALW      
   ABD5 08            [ 3] 5161         inx
   ABD6 86 20         [ 2] 5162         ldaa    #0x20
   ABD8 BD FA A3      [ 6] 5163         jsr     SERIALW      
   ABDB 8C 04 5C      [ 4] 5164         cpx     #0x045C
   ABDE 25 DC         [ 3] 5165         bcs     LAB7F  
   ABE0                    5166 LABA3:
   ABE0 86 0D         [ 2] 5167         ldaa    #0x0D
   ABE2 BD FA A3      [ 6] 5168         jsr     SERIALW      
   ABE5 86 0A         [ 2] 5169         ldaa    #0x0A
   ABE7 BD FA A3      [ 6] 5170         jsr     SERIALW      
   ABEA 39            [ 5] 5171         rts
                           5172 
   ABEB                    5173 LABAE:
   ABEB 7F 00 4A      [ 6] 5174         clr     SYNCBYTE
   ABEE CC 00 64      [ 3] 5175         ldd     #0x0064
   ABF1 DD 23         [ 4] 5176         std     CDTIMR5
   ABF3                    5177 LABB6:
   ABF3 96 4A         [ 3] 5178         ldaa    SYNCBYTE
   ABF5 26 08         [ 3] 5179         bne     LABC2  
   ABF7 BD 9B 29      [ 6] 5180         jsr     L9B19           ; do the random motions if enabled
   ABFA DC 23         [ 4] 5181         ldd     CDTIMR5
   ABFC 26 F5         [ 3] 5182         bne     LABB6  
   ABFE                    5183 LABC1:
   ABFE 39            [ 5] 5184         rts
                           5185 
   ABFF                    5186 LABC2:
   ABFF 81 31         [ 2] 5187         cmpa    #0x31
   AC01 26 04         [ 3] 5188         bne     LABCA  
   AC03 BD AB 54      [ 6] 5189         jsr     LAB17
   AC06 39            [ 5] 5190         rts
                           5191 
   AC07                    5192 LABCA:
   AC07 20 F5         [ 3] 5193         bra     LABC1  
                           5194 
                           5195 ; TOC1 timer handler
                           5196 ;
                           5197 ; Timer is running at:
                           5198 ; EXTAL = 16Mhz
                           5199 ; E Clk = 4Mhz
                           5200 ; Timer Prescaler = /16 = 250Khz
                           5201 ; Timer Period = 4us
                           5202 ; T1OC is set to previous value +625
                           5203 ; So, this routine is called every 2.5ms
                           5204 ;
   AC09                    5205 LABCC:
   AC09 DC 10         [ 4] 5206         ldd     T1NXT           ; get ready for next time
   AC0B C3 02 71      [ 4] 5207         addd    #0x0271         ; add 625
   AC0E FD 10 16      [ 5] 5208         std     TOC1  
   AC11 DD 10         [ 4] 5209         std     T1NXT
                           5210 
   AC13 86 80         [ 2] 5211         ldaa    #0x80
   AC15 B7 10 23      [ 4] 5212         staa    TFLG1           ; clear timer1 flag
                           5213 
                           5214 ; Some blinking SPECIAL button every half second,
                           5215 ; if 0x0078 is non zero
                           5216 
   AC18 7D 00 78      [ 6] 5217         tst     (0x0078)        ; if 78 is zero, skip ahead
   AC1B 27 1C         [ 3] 5218         beq     LABFC           ; else do some blinking button lights
   AC1D DC 25         [ 4] 5219         ldd     (0x0025)        ; else inc 25/26
   AC1F C3 00 01      [ 4] 5220         addd    #0x0001
   AC22 DD 25         [ 4] 5221         std     (0x0025)
   AC24 1A 83 00 C8   [ 5] 5222         cpd     #0x00C8         ; is it 200?
   AC28 26 0F         [ 3] 5223         bne     LABFC           ; no, keep going
   AC2A 7F 00 25      [ 6] 5224         clr     (0x0025)        ; reset 25/26
   AC2D 7F 00 26      [ 6] 5225         clr     (0x0026)
   AC30 D6 62         [ 3] 5226         ldab    BTNLITES        ; and toggle bit 3 of 62
   AC32 C8 08         [ 2] 5227         eorb    #0x08
   AC34 D7 62         [ 3] 5228         stab    BTNLITES
   AC36 BD FA F9      [ 6] 5229         jsr     BUTNLIT         ; and toggle the "special" button light
                           5230 
                           5231 ; 
   AC39                    5232 LABFC:
   AC39 7C 00 6F      [ 6] 5233         inc     (0x006F)        ; count every 2.5ms
   AC3C 96 6F         [ 3] 5234         ldaa    (0x006F)
   AC3E 81 28         [ 2] 5235         cmpa    #0x28           ; is it 40 intervals? (0.1 sec?)
   AC40 25 42         [ 3] 5236         bcs     LAC47           ; if not yet, jump ahead
   AC42 7F 00 6F      [ 6] 5237         clr     (0x006F)        ; clear it 2.5ms counter
   AC45 7D 00 63      [ 6] 5238         tst     (0x0063)        ; decrement 0.1s counter here
   AC48 27 03         [ 3] 5239         beq     LAC10           ; if it's not already zero
   AC4A 7A 00 63      [ 6] 5240         dec     (0x0063)
                           5241 
                           5242 ; staggered counters - here every 100ms
                           5243 
                           5244 ; 0x0070 counts from 250 to 1, period is 25 secs
   AC4D                    5245 LAC10:
   AC4D 96 70         [ 3] 5246         ldaa    OFFCNT1         ; decrement 0.1s counter here
   AC4F 4A            [ 2] 5247         deca
   AC50 97 70         [ 3] 5248         staa    OFFCNT1
   AC52 26 04         [ 3] 5249         bne     LAC1B       
   AC54 86 FA         [ 2] 5250         ldaa    #0xFA           ; 250
   AC56 97 70         [ 3] 5251         staa    OFFCNT1
                           5252 
                           5253 ; 0x0071 counts from 230 to 1, period is 23 secs
   AC58                    5254 LAC1B:
   AC58 96 71         [ 3] 5255         ldaa    OFFCNT2
   AC5A 4A            [ 2] 5256         deca
   AC5B 97 71         [ 3] 5257         staa    OFFCNT2
   AC5D 26 04         [ 3] 5258         bne     LAC26  
   AC5F 86 E6         [ 2] 5259         ldaa    #0xE6           ; 230
   AC61 97 71         [ 3] 5260         staa    OFFCNT2
                           5261 
                           5262 ; 0x0072 counts from 210 to 1, period is 21 secs
   AC63                    5263 LAC26:
   AC63 96 72         [ 3] 5264         ldaa    OFFCNT3
   AC65 4A            [ 2] 5265         deca
   AC66 97 72         [ 3] 5266         staa    OFFCNT3
   AC68 26 04         [ 3] 5267         bne     LAC31  
   AC6A 86 D2         [ 2] 5268         ldaa    #0xD2           ; 210
   AC6C 97 72         [ 3] 5269         staa    OFFCNT3
                           5270 
                           5271 ; 0x0073 counts from 190 to 1, period is 19 secs
   AC6E                    5272 LAC31:
   AC6E 96 73         [ 3] 5273         ldaa    OFFCNT4
   AC70 4A            [ 2] 5274         deca
   AC71 97 73         [ 3] 5275         staa    OFFCNT4
   AC73 26 04         [ 3] 5276         bne     LAC3C  
   AC75 86 BE         [ 2] 5277         ldaa    #0xBE           ; 190
   AC77 97 73         [ 3] 5278         staa    OFFCNT4
                           5279 
                           5280 ; 0x0074 counts from 170 to 1, period is 17 secs
   AC79                    5281 LAC3C:
   AC79 96 74         [ 3] 5282         ldaa    OFFCNT5
   AC7B 4A            [ 2] 5283         deca
   AC7C 97 74         [ 3] 5284         staa    OFFCNT5
   AC7E 26 04         [ 3] 5285         bne     LAC47  
   AC80 86 AA         [ 2] 5286         ldaa    #0xAA           ; 170
   AC82 97 74         [ 3] 5287         staa    OFFCNT5
                           5288 
                           5289 ; back to 2.5ms period here
                           5290 
   AC84                    5291 LAC47:
   AC84 96 27         [ 3] 5292         ldaa    T30MS
   AC86 4C            [ 2] 5293         inca
   AC87 97 27         [ 3] 5294         staa    T30MS
   AC89 81 0C         [ 2] 5295         cmpa    #0x0C           ; 12 = 30ms?
   AC8B 23 09         [ 3] 5296         bls     LAC59  
   AC8D 7F 00 27      [ 6] 5297         clr     T30MS
                           5298 
                           5299 ; do these two tasks every 30ms
   AC90 BD 8E D6      [ 6] 5300         jsr     L8EC6           ; Scan SCD keys
   AC93 BD 8F 22      [ 6] 5301         jsr     L8F12           ; Scan Front Panel Switches
                           5302 
                           5303 ; back to every 2.5ms here
                           5304 ; LCD update???
                           5305 
   AC96                    5306 LAC59:
   AC96 96 43         [ 3] 5307         ldaa    LCDPEND
   AC98 27 55         [ 3] 5308         beq     LACB2  
   AC9A DE 44         [ 4] 5309         ldx     LCDRPTR
   AC9C A6 00         [ 4] 5310         ldaa    0,X     
   AC9E 27 23         [ 3] 5311         beq     LAC86  
   ACA0 B7 10 00      [ 4] 5312         staa    PORTA  
   ACA3 B6 10 02      [ 4] 5313         ldaa    PORTG  
   ACA6 84 F3         [ 2] 5314         anda    #0xF3
   ACA8 B7 10 02      [ 4] 5315         staa    PORTG  
   ACAB 84 FD         [ 2] 5316         anda    #0xFD
   ACAD B7 10 02      [ 4] 5317         staa    PORTG  
   ACB0 8A 02         [ 2] 5318         oraa    #0x02
   ACB2 B7 10 02      [ 4] 5319         staa    PORTG  
   ACB5 08            [ 3] 5320         inx
   ACB6 08            [ 3] 5321         inx
   ACB7 8C 05 80      [ 4] 5322         cpx     #0x0580
   ACBA 25 03         [ 3] 5323         bcs     LAC82  
   ACBC CE 05 00      [ 3] 5324         ldx     #0x0500
   ACBF                    5325 LAC82:
   ACBF DF 44         [ 4] 5326         stx     LCDRPTR
   ACC1 20 2C         [ 3] 5327         bra     LACB2  
   ACC3                    5328 LAC86:
   ACC3 A6 01         [ 4] 5329         ldaa    1,X     
   ACC5 27 25         [ 3] 5330         beq     LACAF  
   ACC7 B7 10 00      [ 4] 5331         staa    PORTA  
   ACCA B6 10 02      [ 4] 5332         ldaa    PORTG  
   ACCD 84 FB         [ 2] 5333         anda    #0xFB
   ACCF 8A 08         [ 2] 5334         oraa    #0x08
   ACD1 B7 10 02      [ 4] 5335         staa    PORTG  
   ACD4 84 FD         [ 2] 5336         anda    #0xFD
   ACD6 B7 10 02      [ 4] 5337         staa    PORTG  
   ACD9 8A 02         [ 2] 5338         oraa    #0x02
   ACDB B7 10 02      [ 4] 5339         staa    PORTG  
   ACDE 08            [ 3] 5340         inx
   ACDF 08            [ 3] 5341         inx
   ACE0 8C 05 80      [ 4] 5342         cpx     #0x0580
   ACE3 25 03         [ 3] 5343         bcs     LACAB  
   ACE5 CE 05 00      [ 3] 5344         ldx     #0x0500
   ACE8                    5345 LACAB:
   ACE8 DF 44         [ 4] 5346         stx     LCDRPTR
   ACEA 20 03         [ 3] 5347         bra     LACB2  
   ACEC                    5348 LACAF:
   ACEC 7F 00 43      [ 6] 5349         clr     LCDPEND
                           5350 
                           5351 ; divide by 4
   ACEF                    5352 LACB2:
   ACEF 96 4F         [ 3] 5353         ldaa    (0x004F)
   ACF1 4C            [ 2] 5354         inca
   ACF2 97 4F         [ 3] 5355         staa    (0x004F)
   ACF4 81 04         [ 2] 5356         cmpa    #0x04
   ACF6 26 30         [ 3] 5357         bne     LACEB  
   ACF8 7F 00 4F      [ 6] 5358         clr     (0x004F)
                           5359 
                           5360 ; here every 10ms
                           5361 ; Five big countdown timers available here
                           5362 ; up to 655.35 seconds each
                           5363 
   ACFB DC 1B         [ 4] 5364         ldd     CDTIMR1         ; countdown 0x001B/1C every 10ms
   ACFD 27 05         [ 3] 5365         beq     LACC7           ; if not already 0
   ACFF 83 00 01      [ 4] 5366         subd    #0x0001
   AD02 DD 1B         [ 4] 5367         std     CDTIMR1
                           5368 
   AD04                    5369 LACC7:
   AD04 DC 1D         [ 4] 5370         ldd     CDTIMR2         ; same with 0x001D/1E
   AD06 27 05         [ 3] 5371         beq     LACD0  
   AD08 83 00 01      [ 4] 5372         subd    #0x0001
   AD0B DD 1D         [ 4] 5373         std     CDTIMR2
                           5374 
   AD0D                    5375 LACD0:
   AD0D DC 1F         [ 4] 5376         ldd     CDTIMR3         ; same with 0x001F/20
   AD0F 27 05         [ 3] 5377         beq     LACD9  
   AD11 83 00 01      [ 4] 5378         subd    #0x0001
   AD14 DD 1F         [ 4] 5379         std     CDTIMR3
                           5380 
   AD16                    5381 LACD9:
   AD16 DC 21         [ 4] 5382         ldd     CDTIMR4         ; same with 0x0021/22
   AD18 27 05         [ 3] 5383         beq     LACE2  
   AD1A 83 00 01      [ 4] 5384         subd    #0x0001
   AD1D DD 21         [ 4] 5385         std     CDTIMR4
                           5386 
   AD1F                    5387 LACE2:
   AD1F DC 23         [ 4] 5388         ldd     CDTIMR5         ; same with 0x0023/24
   AD21 27 05         [ 3] 5389         beq     LACEB  
   AD23 83 00 01      [ 4] 5390         subd    #0x0001
   AD26 DD 23         [ 4] 5391         std     CDTIMR5
                           5392 
                           5393 ; every other time through this, setup a task switch?
   AD28                    5394 LACEB:
   AD28 96 B0         [ 3] 5395         ldaa    (TSCNT)
   AD2A 88 01         [ 2] 5396         eora    #0x01
   AD2C 97 B0         [ 3] 5397         staa    (TSCNT)
   AD2E 27 18         [ 3] 5398         beq     LAD0B  
                           5399 
   AD30 BF 01 3C      [ 5] 5400         sts     (0x013C)        ; switch stacks???
   AD33 BE 01 3E      [ 5] 5401         lds     (0x013E)
   AD36 DC 10         [ 4] 5402         ldd     T1NXT
   AD38 83 01 F4      [ 4] 5403         subd    #0x01F4         ; 625-500 = 125?
   AD3B FD 10 18      [ 5] 5404         std     TOC2            ; set this TOC2 to happen 0.5ms
   AD3E 86 40         [ 2] 5405         ldaa    #0x40           ; after the current TOC1 but before the next TOC1
   AD40 B7 10 23      [ 4] 5406         staa    TFLG1           ; clear timer2 irq flag, just in case?
   AD43 86 C0         [ 2] 5407         ldaa    #0xC0           ;
   AD45 B7 10 22      [ 4] 5408         staa    TMSK1           ; enable TOC1 and TOC2
   AD48                    5409 LAD0B:
   AD48 3B            [12] 5410         rti
                           5411 
                           5412 ; TOC2 Timer handler and SWI handler
   AD49                    5413 LAD0C:
   AD49 86 40         [ 2] 5414         ldaa    #0x40
   AD4B B7 10 23      [ 4] 5415         staa    TFLG1           ; clear timer2 flag
   AD4E BF 01 3E      [ 5] 5416         sts     (0x013E)        ; switch stacks back???
   AD51 BE 01 3C      [ 5] 5417         lds     (0x013C)
   AD54 86 80         [ 2] 5418         ldaa    #0x80
   AD56 B7 10 22      [ 4] 5419         staa    TMSK1           ; enable TOC1 only
   AD59 3B            [12] 5420         rti
                           5421 
                           5422 ; Secondary task??
                           5423 
   AD5A                    5424 TASK2:
   AD5A 7D 04 2A      [ 6] 5425         tst     (0x042A)
   AD5D 27 35         [ 3] 5426         beq     LAD57
   AD5F 96 B6         [ 3] 5427         ldaa    (0x00B6)
   AD61 26 03         [ 3] 5428         bne     LAD29
   AD63 3F            [14] 5429         swi
   AD64 20 F4         [ 3] 5430         bra     TASK2
   AD66                    5431 LAD29:
   AD66 7F 00 B6      [ 6] 5432         clr     (0x00B6)
   AD69 C6 04         [ 2] 5433         ldab    #0x04
   AD6B                    5434 LAD2E:
   AD6B 37            [ 3] 5435         pshb
   AD6C CE AD 79      [ 3] 5436         ldx     #LAD3C
   AD6F BD 8A 2A      [ 6] 5437         jsr     L8A1A  
   AD72 3F            [14] 5438         swi
   AD73 33            [ 4] 5439         pulb
   AD74 5A            [ 2] 5440         decb
   AD75 26 F4         [ 3] 5441         bne     LAD2E  
   AD77 20 E1         [ 3] 5442         bra     TASK2
                           5443 
   AD79                    5444 LAD3C:
   AD79 53 31 00           5445         .asciz     'S1'
                           5446 
   AD7C FC 02 9C      [ 5] 5447         ldd     (0x029C)
   AD7F 1A 83 00 01   [ 5] 5448         cpd     #0x0001         ; 1
   AD83 27 0C         [ 3] 5449         beq     LAD54  
   AD85 1A 83 03 E8   [ 5] 5450         cpd     #0x03E8         ; 1000
   AD89 2D 09         [ 3] 5451         blt     LAD57  
   AD8B 1A 83 04 4B   [ 5] 5452         cpd     #0x044B         ; 1099
   AD8F 22 03         [ 3] 5453         bhi     LAD57  
   AD91                    5454 LAD54:
   AD91 3F            [14] 5455         swi
   AD92 20 C6         [ 3] 5456         bra     TASK2
   AD94                    5457 LAD57:
   AD94 7F 00 B3      [ 6] 5458         clr     (0x00B3)
   AD97 BD AD BB      [ 6] 5459         jsr     LAD7E
   AD9A BD AD DD      [ 6] 5460         jsr     LADA0
   AD9D 25 BB         [ 3] 5461         bcs     TASK2
   AD9F C6 0A         [ 2] 5462         ldab    #0x0A
   ADA1 BD AE 50      [ 6] 5463         jsr     LAE13
   ADA4 BD AD EB      [ 6] 5464         jsr     LADAE
   ADA7 25 B1         [ 3] 5465         bcs     TASK2
   ADA9 C6 14         [ 2] 5466         ldab    #0x14
   ADAB BD AE 50      [ 6] 5467         jsr     LAE13
   ADAE BD AD F3      [ 6] 5468         jsr     LADB6
   ADB1 25 A7         [ 3] 5469         bcs     TASK2
   ADB3                    5470 LAD76:
   ADB3 BD AD F5      [ 6] 5471         jsr     LADB8
   ADB6 0D            [ 2] 5472         sec
   ADB7 25 A1         [ 3] 5473         bcs     TASK2
   ADB9 20 F8         [ 3] 5474         bra     LAD76
   ADBB                    5475 LAD7E:
   ADBB CE AE 5B      [ 3] 5476         ldx     #LAE1E          ;+++
   ADBE BD 8A 2A      [ 6] 5477         jsr     L8A1A  
   ADC1 C6 1E         [ 2] 5478         ldab    #0x1E
   ADC3 BD AE 50      [ 6] 5479         jsr     LAE13
   ADC6 CE AE 5F      [ 3] 5480         ldx     #LAE22          ;ATH
   ADC9 BD 8A 2A      [ 6] 5481         jsr     L8A1A  
   ADCC C6 1E         [ 2] 5482         ldab    #0x1E
   ADCE BD AE 50      [ 6] 5483         jsr     LAE13
   ADD1 CE AE 64      [ 3] 5484         ldx     #LAE27          ;ATZ
   ADD4 BD 8A 2A      [ 6] 5485         jsr     L8A1A  
   ADD7 C6 1E         [ 2] 5486         ldab    #0x1E
   ADD9 BD AE 50      [ 6] 5487         jsr     LAE13
   ADDC 39            [ 5] 5488         rts
   ADDD                    5489 LADA0:
   ADDD BD B2 1A      [ 6] 5490         jsr     LB1DD
   ADE0 25 FB         [ 3] 5491         bcs     LADA0  
   ADE2 BD B2 8C      [ 6] 5492         jsr     LB24F
                           5493 
   ADE5 52 49 4E 47 00     5494         .asciz  'RING'
                           5495 
   ADEA 39            [ 5] 5496         rts
                           5497 
   ADEB                    5498 LADAE:
   ADEB CE AE 69      [ 3] 5499         ldx     #LAE2C
   ADEE BD 8A 2A      [ 6] 5500         jsr     L8A1A           ;ATA
   ADF1 0C            [ 2] 5501         clc
   ADF2 39            [ 5] 5502         rts
   ADF3                    5503 LADB6:
   ADF3 0C            [ 2] 5504         clc
   ADF4 39            [ 5] 5505         rts
                           5506 
   ADF5                    5507 LADB8:
   ADF5 BD B2 0F      [ 6] 5508         jsr     LB1D2
   ADF8 BD AE 6E      [ 6] 5509         jsr     LAE31
   ADFB 86 01         [ 2] 5510         ldaa    #0x01
   ADFD 97 B3         [ 3] 5511         staa    (0x00B3)
   ADFF BD B2 1A      [ 6] 5512         jsr     LB1DD
   AE02 BD B2 AE      [ 6] 5513         jsr     LB271
   AE05 36            [ 3] 5514         psha
   AE06 BD B2 FD      [ 6] 5515         jsr     LB2C0
   AE09 32            [ 4] 5516         pula
   AE0A 81 01         [ 2] 5517         cmpa    #0x01
   AE0C 26 08         [ 3] 5518         bne     LADD9  
   AE0E CE B2 D2      [ 3] 5519         ldx     #LB295
   AE11 BD 8A 2A      [ 6] 5520         jsr     L8A1A           ;'You have selected #1'
   AE14 20 31         [ 3] 5521         bra     LAE0A  
   AE16                    5522 LADD9:
   AE16 81 02         [ 2] 5523         cmpa    #0x02
   AE18 26 00         [ 3] 5524         bne     LADDD  
   AE1A                    5525 LADDD:
   AE1A 81 03         [ 2] 5526         cmpa    #0x03
   AE1C 26 00         [ 3] 5527         bne     LADE1  
   AE1E                    5528 LADE1:
   AE1E 81 04         [ 2] 5529         cmpa    #0x04
   AE20 26 00         [ 3] 5530         bne     LADE5  
   AE22                    5531 LADE5:
   AE22 81 05         [ 2] 5532         cmpa    #0x05
   AE24 26 00         [ 3] 5533         bne     LADE9  
   AE26                    5534 LADE9:
   AE26 81 06         [ 2] 5535         cmpa    #0x06
   AE28 26 00         [ 3] 5536         bne     LADED  
   AE2A                    5537 LADED:
   AE2A 81 07         [ 2] 5538         cmpa    #0x07
   AE2C 26 00         [ 3] 5539         bne     LADF1  
   AE2E                    5540 LADF1:
   AE2E 81 08         [ 2] 5541         cmpa    #0x08
   AE30 26 00         [ 3] 5542         bne     LADF5  
   AE32                    5543 LADF5:
   AE32 81 09         [ 2] 5544         cmpa    #0x09
   AE34 26 00         [ 3] 5545         bne     LADF9  
   AE36                    5546 LADF9:
   AE36 81 0A         [ 2] 5547         cmpa    #0x0A
   AE38 26 00         [ 3] 5548         bne     LADFD  
   AE3A                    5549 LADFD:
   AE3A 81 0B         [ 2] 5550         cmpa    #0x0B
   AE3C 26 09         [ 3] 5551         bne     LAE0A  
   AE3E CE B2 E7      [ 3] 5552         ldx     #LB2AA          ;'You have selected #11'
   AE41 BD 8A 2A      [ 6] 5553         jsr     L8A1A  
   AE44 7E AE 47      [ 3] 5554         jmp     LAE0A
   AE47                    5555 LAE0A:
   AE47 C6 14         [ 2] 5556         ldab    #0x14
   AE49 BD AE 50      [ 6] 5557         jsr     LAE13
   AE4C 7F 00 B3      [ 6] 5558         clr     (0x00B3)
   AE4F 39            [ 5] 5559         rts
                           5560 
   AE50                    5561 LAE13:
   AE50 CE 00 20      [ 3] 5562         ldx     #0x0020
   AE53                    5563 LAE16:
   AE53 3F            [14] 5564         swi
   AE54 09            [ 3] 5565         dex
   AE55 26 FC         [ 3] 5566         bne     LAE16  
   AE57 5A            [ 2] 5567         decb
   AE58 26 F6         [ 3] 5568         bne     LAE13  
   AE5A 39            [ 5] 5569         rts
                           5570 
                           5571 ; text??
   AE5B                    5572 LAE1E:
   AE5B 2B 2B 2B 00        5573         .asciz      '+++'
   AE5F                    5574 LAE22:
   AE5F 41 54 48 0D 00     5575         .asciz      'ATH\r'
   AE64                    5576 LAE27:
   AE64 41 54 5A 0D 00     5577         .asciz      'ATZ\r'
   AE69                    5578 LAE2C:
   AE69 41 54 41 0D 00     5579         .asciz      'ATA\r'
                           5580 
   AE6E                    5581 LAE31:
   AE6E CE AE 75      [ 3] 5582         ldx     #LAE38          ; big long string of stats, with compressed ansi codes
   AE71 BD 8A 2A      [ 6] 5583         jsr     L8A1A  
   AE74 39            [ 5] 5584         rts
                           5585 
   AE75                    5586 LAE38:
   AE75 5E 30 31 30 31 53  5587         .ascii  "^0101Serial #:^0140#0000^0111~4"
        65 72 69 61 6C 20
        23 3A 5E 30 31 34
        30 23 30 30 30 30
        5E 30 31 31 31 7E
        34
   AE94 0E 20              5588         .byte   0x0E,0x20
   AE96 5E 30 31 34 31 7C  5589         .ascii  "^0141|"
   AE9C 04 28              5590         .byte   0x04,0x28
   AE9E 5E 30 33 30 31 43  5591         .ascii  "^0301CURRENT^0340HISTORY^0501Show Status:^0540Total # reg. shows:^0601Random Status:^0570|"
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
   AEF8 04 10              5592         .byte   0x04,0x10
   AEFA 5E 30 36 34 30 54  5593         .ascii  "^0640Total # live shows:^0701Current Reg Tape #:^0670|"
        6F 74 61 6C 20 23
        20 6C 69 76 65 20
        73 68 6F 77 73 3A
        5E 30 37 30 31 43
        75 72 72 65 6E 74
        20 52 65 67 20 54
        61 70 65 20 23 3A
        5E 30 36 37 30 7C
   AF30 04 12              5594         .byte   0x04,0x12
   AF32 5E 30 37 33 30 7E  5595         .ascii  "^0730~3"
        33
   AF39 04 02              5596         .byte   0x04,0x02
   AF3B 5E 30 37 34 30 54  5597         .ascii  "^0740Total # failed pswd attempts:^0801Current Live Tape #:^0770|"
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
   AF7C 04 14              5598         .byte   0x04,0x14
   AF7E 5E 30 38 33 30 7E  5599         .ascii  "^0830~3"
        33
   AF85 04 05              5600         .byte   0x04,0x05
   AF87 5E 30 38 34 30 54  5601         .ascii  "^0840Total # successful pswd:^0901Current Version #:^0870|"
        6F 74 61 6C 20 23
        20 73 75 63 63 65
        73 73 66 75 6C 20
        70 73 77 64 3A 5E
        30 39 30 31 43 75
        72 72 65 6E 74 20
        56 65 72 73 69 6F
        6E 20 23 3A 5E 30
        38 37 30 7C
   AFC1 04 16              5602         .byte   0x04,0x16
   AFC3 5E 30 39 33 30 40  5603         .ascii  "^0930@"
   AFC9 04 00              5604         .byte   0x04,0x00
   AFCB 5E 30 39 34 30 54  5605         .ascii  "^0940Total # bdays played:^1040Total # VCR adjusts:^0970|"
        6F 74 61 6C 20 23
        20 62 64 61 79 73
        20 70 6C 61 79 65
        64 3A 5E 31 30 34
        30 54 6F 74 61 6C
        20 23 20 56 43 52
        20 61 64 6A 75 73
        74 73 3A 5E 30 39
        37 30 7C
   B004 04 18              5606         .byte   0x04,0x18
   B006 5E 31 30 37 30 7C  5607         .ascii  "^1070|"
   B00C 04 1A              5608         .byte   0x04,0x1A
   B00E 5E 31 31 34 30 54  5609         .ascii  "^1140Total # remote accesses:^1240Total # access attempts:^1170|"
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
   B04E 04 1C              5610         .byte   0x04,0x1C
   B050 5E 31 32 37 30 7C  5611         .ascii  "^1270|"
   B056 04 1E              5612         .byte   0x04,0x1E
   B058 5E 31 33 34 30 54  5613         .ascii  "^1340Total # rejected showtapes:^1440Total # Short bdays:^1370|"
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
   B097 04 20              5614         .byte   0x04,0x20
   B099 5E 31 34 37 30 7C  5615         .ascii  "^1470|"
   B09F 04 22              5616         .byte   0x04,0x22
   B0A1 5E 31 35 34 30 54  5617         .ascii  "^1540Total # Reg bdays:^1640Total # resets-pwr ups:^1570|"
        6F 74 61 6C 20 23
        20 52 65 67 20 62
        64 61 79 73 3A 5E
        31 36 34 30 54 6F
        74 61 6C 20 23 20
        72 65 73 65 74 73
        2D 70 77 72 20 75
        70 73 3A 5E 31 35
        37 30 7C
   B0DA 04 24              5618         .byte   0x04,0x24
   B0DC 5E 31 36 37 30 7C  5619         .ascii  "^1670|"
   B0E2 04 26              5620         .byte   0x04,0x26
   B0E4 5E 31 38 30 31 46  5621         .ascii  "^1801FUNCTIONS^1823Select Function:^20011.Clear rnd enables^2028 6.Set loc name-#^205411.Diagnostics^21012.Set rnd enables^2128 7.Set Time^215412.^22013.Set reg tape #^2228 8.Disbl-enbl show^225413.^23014.Set liv tape #^2328 9.Upload program^235414.^24015.Reset history^242810.Debugger^245415.^1840"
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
   B20E 00                 5622         .byte   0x00
                           5623 
   B20F                    5624 LB1D2:
   B20F CE B2 15      [ 3] 5625         ldx     #LB1D8          ; escape sequence?
   B212 7E 8A 2A      [ 3] 5626         jmp     L8A1A  
                           5627 
                           5628 ; ANSI control sequence - Clear Screen and Home Cursor
   B215                    5629 LB1D8:
                           5630         ; esc[2J
   B215 1B                 5631         .byte   0x1b
   B216 5B 32 4A 00        5632         .asciz  '[2J'
                           5633 
   B21A                    5634 LB1DD:
   B21A CE 05 A0      [ 3] 5635         ldx     #0x05A0
   B21D CC 00 00      [ 3] 5636         ldd     #0x0000
   B220 FD 02 9E      [ 5] 5637         std     (0x029E)
   B223                    5638 LB1E6:
   B223 FC 02 9E      [ 5] 5639         ldd     (0x029E)
   B226 C3 00 01      [ 4] 5640         addd    #0x0001
   B229 FD 02 9E      [ 5] 5641         std     (0x029E)
   B22C 1A 83 0F A0   [ 5] 5642         cpd     #0x0FA0
   B230 24 28         [ 3] 5643         bcc     LB21D  
   B232 BD B2 60      [ 6] 5644         jsr     LB223
   B235 25 04         [ 3] 5645         bcs     LB1FE  
   B237 3F            [14] 5646         swi
   B238 20 E9         [ 3] 5647         bra     LB1E6  
   B23A 39            [ 5] 5648         rts
                           5649 
   B23B                    5650 LB1FE:
   B23B A7 00         [ 4] 5651         staa    0,X     
   B23D 08            [ 3] 5652         inx
   B23E 81 0D         [ 2] 5653         cmpa    #0x0D
   B240 26 02         [ 3] 5654         bne     LB207  
   B242 20 18         [ 3] 5655         bra     LB21F  
   B244                    5656 LB207:
   B244 81 1B         [ 2] 5657         cmpa    #0x1B
   B246 26 02         [ 3] 5658         bne     LB20D  
   B248 20 10         [ 3] 5659         bra     LB21D  
   B24A                    5660 LB20D:
   B24A 7D 00 B3      [ 6] 5661         tst     (0x00B3)
   B24D 27 03         [ 3] 5662         beq     LB215  
   B24F BD 8B 4B      [ 6] 5663         jsr     L8B3B
   B252                    5664 LB215:
   B252 CC 00 00      [ 3] 5665         ldd     #0x0000
   B255 FD 02 9E      [ 5] 5666         std     (0x029E)
   B258 20 C9         [ 3] 5667         bra     LB1E6  
   B25A                    5668 LB21D:
   B25A 0D            [ 2] 5669         sec
   B25B 39            [ 5] 5670         rts
                           5671 
   B25C                    5672 LB21F:
   B25C 6F 00         [ 6] 5673         clr     0,X     
   B25E 0C            [ 2] 5674         clc
   B25F 39            [ 5] 5675         rts
                           5676 
   B260                    5677 LB223:
   B260 B6 18 0D      [ 4] 5678         ldaa    SCCCTRLA
   B263 44            [ 2] 5679         lsra
   B264 25 0B         [ 3] 5680         bcs     LB234  
   B266 4F            [ 2] 5681         clra
   B267 B7 18 0D      [ 4] 5682         staa    SCCCTRLA
   B26A 86 30         [ 2] 5683         ldaa    #0x30
   B26C B7 18 0D      [ 4] 5684         staa    SCCCTRLA
   B26F 0C            [ 2] 5685         clc
   B270 39            [ 5] 5686         rts
                           5687 
   B271                    5688 LB234:
   B271 86 01         [ 2] 5689         ldaa    #0x01
   B273 B7 18 0D      [ 4] 5690         staa    SCCCTRLA
   B276 86 70         [ 2] 5691         ldaa    #0x70
   B278 B5 18 0D      [ 4] 5692         bita    SCCCTRLA
   B27B 26 05         [ 3] 5693         bne     LB245  
   B27D 0D            [ 2] 5694         sec
   B27E B6 18 0F      [ 4] 5695         ldaa    SCCDATAA
   B281 39            [ 5] 5696         rts
                           5697 
   B282                    5698 LB245:
   B282 B6 18 0F      [ 4] 5699         ldaa    SCCDATAA
   B285 86 30         [ 2] 5700         ldaa    #0x30
   B287 B7 18 0C      [ 4] 5701         staa    SCCCTRLB
   B28A 0C            [ 2] 5702         clc
   B28B 39            [ 5] 5703         rts
                           5704 
   B28C                    5705 LB24F:
   B28C 38            [ 5] 5706         pulx
   B28D 18 CE 05 A0   [ 4] 5707         ldy     #0x05A0
   B291                    5708 LB254:
   B291 A6 00         [ 4] 5709         ldaa    0,X
   B293 27 11         [ 3] 5710         beq     LB269
   B295 08            [ 3] 5711         inx
   B296 18 A1 00      [ 5] 5712         cmpa    0,Y
   B299 26 04         [ 3] 5713         bne     LB262
   B29B 18 08         [ 4] 5714         iny
   B29D 20 F2         [ 3] 5715         bra     LB254
   B29F                    5716 LB262:
   B29F A6 00         [ 4] 5717         ldaa    0,X
   B2A1 27 07         [ 3] 5718         beq     LB26D
   B2A3 08            [ 3] 5719         inx
   B2A4 20 F9         [ 3] 5720         bra     LB262
   B2A6                    5721 LB269:
   B2A6 08            [ 3] 5722         inx
   B2A7 3C            [ 4] 5723         pshx
   B2A8 0C            [ 2] 5724         clc
   B2A9 39            [ 5] 5725         rts
   B2AA                    5726 LB26D:
   B2AA 08            [ 3] 5727         inx
   B2AB 3C            [ 4] 5728         pshx
   B2AC 0D            [ 2] 5729         sec
   B2AD 39            [ 5] 5730         rts
                           5731 
   B2AE                    5732 LB271:
   B2AE CE 05 A0      [ 3] 5733         ldx     #0x05A0
   B2B1                    5734 LB274:
   B2B1 A6 00         [ 4] 5735         ldaa    0,X
   B2B3 08            [ 3] 5736         inx
   B2B4 81 0D         [ 2] 5737         cmpa    #0x0D
   B2B6 26 F9         [ 3] 5738         bne     LB274
   B2B8 09            [ 3] 5739         dex
   B2B9 09            [ 3] 5740         dex
   B2BA A6 00         [ 4] 5741         ldaa    0,X
   B2BC 09            [ 3] 5742         dex
   B2BD 80 30         [ 2] 5743         suba    #0x30
   B2BF 97 B2         [ 3] 5744         staa    (0x00B2)
   B2C1 8C 05 9F      [ 4] 5745         cpx     #0x059F
   B2C4 27 0B         [ 3] 5746         beq     LB294
   B2C6 A6 00         [ 4] 5747         ldaa    0,X
   B2C8 09            [ 3] 5748         dex
   B2C9 80 30         [ 2] 5749         suba    #0x30
   B2CB C6 0A         [ 2] 5750         ldab    #0x0A
   B2CD 3D            [10] 5751         mul
   B2CE 17            [ 2] 5752         tba
   B2CF 9B B2         [ 3] 5753         adda    (0x00B2)
   B2D1                    5754 LB294:
   B2D1 39            [ 5] 5755         rts
                           5756 
   B2D2                    5757 LB295:
   B2D2 59 6F 75 20 68 61  5758         .asciz  'You have selected #1'
        76 65 20 73 65 6C
        65 63 74 65 64 20
        23 31 00
   B2E7                    5759 LB2AA:
   B2E7 59 6F 75 20 68 61  5760         .asciz  'You have selected #11'
        76 65 20 73 65 6C
        65 63 74 65 64 20
        23 31 31 00
                           5761 
   B2FD                    5762 LB2C0:
   B2FD CE B3 04      [ 3] 5763         ldx     #LB2C7          ; Table with compressed ANSI cursor controls
   B300 BD 8A 2A      [ 6] 5764         jsr     L8A1A  
   B303 39            [ 5] 5765         rts
                           5766 
   B304                    5767 LB2C7:
   B304 5E 32 30 30 31 25  5768         .asciz  "^2001%^2101%^2201%^2301%^2401%^2001"
        5E 32 31 30 31 25
        5E 32 32 30 31 25
        5E 32 33 30 31 25
        5E 32 34 30 31 25
        5E 32 30 30 31 00
                           5769 
                           5770 ; Random movement tables
                           5771 
                           5772 ; board 1
   B328                    5773 LB2EB:
   B328 FA 20 FA 20 F6 22  5774         .byte   0xfa,0x20,0xfa,0x20,0xf6,0x22,0xf5,0x20
        F5 20
   B330 F5 20 F3 22 F2 20  5775         .byte   0xf5,0x20,0xf3,0x22,0xf2,0x20,0xe5,0x22
        E5 22
   B338 E5 22 E2 20 D2 20  5776         .byte   0xe5,0x22,0xe2,0x20,0xd2,0x20,0xbe,0x00
        BE 00
   B340 BC 22 BB 30 B9 32  5777         .byte   0xbc,0x22,0xbb,0x30,0xb9,0x32,0xb9,0x32
        B9 32
   B348 B7 30 B6 32 B5 30  5778         .byte   0xb7,0x30,0xb6,0x32,0xb5,0x30,0xb4,0x32
        B4 32
   B350 B4 32 B3 20 B3 20  5779         .byte   0xb4,0x32,0xb3,0x20,0xb3,0x20,0xb1,0xa0
        B1 A0
   B358 B1 A0 B0 A2 AF A0  5780         .byte   0xb1,0xa0,0xb0,0xa2,0xaf,0xa0,0xaf,0xa6
        AF A6
   B360 AE A0 AE A6 AD A4  5781         .byte   0xae,0xa0,0xae,0xa6,0xad,0xa4,0xac,0xa0
        AC A0
   B368 AC A0 AB A0 AA A0  5782         .byte   0xac,0xa0,0xab,0xa0,0xaa,0xa0,0xaa,0xa0
        AA A0
   B370 A2 80 A0 A0 A0 A0  5783         .byte   0xa2,0x80,0xa0,0xa0,0xa0,0xa0,0x8d,0x80
        8D 80
   B378 8A A0 7E 80 7B A0  5784         .byte   0x8a,0xa0,0x7e,0x80,0x7b,0xa0,0x79,0xa4
        79 A4
   B380 78 A0 77 A4 76 A0  5785         .byte   0x78,0xa0,0x77,0xa4,0x76,0xa0,0x75,0xa4
        75 A4
   B388 74 A0 73 A4 72 A0  5786         .byte   0x74,0xa0,0x73,0xa4,0x72,0xa0,0x71,0xa4
        71 A4
   B390 70 A0 6F A4 6E A0  5787         .byte   0x70,0xa0,0x6f,0xa4,0x6e,0xa0,0x6d,0xa4
        6D A4
   B398 6C A0 69 80 69 80  5788         .byte   0x6c,0xa0,0x69,0x80,0x69,0x80,0x67,0xa0
        67 A0
   B3A0 5E 20 58 24 57 20  5789         .byte   0x5e,0x20,0x58,0x24,0x57,0x20,0x57,0x20
        57 20
   B3A8 56 24 55 20 54 24  5790         .byte   0x56,0x24,0x55,0x20,0x54,0x24,0x54,0x24
        54 24
   B3B0 53 20 52 24 52 24  5791         .byte   0x53,0x20,0x52,0x24,0x52,0x24,0x50,0x20
        50 20
   B3B8 4F 24 4E 20 4D 24  5792         .byte   0x4f,0x24,0x4e,0x20,0x4d,0x24,0x4c,0x20
        4C 20
   B3C0 4C 20 4B 24 4A 20  5793         .byte   0x4c,0x20,0x4b,0x24,0x4a,0x20,0x49,0x20
        49 20
   B3C8 49 00 48 20 47 20  5794         .byte   0x49,0x00,0x48,0x20,0x47,0x20,0x47,0x20
        47 20
   B3D0 46 20 45 24 45 24  5795         .byte   0x46,0x20,0x45,0x24,0x45,0x24,0x44,0x20
        44 20
   B3D8 42 20 42 20 37 04  5796         .byte   0x42,0x20,0x42,0x20,0x37,0x04,0x35,0x20
        35 20
   B3E0 2E 04 2E 04 2D 20  5797         .byte   0x2e,0x04,0x2e,0x04,0x2d,0x20,0x23,0x24
        23 24
   B3E8 21 20 17 24 13 00  5798         .byte   0x21,0x20,0x17,0x24,0x13,0x00,0x11,0x24
        11 24
   B3F0 10 30 07 34 06 30  5799         .byte   0x10,0x30,0x07,0x34,0x06,0x30,0x05,0x30
        05 30
   B3F8 FF FF              5800         .byte   0xff,0xff
                           5801 
                           5802 ; board 2
   B3FA                    5803 LB3BD:
   B3FA D7 22 D5 20 C9 22  5804         .byte   0xd7,0x22,0xd5,0x20,0xc9,0x22,0xc7,0x20
        C7 20
   B402 C4 24 C3 20 C2 24  5805         .byte   0xc4,0x24,0xc3,0x20,0xc2,0x24,0xc1,0x20
        C1 20
   B40A BF 24 BF 24 BE 20  5806         .byte   0xbf,0x24,0xbf,0x24,0xbe,0x20,0xbd,0x24
        BD 24
   B412 BC 20 BB 24 BA 20  5807         .byte   0xbc,0x20,0xbb,0x24,0xba,0x20,0xb9,0x20
        B9 20
   B41A B8 24 B7 20 B4 00  5808         .byte   0xb8,0x24,0xb7,0x20,0xb4,0x00,0xb4,0x00
        B4 00
   B422 B2 20 A9 20 A3 20  5809         .byte   0xb2,0x20,0xa9,0x20,0xa3,0x20,0xa2,0x20
        A2 20
   B42A A1 20 A0 20 A0 20  5810         .byte   0xa1,0x20,0xa0,0x20,0xa0,0x20,0x9f,0x20
        9F 20
   B432 9F 20 9E 20 9D 24  5811         .byte   0x9f,0x20,0x9e,0x20,0x9d,0x24,0x9d,0x24
        9D 24
   B43A 9B 20 9A 24 99 20  5812         .byte   0x9b,0x20,0x9a,0x24,0x99,0x20,0x98,0x20
        98 20
   B442 97 24 97 24 95 20  5813         .byte   0x97,0x24,0x97,0x24,0x95,0x20,0x95,0x20
        95 20
   B44A 94 00 94 00 93 20  5814         .byte   0x94,0x00,0x94,0x00,0x93,0x20,0x92,0x00
        92 00
   B452 92 00 91 20 90 20  5815         .byte   0x92,0x00,0x91,0x20,0x90,0x20,0x90,0x20
        90 20
   B45A 8F 20 8D 20 8D 20  5816         .byte   0x8f,0x20,0x8d,0x20,0x8d,0x20,0x81,0x00
        81 00
   B462 7F 20 79 00 79 00  5817         .byte   0x7f,0x20,0x79,0x00,0x79,0x00,0x78,0x20
        78 20
   B46A 76 20 6B 00 69 20  5818         .byte   0x76,0x20,0x6b,0x00,0x69,0x20,0x5e,0x00
        5E 00
   B472 5C 20 5B 30 52 10  5819         .byte   0x5c,0x20,0x5b,0x30,0x52,0x10,0x51,0x30
        51 30
   B47A 50 30 50 30 4F 20  5820         .byte   0x50,0x30,0x50,0x30,0x4f,0x20,0x4e,0x20
        4E 20
   B482 4E 20 4D 20 46 A0  5821         .byte   0x4e,0x20,0x4d,0x20,0x46,0xa0,0x45,0xa0
        45 A0
   B48A 3D A0 3D A0 39 20  5822         .byte   0x3d,0xa0,0x3d,0xa0,0x39,0x20,0x2a,0x00
        2A 00
   B492 28 20 1E 00 1C 22  5823         .byte   0x28,0x20,0x1e,0x00,0x1c,0x22,0x1c,0x22
        1C 22
   B49A 1B 20 1A 22 19 20  5824         .byte   0x1b,0x20,0x1a,0x22,0x19,0x20,0x18,0x22
        18 22
   B4A2 18 22 16 20 15 22  5825         .byte   0x18,0x22,0x16,0x20,0x15,0x22,0x15,0x22
        15 22
   B4AA 14 A0 13 A2 11 A0  5826         .byte   0x14,0xa0,0x13,0xa2,0x11,0xa0,0xff,0xff
        FF FF
                           5827 
                           5828 ; board 4
   B4B2                    5829 LB475:
   B4B2 BE 00 BC 22 BB 30  5830         .byte   0xbe,0x00,0xbc,0x22,0xbb,0x30,0xb9,0x32
        B9 32
   B4BA B9 32 B7 30 B6 32  5831         .byte   0xb9,0x32,0xb7,0x30,0xb6,0x32,0xb5,0x30
        B5 30
   B4C2 B4 32 B4 32 B3 20  5832         .byte   0xb4,0x32,0xb4,0x32,0xb3,0x20,0xb3,0x20
        B3 20
   B4CA B1 A0 B1 A0 B0 A2  5833         .byte   0xb1,0xa0,0xb1,0xa0,0xb0,0xa2,0xaf,0xa0
        AF A0
   B4D2 AF A6 AE A0 AE A6  5834         .byte   0xaf,0xa6,0xae,0xa0,0xae,0xa6,0xad,0xa4
        AD A4
   B4DA AC A0 AC A0 AB A0  5835         .byte   0xac,0xa0,0xac,0xa0,0xab,0xa0,0xaa,0xa0
        AA A0
   B4E2 AA A0 A2 80 A0 A0  5836         .byte   0xaa,0xa0,0xa2,0x80,0xa0,0xa0,0xa0,0xa0
        A0 A0
   B4EA 8D 80 8A A0 7E 80  5837         .byte   0x8d,0x80,0x8a,0xa0,0x7e,0x80,0x7b,0xa0
        7B A0
   B4F2 79 A4 78 A0 77 A4  5838         .byte   0x79,0xa4,0x78,0xa0,0x77,0xa4,0x76,0xa0
        76 A0
   B4FA 75 A4 74 A0 73 A4  5839         .byte   0x75,0xa4,0x74,0xa0,0x73,0xa4,0x72,0xa0
        72 A0
   B502 71 A4 70 A0 6F A4  5840         .byte   0x71,0xa4,0x70,0xa0,0x6f,0xa4,0x6e,0xa0
        6E A0
   B50A 6D A4 6C A0 69 80  5841         .byte   0x6d,0xa4,0x6c,0xa0,0x69,0x80,0x69,0x80
        69 80
   B512 67 A0 5E 20 58 24  5842         .byte   0x67,0xa0,0x5e,0x20,0x58,0x24,0x57,0x20
        57 20
   B51A 57 20 56 24 55 20  5843         .byte   0x57,0x20,0x56,0x24,0x55,0x20,0x54,0x24
        54 24
   B522 54 24 53 20 52 24  5844         .byte   0x54,0x24,0x53,0x20,0x52,0x24,0x52,0x24
        52 24
   B52A 50 20 4F 24 4E 20  5845         .byte   0x50,0x20,0x4f,0x24,0x4e,0x20,0x4d,0x24
        4D 24
   B532 4C 20 4C 20 4B 24  5846         .byte   0x4c,0x20,0x4c,0x20,0x4b,0x24,0x4a,0x20
        4A 20
   B53A 49 20 49 00 48 20  5847         .byte   0x49,0x20,0x49,0x00,0x48,0x20,0x47,0x20
        47 20
   B542 47 20 46 20 45 24  5848         .byte   0x47,0x20,0x46,0x20,0x45,0x24,0x45,0x24
        45 24
   B54A 44 20 42 20 42 20  5849         .byte   0x44,0x20,0x42,0x20,0x42,0x20,0x37,0x04
        37 04
   B552 35 20 2E 04 2E 04  5850         .byte   0x35,0x20,0x2e,0x04,0x2e,0x04,0x2d,0x20
        2D 20
   B55A 23 24 21 20 17 24  5851         .byte   0x23,0x24,0x21,0x20,0x17,0x24,0x13,0x00
        13 00
   B562 11 24 10 30 07 34  5852         .byte   0x11,0x24,0x10,0x30,0x07,0x34,0x06,0x30
        06 30
   B56A 05 30 FF FF        5853         .byte   0x05,0x30,0xff,0xff
                           5854 
                           5855 ; board 3
   B56E                    5856 LB531:
   B56E CD 20 CC 20 CB 20  5857         .byte   0xcd,0x20,0xcc,0x20,0xcb,0x20,0xcb,0x20
        CB 20
   B576 CA 00 C9 20 C9 20  5858         .byte   0xca,0x00,0xc9,0x20,0xc9,0x20,0xc8,0x20
        C8 20
   B57E C1 A0 C0 A0 B8 A0  5859         .byte   0xc1,0xa0,0xc0,0xa0,0xb8,0xa0,0xb8,0x20
        B8 20
   B586 B4 20 A6 00 A4 20  5860         .byte   0xb4,0x20,0xa6,0x00,0xa4,0x20,0x99,0x00
        99 00
   B58E 97 22 97 22 96 20  5861         .byte   0x97,0x22,0x97,0x22,0x96,0x20,0x95,0x22
        95 22
   B596 94 20 93 22 93 22  5862         .byte   0x94,0x20,0x93,0x22,0x93,0x22,0x91,0x20
        91 20
   B59E 90 20 90 20 8D A0  5863         .byte   0x90,0x20,0x90,0x20,0x8d,0xa0,0x8c,0xa0
        8C A0
   B5A6 7D A2 7D A2 7B A0  5864         .byte   0x7d,0xa2,0x7d,0xa2,0x7b,0xa0,0x7b,0xa0
        7B A0
   B5AE 79 A2 79 A2 77 A0  5865         .byte   0x79,0xa2,0x79,0xa2,0x77,0xa0,0x77,0xa0
        77 A0
   B5B6 76 80 75 A0 6E 20  5866         .byte   0x76,0x80,0x75,0xa0,0x6e,0x20,0x67,0x24
        67 24
   B5BE 66 20 65 24 64 20  5867         .byte   0x66,0x20,0x65,0x24,0x64,0x20,0x63,0x24
        63 24
   B5C6 63 24 61 20 60 24  5868         .byte   0x63,0x24,0x61,0x20,0x60,0x24,0x5f,0x20
        5F 20
   B5CE 5E 20 5D 24 5C 20  5869         .byte   0x5e,0x20,0x5d,0x24,0x5c,0x20,0x5b,0x24
        5B 24
   B5D6 5A 20 59 24 58 20  5870         .byte   0x5a,0x20,0x59,0x24,0x58,0x20,0x56,0x20
        56 20
   B5DE 55 04 54 00 53 24  5871         .byte   0x55,0x04,0x54,0x00,0x53,0x24,0x52,0x20
        52 20
   B5E6 52 20 4F 24 4F 24  5872         .byte   0x52,0x20,0x4f,0x24,0x4f,0x24,0x4e,0x30
        4E 30
   B5EE 4D 30 47 10 45 30  5873         .byte   0x4d,0x30,0x47,0x10,0x45,0x30,0x35,0x30
        35 30
   B5F6 33 10 31 30 31 30  5874         .byte   0x33,0x10,0x31,0x30,0x31,0x30,0x1d,0x20
        1D 20
   B5FE FF FF              5875         .byte   0xff,0xff
                           5876 
                           5877 ; board 5
   B600                    5878 LB5C3:
   B600 A9 20 A3 20 A2 20  5879         .byte   0xa9,0x20,0xa3,0x20,0xa2,0x20,0xa1,0x20
        A1 20
   B608 A0 20 A0 20 9F 20  5880         .byte   0xa0,0x20,0xa0,0x20,0x9f,0x20,0x9f,0x20
        9F 20
   B610 9E 20 9D 24 9D 24  5881         .byte   0x9e,0x20,0x9d,0x24,0x9d,0x24,0x9b,0x20
        9B 20
   B618 9A 24 99 20 98 20  5882         .byte   0x9a,0x24,0x99,0x20,0x98,0x20,0x97,0x24
        97 24
   B620 97 24 95 20 95 20  5883         .byte   0x97,0x24,0x95,0x20,0x95,0x20,0x94,0x00
        94 00
   B628 94 00 93 20 92 00  5884         .byte   0x94,0x00,0x93,0x20,0x92,0x00,0x92,0x00
        92 00
   B630 91 20 90 20 90 20  5885         .byte   0x91,0x20,0x90,0x20,0x90,0x20,0x8f,0x20
        8F 20
   B638 8D 20 8D 20 81 00  5886         .byte   0x8d,0x20,0x8d,0x20,0x81,0x00,0x7f,0x20
        7F 20
   B640 79 00 79 00 78 20  5887         .byte   0x79,0x00,0x79,0x00,0x78,0x20,0x76,0x20
        76 20
   B648 6B 00 69 20 5E 00  5888         .byte   0x6b,0x00,0x69,0x20,0x5e,0x00,0x5c,0x20
        5C 20
   B650 5B 30 52 10 51 30  5889         .byte   0x5b,0x30,0x52,0x10,0x51,0x30,0x50,0x30
        50 30
   B658 50 30 4F 20 4E 20  5890         .byte   0x50,0x30,0x4f,0x20,0x4e,0x20,0x4e,0x20
        4E 20
   B660 4D 20 46 A0 45 A0  5891         .byte   0x4d,0x20,0x46,0xa0,0x45,0xa0,0x3d,0xa0
        3D A0
   B668 3D A0 39 20 2A 00  5892         .byte   0x3d,0xa0,0x39,0x20,0x2a,0x00,0x28,0x20
        28 20
   B670 1E 00 1C 22 1C 22  5893         .byte   0x1e,0x00,0x1c,0x22,0x1c,0x22,0x1b,0x20
        1B 20
   B678 1A 22 19 20 18 22  5894         .byte   0x1a,0x22,0x19,0x20,0x18,0x22,0x18,0x22
        18 22
   B680 16 20 15 22 15 22  5895         .byte   0x16,0x20,0x15,0x22,0x15,0x22,0x14,0xa0
        14 A0
   B688 13 A2 11 A0        5896         .byte   0x13,0xa2,0x11,0xa0
                           5897 
                           5898 ; All empty (0xFFs) in this gap
                           5899 
   F780                    5900         .org    0xF780
                           5901 
                           5902 ; Two Tables used by data protocol handler
                           5903 
   F780                    5904 LF780:
   F780 57 0B 00 00 00 00  5905         .byte   0x57,0x0b,0x00,0x00,0x00,0x00,0x08,0x00
        08 00
   F788 00 00 20 00 00 00  5906         .byte   0x00,0x00,0x20,0x00,0x00,0x00,0x80,0x00
        80 00
   F790 00 00 00 00 00 04  5907         .byte   0x00,0x00,0x00,0x00,0x00,0x04,0x00,0x00
        00 00
   F798 00 10 00 00 00 00  5908         .byte   0x00,0x10,0x00,0x00,0x00,0x00,0x00,0x00
        00 00
                           5909 
   F7A0                    5910 LF7A0:
   F7A0 40 12 20 09 80 24  5911         .byte   0x40,0x12,0x20,0x09,0x80,0x24,0x02,0x00
        02 00
   F7A8 40 12 20 09 80 24  5912         .byte   0x40,0x12,0x20,0x09,0x80,0x24,0x04,0x00
        04 00
   F7B0 00 00 00 00 00 00  5913         .byte   0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        00 00
   F7B8 00 00 00 00 08 00  5914         .byte   0x00,0x00,0x00,0x00,0x08,0x00,0x00,0x00
        00 00
                           5915 
   F7C0                    5916 LF7C0:
   F7C0 01                 5917         .byte   0x01
                           5918 ;
                           5919 ; All empty (0xFFs) in this gap
                           5920 ;
   F800                    5921         .org    0xF800
                           5922 ; Reset
   F800                    5923 RESET:
   F800 0F            [ 2] 5924         sei                     ; disable interrupts
   F801 86 03         [ 2] 5925         ldaa    #0x03
   F803 B7 10 24      [ 4] 5926         staa    TMSK2           ; disable irqs, set prescaler to 16
   F806 86 80         [ 2] 5927         ldaa    #0x80
   F808 B7 10 22      [ 4] 5928         staa    TMSK1           ; enable OC1 irq
   F80B 86 00         [ 2] 5929         ldaa    #0x00           ; NEW value - 1.6 used 0xFE
   F80D B7 10 35      [ 4] 5930         staa    BPROT           ; protect nothing (EEPROM and NVRAM hook always open)
   F810 96 07         [ 3] 5931         ldaa    UNLOCK          ;
   F812 81 DB         [ 2] 5932         cmpa    #0xDB           ; special unprotect mode???
   F814 26 06         [ 3] 5933         bne     LF81C           ; if not, jump ahead
   F816 7F 10 35      [ 6] 5934         clr     BPROT           ; else unprotect everything
   F819 7F 00 07      [ 6] 5935         clr     UNLOCK          ; reset special unprotect mode???
   F81C                    5936 LF81C:
   F81C 8E 01 FF      [ 3] 5937         lds     #0x01FF         ; init SP
   F81F 86 A5         [ 2] 5938         ldaa    #0xA5
   F821 B7 10 5D      [ 4] 5939         staa    CSCTL           ; enable external IO:
                           5940                                 ; IO1EN,  BUSSEL, active LOW
                           5941                                 ; IO2EN,  PIA/SCCSEL, active LOW
                           5942                                 ; CSPROG, ROMSEL priority over RAMSEL 
                           5943                                 ; CSPROG, ROMSEL enabled, 32K, $8000-$FFFF
   F824 86 01         [ 2] 5944         ldaa    #0x01
   F826 B7 10 5F      [ 4] 5945         staa    CSGSIZ          ; CSGEN,  RAMSEL active low
                           5946                                 ; CSGEN,  RAMSEL 32K
   F829 86 00         [ 2] 5947         ldaa    #0x00
   F82B B7 10 5E      [ 4] 5948         staa    CSGADR          ; CSGEN,  RAMSEL = $0000-$7FFF (except internal regs)
   F82E 86 F0         [ 2] 5949         ldaa    #0xF0
   F830 B7 10 5C      [ 4] 5950         staa    CSSTRH          ; 3 cycle clock stretching on BUSSEL and LCRS
   F833 7F 00 00      [ 6] 5951         clr     RAMFAIL         ; ????? Done with basic init?
                           5952 
                           5953 ; Initialize Main PIA
   F836 86 30         [ 2] 5954         ldaa    #0x30           ;
   F838 B7 18 05      [ 4] 5955         staa    PIA0CRA         ; control register A, CA2=0, sel DDRA
   F83B B7 18 07      [ 4] 5956         staa    PIA0CRB         ; control register B, CB2=0, sel DDRB
   F83E 86 FF         [ 2] 5957         ldaa    #0xFF
   F840 B7 18 06      [ 4] 5958         staa    PIA0DDRB        ; select B0-B7 to be outputs
   F843 86 78         [ 2] 5959         ldaa    #0x78           ;
   F845 B7 18 04      [ 4] 5960         staa    PIA0DDRA        ; select A3-A6 to be outputs
   F848 86 34         [ 2] 5961         ldaa    #0x34           ;
   F84A B7 18 05      [ 4] 5962         staa    PIA0CRA         ; select output register A
   F84D B7 18 07      [ 4] 5963         staa    PIA0CRB         ; select output register B
   F850 C6 FF         [ 2] 5964         ldab    #0xFF
   F852 BD FA F9      [ 6] 5965         jsr     BUTNLIT         ; turn on all button lights
   F855 20 13         [ 3] 5966         bra     LF86A           ; jump past data table
                           5967 
                           5968 ; data table for aux serial config
   F857                    5969 LF857:
   F857 09 4A              5970         .byte   0x09,0x4a       ; channel reset B, MIE off, DLC on, no vector
   F859 01 10              5971         .byte   0x01,0x10       ; irq on all character received
   F85B 0C 18              5972         .byte   0x0c,0x18       ; Lower byte of time constant
   F85D 0D 00              5973         .byte   0x0d,0x00       ; Upper byte of time constant
   F85F 04 44              5974         .byte   0x04,0x44       ; X16 clock mode, 8-bit sync char, 1 stop bit, no parity
   F861 0E 63              5975         .byte   0x0e,0x63       ; Disable DPLL, BR enable & source
   F863 05 68              5976         .byte   0x05,0x68       ; No DTR/RTS, Tx 8 bits/char, Tx enable
   F865 0B 56              5977         .byte   0x0b,0x56       ; Rx & Tx & TRxC clk from BR gen
   F867 03 C1              5978         .byte   0x03,0xc1       ; Rx 8 bits/char, Rx Enable
                           5979         ;   tc = 4Mhz / (2 * DesiredRate * BRClockPeriod) - 2
                           5980         ;   DesiredRate=~4800 bps with tc=0x18 and BRClockPeriod=16
   F869 FF                 5981         .byte   0xff            ; end of table marker
                           5982 
                           5983 ; init SCC (8530), aux serial config
   F86A                    5984 LF86A:
   F86A CE F8 57      [ 3] 5985         ldx     #LF857
   F86D                    5986 LF86D:
   F86D A6 00         [ 4] 5987         ldaa    0,X
   F86F 81 FF         [ 2] 5988         cmpa    #0xFF
   F871 27 06         [ 3] 5989         beq     LF879
   F873 B7 18 0D      [ 4] 5990         staa    SCCCTRLA
   F876 08            [ 3] 5991         inx
   F877 20 F4         [ 3] 5992         bra     LF86D
                           5993 
                           5994 ; Setup normal SCI, 8 data bits, 1 stop bit
                           5995 ; Interrupts disabled, Transmitter and Receiver enabled
                           5996 ; prescaler = /13, SCR=/1, rate = 19200 baud at 16Mhz clock
                           5997 
   F879                    5998 LF879:
   F879 86 00         [ 2] 5999         ldaa    #0x00
   F87B B7 10 2C      [ 4] 6000         staa    SCCR1
   F87E 86 0C         [ 2] 6001         ldaa    #0x0C
   F880 B7 10 2D      [ 4] 6002         staa    SCCR2
   F883 86 30         [ 2] 6003         ldaa    #0x30           ; NEW value
   F885 B7 10 2B      [ 4] 6004         staa    BAUD
                           6005 
                           6006 ; Initialize all RAM vectors to RTI: 
                           6007 ; Opcode 0x3b into vectors at 0x0100 through 0x0139
                           6008 
   F888 CE 01 00      [ 3] 6009         ldx     #0x0100
   F88B 86 3B         [ 2] 6010         ldaa    #0x3B           ; RTI opcode
   F88D                    6011 LF88D:
   F88D A7 00         [ 4] 6012         staa    0,X
   F88F 08            [ 3] 6013         inx
   F890 08            [ 3] 6014         inx
   F891 08            [ 3] 6015         inx
   F892 8C 01 3C      [ 4] 6016         cpx     #0x013C
   F895 25 F6         [ 3] 6017         bcs     LF88D
   F897 C6 F0         [ 2] 6018         ldab    #0xF0
   F899 F7 18 04      [ 4] 6019         stab    PIA0PRA         ; enable LCD backlight, disable RESET button light
   F89C 86 7E         [ 2] 6020         ldaa    #0x7E
   F89E 97 03         [ 3] 6021         staa    MONJMP          ; Put a jump instruction here???
                           6022 
                           6023 ; Non-destructive ram test:
                           6024 ;
                           6025 ; HC11 Internal RAM: 0x0000-0x3ff
                           6026 ; External NVRAM:    0x2000-0x7fff
                           6027 ;
                           6028 ; Note:
                           6029 ; External NVRAM:    0x0400-0xfff is also available, but not tested
                           6030 
   F8A0 CE 00 00      [ 3] 6031         ldx     #0x0000
   F8A3                    6032 LF8A3:
   F8A3 E6 00         [ 4] 6033         ldab    0,X             ; save value
   F8A5 86 55         [ 2] 6034         ldaa    #0x55
   F8A7 A7 00         [ 4] 6035         staa    0,X
   F8A9 A1 00         [ 4] 6036         cmpa    0,X
   F8AB 26 19         [ 3] 6037         bne     LF8C6
   F8AD 49            [ 2] 6038         rola
   F8AE A7 00         [ 4] 6039         staa    0,X
   F8B0 A1 00         [ 4] 6040         cmpa    0,X
   F8B2 26 12         [ 3] 6041         bne     LF8C6
   F8B4 E7 00         [ 4] 6042         stab    0,X             ; restore value
   F8B6 08            [ 3] 6043         inx
   F8B7 8C 04 00      [ 4] 6044         cpx     #0x0400
   F8BA 26 03         [ 3] 6045         bne     LF8BF
   F8BC CE 20 00      [ 3] 6046         ldx     #0x2000
   F8BF                    6047 LF8BF:  
   F8BF 8C 80 00      [ 4] 6048         cpx     #0x8000
   F8C2 26 DF         [ 3] 6049         bne     LF8A3
   F8C4 20 04         [ 3] 6050         bra     LF8CA
                           6051 
   F8C6                    6052 LF8C6:
   F8C6 86 01         [ 2] 6053         ldaa    #0x01           ; Mark Failed RAM test
   F8C8 97 00         [ 3] 6054         staa    RAMFAIL
                           6055 ; 
   F8CA                    6056 LF8CA:
   F8CA C6 01         [ 2] 6057         ldab    #0x01
   F8CC BD FA C9      [ 6] 6058         jsr     DIAGDGT         ; write digit 1 to diag display
   F8CF B6 10 35      [ 4] 6059         ldaa    BPROT  
   F8D2 26 0F         [ 3] 6060         bne     LF8E3           ; if something is protected, jump ahead
   F8D4 B6 30 00      [ 4] 6061         ldaa    (0x3000)        ; NVRAM
   F8D7 81 7E         [ 2] 6062         cmpa    #0x7E
   F8D9 26 08         [ 3] 6063         bne     LF8E3           ; if no JMP opcode at 0x3000, skip the NVRAM hook
                           6064 
                           6065 ; NVRAM hook: EEPROM unprotected and a JMP at 0x3000
   F8DB C6 0E         [ 2] 6066         ldab    #0x0E
   F8DD BD FA C9      [ 6] 6067         jsr     DIAGDGT         ; write digit E to diag display
   F8E0 7E 30 00      [ 3] 6068         jmp     (0x3000)        ; jump to routine in NVRAM
                           6069 
                           6070 ; checking for serial connection
                           6071 
   F8E3                    6072 LF8E3:
   F8E3 CE F0 00      [ 3] 6073         ldx     #0xF000         ; timeout counter
   F8E6                    6074 LF8E6:
   F8E6 01            [ 2] 6075         nop
   F8E7 01            [ 2] 6076         nop
   F8E8 09            [ 3] 6077         dex
   F8E9 27 0B         [ 3] 6078         beq     LF8F6           ; if time is up, jump ahead
   F8EB BD FA 79      [ 6] 6079         jsr     SERIALR         ; else read serial data if available
   F8EE 24 F6         [ 3] 6080         bcc     LF8E6           ; if no data available, loop
   F8F0 81 1B         [ 2] 6081         cmpa    #0x1B           ; if serial data was read, is it an ESC?
   F8F2 27 3B         [ 3] 6082         beq     LF91D           ; if so, warm-start MINI-MON
   F8F4 20 F0         [ 3] 6083         bra     LF8E6           ; else loop
   F8F6                    6084 LF8F6:
   F8F6 B6 40 00      [ 4] 6085         ldaa    0x4000          ; NEW - is there a JMP opcode at 0x4000?
   F8F9 81 7E         [ 2] 6086         cmpa    #0x7E
   F8FB 26 0B         [ 3] 6087         bne     LF908N          ; if not, check for the regular ROM
                           6088 
   F8FD C6 0A         [ 2] 6089         ldab    #0x0A
   F8FF BD FA C9      [ 6] 6090         jsr     DIAGDGT         ; write digit A to diag display
                           6091 
   F902 BD 40 00      [ 6] 6092         jsr     0x4000          ; NEW - call external code at 0x4000
   F905 0F            [ 2] 6093         sei                     ; if it ever returns,
   F906 20 27         [ 3] 6094         bra     LF91D           ;   warm-start MINI-MON
   F908                    6095 LF908N:
   F908 B6 80 00      [ 4] 6096         ldaa    L8000           ; is there a JMP opcode at 0x8000 (regular ROM)?
   F90B 81 7E         [ 2] 6097         cmpa    #0x7E        
   F90D 26 0B         [ 3] 6098         bne     MINIMON         ; if not, jump ahead
                           6099 
                           6100 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6101 
   F90F C6 0A         [ 2] 6102         ldab    #0x0A
   F911 BD FA C9      [ 6] 6103         jsr     DIAGDGT         ; write digit A to diag display
   F914 BD 80 00      [ 6] 6104         jsr     L8000           ; NEW - call the main program (1.6 jumped here)
   F917 0F            [ 2] 6105         sei                     ; NEW - if it ever returns,
   F918 20 15         [ 3] 6106         bra     LF91D           ; NEW -   warm-start MINI-MON (1.6 restarted the boot checks)
                           6107 
   F91A                    6108 MINIMON:
   F91A C6 10         [ 2] 6109         ldab    #0x10           ; not a regular rom
   F91C BD FA C9      [ 6] 6110         jsr     DIAGDGT         ; blank the diag display
                           6111 
   F91F BD FB 0C      [ 6] 6112         jsr     SERMSGW         ; cold start MINI-MON with banner
   F922 4D 49 4E 49 2D 4D  6113         .ascis  'MINI-MON'
        4F CE
                           6114 
   F92A C6 10         [ 2] 6115         ldab    #0x10
   F92C BD FA C9      [ 6] 6116         jsr     DIAGDGT         ; blank the diag display
                           6117 
   F92F                    6118 LF91D:
   F92F 7F 00 05      [ 6] 6119         clr     MONADDR+1
   F932 7F 00 04      [ 6] 6120         clr     MONADDR
   F935 7F 00 02      [ 6] 6121         clr     MONMODE
   F938 7F 00 06      [ 6] 6122         clr     MONDATA
                           6123 
   F93B BD FB 0C      [ 6] 6124         jsr     SERMSGW
   F93E 0D 0A BE           6125         .ascis  '\r\n>'
                           6126 
                           6127 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6128 
                           6129 ; NEW - All new code here
   F941                    6130 LF941N:
   F941 BD FA BB      [ 6] 6131         jsr     LF987               ; get a character from serial
   F944 97 01         [ 3] 6132         staa    MONCHR              ; save it
   F946 81 30         [ 2] 6133         cmpa    #0x30
   F948 25 3B         [ 3] 6134         bcs     LF985N              ; lower than 0, jump
   F94A 81 39         [ 2] 6135         cmpa    #0x39
   F94C 22 0D         [ 3] 6136         bhi     LF95BN              ; higher that 9, jump
   F94E                    6137 LF94EN:
   F94E 48            [ 2] 6138         asla                        ; get nybble into 
   F94F 48            [ 2] 6139         asla
   F950 48            [ 2] 6140         asla
   F951 48            [ 2] 6141         asla
   F952 C6 04         [ 2] 6142         ldab    #0x04               
   F954 7D 00 02      [ 6] 6143         tst     MONMODE
   F957 2A 0E         [ 3] 6144         bpl     LF967N
   F959 2B 18         [ 3] 6145         bmi     LF973N
   F95B                    6146 LF95BN:
   F95B 81 41         [ 2] 6147         cmpa    #0x41               ;'A'
   F95D 25 26         [ 3] 6148         bcs     LF985N
   F95F 81 47         [ 2] 6149         cmpa    #0x47               ;'G'
   F961 24 22         [ 3] 6150         bcc     LF985N
   F963 80 37         [ 2] 6151         suba    #0x37               ; convert to nybble
   F965 20 E7         [ 3] 6152         bra     LF94EN
   F967                    6153 LF967N:
   F967 49            [ 2] 6154         rola
   F968 79 00 05      [ 6] 6155         rol     MONADDR+1
   F96B 79 00 04      [ 6] 6156         rol     MONADDR
   F96E 5A            [ 2] 6157         decb
   F96F 26 F6         [ 3] 6158         bne     LF967N
   F971 27 0B         [ 3] 6159         beq     LF97EN
   F973                    6160 LF973N:
   F973 49            [ 2] 6161         rola
   F974 79 00 06      [ 6] 6162         rol     MONDATA
   F977 5A            [ 2] 6163         decb
   F978 26 F9         [ 3] 6164         bne     LF973N
   F97A 86 C0         [ 2] 6165         ldaa    #0xC0
   F97C 97 02         [ 3] 6166         staa    MONMODE
   F97E                    6167 LF97EN:
   F97E 96 01         [ 3] 6168         ldaa    MONCHR
   F980                    6169 LF980N:
   F980 BD FA A3      [ 6] 6170         jsr     SERIALW
   F983 20 BC         [ 3] 6171         bra     LF941N
   F985                    6172 LF985N:
   F985 81 3A         [ 2] 6173         cmpa    #0x3A               ;':'
   F987 26 06         [ 3] 6174         bne     LF98FN
   F989 C6 80         [ 2] 6175         ldab    #0x80
   F98B D7 02         [ 3] 6176         stab    MONMODE
   F98D 20 F1         [ 3] 6177         bra     LF980N
   F98F                    6178 LF98FN:
   F98F 81 47         [ 2] 6179         cmpa    #0x47               ;'G'
   F991 26 08         [ 3] 6180         bne     LF99BN
   F993 BD FA A3      [ 6] 6181         jsr     SERIALW
   F996 9D 03         [ 5] 6182         jsr     MONJMP
   F998 7E F9 2F      [ 3] 6183         jmp     LF91D
   F99B                    6184 LF99BN:
   F99B 81 2F         [ 2] 6185         cmpa    #0x2F               ;'/'
   F99D 26 0D         [ 3] 6186         bne     LF9ACN
   F99F 20 1C         [ 3] 6187         bra     LF9BDN
   F9A1                    6188 LF9A1N:
   F9A1 BD FA A3      [ 6] 6189         jsr     SERIALW
   F9A4 BD F9 D9      [ 6] 6190         jsr     LF9D9N
   F9A7 7F 00 02      [ 6] 6191         clr     MONMODE
   F9AA 20 95         [ 3] 6192         bra     LF941N
   F9AC                    6193 LF9ACN:
   F9AC 81 2E         [ 2] 6194         cmpa    #0x2E               ;'.'
   F9AE 26 14         [ 3] 6195         bne     LF9C4N
   F9B0 86 5E         [ 2] 6196         ldaa    #0x5E               ;'^'
   F9B2 BD FA A3      [ 6] 6197         jsr     SERIALW
   F9B5 7C 00 05      [ 6] 6198         inc     MONADDR+1
   F9B8 26 03         [ 3] 6199         bne     LF9BDN
   F9BA 7C 00 04      [ 6] 6200         inc     MONADDR
   F9BD                    6201 LF9BDN:
   F9BD BD FA 6C      [ 6] 6202         jsr     LFA6CN
   F9C0 86 2F         [ 2] 6203         ldaa    #0x2F               ;'/'
   F9C2 20 DD         [ 3] 6204         bra     LF9A1N
   F9C4                    6205 LF9C4N:
   F9C4 81 2C         [ 2] 6206         cmpa    #0x2C               ;','
   F9C6 26 2D         [ 3] 6207         bne     LF9F5N
   F9C8 86 21         [ 2] 6208         ldaa    #0x21               ;'!'
   F9CA BD FA A3      [ 6] 6209         jsr     SERIALW
   F9CD 96 05         [ 3] 6210         ldaa    MONADDR+1
   F9CF 26 03         [ 3] 6211         bne     LF9D4N
   F9D1 7A 00 04      [ 6] 6212         dec     MONADDR
   F9D4                    6213 LF9D4N:
   F9D4 7A 00 05      [ 6] 6214         dec     MONADDR+1
   F9D7 20 E4         [ 3] 6215         bra     LF9BDN
   F9D9                    6216 LF9D9N:
   F9D9 18 DE 04      [ 5] 6217         ldy     MONADDR
   F9DC 18 A6 00      [ 5] 6218         ldaa    0,Y
                           6219 
                           6220 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6221 
                           6222 ; convert A to 2 hex digits and transmit
   F9DF                    6223 SERHEXW:
   F9DF 36            [ 3] 6224         psha
   F9E0 44            [ 2] 6225         lsra
   F9E1 44            [ 2] 6226         lsra
   F9E2 44            [ 2] 6227         lsra
   F9E3 44            [ 2] 6228         lsra
   F9E4 BD F9 E8      [ 6] 6229         jsr     LF938
   F9E7 32            [ 4] 6230         pula
   F9E8                    6231 LF938:
   F9E8 84 0F         [ 2] 6232         anda    #0x0F
   F9EA 8A 30         [ 2] 6233         oraa    #0x30
   F9EC 81 3A         [ 2] 6234         cmpa    #0x3A
   F9EE 25 02         [ 3] 6235         bcs     LF942
   F9F0 8B 07         [ 2] 6236         adda    #0x07
   F9F2                    6237 LF942:
   F9F2 7E FA A3      [ 3] 6238         jmp     SERIALW
                           6239 
                           6240 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6241 
                           6242 ; NEW - - All new code here
   F9F5                    6243 LF9F5N:
   F9F5 81 0D         [ 2] 6244         cmpa    #0x0D               ;CR
   F9F7 26 20         [ 3] 6245         bne     LFA19N
   F9F9 4F            [ 2] 6246         clra
   F9FA                    6247 LF9FAN:
   F9FA D6 02         [ 3] 6248         ldab    MONMODE
   F9FC C4 40         [ 2] 6249         andb    #0x40
   F9FE 97 02         [ 3] 6250         staa    MONMODE
   FA00 5D            [ 2] 6251         tstb
   FA01 27 10         [ 3] 6252         beq     LFA13N
   FA03 96 06         [ 3] 6253         ldaa    MONDATA
   FA05 18 DE 04      [ 5] 6254         ldy     MONADDR
   FA08 18 A7 00      [ 5] 6255         staa    0,Y
   FA0B 7C 00 05      [ 6] 6256         inc     MONADDR+1
   FA0E 26 03         [ 3] 6257         bne     LFA13N
   FA10 7C 00 04      [ 6] 6258         inc     MONADDR
   FA13                    6259 LFA13N:
   FA13 7F 00 06      [ 6] 6260         clr     MONDATA
   FA16 7E F9 7E      [ 3] 6261         jmp     LF97EN
   FA19                    6262 LFA19N:
   FA19 81 20         [ 2] 6263         cmpa    #0x20               ;' '
   FA1B 26 04         [ 3] 6264         bne     LFA21N
   FA1D 86 80         [ 2] 6265         ldaa    #0x80
   FA1F 20 D9         [ 3] 6266         bra     LF9FAN
   FA21                    6267 LFA21N:
   FA21 81 0A         [ 2] 6268         cmpa    #0x0A               ;LF
   FA23 26 03         [ 3] 6269         bne     LFA28N
   FA25 7E F9 2F      [ 3] 6270         jmp     LF91D
   FA28                    6271 LFA28N:
   FA28 81 57         [ 2] 6272         cmpa    #0x57               ;'W'
   FA2A 26 08         [ 3] 6273         bne     LFA34N
   FA2C BD FB 0C      [ 6] 6274         jsr     SERMSGW
   FA2F 57 4F 4F 46 A1     6275         .ascis  'WOOF!'
   FA34                    6276 LFA34N:
   FA34 81 4C         [ 2] 6277         cmpa    #0x4C               ;'L'
   FA36 26 2F         [ 3] 6278         bne     LFA67N
   FA38 BD FA A9      [ 6] 6279         jsr     LF975
   FA3B                    6280 LFA3BN:
   FA3B CE 00 00      [ 3] 6281         ldx     #0x0000
   FA3E BD FA 6F      [ 6] 6282         jsr     LFA6FN
   FA41 86 3A         [ 2] 6283         ldaa    #0x3A               ;':'
   FA43 BD FA A3      [ 6] 6284         jsr     SERIALW
   FA46                    6285 LFA46N:
   FA46 BD F9 D9      [ 6] 6286         jsr     LF9D9N
   FA49 86 20         [ 2] 6287         ldaa    #0x20               ;' '
   FA4B 08            [ 3] 6288         inx
   FA4C 8C 00 10      [ 4] 6289         cpx     #0x0010
   FA4F 25 02         [ 3] 6290         bcs     LFA53N
   FA51 86 0D         [ 2] 6291         ldaa    #0x0D               ;CR
   FA53                    6292 LFA53N:
   FA53 7C 00 05      [ 6] 6293         inc     MONADDR+1
   FA56 26 03         [ 3] 6294         bne     LFA5BN
   FA58 7C 00 04      [ 6] 6295         inc     MONADDR
   FA5B                    6296 LFA5BN:
   FA5B BD FA A3      [ 6] 6297         jsr     SERIALW
   FA5E 81 20         [ 2] 6298         cmpa    #0x20               ;' '
   FA60 27 E4         [ 3] 6299         beq     LFA46N
   FA62 BD FA 79      [ 6] 6300         jsr     SERIALR
   FA65 24 D4         [ 3] 6301         bcc     LFA3BN
   FA67                    6302 LFA67N:
   FA67 86 07         [ 2] 6303         ldaa    #0x07               ;BEL
   FA69 7E F9 80      [ 3] 6304         jmp     LF980N
   FA6C                    6305 LFA6CN:
   FA6C BD FA A9      [ 6] 6306         jsr     LF975
   FA6F                    6307 LFA6FN:
   FA6F 96 04         [ 3] 6308         ldaa    MONADDR
   FA71 BD F9 DF      [ 6] 6309         jsr     SERHEXW
   FA74 96 05         [ 3] 6310         ldaa    MONADDR+1
   FA76 7E F9 DF      [ 3] 6311         jmp     SERHEXW
                           6312 
                           6313 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6314 
                           6315 ; serial read non-blocking
   FA79                    6316 SERIALR:
   FA79 B6 10 2E      [ 4] 6317         ldaa    SCSR  
   FA7C 85 20         [ 2] 6318         bita    #0x20
   FA7E 26 09         [ 3] 6319         bne     LF955
   FA80 0C            [ 2] 6320         clc
   FA81 39            [ 5] 6321         rts
                           6322 
                           6323 ; serial blocking read
   FA82                    6324 SERBLKR:
   FA82 B6 10 2E      [ 4] 6325         ldaa    SCSR            ; read serial status
   FA85 85 20         [ 2] 6326         bita    #0x20
   FA87 27 F9         [ 3] 6327         beq     SERBLKR         ; if RDRF=0, loop
                           6328 
                           6329 ; read serial data, (assumes it's ready)
   FA89                    6330 LF955:
   FA89 B6 10 2E      [ 4] 6331         ldaa    SCSR            ; read serial status
   FA8C 85 02         [ 2] 6332         bita    #0x02
   FA8E 26 09         [ 3] 6333         bne     LF965           ; if FE=1, clear it
   FA90 85 08         [ 2] 6334         bita    #0x08
   FA92 26 05         [ 3] 6335         bne     LF965           ; if OR=1, clear it
   FA94 B6 10 2F      [ 4] 6336         ldaa    SCDR            ; otherwise, good data
   FA97 0D            [ 2] 6337         sec
   FA98 39            [ 5] 6338         rts
                           6339 
   FA99                    6340 LF965:
   FA99 B6 10 2F      [ 4] 6341         ldaa    SCDR            ; clear any error
   FA9C 86 2F         [ 2] 6342         ldaa    #0x2F           ; '/'   
   FA9E BD FA A3      [ 6] 6343         jsr     SERIALW
   FAA1 20 DF         [ 3] 6344         bra     SERBLKR         ; go to wait for a character
                           6345 
                           6346 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6347 
                           6348 ; Send A to SCI with CR turned to CRLF
   FAA3                    6349 SERIALW:
   FAA3 81 0D         [ 2] 6350         cmpa    #0x0D           ; CR?
   FAA5 27 02         [ 3] 6351         beq     LF975           ; if so echo CR+LF
   FAA7 20 07         [ 3] 6352         bra     SERRAWW         ; else just echo it
   FAA9                    6353 LF975:
   FAA9 86 0D         [ 2] 6354         ldaa    #0x0D
   FAAB BD FA B0      [ 6] 6355         jsr     SERRAWW
   FAAE 86 0A         [ 2] 6356         ldaa    #0x0A
                           6357 
                           6358 ; send a char to SCI
   FAB0                    6359 SERRAWW:
   FAB0 F6 10 2E      [ 4] 6360         ldab    SCSR            ; wait for ready to send
   FAB3 C5 40         [ 2] 6361         bitb    #0x40
   FAB5 27 F9         [ 3] 6362         beq     SERRAWW
   FAB7 B7 10 2F      [ 4] 6363         staa    SCDR            ; send it
   FABA 39            [ 5] 6364         rts
                           6365 
                           6366 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6367 ; Blocking serial read, converted to upper case
                           6368 ; (unused in 1.6, now used by MINI-MON)
   FABB                    6369 LF987:
   FABB BD FA 82      [ 6] 6370         jsr     SERBLKR         ; get a serial char
   FABE 81 7A         [ 2] 6371         cmpa    #0x7A           ;'z'
   FAC0 22 06         [ 3] 6372         bhi     LF994
   FAC2 81 61         [ 2] 6373         cmpa    #0x61           ;'a'
   FAC4 25 02         [ 3] 6374         bcs     LF994
   FAC6 82 20         [ 2] 6375         sbca    #0x20           ;convert to upper case?
   FAC8                    6376 LF994:
   FAC8 39            [ 5] 6377         rts
                           6378 
                           6379 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6380 
                           6381 ; Write hex digit arg in B to diagnostic lights
                           6382 ; or B=0x10 or higher for blank
                           6383 
   FAC9                    6384 DIAGDGT:
   FAC9 36            [ 3] 6385         psha
   FACA C1 11         [ 2] 6386         cmpb    #0x11
   FACC 25 02         [ 3] 6387         bcs     LF99C
   FACE C6 10         [ 2] 6388         ldab    #0x10
   FAD0                    6389 LF99C:
   FAD0 CE FA E8      [ 3] 6390         ldx     #LF9B4
   FAD3 3A            [ 3] 6391         abx
   FAD4 A6 00         [ 4] 6392         ldaa    0,X
   FAD6 B7 18 06      [ 4] 6393         staa    PIA0PRB         ; write arg to local data bus
   FAD9 B6 18 04      [ 4] 6394         ldaa    PIA0PRA         ; read from Port A
   FADC 8A 20         [ 2] 6395         oraa    #0x20           ; bit 5 high
   FADE B7 18 04      [ 4] 6396         staa    PIA0PRA         ; write back to Port A
   FAE1 84 DF         [ 2] 6397         anda    #0xDF           ; bit 5 low
   FAE3 B7 18 04      [ 4] 6398         staa    PIA0PRA         ; write back to Port A
   FAE6 32            [ 4] 6399         pula
   FAE7 39            [ 5] 6400         rts
                           6401 
                           6402 ; 7 segment patterns - XGFEDCBA
   FAE8                    6403 LF9B4:
   FAE8 C0                 6404         .byte   0xc0            ; 0
   FAE9 F9                 6405         .byte   0xf9            ; 1
   FAEA A4                 6406         .byte   0xa4            ; 2
   FAEB B0                 6407         .byte   0xb0            ; 3
   FAEC 99                 6408         .byte   0x99            ; 4
   FAED 92                 6409         .byte   0x92            ; 5
   FAEE 82                 6410         .byte   0x82            ; 6
   FAEF F8                 6411         .byte   0xf8            ; 7
   FAF0 80                 6412         .byte   0x80            ; 8
   FAF1 90                 6413         .byte   0x90            ; 9
   FAF2 88                 6414         .byte   0x88            ; A 
   FAF3 83                 6415         .byte   0x83            ; b
   FAF4 C6                 6416         .byte   0xc6            ; C
   FAF5 A1                 6417         .byte   0xa1            ; d
   FAF6 86                 6418         .byte   0x86            ; E
   FAF7 8E                 6419         .byte   0x8e            ; F
   FAF8 FF                 6420         .byte   0xff            ; blank
                           6421 
                           6422 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6423 
                           6424 ; Write arg in B to Button Lights
   FAF9                    6425 BUTNLIT:
   FAF9 36            [ 3] 6426         psha
   FAFA F7 18 06      [ 4] 6427         stab    PIA0PRB         ; write arg to local data bus
   FAFD B6 18 04      [ 4] 6428         ldaa    PIA0PRA         ; read from Port A
   FB00 84 EF         [ 2] 6429         anda    #0xEF           ; bit 4 low
   FB02 B7 18 04      [ 4] 6430         staa    PIA0PRA         ; write back to Port A
   FB05 8A 10         [ 2] 6431         oraa    #0x10           ; bit 4 high
   FB07 B7 18 04      [ 4] 6432         staa    PIA0PRA         ; write this to Port A
   FB0A 32            [ 4] 6433         pula
   FB0B 39            [ 5] 6434         rts
                           6435 
                           6436 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
                           6437 
                           6438 ; Send rom message via SCI
   FB0C                    6439 SERMSGW:
   FB0C 18 38         [ 6] 6440         puly
   FB0E                    6441 LF9DA:
   FB0E 18 A6 00      [ 5] 6442         ldaa    0,Y
   FB11 27 09         [ 3] 6443         beq     LF9E8           ; if zero terminated, return
   FB13 2B 0C         [ 3] 6444         bmi     LF9ED           ; if high bit set..do last char and return
   FB15 BD FA B0      [ 6] 6445         jsr     SERRAWW         ; else send char
   FB18 18 08         [ 4] 6446         iny
   FB1A 20 F2         [ 3] 6447         bra     LF9DA           ; and loop for next one
                           6448 
   FB1C                    6449 LF9E8:
   FB1C 18 08         [ 4] 6450         iny                     ; setup return address and return
   FB1E 18 3C         [ 5] 6451         pshy
   FB20 39            [ 5] 6452         rts
                           6453 
   FB21                    6454 LF9ED:
   FB21 84 7F         [ 2] 6455         anda    #0x7F           ; remove top bit
   FB23 BD FA B0      [ 6] 6456         jsr     SERRAWW         ; send char
   FB26 20 F4         [ 3] 6457         bra     LF9E8           ; and we're done
   FB28 39            [ 5] 6458         rts
                           6459 
   FB29                    6460 DORTS:
   FB29 39            [ 5] 6461         rts
   FB2A                    6462 DORTI:        
   FB2A 3B            [12] 6463         rti
                           6464 
                           6465 ; all 0xffs in this gap
                           6466 
   FFA0                    6467         .org    0xFFA0
                           6468 
   FFA0 7E FB 29      [ 3] 6469         jmp     DORTS
   FFA3 7E FB 29      [ 3] 6470         jmp     DORTS
   FFA6 7E FB 29      [ 3] 6471         jmp     DORTS
   FFA9 7E F9 DF      [ 3] 6472         jmp     SERHEXW
   FFAC 7E FB 0C      [ 3] 6473         jmp     SERMSGW      
   FFAF 7E FA 79      [ 3] 6474         jmp     SERIALR     
   FFB2 7E FA A3      [ 3] 6475         jmp     SERIALW      
   FFB5 7E F9 1A      [ 3] 6476         jmp     MINIMON
   FFB8 7E FA C9      [ 3] 6477         jmp     DIAGDGT 
   FFBB 7E FA F9      [ 3] 6478         jmp     BUTNLIT 
                           6479 
   FFBE FF                 6480        .byte    0xff
   FFBF FF                 6481        .byte    0xff
                           6482 
                           6483 ; Vectors
                           6484 
   FFC0 FB 2A              6485        .word   DORTI            ; Stub RTI
   FFC2 FB 2A              6486        .word   DORTI            ; Stub RTI
   FFC4 FB 2A              6487        .word   DORTI            ; Stub RTI
   FFC6 FB 2A              6488        .word   DORTI            ; Stub RTI
   FFC8 FB 2A              6489        .word   DORTI            ; Stub RTI
   FFCA FB 2A              6490        .word   DORTI            ; Stub RTI
   FFCC FB 2A              6491        .word   DORTI            ; Stub RTI
   FFCE FB 2A              6492        .word   DORTI            ; Stub RTI
   FFD0 FB 2A              6493        .word   DORTI            ; Stub RTI
   FFD2 FB 2A              6494        .word   DORTI            ; Stub RTI
   FFD4 FB 2A              6495        .word   DORTI            ; Stub RTI
                           6496 
   FFD6 01 00              6497         .word  0x0100           ; SCI
   FFD8 01 03              6498         .word  0x0103           ; SPI
   FFDA 01 06              6499         .word  0x0106           ; PA accum. input edge
   FFDC 01 09              6500         .word  0x0109           ; PA Overflow
                           6501 
   FFDE FB 2A              6502         .word  DORTI            ; Stub RTI
                           6503 
   FFE0 01 0C              6504         .word  0x010c           ; TI4O5
   FFE2 01 0F              6505         .word  0x010f           ; TOC4
   FFE4 01 12              6506         .word  0x0112           ; TOC3
   FFE6 01 15              6507         .word  0x0115           ; TOC2
   FFE8 01 18              6508         .word  0x0118           ; TOC1
   FFEA 01 1B              6509         .word  0x011b           ; TIC3
   FFEC 01 1E              6510         .word  0x011e           ; TIC2
   FFEE 01 21              6511         .word  0x0121           ; TIC1
   FFF0 01 24              6512         .word  0x0124           ; RTI
   FFF2 01 27              6513         .word  0x0127           ; ~IRQ
   FFF4 01 2A              6514         .word  0x012a           ; XIRQ
   FFF6 01 2D              6515         .word  0x012d           ; SWI
   FFF8 01 30              6516         .word  0x0130           ; ILLEGAL OPCODE
   FFFA 01 33              6517         .word  0x0133           ; COP Failure
   FFFC 01 36              6518         .word  0x0136           ; COP Clock Monitor Fail
                           6519 
   FFFE F8 00              6520         .word  RESET            ; Reset
                           6521 
