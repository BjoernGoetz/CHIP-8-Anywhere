#!/bin/sh
set -e

export SDL_VIDEODRIVER=dummy
export CHIP8_AUDIO_DUMP=/dev/null

# ROM: wait for the delay timer, then stop at an unknown opcode.
#   6006  V0 = 6
#   F015  DT = V0
#   F007  V0 = DT
#   3000  skip next if V0 == 0
#   1204  jump back to F007
#   E000  unknown opcode
printf '\140\006\360\025\360\007\060\000\022\004\340\000' > build/desktop_smoke.ch8

status=0
stderr=$(./build/chip8_desktop_sanitized build/desktop_smoke.ch8 2>&1 > /dev/null) || status=$?
[ "$status" -eq 1 ]
[ "$stderr" = "unknown opcode: E000" ]
