#!/bin/bash
# Linux build for the 68HC11 ROMs.  Run from a ROM's directory:
#   ../tools/build.sh <source name without .asm> <reference ROM image>

TOOLS=../tools
SOUNDS=../../M6502/tools

play () {
    command -v paplay >/dev/null && paplay "$SOUNDS/$1" 2>/dev/null
}

run () {
    echo "    $@"
    "$@"
    if [ $? -ne 0 ]; then
        echo -e "\e[41mError(s) during build.\e[0m"
        play pacman_death.wav
        exit 1
    fi
}

echo "Assembling..."
run $TOOLS/as6811 -o -p -s -l $1.asm

echo "Linking..."
run $TOOLS/aslink -n -m -u -s $1.rel

echo "Converting s19 to bin..."
run objcopy -I srec -O binary --gap-fill 0xff $1.s19 $1.bin
echo

echo "Comparing..."
run cmp -b "$2" "$1.bin"
echo

echo -e  "\e[32mSuccess!\e[0m"
play credit.wav
