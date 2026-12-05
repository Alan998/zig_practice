# zig_sdl3_practice — Zig + zflecs + zig-sdl3

A practice project for getting hands-on with
[SDL3](https://wiki.libsdl.org/SDL3) (via
[zig-sdl3](https://codeberg.org/7Games/zig-sdl3)) and
[flecs](https://github.com/SanderMertens/flecs) (via
[zflecs](https://github.com/zig-gamedev/zflecs)) in Zig — learning the
bindings by using them, and developing small libraries on top of them.
It started from a starter template: the SDL app shell and build wiring
are the base, and exercises grow from there.

Pinned versions (see `build.zig.zon`):

| dependency | version |
|---|---|
| Zig | 0.17.1 |
| sdl3 | 0.2.4 (7Games fork, commit `f0500f8`) |
| zflecs | 0.2.0-dev (commit `d753086`) |

## Quick start

```sh
zig build run    # opens a 640x480 window — close it or Ctrl-C to quit
zig build test   # runs the test blocks of both modules
```

Dependencies are fetched into `zig-pkg/` on the first build, and SDL is
compiled from source, so the first build takes a minute.

## Project layout

```
.
├── build.zig          # executable + library module, SDL/flecs wiring
├── build.zig.zon      # package manifest with pinned dependencies
├── src/
│   ├── main.zig       # SDL app shell (main-callback model)
│   └── root.zig       # library root: config constants + tests
└── zig-pkg/           # fetched dependencies (git-ignored)
```

`.zig-cache/` and `zig-out/` are build artifacts and are git-ignored too.

## What's wired up

- **`build.zig.zon`** — both dependencies pinned by URL + hash. First
  build fetches them into `zig-pkg/` (cached in `~/.cache/zig`); after
  that no internet is needed.
- **`build.zig`** — an executable (`src/main.zig`) plus a library module
  (`src/root.zig`), with `sdl3` and `zflecs` imported into both and the
  flecs C library linked. Steps: `zig build`, `zig build run`,
  `zig build test`.
- **`src/main.zig`** — the SDL app shell using the main-callback model
  (`init` / `iterate` / `event` / `quit`). Frame logic goes in
  `iterate`, input handling in `event`.
- **`src/root.zig`** — the library root: window config constants and a
  placeholder test. Re-export new modules from here so `main.zig` and
  `zig build test` can reach them.

SDL3 itself is compiled from source by the sdl3 package — no system SDL
needed. Extra libraries (SDL_image, SDL_ttf, SDL_mixer, ...) are options
on `b.dependency("sdl3", ...)` in `build.zig`.

flecs is ready to use from any file:

```zig
const ecs = @import("zflecs");

const Position = struct { x: f32, y: f32 };

// ...
const world = ecs.init();
defer _ = ecs.fini(world);
ecs.COMPONENT(world, Position);
```

## Updating dependencies

```sh
zig fetch --save "git+https://github.com/zig-gamedev/zflecs#<new-rev>"
zig fetch --save "git+https://codeberg.org/7Games/zig-sdl3?ref=master#<new-rev>"
```

Check each package's `minimum_zig_version` if the build breaks after a
bump.

## Notes

### Window does not open under Wayland (`GLX` / `BadValue`)

SDL can fall back to XWayland when the compositor lacks the `fifo-v1`
protocol, and creating the OpenGL context can then fail:

```
X Error of failed request:  BadValue (integer parameter out of range for operation)
  Major opcode of failed request:  150 (GLX)
  Minor opcode of failed request:  3 (X_GLXCreateContext)
```

If that happens, force the Wayland video driver:

```sh
SDL_VIDEO_DRIVER=wayland zig build run
```

## Practice notes

One entry per topic, added as exercises get done.

### <topic>

- **Goal** — what this exercise is about.
- **What I learned** —
- **Pitfalls** —
- **References** —
