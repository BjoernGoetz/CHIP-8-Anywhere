#include "drivers.h"
#include <SDL.h>

static const SDL_Scancode keymap[16] = {
    SDL_SCANCODE_X, SDL_SCANCODE_1, SDL_SCANCODE_2, SDL_SCANCODE_3,
    SDL_SCANCODE_Q, SDL_SCANCODE_W, SDL_SCANCODE_E, SDL_SCANCODE_A,
    SDL_SCANCODE_S, SDL_SCANCODE_D, SDL_SCANCODE_Z, SDL_SCANCODE_C,
    SDL_SCANCODE_4, SDL_SCANCODE_R, SDL_SCANCODE_F, SDL_SCANCODE_V,
};

void keyboard_init(void) {}

void keyboard_update(struct chip8 *c) {
  const Uint8 *state = SDL_GetKeyboardState(NULL);
  for (int key = 0; key < 16; key++) {
    chip8_set_key(c, key, state[keymap[key]]);
  }
}
