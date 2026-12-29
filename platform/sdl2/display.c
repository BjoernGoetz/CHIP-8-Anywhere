#include "drivers.h"
#include <SDL.h>

#define SCALE 16

static SDL_Window *window;
static SDL_Renderer *renderer;

void display_init(void) {
  SDL_Init(SDL_INIT_VIDEO);
  SDL_CreateWindowAndRenderer(CHIP8_DISPLAY_WIDTH * SCALE,
                              CHIP8_DISPLAY_HEIGHT * SCALE, 0, &window,
                              &renderer);
  SDL_RenderSetLogicalSize(renderer, CHIP8_DISPLAY_WIDTH, CHIP8_DISPLAY_HEIGHT);
}

void display_update(const struct chip8 *c) {
  SDL_PumpEvents();

  SDL_SetRenderDrawColor(renderer, 0, 0, 0, 255);
  SDL_RenderClear(renderer);

  SDL_SetRenderDrawColor(renderer, 255, 255, 255, 255);
  for (int y = 0; y < CHIP8_DISPLAY_HEIGHT; y++) {
    for (int x = 0; x < CHIP8_DISPLAY_WIDTH; x++) {
      if (chip8_read_pixel(c, x, y)) {
        SDL_RenderDrawPoint(renderer, x, y);
      }
    }
  }

  SDL_RenderPresent(renderer);
}

void display_shutdown(void) {
  SDL_DestroyRenderer(renderer);
  SDL_DestroyWindow(window);
  SDL_Quit();
}
