#!/bin/sh
set -e
mkdir -p build

CFLAGS="-std=c99 -Wall -Wextra -Wpedantic -Werror -Icore -Iplatform/common"
SANITIZE="-fsanitize=address,undefined -fno-sanitize-recover=all"
POSIX="-D_POSIX_C_SOURCE=199309L"

CORE="core/chip8.c"
COMMON="platform/common/main.c platform/common/emulator.c"
TERMINAL="platform/terminal/clock.c platform/terminal/display.c \
    platform/terminal/keyboard.c platform/terminal/sound.c"
DESKTOP="platform/terminal/clock.c platform/sdl2/display.c \
    platform/sdl2/keyboard.c platform/terminal/sound.c"

UNITY="-isystem third_party/unity third_party/unity/unity.c"
MINIAUDIO="-isystem third_party/miniaudio -lm"

build_core() {
    gcc $CFLAGS $SANITIZE $UNITY -o build/test_chip8 tests/core/test_chip8.c $CORE

    ./build/test_chip8
}

build_terminal() {
    gcc $CFLAGS $POSIX -o build/chip8 $TERMINAL $COMMON $CORE $MINIAUDIO
    gcc $CFLAGS $POSIX $SANITIZE -o build/chip8_sanitized \
        $TERMINAL $COMMON $CORE $MINIAUDIO
    gcc $CFLAGS $SANITIZE $UNITY -Iplatform/terminal -o build/test_display \
        tests/platform/terminal/test_display.c platform/terminal/display.c $CORE

    ./build/test_display
    ./tests/platform/terminal/smoke.sh
}

build_desktop() {
    # Homebrew's SDL2 is sdl2-compat, which loads SDL3 with dlopen and finds
    # it through its own rpath. The address sanitizer intercepts dlopen, so
    # that rpath isn't searched: we add SDL3's directory as our own.
    SDL3=$(brew --prefix sdl3 2> /dev/null || true)
    SDL="$(sdl2-config --cflags | sed 's/-I/-isystem /g') $(sdl2-config --libs) \
        ${SDL3:+-Wl,-rpath,$SDL3/lib}"

    gcc $CFLAGS $POSIX -o build/chip8_desktop \
        $DESKTOP $COMMON $CORE $SDL $MINIAUDIO
    gcc $CFLAGS $POSIX $SANITIZE -o build/chip8_desktop_sanitized \
        $DESKTOP $COMMON $CORE $SDL $MINIAUDIO

    ./tests/platform/desktop/smoke.sh
}

case "$1" in
    terminal) build_core; build_terminal ;;
    desktop) build_core; build_desktop ;;
    "") build_core; build_terminal; build_desktop ;;
    *) echo "usage: $0 [terminal|desktop]" >&2; exit 2 ;;
esac
