# Cyberstar 1.7 EPROM image disassembly - DVD version

Cyberstar 1.7 is Cyberstar 1.6 adapted for DVD media in place of SVHS tape.
The two listings share label names, so they can be compared side by side
(see the note on labels at the top of cyberstar17.asm).

## Changes from 1.6

### SVHS tape handling removed

These routines are still in the ROM, but 1.7 no longer reaches them.  They are
marked as unreachable in the listing.

- The tape start sequence after `L8680` (start the deck, wait, stop it with code 0xFD)
  is skipped.
- `L86A4` no longer waits for the deck to report the tape running (PORTE bit 7).
- The showtape check in `L9D18` is replaced by a stub that always reports a valid
  tape.  In 1.6 it waited up to 30 seconds for a tape type command (A, K, O, P, L or R),
  read 3 code bytes from the tape data, and validated them, including the
  "Generic Showtape" case.
- Boot no longer erases the re-valid tape section of NVRAM (the `jsr LAB17` call is gone).
- The "Tape start" message is now "DVD data".

### Startup

- The NVRAM version byte at 0x0400 is 8 (1.6 uses 7).
- The credits are always shown.  1.6 skipped them if UP and DOWN were held.
- A new "Press Enter for Diagnostics" prompt waits 30 seconds for ENTER, running
  the random movements meanwhile.
- The default at `LF7C0` changes from 0x00 to 0x01 (possibly the R12/CNR selection).

### Boot and monitor (0xF800 page)

- EEPROM block protection is turned off at reset (BPROT = 0x00; 1.6 protected
  everything except 0x0E00-0x0E1F unless 0xDB was in RAM 0x0007).  As a result,
  the NVRAM hook at 0x3000 is always active.
- If 0x4000 starts with a JMP opcode (0x7E), the code there is called before the
  main program.
- If the main program returns, the boot code warm-starts MINI-MON.  1.6 repeated
  the boot checks instead.
- The serial port runs at 19200 baud (1.6: 9600).
- MINI-MON is now a working monitor:

  | Key | Action |
  |---|---|
  | hex digits | enter an address (or data after `:`) |
  | `:` | switch to data entry |
  | CR or space | store the data byte and advance |
  | `/` | examine the current address |
  | `.` / `,` | next / previous address |
  | `L` | dump 16 bytes |
  | `G` | call the current address (through a JMP at RAM 0x0003) |
  | LF | restart the monitor |
  | `W` | print "WOOF!" |
