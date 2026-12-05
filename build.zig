const std = @import("std");

/// Every practice, one directory each under `src/practices/<name>/main.zig`.
/// Add a name here to pick up a new practice, then run it with
/// `zig build run -Dpractice=<name>`.
const practices = [_][]const u8{
    "hello_flecs",
    "sdl_shell",
};

fn practiceList(allocator: std.mem.Allocator) []const u8 {
    return std.mem.join(allocator, ", ", &practices) catch @panic("OOM");
}

fn hasPractice(name: []const u8) bool {
    for (practices) |practice| {
        if (std.mem.eql(u8, practice, name)) return true;
    }
    return false;
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // The library module: code shared between practices, re-exported from
    // src/root.zig.
    const mod = b.addModule("zig_sdl3_practice", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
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

    // zflecs bindings + the flecs C library. Use from any file with
    // `const ecs = @import("zflecs");`.
    const zflecs = b.dependency("zflecs", .{});

    // `zig build run -Dpractice=<name>` — builds and runs that practice only.
    const practice = b.option([]const u8, "practice", b.fmt(
        "Practice to run with `zig build run` ({s})",
        .{practiceList(b.allocator)},
    ));
    const run_step = b.step("run", "Run one practice: zig build run -Dpractice=<name>");

    // `zig build test` — runs the test blocks of the library and of every
    // practice.
    const test_step = b.step("test", "Run tests");

    // The library gets the same imports, so library code (and its tests) can
    // use SDL and flecs too.
    mod.addImport("sdl3", sdl3.module("sdl3"));
    mod.addImport("zflecs", zflecs.module("root"));
    mod.linkLibrary(zflecs.artifact("flecs"));

    const mod_tests = b.addTest(.{ .root_module = mod });
    test_step.dependOn(&b.addRunArtifact(mod_tests).step);

    for (practices) |name| {
        const practice_mod = b.createModule(.{
            .root_source_file = b.path(b.fmt("src/practices/{s}/main.zig", .{name})),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "zig_sdl3_practice", .module = mod },
                .{ .name = "sdl3", .module = sdl3.module("sdl3") },
                .{ .name = "zflecs", .module = zflecs.module("root") },
            },
        });
        practice_mod.linkLibrary(zflecs.artifact("flecs"));

        // `zig build` installs every practice into zig-out/bin/.
        const exe = b.addExecutable(.{ .name = name, .root_module = practice_mod });
        const install = b.addInstallArtifact(exe, .{});
        b.getInstallStep().dependOn(&install.step);

        const tests = b.addTest(.{ .root_module = practice_mod });
        test_step.dependOn(&b.addRunArtifact(tests).step);

        // Args after `--` are passed through, e.g. `zig build run -Dpractice=x -- foo`.
        if (practice) |wanted| {
            if (std.mem.eql(u8, wanted, name)) {
                const run_cmd = b.addRunArtifact(exe);
                run_cmd.step.dependOn(&install.step);
                run_cmd.addPassthruArgs();
                run_step.dependOn(&run_cmd.step);
            }
        }
    }

    // A missing or mistyped -Dpractice is an error, not a silent no-op.
    if (practice) |wanted| {
        if (!hasPractice(wanted)) {
            const msg = b.fmt("unknown practice '{s}'. Available: {s}", .{
                wanted,
                practiceList(b.allocator),
            });
            run_step.dependOn(&b.addFail(msg).step);
        }
    } else {
        const msg = b.fmt("no practice given. Use: zig build run -Dpractice=<name> ({s})", .{
            practiceList(b.allocator),
        });
        run_step.dependOn(&b.addFail(msg).step);
    }
}
