pub const main = util.day_main;
pub const name = "day6";

const Light = struct {
    wire_buf: [4]u32,
    wire_count: u3,

    pub const empty: Light = .{ .wire_buf = undefined, .wire_count = 0 };

    pub fn wires(light: *const Light) []const u32 {
        return light.wire_buf[0..light.wire_count];
    }

    pub fn addWire(light: *Light, wire: u32) void {
        std.debug.print("adding {d}:\n", .{wire});
        for (light.wires()) |w| {
            std.debug.print("  found {d}\n", .{w});
            if (w == wire) return; // already present
        }
        light.wire_buf[light.wire_count] = wire;
        light.wire_count += 1;
        std.debug.print("added\n", .{});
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

const Graph = std.array_hash_map.Auto(u32, Light);

pub fn get(gpa: std.mem.Allocator, graph: *Graph, light: u32) *Light {
    const res = graph.getOrPut(gpa, light) catch @panic("OOM");
    if (!res.found_existing)
        res.value_ptr.* = .empty;
    return res.value_ptr;
}

pub fn buildGraph(gpa: std.mem.Allocator, input: []const u8) error{OutOfMemory}!Graph {
    var graph: Graph = .empty;

    var line_it = std.mem.tokenizeAny(u8, input, "\r\n");
    while (line_it.next()) |line| {
        std.debug.print("'{s}'\n", .{line});
        const light_str, const connections = std.mem.cutScalar(u8, line, '-').?;
        const light = std.fmt.parseInt(u32, light_str, 10) catch unreachable;
        const light_node = get(gpa, &graph, light);
        _ = light_node; // autofix

        var conn_it = std.mem.tokenizeScalar(u8, connections, ',');
        while (conn_it.next()) |conn_str| {
            const conn = std.fmt.parseInt(u32, conn_str, 10) catch unreachable;
            const conn_node = get(gpa, &graph, conn);
            std.debug.print("adding {d} to/from {d}\n", .{ conn, light });
            const light_node2 = get(gpa, &graph, light);
            light_node2.addWire(conn);
            conn_node.addWire(light);
        }
    }

    return graph;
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
pub fn part1(gpa: std.mem.Allocator, input: []const u8) u128 {
    var graph = buildGraph(gpa, input) catch @panic("OOM");
    defer graph.deinit(gpa);

    var it = graph.iterator();
    while (it.next()) |l| {
        std.debug.print("{d}: {t}\n", .{ l.key_ptr.*, l.value_ptr.lightType() });
    }

    return graph.count();
}

test part1 {
    const gpa = std.testing.allocator;
    try expectEqual(6, part1(gpa, sample_input));
}

// pub fn part2(gpa: std.mem.Allocator, input: []const u8) u128 {
//     _ = input; // autofix
//     return 0;
// }

// test part2 {
//    const gpa = std.testing.allocator;
//    try expectEqual(0, part2(gpa, sample_input));
// }

const std = @import("std");
const util = @import("util.zig");

const expectEqual = std.testing.expectEqual;
