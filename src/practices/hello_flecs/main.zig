//! Minimal flecs program: two components, two systems, a few frames.
//! Headless — no SDL.
//!
//! Copy this directory to start a practice that only needs flecs; copy
//! `sdl_shell` instead when it needs a window.
//!
//! Run with: zig build run -Dpractice=hello_flecs

const std = @import("std");
const ecs = @import("zflecs");

const Position = struct { x: f32, y: f32 };
const Velocity = struct { x: f32, y: f32 };

/// Each parameter is a slice over the matched entities, so a system is just
/// a function over plain data.
fn move(positions: []Position, velocities: []const Velocity) void {
    for (positions, velocities) |*p, v| {
        p.x += v.x;
        p.y += v.y;
    }
}

fn printPositions(positions: []const Position) void {
    for (positions) |p| {
        std.debug.print("  ({d:.1}, {d:.1})\n", .{ p.x, p.y });
    }
}

pub fn main() !void {
    const world = ecs.init();
    defer _ = ecs.fini(world);

    ecs.COMPONENT(world, Position);
    ecs.COMPONENT(world, Velocity);

    _ = ecs.ADD_SYSTEM(world, "move", ecs.OnUpdate, move);
    _ = ecs.ADD_SYSTEM(world, "print positions", ecs.OnUpdate, printPositions);

    const alice = ecs.new_entity(world, "alice");
    _ = ecs.set(world, alice, Position, .{ .x = 0, .y = 0 });
    _ = ecs.set(world, alice, Velocity, .{ .x = 1, .y = 2 });

    const bob = ecs.new_entity(world, "bob");
    _ = ecs.set(world, bob, Position, .{ .x = 0, .y = 0 });
    _ = ecs.set(world, bob, Velocity, .{ .x = -1, .y = 1 });

    for (1..4) |frame| {
        std.debug.print("frame {d}:\n", .{frame});
        _ = ecs.progress(world, 0);
    }
}
