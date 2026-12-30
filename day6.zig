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

const Grid = struct {
    data: []const u32,
    inital_cols: u32,
    transform: packed struct(u4) {
        flip_x: bool = false,
        flip_y: bool = false,
        rotation: enum(u2) { @"0", @"90", @"180", @"270" } = .@"0",
    } = .{},

    pub fn cols(self: Grid) u32 {
        return switch (self.transform.rotation) {
            .@"0", .@"180" => self.inital_cols,
            .@"90", .@"270" => @intCast(@divExact(self.data.len, self.inital_cols)),
        };
    }

    pub fn rows(self: Grid) u32 {
        return @intCast(@divExact(self.data.len, self.cols()));
    }

    pub fn at(self: Grid, x: u32, y: u32) u32 {
        const new_x = if (self.transform.flip_x) self.cols() - x - 1 else x;
        const new_y = if (self.transform.flip_y) self.rows() - y - 1 else y;
        return switch (self.transform.rotation) {
            .@"0" => self.data[self.inital_cols * new_y + new_x],
            .@"90" => self.data[self.data.len - (new_x + 1) * self.inital_cols + new_y],
            .@"180" => self.data[self.data.len - (self.inital_cols * new_y + new_x) - 1],
            .@"270" => self.data[self.data.len - (self.data.len - (new_x + 1) * self.inital_cols + new_y) - 1],
        };
    }

    pub fn print(self: Grid) void {
        std.debug.print("=== rot={t}, flipX={}, flipY={} ===\n", .{ self.transform.rotation, self.transform.flip_x, self.transform.flip_y });
        for (0..self.rows()) |row| {
            const y: u32 = @intCast(row);
            for (0..self.cols()) |col| {
                const x: u32 = @intCast(col);
                if (x != 0) std.debug.print(" - ", .{});
                std.debug.print("{d:^4}", .{self.at(x, y)});
            }
            std.debug.print("\n", .{});
            if (y != self.rows() - 1) {
                for (0..self.cols()) |_| {
                    std.debug.print(" |     ", .{});
                }
                std.debug.print("\n", .{});
            }
        }
        std.debug.print("\n", .{});
    }
};

test Grid {
    var grid: Grid = .{ .inital_cols = 3, .data = &.{ 0, 1, 2, 3, 4, 5 } };
    try expectEqual(3, grid.cols());
    try expectEqual(2, grid.rows());
    try expectEqual(0, grid.at(0, 0));
    try expectEqual(1, grid.at(1, 0));
    try expectEqual(2, grid.at(2, 0));
    try expectEqual(3, grid.at(0, 1));
    try expectEqual(4, grid.at(1, 1));
    try expectEqual(5, grid.at(2, 1));

    grid.transform.rotation = .@"90";
    try expectEqual(2, grid.cols());
    try expectEqual(3, grid.rows());
    try expectEqual(3, grid.at(0, 0));
    try expectEqual(0, grid.at(1, 0));
    try expectEqual(4, grid.at(0, 1));
    try expectEqual(1, grid.at(1, 1));
    try expectEqual(5, grid.at(0, 2));
    try expectEqual(2, grid.at(1, 2));

    grid.transform.rotation = .@"180";
    try expectEqual(3, grid.cols());
    try expectEqual(2, grid.rows());
    try expectEqual(5, grid.at(0, 0));
    try expectEqual(4, grid.at(1, 0));
    try expectEqual(3, grid.at(2, 0));
    try expectEqual(2, grid.at(0, 1));
    try expectEqual(1, grid.at(1, 1));
    try expectEqual(0, grid.at(2, 1));

    grid.transform.rotation = .@"270";
    try expectEqual(2, grid.cols());
    try expectEqual(3, grid.rows());
    try expectEqual(2, grid.at(0, 0));
    try expectEqual(5, grid.at(1, 0));
    try expectEqual(1, grid.at(0, 1));
    try expectEqual(4, grid.at(1, 1));
    try expectEqual(0, grid.at(0, 2));
    try expectEqual(3, grid.at(1, 2));
}

pub fn buildGrid(gpa: std.mem.Allocator, input: []const u8) error{OutOfMemory}!Grid {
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

    return .{ .inital_cols = @intCast(cols), .data = try grid.toOwnedSlice(gpa) };
}

const Point = struct {
    x: i33,
    y: i33,

    pub fn add(a: Point, b: Point) Point {
        return .{ .x = a.x + b.x, .y = a.y + b.y };
    }

    pub fn sub(a: Point, b: Point) Point {
        return .{ .x = a.x - b.x, .y = a.y - b.y };
    }

    pub fn eql(a: Point, b: Point) bool {
        return a.x == b.x and a.y == b.y;
    }
};

const sample_input =
    \\7-8
    \\6-9,8
    \\1-4,6
    \\5-7,6,2
    \\9-2,4
    \\3-1
    \\8-3
;
const sample_points = [_]Point{
    undefined,
    .{ .x = 11, .y = 20 },
    .{ .x = 10, .y = 22 },
    .{ .x = 12, .y = 20 },
};
const sample_target: u32 = 7;

const real_points = [_]Point{
    undefined,
    .{ .x = 47, .y = 30 },
    .{ .x = 29, .y = 59 },
    .{ .x = 56, .y = 35 },
};
const real_target: u32 = 2026;

pub fn part1(input: []const u8, ctx: PuzzleContext) u128 {
    const grid = buildGrid(ctx.gpa, input) catch @panic("OOM");
    defer ctx.gpa.free(grid.data);

    return grid.data[grid.data.len / 2];
}

test part1 {
    try expectEqual(6, part1(sample_input, .{ .gpa = std.testing.allocator }));
}

pub fn part2(input: []const u8, ctx: PuzzleContext) void {
    var grid = buildGrid(ctx.gpa, input) catch @panic("OOM");
    defer ctx.gpa.free(grid.data);

    const points, const target = if (ctx.sample)
        .{ sample_points, sample_target }
    else
        .{ real_points, real_target };

    for (0..16) |transform| {
        grid.transform = @fromBackingInt(@intCast(transform));
        // grid.print();

        var fixed_points: [4]Point = undefined;
        for (0..grid.rows()) |row| {
            const y: u32 = @intCast(row);
            for (0..grid.cols()) |col| {
                const x: u32 = @intCast(col);
                switch (grid.at(x, y)) {
                    1, 2, 3 => |p| fixed_points[p] = .{ .x = x, .y = y },
                    else => |t| if (t == target) {
                        fixed_points[0] = .{ .x = x, .y = y };
                    },
                }
            }
        }
        const offset: Point = points[1].sub(fixed_points[1]);
        // const offset: Point = .{ .x = 10, .y = 20 };
        // std.debug.print("points={any}\n", .{fixed_points});
        // std.debug.print("offset={any}\n", .{offset});
        // std.debug.print("offset_points={any}\n", .{.{ fixed_points[0].add(offset), fixed_points[1].add(offset), fixed_points[2].add(offset), fixed_points[3].add(offset) }});
        if (fixed_points[2].add(offset).eql(points[2]) and fixed_points[3].add(offset).eql(points[3])) {
            ctx.out_writer.print("{[x]},{[y]}", fixed_points[0].add(offset)) catch unreachable;
            return;
        }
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
