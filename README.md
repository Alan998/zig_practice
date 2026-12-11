# zig_sdl3_practice — Zig + zflecs + zig-sdl3

A practice project for getting hands-on with
[SDL3](https://wiki.libsdl.org/SDL3) (via
[zig-sdl3](https://codeberg.org/7Games/zig-sdl3)) and
[flecs](https://github.com/SanderMertens/flecs) (via
[zflecs](https://github.com/zig-gamedev/zflecs)) in Zig — learning the
bindings by using them, and developing small libraries on top of them.
It started from a starter template: the SDL app shell and build wiring
are the base, and exercises grow from there.

Every practice is a self-contained program under `src/practices/`, each
with its own executable.

Pinned versions (see `build.zig.zon`):

| dependency | version |
|---|---|
| Zig | 0.17.1 |
| sdl3 | 0.2.7 (7Games fork, commit `581e0c1`) |
| zflecs | 0.2.0-dev (commit `d753086`) |

## Quick start

```sh
zig build                              # builds every practice into zig-out/bin/
zig build run -Dpractice=hello_flecs   # builds and runs a single practice
zig build test                         # runs the tests of the library and every practice
```

Dependencies are fetched into `zig-pkg/` on the first build, and SDL is
compiled from source, so the first build takes a minute.

## Project layout

```
.
├── build.zig                      # practice list; one executable per practice
├── build.zig.zon                  # package manifest with pinned dependencies
└── src/
    ├── root.zig                   # shared library: config constants + tests
    └── practices/
        ├── hello_flecs/
        │   └── main.zig           # headless flecs program (plain `main`)
        └── sdl_shell/
            └── main.zig           # SDL app shell that opens a window
```

`.zig-cache/`, `zig-out/` and `zig-pkg/` are build artifacts and are
git-ignored.

## Adding a practice

1. Create `src/practices/<name>/main.zig`. Start from `hello_flecs` for a
   headless flecs exercise, or copy `sdl_shell` when it needs a window.
2. Add `"<name>"` to the `practices` list at the top of `build.zig`.
3. Run it:

   ```sh
   zig build run -Dpractice=<name>
   ```

The directory name is the executable name, so anything like `practice1`
or `practice_query` works. A practice can grow extra files next to its
`main.zig` and import them relatively, like any Zig module.

## What's wired up

- **`build.zig.zon`** — both dependencies pinned by URL + hash. First
  build fetches them into `zig-pkg/` (cached in `~/.cache/zig`); after
  that no internet is needed.
- **`build.zig`** — loops over the `practices` list and gives each one an
  executable, an install step and a test run, all with `sdl3` and
  `zflecs` imported and the flecs C library linked. `zig build run
  -Dpractice=<name>` builds and runs just that one.
- **`src/root.zig`** — the shared library: window config constants and a
  placeholder test. Code that more than one practice needs goes under
  `src/` and is re-exported from here; practices reach it through
  `@import("zig_sdl3_practice")`.
- **`src/practices/<name>/main.zig`** — one self-contained program per
  practice. `hello_flecs` has a plain `main`; `sdl_shell` uses SDL's
  main-callback model (`init` / `iterate` / `event` / `quit`), with frame
  logic in `iterate` and input handling in `event`.

SDL3 itself is compiled from source by the sdl3 package — no system SDL
needed. Extra libraries (SDL_image, SDL_ttf, SDL_mixer, ...) are options
on `b.dependency("sdl3", ...)` in `build.zig`.

Windowed practices each keep their own copy of the shell: SDL's
main-callback functions have to live in the executable's entry file, so
they can't be shared from the library.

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
SDL_VIDEO_DRIVER=wayland zig build run -Dpractice=sdl_shell
```

## Practice notes

One entry per topic, added as exercises get done.

### <topic>

- **Goal** — what this exercise is about.
- **What I learned** —
- **Pitfalls** —
- **References** —
