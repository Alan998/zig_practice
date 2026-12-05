const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // The library module: code you want reusable and testable, re-exported
    // from src/root.zig. Delete this (and the import below) for an
    // app-only project.
    const mod = b.addModule("zig_sdl3_practice", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
    });

    // The executable: the SDL3 app shell.
    const exe = b.addExecutable(.{
        .name = "zig_sdl3_practice",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "zig_sdl3_practice", .module = mod },
            },
        }),
    });

    // SDL3 bindings. Builds SDL from source, so no system SDL is required.
    // Extra options (ext_image, ext_ttf, ext_mixer, ...) are listed in the
    // commented block below.
    const sdl3 = b.dependency("sdl3", .{
        .target = target,
        .optimize = optimize,

        // Lib options.
        // .ext_image = false,
        // .ext_mixer = false,
        // .ext_net = false,
        // .ext_shadercross = false,
        // .ext_shadercross_dxc = false,
        // .ext_ttf = false,
        // .log_message_stack_size = 1024,
        // .main = false,
        // .renderer_debug_text_stack_size = 1024,
    });
    exe.root_module.addImport("sdl3", sdl3.module("sdl3"));

    // zflecs bindings + the flecs C library. Use from any file with
    // `const ecs = @import("zflecs");`.
    const zflecs = b.dependency("zflecs", .{});
    exe.root_module.addImport("zflecs", zflecs.module("root"));
    exe.root_module.linkLibrary(zflecs.artifact("flecs"));

    // The library module gets the same imports, so library code (and
    // `zig build test`) can use SDL and flecs too.
    mod.addImport("sdl3", sdl3.module("sdl3"));
    mod.addImport("zflecs", zflecs.module("root"));
    mod.linkLibrary(zflecs.artifact("flecs"));

    b.installArtifact(exe);

    // `zig build run` — add args after `--`, e.g. `zig build run -- foo`.
    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();

    // `zig build test` — runs the test blocks of both modules.
    const mod_tests = b.addTest(.{ .root_module = mod });
    const run_mod_tests = b.addRunArtifact(mod_tests);
    const exe_tests = b.addTest(.{ .root_module = exe.root_module });
    const run_exe_tests = b.addRunArtifact(exe_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);
    test_step.dependOn(&run_exe_tests.step);
}
