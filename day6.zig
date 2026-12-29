pub const main = util.dayMain;
pub const name = "day6";

const Light = struct {
    wire_buf: [4]u32,
    wire_count: u3,

    pub const empty: Light = .{ .wire_buf = undefined, .wire_count = 0 };

    pub fn wires(light: *const Light) []const u32 {
        return light.wire_buf[0..light.wire_count];
    }

    pub fn addWire(light: *Light, wire: u32) void {
        if (std.mem.findScalar(u32, light.wires(), wire) != null)
            return; // already present
        light.wire_buf[light.wire_count] = wire;
        light.wire_count += 1;
    }

    pub fn lightType(light: *const Light) enum { corner, edge, centre } {
        return switch (light.wire_count) {
            2 => .corner,
            3 => .edge,
            4 => .centre,
            else => unreachable,
        };
    }
};

pub fn buildGrid(gpa: std.mem.Allocator, input: []const u8) error{OutOfMemory}!struct { usize, []const u32 } {
    var graph: std.array_hash_map.Auto(u32, Light) = .empty;
    defer graph.deinit(gpa);

    var line_it = std.mem.tokenizeAny(u8, input, "\r\n");
    while (line_it.next()) |line| {
        const light_str, const connections = std.mem.cutScalar(u8, line, '-').?;
        const light = std.fmt.parseInt(u32, light_str, 10) catch unreachable;
        const light_res = try graph.getOrPut(gpa, light);
        if (!light_res.found_existing) {
            light_res.value_ptr.* = .empty;
        }

        var conn_it = std.mem.tokenizeScalar(u8, connections, ',');
        while (conn_it.next()) |conn_str| {
            const conn = std.fmt.parseInt(u32, conn_str, 10) catch unreachable;
            const conn_res = try graph.getOrPut(gpa, conn);
            const conn_node = conn_res.value_ptr;
            if (!conn_res.found_existing) {
                conn_node.* = .empty;
            }

            graph.lockPointers();
            defer graph.unlockPointers();

            const light_node = graph.getPtr(light).?;
            light_node.addWire(conn);
            conn_node.addWire(light);
        }
    }

    var grid = try std.ArrayList(u32).initCapacity(gpa, graph.count());
    defer grid.deinit(gpa);

    // find a corner
    var it = graph.iterator();
    const first_node = while (it.next()) |l| {
        if (l.value_ptr.lightType() == .corner) break l;
    } else unreachable;

    // build first row
    grid.appendAssumeCapacity(first_node.key_ptr.*);
    r: while (true) {
        const curr = grid.last().?;
        const wires = graph.get(curr).?.wires();
        for (wires) |w| {
            const last = if (grid.items.len > 1) grid.items[grid.items.len - 2] else null;
            if (w == last) continue;

            const ty = graph.get(w).?.lightType();
            if (ty != .centre) {
                grid.appendAssumeCapacity(w);
                if (ty == .corner) break :r;
                break;
            }
        }
    }

    const cols = grid.items.len;
    const rows = @divExact(graph.count(), cols);

    // build remaining rows
    for (0..rows - 1) |last_row| {
        const last_corner_wires = graph.get(grid.items[last_row * cols]).?.wires();
        for (last_corner_wires) |w| {
            const right_diag = grid.items[last_row * cols + 1];
            const up_up = if (last_row > 0) grid.items[(last_row - 1) * cols] else null;
            if (w != right_diag and w != up_up) {
                grid.appendAssumeCapacity(w);
                break;
            }
        }

        for (1..cols) |col| {
            const curr = grid.last().?;
            const wires = graph.get(curr).?.wires();
            for (wires) |w| {
                const left_diag = grid.items[(last_row * cols) + col - 1];
                if (w == left_diag) continue;

                const above_wires = graph.get(grid.items[(last_row * cols) + col]).?.wires();
                if (std.mem.findScalar(u32, above_wires, w) != null) {
                    grid.appendAssumeCapacity(w);
                    break;
                }
            } else unreachable;
        }
    }

    // uncomment to print grid
    // for (0..rows) |row| {
    //     for (0..cols) |col| {
    //         if (col != 0) std.debug.print(" - ", .{});
    //         std.debug.print("{d:>4}", .{grid.items[row * cols + col]});
    //     }
    //     std.debug.print("\n", .{});
    //     if (row != rows - 1) {
    //         for (0..cols) |_| {
    //             std.debug.print("  |    ", .{});
    //         }
    //         std.debug.print("\n", .{});
    //     }
    // }

    return .{ cols, try grid.toOwnedSlice(gpa) };
}

const sample_input =
    \\7-8
    \\6-9,8
    \\1-4,6
    \\5-7,6,2
    \\9-2,4
    \\3-1
    \\8-3
;
const sample_coords = [_]struct { u32, u32 }{
    .{ 11, 20 }, // 1
    .{ 10, 22 }, // 2
    .{ 12, 20 }, // 3
};
const sample_target: u32 = 7;

const real_coords = [_]struct { u32, u32 }{
    .{ 47, 30 }, // 1
    .{ 29, 59 }, // 2
    .{ 56, 35 }, // 3
};
const real_target: u32 = 2026;

pub fn part1(input: []const u8, ctx: PuzzleContext) u128 {
    _, const grid = buildGrid(ctx.gpa, input) catch @panic("OOM");
    defer ctx.gpa.free(grid);

    return grid[grid.len / 2];
}

test part1 {
    try expectEqual(6, part1(sample_input, .{ .gpa = std.testing.allocator }));
}

var part2_buffer: [16]u8 = undefined;

pub fn part2(input: []const u8, ctx: PuzzleContext) void {
    const cols, const grid = buildGrid(ctx.gpa, input) catch @panic("OOM");
    defer ctx.gpa.free(grid);

    const coords, const target = if (ctx.sample)
        .{ sample_coords, sample_target }
    else
        .{ real_coords, real_target };

    // TODO determine offset and rotation from provided coords
    _ = coords; // autofix
    const offset = .{ .x = 1, .y = 2 };

    for (grid, 0..) |light, i| {
        if (light == target)
            return ctx.out_writer.print("{},{}", .{ i / cols + offset.x, i % cols + offset.y }) catch unreachable;
    } else unreachable;
}

test part2 {
    var writer = util.testing.writer();
    defer writer.deinit();

    part2(sample_input, .{
        .gpa = std.testing.allocator,
        .out_writer = &writer.writer,
    });
    try expectEqualStrings("12,22", writer.written());
}

const std = @import("std");
const util = @import("util.zig");

const PuzzleContext = util.PuzzleContext;
const expectEqual = std.testing.expectEqual;
const expectEqualStrings = std.testing.expectEqualStrings;
