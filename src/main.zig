//! App shell: the SDL platform layer and nothing else.
//!
//! Uses SDL's main-callback model (`init` / `iterate` / `event` / `quit`
//! below, installed via `comptime { _ = sdl3.main_callbacks; }`): SDL owns
//! main(), calls `init` once, then `iterate` per frame and `event` per
//! event until something returns `.success`.
//!
//! flecs is wired up and ready to use from any file:
//!
//!     const ecs = @import("zflecs");
//!
//! The window/renderer settings live in `config` over in root.zig.

const builtin = @import("builtin");
const std = @import("std");
const sdl3 = @import("sdl3");

const zig_sdl3_practice = @import("zig_sdl3_practice");
const config = zig_sdl3_practice.config;

// Use main callbacks. Skipped in tests: `zig build test` compiles this file
// with the test runner as the root, and SDL's callback machinery has no
// `main` to attach to there.
comptime {
    if (!builtin.is_test) _ = sdl3.main_callbacks;
}

const init_flags = sdl3.InitFlags{ .video = true };

// Disable main hack.
pub const _start = void;
pub const WinMainCRTStartup = void;

/// For logging system messages.
const log_app = sdl3.log.Category.application;

/// App state: everything that outlives the window.
const AppState = struct {
    frame_capper: sdl3.extras.FramerateCapper(f32),
    window: sdl3.video.Window,
    renderer: sdl3.render.Renderer,
};

/// Do initialization logic here.
pub fn init(
    init_data: sdl3.Init,
) !struct { AppState, sdl3.AppResult } {
    // Setup SDL3.
    _ = try sdl3.setMemoryFunctionsByAllocator(init_data.gpa);
    sdl3.log.setAllPriorities(.info);
    sdl3.log.setLogOutputFunction(void, &sdl3.extras.loggers.zigLog, null);
    try sdl3.init(init_flags);

    try log_app.logInfo("Starting application...", .{});

    // Setup initial data.
    const window, const renderer = try sdl3.render.Renderer.initWithWindow(
        config.game_title,
        config.window_width,
        config.window_height,
        .{},
    );
    errdefer renderer.deinit();
    errdefer window.deinit();
    var frame_capper = sdl3.extras.FramerateCapper(f32){ .mode = .{ .unlimited = {} } };
    renderer.setVSync(.{ .on_each_num_refresh = 1 }) catch {
        // Cap frame rate if vsync is not available so we don't burn CPU time.
        frame_capper.mode = .{ .limited = config.fps };
    };

    try log_app.logInfo("Finished initializing", .{});
    return .{
        .{
            .frame_capper = frame_capper,
            .window = window,
            .renderer = renderer,
        },
        .run,
    };
}

/// Frame logic: measure dt, clear, present. Your per-frame code goes here.
pub fn iterate(
    app_state: *AppState,
) !sdl3.AppResult {
    const dt = app_state.frame_capper.delay();
    _ = dt; // frame time in seconds — pass to your simulation

    try app_state.renderer.setDrawColor(.{ .r = 30, .g = 30, .b = 46, .a = 255 });
    try app_state.renderer.clear();

    try app_state.renderer.present();

    return .run;
}

/// Handle events here: keys, mouse, window events, ...
pub fn event(
    app_state: *AppState,
    curr_event: sdl3.events.Event,
) !sdl3.AppResult {
    _ = app_state;
    switch (curr_event) {
        .terminating, .quit => return .success,
        else => {},
    }
    return .run;
}

/// Quit logic here.
pub fn quit(
    app_state: ?*AppState,
    result: sdl3.AppResult,
) void {
    _ = result;
    if (app_state) |val| {
        val.renderer.deinit();
        val.window.deinit();
    }

    sdl3.quit(init_flags);
    sdl3.shutdown();
}
