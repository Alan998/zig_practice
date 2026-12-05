//! Root of the library module (imported as `@import("zig_sdl3_practice")`).
//!
//! Only public declarations re-exported from here are visible to
//! consumers — like `main.zig`, which imports this module. Grow this
//! file into the index of your library as you add parts under `src/`.
//!
//! `sdl3` and `zflecs` are importable from every file of this module
//! (wired up in build.zig), so library code and `zig build test` can
//! use them freely.

const std = @import("std");

/// Tweakable constants shared by the whole project.
pub const config = struct {
    /// Window size, in points.
    pub const window_width = 640;
    pub const window_height = 480;

    /// Title shown in the window's title bar.
    pub const game_title: [:0]const u8 = "Zig SDL3 Practice";

    /// Fallback frame cap for when vsync is unavailable.
    pub const fps = 60;
};

// Replace this placeholder with real tests for your library.
test "config sanity" {
    try std.testing.expect(config.window_width > 0);
    try std.testing.expect(config.window_height > 0);
    try std.testing.expect(config.fps > 0);
}
